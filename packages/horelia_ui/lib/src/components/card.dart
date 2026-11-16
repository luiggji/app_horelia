import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';

/// The card of DS-04: surface color, corner 16 and the card shadow.
///
/// [large] gives the highlight card (corner 20 and the raised shadow), used
/// by the appointment ticket and the calendar. With [onPressed] the whole card
/// is one button and darkens a little while pressed.
class HCard extends StatelessWidget {
  /// Creates a card.
  const HCard({
    required this.child,
    this.padding = const EdgeInsets.all(HoreliaSpacing.s16),
    this.large = false,
    this.onPressed,
    this.semanticLabel,
    super.key,
  });

  /// The content.
  final Widget child;

  /// Space inside the card.
  final EdgeInsetsGeometry padding;

  /// The highlight card: corner 20 and the raised shadow.
  final bool large;

  /// Makes the whole card tappable.
  final VoidCallback? onPressed;

  /// Replaces the label read from the content, for tappable cards.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    Widget card(Set<WidgetState> states) => AnimatedContainer(
      duration: HoreliaMotion.of(context, HoreliaMotion.tap),
      padding: padding,
      decoration: BoxDecoration(
        color: states.contains(WidgetState.pressed)
            ? Color.alphaBlend(
                colors.ink.withValues(alpha: 0.04),
                colors.surface,
              )
            : colors.surface,
        borderRadius: large
            ? HoreliaRadii.cardLgRadius
            : HoreliaRadii.cardRadius,
        boxShadow: [
          ...(large ? HoreliaShadows.raised : HoreliaShadows.card),
          if (states.contains(WidgetState.focused)) ...HoreliaShadows.focusRing,
        ],
      ),
      child: child,
    );

    if (onPressed == null) return card(const {});
    return HPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      builder: (context, states) => card(states),
    );
  }
}
