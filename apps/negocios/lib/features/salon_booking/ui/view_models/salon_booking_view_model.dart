import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';
import 'package:horelia_negocios/features/salon_booking/data/services/request_ids.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/repositories/salon_booking_repository.dart';
import 'package:horelia_negocios/features/salon_booking/domain/use_cases/submit_salon_booking.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_state.dart';

/// "Marcar" (NGW-20 to NGW-23): the client, the services and who does
/// them, the day and the time (a free slot or a fit-in), the review.
///
/// - Changing a service, an option, an add-on or a professional clears the
///   time and reads the days again; changing the day reads its slots
///   again; changing the client keeps the rest (rule 14). An answer for a
///   choice already left is dropped.
/// - While it sends, nothing changes and a second tap does nothing; a
///   refusal keeps every choice and the note (rule 13).
/// - Conflict, deadline, role and situation come from the database (rule
///   17): `slot_unavailable` brings the three nearest free starts,
///   `outside_hours` asks "Marcar mesmo assim?" and sends again with the
///   same request id, `agenda_conflict` lists what is in the way.
/// - "Today" is the day of the salon's clock and zone.
class SalonBookingViewModel extends Cubit<SalonBookingState> {
  SalonBookingViewModel(
    this._repository,
    this._clients,
    this._submit, {
    required this.establishmentId,
    required this._analytics,
    this._clock = const SystemClock(),
    this._requestIds = randomRequestId,
  }) : super(const SalonBookingState.loading());

  final SalonBookingRepository _repository;
  final ClientsRepository _clients;
  final SubmitSalonBooking _submit;
  final Analytics _analytics;
  final Clock _clock;
  final RequestIdFactory _requestIds;

  final String establishmentId;

  DateTime? _startedAt;
  int _monthGeneration = 0;
  int _slotsGeneration = 0;

  BookingFlow? get _flow => switch (state) {
    SalonBookingReady(:final flow) => flow,
    _ => null,
  };

  /// Opens "Marcar" with what the link asked for (rule 15): the record
  /// [clientId], the day [date] (today when absent or gone) and the
  /// professional [staffMemberId].
  Future<void> open({
    String? clientId,
    SalonDate? date,
    String? staffMemberId,
  }) async {
    emit(const SalonBookingState.loading());
    final catalogResult = await _repository.catalog(establishmentId);
    if (isClosed) return;
    final BookingCatalog catalog;
    switch (catalogResult) {
      case Success(:final value):
        catalog = value;
      case Failure(:final failure):
        emit(SalonBookingState.failure(failure));
        return;
    }
    if (catalog.bookableServices.isEmpty) {
      emit(const SalonBookingState.empty());
      return;
    }
    // The professional of the link: an active one of the salon, and only
    // herself for a professional.
    var preset = staffMemberId;
    if (catalog.onlyOwnAgenda) {
      if (preset != null && preset != catalog.ownStaffMemberId) {
        emit(const SalonBookingState.invalid(BookingInvalidReason.staff));
        return;
      }
      preset = catalog.ownStaffMemberId;
    } else if (preset != null &&
        !catalog.staff.any((person) => person.id == preset && person.active)) {
      emit(const SalonBookingState.invalid(BookingInvalidReason.staff));
      return;
    }
    ClientContact? client;
    if (clientId != null) {
      client = await _clientOf(clientId);
      if (isClosed) return;
      if (client == null) {
        emit(const SalonBookingState.invalid(BookingInvalidReason.client));
        return;
      }
    }
    final today = SalonDate.of(_clock.nowUtc(), catalog.zone);
    final day = date == null || date.isBefore(today) ? today : date;
    _startedAt = _clock.nowUtc();
    unawaited(
      SalonBookingEvents.started(
        _analytics,
        clientId == null ? SalonBookingEntry.agenda : SalonBookingEntry.record,
      ),
    );
    emit(
      SalonBookingState.ready(
        BookingFlow(
          catalog: catalog,
          today: today,
          year: day.year,
          month: day.month,
          date: day,
          client: client,
          step: client == null ? BookingStep.client : BookingStep.services,
          presetStaffMemberId: preset,
        ),
      ),
    );
  }

  /// The record [clientId] when it is alive, she sees it and can book; a
  /// merged one gives the record it went to.
  Future<ClientContact?> _clientOf(String clientId, {int hops = 0}) async {
    final result = await _clients.record(clientId);
    return switch (result) {
      Success(value: ClientRecordFound(:final record))
          when record.actions.canBook && !record.accountDeleted =>
        ClientContact(
          id: record.id,
          name: record.name,
          whatsappE164: record.whatsappE164,
          hasApp: record.hasApp,
        ),
      Success(value: ClientRecordMerged(:final clientId)) when hops < 3 =>
        await _clientOf(clientId, hops: hops + 1),
      _ => null,
    };
  }

  void _update(BookingFlow Function(BookingFlow flow) change) {
    final flow = _flow;
    if (flow == null || flow.submitting) return;
    emit(SalonBookingState.ready(change(flow)));
  }

