import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/reschedule.dart';
import 'package:horelia_negocios/features/salon_booking/domain/repositories/salon_booking_repository.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_state.dart';

part 'salon_reschedule_view_model.freezed.dart';

/// Why an appointment cannot be rescheduled now (NGW-26-Estados).
enum RescheduleBlock {
  /// "Este horário já começou".
  started,

  /// "Este horário foi cancelado".
  cancelled,

  /// Completed or a no-show.
  closed,

  /// Her role does not allow it (a professional and a service of someone
  /// else).
  notAllowed,
}

/// The block for a situation the database named (`invalid_appointment
/// _status`).
RescheduleBlock rescheduleBlockOf(String? status) => switch (status) {
  'cancelled_by_client' ||
  'cancelled_by_establishment' => RescheduleBlock.cancelled,
  'completed' || 'no_show' => RescheduleBlock.closed,
  'started' || 'confirmed' || 'attendance_confirmed' => RescheduleBlock.started,
  _ => RescheduleBlock.notAllowed,
};

/// Everything chosen so far in the reschedule.
@freezed
abstract class RescheduleFlow with _$RescheduleFlow {
  const factory RescheduleFlow({
    required SalonAppointment appointment,
    required BookingCatalog catalog,
    required SalonDate today,
    required int year,
    required int month,

    /// The professional of each service, by item.
    required Map<String, String> staffByItem,
    @Default(BookingTimeMode.free) BookingTimeMode mode,
    MonthAvailability? monthDays,
    @Default(false) bool monthLoading,
    AppFailure? monthFailure,
    SalonDate? date,
    List<DateTime>? slots,
    @Default(false) bool slotsLoading,
    AppFailure? slotsFailure,
    DateTime? slot,
    FitInTime? fitInTime,
    @Default(false) bool submitting,
    AppFailure? refusal,
    BookingNeedsConfirmation? confirmation,
    @Default(<AgendaConflictItem>[]) List<AgendaConflictItem> conflict,
  }) = _RescheduleFlow;

  const RescheduleFlow._();

  List<RescheduleMove> get moves => [
    for (final service in appointment.services)
      RescheduleMove(
        itemId: service.itemId,
        staffMemberId: staffByItem[service.itemId] ?? service.staffMemberId,
      ),
  ];

  /// Some service changes professional.
  bool get staffChanged => appointment.services.any(
    (service) => staffByItem[service.itemId] != service.staffMemberId,
  );

  Duration get duration => appointment.services.fold(
    Duration.zero,
    (sum, service) => sum + service.endsAt.difference(service.startsAt),
  );

  bool get timeReady => switch (mode) {
    BookingTimeMode.free => slot != null,
    BookingTimeMode.fitIn => date != null && fitInTime != null,
  };

  bool get canSubmit => timeReady && !submitting;

  /// The database answered that nobody active does a service of the
  /// appointment (`service_unavailable`): there is no free day to show,
  /// and trying again does not change it.
  bool get serviceUnavailable => [monthFailure, slotsFailure].any(
    (failure) =>
        failure is ConflictFailure &&
        failure.code == ConflictCodes.serviceUnavailable,
  );

  /// Who can do the service [service]: the active professionals of the
  /// service in the catalog (by its id, or its name when the answer has no
  /// id), and always the one who does it now; a professional only herself.
  List<BookableStaff> staffFor(AppointmentService service) {
    BookableService? match;
    for (final candidate in catalog.services) {
      if (candidate.id == service.serviceId ||
          (service.serviceId == null &&
              candidate.name == service.serviceName)) {
        match = candidate;
        break;
      }
    }
    final options = <String, BookableStaff>{
      service.staffMemberId: BookableStaff(
        id: service.staffMemberId,
        name: service.staffName,
      ),
      for (final person in match?.activeStaff ?? catalog.staff)
        if (person.active) person.id: person,
    };
    return [
      for (final person in options.values)
        if (!catalog.onlyOwnAgenda || person.id == catalog.ownStaffMemberId)
          person,
    ];
  }
}

/// NGW-26, reschedule by the salon.
@freezed
sealed class SalonRescheduleState with _$SalonRescheduleState {
  const factory SalonRescheduleState.loading() = RescheduleLoading;

  const factory SalonRescheduleState.failure(AppFailure failure) =
      RescheduleFailureState;

  /// Already started, closed, cancelled or not hers: the way back to the
  /// detail.
  const factory SalonRescheduleState.unavailable(RescheduleBlock block) =
      RescheduleUnavailable;

  const factory SalonRescheduleState.ready(RescheduleFlow flow) =
      RescheduleReady;

