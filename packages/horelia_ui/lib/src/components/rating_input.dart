import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';

/// The stars to give a rating (DS-03, CLI-44): five large stars, each with
/// a touch area of 48. The ones up to the rating are raspberry; the ones
/// that are missing are taupe. The rating is of the place, never of a
/// professional.
///
/// [disabled] draws them locked, as on CLI-44 while the review is sent:
/// faded and not tappable. The word of the rating beside them stays.
class HRatingInput extends StatelessWidget {
  /// Creates the stars.
  const HRatingInput({
    required this.value,
    required this.onChanged,
    required this.starLabel,
    required this.semanticLabel,
    this.disabled = false,
    super.key,
  });

  /// The rating, from 1 to [stars]; 0 while none was given.
  final int value;

  /// Receives the new rating; null turns the stars off.
  final ValueChanged<int>? onChanged;

  /// What a screen reader says for each star: "3 estrelas".
  final String Function(int stars) starLabel;

  /// What is being rated: "Nota de 1 a 5 para o lugar".
  final String semanticLabel;

  /// Shows them locked: faded and not tappable, whatever [onChanged] is.
  final bool disabled;

  /// How many stars there are.
  static const int stars = 5;

  /// The size of each star, inside its touch area. The star of the sheets
  /// is drawn in a box of 38 that it does not fill; the Phosphor star fills
  /// its box, so 30 gives the same star.
  static const double starSize = 30;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final onChanged = disabled ? null : this.onChanged;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: HoreliaSpacing.s4,
        children: [
          for (var star = 1; star <= stars; star++)
            HPressable(
              isButton: false,
              checked: star == value,
              semanticLabel: starLabel(star),
              onPressed: onChanged == null ? null : () => onChanged(star),
              builder: (context, states) => AnimatedContainer(
                duration: HoreliaMotion.of(context, HoreliaMotion.tap),
                width: HoreliaSizes.touchTarget,
                height: HoreliaSizes.touchTarget,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: states.contains(WidgetState.pressed)
                      ? colors.ink.withValues(alpha: 0.06)
                      : null,
                  boxShadow: states.contains(WidgetState.focused)
                      ? HoreliaShadows.focusRing
                      : null,
                ),
                child: Icon(
                  HoreliaIcons.rating,
                  size: starSize,
                  color: (star <= value ? colors.raspberry : colors.taupe)
                      .withValues(
                        alpha: disabled ? HoreliaColors.lockedOpacity : 1,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
