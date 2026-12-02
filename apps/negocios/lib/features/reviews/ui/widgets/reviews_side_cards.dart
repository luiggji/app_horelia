import 'package:flutter/material.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

String _average(double value) => value.toStringAsFixed(1).replaceAll('.', ',');

/// "Nota do salão" (NGW-05): the average, the stars and the count; below
/// the threshold, the count and "As clientes veem a nota a partir de 3
/// avaliações".
class SalonRatingCard extends StatelessWidget {
  const SalonRatingCard({required this.summary, super.key});

  final SalonReviewsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final count = l10n.reviewsCount(summary.count);
    final average = summary.average;
    return _SideCard(
      title: l10n.reviewsSummaryTitle,
      child: summary.belowThreshold || average == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s2,
              children: [
                Text(
                  count,
                  style: HoreliaTextStyles.body.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  l10n.reviewsThreshold(summary.publicThreshold),
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
              ],
            )
          : Semantics(
              label: l10n.reviewsAverageSemantic(_average(average), count),
              excludeSemantics: true,
              child: Row(
                spacing: HoreliaSpacing.s16,
                children: [
                  Text(
                    _average(average),
                    style: HoreliaTextStyles.displayLg.copyWith(
                      color: colors.plum,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: HoreliaSpacing.s4,
                      children: [
                        HStars(
                          rating: average.round(),
                          semanticLabel: '',
                          size: HoreliaSizes.iconSm,
                        ),
                        Text(
                          count,
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// The average in one line, on a phone (`V2-NGW-05-Profissional-celular`).
class SalonRatingLine extends StatelessWidget {
  const SalonRatingLine({required this.summary, super.key});

  final SalonReviewsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final count = l10n.reviewsCount(summary.count);
    final average = summary.average;
    if (summary.belowThreshold || average == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s2,
        children: [
          Text(
            count,
            style: HoreliaTextStyles.body.copyWith(
              color: colors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            l10n.reviewsThreshold(summary.publicThreshold),
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
        ],
      );
    }
    return Semantics(
      label: l10n.reviewsAverageSemantic(_average(average), count),
      excludeSemantics: true,
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Text(
            _average(average),
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HStars(rating: average.round(), semanticLabel: ''),
                Text(
                  count,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Como funciona" (NGW-05).
class ReviewsHowItWorksCard extends StatelessWidget {
  const ReviewsHowItWorksCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    Widget bullet(String text) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s10,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: HoreliaSpacing.s8),
          child: Container(
            width: HoreliaSpacing.s6,
            height: HoreliaSpacing.s6,
            decoration: BoxDecoration(
              color: colors.taupe,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
        ),
      ],
    );
    return _SideCard(
      title: l10n.reviewsHowTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s8,
        children: [
          bullet(l10n.reviewsHowAppears),
          bullet(l10n.reviewsHowReply),
          bullet(l10n.reviewsHowAnalysis),
        ],
      ),
    );
  }
}

class _SideCard extends StatelessWidget {
  const _SideCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      padding: const EdgeInsets.all(HoreliaSpacing.s20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardLgRadius,
        boxShadow: HoreliaShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s14,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: HoreliaTextStyles.label.copyWith(color: colors.plum),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
