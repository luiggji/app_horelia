import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/booking/data/models/json_fields.dart';

part 'availability_dto.freezed.dart';

/// One day of `get_availability_month` (contracts/rpc-cliente.md).
@freezed
abstract class AvailabilityDayDto with _$AvailabilityDayDto {
  const factory AvailabilityDayDto({
    /// The day of the calendar of the place, as midnight UTC of that date.
    required DateTime date,

    /// `available`, `few`, `full` or `closed`.
    required String level,
  }) = _AvailabilityDayDto;

  factory AvailabilityDayDto.read(Map<String, Object?> json) =>
      AvailabilityDayDto(
        date: JsonFields.date(json, 'date'),
        level: JsonFields.text(json, 'level'),
      );
}

/// The answer of `get_availability_month` and `get_reschedule_month`.
@freezed
abstract class AvailabilityMonthDto with _$AvailabilityMonthDto {
  const factory AvailabilityMonthDto({
    required int year,
    required int month,

    /// Today in the place, as midnight UTC of that date.
    required DateTime today,
    required bool hasPrevious,
    required bool hasNext,
    required List<AvailabilityDayDto> days,

    /// The IANA zone of the place, when the answer brings it (the
    /// functions of a move do).
    String? timezone,
  }) = _AvailabilityMonthDto;

  factory AvailabilityMonthDto.read(Object? answer) {
    final json = JsonFields.object(answer);
    return AvailabilityMonthDto(
      year: JsonFields.integer(json, 'year'),
      month: JsonFields.integer(json, 'month'),
      today: JsonFields.date(json, 'today'),
      hasPrevious: JsonFields.flag(json, 'has_previous'),
      hasNext: JsonFields.flag(json, 'has_next'),
      days: [
        for (final day in JsonFields.objects(json, 'days'))
          AvailabilityDayDto.read(day),
      ],
      timezone: JsonFields.optionalText(json, 'timezone'),
    );
  }
}

/// The answer of `get_available_slots`, `get_nearest_slots` and
/// `get_reschedule_slots`: instants in UTC, in order.
@freezed
abstract class SlotsDto with _$SlotsDto {
  const factory SlotsDto({
    required List<DateTime> slots,

    /// The IANA zone of the place, when the answer brings it.
    String? timezone,
  }) = _SlotsDto;

  factory SlotsDto.read(Object? answer) {
    final json = JsonFields.object(answer);
    return SlotsDto(
      slots: [
        for (final slot in JsonFields.list(json, 'slots'))
          if (slot is String)
            JsonFields.parseInstant(slot, 'slot')
          else
            throw const FormatException('slot is not a text'),
      ],
      timezone: JsonFields.optionalText(json, 'timezone'),
    );
  }
}
