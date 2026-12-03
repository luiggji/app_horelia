import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/salon_refusals.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';
import 'package:horelia_negocios/features/booking_rules/ui/booking_rules_texts.dart';
import 'package:horelia_negocios/features/booking_rules/ui/view_models/booking_rules_state.dart';
import 'package:horelia_negocios/features/booking_rules/ui/view_models/booking_rules_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Width of one card of rule on a wide screen.
const double ruleCardMinWidth = 280;

/// NGW-13, the booking rules (`V2-NGW-13-*`): the seven rules, each with
/// what it does for the client, the default of Horélia and "Voltar ao
/// padrão" (FR-033); before saving, the rules before and after with "Vale
/// para os agendamentos novos" (FR-034).
class BookingRulesPage extends StatelessWidget {
  const BookingRulesPage({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<BookingRulesViewModel>(param1: establishmentId);
      unawaited(viewModel.open());
      return viewModel;
    },
    child: _BookingRulesScreen(establishmentId: establishmentId),
  );
}

class _BookingRulesScreen extends StatelessWidget {
  const _BookingRulesScreen({required this.establishmentId});

  final String establishmentId;

  Future<void> _confirm(BuildContext context, RulesForm form) async {
    final viewModel = context.read<BookingRulesViewModel>();
    final save = await showDialog<bool>(
      context: context,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (_) => RulesConfirmDialog(form: form),
    );
    if (save ?? false) {
      await viewModel.confirmSave();
    } else {
      viewModel.cancelSave();
    }
  }

