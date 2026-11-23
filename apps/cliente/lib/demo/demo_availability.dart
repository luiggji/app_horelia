import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_core/horelia_core.dart';

/// The free times of the demonstration places (spec 002, data-model.md,
/// "Horário de demonstração"), relative to today so the calendar never looks
/// old. The same for every place, as on the V2 screens: closed on Sundays,
/// few times today and every eighth day, and a full day three days ahead.
abstract final class DemoAvailability {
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

  /// How free [day] is.
  static AvailabilityLevel level(ZonedDateTime day, DateTime nowUtc) {
    if (!isOpen(day, nowUtc)) return AvailabilityLevel.closed;
    final free = slots(day, nowUtc).length;
    if (free == 0) return AvailabilityLevel.full;
    return free <= _few.length
        ? AvailabilityLevel.few
        : AvailabilityLevel.available;
  }

  /// The calendar of [month] of [year], seen from [nowUtc] in [zone].
  static MonthAvailability month(
    EstablishmentTimeZone zone,
    DateTime nowUtc, {
    required int year,
    required int month,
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
          DayAvailability(day: day, level: level(day, nowUtc)),
      ],
      hasPrevious: !isCurrent && days.first.isAfter(today),
      hasNext: !isLast && days.last.isBefore(last),
    );
  }
}
