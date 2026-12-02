import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/place_review_card.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/reviews_summary_card.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/tab_states.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/ui/review_images.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The "Avaliações" tab (CLI-24, spec 007): the rating of the place from 3
/// reviews on, the filters the database offers and what each client wrote,
/// page by page, with the reply of the salon marked in its color. The stars
/// are of the place, never of the professional. Open to guests.
class ReviewsTab extends StatefulWidget {
  const ReviewsTab({
    required this.place,
    this.images = ReviewImages.plain,
    super.key,
  });

  final Place place;

  /// Opens the photos of the reviews, given by the page from the DI.
  final ReviewImages images;

  /// How close to the end of the profile the next page is asked for.
  static const double loadMoreExtent = 600;

  @override
  State<ReviewsTab> createState() => _ReviewsTabState();
}

class _ReviewsTabState extends State<ReviewsTab> {
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The tab lives inside the scroll of the profile: the next page comes
    // when that scroll nears its end.
    final position = Scrollable.maybeOf(context)?.position;
    if (position == _position) return;
    _position?.removeListener(_onScroll);
    _position = position?..addListener(_onScroll);
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final position = _position;
    if (position == null || !position.hasContentDimensions) return;
    if (position.extentAfter > ReviewsTab.loadMoreExtent) return;
    final viewModel = context.read<ReviewsViewModel>();
    if (viewModel.state case final ReviewsSuccess loaded
        when loaded.canLoadMore) {
      unawaited(viewModel.loadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<ReviewsViewModel>();
    return BlocConsumer<ReviewsViewModel, ReviewsState>(
      // A short first page leaves no scroll to reach the end: ask for the
      // next one as soon as it shows.
      listenWhen: (before, now) => now is ReviewsSuccess && now.canLoadMore,
      listener: (context, _) => WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? _onScroll() : null,
      ),
      builder: (context, state) => switch (state) {
        ReviewsInitial() || ReviewsLoading() => const TabSkeleton(
          cardHeight: HoreliaSkeletonSizes.reviewCard,
        ),
        ReviewsEmpty() => TabMessage(
          icon: HoreliaIcons.review,
          title: l10n.reviewsEmptyTitle,
          message: l10n.reviewsEmptyMessage,
        ),
        ReviewsFailure(:final failure) => TabMessage.failure(
          l10n,
          failure,
          onRetry: () => unawaited(viewModel.retry()),
        ),
        final ReviewsSuccess loaded => _loaded(context, l10n, loaded),
      },
    );
  }

  Widget _loaded(
    BuildContext context,
    AppLocalizations l10n,
    ReviewsSuccess state,
  ) {
    final viewModel = context.read<ReviewsViewModel>();
    final summary = state.summary;
    return Padding(
      padding: const EdgeInsets.only(
        top: HoreliaSpacing.s16,
        bottom: HoreliaSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: HoreliaSpacing.listPadding,
            child: summary == null
                ? _FewReviews(count: state.totalLive)
                : ReviewsSummaryCard(summary: summary),
          ),
          const SizedBox(height: HoreliaSpacing.s16),
          _filters(l10n, state, viewModel),
          const SizedBox(height: HoreliaSpacing.s16),
          _list(l10n, state, viewModel),
        ],
      ),
    );
  }

  Widget _filters(
    AppLocalizations l10n,
    ReviewsSuccess state,
    ReviewsViewModel viewModel,
  ) {
    final options = [
      for (final option in state.page.filters) option.filter,
      // The chosen one stays even when a new answer no longer offers it.
      if (!state.page.filters.any((option) => option.filter == state.filter))
        state.filter,
    ];
    String label(ReviewFilter filter) {
      if (filter == ReviewFilter.all) return l10n.reviewsAll;
      if (filter == ReviewFilter.photos) return l10n.reviewsWithPhotos;
      for (final option in state.page.filters) {
        if (option.filter == filter && option.name != null) return option.name!;
      }
      // No longer offered: the name it had when she chose it.
      if (filter == state.filter && state.filterName != null) {
        return state.filterName!;
      }
      return filter.code;
    }

    return Semantics(
      container: true,
      label: l10n.reviewsFilterLabel,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: HoreliaSpacing.listPadding,
        child: Row(
          spacing: HoreliaSpacing.s8,
          children: [
            for (final filter in options)
              HChip(
                label: label(filter),
                selected: state.filter == filter,
                onPressed: () => unawaited(viewModel.selectFilter(filter)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _list(
    AppLocalizations l10n,
    ReviewsSuccess state,
    ReviewsViewModel viewModel,
  ) {
    if (state.status == ReviewsListStatus.filtering) {
      return const TabSkeleton(
        cardHeight: HoreliaSkeletonSizes.reviewCard,
        cards: 2,
      );
    }
    if (state.listFailure case final failure?) {
      return TabMessage.failure(
        l10n,
        failure,
        onRetry: () => unawaited(viewModel.retry()),
      );
    }
    if (state.filterIsEmpty) {
      return _EmptyFilter(onSeeAll: () => unawaited(viewModel.showAll()));
    }
    final accent = Color(
      state.page.accentColor ?? widget.place.identity.accentColor,
    );
    return Padding(
      padding: HoreliaSpacing.listPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s12,
        children: [
          for (final review in state.reviews)
            PlaceReviewCard(
              review: review,
              accent: accent,
              images: widget.images,
            ),
          if (state.status == ReviewsListStatus.loadingMore)
            const _MoreSkeleton(),
          if (state.moreFailure != null)
            Center(
              child: HButton(
                label: l10n.tryAgain,
                variant: HButtonVariant.text,
                onPressed: () => unawaited(viewModel.retryMore()),
              ),
            ),
        ],
      ),
    );
  }
}

/// Below 3 reviews: how many there are and when the rating shows, without
/// average, bars or highlights (CLI-24 poucas).
class _FewReviews extends StatelessWidget {
  const _FewReviews({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s4,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.reviewsCount(count),
            style: HoreliaTextStyles.label.copyWith(color: colors.plum),
          ),
        ),
        Text(
          l10n.reviewsFewNote,
          style: HoreliaTextStyles.body.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

/// A filter with no review: the message and "Ver todas" (CLI-24 filtro
/// vazio).
class _EmptyFilter extends StatelessWidget {
  const _EmptyFilter({required this.onSeeAll});

  final VoidCallback onSeeAll;

  static const double _circle = 56;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.listMargin,
        vertical: HoreliaSpacing.s16,
      ),
      child: Column(
        spacing: HoreliaSpacing.s16,
        children: [
          ExcludeSemantics(
            child: Container(
              width: _circle,
              height: _circle,
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
                boxShadow: HoreliaShadows.card,
              ),
              child: Icon(HoreliaIcons.search, color: colors.plum),
            ),
          ),
          Text(
            l10n.reviewsFilterEmpty,
            textAlign: TextAlign.center,
            style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
          ),
          HButton(
            label: l10n.reviewsFilterSeeAll,
            variant: HButtonVariant.outline,
            expand: false,
            onPressed: onSeeAll,
          ),
        ],
      ),
    );
  }
}

/// Lines in the shape of a review while the next page loads (DS-01).
class _MoreSkeleton extends StatelessWidget {
  const _MoreSkeleton();

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).loading,
    liveRegion: true,
    child: const ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          HSkeleton(width: 160, height: HoreliaSkeletonSizes.line),
          HSkeleton(height: HoreliaSkeletonSizes.line),
          HSkeleton(width: 220, height: HoreliaSkeletonSizes.line),
        ],
      ),
    ),
  );
}
