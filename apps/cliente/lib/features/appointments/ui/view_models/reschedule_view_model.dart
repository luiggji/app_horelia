import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Moving an appointment to another day and time, with the same services
/// and professionals (CLI-43). The calendar opens on the current month of
/// the place.
class RescheduleViewModel extends Cubit<RescheduleState> {
  RescheduleViewModel(this._appointments, this._clock, this._id)
    : super(const RescheduleState.initial());

  final AppointmentsRepository _appointments;
  final Clock _clock;
  final String _id;

  static const ConflictFailure _lateRescheduleUsed = ConflictFailure(
    code: AppointmentConflicts.lateRescheduleUsed,
  );

  static const ConflictFailure _placeUnavailable = ConflictFailure(
    code: ConflictCodes.establishmentUnavailable,
  );

  /// Loads the appointment and the calendar, also to try again.
  Future<void> load() async {
    emit(const RescheduleState.loading());
    final found = await _appointments.get(_id);
    if (isClosed) return;
    final Appointment appointment;
    switch (found) {
      case Success(:final value):
        appointment = value;
      case Failure(:final failure):
        emit(RescheduleState.failure(failure));
        return;
    }
    // Done or cancelled (a link can name any appointment): nothing to move.
    if (!appointment.isUpcoming) {
      emit(
        const RescheduleState.failure(
          ConflictFailure(code: AppointmentConflicts.invalidStatus),
        ),
      );
      return;
    }
    final now = _clock.nowUtc();
    // The place stopped taking bookings: it keeps her time, but it cannot
    // receive it at another one (research R20).
    if (!appointment.placeAcceptsBookings) {
      emit(const RescheduleState.failure(_placeUnavailable));
      return;
    }
    // Moved once after the notice already: only cancelling is left.
    if (!appointment.canReschedule(now)) {
      emit(const RescheduleState.failure(_lateRescheduleUsed));
      return;
    }
    final today = ZonedDateTime.fromUtc(now, appointment.start.zone);
    final month = await _appointments.rescheduleDays(
      _id,
      year: today.year,
      month: today.month,
    );
    if (isClosed) return;
    emit(switch (month) {
      Success(:final value) => RescheduleState.success(
        appointment: appointment,
        month: value,
        late: !appointment.isWithinNotice(now),
      ),
      Failure(:final failure) => RescheduleState.failure(failure),
    });
  }

  /// Reloads the month on the calendar and the times of the chosen day, as
  /// the app comes back to the front (FR-031): a time someone took while it
  /// was away is dropped. Never while it confirms or a month loads; a read
  /// that fails keeps what is on screen.
  Future<void> refresh() async {
    final before = state;
    if (isClosed ||
        before is! RescheduleSuccess ||
        before.submitting ||
        before.monthLoading) {
      return;
    }
    final result = await _appointments.rescheduleDays(
      _id,
      year: before.month.year,
      month: before.month.month,
    );
    if (isClosed) return;
    final afterMonth = state;
    if (afterMonth is! RescheduleSuccess || afterMonth.submitting) return;
    if (result case Success(:final value)
        when afterMonth.month.year == value.year &&
            afterMonth.month.month == value.month) {
      emit(afterMonth.copyWith(month: value));
    }
    final day = afterMonth.day;
    if (day == null) return;
    await _loadSlots(day);
    final current = state;
    if (current is! RescheduleSuccess ||
        current.submitting ||
        current.day != day) {
      return;
    }
    final slot = current.slot;
    final slots = current.slots;
    if (slot != null && slots != null && !slots.contains(slot)) {
      emit(current.copyWith(slot: null));
    }
  }

  /// Shows the month after the one on the calendar.
  Future<void> showNextMonth() => _showMonth(1);

  /// Shows the month before the one on the calendar.
  Future<void> showPreviousMonth() => _showMonth(-1);

  /// Picks a day and loads its free times.
  Future<void> selectDay(ZonedDateTime day) async {
    final before = state;
    if (before is! RescheduleSuccess || before.submitting) return;
    emit(
      before.copyWith(
        day: day,
        slots: null,
        slotsFailure: null,
        slot: null,
        failure: null,
      ),
    );
    await _loadSlots(day);
  }

