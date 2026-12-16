import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/skip_to_content.dart';
import 'package:horelia_negocios/features/security/domain/entities/second_step.dart';
import 'package:horelia_negocios/features/security/ui/view_models/account_security_state.dart';
import 'package:horelia_negocios/features/security/ui/view_models/account_security_view_model.dart';
import 'package:horelia_negocios/features/team_access/ui/widgets/leave_salon_section.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-39, "Conta e segurança" (`/account/security`): the second step,
/// new recovery codes, "Sair de todos os lugares" (at once in Horélia
/// Negócios, owner answers of 07/12/2026) and the salon computer.
class AccountSecurityPage extends StatelessWidget {
  const AccountSecurityPage({this.salon, super.key});

  /// The salon she came from, for "Sair deste salão".
  final String? salon;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<AccountSecurityViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _AccountSecurity(salon: salon),
  );
}

class _AccountSecurity extends StatelessWidget {
  const _AccountSecurity({this.salon});

  final String? salon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final wide = HAgendaScale.isWide(context);
    return BlocConsumer<AccountSecurityViewModel, AccountSecurityState>(
      listenWhen: (previous, current) =>
          current is AccountSecurityReady &&
          current.codes != null &&
          (previous is! AccountSecurityReady || previous.codes == null),
      listener: (context, state) async {
        final codes = (state as AccountSecurityReady).codes!;
        final viewModel = context.read<AccountSecurityViewModel>();
        await showDialog<void>(
          context: context,
          barrierColor: colors.scrim,
          builder: (_) => _CodesDialog(codes: codes),
        );
        viewModel.codesSeen();
      },
      builder: (context, state) {
        final busy =
            state is AccountSecurityReady &&
            state.action != AccountSecurityAction.none;
        return PopScope(
          canPop: !busy,
          child: Scaffold(
            backgroundColor: colors.offWhite,
            body: SafeArea(
              // The top bar has the menus: "Pular para o conteúdo" takes the
              // keyboard past them, as on the screens of a salon (T114).
              child: SkipToContent(
                child: Column(
                  children: [
                    NegociosTopBar(compact: !wide),
                    Expanded(
                      child: SkipToContent.target(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(
                            wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 720),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: HoreliaSpacing.s16,
                                children: [
                                  Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: HButton.text(
                                      label: l10n.inviteChooseSalon,
                                      leadingIcon: HoreliaIcons.back,
                                      size: HButtonSize.compact,
                                      onPressed: busy
                                          ? null
                                          : () => context.canPop()
                                                ? context.pop()
                                                : const EstablishmentsRoute(
                                                    list: true,
                                                  ).go(context),
                                    ),
                                  ),
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      l10n.accountSecurityTitle,
                                      style: HoreliaTextStyles.titleLg.copyWith(
                                        color: colors.plum,
                                      ),
                                    ),
                                  ),
                                  ..._sections(context, state),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _sections(BuildContext context, AccountSecurityState state) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<AccountSecurityViewModel>();
    return switch (state) {
      AccountSecurityLoading() => [
        Semantics(
          label: l10n.loading,
          liveRegion: true,
          excludeSemantics: true,
          child: const Column(
            spacing: HoreliaSpacing.s12,
            children: [
              HSkeleton(height: 120, borderRadius: HoreliaRadii.cardRadius),
              HSkeleton(height: 120, borderRadius: HoreliaRadii.cardRadius),
            ],
          ),
        ),
      ],
      AccountSecurityFailure(:final failure) => [
        HStateView(
          icon: failureMessage(l10n, failure).icon,
          title: failureMessage(l10n, failure).title,
          message: l10n.accountSecurityLoadFailed,
          actionLabel: l10n.bannerRetry,
          onAction: () => unawaited(viewModel.load()),
        ),
      ],
      AccountSecurityReady() => [
        if (state.failure case final AppFailure failure)
          HAlert(
            tone: HAlertTone.error,
            message: state.action == AccountSecurityAction.none
                ? (failure is NetworkFailure
                      ? failureLine(l10n, failure)
                      : l10n.accountSecurityEverywhereFailed)
                : failureLine(l10n, failure),
            announce: true,
          ),
        if (state.signedOutHereOnly)
          HAlert(
            tone: HAlertTone.warning,
            message: l10n.accountSecurityEverywherePartial,
            announce: true,
          ),
        _SecondStepSection(state: state),
        _Section(
          title: l10n.accountSecurityEverywhereTitle,
          message: l10n.accountSecurityEverywhereMessage,
          actions: [
            HButton.outline(
              label: state.action == AccountSecurityAction.leaving
                  ? l10n.accountSecurityLeaving
                  : l10n.accountSecurityEverywhere,
              danger: true,
              size: HButtonSize.compact,
              leadingIcon: HoreliaIcons.signOut,
              loading: state.action == AccountSecurityAction.leaving,
              onPressed: state.action == AccountSecurityAction.none
                  ? () => unawaited(_confirmEverywhere(context))
                  : null,
            ),
          ],
        ),
        _Section(
          title: l10n.accountSecuritySharedTitle,
          message: state.sharedDevice
              ? l10n.accountSecuritySharedOn
              : l10n.accountSecuritySharedOff,
        ),
        // Spec 010 (T084): leaving the salon she came from.
        if (salon != null) LeaveSalonSection(establishmentId: salon!),
      ],
    };
  }

  Future<void> _confirmEverywhere(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<AccountSecurityViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (dialog) => _Confirm(
        title: l10n.accountSecurityEverywhereConfirmTitle,
        message: l10n.accountSecurityEverywhereConfirmMessage,
        confirm: l10n.accountSecurityEverywhereConfirm,
        danger: true,
      ),
    );
    if (confirmed ?? false) await viewModel.signOutEverywhere();
  }
}

class _SecondStepSection extends StatelessWidget {
  const _SecondStepSection({required this.state});

  final AccountSecurityReady state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = state.status;
    final since = status.since;
    final idle = state.action == AccountSecurityAction.none;
    return _Section(
      title: l10n.accountSecuritySecondStep,
      tag: HTag(
        label: status.enabled
            ? l10n.accountSecurityTag
            : l10n.accountSecurityTagOff,
        tone: status.enabled ? HTagTone.success : HTagTone.neutral,
      ),
      // NGW-39: since when on the first line, who must have it under it.
      message: switch ((status.enabled, since)) {
        (true, final DateTime since) => l10n.accountSecurityOnSince(
          formatInstantDay(l10n, since, EstablishmentTimeZone.saoPaulo),
        ),
        (true, null) => l10n.accountSecurityRequired,
        _ => l10n.accountSecurityOptional,
      },
      note: status.enabled && since != null
          ? l10n.accountSecurityRequired
          : null,
      actions: [
        if (status.enabled)
          HButton.outline(
            label: l10n.accountSecurityNewCodes,
            size: HButtonSize.compact,
            leadingIcon: HoreliaIcons.privacy,
            loading: state.action == AccountSecurityAction.creatingCodes,
            onPressed: idle ? () => unawaited(_confirmCodes(context)) : null,
          )
        else
          HButton.primary(
            label: l10n.accountSecurityTurnOn,
            size: HButtonSize.compact,
            leadingIcon: HoreliaIcons.privacy,
            onPressed: idle
                ? () => const SecondStepEnrollRoute(
                    from: AccountSecurityRoute.path,
                    optional: true,
                  ).go(context)
                : null,
          ),
      ],
    );
  }

  Future<void> _confirmCodes(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<AccountSecurityViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (_) => _Confirm(
        title: l10n.accountSecurityNewCodesTitle,
        message: l10n.accountSecurityNewCodesMessage,
        confirm: l10n.accountSecurityNewCodes,
      ),
    );
    if (confirmed ?? false) await viewModel.createCodes();
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.message,
    this.note,
    this.tag,
    this.actions = const [],
  });

  final String title;
  final String message;

  /// A caption under [message], in the muted color.
  final String? note;
  final Widget? tag;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          Row(
            spacing: HoreliaSpacing.s8,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: HoreliaTextStyles.headline.copyWith(
                      color: colors.plum,
                    ),
                  ),
                ),
              ),
              ?tag,
            ],
          ),
          Text(
            message,
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
          if (note case final String note)
            Text(
              note,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
          if (actions.isNotEmpty)
            Wrap(
              spacing: HoreliaSpacing.s8,
              runSpacing: HoreliaSpacing.s8,
              children: actions,
            ),
        ],
      ),
    );
  }
}

