import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/text/marked_text.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/app/widgets/rows_skeleton.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/widgets/delete_confirmation_sheet.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Excluir a sua conta (CLI-64): what happens, said before the
/// confirmation. The red button only works after she marks that she
/// understands, and opens the final sheet that asks for the code sent to
/// her e-mail (FR-028); "Manter minha conta" is the way out.
class DeleteAccountView extends StatelessWidget {
  const DeleteAccountView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<DeleteAccountViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const DeleteAccountContent(),
  );
}

class DeleteAccountContent extends StatefulWidget {
  const DeleteAccountContent({this.understood = false, super.key});

  /// Whether "Entendo que não dá para desfazer." starts marked; the page
  /// goldens show it so.
  final bool understood;

  @override
  State<DeleteAccountContent> createState() => _DeleteAccountContentState();
}

class _DeleteAccountContentState extends State<DeleteAccountContent> {
  late bool _understood = widget.understood;

  /// The final sheet is open: a second tap does not open another one.
  bool _confirming = false;

  void _close() =>
      context.canPop() ? context.pop() : const ProfileRoute().go(context);

  Future<void> _confirm(DeleteAccountReady state) async {
    if (_confirming) return;
    _confirming = true;
    final viewModel = context.read<DeleteAccountViewModel>();
    final outcome = await showDeleteConfirmation(context, state.summary);
    _confirming = false;
    switch (outcome) {
      case DeleteConfirmationOutcome.deleted:
        viewModel.finish(AccountDeletion.deleted);
      case DeleteConfirmationOutcome.refused:
        await viewModel.refused();
      case null:
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<DeleteAccountViewModel, DeleteAccountState>(
      listener: (context, state) {
        if (state is DeleteAccountDeleted) const SignInRoute().go(context);
      },
      builder: (context, state) {
        final viewModel = context.read<DeleteAccountViewModel>();
        final ready = state is DeleteAccountReady ? state : null;
        return Scaffold(
          appBar: _BackBar(label: l10n.back, onBack: _close),
          body: switch (state) {
            DeleteAccountInitial() ||
            DeleteAccountLoading() ||
            DeleteAccountDeleted() => RowsSkeleton(
              label: l10n.loading,
              groups: const [4],
            ),
            DeleteAccountFailure(:final failure) => FailureView(
              failure: failure,
              onRetry: viewModel.load,
            ),
            DeleteAccountReady() => _content(context, l10n, state),
            DeleteAccountBlocked(:final summary) => _blocked(
              context,
              l10n,
              summary,
            ),
          },
          bottomNavigationBar: state is DeleteAccountBlocked
              ? HActionBar(
                  children: [
                    Expanded(
                      child: HButton.primary(
                        label: l10n.deleteAccountKeep,
                        onPressed: _close,
                      ),
                    ),
                  ],
                )
              : ready == null
              ? null
              : HActionBar(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HButton.primary(
                            label: l10n.deleteAccountAction,
                            danger: true,
                            onPressed: _understood
                                ? () => unawaited(_confirm(ready))
                                : null,
                          ),
                          HButton.text(
                            label: l10n.deleteAccountKeep,
                            onPressed: _close,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    DeleteAccountReady state,
  ) {
    final colors = HoreliaColors.of(context);
    final text = HoreliaTextStyles.bodyLg.copyWith(color: colors.ink);
    final strong = TextStyle(color: colors.plum, fontWeight: FontWeight.w600);
    Widget item(IconData icon, String sentence) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s12,
      children: [
        // 20 icon on the 24 line of the text.
        Padding(
          padding: EdgeInsets.only(
            top: HoreliaSpacing.onFirstLine(
              HoreliaSizes.iconMd,
              HoreliaTextStyles.bodyLg,
            ),
          ),
          child: ExcludeSemantics(
            child: Icon(icon, size: HoreliaSizes.iconMd, color: colors.plum),
          ),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(children: markedSpans(sentence, strong: strong)),
            style: text,
          ),
        ),
      ],
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s4,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.deleteAccountTitle,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s8),
        Text(l10n.deleteAccountIntro(state.summary.firstName), style: text),
        const SizedBox(height: HoreliaSpacing.s16),
        HCard(
          child: Column(
            spacing: HoreliaSpacing.s14,
            children: [
              item(
                HoreliaIcons.noSlots,
                l10n.deleteAccountAppointments(
                  state.summary.upcomingAppointments,
                ),
              ),
              item(HoreliaIcons.userRemoved, l10n.deleteAccountData),
              if (state.summary.pushDevices > 0)
                item(HoreliaIcons.notification, l10n.deleteAccountPushDevices),
              // The photos of every review are erased, on the air or not
              // (get_account_deletion_summary counts them all).
              if (state.summary.liveReviews > 0 ||
                  state.summary.reviewPhotos > 0)
                item(
                  HoreliaIcons.review,
                  [
                    if (state.summary.liveReviews > 0)
                      l10n.deleteAccountReviewsLive(state.summary.liveReviews),
                    if (state.summary.reviewPhotos > 0)
                      l10n.deleteAccountReviewPhotos(
                        state.summary.reviewPhotos,
                      ),
                  ].join(' '),
                ),
              item(HoreliaIcons.document, l10n.deleteAccountRecords),
            ],
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s8),
        _Understand(
          value: _understood,
          label: l10n.deleteAccountUnderstand,
          onChanged: (value) => setState(() => _understood = value),
        ),
        if (state.summary.draftsToClose.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s8),
          HAlert(
            tone: HAlertTone.warning,
            message: l10n.deleteAccountDraftNotice(
              joinNames(state.summary.draftsToClose),
            ),
          ),
        ],
      ],
    );
  }

  /// The refusal (DS-06): the names of the establishments and what to do;
  /// no button sends a code (research R3).
  Widget _blocked(
    BuildContext context,
    AppLocalizations l10n,
    AccountDeletionSummary summary,
  ) {
    final colors = HoreliaColors.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s4,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.deleteAccountTitle,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        HAlert(
          tone: HAlertTone.warning,
          lead: l10n.deleteAccountRefusedTitle,
          message: l10n.deleteAccountRefusedMessage(
            joinNames(summary.blockingEstablishments),
          ),
          announce: true,
        ),
      ],
    );
  }
}

