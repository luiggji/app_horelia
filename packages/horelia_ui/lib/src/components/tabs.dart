import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The tabs of DS-03: the sections of one screen, as in the profile of a
/// place (Serviços, Equipe, Avaliações, Sobre).
///
/// The active one is plum in 600 with a raspberry line under it; the others
/// are muted. A fine line runs under all of them. With large text the row
/// scrolls sideways instead of cutting a name.
class HTabs extends StatelessWidget {
  /// Creates the tabs.
  const HTabs({
    required this.labels,
    required this.currentIndex,
    required this.onSelected,
    this.semanticLabel,
    super.key,
  });

  /// The name of each tab, in order.
  final List<String> labels;

  /// The active tab.
  final int currentIndex;

  /// Called with the index of the tapped tab.
  final ValueChanged<int> onSelected;

  /// What the group is, for screen readers: "Seções do lugar".
  final String? semanticLabel;

  /// The height of the row with [textScaler]: 48 (ADR-0018) or what the
  /// text needs.
  static double heightFor(TextScaler textScaler) {
    final text = textScaler.scale(HoreliaTextStyles.body.fontSize!) * 20 / 14;
    final needed = text + 2 * HoreliaSpacing.s12;
    return needed < HoreliaSizes.touchTarget
        ? HoreliaSizes.touchTarget
        : needed.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final height = heightFor(MediaQuery.textScalerOf(context));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: HoreliaSizes.strokeHairline,
                color: colors.line,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: HoreliaSpacing.listMargin,
              ),
              child: Row(
                spacing: 28,
                children: [
                  for (final (index, label) in labels.indexed)
                    _Tab(
                      label: label,
                      height: height,
                      active: index == currentIndex,
                      onPressed: () => onSelected(index),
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

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.height,
    required this.active,
    required this.onPressed,
  });

  final String label;
  final double height;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      selected: active,
      builder: (context, states) => Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(
            Radius.circular(HoreliaSpacing.s8),
          ),
          boxShadow: states.contains(WidgetState.focused)
              ? HoreliaShadows.focusRing
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              label,
              maxLines: 1,
              style: HoreliaTextStyles.body.copyWith(
                color: active ? colors.plum : colors.muted,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
                height: 3,
                decoration: BoxDecoration(
                  color: active
                      ? colors.raspberry
                      : colors.raspberry.withValues(alpha: 0),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
