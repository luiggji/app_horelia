import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// Booking at a place (CLI-30 to CLI-37): who, when, review and confirm. It
/// keeps the draft through the steps; the rules (a time still free, who
/// attends) are the repositories'.
class BookingViewModel extends Cubit<BookingState> {
  BookingViewModel(
    this._places,
    this._availability,
    this._booking,
    this._clock, {
    required this.slug,
    this.serviceCodes = const [],
    this.professionalId,
    DateTime? dayUtc,
  }) : _pendingDayUtc = dayUtc?.toUtc(),
       super(const BookingState.initial());

  final PlaceRepository _places;
  final AvailabilityRepository _availability;
  final BookingRepository _booking;
  final Clock _clock;

  /// The place, as in `/places/<slug>`.
  final String slug;

  /// One `ServiceChoice.code` for each service to book.
  final List<String> serviceCodes;

  /// Who she already chose, on a professional's page or on a photo of her
  /// portfolio: it goes to every service she does.
  final String? professionalId;

  /// The day the link asked the calendar to open on, until it opens: any
  /// instant of it, read in the zone of the place ("Quero a vaga").
  DateTime? _pendingDayUtc;

  /// Who works at the place, once it loads.
  List<Professional> _team = const [];

  /// The services of the professional of the link, when it brought none:
  /// where back from the first step returns to.
  BookingPickService? _picker;

  /// Loads the place, the services of the link and who does them, also to
  /// try again.
  Future<void> load() async {
    if (isClosed) return;
    emit(const BookingState.loading());
    final Place place;
    switch (await _places.getPlace(slug)) {
      case Success(:final value):
        place = value;
      case Failure(:final failure):
        if (!isClosed) emit(BookingState.failure(failure));
        return;
    }
    if (isClosed) return;
    // The services and who does them, at the same time.
    final (servicesResult, teamResult) = await (
      _places.getServices(place.id),
      _places.getTeam(place.id),
    ).wait;
    if (isClosed) return;
    final List<Service> services;
    switch (servicesResult) {
      case Success(:final value):
        services = value;
      case Failure(:final failure):
        emit(BookingState.failure(failure));
        return;
    }
    final List<Professional> team;
    switch (teamResult) {
      case Success(:final value):
        team = value;
      case Failure(:final failure):
        emit(BookingState.failure(failure));
        return;
    }

    _team = team;
    final choices = [
      for (final code in serviceCodes)
        if (ServiceChoice.fromCode(code, services) case final choice?
            when choice.isComplete)
          choice,
    ];
    if (choices.isNotEmpty) {
      await _begin(place, choices);
      return;
    }
    // "Agendar com {name}": she picks one of the services of that
    // professional first.
    final professional = _preselected(team);
    final hers = [
      if (professional != null)
        for (final service in services)
          if (professional.serviceIds.contains(service.id)) service,
    ];
    if (professional == null || hers.isEmpty) {
      emit(BookingState.noServices(slug: slug));
      return;
    }
    final picker = BookingPickService(
      place: place,
      professional: professional,
      services: hers,
    );
    _picker = picker;
    emit(picker);
  }

  /// The service she picked of the professional of the link: the booking
  /// goes on with her, on the calendar.
  Future<void> chooseService(ServiceChoice choice) async {
    final current = state;
    if (isClosed || current is! BookingPickService || !choice.isComplete) {
      return;
    }
    await _begin(current.place, [choice], servicePickedHere: true);
  }

  /// Starts the booking of [choices] at [place].
  Future<void> _begin(
    Place place,
    List<ServiceChoice> choices, {
    bool servicePickedHere = false,
  }) async {
    final team = _team;
    final candidates = [
      for (final choice in choices)
        [
          for (final professional in team)
            if (professional.serviceIds.contains(choice.service.id))
              professional,
        ],
    ];
    final lines = [
      for (final (index, choice) in choices.indexed)
        BookingLine(
          choice: choice,
          professional: _preselected(candidates[index]),
        ),
    ];
    // Few taps: with everyone already chosen it skips "Com quem?".
    final chosen = lines.every((line) => line.professional != null);
    emit(
      BookingState.ready(
        draft: BookingDraft(place: place, lines: lines),
        step: chosen ? BookingStep.schedule : BookingStep.professional,
        candidates: candidates,
        nowUtc: _clock.nowUtc(),
        lineIndex: chosen ? lines.length - 1 : 0,
        servicePickedHere: servicePickedHere,
        // A salon that turned "sem preferência" off: she chooses who.
        noPreferenceAllowed: place.acceptsNoPreference,
      ),
    );
    if (chosen) await _loadMonth();
  }