  /// Rescheduled: the detail of the appointment moved.
  const factory SalonRescheduleState.done(SalonAppointment appointment) =
      RescheduleDone;
}

/// Reschedules by the salon (US-083, FR-011, FR-012): the day, the time and
/// the professional of each service, never the service. The free slots
/// leave the appointment itself out; the fit-in works as in "Marcar".
/// Changing a professional clears the time and reads the days again (rule
/// 14); while it sends nothing changes (rule 13); the database decides
/// (rule 17).
class SalonRescheduleViewModel extends Cubit<SalonRescheduleState> {
  SalonRescheduleViewModel(
    this._repository,
    this._agenda, {
    required this.establishmentId,
    required this.appointmentId,
    required this._analytics,
    this._clock = const SystemClock(),
  }) : super(const SalonRescheduleState.loading());

  final SalonBookingRepository _repository;
  final SalonAgendaRepository _agenda;
  final Analytics _analytics;
  final Clock _clock;

  final String establishmentId;
  final String appointmentId;

  int _monthGeneration = 0;
  int _slotsGeneration = 0;

  RescheduleFlow? get _flow => switch (state) {
    RescheduleReady(:final flow) => flow,
    _ => null,
  };

  Future<void> open() async {
    emit(const SalonRescheduleState.loading());
    final (detail, catalog) = await (
      _agenda.appointment(appointmentId),
      _repository.catalog(establishmentId),
    ).wait;
    if (isClosed) return;
    final SalonAppointment appointment;
    switch (detail) {
      case Success(:final value):
        appointment = value;
      case Failure(:final failure):
        emit(SalonRescheduleState.failure(failure));
        return;
    }
    if (!appointment.actions.canReschedule) {
      emit(SalonRescheduleState.unavailable(_blockOf(appointment)));
      return;
    }
    final BookingCatalog salon;
    switch (catalog) {
      case Success(:final value):
        salon = value;
      case Failure(:final failure):
        emit(SalonRescheduleState.failure(failure));
        return;
    }
    final today = SalonDate.of(_clock.nowUtc(), salon.zone);
    final current = SalonDate.of(appointment.startsAt, salon.zone);
    final day = current.isBefore(today) ? today : current;
    emit(
      SalonRescheduleState.ready(
        RescheduleFlow(
          appointment: appointment,
          catalog: salon,
          today: today,
          year: day.year,
          month: day.month,
          date: day,
          staffByItem: {
            for (final service in appointment.services)
              service.itemId: service.staffMemberId,
          },
        ),
      ),
    );
    _loadTime();
  }

  RescheduleBlock _blockOf(SalonAppointment appointment) {
    if (appointment.status.isCancelled) return RescheduleBlock.cancelled;
    if (!appointment.status.isOpen) return RescheduleBlock.closed;
    if (!_clock.nowUtc().isBefore(appointment.startsAt)) {
      return RescheduleBlock.started;
    }
    return RescheduleBlock.notAllowed;
  }

  void _update(RescheduleFlow Function(RescheduleFlow flow) change) {
    final flow = _flow;
    if (flow == null || flow.submitting) return;
    emit(SalonRescheduleState.ready(change(flow)));
  }

  RescheduleFlow _changed(RescheduleFlow flow) =>
      flow.copyWith(refusal: null, confirmation: null, conflict: const []);

  /// Who does the service [itemId]: clears the time (rule 14).
  void chooseStaff(String itemId, String staffMemberId) {
    final flow = _flow;
    if (flow == null || flow.submitting) return;
    if (flow.staffByItem[itemId] == staffMemberId) return;
    emit(
      SalonRescheduleState.ready(
        _changed(flow).copyWith(
          staffByItem: {...flow.staffByItem, itemId: staffMemberId},
          slot: null,
          slots: null,
          monthDays: null,
        ),
      ),
    );
    _loadTime();
  }

  void setMode(BookingTimeMode mode) =>
      _update((flow) => _changed(flow).copyWith(mode: mode));

  void showMonth(int year, int month) {
    final flow = _flow;
    if (flow == null || flow.submitting) return;
    final normalized = DateTime.utc(year, month);
    if (normalized.isBefore(DateTime.utc(flow.today.year, flow.today.month))) {
      return;
    }
    emit(
      SalonRescheduleState.ready(
        flow.copyWith(
          year: normalized.year,
          month: normalized.month,
          monthDays: null,
        ),
      ),
    );
    unawaited(_loadMonth());
  }