/// "A", "A e B", "A, B e C".
String joinNames(List<String> names) => switch (names) {
  [] => '',
  [final only] => only,
  [...final first, final last] => '${first.join(', ')} e $last',
};

/// The top of a screen with only the way back, when the title comes in the
/// content (CLI-64).
class _BackBar extends StatelessWidget implements PreferredSizeWidget {
  const _BackBar({required this.label, required this.onBack});

  final String label;
  final VoidCallback onBack;

  @override
  Size get preferredSize => const Size.fromHeight(HoreliaSizes.topBar);

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: SizedBox(
      height: HoreliaSizes.topBar,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: HoreliaSpacing.s8),
          child: HIconButton(
            icon: HoreliaIcons.back,
            label: label,
            onPressed: onBack,
          ),
        ),
      ),
    ),
  );
}

/// The check box of "Entendo que não dá para desfazer." with its sentence;
/// tapping the sentence also marks it.
class _Understand extends StatelessWidget {
  const _Understand({
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    // The 24 box sits inside its 48 touch area: pull the area back so the
    // box lines up with the cards above.
    const overhang = (HoreliaSizes.touchTarget - HCheckbox.boxSize) / 2;
    return Transform.translate(
      offset: const Offset(-overhang, 0),
      child: Row(
        children: [
          HCheckbox(value: value, semanticLabel: label, onChanged: onChanged),
          Expanded(
            child: ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(!value),
                child: Text(
                  label,
                  style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
