import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';

/// The check box of CLI-05: a 24 square with corners of 7, raspberry with a
/// white check when marked, light with a taupe border when not. The touch area
/// is 48 × 48 (ADR-0018). The text beside it is the caller's, usually tappable
/// too.
class HCheckbox extends StatelessWidget {
  /// Creates the box. [semanticLabel] is the full sentence it confirms.
  const HCheckbox({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    super.key,
  });

  /// Marked or not.
  final bool value;

  /// Receives the new value; null turns the box off.
  final ValueChanged<bool>? onChanged;

  /// What a screen reader says.
  final String semanticLabel;

  /// Width and height of the drawn box, inside the 48 touch area.
  static const double boxSize = 24;

  @override
  Widget build(BuildContext context) {
    return HPressable(
      isButton: false,
      checked: value,
      semanticLabel: semanticLabel,
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      builder: (context, states) => SizedBox.square(
        dimension: HoreliaSizes.touchTarget,
        child: Center(child: HCheckMark(selected: value)),
      ),
    );
  }
}

/// The drawing of a check box (DS-03): a square with corners of 7, raspberry
/// with a white check when marked, light with a taupe border when not. It
/// does not answer taps on its own: use [HCheckbox] or an `HOptionRow`.
class HCheckMark extends StatelessWidget {
  /// Creates the drawing: 24 beside a sentence, 22 in a list of choices.
  const HCheckMark({
    required this.selected,
    this.size = HCheckbox.boxSize,
    super.key,
  });

  /// Marked or not.
  final bool selected;

  /// Width and height.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return AnimatedContainer(
      duration: HoreliaMotion.of(context, HoreliaMotion.tap),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? colors.raspberry : colors.surface,
        borderRadius: BorderRadius.circular(7),
        border: selected
            ? null
            : Border.all(
                color: colors.taupe,
                width: HoreliaSizes.strokeEmphasis,
              ),
      ),
      child: selected
          ? Icon(
              HoreliaIcons.selected,
              // 16 in the box of 24, 14 in the one of 22.
              size: size - 8,
              color: colors.white,
            )
          : null,
    );
  }
}
