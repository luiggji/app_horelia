import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/data/models/availability_dto.dart';
import 'package:horelia_cliente/features/booking/data/models/json_fields.dart';
import 'package:horelia_core/horelia_core.dart';

/// Turns the answers of the free times into entities. The days are days of
/// the calendar of the place and the times are instants in UTC: both are
/// read in the time zone of the place, never in the one of the device.
abstract final class AvailabilityMapper {
  /// The month of the calendar of CLI-31 and CLI-43.
  static MonthAvailability toMonth(
    AvailabilityMonthDto dto,
    EstablishmentTimeZone zone,
  ) => MonthAvailability(
    year: dto.year,
    month: dto.month,
    today: day(dto.today, zone),
    hasPrevious: dto.hasPrevious,
    hasNext: dto.hasNext,
    days: [
      for (final entry in dto.days)
        DayAvailability(day: day(entry.date, zone), level: level(entry.level)),
    ],
  );

  /// The free times, in order, in the time zone of the place.
  static List<ZonedDateTime> toSlots(SlotsDto dto, EstablishmentTimeZone zone) {
    final slots = [
      for (final slot in dto.slots) ZonedDateTime.fromUtc(slot, zone),
    ]..sort();
    return slots;
  }

  /// The zone the answer brings ([name]); [known], the zone of the place
  /// already read, when it brings none. An unknown name breaks the
  /// contract.
  static EstablishmentTimeZone zoneOf(
    String? name,
    EstablishmentTimeZone known,
  ) {
    if (name == null) return known;
    return switch (EstablishmentTimeZone.parse(name)) {
      Success(:final value) => value,
      Failure() => throw FormatException('unknown time zone $name'),
    };
  }

  /// A day of the calendar of the place (midnight UTC of its date) as its
  /// first instant in [zone].
  static ZonedDateTime day(DateTime date, EstablishmentTimeZone zone) =>
      ZonedDateTime.local(zone, date.year, date.month, date.day);

  /// [day] as the `date` parameter of the functions: its date in the place.
  static String dateParam(ZonedDateTime day) =>
      JsonFields.formatDate(day.year, day.month, day.day);

  /// A level of the month; an unknown one reads as closed, so nothing is
  /// offered that the agenda did not say is free.
  static AvailabilityLevel level(String value) => switch (value) {
    'available' => AvailabilityLevel.available,
    'few' => AvailabilityLevel.few,
    'full' => AvailabilityLevel.full,
    _ => AvailabilityLevel.closed,
  };
}