  void _listen(BuildContext context, BookingRulesState state) {
    switch (state) {
      case BookingRulesConfirming(:final form):
        unawaited(_confirm(context, form));
      case BookingRulesEditing(saved: true):
        HToast.show(
          context,
          message: AppLocalizations.of(context).rulesSavedToast,
        );
      case _:
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<BookingRulesViewModel, BookingRulesState>(
        listenWhen: (previous, current) =>
            (current is BookingRulesConfirming &&
                previous is! BookingRulesConfirming) ||
            (current is BookingRulesEditing && current.saved),
        listener: _listen,
        builder: (context, state) {
          final viewModel = context.read<BookingRulesViewModel>();
          final busy = state is BookingRulesSaving;
          return SalonShell(
            establishmentId: establishmentId,
            part: SalonPart.rules,
            canEdit: viewModel.form?.canEdit,
            locked: busy,
            child: UnsavedChangesGuard(
              dirty: viewModel.dirty || busy,
              child: switch (state) {
                BookingRulesLoading() => const RulesSkeleton(),
                BookingRulesFailure(:final failure) => _RulesFailure(
                  failure: failure,
                ),
                BookingRulesEditing() ||
                BookingRulesConfirming() ||
                BookingRulesSaving() => _RulesBody(
                  form: viewModel.form!,
                  state: state,
                ),
              },
            ),
          );
        },
      );
}

/// Loading: the cards drawn in grey (DS-01).
class RulesSkeleton extends StatelessWidget {
  const RulesSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).rulesLoading,
    child: ExcludeSemantics(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(HoreliaSpacing.s20),
        child: Wrap(
          spacing: HoreliaSpacing.s16,
          runSpacing: HoreliaSpacing.s16,
          children: [
            for (var i = 0; i < 3; i++)
              const SizedBox(
                width: ruleCardMinWidth,
                child: HCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: HoreliaSpacing.s12,
                    children: [
                      HSkeleton(width: 160),
                      HSkeleton(width: 140, height: 48),
                      HSkeleton(),
                      HSkeleton(width: 200),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _RulesFailure extends StatelessWidget {
  const _RulesFailure({required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<BookingRulesViewModel>();
    final notFound = failure is NotFoundFailure;
    final (icon, title, message) = switch (failure) {
      NotFoundFailure() => (
        HoreliaIcons.search,
        l10n.notFoundTitle,
        l10n.notFoundMessage,
      ),
      NetworkFailure() => (
        HoreliaIcons.offline,
        l10n.errorOfflineTitle,
        l10n.errorOfflineMessage,
      ),
      _ => (
        HoreliaIcons.error,
        l10n.errorGenericTitle,
        l10n.errorGenericMessage,
      ),
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(HoreliaSpacing.s20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: HStateView(
            icon: icon,
            title: title,
            message: message,
            actionLabel: notFound ? l10n.notFoundAction : l10n.previewRetry,
            onAction: notFound
                ? () => const EstablishmentsRoute(list: true).go(context)
                : () => unawaited(viewModel.retry()),
          ),
        ),
      ),
    );
  }
}

class _RulesBody extends StatelessWidget {
  const _RulesBody({required this.form, required this.state});

  final RulesForm form;
  final BookingRulesState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final wide = HAgendaScale.isWide(context);
    final busy = state is BookingRulesSaving;
    final editing = state is BookingRulesEditing
        ? state as BookingRulesEditing
        : null;
    final errors = editing?.errors ?? const <BookingRule>{};
    final failure = editing?.failure;
    final padding = wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16;
    final content = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        padding,
        HoreliaSpacing.s16,
        padding,
        HoreliaSpacing.s32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s16,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.rulesTitle,
              style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
            ),
          ),
          if (!form.canEdit)
            Row(
              spacing: HoreliaSpacing.s8,
              children: [
                const ReadOnlyBadge(),
                Flexible(
                  child: Text(
                    l10n.rulesReadOnlyHint,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ),
              ],
            ),
          if (failure != null)
            HAlert(
              tone: HAlertTone.error,
              message:
                  failure is ConflictFailure &&
                      failure.code == ConflictCodes.invalidBookingRule
                  ? l10n.rulesInvalidRefusal
                  : salonRefusalLine(l10n, failure),
              announce: true,
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = HoreliaTextScale.isLarge(context)
                  ? 1
                  : (width / ruleCardMinWidth).floor().clamp(1, 3);
              final cardWidth =
                  (width - HoreliaSpacing.s16 * (columns - 1)) / columns;
              return Wrap(
                spacing: HoreliaSpacing.s16,
                runSpacing: HoreliaSpacing.s16,
                children: [
                  for (final rule in BookingRule.numeric)
                    SizedBox(
                      width: cardWidth,
                      child: RuleNumberCard(
                        key: ValueKey(rule),
                        rule: rule,
                        form: form,
                        enabled: form.canEdit && !busy,
                        error: errors.contains(rule),
                      ),
                    ),
                  SizedBox(
                    width: width,
                    child: RuleSwitchCard(
                      form: form,
                      enabled: form.canEdit && !busy,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: content),
        if (form.canEdit) _RulesSaveBar(dirty: form.dirty, busy: busy),
      ],
    );
  }
}

/// "Padrão da Horélia: 30 min" with "Voltar ao padrão" when it is not.
class _DefaultLine extends StatelessWidget {
  const _DefaultLine({
    required this.rule,
    required this.form,
    required this.enabled,
  });

  final BookingRule rule;
  final RulesForm form;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final title = l10n.ruleTitle(rule);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: HoreliaSpacing.s8,
      children: [
        Text(
          l10n.rulesDefault(l10n.ruleValue(rule, form.rules.defaults)),
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
        if (enabled && !form.isDefault(rule))
          Semantics(
            label: l10n.rulesResetDefaultSemantic(title),
            button: true,
            excludeSemantics: true,
            onTap: () =>
                context.read<BookingRulesViewModel>().resetToDefault(rule),
            child: HButton.text(
              label: l10n.rulesResetDefault,
              onPressed: () =>
                  context.read<BookingRulesViewModel>().resetToDefault(rule),
            ),
          ),
      ],
    );
  }
}

/// One rule that holds a number: the field with its unit, what it does for
/// the client, the limit when out of it, and the default.
class RuleNumberCard extends StatefulWidget {
  const RuleNumberCard({
    required this.rule,
    required this.form,
    required this.enabled,
    required this.error,
    super.key,
  });

  final BookingRule rule;
  final RulesForm form;
  final bool enabled;

  /// Out of the limits: the limit is written under the field.
  final bool error;

  @override
  State<RuleNumberCard> createState() => _RuleNumberCardState();
}

class _RuleNumberCardState extends State<RuleNumberCard> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.form.numbers[widget.rule]?.toString() ?? '',
  );

  @override
  void didUpdateWidget(RuleNumberCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // "Voltar ao padrão", "Descartar mudanças" and a save write the value
    // back; what she is typing (no number yet) stays as it is.
    final number = widget.form.numbers[widget.rule];
    if (number != null && int.tryParse(_controller.text) != number) {
      _controller.text = '$number';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final rule = widget.rule;
    final form = widget.form;
    final title = l10n.ruleTitle(rule);
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s12,
        children: [
          if (form.canEdit)
            HTextField(
              label: title,
              labelSuffix: l10n.ruleUnit(rule),
              controller: _controller,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(5),
              ],
              errorText: widget.error
                  ? l10n.ruleRange(rule, form.rules.limits[rule])
                  : null,
              onChanged: (text) => context
                  .read<BookingRulesViewModel>()
                  .setNumber(rule, int.tryParse(text)),
            )
          else ...[
            Semantics(
              header: true,
              child: Text(
                title,
                style: HoreliaTextStyles.label.copyWith(color: colors.ink),
              ),
            ),
            Text(
              l10n.ruleValue(rule, form.values),
              style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
            ),
          ],
          Text(
            l10n.ruleSentence(rule, form.values),
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
          _DefaultLine(rule: rule, form: form, enabled: widget.enabled),
        ],
      ),
    );
  }
}

/// "Sem preferência" de profissional: on or off.
class RuleSwitchCard extends StatelessWidget {
  const RuleSwitchCard({required this.form, required this.enabled, super.key});

  final RulesForm form;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    const rule = BookingRule.noPreference;
    final title = l10n.ruleTitle(rule);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s6,
      children: [
        Text(title, style: HoreliaTextStyles.label.copyWith(color: colors.ink)),
        Text(
          l10n.ruleSentence(rule, form.values),
          style: HoreliaTextStyles.body.copyWith(color: colors.ink),
        ),
        _DefaultLine(rule: rule, form: form, enabled: enabled),
      ],
    );
    final toggle = SizedBox(
      width: 168,
      child: MergeSemantics(
        child: Semantics(
          label: title,
          child: HSwitchRow(
            label: form.noPreference ? l10n.rulesSwitchOn : l10n.rulesSwitchOff,
            value: form.noPreference,
            onChanged: enabled
                ? (value) => context
                      .read<BookingRulesViewModel>()
                      .setNoPreference(enabled: value)
                : null,
          ),
        ),
      ),
    );
    return HCard(
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth < 520 || HoreliaTextScale.isLarge(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s8,
                children: [text, toggle],
              )
            : Row(
                spacing: HoreliaSpacing.s16,
                children: [
                  Expanded(child: text),
                  toggle,
                ],
              ),
      ),
    );
  }
}

