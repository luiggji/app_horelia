import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';

/// A 48 × 48 button with only an icon, as the back button of the top bar.
///
/// An icon without text always has a name for screen readers ([label]).
/// [disabled] draws it locked, as the close button of CLI-44 while the
/// review is sent: faded and not tappable.
class HIconButton extends StatelessWidget {
  /// Creates an icon button.
  const HIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.badge = false,
    this.small = false,
    this.disabled = false,
    super.key,
  });

  /// The icon, 24 wide.
  final IconData icon;

  /// What the button does, read by screen readers.
  final String label;

  /// Called on tap. Null disables it, with the same look as [disabled].
  final VoidCallback? onPressed;

  /// Shows it locked: faded and not tappable, whatever [onPressed] is.
  final bool disabled;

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
    // One look for a button that cannot be used, however it was turned off.
    final locked = disabled || onPressed == null;
    return HPressable(
      onPressed: disabled ? null : onPressed,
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
            child: Opacity(
              opacity: locked ? HoreliaColors.lockedIconOpacity : 1,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    icon,
                    size: small ? HoreliaSizes.iconMd : HoreliaSizes.iconLg,
                    color: color ?? colors.plum,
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
          ),
        );
      },
    );
  }
}
