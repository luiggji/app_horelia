import 'package:flutter/material.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// Something a place offers (CLI-25): an icon and a word in a light pill, as
/// "Wi-Fi" or "Estacionamento". It only informs; to choose, use `HChip`.
class HInfoPill extends StatelessWidget {
  /// Creates the pill.
  const HInfoPill({required this.label, this.icon, super.key});

  /// The word.
  final String label;

  /// A small icon before it.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: EdgeInsetsDirectional.only(
        start: icon == null ? HoreliaSpacing.s14 : HoreliaSpacing.s10,
        end: HoreliaSpacing.s14,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.pillRadius,
        border: Border.all(color: colors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: HoreliaSpacing.s6,
        children: [
          if (icon != null)
            ExcludeSemantics(
              child: Icon(icon, size: HoreliaSizes.iconSm, color: colors.ink),
            ),
          Flexible(
            child: Text(
              label,
              style: HoreliaTextStyles.body.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
