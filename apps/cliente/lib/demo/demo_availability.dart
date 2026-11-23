import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_core/horelia_core.dart';

/// One service a time has to fit in the agenda: how long after the first
/// service it starts, how long it lasts and who can do it, in the order the
/// place prefers. With nobody in `professionalIds`, it takes the agenda of
/// the place itself.
typedef DemoSeat = ({
  Duration offset,
  int minutes,
  List<String> professionalIds,
});

/// The free times of the demonstration places (spec 002, data-model.md,
/// "Horário de demonstração"), relative to today so the calendar never looks
/// old. The same for every place, as on the V2 screens: closed on Sundays,
/// few times today and every eighth day, and a full day three days ahead.
///
/// The agenda of each professional comes from the appointments in memory
/// (owner, 23/11/2026): what is still to come takes her time, so a booked
/// time leaves her free times, and cancelling or rescheduling gives it back.
/// Other clients, never shown, already took part of today, a different part
/// for each professional, so the team and the place cards do not all show
/// the same next time (CLI-12, CLI-22, CLI-50).
abstract final class DemoAvailability {
  /// What other clients took today, by professional, as hour, minute and
  /// minutes in the time zone of the place.
  static const Map<String, List<(int, int, int)>> _othersToday = {
    // The morning: free next in the afternoon.
    'pro-ana-paula': [(9, 0, 180)],
    'pro-bianca': [(9, 0, 180)],
    'pro-juliana': [(9, 0, 180)],
    'pro-carla': [(9, 0, 180)],
    // The whole day: free next tomorrow morning.
    'pro-carol': [(9, 0, 600)],
    'pro-iris': [(9, 0, 600)],
  };

  /// How far ahead a time can be booked.
  static const int horizonDays = 60;

  /// How long before a time it can still be picked.
  static const Duration minimumAdvance = Duration(minutes: 30);

  static const List<(int, int)> _regular = [
    (9, 0),
    (10, 30),
    (11, 0),
    (14, 0),
    (15, 30),
    (16, 30),
  ];
  static const List<(int, int)> _few = [(11, 0), (16, 30)];

  /// Whole days from today to [day]; negative for a day that is gone.
  static int daysAhead(ZonedDateTime day, DateTime nowUtc) {
    final today = ZonedDateTime.fromUtc(nowUtc, day.zone).startOfDay();
    // A day with a clock change has 23 or 25 hours, so the hours are rounded.
    return (day.startOfDay().utc.difference(today.utc).inHours / 24).round();
  }

  /// Whether [day] can be booked at all: not gone, within the horizon and
  /// not a Sunday.
  static bool isOpen(ZonedDateTime day, DateTime nowUtc) {
    final ahead = daysAhead(day, nowUtc);
    return ahead >= 0 && ahead <= horizonDays && day.weekday != DateTime.sunday;
  }

  /// The free times of [day], in order; none on a closed or full day.
  static List<ZonedDateTime> slots(ZonedDateTime day, DateTime nowUtc) {
    if (!isOpen(day, nowUtc)) return const [];
    final ahead = daysAhead(day, nowUtc);
    if (ahead == 3) return const [];
    final times = ahead % 8 == 0 ? _few : _regular;
    final earliest = nowUtc.add(minimumAdvance);
    return [
      for (final (hour, minute) in times)
        ZonedDateTime.local(
          day.zone,
          day.year,
          day.month,
          day.day,
          hour,
          minute,
        ),
    ].where((slot) => slot.utc.isAfter(earliest)).toList();
  }

  /// The times of [day] when every one of [seats] fits the agenda at
  /// [placeId], with what [booked] already takes.
  static List<ZonedDateTime> freeSlots(
    ZonedDateTime day,
    DateTime nowUtc, {
    required String placeId,
    required List<DemoSeat> seats,
    required Iterable<Appointment> booked,
  }) {
    final agenda = _Agenda(booked, nowUtc, day.zone);
    return [
      for (final slot in slots(day, nowUtc))
        if (agenda.fit(slot, seats, placeId) != null) slot,
    ];
  }

  /// Who takes each of [seats] when the first starts at [start], seen from
  /// [nowUtc]: the first of its professionals free for the whole service,
  /// or null for the agenda of the place. Null when one of them has nobody
  /// free.
  static List<String?>? assign(
    ZonedDateTime start,
    List<DemoSeat> seats, {
    required DateTime nowUtc,
    required String placeId,
    required Iterable<Appointment> booked,
  }) => _Agenda(booked, nowUtc, start.zone).fit(start, seats, placeId);

