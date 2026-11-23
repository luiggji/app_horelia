import 'package:flutter/material.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// A screen made of grouped rows while it loads (settings, notifications):
/// one card for each number in [groups], with that many rows in shimmering
/// blocks. Screen readers hear [label] once.
class RowsSkeleton extends StatelessWidget {
  const RowsSkeleton({
    required this.label,
    this.groups = const [2, 3, 3],
    this.withIcon = false,
    super.key,
  });

  /// What is going on, such as "Carregando".
  final String label;

  /// How many rows each card has.
  final List<int> groups;

  /// Rows start with a round block, as the notifications do.
  final bool withIcon;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HDelayedLoading(
      child: Semantics(
        label: label,
        liveRegion: true,
        child: ExcludeSemantics(
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              HoreliaSpacing.listMargin,
              HoreliaSpacing.s12,
              HoreliaSpacing.listMargin,
              HoreliaSpacing.s24,
            ),
            itemCount: groups.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: HoreliaSpacing.s24),
            itemBuilder: (_, group) => Container(
              padding: const EdgeInsets.symmetric(
                horizontal: HoreliaSpacing.s16,
                vertical: HoreliaSpacing.s4,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: HoreliaRadii.cardRadius,
                boxShadow: HoreliaShadows.card,
              ),
              child: Column(
                children: [
                  for (var row = 0; row < groups[group]; row++)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: HoreliaSpacing.s14,
                      ),
                      child: Row(
                        spacing: HoreliaSpacing.s12,
                        children: [
                          if (withIcon)
                            const HSkeleton(
                              width: 40,
                              height: 40,
                              borderRadius: HoreliaRadii.pillRadius,
                            ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: HoreliaSpacing.s8,
                              children: [
                                FractionallySizedBox(
                                  widthFactor: row.isEven ? 0.55 : 0.7,
                                  child: const HSkeleton(),
                                ),
                                FractionallySizedBox(
                                  widthFactor: row.isEven ? 0.85 : 0.6,
                                  child: const HSkeleton(
                                    height: HoreliaSkeletonSizes.line,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
