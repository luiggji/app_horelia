import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Her review as the profile of the place shows it (CLI-44, "Você já
/// avaliou"): the name, the date and the service, the stars, the highlights,
/// the text and the photos. [image] opens each photo.
class MyReviewCard extends StatelessWidget {
  const MyReviewCard({required this.review, required this.image, super.key});

  final MyReview review;
  final ImageProvider Function(String url) image;

  static const double _photo = 64;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final photos = [
      for (final photo in review.photos)
        if (!photo.takenDown) photo,
    ];
    final body = review.body;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(HoreliaSpacing.s16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: HoreliaRadii.cardRadius,
          boxShadow: HoreliaShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: HoreliaSpacing.s12,
              children: [
                HInitials(initials: review.authorInitials),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.authorName,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        l10n.reviewMeta(
                          formatShortDate(l10n, review.publishedAt),
                          review.serviceNames.join(' · '),
                        ),
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                HStars(
                  rating: review.rating,
                  semanticLabel: l10n.reviewStars(review.rating),
                ),
              ],
            ),
            if (review.highlights.isNotEmpty) ...[
              const SizedBox(height: HoreliaSpacing.s10),
              Semantics(
                label: l10n.reviewHighlightsLabel,
                container: true,
                child: Wrap(
                  spacing: HoreliaSpacing.s6,
                  runSpacing: HoreliaSpacing.s6,
                  children: [
                    for (final highlight in review.highlights)
                      HTag(label: highlightLabel(l10n, highlight)),
                  ],
                ),
              ),
            ],
            if (body != null) ...[
              const SizedBox(height: HoreliaSpacing.s10),
              Text(
                body,
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
            ],
            if (photos.isNotEmpty) ...[
              const SizedBox(height: HoreliaSpacing.s10),
              Wrap(
                spacing: HoreliaSpacing.s8,
                runSpacing: HoreliaSpacing.s8,
                children: [
                  for (final (index, photo) in photos.indexed)
                    ClipRRect(
                      borderRadius: HoreliaRadii.thumbRadius,
                      child: Image(
                        image: image(photo.smallUrl),
                        width: _photo,
                        height: _photo,
                        fit: BoxFit.cover,
                        semanticLabel: l10n.reviewOwnPhotoSemantics(
                          index + 1,
                          photos.length,
                        ),
                        errorBuilder: (context, error, stack) =>
                            SizedBox.square(
                              dimension: _photo,
                              child: ColoredBox(color: colors.line),
                            ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The word of a highlight: "Pontualidade".
String highlightLabel(AppLocalizations l10n, ReviewHighlight highlight) =>
    l10n.reviewPraise(switch (highlight) {
      ReviewHighlight.service => 'service',
      ReviewHighlight.punctuality => 'punctuality',
      ReviewHighlight.result => 'result',
      ReviewHighlight.ambience => 'ambience',
      ReviewHighlight.fairPrice => 'fair_price',
    });

/// The word of a rating, from 1 to 5: "Adorei".
String ratingWord(AppLocalizations l10n, int rating) => switch (rating) {
  1 => l10n.reviewRatingWord1,
  2 => l10n.reviewRatingWord2,
  3 => l10n.reviewRatingWord3,
  4 => l10n.reviewRatingWord4,
  _ => l10n.reviewRatingWord5,
};
