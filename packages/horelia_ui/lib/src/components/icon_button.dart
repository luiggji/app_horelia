import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';

/// A 48 × 48 button with only an icon, as the back button of the top bar.
///
/// An icon without text always has a name for screen readers ([label]).
class HIconButton extends StatelessWidget {
  /// Creates an icon button.
  const HIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.badge = false,
    this.small = false,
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

  /// Draws the icon 20 wide instead of 24, inside fields. The touch area
  /// stays 48.
  final bool small;

  /// Shows the raspberry dot of something new, as on the notifications bell.
  /// Say it in [label] too ("Notificações, 1 não lida").
  final bool badge;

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
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: small ? HoreliaSizes.iconMd : HoreliaSizes.iconLg,
                  color: onPressed == null
                      ? colors.muted
                      : color ?? colors.plum,
                ),
                if (badge)
                  PositionedDirectional(
                    top: 11,
                    end: 12,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.raspberry,
                        border: Border.all(
                          color: colors.offWhite,
                          width: HoreliaSizes.strokeRing,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
