import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/identity.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// Five small stars that show a rating already given (DS-03): the ones
/// earned in raspberry, the missing ones in taupe. Only to read; giving a
/// rating has its own, larger control.
class HStars extends StatelessWidget {
  /// Creates the stars.
  const HStars({
    required this.rating,
    required this.semanticLabel,
    this.size = 14,
    super.key,
  });

  /// How many stars are earned, from 0 to 5.
  final int rating;

  /// What a screen reader says: "4 de 5 estrelas".
  final String semanticLabel;

  /// Width and height of each star.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      label: semanticLabel,
      image: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var star = 1; star <= 5; star++)
              Icon(
                HoreliaIcons.rating,
                size: size,
                color: star <= rating ? colors.raspberry : colors.taupe,
              ),
          ],
        ),
      ),
    );
  }
}

/// The rating of a place in one line (DS-03): one star, the number and what
/// goes with it, as "4,9 (128 avaliações) · 450 m".
class HRatingLine extends StatelessWidget {
  /// Creates the line. Without [rating] only [detail] shows.
  const HRatingLine({this.rating, this.detail, this.semanticLabel, super.key});

  /// The rating, already written: "4,9".
  final String? rating;

  /// The lighter text after it: "(128 avaliações) · 450 m".
  final String? detail;

  /// What a screen reader says instead of the pieces.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final line = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s4,
      children: [
        if (rating != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              HoreliaIcons.rating,
              size: HoreliaSizes.iconSm,
              color: colors.raspberry,
            ),
          ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                if (rating != null) TextSpan(text: rating),
                if (rating != null && detail != null) const TextSpan(text: ' '),
                if (detail != null)
                  TextSpan(
                    text: detail,
                    style: TextStyle(
                      color: colors.muted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
            style: HoreliaTextStyles.body.copyWith(
              color: colors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
    if (semanticLabel == null) return line;
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(child: line),
    );
  }
}

/// The summary of the reviews of a place (CLI-24): the average in Playfair,
/// the stars, how many reviews, and one bar for each number of stars.
class HRatingSummary extends StatelessWidget {
  /// Creates the summary.
  const HRatingSummary({
    required this.average,
    required this.stars,
    required this.countLabel,
    required this.distribution,
    required this.semanticLabel,
    super.key,
  });

  /// The average, already written: "4,9".
  final String average;

  /// The average in whole stars, from 0 to 5.
  final int stars;

  /// How many reviews: "128 avaliações".
  final String countLabel;

  /// The share of reviews with 5, 4, 3, 2 and 1 stars, each from 0 to 1.
  final List<double> distribution;

  /// What a screen reader says: "Nota 4,9 de 5, com 128 avaliações".
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      container: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(HoreliaSpacing.s16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: HoreliaRadii.cardRadius,
            boxShadow: HoreliaShadows.card,
          ),
          child: Row(
            spacing: HoreliaSpacing.s20,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    average,
                    style: HoreliaTextStyles.displayLg.copyWith(
                      color: colors.plum,
                    ),
                  ),
                  HStars(rating: stars, semanticLabel: '', size: 16),
                  const SizedBox(height: HoreliaSpacing.s6),
                  Text(
                    countLabel,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: HoreliaSpacing.s4,
                  children: [
                    for (final (index, share) in distribution.take(5).indexed)
                      _Bar(stars: 5 - index, share: share),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.stars, required this.share});

  final int stars;
  final double share;

  static const BorderRadius _radius = BorderRadius.all(Radius.circular(3));

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Row(
      spacing: HoreliaSpacing.s8,
      children: [
        Text(
          '$stars',
          textScaler: TextScaler.noScaling,
          style: HoreliaTextStyles.caption.copyWith(
            color: colors.muted,
            height: 14 / 12,
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: _radius,
            child: Container(
              height: 6,
              color: colors.line,
              alignment: AlignmentDirectional.centerStart,
              // No bar at all for an empty share: a factor of zero has no
              // intrinsic width.
              child: share <= 0
                  ? null
                  : FractionallySizedBox(
                      widthFactor: share.clamp(0, 1).toDouble(),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.raspberry,
                          borderRadius: _radius,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A review of a place (DS-04): who wrote it, when and about which service,
/// the stars, the text, her photos and the reply of the salon, which comes
/// indented with a border in the salon's color.
class HReviewCard extends StatelessWidget {
  /// Creates the card.
  const HReviewCard({
    required this.initials,
    required this.author,
    required this.meta,
    required this.rating,
    required this.ratingLabel,
    required this.text,
    this.photos = const [],
    this.photoLabels = const [],
    this.replyTitle,
    this.reply,
    this.accent,
    super.key,
  });

  /// The initials of who wrote it: "JM".
  final String initials;

  /// Her first name and the initial of the last: "Juliana M."
  final String author;

  /// When and about what: "2 de nov. · Manicure em gel".
  final String meta;

  /// The stars she gave, from 1 to 5.
  final int rating;

  /// The stars for screen readers: "5 de 5 estrelas".
  final String ratingLabel;

  /// What she wrote.
  final String text;

  /// The photos she sent.
  final List<ImageProvider> photos;

  /// What each photo shows, for screen readers, in the order of [photos].
  final List<String> photoLabels;

  /// The title of the reply: "Resposta do Studio Bela Flor".
  final String? replyTitle;

  /// What the salon answered.
  final String? reply;

  /// The color the salon chose, on the border of its reply.
  final Color? accent;

  static const double _photo = 64;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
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
                HInitials(initials: initials),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        author,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        meta,
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                HStars(rating: rating, semanticLabel: ratingLabel),
              ],
            ),
            const SizedBox(height: HoreliaSpacing.s10),
            Text(
              text,
              style: HoreliaTextStyles.body.copyWith(color: colors.ink),
            ),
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
                        image: photo,
                        width: _photo,
                        height: _photo,
                        fit: BoxFit.cover,
                        semanticLabel: index < photoLabels.length
                            ? photoLabels[index]
                            : null,
                        excludeFromSemantics: index >= photoLabels.length,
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
                        color: accent ?? colors.taupe,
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
                    children: [
                      if (replyTitle != null)
                        Text(
                          replyTitle!,
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.plum,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      const SizedBox(height: 2),
                      Text(
                        reply!,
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
}
