import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';

import '../booking_rules_fixtures.dart';

void main() {
  group('BookingRule', () {
    test('the six numbers and the switch, by their keys', () {
      expect(BookingRule.numeric, hasLength(6));
      expect(BookingRule.noPreference.isNumeric, isFalse);
      expect(BookingRule.byKey('horizon_days'), BookingRule.horizon);
      expect(BookingRule.byKey('nope'), isNull);
      expect(BookingRule.byKey(null), isNull);
    });
  });

  group('RuleRange', () {
    test('both ends are inside', () {
      const range = RuleRange(1, 365);
      expect(range.contains(1), isTrue);
      expect(range.contains(365), isTrue);
      expect(range.contains(0), isFalse);
      expect(range.contains(400), isFalse);
      expect(range, const RuleRange(1, 365));
      expect(range.hashCode, const RuleRange(1, 365).hashCode);
    });
  });

  group('BookingRuleValues', () {
    test('each number is read and set alone', () {
      for (final rule in BookingRule.numeric) {
        final changed = defaultRules.withNumber(rule, 7);
        expect(changed.numberOf(rule), 7);
        expect(changed.changedFrom(defaultRules), [rule]);
      }
      expect(
        () => defaultRules.numberOf(BookingRule.noPreference),
        throwsArgumentError,
      );
    });

    test('the switch is set alone, and equal values are equal', () {
      final off = defaultRules.withNoPreference(enabled: false);
      expect(off.noPreferenceEnabled, isFalse);
      expect(off.changedFrom(defaultRules), [BookingRule.noPreference]);
      expect(off == defaultRules, isFalse);
      expect(off.withNoPreference(enabled: true), defaultRules);
      expect(
        off.withNoPreference(enabled: true).hashCode,
        defaultRules.hashCode,
      );
    });

    test('rules with new values keep the rest', () {
      final rules = bookingRules();
      final next = rules.withValues(defaultRules);
      expect(next.values, defaultRules);
      expect(next.canEdit, rules.canEdit);
      expect(next.limits, rules.limits);
      expect(next == rules, isFalse);
      expect(bookingRules(), bookingRules());
      expect(bookingRules().hashCode, bookingRules().hashCode);
      expect(
        BookingRules(
          canEdit: true,
          values: rules.values,
          defaults: defaultRules,
          limits: const {},
        ),
        isNot(rules),
      );
    });
  });
}
