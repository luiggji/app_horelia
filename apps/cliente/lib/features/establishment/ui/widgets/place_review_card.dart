import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// One review on the profile of a place (CLI-24, spec 007): "Juliana M."
/// with her initials, the date in the time zone of the place and the
/// services, the stars of the place, what she liked most, her text, her
/// photos small and the reply of the salon, bordered in its color (DS-02).
/// Never who attended her nor a seal.
class PlaceReviewCard extends StatelessWidget {
  const PlaceReviewCard({
    required this.review,
    required this.accent,
    this.photoHeaders,
    super.key,
  });

  final PublicReview review;

  /// The color of the salon, on the border of its reply only; darkened
  /// when it would not show against the reply.
  final Color accent;

  /// What a photo needs to open (a private bucket); none for an asset.
  final Map<String, String> Function(String url)? photoHeaders;

  /// The side of a photo, as on the board.
  static const double photoSize = 64;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final date = formatShortDate(l10n, review.publishedAt);
    final services = review.serviceNames.join(', ');
    final body = review.body?.trim();
    final reply = review.reply;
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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: HoreliaSpacing.s12,
              children: [
                HInitials(initials: review.authorInitials),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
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
                        services.isEmpty
                            ? date
                            : l10n.reviewMeta(date, services),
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
              Wrap(
                spacing: HoreliaSpacing.s6,
                runSpacing: HoreliaSpacing.s6,
                children: [
                  for (final highlight in review.highlights)
                    HTag(label: l10n.reviewPraise(highlight.code)),
                ],
              ),
            ],
            if (body != null && body.isNotEmpty) ...[
              const SizedBox(height: HoreliaSpacing.s10),
              Text(
                body,
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
            ],
            if (review.photos.isNotEmpty) ...[
              const SizedBox(height: HoreliaSpacing.s10),
              Wrap(
                spacing: HoreliaSpacing.s8,
                runSpacing: HoreliaSpacing.s8,
                children: [
                  for (final (index, photo) in review.photos.indexed)
                    ClipRRect(
                      borderRadius: HoreliaRadii.thumbRadius,
                      child: Image(
                        image: _image(photo),
                        width: photoSize,
                        height: photoSize,
                        fit: BoxFit.cover,
                        semanticLabel: l10n.reviewPhotoSemantics(
                          index + 1,
                          review.photos.length,
                          review.authorName,
                        ),
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: colors.line,
                          child: const SizedBox.square(dimension: photoSize),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            if (reply != null) ...[
              const SizedBox(height: HoreliaSpacing.s12),
              ClipRRect(
                borderRadius: HoreliaRadii.thumbRadius,
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.offWhite,
                    border: BorderDirectional(
                      start: BorderSide(
                        color: HSalonAccent.readable(accent, colors.offWhite),
                        width: 3,
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: HoreliaSpacing.s14,
                    vertical: HoreliaSpacing.s10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: HoreliaSpacing.s2,
                    children: [
                      Text(
                        l10n.reviewsReplyFrom(reply.establishmentName),
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.plum,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        reply.body,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// The small version: an address of the storage, with what opens it, or
  /// an asset of the demonstration.
  ImageProvider _image(ReviewPhoto photo) {
    final url = photo.smallUrl;
    if (url.isEmpty) return HNeutralImage.surface;
    if (!url.startsWith('http')) return AssetImage(url);
    final headers = photoHeaders?.call(url) ?? const <String, String>{};
    return NetworkImage(url, headers: headers.isEmpty ? null : headers);
  }
}
