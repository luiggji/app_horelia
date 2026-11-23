import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/tab_states.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The "Avaliações" tab (CLI-24): the rating of the place with its summary,
/// the chips that filter and what each client wrote, with the reply of the
/// salon marked in its color. The stars are of the place, never of the
/// professional.
class ReviewsTab extends StatelessWidget {
  const ReviewsTab({required this.place, super.key});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<ReviewsViewModel>();
    return BlocBuilder<ReviewsViewModel, ReviewsState>(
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
          onRetry: () => unawaited(viewModel.load()),
        ),
        final ReviewsSuccess loaded => Padding(
          padding: const EdgeInsets.only(
            top: HoreliaSpacing.s12,
            bottom: HoreliaSpacing.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: HoreliaSpacing.listPadding,
                child: _summary(l10n, loaded.reviews),
              ),
              const SizedBox(height: HoreliaSpacing.s12),
              Semantics(
                container: true,
                label: l10n.reviewsFilterLabel,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: HoreliaSpacing.listPadding,
                  child: Row(
                    spacing: HoreliaSpacing.s8,
                    children: [
                      for (final (filter, label) in [
                        (const ReviewFilter.all(), l10n.reviewsAll),
                        (
                          const ReviewFilter.withPhotos(),
                          l10n.reviewsWithPhotos,
                        ),
                        for (final category in _categories(loaded.reviews))
                          (ReviewFilter.category(category), category),
                      ])
                        HChip(
                          label: label,
                          selected: loaded.filter == filter,
                          onPressed: () => viewModel.selectFilter(filter),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: HoreliaSpacing.s12),
              if (loaded.visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: HoreliaSpacing.listMargin,
                    vertical: HoreliaSpacing.s16,
                  ),
                  child: Text(
                    l10n.reviewsFilterEmpty,
                    textAlign: TextAlign.center,
                    style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                  ),
                )
              else
                Padding(
                  padding: HoreliaSpacing.listPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: HoreliaSpacing.s12,
                    children: [
                      for (final review in loaded.visible) _card(l10n, review),
                    ],
                  ),
                ),
            ],
          ),
        ),
      },
    );
  }

  /// The types of service with reviews, in the order the place shows its
  /// own types.
  List<String> _categories(PlaceReviews reviews) {
    final order = place.nicheNames;
    int rank(String name) {
      final index = order.indexOf(name);
      return index < 0 ? order.length : index;
    }

    return [...reviews.categories]..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  Widget _summary(AppLocalizations l10n, PlaceReviews reviews) {
    final average = reviews.average ?? 0;
    final text = formatRating(average);
    return HRatingSummary(
      average: text,
      stars: average.round(),
      countLabel: l10n.reviewsCount(reviews.total),
      distribution: reviews.starShares,
      semanticLabel: l10n.reviewsSummaryLabel(text, reviews.total),
    );
  }

  Widget _card(AppLocalizations l10n, Review review) => HReviewCard(
    initials: initialsOf(review.authorName),
    author: review.authorName,
    meta: l10n.reviewMeta(
      formatShortDate(
        l10n,
        ZonedDateTime.fromUtc(review.createdAt, place.timeZone),
      ),
      review.serviceName,
    ),
    rating: review.rating,
    ratingLabel: l10n.reviewStars(review.rating),
    text: review.text,
    photos: [for (final photo in review.photos) imageFromRef(photo.ref)],
    photoLabels: [for (final photo in review.photos) photo.description],
    replyTitle: l10n.reviewReplyTitle,
    reply: review.reply,
    accent: Color(place.identity.accentColor),
  );
}