class _Confirm extends StatelessWidget {
  const _Confirm({
    required this.title,
    required this.message,
    required this.confirm,
    this.danger = false,
  });

  final String title;
  final String message;
  final String confirm;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return AlertDialog(
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
      title: Text(
        title,
        style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
      ),
      content: Text(
        message,
        style: HoreliaTextStyles.body.copyWith(color: colors.ink),
      ),
      actions: [
        HButton.text(
          label: l10n.accountSecurityCancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        HButton.primary(
          label: confirm,
          danger: danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

class _CodesDialog extends StatelessWidget {
  const _CodesDialog({required this.codes});

  final RecoveryCodes codes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return AlertDialog(
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
      title: Text(
        l10n.secondStepCodesTitle,
        style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: HoreliaSpacing.s12,
          children: [
            Text(
              l10n.secondStepCodesMessage,
              style: HoreliaTextStyles.body.copyWith(color: colors.ink),
            ),
            Semantics(
              label: l10n.secondStepCodesLabel,
              container: true,
              child: SelectionArea(
                child: Wrap(
                  spacing: HoreliaSpacing.s16,
                  runSpacing: HoreliaSpacing.s8,
                  children: [
                    for (final code in codes.codes)
                      Text(
                        code,
                        style: HoreliaTextStyles.label.copyWith(
                          color: colors.ink,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            HAlert(
              tone: HAlertTone.warning,
              message: l10n.secondStepCodesWarning,
            ),
          ],
        ),
      ),
      actions: [
        HButton.text(
          label: l10n.secondStepCopy,
          onPressed: () =>
              unawaited(Clipboard.setData(ClipboardData(text: codes.asText()))),
        ),
        HButton.primary(
          label: l10n.secondStepCodesSaved,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
