import 'package:flutter/material.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The states of NGW-05 (`V2-NGW-05-Estados`), each in a card.
class _StateCard extends StatelessWidget {
  const _StateCard({required this.child, this.narrow = true});

  final Widget child;

  /// The content keeps the width of DS-06; the skeleton takes the card.
  final bool narrow;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: HoreliaColors.of(context).surface,
      borderRadius: HoreliaRadii.cardLgRadius,
      boxShadow: HoreliaShadows.card,
    ),
    child: narrow
        ? Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxWidth),
              child: child,
            ),
          )
        : child,
  );

  /// The width of the states of DS-06 inside the wide list.
  static const double maxWidth = 420;
}

/// The skeleton of the cards while the first page comes.
class ReviewsLoadingView extends StatelessWidget {
  const ReviewsLoadingView({this.cards = 3, super.key});

  final int cards;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.reviewsLoading,
      liveRegion: true,
      excludeSemantics: true,
      child: Column(
        spacing: HoreliaSpacing.s16,
        children: [
          for (var i = 0; i < cards; i++)
            const _StateCard(narrow: false, child: ReviewSkeleton()),
        ],
      ),
    );
  }
}

/// One card of the skeleton, also under the list while the next page comes.
class ReviewSkeleton extends StatelessWidget {
  const ReviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(HoreliaSpacing.s20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s12,
      children: [
        Row(
          spacing: HoreliaSpacing.s12,
          children: [
            HSkeleton(
              width: 40,
              height: 40,
              borderRadius: HoreliaRadii.pillRadius,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s6,
                children: [
                  HSkeleton(width: 120, height: HoreliaSkeletonSizes.line),
                  HSkeleton(width: 180, height: HoreliaSkeletonSizes.line),
                ],
              ),
            ),
            HSkeleton(width: 72, height: HoreliaSkeletonSizes.line),
          ],
        ),
        HSkeleton(height: HoreliaSkeletonSizes.line),
        FractionallySizedBox(
          widthFactor: 0.6,
          child: HSkeleton(height: HoreliaSkeletonSizes.line),
        ),
      ],
    ),
  );
}

/// "Ainda sem avaliações" (all) or "Tudo respondido" (unanswered, with
/// "Ver todas").
class ReviewsEmptyView extends StatelessWidget {
  const ReviewsEmptyView({
    required this.allAnswered,
    required this.onSeeAll,
    super.key,
  });

  final bool allAnswered;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _StateCard(
      child: allAnswered
          ? HStateView(
              icon: HoreliaIcons.success,
              title: l10n.reviewsAllAnsweredTitle,
              message: l10n.reviewsAllAnsweredMessage,
              actionLabel: l10n.reviewsSeeAll,
              onAction: onSeeAll,
            )
          : HStateView(
              icon: HoreliaIcons.review,
              title: l10n.reviewsEmptyTitle,
              message: l10n.reviewsEmptyMessage,
            ),
    );
  }
}

/// No connection, no access to the salon or anything else, with the way
/// out of each.
class ReviewsFailureView extends StatelessWidget {
  const ReviewsFailureView({
    required this.failure,
    required this.onRetry,
    super.key,
  });

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (failure is PermissionFailure) {
      return _StateCard(
        child: HStateView(
          icon: HoreliaIcons.noAccess,
          title: l10n.agendaNoPermissionTitle,
          message: l10n.agendaNoPermissionMessage,
          actionLabel: l10n.reviewsChooseSalon,
          onAction: () => const EstablishmentsRoute(list: true).go(context),
        ),
      );
    }
    void chooseSalon() => const EstablishmentsRoute(list: true).go(context);
    if (failure is NotFoundFailure) {
      return _StateCard(
        child: HStateView(
          icon: HoreliaIcons.search,
          title: l10n.notFoundTitle,
          message: l10n.reviewsNotFoundMessage,
          actionLabel: l10n.reviewsChooseSalon,
          onAction: chooseSalon,
        ),
      );
    }
    final message = failure is NetworkFailure
        ? (
            icon: HoreliaIcons.offline,
            title: l10n.errorOfflineTitle,
            message: l10n.reviewsOfflineMessage,
          )
        : failureMessage(l10n, failure);
    return _StateCard(
      child: HStateView(
        icon: message.icon,
        title: message.title,
        message: message.message,
        actionLabel: l10n.retry,
        onAction: onRetry,
        // Trying again may never help (a link to a salon that is gone):
        // there is always another way out.
        secondaryLabel: l10n.reviewsChooseSalon,
        onSecondary: chooseSalon,
      ),
    );
  }
}
