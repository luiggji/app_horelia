import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';
import 'package:horelia_negocios/features/booking_rules/domain/repositories/booking_rules_repository.dart';
import 'package:horelia_negocios/features/booking_rules/ui/view_models/booking_rules_state.dart';

/// NGW-13 (FR-032 to FR-034): the seven rules of the salon. A value out of
/// the limits of the database is told before saving and never sent;
/// saving first shows the rules before and after with "Vale para os
/// agendamentos novos", then locks the form and sends once (rule 13). A
/// refusal points at its rule and keeps what she typed.
class BookingRulesViewModel extends Cubit<BookingRulesState> {
  BookingRulesViewModel(
    this._repository,
    this._analytics, {
    required this.establishmentId,
  }) : super(const BookingRulesState.loading());

  final BookingRulesRepository _repository;
  final Analytics _analytics;
  final String establishmentId;

  RulesForm? get form => switch (state) {
    BookingRulesEditing(:final form) ||
    BookingRulesConfirming(:final form) ||
    BookingRulesSaving(:final form) => form,
    _ => null,
  };

  bool get busy => state is BookingRulesSaving;

  /// Changes not saved (the guard asks before leaving).
  bool get dirty => form?.dirty ?? false;

  Future<void> open() async {
    emit(const BookingRulesState.loading());
    final result = await _repository.load(establishmentId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => BookingRulesState.editing(RulesForm.of(value)),
      Failure(:final failure) => BookingRulesState.failure(failure),
    });
  }

  Future<void> retry() => open();

  void _edit(RulesForm Function(RulesForm form) change, BookingRule rule) {
    final current = state;
    if (current is! BookingRulesEditing || !current.form.canEdit) return;
    emit(
      BookingRulesState.editing(
        change(current.form),
        errors: {...current.errors}..remove(rule),
      ),
    );
  }

  /// [number] for [rule]; null when the field does not hold a number.
  void setNumber(BookingRule rule, int? number) => _edit(
    (form) => form.copyWith(numbers: {...form.numbers, rule: number}),
    rule,
  );

  void setNoPreference({required bool enabled}) => _edit(
    (form) => form.copyWith(noPreference: enabled),
    BookingRule.noPreference,
  );

  /// "Voltar ao padrão": [rule] back to the default of Horélia.
  void resetToDefault(BookingRule rule) {
    final defaults = form?.rules.defaults;
    if (defaults == null) return;
    if (rule.isNumeric) {
      setNumber(rule, defaults.numberOf(rule));
    } else {
      setNoPreference(enabled: defaults.noPreferenceEnabled);
    }
  }

  /// "Descartar mudanças": back to what is saved.
  void discard() {
    final current = state;
    if (current is! BookingRulesEditing) return;
    emit(BookingRulesState.editing(RulesForm.of(current.form.rules)));
  }

  /// "Salvar": the rules out of range are told; else the confirmation
  /// opens (FR-034).
  void requestSave() {
    final current = state;
    if (current is! BookingRulesEditing ||
        !current.form.canEdit ||
        !current.form.dirty) {
      return;
    }
    final errors = current.form.outOfRange;
    if (errors.isNotEmpty) {
      emit(BookingRulesState.editing(current.form, errors: errors));
      return;
    }
    emit(BookingRulesState.confirming(current.form));
  }

  /// "Voltar" on the confirmation: nothing sent, the form as it was.
  void cancelSave() {
    final current = state;
    if (current is! BookingRulesConfirming) return;
    emit(BookingRulesState.editing(current.form));
  }

  /// "Salvar regras": sends only what changed, once.
  Future<void> confirmSave() async {
    final current = state;
    if (current is! BookingRulesConfirming) return;
    final form = current.form;
    final changed = form.changed;
    emit(BookingRulesState.saving(form));
    final result = await _repository.save(
      establishmentId,
      form.values,
      changed,
    );
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        unawaited(
          _analytics.track(
            'booking_rules_saved',
            properties: {'rules': changed.map((rule) => rule.key).join(',')},
          ),
        );
        emit(
          BookingRulesState.editing(
            RulesForm.of(form.rules.withValues(value)),
            saved: true,
          ),
        );
      case Failure(:final failure):
        final rule = ruleOf(failure);
        emit(
          BookingRulesState.editing(
            form,
            errors: {?rule},
            failure: rule == null ? failure : null,
          ),
        );
    }
  }

  /// The rule a refusal points at (`invalid_booking_rule` with the rule in
  /// `detail`), when any.
  static BookingRule? ruleOf(AppFailure failure) =>
      failure is ConflictFailure &&
          failure.code == ConflictCodes.invalidBookingRule
      ? BookingRule.byKey(failure.detail)
      : null;
}