  void chooseDate(SalonDate date) {
    final flow = _flow;
    if (flow == null || flow.submitting || date.isBefore(flow.today)) return;
    final otherMonth = date.year != flow.year || date.month != flow.month;
    emit(
      SalonRescheduleState.ready(
        _changed(flow).copyWith(
          date: date,
          slot: null,
          slots: null,
          slotsFailure: null,
          year: date.year,
          month: date.month,
          monthDays: otherMonth ? null : flow.monthDays,
        ),
      ),
    );
    if (otherMonth) unawaited(_loadMonth());
    unawaited(_loadSlots());
  }

  void chooseSlot(DateTime slot) =>
      _update((flow) => _changed(flow).copyWith(slot: slot));

  void setFitInTime(FitInTime? time) =>
      _update((flow) => _changed(flow).copyWith(fitInTime: time));

  void retryTime() => _loadTime();

  void _loadTime() {
    unawaited(_loadMonth());
    unawaited(_loadSlots());
  }

  Future<void> _loadMonth() async {
    final flow = _flow;
    if (flow == null) return;
    final generation = ++_monthGeneration;
    emit(
      SalonRescheduleState.ready(
        flow.copyWith(monthLoading: true, monthFailure: null),
      ),
    );
    final result = await _repository.rescheduleMonth(
      appointmentId,
      flow.moves,
      year: flow.year,
      month: flow.month,
    );
    final now = _flow;
    if (isClosed || now == null || generation != _monthGeneration) return;
    emit(
      SalonRescheduleState.ready(switch (result) {
        Success(:final value) => now.copyWith(
          monthDays: value,
          monthLoading: false,
        ),
        Failure(:final failure) => now.copyWith(
          monthLoading: false,
          monthFailure: failure,
        ),
      }),
    );
  }

  Future<void> _loadSlots() async {
    final flow = _flow;
    final date = flow?.date;
    if (flow == null || date == null) return;
    final generation = ++_slotsGeneration;
    emit(
      SalonRescheduleState.ready(
        flow.copyWith(slotsLoading: true, slotsFailure: null),
      ),
    );
    final result = await _repository.rescheduleSlots(
      appointmentId,
      flow.moves,
      date,
    );
    final now = _flow;
    if (isClosed || now == null || generation != _slotsGeneration) return;
    emit(
      SalonRescheduleState.ready(switch (result) {
        Success(:final value) => now.copyWith(
          slots: value,
          slotsLoading: false,
        ),
        Failure(:final failure) => now.copyWith(
          slotsLoading: false,
          slotsFailure: failure,
        ),
      }),
    );
  }

  /// "Remarcar". A second tap while it sends does nothing.
  Future<void> submit() => _send(confirm: false);

  /// "Remarcar mesmo assim" after `outside_hours`.
  Future<void> confirm() => _send(confirm: true);

  void dismissConfirmation() =>
      _update((flow) => flow.copyWith(confirmation: null));

  Future<void> _send({required bool confirm}) async {
    final flow = _flow;
    if (flow == null || !flow.canSubmit) return;
    if (confirm && flow.confirmation == null) return;
    emit(
      SalonRescheduleState.ready(
        flow.copyWith(submitting: true, refusal: null, conflict: const []),
      ),
    );
    final fitIn = flow.mode == BookingTimeMode.fitIn;
    final result = await _repository.reschedule(
      RescheduleSubmission(
        appointmentId: appointmentId,
        moves: flow.moves,
        startsAt: fitIn ? null : flow.slot,
        fitIn: fitIn
            ? FitInRequest(
                date: flow.date!,
                time: flow.fitInTime!,
                confirmOutsideHours: confirm,
              )
            : null,
      ),
    );
    if (isClosed) return;
    final now = _flow!.copyWith(submitting: false, confirmation: null);
    switch (result) {
      case Success(value: BookingDone(:final appointment)):
        unawaited(
          SalonBookingEvents.rescheduled(
            _analytics,
            staffChanged: flow.staffChanged,
          ),
        );
        emit(SalonRescheduleState.done(appointment));
      case Success(value: final BookingNeedsConfirmation asked):
        emit(SalonRescheduleState.ready(now.copyWith(confirmation: asked)));
      case Success(value: BookingConflict(:final items)):
        emit(SalonRescheduleState.ready(now.copyWith(conflict: items)));
      case Failure(
        failure: ConflictFailure(
          code: ConflictCodes.invalidAppointmentStatus,
          :final detail,
        ),
      ):
        emit(SalonRescheduleState.unavailable(rescheduleBlockOf(detail)));
      case Failure(:final failure):
        emit(SalonRescheduleState.ready(now.copyWith(refusal: failure)));
        if (failure is ConflictFailure &&
            failure.code == ConflictCodes.slotUnavailable) {
          emit(SalonRescheduleState.ready(_flow!.copyWith(slot: null)));
          unawaited(_loadSlots());
        }
    }
  }
}
