import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/brand.dart';
import 'package:horelia_ui/src/components/link.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The top of Início (CLI-10, CLI-11): the symbol with the name of the brand
/// and, on the right, the bell and the photo, or "Entrar" for a guest.
///
/// [divider] draws the line that shows once the content scrolls under it.
class HBrandBar extends StatelessWidget {
  /// Creates the bar.
  const HBrandBar({
    required this.brandLabel,
    this.actions = const [],
    this.divider = false,
    super.key,
  });

  /// The name read by screen readers: "Horélia".
  final String brandLabel;

  /// What sits on the right.
  final List<Widget> actions;

  /// The line under the bar.
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return SafeArea(
      bottom: false,
      child: Container(
        constraints: const BoxConstraints(minHeight: HoreliaSizes.topBar),
        padding: const EdgeInsetsDirectional.only(
          start: HoreliaSpacing.s20,
          end: HoreliaSpacing.s12,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: divider ? colors.line : colors.line.withValues(alpha: 0),
            ),
          ),
        ),
        child: Row(
          children: [
            Semantics(
              header: true,
              label: brandLabel,
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 3,
                  children: [
                    const HBrandSymbol(size: 32),
                    Image.asset(
                      'assets/brand/wordmark.png',
                      package: 'horelia_ui',
                      height: 20,
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// A person's photo in a circle, with the white border and the pink ring of
/// the brand (CLI-10). Wrap it in [HAvatarButton] to make it tappable.
class HAvatar extends StatelessWidget {
  /// Creates the photo.
  const HAvatar({required this.image, this.size = 38, super.key});

  /// The photo.
  final ImageProvider image;

  /// Width and height, with the border.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.babyPink,
        border: Border.all(
          color: colors.surface,
          width: HoreliaSizes.strokeRing,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.babyPink,
            spreadRadius: HoreliaSizes.strokeEmphasis,
          ),
        ],
      ),
      child: ClipOval(
        child: Image(
          image: image,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

/// The photo that opens the profile, with a 48 touch area.
class HAvatarButton extends StatelessWidget {
  /// Creates the button.
  const HAvatarButton({
    required this.image,
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// The photo.
  final ImageProvider image;

  /// What a tap does: "Meu perfil".
  final String label;

  /// Called on tap.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => HPressable(
    onPressed: onPressed,
    semanticLabel: label,
    builder: (context, states) => SizedBox.square(
      dimension: HoreliaSizes.touchTarget,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: states.contains(WidgetState.focused)
                ? HoreliaShadows.focusRing
                : null,
          ),
          child: HAvatar(image: image),
        ),
      ),
    ),
  );
}

/// One type of service in the row of Início (CLI-10): a round photo with its
/// name below.
class HNicheItem extends StatelessWidget {
  /// Creates the item.
  const HNicheItem({
    required this.image,
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// The photo of the type of service.
  final ImageProvider image;

  /// Its name: "Cabelo".
  final String label;

  /// Opens the places that do it.
  final VoidCallback? onPressed;

  /// Width and height of the photo.
  static const double photo = 64;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states) => ConstrainedBox(
        constraints: const BoxConstraints(minWidth: photo),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: HoreliaSpacing.s8,
          children: [
            Container(
              width: photo,
              height: photo,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.babyPink,
                border: Border.all(
                  color: colors.surface,
                  width: HoreliaSizes.strokeRing,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.babyPink,
                    spreadRadius: HoreliaSizes.strokeEmphasis,
                  ),
                  HoreliaShadows.css(
                    0,
                    6,
                    14,
                    colors.plum.withValues(alpha: 0.10),
                  ),
                  if (states.contains(WidgetState.focused))
                    ...HoreliaShadows.focusRing,
                ],
              ),
              child: ClipOval(
                child: Image(
                  image: image,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            Text(
              label,
              maxLines: 1,
              style: HoreliaTextStyles.caption.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The plum banner of Início (CLI-10): a sentence of the brand over a photo
/// and one way forward in a white pill.
class HHeroBanner extends StatelessWidget {
  /// Creates the banner.
  const HHeroBanner({
    required this.image,
    required this.title,
    required this.actionLabel,
    required this.onPressed,
    super.key,
  });

  /// The photo on the right, fading into plum.
  final ImageProvider image;

  /// The sentence: "Seu tempo também é beleza".
  final String title;

  /// The way forward: "Agendar agora".
  final String actionLabel;

  /// Called on tap, anywhere on the banner.
  final VoidCallback? onPressed;

  static const double _minHeight = 156;
  static const double _photoWidth = 176;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: '$title. $actionLabel',
      builder: (context, states) => Container(
        constraints: const BoxConstraints(minHeight: _minHeight),
        decoration: BoxDecoration(
          color: colors.plum,
          borderRadius: HoreliaRadii.cardLgRadius,
          boxShadow: [
            HoreliaShadows.css(0, 8, 24, colors.plum.withValues(alpha: 0.16)),
            if (states.contains(WidgetState.focused))
              ...HoreliaShadows.focusRing,
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            PositionedDirectional(
              end: 0,
              top: 0,
              bottom: 0,
              width: _photoWidth,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    stops: const [0, 0.3, 0.72],
                    colors: [
                      colors.plum,
                      colors.plum.withValues(alpha: 0.72),
                      colors.plum.withValues(alpha: 0),
                    ],
                  ),
                ),
                child: Image(
                  image: image,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                HoreliaSpacing.s20,
                HoreliaSpacing.s20,
                134,
                HoreliaSpacing.s20,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: _minHeight - HoreliaSpacing.s20 * 2,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: HoreliaSpacing.s12,
                  children: [
                    Text(
                      title,
                      style: HoreliaTextStyles.titleMd.copyWith(
                        color: colors.white,
                      ),
                    ),
                    Container(
                      constraints: const BoxConstraints(minHeight: 36),
                      padding: const EdgeInsetsDirectional.only(
                        start: HoreliaSpacing.s16,
                        end: HoreliaSpacing.s12,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: HoreliaRadii.pillRadius,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: HoreliaSpacing.s8,
                        children: [
                          Flexible(
                            child: Text(
                              actionLabel,
                              style: HoreliaTextStyles.body.copyWith(
                                color: colors.plum,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Icon(
                            HoreliaIcons.forward,
                            size: HoreliaSizes.iconSm,
                            color: colors.plum,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The title of a section of a screen, with an optional link on the right:
/// "Perto de você" and "Ver no mapa" (CLI-10).
class HSectionHeader extends StatelessWidget {
  /// Creates the title.
  const HSectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// The title of the section.
  final String title;

  /// The link on the right.
  final String? actionLabel;

  /// Called by the link.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Row(
      spacing: HoreliaSpacing.s12,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: HoreliaTextStyles.headline.copyWith(color: colors.plum),
            ),
          ),
        ),
        if (actionLabel != null)
          HLink(label: actionLabel!, onPressed: onAction),
      ],
    );
  }
}

/// A small label over a group of choices, with an icon (the filters of
/// CLI-13: "Ordenar por", "Quando"). [trailing] shows the chosen value.
class HGroupLabel extends StatelessWidget {
  /// Creates the label.
  const HGroupLabel({required this.label, this.icon, this.trailing, super.key});

  /// The name of the group.
  final String label;

  /// A small icon before it.
  final IconData? icon;

  /// The chosen value, on the right: "R$ 40,00 a R$ 150,00".
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Row(
      spacing: HoreliaSpacing.s8,
      children: [
        if (icon != null)
          Icon(icon, size: HoreliaSizes.iconSm, color: colors.plum),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              label,
              style: HoreliaTextStyles.body.copyWith(
                color: colors.plum,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: HoreliaTextStyles.body.copyWith(
              color: colors.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }
}
