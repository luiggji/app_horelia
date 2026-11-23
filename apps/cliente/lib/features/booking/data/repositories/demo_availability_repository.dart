import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_availability.dart';
import 'package:horelia_cliente/demo/demo_place_details.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [AvailabilityRepository] of the demonstration: the times of the places
/// ([DemoAvailability]) without what the appointments in memory already take
/// from each professional, the same memory Agendamentos and the booking
/// read. It plays the part of the agenda, so what is free and what is
/// "closest" is decided here and not in the screens.
class DemoAvailabilityRepository implements AvailabilityRepository {
  DemoAvailabilityRepository(this._demo, this._appointments);

  final DemoController _demo;
  final DemoAppointmentsRepository _appointments;

  /// How many days back a full day looks for a free time.
  static const int _daysBack = 3;

  DateTime get _now => _demo.clock.nowUtc();

  /// What each service of [draft] needs from the agenda: the professional
  /// she chose or, with no preference, everyone of the team who does it, in
  /// the order of the team. A place with no team known keeps its own agenda.
  static List<DemoSeat> seatsOf(BookingDraft draft) {
    final team =
        DemoPlaceProfiles.byId(draft.place.id)?.team ??
        const <DemoProfessional>[];
    final seats = <DemoSeat>[];
    // The services follow one another, from the start of the first.
    var offset = Duration.zero;
    for (final line in draft.lines) {
      final minutes = line.choice.durationMinutes;
      seats.add((
        offset: offset,
        minutes: minutes,
        professionalIds: switch (line.professional) {
          final chosen? => [chosen.id],
          null => [
            for (final member in team)
              if (member.serviceIds.contains(line.choice.service.id)) member.id,
          ],
        },
      ));
      offset += Duration(minutes: minutes);
    }
    return seats;
  }

  /// Who attends each service of [draft] at its start, with what [booked]
  /// already takes: null for the agenda of the place. Null when the time is
  /// not free for every service.
  static List<String?>? assign(
    BookingDraft draft,
    Iterable<Appointment> booked, {
    required DateTime nowUtc,
  }) {
    final start = draft.start;
    if (start == null) return null;
    return DemoAvailability.assign(
      start,
      seatsOf(draft),
      nowUtc: nowUtc,
      placeId: draft.place.id,
      booked: booked,
    );
  }

  List<ZonedDateTime> _free(BookingDraft draft, ZonedDateTime day) =>
      DemoAvailability.freeSlots(
        day.startOfDay(),
        _now,
        placeId: draft.place.id,
        seats: seatsOf(draft),
        booked: _appointments.booked,
      );

  @override
  Future<Result<MonthAvailability>> daysWithSlots(
    BookingDraft draft, {
    required int year,
    required int month,
  }) => _demo.respond(
    () => DemoAvailability.month(
      draft.place.timeZone,
      _now,
      year: year,
      month: month,
      free: (day) => _free(draft, day),
    ),
  );

  @override
  Future<Result<List<ZonedDateTime>>> slots(
    BookingDraft draft,
    ZonedDateTime day,
  ) => _demo.respond(() => _free(draft, day));

  @override
  Future<Result<List<ZonedDateTime>>> nearestSlots(
    BookingDraft draft,
    ZonedDateTime around, {
    int limit = 3,
  }) => _demo.respond(() => _nearest(draft, around, limit));

  List<ZonedDateTime> _nearest(
    BookingDraft draft,
    ZonedDateTime around,
    int limit,
  ) {
    final day = around.startOfDay();
    final found = <ZonedDateTime>[];
    // The same day first: the two times closest to the one she wanted.
    final sameDay = [
      for (final slot in _free(draft, day))
        if (slot != around) slot,
    ]..sort((a, b) => _distance(a, around).compareTo(_distance(b, around)));
    found.addAll(sameDay.take(limit - 1));
    // A full day also offers the closest day before it.
    if (found.isEmpty) {
      for (var back = 1; back <= _daysBack; back++) {
        final slots = _free(draft, day.plusDays(-back));
        if (slots.isNotEmpty) {
          found.add(_sameClock(slots, around) ?? slots.first);
          break;
        }
      }
    }
    // Then one time for each of the next days: the same hour when it is free.
    for (
      var ahead = 1;
      found.length < limit && ahead <= DemoAvailability.horizonDays;
      ahead++
    ) {
      final slots = _free(draft, day.plusDays(ahead));
      if (slots.isEmpty) continue;
      found.add(_sameClock(slots, around) ?? slots.first);
    }
    return found..sort((a, b) => a.compareTo(b));
  }

  static Duration _distance(ZonedDateTime a, ZonedDateTime b) =>
      a.utc.difference(b.utc).abs();

  /// The one of [slots] at the hour and minute of [around], if any.
  static ZonedDateTime? _sameClock(
    List<ZonedDateTime> slots,
    ZonedDateTime around,
  ) {
    for (final slot in slots) {
      if (slot.hour == around.hour && slot.minute == around.minute) {
        return slot;
      }
    }
    return null;
  }
}
