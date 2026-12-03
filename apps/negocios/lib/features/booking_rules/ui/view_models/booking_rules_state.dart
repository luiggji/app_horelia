import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';

part 'booking_rules_state.freezed.dart';

/// What NGW-13 holds: the rules as saved and what she typed. A number field
/// that does not hold a whole number is null in [numbers].
@freezed
abstract class RulesForm with _$RulesForm {
  const factory RulesForm({
    required BookingRules rules,
    required Map<BookingRule, int?> numbers,
    required bool noPreference,
  }) = _RulesForm;

  const RulesForm._();

  /// The form of [rules], as saved.
  factory RulesForm.of(BookingRules rules) => RulesForm(
    rules: rules,
    numbers: {
      for (final rule in BookingRule.numeric) rule: rules.values.numberOf(rule),
    },
    noPreference: rules.values.noPreferenceEnabled,
  );

  bool get canEdit => rules.canEdit;

  /// What she typed, as values; a field that is not a number keeps the
  /// saved value (it is an error, never sent).
  BookingRuleValues get values {
    var values = rules.values.withNoPreference(enabled: noPreference);
    for (final rule in BookingRule.numeric) {
      final number = numbers[rule];
      if (number != null) values = values.withNumber(rule, number);
    }
    return values;
  }

  /// The rules she changed, in the order of the screen.
  List<BookingRule> get changed => [
    for (final rule in BookingRule.values)
      if (rule.isNumeric
          ? numbers[rule] != rules.values.numberOf(rule)
          : noPreference != rules.values.noPreferenceEnabled)
        rule,
  ];

  /// She changed something not saved yet.
  bool get dirty => changed.isNotEmpty;

  /// Whether [rule] is at the default of Horélia.
  bool isDefault(BookingRule rule) => rule.isNumeric
      ? numbers[rule] == rules.defaults.numberOf(rule)
      : noPreference == rules.defaults.noPreferenceEnabled;

  /// The rules out of the limits the database applies, or not a number:
  /// told before saving ("De 1 a 365 dias").
  Set<BookingRule> get outOfRange => {
    for (final rule in BookingRule.numeric)
      if (numbers[rule] case final number
          when number == null ||
              !(rules.limits[rule]?.contains(number) ?? true))
        rule,
  };
}

/// NGW-13, the booking rules.
@freezed
sealed class BookingRulesState with _$BookingRulesState {
  const factory BookingRulesState.loading() = BookingRulesLoading;

  /// Could not open: offline, an error, or a salon not hers.
  const factory BookingRulesState.failure(AppFailure failure) =
      BookingRulesFailure;

  /// Editing. [errors]: the rules out of range; [failure]: the refusal or
  /// failure of the last save, with everything typed kept (rule 13);
  /// [saved]: the last save worked (the screen says so once).
  const factory BookingRulesState.editing(
    RulesForm form, {
    @Default({}) Set<BookingRule> errors,
    AppFailure? failure,
    @Default(false) bool saved,
  }) = BookingRulesEditing;

  /// "Salvar as regras novas?": the rules before and after, with "Vale
  /// para os agendamentos novos" (FR-034), before anything is sent.
  const factory BookingRulesState.confirming(RulesForm form) =
      BookingRulesConfirming;

  /// Sending: the form is locked (rule 13).
  const factory BookingRulesState.saving(RulesForm form) = BookingRulesSaving;
}
