import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The rating of a place on CLI-24 (spec 007), only from 3 reviews on: the
/// average with one decimal place, the stars, how many reviews, one bar for
/// each number of stars and, under a line, "As clientes destacam".
class ReviewsSummaryCard extends StatelessWidget {
  const ReviewsSummaryCard({required this.summary, super.key});

  final RatingSummary summary;

  static const double _barHeight = 6;
  static const BorderRadius _barRadius = BorderRadius.all(Radius.circular(3));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final average = formatRating(summary.average);
    final highlights = [
      for (final item in summary.topHighlights)
        '${l10n.reviewPraise(item.highlight.code)} (${item.count})',
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(HoreliaSpacing.s16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            // The bars are read too, with how many gave each number of
            // stars (FR-022).
            label: [
              l10n.reviewsSummaryLabel(average, summary.count),
              if (summary.starCounts.length == 5)
                l10n.reviewsStarCountsLabel(
                  summary.starCounts[0],
                  summary.starCounts[1],
                  summary.starCounts[2],
                  summary.starCounts[3],
                  summary.starCounts[4],
                ),
            ].join('. '),
            child: ExcludeSemantics(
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
                      HStars(
                        rating: summary.average.round(),
                        semanticLabel: '',
                        size: 16,
                      ),
                      const SizedBox(height: HoreliaSpacing.s6),
                      Text(
                        l10n.reviewsCount(summary.count),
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
                        for (final (index, share)
                            in summary.starShares.take(5).indexed)
                          _bar(colors, 5 - index, share),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (highlights.isNotEmpty) ...[
            const SizedBox(height: HoreliaSpacing.s12),
            Divider(height: 1, thickness: 1, color: colors.line),
            const SizedBox(height: HoreliaSpacing.s12),
            _highlightsLine(
              l10n.reviewsHighlightsLine(highlights),
              highlights,
              colors,
            ),
          ],
        ],
      ),
    );
  }

  /// "As clientes destacam:" in bold, as on the board, before the list.
  Widget _highlightsLine(String line, String list, HoreliaColors colors) {
    final style = HoreliaTextStyles.body.copyWith(color: colors.ink);
    final cut = line.lastIndexOf(list);
    if (cut <= 0) return Text(line, style: style);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: line.substring(0, cut),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(text: line.substring(cut)),
        ],
      ),
      style: style,
    );
  }

  Widget _bar(HoreliaColors colors, int stars, double share) => Row(
    spacing: HoreliaSpacing.s8,
    children: [
      // Grows with the font of the phone; same-width digits keep the bars
      // lined up.
      Text(
        '$stars',
        style: HoreliaTextStyles.caption.copyWith(
          color: colors.muted,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      Expanded(
        child: ClipRRect(
          borderRadius: _barRadius,
          child: Container(
            height: _barHeight,
            color: colors.line,
            alignment: AlignmentDirectional.centerStart,
            child: share <= 0
                ? null
                : FractionallySizedBox(
                    widthFactor: share.clamp(0, 1).toDouble(),
                    child: ColoredBox(
                      color: colors.raspberry,
                      child: const SizedBox.expand(),
                    ),
                  ),
          ),
        ),
      ),
    ],
  );
}
