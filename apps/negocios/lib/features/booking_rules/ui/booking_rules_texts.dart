import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';

/// The words of NGW-13 for each rule: the name, the unit, the sentence of
/// what it does for the client (FR-033) and the value written short.
extension BookingRuleTexts on AppLocalizations {
  String ruleTitle(BookingRule rule) => switch (rule) {
    BookingRule.minAdvance => rulesMinAdvanceTitle,
    BookingRule.horizon => rulesHorizonTitle,
    BookingRule.slotStep => rulesSlotStepTitle,
    BookingRule.freeCancel => rulesFreeCancelTitle,
    BookingRule.lateTolerance => rulesLateToleranceTitle,
    BookingRule.maxFutureBookings => rulesMaxFutureTitle,
    BookingRule.noPreference => rulesNoPreferenceTitle,
  };

  /// The unit beside the field ("min", "dias").
  String ruleUnit(BookingRule rule) => switch (rule) {
    BookingRule.minAdvance ||
    BookingRule.slotStep ||
    BookingRule.lateTolerance => rulesUnitMinutes,
    BookingRule.horizon => rulesUnitDays,
    BookingRule.freeCancel => rulesUnitHours,
    BookingRule.maxFutureBookings ||
    BookingRule.noPreference => rulesUnitBookings,
  };

  /// "2 horas", "1 hora e 30 minutos", "45 minutos".
  String ruleDuration(int minutes) {
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (hours == 0) return rulesMinutes(rest);
    if (rest == 0) return rulesHours(hours);
    return rulesHoursAndMinutes(rulesHours(hours), rulesMinutes(rest));
  }

  /// The value of [rule] in [values], written short for "Padrão da
  /// Horélia" and the confirmation.
  String ruleValue(BookingRule rule, BookingRuleValues values) =>
      switch (rule) {
        BookingRule.minAdvance => _short(values.minAdvanceMinutes),
        BookingRule.horizon => rulesDays(values.horizonDays),
        BookingRule.slotStep => rulesShortMinutes(values.slotStepMinutes),
        BookingRule.freeCancel => rulesHours(values.freeCancelHours),
        BookingRule.lateTolerance => rulesShortMinutes(
          values.lateToleranceMinutes,
        ),
        BookingRule.maxFutureBookings => rulesBookings(
          values.maxFutureBookingsPerClient,
        ),
        BookingRule.noPreference =>
          values.noPreferenceEnabled ? rulesSwitchOn : rulesSwitchOff,
      };

  String _short(int minutes) => minutes % 60 == 0 && minutes > 0
      ? rulesHours(minutes ~/ 60)
      : minutes > 60
      ? ruleDuration(minutes)
      : rulesShortMinutes(minutes);

  /// What [rule] does for the client with [values] (FR-033).
  String ruleSentence(BookingRule rule, BookingRuleValues values) {
    switch (rule) {
      case BookingRule.minAdvance:
        final minutes = values.minAdvanceMinutes;
        return minutes == 0
            ? rulesMinAdvanceNone
            : rulesMinAdvanceSentence(ruleDuration(minutes));
      case BookingRule.horizon:
        return rulesHorizonSentence(rulesDays(values.horizonDays));
      case BookingRule.slotStep:
        final step = values.slotStepMinutes;
        // Two slots from nine o'clock, as the client sees them.
        final second = 9 * 60 + step;
        return rulesSlotStepSentence(
          step,
          '09:00',
          '${(second ~/ 60).toString().padLeft(2, '0')}:'
              '${(second % 60).toString().padLeft(2, '0')}',
        );
      case BookingRule.freeCancel:
        final hours = values.freeCancelHours;
        return hours == 0
            ? rulesFreeCancelNone
            : rulesFreeCancelSentence(rulesHours(hours));
      case BookingRule.lateTolerance:
        final minutes = values.lateToleranceMinutes;
        return minutes == 0
            ? rulesLateToleranceNone
            : rulesLateToleranceSentence(rulesMinutes(minutes));
      case BookingRule.maxFutureBookings:
        return rulesMaxFutureSentence(values.maxFutureBookingsPerClient);
      case BookingRule.noPreference:
        return values.noPreferenceEnabled
            ? rulesNoPreferenceOn
            : rulesNoPreferenceOff;
    }
  }

  /// "De 1 a 365 dias", or "Use só números" without a limit.
  String ruleRange(BookingRule rule, RuleRange? range) {
    if (range == null) return rulesNotNumber;
    final unit = switch (rule) {
      BookingRule.minAdvance ||
      BookingRule.slotStep ||
      BookingRule.lateTolerance => rulesUnitMinutesLong,
      _ => ruleUnit(rule),
    };
    return rulesRange(range.min, range.max, unit);
  }
}
