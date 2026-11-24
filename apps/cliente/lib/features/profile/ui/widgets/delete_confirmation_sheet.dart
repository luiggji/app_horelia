import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/form_message.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/resend_code.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// How the final sheet closed.
enum DeleteConfirmationOutcome {
  /// The account is gone.
  deleted,

  /// The database refused: she is the only owner of an open establishment.
  refused,
}

/// Opens "Excluir a sua conta?" over CLI-64 and answers how it closed, or
/// null when she kept the account.
Future<DeleteConfirmationOutcome?> showDeleteConfirmation(
  BuildContext context,
  AccountDeletionSummary summary,
) => HBottomSheet.show<DeleteConfirmationOutcome>(
  context,
  builder: (_) => BlocProvider(
    create: (_) {
      final viewModel = getIt<DeleteConfirmationViewModel>();
      unawaited(viewModel.start());
      return viewModel;
    },
    child: DeleteConfirmationSheet(summary: summary),
  ),
);

/// The final sheet of the deletion (FR-028, no board of its own): what
/// happens in one line, the code sent to her e-mail (as on CLI-04) and the
/// two answers. "Manter minha conta" is the main one; "Sim, excluir" is red
/// and needs the six digits. While deleting, nothing closes the sheet:
/// back, the scrim, pulling it down and the buttons wait for the answer.
class DeleteConfirmationSheet extends StatefulWidget {
  const DeleteConfirmationSheet({required this.summary, super.key});

  final AccountDeletionSummary summary;

  @override
  State<DeleteConfirmationSheet> createState() =>
      _DeleteConfirmationSheetState();
}

class _DeleteConfirmationSheetState extends State<DeleteConfirmationSheet> {
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _resend(DeleteConfirmationViewModel viewModel) {
    _code.clear();
    unawaited(viewModel.resend());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<DeleteConfirmationViewModel, DeleteConfirmationState>(
      listener: (context, state) {
        switch (state) {
          case DeleteConfirmationDone(deletion: AccountDeletion.deleted):
            Navigator.of(context).pop(DeleteConfirmationOutcome.deleted);
          case DeleteConfirmationRefused():
            Navigator.of(context).pop(DeleteConfirmationOutcome.refused);
          default:
        }
      },
      builder: (context, state) {
        final viewModel = context.read<DeleteConfirmationViewModel>();
        final deleting =
            state is DeleteConfirmationDeleting ||
            state is DeleteConfirmationDone ||
            state is DeleteConfirmationRefused;
        final text = HoreliaTextStyles.body.copyWith(color: colors.ink);
        // The sheet's own drag closes it without asking PopScope, so a drag
        // that starts on it is taken here while deleting.
        return PopScope(
          canPop: !deleting,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragStart: deleting ? (_) {} : null,
            child: HBottomSheet(
              title: l10n.deleteConfirmTitle,
              message: l10n.deleteConfirmMessage(
                widget.summary.upcomingAppointments,
              ),
              children: [
                const SizedBox(height: HoreliaSpacing.s16),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${l10n.deleteConfirmCodeSentTo} '),
                      TextSpan(
                        text: widget.summary.email,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                  style: text,
                ),
                const SizedBox(height: HoreliaSpacing.s12),
                HCodeField(
                  semanticLabel: l10n.codeFieldLabel,
                  controller: _code,
                  autofocus: true,
                  hasError: state is DeleteConfirmationWrongCode,
                  enabled: !deleting,
                  onChanged: (_) => viewModel.edit(),
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                ..._underField(context, l10n, state, viewModel),
                const SizedBox(height: HoreliaSpacing.s24),
                HButton.primary(
                  label: l10n.deleteAccountKeep,
                  onPressed: deleting
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: HoreliaSpacing.s10),
                ValueListenableBuilder(
                  valueListenable: _code,
                  builder: (context, code, _) => HButton.outline(
                    label: deleting
                        ? l10n.deleteAccountDeleting
                        : l10n.deleteConfirmAction,
                    danger: true,
                    loading: deleting,
                    onPressed:
                        code.text.length ==
                                DeleteConfirmationViewModel.codeLength &&
                            state is! DeleteConfirmationSending
                        ? () => unawaited(viewModel.confirm(code.text))
                        : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// What sits under the code: the countdown to a new code, or why the
  /// last step did not work.
  List<Widget> _underField(
    BuildContext context,
    AppLocalizations l10n,
    DeleteConfirmationState state,
    DeleteConfirmationViewModel viewModel,
  ) {
    final colors = HoreliaColors.of(context);
    void resend() => _resend(viewModel);
    return switch (state) {
      DeleteConfirmationSending() => [
        Row(
          spacing: HoreliaSpacing.s8,
          children: [
            const HRing(size: HoreliaSizes.iconSm),
            Expanded(
              child: Text(
                l10n.deleteConfirmSending,
                style: HoreliaTextStyles.body.copyWith(color: colors.muted),
              ),
            ),
          ],
        ),
      ],
      DeleteConfirmationWrongCode() => [
        FormMessage(message: l10n.codeError),
        const SizedBox(height: HoreliaSpacing.s8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: HLink(
            label: l10n.codeResend,
            icon: HoreliaIcons.refresh,
            onPressed: resend,
          ),
        ),
      ],
      DeleteConfirmationCodeExpired() => [
        FormMessage(message: l10n.deleteConfirmCodeExpired),
        const SizedBox(height: HoreliaSpacing.s8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: HLink(
            label: l10n.codeResend,
            icon: HoreliaIcons.refresh,
            onPressed: resend,
          ),
        ),
      ],
      DeleteConfirmationFailure(:final failure, :final secondsToResend) => [
        FormMessage.failure(l10n, failure),
        const SizedBox(height: HoreliaSpacing.s8),
        ResendCode(seconds: secondsToResend, onResend: resend),
      ],
      DeleteConfirmationDeleteFailed(:final secondsToResend) => [
        ResendCode(seconds: secondsToResend, onResend: resend),
        const SizedBox(height: HoreliaSpacing.s16),
        HAlert(
          tone: HAlertTone.error,
          lead: l10n.deleteAccountFailedLead,
          message: l10n.deleteAccountFailedMessage,
          announce: true,
        ),
      ],
      DeleteConfirmationTyping(:final secondsToResend) => [
        ResendCode(seconds: secondsToResend, onResend: resend),
      ],
      DeleteConfirmationDeleting(:final secondsToResend) => [
        ResendCode(seconds: secondsToResend, onResend: null),
      ],
      DeleteConfirmationDone() || DeleteConfirmationRefused() => [
        const ResendCode(seconds: 0, onResend: null),
      ],
    };
  }
}
