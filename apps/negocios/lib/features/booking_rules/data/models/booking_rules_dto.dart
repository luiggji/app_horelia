import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';

part 'booking_rules_dto.freezed.dart';

/// The rules as the database names them (`establishment_booking_rules`),
/// read field by field: a value of the wrong type reads as missing.
@freezed
abstract class BookingRuleValuesDto with _$BookingRuleValuesDto {
  const factory BookingRuleValuesDto({
    int? minAdvanceMinutes,
    int? horizonDays,
    int? slotStepMinutes,
    int? freeCancelHours,
    int? lateToleranceMinutes,
    int? maxFutureBookingsPerClient,
    bool? noPreferenceEnabled,
  }) = _BookingRuleValuesDto;

  factory BookingRuleValuesDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    int? number(String key) {
      final value = map[key];
      return value is num ? value.toInt() : null;
    }

    final noPreference = map['no_preference_enabled'];
    return BookingRuleValuesDto(
      minAdvanceMinutes: number('min_advance_minutes'),
      horizonDays: number('horizon_days'),
      slotStepMinutes: number('slot_step_minutes'),
      freeCancelHours: number('free_cancel_hours'),
      lateToleranceMinutes: number('late_tolerance_minutes'),
      maxFutureBookingsPerClient: number('max_future_bookings_per_client'),
      noPreferenceEnabled: noPreference is bool ? noPreference : null,
    );
  }
}

/// The raw answer of `get_booking_rules` (contracts/rpc.md).
@freezed
abstract class BookingRulesDto with _$BookingRulesDto {
  const factory BookingRulesDto({
    required bool canEdit,
    required BookingRuleValuesDto rules,
    required BookingRuleValuesDto defaults,

    /// The database name of each rule and its `[min, max]`.
    @Default({}) Map<String, (int, int)> limits,
  }) = _BookingRulesDto;

  factory BookingRulesDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final limits = <String, (int, int)>{};
    for (final MapEntry(:key, :value) in JsonReader.map(
      map['limits'],
    ).entries) {
      final pair = JsonReader.list(value);
      if (pair.length == 2 && pair[0] is num && pair[1] is num) {
        limits[key] = ((pair[0]! as num).toInt(), (pair[1]! as num).toInt());
      }
    }
    return BookingRulesDto(
      canEdit: JsonReader.boolean(map['can_edit']),
      rules: BookingRuleValuesDto.fromJson(map['rules']),
      defaults: BookingRuleValuesDto.fromJson(map['defaults']),
      limits: limits,
    );
  }
}
