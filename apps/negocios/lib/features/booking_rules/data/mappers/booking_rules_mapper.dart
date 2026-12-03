import 'package:horelia_negocios/features/booking_rules/data/models/booking_rules_dto.dart';
import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';

/// Between the answers of the database and the rules of the screen.
abstract final class BookingRulesMapper {
  /// The defaults of spec 005 (Q8), used only when the answer lacks one.
  static const BookingRuleValues fallback = BookingRuleValues(
    minAdvanceMinutes: 30,
    horizonDays: 60,
    slotStepMinutes: 30,
    freeCancelHours: 24,
    lateToleranceMinutes: 15,
    maxFutureBookingsPerClient: 3,
    noPreferenceEnabled: true,
  );

  static BookingRuleValues values(
    BookingRuleValuesDto dto, {
    BookingRuleValues orElse = fallback,
  }) => BookingRuleValues(
    minAdvanceMinutes: dto.minAdvanceMinutes ?? orElse.minAdvanceMinutes,
    horizonDays: dto.horizonDays ?? orElse.horizonDays,
    slotStepMinutes: dto.slotStepMinutes ?? orElse.slotStepMinutes,
    freeCancelHours: dto.freeCancelHours ?? orElse.freeCancelHours,
    lateToleranceMinutes:
        dto.lateToleranceMinutes ?? orElse.lateToleranceMinutes,
    maxFutureBookingsPerClient:
        dto.maxFutureBookingsPerClient ?? orElse.maxFutureBookingsPerClient,
    noPreferenceEnabled: dto.noPreferenceEnabled ?? orElse.noPreferenceEnabled,
  );

  static BookingRules rules(BookingRulesDto dto) {
    final defaults = values(dto.defaults);
    return BookingRules(
      canEdit: dto.canEdit,
      values: values(dto.rules, orElse: defaults),
      defaults: defaults,
      limits: {
        for (final rule in BookingRule.numeric)
          if (dto.limits[rule.key] case (final min, final max))
            rule: RuleRange(min, max),
      },
    );
  }

  /// `p_rules`: only [rules], by their database names.
  static Map<String, Object> changes(
    BookingRuleValues values,
    Iterable<BookingRule> rules,
  ) => {
    for (final rule in rules)
      rule.key: rule.isNumeric
          ? values.numberOf(rule)
          : values.noPreferenceEnabled,
  };
}