  /// The first time, from [nowUtc] to the horizon, when [professionalId] is
  /// free for [minutes] at [placeId], with what [booked] already takes; null
  /// when she has none. Booking that time makes the next one the first.
  static ZonedDateTime? nextFree(
    EstablishmentTimeZone zone,
    DateTime nowUtc, {
    required String placeId,
    required String professionalId,
    required int minutes,
    required Iterable<Appointment> booked,
  }) {
    final agenda = _Agenda(booked, nowUtc, zone);
    final seats = <DemoSeat>[
      (
        offset: Duration.zero,
        minutes: minutes,
        professionalIds: [professionalId],
      ),
    ];
    final today = ZonedDateTime.fromUtc(nowUtc, zone).startOfDay();
    for (var ahead = 0; ahead <= horizonDays; ahead++) {
      for (final slot in slots(today.plusDays(ahead), nowUtc)) {
        if (agenda.fit(slot, seats, placeId) != null) return slot;
      }
    }
    return null;
  }

  /// How free [day] is, with [free] giving its free times; the times of the
  /// place when null.
  static AvailabilityLevel level(
    ZonedDateTime day,
    DateTime nowUtc, {
    List<ZonedDateTime> Function(ZonedDateTime day)? free,
  }) {
    if (!isOpen(day, nowUtc)) return AvailabilityLevel.closed;
    final count = (free ?? (day) => slots(day, nowUtc))(day).length;
    if (count == 0) return AvailabilityLevel.full;
    return count <= _few.length
        ? AvailabilityLevel.few
        : AvailabilityLevel.available;
  }

  /// The calendar of [month] of [year], seen from [nowUtc] in [zone], with
  /// [free] giving the free times of each day (see [level]).
  static MonthAvailability month(
    EstablishmentTimeZone zone,
    DateTime nowUtc, {
    required int year,
    required int month,
    List<ZonedDateTime> Function(ZonedDateTime day)? free,
  }) {
    final today = ZonedDateTime.fromUtc(nowUtc, zone).startOfDay();
    final last = today.plusDays(horizonDays);
    // Day 0 of the next month is the last day of this one.
    final count = DateTime.utc(year, month + 1, 0).day;
    final days = [
      for (var day = 1; day <= count; day++)
        ZonedDateTime.local(zone, year, month, day),
    ];
    final isCurrent = year == today.year && month == today.month;
    final isLast = year == last.year && month == last.month;
    return MonthAvailability(
      year: year,
      month: month,
      today: today,
      days: [
        for (final day in days)
          DayAvailability(
            day: day,
            level: level(day, nowUtc, free: free),
          ),
      ],
      hasPrevious: !isCurrent && days.first.isAfter(today),
      hasNext: !isLast && days.last.isBefore(last),
    );
  }
}

/// The time already taken, from the appointments still to come and from
/// what other clients took today: by professional, and by place for a
/// service nobody is known to do.
class _Agenda {
  _Agenda(
    Iterable<Appointment> booked,
    DateTime nowUtc,
    EstablishmentTimeZone zone,
  ) {
    final today = ZonedDateTime.fromUtc(nowUtc, zone);
    DemoAvailability._othersToday.forEach((id, taken) {
      for (final (hour, minute, minutes) in taken) {
        final from = ZonedDateTime.local(
          zone,
          today.year,
          today.month,
          today.day,
          hour,
          minute,
        ).utc;
        (_byProfessional[id] ??= []).add((
          from,
          from.add(Duration(minutes: minutes)),
        ));
      }
    });
    for (final appointment in booked) {
      if (!appointment.isUpcoming) continue;
      for (final service in appointment.services) {
        final from = service.start.utc;
        final busy = (
          from,
          from.add(Duration(minutes: service.durationMinutes)),
        );
        final id = service.professionalId;
        if (id == null) {
          (_byPlace[appointment.place.id] ??= []).add(busy);
        } else {
          (_byProfessional[id] ??= []).add(busy);
        }
      }
    }
  }

  final Map<String, List<(DateTime, DateTime)>> _byProfessional = {};
  final Map<String, List<(DateTime, DateTime)>> _byPlace = {};

  static bool _isFree(
    List<(DateTime, DateTime)>? busy,
    DateTime from,
    DateTime to,
  ) => !(busy ?? const []).any(
    (taken) => taken.$1.isBefore(to) && from.isBefore(taken.$2),
  );

  List<String?>? fit(
    ZonedDateTime start,
    List<DemoSeat> seats,
    String placeId,
  ) {
    final taken = <String?>[];
    for (final seat in seats) {
      final from = start.utc.add(seat.offset);
      final to = from.add(Duration(minutes: seat.minutes));
      if (seat.professionalIds.isEmpty) {
        if (!_isFree(_byPlace[placeId], from, to)) return null;
        taken.add(null);
        continue;
      }
      String? found;
      for (final id in seat.professionalIds) {
        if (_isFree(_byProfessional[id], from, to)) {
          found = id;
          break;
        }
      }
      if (found == null) return null;
      taken.add(found);
    }
    return taken;
  }
}
