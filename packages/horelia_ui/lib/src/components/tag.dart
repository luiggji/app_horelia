import 'package:flutter/material.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The tone of an [HTag] (DS-03 and DS-06).
enum HTagTone {
  /// Baby pink with plum text: neutral information ("Serviço 1 de 2").
  highlight,

  /// Green: confirmed, available, open.
  success,

  /// Amber: waiting, few slots left.
  warning,

  /// Line color with plum text: past or cancelled, never red.
  neutral,
}

/// A tag only informs (DS-03): 24 high, 12 text in 600. The color comes with
/// an icon or a word, never alone.
class HTag extends StatelessWidget {
  /// Creates a tag.
  const HTag({
    required this.label,
    this.tone = HTagTone.highlight,
    this.icon,
    super.key,
  });

  /// The text, such as "Confirmado".
  final String label;

  /// The color of the tag.
  final HTagTone tone;

  /// A small icon before the text, such as a check for "Confirmado".
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final (background, foreground) = switch (tone) {
      HTagTone.highlight => (colors.babyPink, colors.plum),
      HTagTone.success => (colors.successBg, colors.success),
      HTagTone.warning => (colors.warningBg, colors.warning),
      HTagTone.neutral => (colors.line, colors.plum),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: HoreliaSizes.tag),
      padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: HoreliaRadii.pillRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: HoreliaSpacing.s6,
        children: [
          if (icon != null) Icon(icon, size: 12, color: foreground),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: HoreliaTextStyles.caption.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
