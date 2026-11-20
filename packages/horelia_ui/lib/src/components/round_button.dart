import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';

/// The look of an [HRoundButton].
enum HRoundButtonVariant {
  /// 52 wide, with the border of a field: next to the search (filters).
  outlined,

  /// 44 wide, floating over a map or a photo (center on me).
  floating,
}

/// A round button with one icon, on a light circle (DS-03).
class HRoundButton extends StatelessWidget {
  /// Creates the button.
  const HRoundButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = HRoundButtonVariant.outlined,
    this.badge = false,
    super.key,
  });

  /// The icon, 24 wide, in plum.
  final IconData icon;

  /// What the button does, read by screen readers.
  final String label;

  /// Called on tap. Null disables it.
  final VoidCallback? onPressed;

  /// Outlined or floating.
  final HRoundButtonVariant variant;

  /// Shows the raspberry dot of something chosen, as filters in use. Say it
  /// in [label] too.
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final outlined = variant == HRoundButtonVariant.outlined;
    final size = outlined ? HoreliaSizes.control : HoreliaSizes.controlCompact;
    return HPressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states) {
        final pressed = states.contains(WidgetState.pressed);
        return SizedBox.square(
          dimension: outlined ? size : HoreliaSizes.touchTarget,
          child: Center(
            child: AnimatedContainer(
              duration: HoreliaMotion.of(context, HoreliaMotion.tap),
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: pressed
                    ? Color.alphaBlend(
                        colors.ink.withValues(alpha: 0.04),
                        colors.surface,
                      )
                    : colors.surface,
                border: outlined ? Border.all(color: colors.taupe) : null,
                boxShadow: [
                  ...outlined ? HoreliaShadows.card : HoreliaShadows.float,
                  if (states.contains(WidgetState.focused))
                    ...HoreliaShadows.focusRing,
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    icon,
                    size: outlined ? HoreliaSizes.iconLg : HoreliaSizes.iconMd,
                    color: onPressed == null ? colors.muted : colors.plum,
                  ),
                  if (badge)
                    PositionedDirectional(
                      top: 10,
                      end: 10,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.raspberry,
                          border: Border.all(
                            color: colors.surface,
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

/// The heart that saves a place or a professional: an outline in plum, and
/// filled in raspberry once saved. Over a photo it sits on a white circle.
class HFavoriteButton extends StatelessWidget {
  /// Creates the heart.
  const HFavoriteButton({
    required this.isFavorite,
    required this.label,
    required this.onPressed,
    this.onPhoto = true,
    super.key,
  });

  /// Whether it is saved.
  final bool isFavorite;

  /// What a tap does: "Favoritar Studio Bela Flor" or "Tirar … dos
  /// favoritos".
  final String label;

  /// Called on tap. Null disables it.
  final VoidCallback? onPressed;

  /// On a white circle with shadow, for photos. False draws only the heart.
  final bool onPhoto;

  static const double _circle = 36;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      toggled: isFavorite,
      semanticLabel: label,
      builder: (context, states) {
        final heart = AnimatedSwitcher(
          duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
          child: Icon(
            isFavorite ? HoreliaIcons.favoriteOn : HoreliaIcons.favorite,
            key: ValueKey(isFavorite),
            size: onPhoto ? HoreliaSizes.iconMd : HoreliaSizes.iconLg,
            color: isFavorite ? colors.raspberry : colors.plum,
          ),
        );
        return SizedBox.square(
          dimension: HoreliaSizes.touchTarget,
          child: Center(
            child: onPhoto
                ? Container(
                    width: _circle,
                    height: _circle,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.surface,
                      boxShadow: [
                        ...HoreliaShadows.float,
                        if (states.contains(WidgetState.focused))
                          ...HoreliaShadows.focusRing,
                      ],
                    ),
                    child: heart,
                  )
                : heart,
          ),
        );
      },
    );
  }
}