  /// Picks who does the service on screen; null for "sem preferência".
  /// The free times depend on who does each service, so another choice
  /// drops the day, the time and the calendar, which load again for her.
  void selectProfessional(Professional? professional) {
    final current = state;
    if (isClosed || current is! BookingReady || current.submitting) return;
    if (current.line.professional == professional) return;
    if (professional == null && !current.noPreferenceAllowed) return;
    final lines = [...current.draft.lines];
    lines[current.lineIndex] = lines[current.lineIndex].copyWith(
      professional: professional,
    );
    emit(
      current.copyWith(
        draft: current.draft.copyWith(lines: lines, start: null),
        month: null,
        day: null,
        slots: null,
        slotsFailure: null,
        alternatives: const [],
        taken: null,
        failure: null,
        notice: null,
      ),
    );
  }

  /// "Continuar": the next service of "Com quem?", then the calendar, then
  /// the review once a time is chosen.
  Future<void> next() async {
    final current = state;
    if (isClosed || current is! BookingReady || current.submitting) return;
    switch (current.step) {
      case BookingStep.professional:
        if (!current.lineChosen) return;
        if (current.lineIndex < current.draft.lines.length - 1) {
          emit(current.copyWith(lineIndex: current.lineIndex + 1));
        } else {
          await _openSchedule();
        }
      case BookingStep.schedule:
        if (current.draft.start != null) {
          emit(current.copyWith(step: BookingStep.review, failure: null));
        }
      case BookingStep.review || BookingStep.unavailable:
        break;
    }
  }

  /// One step back; the screen closes when there is none. While the booking
  /// is on its way nothing moves, so the answer is never lost.
  BookingBack back() {
    final current = state;
    if (isClosed || current is! BookingReady) return BookingBack.close;
    if (current.submitting) return BookingBack.busy;
    if (!current.hasStepBefore) return BookingBack.close;
    switch (current.step) {
      case BookingStep.review || BookingStep.unavailable:
        unawaited(_openSchedule());
      case BookingStep.schedule:
        emit(
          current.copyWith(
            step: BookingStep.professional,
            lineIndex: current.draft.lines.length - 1,
            failure: null,
          ),
        );
      case BookingStep.professional:
        final picker = _picker;
        if (current.lineIndex == 0 && picker != null) {
          // Back to the services of the professional.
          emit(picker);
        } else {
          emit(current.copyWith(lineIndex: current.lineIndex - 1));
        }
    }
    return BookingBack.stepped;
  }

  /// "Trocar" on the review and "Ver todos os horários": back to the
  /// calendar.
  Future<void> changeTime() => _openSchedule();

  /// Tries to load the calendar again.
  Future<void> retryMonth() => _loadMonth();

  /// The free times again, when the screen is visible again (the app back
  /// in the foreground): what someone else booked meanwhile leaves the
  /// calendar, and a time she had picked that is gone is dropped (spec 005,
  /// FR-031). Only on "Quando fica bom?", and never while it books.
  Future<void> refreshTimes() async {
    final before = state;
    if (isClosed ||
        before is! BookingReady ||
        before.submitting ||
        before.step != BookingStep.schedule ||
        before.month == null ||
        before.monthLoading) {
      return;
    }
    await _loadMonth();
    final day = before.day;
    if (day == null) return;
    await _loadSlots(day);
    final current = state;
    if (current is! BookingReady || current.day != day) return;
    final start = current.draft.start;
    final slots = current.slots;
    if (start != null && slots != null && !slots.contains(start)) {
      emit(current.copyWith(draft: current.draft.copyWith(start: null)));
    }
  }

