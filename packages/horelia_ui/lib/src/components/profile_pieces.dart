import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/home_pieces.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/components/social_button.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The card at the top of Perfil (CLI-60): the photo, the name in Playfair
/// and a line under it (the e-mail). A tap opens the account data.
class HProfileCard extends StatelessWidget {
  /// Creates the card.
  const HProfileCard({
    required this.name,
    required this.detail,
    required this.onPressed,
    this.image,
    this.semanticLabel,
    super.key,
  });

  /// The person's name.
  final String name;

  /// The line under the name, such as the e-mail.
  final String detail;

  /// Called on tap.
  final VoidCallback? onPressed;

  /// The photo; without one, the profile icon in a baby pink circle.
  final ImageProvider? image;

  /// What a tap does, for screen readers: "Meus dados, Marina Souza".
  final String? semanticLabel;

  /// Width and height of the photo.
  static const double photo = 64;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      builder: (context, states) => AnimatedContainer(
        duration: HoreliaMotion.of(context, HoreliaMotion.tap),
        padding: const EdgeInsetsDirectional.fromSTEB(
          HoreliaSpacing.s14,
          HoreliaSpacing.s14,
          HoreliaSpacing.s12,
          HoreliaSpacing.s14,
        ),
        decoration: BoxDecoration(
          color: states.contains(WidgetState.pressed)
              ? Color.alphaBlend(colors.pressed, colors.surface)
              : colors.surface,
          borderRadius: HoreliaRadii.cardRadius,
          boxShadow: [
            ...HoreliaShadows.card,
            if (states.contains(WidgetState.focused))
              ...HoreliaShadows.focusRing,
          ],
        ),
        child: Row(
          spacing: HoreliaSpacing.s14,
          children: [
            if (image case final image?)
              HAvatar(image: image, size: photo)
            else
              ExcludeSemantics(
                child: Container(
                  width: photo,
                  height: photo,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.babyPink,
                  ),
                  child: Icon(
                    HoreliaIcons.profile,
                    size: HoreliaSizes.iconLg,
                    color: colors.plum,
                  ),
                ),
              ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: HoreliaTextStyles.titleMd.copyWith(
                      color: colors.plum,
                    ),
                  ),
                  // An e-mail has nowhere to break: it shrinks to fit.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      detail,
                      style: HoreliaTextStyles.body.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ExcludeSemantics(
              child: Icon(
                HoreliaIcons.open,
                size: HoreliaSizes.iconMd,
                color: colors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A plum card that invites to something beside the main path (CLI-60, the
/// invitation to Horélia Negócios): a white sentence, a pink line and the
/// arrow.
class HPromoCard extends StatelessWidget {
  /// Creates the card.
  const HPromoCard({
    required this.title,
    required this.message,
    required this.onPressed,
    super.key,
  });

  /// The invitation, in white.
  final String title;

  /// What a tap brings, in baby pink.
  final String message;

  /// Called on tap.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      builder: (context, states) => AnimatedContainer(
        duration: HoreliaMotion.of(context, HoreliaMotion.tap),
        padding: const EdgeInsetsDirectional.fromSTEB(
          HoreliaSpacing.s16,
          HoreliaSpacing.s14,
          HoreliaSpacing.s12,
          HoreliaSpacing.s14,
        ),
        decoration: BoxDecoration(
          color: states.contains(WidgetState.pressed)
              ? Color.alphaBlend(
                  colors.ink.withValues(alpha: 0.18),
                  colors.plum,
                )
              : colors.plum,
          borderRadius: HoreliaRadii.cardRadius,
          boxShadow: states.contains(WidgetState.focused)
              ? HoreliaShadows.focusRing
              : null,
        ),
        child: Row(
          spacing: HoreliaSpacing.s12,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: HoreliaTextStyles.label.copyWith(
                      color: colors.white,
                    ),
                  ),
                  Text(
                    message,
                    style: HoreliaTextStyles.body.copyWith(
                      color: colors.babyPink,
                    ),
                  ),
                ],
              ),
            ),
            ExcludeSemantics(
              child: Icon(
                HoreliaIcons.open,
                size: HoreliaSizes.iconMd,
                color: colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The mark of a sign-in provider on its own, as in the list of ways of
/// signing in linked to an account (CLI-61). Decorative: name the provider
/// in the text beside it.
class HSocialMark extends StatelessWidget {
  /// Creates the mark, [size] tall.
  const HSocialMark({
    required this.provider,
    this.size = HoreliaSizes.iconMd,
    super.key,
  });

  /// Whose mark it is.
  final HSocialProvider provider;

  /// The height; the width follows the drawing.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: switch (provider) {
      HSocialProvider.google => _image('assets/brand/google_g.png'),
      HSocialProvider.apple => _image('assets/brand/apple_mark.png'),
      HSocialProvider.email => Icon(
        HoreliaIcons.email,
        size: size,
        color: HoreliaColors.of(context).plum,
      ),
    },
  );

  Widget _image(String asset) => Image.asset(
    asset,
    package: 'horelia_ui',
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}
