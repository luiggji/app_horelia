import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';

/// A 44 × 44 button with only an icon, as the back button of the top bar.
///
/// An icon without text always has a name for screen readers ([label]).
class HIconButton extends StatelessWidget {
  /// Creates an icon button.
  const HIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    super.key,
  });

  /// The icon, 24 wide.
  final IconData icon;

  /// What the button does, read by screen readers.
  final String label;

  /// Called on tap. Null disables it.
  final VoidCallback? onPressed;

  /// The icon color; plum by default.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states) {
        final pressed = states.contains(WidgetState.pressed);
        return Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: AnimatedContainer(
            duration: HoreliaMotion.of(context, HoreliaMotion.tap),
            width: HoreliaSizes.touchTarget,
            height: HoreliaSizes.touchTarget,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: pressed ? colors.ink.withValues(alpha: 0.06) : null,
              boxShadow: states.contains(WidgetState.focused)
                  ? HoreliaShadows.focusRing
                  : null,
            ),
            child: Icon(
              icon,
              size: HoreliaSizes.iconLg,
              color: onPressed == null ? colors.muted : color ?? colors.plum,
            ),
          ),
        );
      },
    );
  }
}
