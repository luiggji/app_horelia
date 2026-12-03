import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';
import 'package:horelia_negocios/features/booking_rules/ui/view_models/booking_rules_state.dart';

import '../booking_rules_fixtures.dart';

void main() {
  group('RulesForm', () {
    test('as saved: nothing changed, the advance is not the default', () {
      final form = RulesForm.of(bookingRules());
      expect(form.dirty, isFalse);
      expect(form.canEdit, isTrue);
      expect(form.isDefault(BookingRule.minAdvance), isFalse);
      expect(form.isDefault(BookingRule.horizon), isTrue);
      expect(form.isDefault(BookingRule.noPreference), isTrue);
      expect(form.outOfRange, isEmpty);
    });

    test('a value out of the limits, or no number, is out of range', () {
      final form = RulesForm.of(bookingRules()).copyWith(
        numbers: {
          ...RulesForm.of(bookingRules()).numbers,
          BookingRule.horizon: 400,
          BookingRule.slotStep: null,
        },
        noPreference: false,
      );
      expect(form.outOfRange, {BookingRule.horizon, BookingRule.slotStep});
      expect(form.changed, [
        BookingRule.horizon,
        BookingRule.slotStep,
        BookingRule.noPreference,
      ]);
      // A field without a number keeps the saved value.
      expect(form.values.slotStepMinutes, 30);
      expect(form.values.horizonDays, 400);
      expect(form.values.noPreferenceEnabled, isFalse);
      expect(form.isDefault(BookingRule.noPreference), isFalse);
    });

    test('a rule without a limit is not checked here', () {
      const rules = BookingRules(
        canEdit: true,
        values: defaultRules,
        defaults: defaultRules,
        limits: {},
      );
      final form = RulesForm.of(rules).copyWith(
        numbers: {...RulesForm.of(rules).numbers, BookingRule.horizon: 9999},
      );
      expect(form.outOfRange, isEmpty);
    });
  });
}
