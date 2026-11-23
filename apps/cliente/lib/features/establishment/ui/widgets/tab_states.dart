import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// A tab of the profile with nothing to list: one of the screen states of
/// DS-06, at the top of the tab, so it shows without scrolling while the
/// cover of the place is still open.
class TabMessage extends StatelessWidget {
  const TabMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// The failure of a tab, with the way to try again.
  factory TabMessage.failure(
    AppLocalizations l10n,
    AppFailure failure, {
    required VoidCallback onRetry,
    Key? key,
  }) {
    final text = failureMessage(l10n, failure);
    return TabMessage(
      key: key,
      icon: text.icon,
      title: text.title,
      message: text.message,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: HStateView(
      icon: icon,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
  );
}

/// A tab of the profile while its content loads: gray blocks in the shape
/// of the cards to come (DS-01).
class TabSkeleton extends StatelessWidget {
  const TabSkeleton({
    this.cardHeight = HoreliaSkeletonSizes.serviceCard,
    this.cards = 3,
    super.key,
  });

  final double cardHeight;
  final int cards;

  @override
  Widget build(BuildContext context) => HDelayedLoading(
    child: Semantics(
      label: AppLocalizations.of(context).loading,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            HoreliaSpacing.s20,
            HoreliaSpacing.s16,
            HoreliaSpacing.s20,
            HoreliaSpacing.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s12,
            children: [
              const HSkeleton(width: 120, height: HoreliaSkeletonSizes.label),
              for (var i = 0; i < cards; i++)
                HSkeleton(
                  height: cardHeight,
                  borderRadius: HoreliaRadii.cardRadius,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The title of a block inside a tab or a screen of the profile: "Horário de
/// funcionamento", with an optional lighter note on the right ("Opcional").
class BlockTitle extends StatelessWidget {
  const BlockTitle({required this.title, this.note, super.key});

  final String title;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    // The note sits at the end of the line, and goes below the title when
    // the two do not fit side by side (large text).
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: HoreliaSpacing.s12,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: HoreliaTextStyles.bodyLg.copyWith(
                color: colors.plum,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                note!,
                style: HoreliaTextStyles.caption.copyWith(
                  color: colors.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