  /// Shows the month after the one on the calendar.
  Future<void> showNextMonth() => _showMonth(1);

  /// Shows the month before the one on the calendar.
  Future<void> showPreviousMonth() => _showMonth(-1);

  /// Picks a day and loads its free times; on a full day, also the times
  /// closest to it.
  Future<void> selectDay(ZonedDateTime day) async {
    final before = state;
    if (isClosed || before is! BookingReady || before.submitting) return;
    emit(
      before.copyWith(
        day: day,
        slots: null,
        slotsFailure: null,
        alternatives: const [],
        draft: before.draft.copyWith(start: null),
        failure: null,
      ),
    );
    await _loadSlots(day);
  }

  /// Tries to load the free times of the chosen day again.
  Future<void> retrySlots() async {
    final current = state;
    if (isClosed || current is! BookingReady) return;
    final day = current.day;
    if (day == null) return;
    emit(current.copyWith(slotsFailure: null));
    await _loadSlots(day);
  }

  /// Picks a time of the chosen day.
  void selectSlot(ZonedDateTime slot) {
    final current = state;
    if (isClosed || current is! BookingReady || current.submitting) return;
    emit(
      current.copyWith(
        draft: current.draft.copyWith(start: slot),
        failure: null,
      ),
    );
  }

  /// "Escolher" on one of the closest times: takes it and goes straight to
  /// the review.
  Future<void> chooseAlternative(ZonedDateTime slot) async {
    final current = state;
    if (isClosed || current is! BookingReady || current.submitting) return;
    final day = slot.startOfDay();
    final month = current.month;
    // A day of another month: the calendar loads that month when she goes
    // back to it.
    final sameMonth =
        month != null && month.year == day.year && month.month == day.month;
    emit(
      current.copyWith(
        draft: current.draft.copyWith(start: slot),
        step: BookingStep.review,
        month: sameMonth ? month : null,
        day: day,
        slots: null,
        slotsFailure: null,
        alternatives: const [],
        taken: null,
        failure: null,
      ),
    );
    // So the calendar is right if she goes back to it.
    await _loadSlots(day);
  }

  /// What she wants the place to know; it stays as it was while the booking
  /// is on its way.
  void setNote(String note) {
    final current = state;
    if (isClosed || current is! BookingReady || current.submitting) return;
    final text = note.trim();
    final failure = current.failure;
    // Writing again clears the error of a note that was too long.
    final noteRefused =
        failure is ConflictFailure && failure.code == ConflictCodes.noteTooLong;
    emit(
      current.copyWith(
        draft: current.draft.copyWith(note: text.isEmpty ? null : text),
        failure: noteRefused ? null : failure,
      ),
    );
  }