/// "Vale para os agendamentos novos", "Descartar mudanças" and "Salvar",
/// fixed at the bottom.
class _RulesSaveBar extends StatelessWidget {
  const _RulesSaveBar({required this.dirty, required this.busy});

  final bool dirty;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<BookingRulesViewModel>();
    final wide = HAgendaScale.isWide(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          HoreliaSpacing.s20,
          HoreliaSpacing.s12,
          HoreliaSpacing.s20,
          HoreliaSpacing.bottomAction(context),
        ),
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: HoreliaSpacing.s16,
          runSpacing: HoreliaSpacing.s8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: HoreliaSpacing.s6,
              children: [
                Icon(
                  HoreliaIcons.info,
                  size: HoreliaSizes.iconSm,
                  color: colors.muted,
                ),
                Flexible(
                  child: Text(
                    wide ? l10n.rulesNewOnly : l10n.rulesNewOnlyShort,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ),
              ],
            ),
            if (dirty)
              HButton.text(
                label: l10n.rulesDiscard,
                onPressed: busy ? null : viewModel.discard,
              ),
            HButton.primary(
              label: busy ? l10n.rulesSaving : l10n.rulesSave,
              loading: busy,
              onPressed: busy || !dirty ? null : viewModel.requestSave,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Salvar as regras novas?": each rule changed, before and after, and
/// "Vale para os agendamentos novos" (FR-034). True to save.
class RulesConfirmDialog extends StatelessWidget {
  const RulesConfirmDialog({required this.form, super.key});

  final RulesForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final before = form.rules.values;
    final after = form.values;
    return AlertDialog(
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
      title: Text(
        l10n.rulesConfirmTitle,
        style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HoreliaSpacing.s12,
            children: [
              for (final rule in form.changed)
                Text(
                  l10n.rulesConfirmChange(
                    l10n.ruleTitle(rule),
                    l10n.ruleValue(rule, before),
                    l10n.ruleValue(rule, after),
                  ),
                  style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                ),
              HAlert(message: l10n.rulesNewOnly),
            ],
          ),
        ),
      ),
      actions: [
        HButton.text(
          label: l10n.rulesConfirmBack,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        HButton.primary(
          label: l10n.rulesConfirmSave,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
