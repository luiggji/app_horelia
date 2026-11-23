import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The card of a service (DS-04): a photo of 64, the name, how long it takes
/// and the price, with the round button that adds it to the booking.
///
/// The chosen one gets a raspberry border of 1.5 and a check; the background
/// never changes. The photo and the texts open the service ([onOpen]); the
/// round button adds or removes it ([onToggle]).
class HServiceCard extends StatelessWidget {
  /// Creates the card.
  const HServiceCard({
    required this.image,
    required this.name,
    required this.duration,
    required this.price,
    required this.selected,
    required this.toggleLabel,
    required this.onToggle,
    this.pricePrefix,
    this.onOpen,
    super.key,
  });

  /// The photo of the service.
  final ImageProvider image;

  /// The name: "Escova modelada".
  final String name;

  /// How long it takes: "45 min".
  final String duration;

  /// The price: "R$ 60,00".
  final String price;

  /// A lighter word before the price when it varies: "a partir de".
  final String? pricePrefix;

  /// Whether it is in the booking.
  final bool selected;

  /// What the round button does: "Adicionar Escova modelada" or "Tirar
  /// Escova modelada".
  final String toggleLabel;

  /// Called by the round button.
  final VoidCallback? onToggle;

  /// Called by a tap on the photo or the texts: opens the service.
  final VoidCallback? onOpen;

  static const double _photo = 64;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: HoreliaTextStyles.label.copyWith(color: colors.plum),
        ),
        Text(
          duration,
          style: HoreliaTextStyles.body.copyWith(color: colors.muted),
        ),
        Text.rich(
          TextSpan(
            children: [
              if (pricePrefix != null)
                TextSpan(
                  text: '$pricePrefix ',
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              TextSpan(text: price),
            ],
          ),
          style: HoreliaTextStyles.body.copyWith(
            color: colors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
    return AnimatedContainer(
      duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      // Drawn over the card, so choosing it never moves what is inside.
      foregroundDecoration: BoxDecoration(
        borderRadius: HoreliaRadii.cardRadius,
        border: Border.all(
          color: selected
              ? colors.raspberry
              : colors.raspberry.withValues(alpha: 0),
          width: HoreliaSizes.strokeEmphasis,
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(
        HoreliaSpacing.s12,
        HoreliaSpacing.s12,
        HoreliaSpacing.s6,
        HoreliaSpacing.s12,
      ),
      child: Row(
        spacing: HoreliaSpacing.s8,
        children: [
          Expanded(
            child: HPressable(
              onPressed: onOpen,
              builder: (context, states) => DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: HoreliaRadii.thumbRadius,
                  boxShadow: states.contains(WidgetState.focused)
                      ? HoreliaShadows.focusRing
                      : null,
                ),
                child: Opacity(
                  opacity: states.contains(WidgetState.pressed) ? 0.72 : 1,
                  child: Row(
                    spacing: HoreliaSpacing.s12,
                    children: [
                      ClipRRect(
                        borderRadius: HoreliaRadii.thumbRadius,
                        child: Image(
                          image: image,
                          width: _photo,
                          height: _photo,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                      ),
                      Expanded(child: texts),
                    ],
                  ),
                ),
              ),
            ),
          ),
          HAddButton(
            selected: selected,
            label: toggleLabel,
            onPressed: onToggle,
          ),
        ],
      ),
    );
  }
}

/// The round button of 36 that adds something to a choice (DS-03): a plus in
/// a raspberry ring, and a white check on raspberry once chosen. The touch
/// area is 48.
class HAddButton extends StatelessWidget {
  /// Creates the button.
  const HAddButton({
    required this.selected,
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// Whether it is chosen.
  final bool selected;

  /// What a tap does, for screen readers: "Adicionar Escova modelada".
  final String label;

  /// Called on tap. Null disables it.
  final VoidCallback? onPressed;

  static const double _circle = 36;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      toggled: selected,
      semanticLabel: label,
      builder: (context, states) {
        final pressed = states.contains(WidgetState.pressed);
        final accent = onPressed == null
            ? colors.muted
            : pressed
            ? colors.raspberryPressed
            : colors.raspberry;
        return SizedBox.square(
          dimension: HoreliaSizes.touchTarget,
          child: Center(
            child: AnimatedContainer(
              duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
              width: _circle,
              height: _circle,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? accent : accent.withValues(alpha: 0),
                border: Border.all(
                  color: accent,
                  width: HoreliaSizes.strokeEmphasis,
                ),
                boxShadow: states.contains(WidgetState.focused)
                    ? HoreliaShadows.focusRing
                    : null,
              ),
              child: Icon(
                selected ? HoreliaIcons.selected : HoreliaIcons.add,
                size: HoreliaSizes.iconMd,
                color: selected ? colors.white : accent,
              ),
            ),
          ),
        );
      },
    );
  }
}