  /// "Confirmar agendamento".
  Future<BookingConfirm> confirm() async {
    final before = state;
    if (isClosed || before is! BookingReady || before.submitting) {
      return BookingConfirm.ignored;
    }
    final start = before.draft.start;
    if (start == null) return BookingConfirm.ignored;
    emit(before.copyWith(submitting: true, failure: null));
    final result = await _booking.book(before.draft);
    if (isClosed) return BookingConfirm.ignored;
    final AppFailure failure;
    switch (result) {
      case Success(:final value):
        emit(BookingState.done(outcome: value));
        return BookingConfirm.done;
      case Failure(failure: final reason):
        failure = reason;
    }
    final taken =
        failure is ConflictFailure &&
        failure.code == ConflictCodes.slotUnavailable;
    var nearest = const <ZonedDateTime>[];
    if (taken) {
      final found = await _availability.nearestSlots(before.draft, start);
      if (isClosed) return BookingConfirm.ignored;
      if (found case Success(:final value)) nearest = value;
    }
    // From what is on screen now, not from before the tap: nothing she
    // chose or wrote is lost.
    final current = state;
    if (current is! BookingReady) return BookingConfirm.ignored;
    final idle = current.copyWith(submitting: false);
    if (failure is UnauthenticatedFailure) {
      emit(idle);
      return BookingConfirm.needsSignIn;
    }
    final code = failure is ConflictFailure ? failure.code : null;
    switch (code) {
      case ConflictCodes.profileIncomplete:
        emit(idle);
        return BookingConfirm.needsProfile;
      case ConflictCodes.establishmentUnavailable:
        // The place stopped taking bookings: nothing here can go on.
        emit(BookingState.failure(failure));
        return BookingConfirm.failed;
      case ConflictCodes.serviceUnavailable:
        // The service left the place: she picks one again there (rule 14).
        final picker = _picker;
        emit(
          picker != null && current.servicePickedHere
              ? picker
              : BookingState.noServices(slug: slug, serviceLeft: true),
        );
        return BookingConfirm.choiceGone;
      case ConflictCodes.priceChanged:
        // The salon changed a price after the review: nothing was booked.
        // The review shows the prices of now and asks to confirm again,
        // with every choice and the note as they were (rules 13 and 14).
        final draft = await _withPricesOfNow(current.draft);
        if (isClosed) return BookingConfirm.ignored;
        final now = state;
        if (now is! BookingReady) return BookingConfirm.ignored;
        if (draft == null) {
          // A service left the place meanwhile: she picks again (rule 14).
          emit(BookingState.noServices(slug: slug, serviceLeft: true));
          return BookingConfirm.choiceGone;
        }
        emit(
          now.copyWith(
            submitting: false,
            draft: now.draft.copyWith(lines: draft.lines),
            failure: failure,
          ),
        );
        return BookingConfirm.priceChanged;
      case ConflictCodes.professionalUnavailable:
      case ConflictCodes.noPreferenceDisabled:
        final noPreference = code == ConflictCodes.noPreferenceDisabled;
        emit(_chooseAgain(idle, noPreferenceOff: noPreference));
        return BookingConfirm.choiceGone;
    }
    if (taken) {
      emit(
        idle.copyWith(
          step: BookingStep.unavailable,
          taken: start,
          draft: current.draft.copyWith(start: null),
          // The agenda changed: the calendar and the times load again.
          month: null,
          slots: null,
          alternatives: nearest,
        ),
      );
      return BookingConfirm.unavailable;
    }
    emit(idle.copyWith(failure: failure));
    return BookingConfirm.failed;
  }

  /// [draft] with each service as the place shows it now (its price, its
  /// option and add-ons by id), keeping who does it. Null when a service,
  /// option or add-on chosen is not there anymore. When the services cannot
  /// be read, [draft] as it is: the next confirmation is refused again and
  /// reads them once more.
  Future<BookingDraft?> _withPricesOfNow(BookingDraft draft) async {
    final List<Service> services;
    switch (await _places.getServices(draft.place.id)) {
      case Success(:final value):
        services = value;
      case Failure():
        return draft;
    }
    final lines = <BookingLine>[];
    for (final line in draft.lines) {
      final choice = line.choice;
      Service? fresh;
      for (final service in services) {
        if (service.id == choice.service.id) fresh = service;
      }
      if (fresh == null) return null;
      final found = fresh;
      final optionHolds =
          choice.optionId == null ||
          found.options.any((option) => option.id == choice.optionId);
      final addOnsHold = choice.addOnIds.every(
        (id) => found.addOns.any((addOn) => addOn.id == id),
      );
      if (!optionHolds || !addOnsHold) return null;
      lines.add(line.copyWith(choice: choice.copyWith(service: found)));
    }
    return draft.copyWith(lines: lines);
  }

  /// Back to the first "Com quem?" after a choice of who stopped holding:
  /// the time and the calendar depend on it, so they go (flow rule 14).
  BookingReady _chooseAgain(
    BookingReady from, {
    required bool noPreferenceOff,
  }) {
    final index = noPreferenceOff
        ? from.draft.lines.indexWhere((line) => line.professional == null)
        : 0;
    return from.copyWith(
      step: BookingStep.professional,
      lineIndex: index < 0 ? 0 : index,
      draft: from.draft.copyWith(start: null),
      month: null,
      day: null,
      slots: null,
      slotsFailure: null,
      alternatives: const [],
      taken: null,
      failure: null,
      noPreferenceAllowed: !noPreferenceOff && from.noPreferenceAllowed,
      notice: noPreferenceOff
          ? BookingNotice.noPreferenceOff
          : BookingNotice.professionalLeft,
    );
  }

