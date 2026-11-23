import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'day_availability.freezed.dart';

/// How free a day is (DS-06, "Situação do horário e vagas").
enum AvailabilityLevel {
  /// There are free times.
  available,

  /// Few times left.
  few,

  /// Every time is taken.
  full,

  /// A day that is gone, beyond the booking horizon or when the place is
  /// closed.
  closed,
}

/// How free one day of the calendar is.
@freezed
abstract class DayAvailability with _$DayAvailability {
  const factory DayAvailability({
    /// The first instant of the day, in the time zone of the place.
    required ZonedDateTime day,
    required AvailabilityLevel level,
  }) = _DayAvailability;
}

/// A month of the calendar of CLI-31 and CLI-43, as the back end sees it.
@freezed
abstract class MonthAvailability with _$MonthAvailability {
  const factory MonthAvailability({
    required int year,

    /// From 1 to 12.
    required int month,

    /// One entry per day of the month, in order.
    required List<DayAvailability> days,

    /// Today, in the time zone of the place.
    required ZonedDateTime today,

    /// Whether the month before still has days to book.
    required bool hasPrevious,

    /// Whether the month after is within the booking horizon.
    required bool hasNext,
  }) = _MonthAvailability;

  const MonthAvailability._();

  /// How free [day] is; closed when this month does not have it.
  AvailabilityLevel levelOf(ZonedDateTime day) {
    for (final entry in days) {
      if (entry.day == day) return entry.level;
    }
    return AvailabilityLevel.closed;
  }
}
