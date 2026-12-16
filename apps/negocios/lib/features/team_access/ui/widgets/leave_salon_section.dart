import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/features/team_access/ui/view_models/leave_salon_view_model.dart';
import 'package:horelia_negocios/features/team_access/ui/views/team_access_page.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Sair deste salão" on NGW-39 (FR-020): after a confirmation she leaves
/// and goes to the choice of the salon; the only owner sees why she
/// cannot.
class LeaveSalonSection extends StatelessWidget {
  const LeaveSalonSection({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<LeaveSalonViewModel>(param1: establishmentId),
    child: const _Leave(),
  );
}

class _Leave extends StatelessWidget {
  const _Leave();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<LeaveSalonViewModel, LeaveSalonState>(
      listenWhen: (previous, current) => current.step == LeaveStep.left,
      listener: (context, state) async {
        final viewModel = context.read<LeaveSalonViewModel>();
        if (getIt.isRegistered<AccessGate>()) {
          getIt<AccessGate>().forget();
        }
        HToast.show(context, message: l10n.leaveSalonDone);
        const EstablishmentsRoute(list: true).go(context);
        await viewModel.close();
      },
      builder: (context, state) {
        final leaving = state.step == LeaveStep.leaving;
        final refusal = state.refusal;
        return HCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s8,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.leaveSalonTitle,
                  style: HoreliaTextStyles.headline.copyWith(
                    color: colors.plum,
                  ),
                ),
              ),
              Text(
                l10n.leaveSalonMessage,
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
              if (refusal != null)
                HAlert(
                  tone: HAlertTone.error,
                  message: teamRefusalLine(l10n, refusal),
                  announce: true,
                ),
              HButton.outline(
                label: leaving
                    ? l10n.accountSecurityLeaving
                    : l10n.leaveSalonButton,
                size: HButtonSize.compact,
                leadingIcon: HoreliaIcons.signOut,
                loading: leaving,
                onPressed: leaving ? null : () => unawaited(_confirm(context)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<LeaveSalonViewModel>();
    final yes = await showDialog<bool>(
      context: context,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (dialog) => AlertDialog(
        backgroundColor: HoreliaColors.of(dialog).surface,
        // The same box as the confirmations of "Conta e segurança".
        shape: const RoundedRectangleBorder(
          borderRadius: HoreliaRadii.cardLgRadius,
        ),
        title: Text(
          l10n.leaveSalonConfirmTitle,
          style: HoreliaTextStyles.titleMd.copyWith(
            color: HoreliaColors.of(dialog).plum,
          ),
        ),
        content: Text(
          l10n.leaveSalonConfirmMessage,
          style: HoreliaTextStyles.body.copyWith(
            color: HoreliaColors.of(dialog).ink,
          ),
        ),
        actions: [
          HButton.text(
            label: l10n.leaveSalonStay,
            onPressed: () => Navigator.of(dialog).pop(false),
          ),
          HButton.primary(
            label: l10n.leaveSalonButton,
            danger: true,
            onPressed: () => Navigator.of(dialog).pop(true),
          ),
        ],
      ),
    );
    if (yes ?? false) await viewModel.leave();
  }
}