  /// A change of the draft: what was refused or asked no longer holds and
  /// the next send is a new request.
  BookingFlow _changed(BookingFlow flow) => flow.copyWith(
    requestId: null,
    refusal: null,
    confirmation: null,
    conflict: const [],
    nearest: const [],
  );

  // ---- steps ----

  /// Opens [step] when the steps before it are done.
  void goTo(BookingStep step) {
    final flow = _flow;
    if (flow == null || flow.submitting || !flow.canOpen(step)) return;
    emit(SalonBookingState.ready(flow.copyWith(step: step)));
    if (step == BookingStep.time) _loadTime();
  }

  /// The step after the current one.
  void next() {
    final flow = _flow;
    if (flow == null) return;
    final index = BookingStep.values.indexOf(flow.step);
    if (index < BookingStep.values.length - 1) {
      goTo(BookingStep.values[index + 1]);
    }
  }

  /// The step before the current one; false on the first.
  bool back() {
    final flow = _flow;
    if (flow == null || flow.submitting) return false;
    final index = BookingStep.values.indexOf(flow.step);
    if (index == 0) return false;
    goTo(BookingStep.values[index - 1]);
    return true;
  }

  // ---- the client ----

  /// The client of the booking; the rest stays (rule 14). [isNew] when she
  /// was made in "Cliente nova".
  void chooseClient(ClientContact client, {bool isNew = false}) => _update(
    (flow) => _changed(flow).copyWith(client: client, newClient: isNew),
  );

  // ---- the services ----

  /// Adds [service] (up to five) or takes it out.
  void toggleService(BookableService service) => _update((flow) {
    final index = flow.lines.indexWhere((l) => l.service.id == service.id);
    final lines = [...flow.lines];
    if (index >= 0) {
      lines.removeAt(index);
    } else {
      if (lines.length >= BookingLine.maxLines) return flow;
      lines.add(
        BookingLine(
          service: service,
          variantId: service.variants.length == 1
              ? service.variants.single.id
              : null,
          staffMemberId: _defaultStaff(flow, service),
        ),
      );
    }
    return _clearTime(_changed(flow).copyWith(lines: lines));
  });

  /// The professional a new line starts with: herself for a professional,
  /// the one of the link when she does it, the only one, or "Sem
  /// preferência".
  String? _defaultStaff(BookingFlow flow, BookableService service) {
    final active = service.activeStaff;
    final preset = flow.presetStaffMemberId;
    if (preset != null && active.any((person) => person.id == preset)) {
      return preset;
    }
    if (!flow.catalog.canChooseNoPreference || active.length == 1) {
      return active.firstOrNull?.id;
    }
    return null;
  }

  void _changeLine(int index, BookingLine Function(BookingLine line) change) =>
      _update((flow) {
        if (index < 0 || index >= flow.lines.length) return flow;
        final lines = [...flow.lines];
        lines[index] = change(lines[index]);
        return _clearTime(_changed(flow).copyWith(lines: lines));
      });

  void chooseVariant(int index, String variantId) =>
      _changeLine(index, (line) => line.copyWith(variantId: variantId));

  void toggleAddon(int index, String addonId) => _changeLine(index, (line) {
    final addons = {...line.addonIds};
    if (!addons.remove(addonId)) addons.add(addonId);
    return line.copyWith(addonIds: addons);
  });

  /// Who does the service at [index]; null is "Sem preferência" (owner and
  /// management only).
  void chooseStaff(int index, String? staffMemberId) {
    final flow = _flow;
    if (flow == null) return;
    if (staffMemberId == null && !flow.catalog.canChooseNoPreference) return;
    _changeLine(
      index,
      (line) => line.copyWith(staffMemberId: () => staffMemberId),
    );
  }

  /// The time chosen no longer holds: the days and slots are read again
  /// when the step of the time opens.
  BookingFlow _clearTime(BookingFlow flow) => flow.copyWith(
    slot: null,
    slots: null,
    monthDays: null,
    monthFailure: null,
    slotsFailure: null,
  );

  // ---- the day and the time ----

  void setMode(BookingTimeMode mode) =>
      _update((flow) => _changed(flow).copyWith(mode: mode));

  /// Shows the month [year]/[month] (not before this month).
  void showMonth(int year, int month) {
    final flow = _flow;
    if (flow == null || flow.submitting) return;
    final normalized = DateTime.utc(year, month);
    if (normalized.isBefore(DateTime.utc(flow.today.year, flow.today.month))) {
      return;
    }
    emit(
      SalonBookingState.ready(
        flow.copyWith(
          year: normalized.year,
          month: normalized.month,
          monthDays: null,
        ),
      ),
    );
    unawaited(_loadMonth());
  }

  /// The day [date]: its slots are read again (rule 14).
  void chooseDate(SalonDate date) {
    final flow = _flow;
    if (flow == null || flow.submitting || date.isBefore(flow.today)) return;
    emit(
      SalonBookingState.ready(
        _changed(flow).copyWith(
          date: date,
          slot: null,
          slots: null,
          slotsFailure: null,
          year: date.year,
          month: date.month,
          monthDays: date.year == flow.year && date.month == flow.month
              ? flow.monthDays
              : null,
        ),
      ),
    );
    if (date.year != flow.year || date.month != flow.month) {
      unawaited(_loadMonth());
    }
    unawaited(_loadSlots());
  }

