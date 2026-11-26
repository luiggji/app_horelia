import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/button.dart';
import 'package:horelia_ui/src/components/identity.dart';
import 'package:horelia_ui/src/components/link.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The next free time of a professional: a clock and "Hoje às 15:00", green
/// when it is [soon] (today) and plain otherwise.
class _NextSlot extends StatelessWidget {
  const _NextSlot({required this.text, required this.soon});

  final String text;
  final bool soon;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final color = soon ? colors.success : colors.ink;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s6,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            HoreliaIcons.time,
            size: HoreliaSizes.iconSm,
            color: soon ? colors.success : colors.muted,
          ),
        ),
        Flexible(
          child: Text(
            text,
            style: HoreliaTextStyles.body.copyWith(
              color: color,
              fontWeight: soon ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// A professional on the "Equipe" tab of a place (CLI-22): photo with the
/// ring in the salon's color, name, what she does, her next free time, up to
/// three photos of her work and the ways forward.
///
/// There are no stars here: the rating belongs to the place.
class HProfessionalCard extends StatelessWidget {
  /// Creates the card.
  const HProfessionalCard({
    required this.ringColor,
    required this.name,
    required this.role,
    required this.profileLabel,
    required this.onProfile,
    required this.actionLabel,
    required this.onAction,
    this.photo,
    this.initials = '',
    this.actionSemanticLabel,
    this.nextSlot,
    this.nextSlotSoon = true,
    this.portfolio = const [],
    this.morePhotos = 0,
    this.portfolioLabel,
    super.key,
  });

  /// Her photo; without one, her [initials] show.
  final ImageProvider? photo;

  /// One or two letters for when there is no photo.
  final String initials;

  /// The color the salon chose, around the photo.
  final Color ringColor;

  /// Her name: "Ana Paula".
  final String name;

  /// What she does: "Cabeleireira · cor e cachos".
  final String role;

  /// Her next free time: "Hoje às 15:00".
  final String? nextSlot;

  /// Whether [nextSlot] is today (green) or later (plain).
  final bool nextSlotSoon;

  /// Up to three photos of her work.
  final List<ImageProvider> portfolio;

  /// How many photos are not shown: "+9" over the last one.
  final int morePhotos;

  /// What the photos open, for screen readers: "Ver o portfólio da Ana
  /// Paula, 12 fotos".
  final String? portfolioLabel;

  /// The link to her page: "Ver perfil e portfólio".
  final String profileLabel;

  /// Opens her page; the photos open it too.
  final VoidCallback? onProfile;

  /// The button: "Agendar".
  final String actionLabel;

  /// What the button does, for screen readers: "Agendar com Ana Paula".
  final String? actionSemanticLabel;

  /// Called by the button.
  final VoidCallback? onAction;

  static const double _thumbHeight = 76;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final shown = portfolio.take(3).toList();
    final action = HButton.outline(
      label: actionLabel,
      size: HButtonSize.compact,
      expand: false,
      onPressed: onAction,
    );
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        HoreliaSpacing.s16,
        HoreliaSpacing.s16,
        HoreliaSpacing.s16,
        HoreliaSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: HoreliaSpacing.s14,
            children: [
              if (photo != null)
                HPersonPhoto(image: photo!, ringColor: ringColor)
              else
                HInitials(initials: initials, size: 64),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.plum,
                      ),
                    ),
                    // A professional who wrote no role shows only her
                    // name.
                    if (role.isNotEmpty)
                      Text(
                        role,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    if (nextSlot != null)
                      _NextSlot(text: nextSlot!, soon: nextSlotSoon),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: HoreliaSpacing.s12),
          if (shown.isEmpty)
            Container(height: HoreliaSizes.strokeHairline, color: colors.line)
          else
            HPressable(
              onPressed: onProfile,
              semanticLabel: portfolioLabel,
              builder: (context, states) => Opacity(
                opacity: states.contains(WidgetState.pressed) ? 0.8 : 1,
                child: Row(
                  spacing: HoreliaSpacing.s6,
                  children: [
                    for (final (index, image) in shown.indexed)
                      Expanded(
                        child: ClipRRect(
                          borderRadius: HoreliaRadii.thumbRadius,
                          child: Stack(
                            fit: StackFit.passthrough,
                            children: [
                              Image(
                                image: image,
                                height: _thumbHeight,
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                              ),
                              if (index == shown.length - 1 && morePhotos > 0)
                                Positioned.fill(
                                  child: ColoredBox(
                                    color: colors.ink.withValues(alpha: 0.56),
                                    child: Center(
                                      child: Text(
                                        '+$morePhotos',
                                        style: HoreliaTextStyles.button
                                            .copyWith(color: colors.white),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    // Fewer than three photos keep their size.
                    for (var i = shown.length; i < 3; i++) const Spacer(),
                  ],
                ),
              ),
            ),
          const SizedBox(height: HoreliaSpacing.s4),
          // Side by side, or one under the other when they do not fit
          // (large text).
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: HoreliaSpacing.s12,
            children: [
              HLink(label: profileLabel, onPressed: onProfile),
              if (actionSemanticLabel == null)
                action
              else
                Semantics(
                  label: actionSemanticLabel,
                  button: true,
                  excludeSemantics: true,
                  onTap: onAction,
                  child: action,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A professional to choose when booking (DS-04): a photo of 96 with the
/// ring in the salon's color, her name, what she does and her next free
/// time. The chosen one gets the raspberry border and a check. No stars: the
/// rating belongs to the place.
class HProfessionalOption extends StatelessWidget {
  /// Creates the card.
  const HProfessionalOption({
    required this.photo,
    required this.ringColor,
    required this.name,
    required this.selected,
    required this.onPressed,
    this.role,
    this.nextSlot,
    this.nextSlotSoon = true,
    super.key,
  });

  /// Her photo.
  final ImageProvider photo;

  /// The color the salon chose, around the photo.
  final Color ringColor;

  /// Her name.
  final String name;

  /// What she does: "Cor e cachos".
  final String? role;

  /// Her next free time: "Hoje às 15:00".
  final String? nextSlot;

  /// Whether [nextSlot] is today (green) or later (plain).
  final bool nextSlotSoon;

  /// Whether she is the chosen one.
  final bool selected;

  /// Called on tap.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      checked: selected,
      isButton: false,
      builder: (context, states) => AnimatedContainer(
        duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
        constraints: const BoxConstraints(minHeight: 216),
        padding: const EdgeInsets.fromLTRB(
          HoreliaSpacing.s12,
          HoreliaSpacing.s20,
          HoreliaSpacing.s12,
          HoreliaSpacing.s16,
        ),
        decoration: BoxDecoration(
          color: states.contains(WidgetState.pressed)
              ? Color.alphaBlend(colors.pressed, colors.surface)
              : colors.surface,
          borderRadius: HoreliaRadii.cardLgRadius,
          boxShadow: [
            ...HoreliaShadows.card,
            if (states.contains(WidgetState.focused))
              ...HoreliaShadows.focusRing,
          ],
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: HoreliaRadii.cardLgRadius,
          border: Border.all(
            color: selected ? colors.raspberry : colors.line,
            width: selected
                ? HoreliaSizes.strokeEmphasis
                : HoreliaSizes.strokeHairline,
          ),
        ),
        child: Stack(
          alignment: Alignment.topCenter,
          // The check sits on the corner, over the padding of the card.
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HPersonPhoto(image: photo, ringColor: ringColor, size: 96),
                const SizedBox(height: HoreliaSpacing.s12),
                Text(
                  name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: HoreliaTextStyles.label.copyWith(color: colors.plum),
                ),
                if (role != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    role!,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
                if (nextSlot != null) ...[
                  const SizedBox(height: HoreliaSpacing.s8),
                  _NextSlot(text: nextSlot!, soon: nextSlotSoon),
                ],
              ],
            ),
            if (selected)
              PositionedDirectional(
                top: -8,
                end: 0,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.raspberry,
                  ),
                  child: Icon(
                    HoreliaIcons.selected,
                    size: HoreliaSizes.iconSm,
                    color: colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A photo of a professional's work (CLI-23): a square with a small label of
/// what was done over it. A tap opens the photo.
class HPortfolioThumb extends StatelessWidget {
  /// Creates the photo.
  const HPortfolioThumb({
    required this.image,
    required this.semanticLabel,
    required this.onPressed,
    this.tag,
    super.key,
  });

  /// The photo.
  final ImageProvider image;

  /// What was done, in a word: "Mechas".
  final String? tag;

  /// What the photo shows and what a tap does, for screen readers.
  final String semanticLabel;

  /// Called on tap.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      builder: (context, states) => AspectRatio(
        aspectRatio: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: HoreliaRadii.thumbRadius,
            boxShadow: states.contains(WidgetState.focused)
                ? HoreliaShadows.focusRing
                : null,
          ),
          child: ClipRRect(
            borderRadius: HoreliaRadii.thumbRadius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image(image: image, fit: BoxFit.cover),
                if (states.contains(WidgetState.pressed))
                  ColoredBox(color: colors.ink.withValues(alpha: 0.16)),
                if (tag != null)
                  PositionedDirectional(
                    start: HoreliaSpacing.s6,
                    end: HoreliaSpacing.s6,
                    bottom: HoreliaSpacing.s6,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 20),
                        padding: const EdgeInsets.symmetric(
                          horizontal: HoreliaSpacing.s8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.ink.withValues(alpha: 0.74),
                          borderRadius: HoreliaRadii.pillRadius,
                        ),
                        // The tag shrinks to fit the photo, never cut.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            tag!,
                            style: HoreliaTextStyles.caption.copyWith(
                              color: colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
