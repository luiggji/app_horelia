import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/sign_out_everywhere_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/sign_out_everywhere_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// How "Sair de todos os lugares" ended, when it did.
enum SignOutEverywhereOutcome {
  /// Every session ended.
  signedOut,

  /// This phone is out, but the server could not end the other sessions.
  onlyHere,
}

/// Opens the confirmation of "Sair de todos os lugares" over Meus dados and
/// answers how it ended, or null when she stayed signed in.
Future<SignOutEverywhereOutcome?> showSignOutEverywhere(BuildContext context) =>
    HBottomSheet.show<SignOutEverywhereOutcome>(
      context,
      useRootNavigator: true,
      builder: (_) => BlocProvider(
        create: (_) => getIt<SignOutEverywhereViewModel>(),
        child: const SignOutEverywhereSheet(),
      ),
    );

/// The confirmation of "Sair de todos os lugares" (spec 010, FR-029), in the
/// pattern of the deletion: what happens in one line, "Continuar conectada"
/// as the main answer and "Sair de todos" in red. While leaving, nothing
/// closes the sheet: back, the scrim, pulling it down and the buttons wait
/// for the answer (rule 13). A failure keeps the sheet, with the message.
class SignOutEverywhereSheet extends StatelessWidget {
  const SignOutEverywhereSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<SignOutEverywhereViewModel, SignOutEverywhereState>(
      listener: (context, state) {
        if (state case SignOutEverywhereDone(:final othersEnded)) {
          Navigator.of(context).pop(
            othersEnded
                ? SignOutEverywhereOutcome.signedOut
                : SignOutEverywhereOutcome.onlyHere,
          );
        }
      },
      builder: (context, state) {
        final viewModel = context.read<SignOutEverywhereViewModel>();
        final leaving =
            state is SignOutEverywhereLeaving || state is SignOutEverywhereDone;
        // The sheet's own drag closes it without asking PopScope, so a drag
        // that starts on it is taken here while leaving.
        return PopScope(
          canPop: !leaving,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragStart: leaving ? (_) {} : null,
            child: HBottomSheet(
              title: l10n.signOutEverywhereTitle,
              message: l10n.signOutEverywhereMessage,
              children: [
                // A failed action reads as in the deletion (CLI-64).
                if (state is SignOutEverywhereFailure) ...[
                  const SizedBox(height: HoreliaSpacing.s16),
                  HAlert(
                    tone: HAlertTone.error,
                    message: l10n.signOutEverywhereFailed,
                    announce: true,
                  ),
                ],
                const SizedBox(height: HoreliaSpacing.s24),
                HButton.primary(
                  label: l10n.signOutEverywhereKeep,
                  onPressed: leaving ? null : () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: HoreliaSpacing.s10),
                HButton.outline(
                  label: leaving
                      ? l10n.signOutEverywhereLeaving
                      : l10n.signOutEverywhereConfirm,
                  danger: true,
                  loading: leaving,
                  onPressed: leaving
                      ? null
                      : () => unawaited(viewModel.confirm()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
