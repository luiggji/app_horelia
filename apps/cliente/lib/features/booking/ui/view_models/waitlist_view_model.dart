import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_state.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/get_active_channels.dart';
import 'package:horelia_core/horelia_core.dart';

/// Joining the waitlist of a day with no free time (CLI-36): the same
/// services, on the days and parts of the day that work for the client.
class WaitlistViewModel extends Cubit<WaitlistState> {
  WaitlistViewModel(
    this._places,
    this._availability,
    this._booking, {
    required this.slug,
    required this.serviceCodes,
    required this.dayUtc,
    this.professionalId,
    this._activeChannels,
  }) : super(const WaitlistState.initial());

  final PlaceRepository _places;
  final AvailabilityRepository _availability;
  final BookingRepository _booking;

  /// The channels she really gets her notices by (`GetActiveChannels`,
  /// spec 006, FR-037); without it the screen keeps the words of spec 002.
  final ActiveChannels? _activeChannels;

  /// The place, as in `/places/<slug>`.
  final String slug;

  /// One `ServiceChoice.code` for each service she wants.
  final List<String> serviceCodes;

  /// The day she wanted, at any instant of it.
  final DateTime dayUtc;

  /// Who she chose for the services she does; null for anyone.
  final String? professionalId;

  /// How many open days before and after the one she wanted are offered.
  static const int _before = 1;
  static const int _after = 2;

  /// Loads the place, the services of the link and the days to offer, also
  /// to try again.
  Future<void> load() async {
    if (isClosed) return;
    emit(const WaitlistState.loading());
    final Place place;
    switch (await _places.getPlace(slug)) {
      case Success(:final value):
        place = value;
      case Failure(:final failure):
        if (!isClosed) emit(WaitlistState.failure(failure));
        return;
    }
    if (isClosed) return;
    final List<Service> services;
    switch (await _places.getServices(place.id)) {
      case Success(:final value):
        services = value;
      case Failure(:final failure):
        if (!isClosed) emit(WaitlistState.failure(failure));
        return;
    }
    if (isClosed) return;
    // As in the booking: only services that exist, with nothing left to
    // choose.
    final choices = [
      for (final code in serviceCodes)
        if (ServiceChoice.fromCode(code, services) case final choice?
            when choice.isComplete)
          choice,
    ];
    if (choices.isEmpty) {
      emit(WaitlistState.noServices(slug: slug));
      return;
    }
    Professional? professional;
    if (professionalId != null) {
      switch (await _places.getTeam(place.id)) {
        case Success(:final value):
          for (final member in value) {
            if (member.id == professionalId) professional = member;
          }
        case Failure(:final failure):
          if (!isClosed) emit(WaitlistState.failure(failure));
          return;
      }
      if (isClosed) return;
    }
    final draft = BookingDraft(
      place: place,
      lines: [
        for (final choice in choices)
          BookingLine(
            choice: choice,
            professional:
                professional != null &&
                    professional.serviceIds.contains(choice.service.id)
                ? professional
                : null,
          ),
      ],
    );
    final day = ZonedDateTime.fromUtc(dayUtc, place.timeZone).startOfDay();
    // The channels, at the same time as the month.
    final channels = _channels();
    final MonthAvailability month;
    switch (await _availability.daysWithSlots(
      draft,
      year: day.year,
      month: day.month,
    )) {
      case Success(:final value):
        month = value;
      case Failure(:final failure):
        if (!isClosed) emit(WaitlistState.failure(failure));
        return;
    }
    if (isClosed) return;
    // The agenda says which days can be booked at all.
    if (month.levelOf(day) == AvailabilityLevel.closed) {
      emit(
        WaitlistState.dayUnavailable(
          slug: slug,
          services: [for (final choice in choices) choice.code],
          professionalId: professional?.id,
        ),
      );
      return;
    }
    final on = await channels;
    if (isClosed) return;
    emit(
      WaitlistState.ready(
        draft: draft,
        dayOptions: _options(month, day),
        days: [day],
        periods: const [DayPart.morning, DayPart.afternoon],
        channels: on,
      ),
    );
  }

  /// The channels that are on. When they do not load, only the list of the
  /// app, which is always on: the screen never promises another one.
  Future<NotificationChannels?> _channels() async {
    final activeChannels = _activeChannels;
    if (activeChannels == null) return null;
    return switch (await activeChannels()) {
      Success(:final value) => value,
      Failure() => const NotificationChannels(),
    };
  }

  /// Marks or unmarks a day.
  void toggleDay(ZonedDateTime day) {
    final current = state;
    if (isClosed || current is! WaitlistReady || current.submitting) return;
    final days = [...current.days];
    if (!days.remove(day)) days.add(day);
    emit(current.copyWith(days: days, failure: null));
  }

  /// Marks or unmarks a part of the day.
  void togglePeriod(DayPart period) {
    final current = state;
    if (isClosed || current is! WaitlistReady || current.submitting) return;
    final periods = [...current.periods];
    if (!periods.remove(period)) periods.add(period);
    emit(current.copyWith(periods: periods, failure: null));
  }

  /// "Entrar na lista de espera".
  Future<WaitlistJoin> join() async {
    final before = state;
    if (isClosed ||
        before is! WaitlistReady ||
        before.submitting ||
        !before.canJoin) {
      return WaitlistJoin.ignored;
    }
    emit(before.copyWith(submitting: true, failure: null));
    final result = await _booking.joinWaitlist(
      WaitlistRequest(
        draft: before.draft,
        days: before.days,
        periods: before.periods,
      ),
    );
    if (isClosed) return WaitlistJoin.ignored;
    // From what is on screen now, not from before the tap.
    final current = state;
    if (current is! WaitlistReady) return WaitlistJoin.ignored;
    switch (result) {
      case Success():
        emit(const WaitlistState.done());
        return WaitlistJoin.done;
      case Failure(failure: UnauthenticatedFailure()):
        emit(current.copyWith(submitting: false));
        return WaitlistJoin.needsSignIn;
      case Failure(
        failure: ConflictFailure(code: ConflictCodes.profileIncomplete),
      ):
        emit(current.copyWith(submitting: false));
        return WaitlistJoin.needsProfile;
      case Failure(:final failure):
        emit(current.copyWith(submitting: false, failure: failure));
        return WaitlistJoin.failed;
    }
  }

  /// [day] and the open days of [month] around it, in order.
  static List<ZonedDateTime> _options(
    MonthAvailability month,
    ZonedDateTime day,
  ) {
    final open = [
      for (final entry in month.days)
        if (entry.level != AvailabilityLevel.closed) entry.day,
    ];
    final before = [
      for (final other in open)
        if (other.isBefore(day)) other,
    ];
    final after = [
      for (final other in open)
        if (other.isAfter(day)) other,
    ];
    return [
      ...before.skip(before.length > _before ? before.length - _before : 0),
      day,
      ...after.take(_after),
    ];
  }
}