  void chooseSlot(DateTime slot) =>
      _update((flow) => _changed(flow).copyWith(slot: slot));

  /// The start of the fit-in, typed in the salon's clock; null while the
  /// field does not hold an hour.
  void setFitInTime(FitInTime? time) =>
      _update((flow) => _changed(flow).copyWith(fitInTime: time));

  /// Reads the days of the month and the slots of the day again.
  void retryTime() => _loadTime();

  void _loadTime() {
    unawaited(_loadMonth());
    unawaited(_loadSlots());
  }

  Future<void> _loadMonth() async {
    final flow = _flow;
    if (flow == null || !flow.servicesReady) return;
    final generation = ++_monthGeneration;
    emit(
      SalonBookingState.ready(
        flow.copyWith(monthLoading: true, monthFailure: null),
      ),
    );
    final result = await _repository.month(
      establishmentId,
      flow.lines,
      year: flow.year,
      month: flow.month,
    );
    final now = _flow;
    if (isClosed || now == null || generation != _monthGeneration) return;
    emit(
      SalonBookingState.ready(switch (result) {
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
    if (flow == null || date == null || !flow.servicesReady) return;
    final generation = ++_slotsGeneration;
    emit(
      SalonBookingState.ready(
        flow.copyWith(slotsLoading: true, slotsFailure: null),
      ),
    );
    final result = await _repository.slots(establishmentId, flow.lines, date);
    final now = _flow;
    if (isClosed || now == null || generation != _slotsGeneration) return;
    emit(
      SalonBookingState.ready(switch (result) {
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

  // ---- the review ----

  void setStaffNote(String note) =>
      _update((flow) => _changed(flow).copyWith(staffNote: note));

  BookingSubmission _submission(BookingFlow flow, String requestId) =>
      BookingSubmission(
        establishmentId: establishmentId,
        clientId: flow.client!.id,
        lines: flow.lines,
        requestId: requestId,
        staffNote: flow.staffNote,
        startsAt: flow.mode == BookingTimeMode.free ? flow.slot : null,
        fitIn: flow.mode == BookingTimeMode.fitIn
            ? FitInRequest(date: flow.date!, time: flow.fitInTime!)
            : null,
      );

  /// "Marcar". A second tap while it sends does nothing.
  Future<void> submit() => _send(confirm: false);

  /// "Marcar mesmo assim": the same fit-in, confirmed, with the same id.
  Future<void> confirm() => _send(confirm: true);

  /// "Voltar e mudar" on the question: nothing was booked.
  void dismissConfirmation() =>
      _update((flow) => flow.copyWith(confirmation: null));

  Future<void> _send({required bool confirm}) async {
    final flow = _flow;
    if (flow == null || !flow.canSubmit) return;
    if (confirm && flow.confirmation == null) return;
    final requestId = flow.requestId ?? _requestIds();
    emit(
      SalonBookingState.ready(
        flow.copyWith(
          requestId: requestId,
          submitting: true,
          refusal: null,
          conflict: const [],
          nearest: const [],
        ),
      ),
    );
    final submission = _submission(flow, requestId);
    final result = confirm
        ? await _submit.confirm(submission)
        : await _submit(submission);
    if (isClosed) return;
    final now = _flow!.copyWith(submitting: false, confirmation: null);
    switch (result) {
      case Success(value: BookingDone(:final appointment)):
        unawaited(
          SalonBookingEvents.done(
            _analytics,
            fitIn: flow.mode == BookingTimeMode.fitIn,
            newClient: flow.newClient,
            duration: _clock.nowUtc().difference(_startedAt ?? _clock.nowUtc()),
          ),
        );
        emit(SalonBookingState.done(appointment));
      case Success(value: final BookingNeedsConfirmation asked):
        emit(SalonBookingState.ready(now.copyWith(confirmation: asked)));
      case Success(value: BookingConflict(:final items)):
        emit(SalonBookingState.ready(now.copyWith(conflict: items)));
      case Failure(:final failure):
        unawaited(SalonBookingEvents.refused(_analytics, failure));
        // A request refused by a rule is answered: the next one is new.
        final answered = failure is ConflictFailure;
        emit(
          SalonBookingState.ready(
            now.copyWith(
              refusal: failure,
              requestId: answered ? null : requestId,
            ),
          ),
        );
        if (failure is ConflictFailure &&
            failure.code == ConflictCodes.slotUnavailable) {
          await _loadNearest(flow);
        }
    }
  }

  /// The three free starts nearest the one lost, and the slots of the day
  /// again (the lost one is no longer there).
  Future<void> _loadNearest(BookingFlow sent) async {
    final around = sent.slot;
    if (around == null) return;
    final result = await _repository.nearest(
      establishmentId,
      sent.lines,
      around,
    );
    final flow = _flow;
    if (isClosed || flow == null) return;
    emit(
      SalonBookingState.ready(
        flow.copyWith(slot: null, nearest: result.valueOrNull ?? const []),
      ),
    );
    unawaited(_loadSlots());
  }
}
