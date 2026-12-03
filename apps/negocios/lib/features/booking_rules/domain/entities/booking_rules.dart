import 'package:meta/meta.dart';

/// The seven booking rules of a salon (spec 009, US-094, FR-032), in the
/// order of NGW-13. [noPreference] is the only one that is not a number.
///
/// [key] is the stable name of the rule, the same the database uses in
/// `p_rules` and in the `detail` of a refusal.
enum BookingRule {
  minAdvance('min_advance_minutes'),
  horizon('horizon_days'),
  slotStep('slot_step_minutes'),
  freeCancel('free_cancel_hours'),
  lateTolerance('late_tolerance_minutes'),
  maxFutureBookings('max_future_bookings_per_client'),
  noPreference('no_preference_enabled');

  BookingRule(this.key);

  final String key;

  /// The rule named [key], or null.
  static BookingRule? byKey(String? key) {
    for (final rule in values) {
      if (rule.key == key) return rule;
    }
    return null;
  }

  /// The six rules that hold a whole number.
  static const List<BookingRule> numeric = [
    minAdvance,
    horizon,
    slotStep,
    freeCancel,
    lateTolerance,
    maxFutureBookings,
  ];

  bool get isNumeric => this != noPreference;
}

/// A range the database accepts, both ends included.
@immutable
class RuleRange {
  const RuleRange(this.min, this.max);

  final int min;
  final int max;

  bool contains(int value) => value >= min && value <= max;

  @override
  bool operator ==(Object other) =>
      other is RuleRange && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);
}

/// The values of the seven rules, as the database keeps them: minutes,
/// days, hours and a count.
@immutable
class BookingRuleValues {
  const BookingRuleValues({
    required this.minAdvanceMinutes,
    required this.horizonDays,
    required this.slotStepMinutes,
    required this.freeCancelHours,
    required this.lateToleranceMinutes,
    required this.maxFutureBookingsPerClient,
    required this.noPreferenceEnabled,
  });

  final int minAdvanceMinutes;
  final int horizonDays;
  final int slotStepMinutes;
  final int freeCancelHours;
  final int lateToleranceMinutes;
  final int maxFutureBookingsPerClient;
  final bool noPreferenceEnabled;

  /// The number of a [BookingRule.numeric] rule.
  int numberOf(BookingRule rule) => switch (rule) {
    BookingRule.minAdvance => minAdvanceMinutes,
    BookingRule.horizon => horizonDays,
    BookingRule.slotStep => slotStepMinutes,
    BookingRule.freeCancel => freeCancelHours,
    BookingRule.lateTolerance => lateToleranceMinutes,
    BookingRule.maxFutureBookings => maxFutureBookingsPerClient,
    BookingRule.noPreference => throw ArgumentError.value(rule),
  };

  /// These values with [rule] set to [value].
  BookingRuleValues withNumber(BookingRule rule, int value) =>
      BookingRuleValues(
        minAdvanceMinutes: rule == BookingRule.minAdvance
            ? value
            : minAdvanceMinutes,
        horizonDays: rule == BookingRule.horizon ? value : horizonDays,
        slotStepMinutes: rule == BookingRule.slotStep ? value : slotStepMinutes,
        freeCancelHours: rule == BookingRule.freeCancel
            ? value
            : freeCancelHours,
        lateToleranceMinutes: rule == BookingRule.lateTolerance
            ? value
            : lateToleranceMinutes,
        maxFutureBookingsPerClient: rule == BookingRule.maxFutureBookings
            ? value
            : maxFutureBookingsPerClient,
        noPreferenceEnabled: noPreferenceEnabled,
      );

  /// These values with "sem preferência" on or off.
  BookingRuleValues withNoPreference({required bool enabled}) =>
      BookingRuleValues(
        minAdvanceMinutes: minAdvanceMinutes,
        horizonDays: horizonDays,
        slotStepMinutes: slotStepMinutes,
        freeCancelHours: freeCancelHours,
        lateToleranceMinutes: lateToleranceMinutes,
        maxFutureBookingsPerClient: maxFutureBookingsPerClient,
        noPreferenceEnabled: enabled,
      );

  /// Whether [rule] holds the same value here and in [other].
  bool sameAs(BookingRuleValues other, BookingRule rule) => rule.isNumeric
      ? numberOf(rule) == other.numberOf(rule)
      : noPreferenceEnabled == other.noPreferenceEnabled;

  /// The rules whose value differs from [other], in the order of the screen.
  List<BookingRule> changedFrom(BookingRuleValues other) => [
    for (final rule in BookingRule.values)
      if (!sameAs(other, rule)) rule,
  ];

  @override
  bool operator ==(Object other) =>
      other is BookingRuleValues &&
      changedFrom(other).isEmpty &&
      other.noPreferenceEnabled == noPreferenceEnabled;

  @override
  int get hashCode => Object.hash(
    minAdvanceMinutes,
    horizonDays,
    slotStepMinutes,
    freeCancelHours,
    lateToleranceMinutes,
    maxFutureBookingsPerClient,
    noPreferenceEnabled,
  );
}

/// What `get_booking_rules` says: the rules of the salon, the defaults of
/// Horélia, the limits the database applies and whether she may change
/// them (`can_edit`). The limits come from the database, never from the
/// app (rule 17).
@immutable
class BookingRules {
  const BookingRules({
    required this.canEdit,
    required this.values,
    required this.defaults,
    required this.limits,
  });

  final bool canEdit;
  final BookingRuleValues values;
  final BookingRuleValues defaults;

  /// The range of each numeric rule; a rule missing here is not checked
  /// before saving (the database still refuses it).
  final Map<BookingRule, RuleRange> limits;

  BookingRules withValues(BookingRuleValues values) => BookingRules(
    canEdit: canEdit,
    values: values,
    defaults: defaults,
    limits: limits,
  );

  @override
  bool operator ==(Object other) =>
      other is BookingRules &&
      other.canEdit == canEdit &&
      other.values == values &&
      other.defaults == defaults &&
      other.limits.length == limits.length &&
      limits.entries.every((entry) => other.limits[entry.key] == entry.value);

  @override
  int get hashCode => Object.hash(
    canEdit,
    values,
    defaults,
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in limits.entries)
        Object.hash(key, value),
    ]),
  );
}