  /// The professional the link chose, when she is among [candidates].
  Professional? _preselected(List<Professional> candidates) {
    for (final professional in candidates) {
      if (professional.id == professionalId) return professional;
    }
    return null;
  }

  Future<void> _openSchedule() async {
    final current = state;
    if (isClosed || current is! BookingReady || current.submitting) return;
    emit(
      current.copyWith(step: BookingStep.schedule, taken: null, failure: null),
    );
    if (current.month == null) await _loadMonth();
    final now = state;
    if (isClosed || now is! BookingReady) return;
    final day = now.day;
    if (day != null && now.slots == null && now.slotsFailure == null) {
      await _loadSlots(day);
    }
  }

  Future<void> _showMonth(int step) async {
    final current = state;
    if (isClosed ||
        current is! BookingReady ||
        current.monthLoading ||
        current.submitting) {
      return;
    }
    final month = current.month;
    if (month == null) return;
    if (!(step > 0 ? month.hasNext : month.hasPrevious)) return;
    await _loadMonth(step: step);
  }

  /// Loads the month [step] months from the one on the calendar; the month
  /// of the chosen day, or the current one of the place, when there is none.
  Future<void> _loadMonth({int step = 0}) async {
    final before = state;
    if (isClosed || before is! BookingReady) return;
    final shown = before.month;
    final int year;
    final int month;
    if (shown == null) {
      final anchor =
          before.day ??
          ZonedDateTime.fromUtc(
            _pendingDayUtc ?? _clock.nowUtc(),
            before.draft.place.timeZone,
          );
      year = anchor.year;
      month = anchor.month;
    } else {
      // DateTime rolls the month over the year.
      final target = DateTime.utc(shown.year, shown.month + step);
      year = target.year;
      month = target.month;
    }
    emit(before.copyWith(monthLoading: true, failure: null));
    final result = await _availability.daysWithSlots(
      before.draft,
      year: year,
      month: month,
    );
    if (isClosed) return;
    final current = state;
    if (current is! BookingReady) return;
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
    await _openPendingDay();
  }

  /// The day of the link, once its month is on the calendar: only when the
  /// agenda says it can be booked; otherwise the calendar opens with no day
  /// (flow rule 15). Once, whatever happens.
  Future<void> _openPendingDay() async {
    final pending = _pendingDayUtc;
    final current = state;
    if (pending == null || current is! BookingReady) return;
    final month = current.month;
    if (month == null) return;
    _pendingDayUtc = null;
    final day = ZonedDateTime.fromUtc(
      pending,
      current.draft.place.timeZone,
    ).startOfDay();
    if (current.day != null || current.draft.start != null) return;
    if (month.year != day.year || month.month != day.month) return;
    if (month.levelOf(day) == AvailabilityLevel.closed) return;
    await selectDay(day);
  }

  Future<void> _loadSlots(ZonedDateTime day) async {
    final before = state;
    if (isClosed || before is! BookingReady) return;
    final result = await _availability.slots(before.draft, day);
    if (isClosed) return;
    var alternatives = const <ZonedDateTime>[];
    if (result case Success(:final value) when value.isEmpty) {
      // A full day: what is closest to it.
      final nearest = await _availability.nearestSlots(before.draft, day);
      if (isClosed) return;
      if (nearest case Success(:final value)) alternatives = value;
    }
    final current = state;
    // She picked another day while this one loaded.
    if (current is! BookingReady || current.day != day) return;
    emit(switch (result) {
      Success(:final value) => current.copyWith(
        slots: value,
        slotsFailure: null,
        alternatives: alternatives,
      ),
      Failure(:final failure) => current.copyWith(slotsFailure: failure),
    });
  }
}