  /// Tries to load the free times of the chosen day again.
  Future<void> retrySlots() async {
    final current = state;
    if (current is! RescheduleSuccess) return;
    final day = current.day;
    if (day == null) return;
    emit(current.copyWith(slotsFailure: null));
    await _loadSlots(day);
  }

  /// Picks a time of the chosen day.
  void selectSlot(ZonedDateTime slot) {
    final current = state;
    if (current is! RescheduleSuccess || current.submitting) return;
    emit(current.copyWith(slot: slot, failure: null));
  }

  /// Moves the appointment to the chosen time.
  Future<void> confirm() async {
    final before = state;
    if (before is! RescheduleSuccess || before.submitting) return;
    final slot = before.slot;
    if (slot == null) return;
    emit(before.copyWith(submitting: true, failure: null));
    // With the notice over she was told on screen (`late`): the agenda
    // takes the one move after it.
    final result = await _appointments.reschedule(
      _id,
      slot,
      acceptLate: before.late,
    );
    if (isClosed) return;
    final AppFailure failure;
    switch (result) {
      case Success(:final value):
        emit(RescheduleState.done(appointment: value));
        return;
      case Failure(failure: final reason):
        failure = reason;
    }
    final code = failure is ConflictFailure ? failure.code : null;
    switch (code) {
      case AppointmentConflicts.lateRescheduleUsed ||
          AppointmentConflicts.invalidStatus ||
          ConflictCodes.establishmentUnavailable ||
          // A move keeps the services and who attends: one of them left.
          ConflictCodes.professionalUnavailable ||
          ConflictCodes.serviceUnavailable:
        // Nothing left to move: she moved it once after the notice
        // already, it started or was cancelled, or the place stopped
        // taking bookings while she chose.
        emit(RescheduleState.failure(failure));
        return;
    }
    // From what is on screen now.
    final current = state;
    if (current is! RescheduleSuccess) return;
    if (code == AppointmentConflicts.rescheduleNoticePassed) {
      // The notice passed while she chose: she is told, and the same time
      // goes again with her knowing it.
      emit(current.copyWith(submitting: false, late: true, failure: failure));
      return;
    }
    // A time someone took first, or one that overlaps another of hers, is
    // dropped; otherwise she can try the same time again.
    final taken = code == ConflictCodes.slotUnavailable;
    final dropped = taken || code == ConflictCodes.clientOverlap;
    emit(
      current.copyWith(
        submitting: false,
        slot: dropped ? null : current.slot,
        failure: failure,
      ),
    );
    // Someone took the time first: show what is still free.
    final day = current.day;
    if (taken && day != null) await _loadSlots(day);
  }

  Future<void> _showMonth(int step) async {
    final before = state;
    if (before is! RescheduleSuccess ||
        before.monthLoading ||
        before.submitting) {
      return;
    }
    final allowed = step > 0 ? before.month.hasNext : before.month.hasPrevious;
    if (!allowed) return;
    emit(before.copyWith(monthLoading: true));
    // DateTime rolls the month over the year.
    final target = DateTime.utc(before.month.year, before.month.month + step);
    final result = await _appointments.rescheduleDays(
      _id,
      year: target.year,
      month: target.month,
    );
    if (isClosed) return;
    final current = state;
    if (current is! RescheduleSuccess) return;
    emit(switch (result) {
      Success(:final value) => current.copyWith(
        month: value,
        monthLoading: false,
      ),
      Failure(:final failure) => current.copyWith(
        monthLoading: false,
        failure: failure,
      ),
    });
  }

  Future<void> _loadSlots(ZonedDateTime day) async {
    final result = await _appointments.rescheduleSlots(_id, day);
    if (isClosed) return;
    final current = state;
    // She picked another day while this one loaded, or started confirming:
    // nothing changes under the time being confirmed.
    if (current is! RescheduleSuccess ||
        current.day != day ||
        current.submitting) {
      return;
    }
    emit(switch (result) {
      Success(:final value) => current.copyWith(
        slots: value,
        slotsFailure: null,
      ),
      Failure(:final failure) => current.copyWith(slotsFailure: failure),
    });
  }
}
