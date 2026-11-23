import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/loaders.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The card of a place in Início and Descobrir (DS-04, CLI-10, CLI-12): the
/// cover photo, the name with the rating, what it does and how far it is,
/// and the next free time in green.
///
/// [HPlaceCard.compact] is the card over the map (CLI-16), with the photo on
/// the left. [HPlaceCard.row] is the same shape resting in a list, as in
/// Favoritos (CLI-50). The heart goes in [favorite], over the photo.
class HPlaceCard extends StatelessWidget {
  /// The card of the lists.
  const HPlaceCard({
    required this.image,
    required this.name,
    required this.details,
    required this.onPressed,
    this.rating,
    this.reviewCount,
    this.ratingLabel,
    this.nextSlotPrefix,
    this.nextSlot,
    this.favorite,
    super.key,
  }) : nextSlotToday = true,
       _compact = false,
       _row = false;

  /// The card over the map.
  const HPlaceCard.compact({
    required this.image,
    required this.name,
    required this.details,
    required this.onPressed,
    this.rating,
    this.reviewCount,
    this.ratingLabel,
    this.nextSlot,
    this.favorite,
    super.key,
  }) : nextSlotPrefix = null,
       nextSlotToday = true,
       _compact = true,
       _row = false;

  /// The card of a list of saved places, with the photo on the left.
  const HPlaceCard.row({
    required this.image,
    required this.name,
    required this.details,
    required this.onPressed,
    this.rating,
    this.reviewCount,
    this.ratingLabel,
    this.nextSlot,
    this.nextSlotToday = true,
    this.favorite,
    super.key,
  }) : nextSlotPrefix = null,
       _compact = false,
       _row = true;

  /// The cover photo.
  final ImageProvider image;

  /// The name of the place.
  final String name;

  /// What it does and the distance: "Cabelo · Unhas · 450 m".
  final String details;

  /// Opens the place.
  final VoidCallback? onPressed;

  /// The rating, already formatted: "4,9". Null hides it (no reviews yet).
  final String? rating;

  /// What follows the rating in a lighter tone: "(128)", or with the
  /// distance on the compact card: "(128) · 450 m".
  final String? reviewCount;

  /// The rating for screen readers: "Nota 4,9 de 5, 128 avaliações".
  final String? ratingLabel;

  /// What comes before the next free time: "Próximo horário:".
  final String? nextSlotPrefix;

  /// The next free time: "hoje às 16:30". Null hides the line.
  final String? nextSlot;

  /// Whether [nextSlot] is today: green, as something to grab now. On other
  /// days it is written in ink (DS-06).
  final bool nextSlotToday;

  /// The heart, usually an `HFavoriteButton`.
  final Widget? favorite;

  final bool _compact;
  final bool _row;

  /// Height of the cover photo in the list card.
  static const double coverHeight = 148;

  static const double _thumb = 100;
  static const double _rowThumb = 96;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final card = HPressable(
      onPressed: onPressed,
      builder: (context, states) => AnimatedOpacity(
        duration: kThemeChangeDuration,
        opacity: states.contains(WidgetState.pressed) ? 0.92 : 1,
        child: _compact || _row
            ? _sideBody(
                colors,
                // In a list the types of service keep to one line, as on
                // CLI-50; larger text gets the second line back.
                detailsLines:
                    _row && MediaQuery.textScalerOf(context).scale(1) <= 1
                    ? 1
                    : 2,
              )
            : _body(colors),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: _compact
            ? const BorderRadius.all(Radius.circular(18))
            : HoreliaRadii.cardRadius,
        boxShadow: _compact ? HoreliaShadows.raised : HoreliaShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          card,
          if (favorite != null)
            PositionedDirectional(
              top: HoreliaSpacing.s4,
              end: HoreliaSpacing.s4,
              child: favorite!,
            ),
        ],
      ),
    );
  }

  Widget _rating(HoreliaColors colors) => Semantics(
    label: ratingLabel,
    excludeSemantics: ratingLabel != null,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: HoreliaSpacing.s4,
      children: [
        Icon(
          HoreliaIcons.rating,
          size: HoreliaSizes.iconSm,
          color: colors.raspberry,
        ),
        Flexible(
          child: Text.rich(
            TextSpan(
              text: rating,
              children: [
                if (reviewCount != null)
                  TextSpan(
                    text: ' $reviewCount',
                    style: TextStyle(
                      color: colors.muted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HoreliaTextStyles.body.copyWith(
              color: colors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _slot(HoreliaColors colors) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: HoreliaSpacing.s6,
    children: [
      // 16 icon on the 20 line of the text.
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Icon(
          HoreliaIcons.time,
          size: HoreliaSizes.iconSm,
          color: nextSlotToday ? colors.success : colors.muted,
        ),
      ),
      Expanded(
        child: Text.rich(
          TextSpan(
            children: [
              if (nextSlotPrefix != null) TextSpan(text: '$nextSlotPrefix '),
              TextSpan(
                text: nextSlot,
                style: TextStyle(
                  color: nextSlotToday ? colors.success : colors.ink,
                  fontWeight: nextSlotToday ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
          style: HoreliaTextStyles.body.copyWith(color: colors.ink),
        ),
      ),
    ],
  );

  Widget _name(HoreliaColors colors) => Text(
    name,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: HoreliaTextStyles.label.copyWith(color: colors.plum),
  );

  Widget _details(HoreliaColors colors, {int maxLines = 2}) => Text(
    details,
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    style: HoreliaTextStyles.body.copyWith(color: colors.muted),
  );

  Widget _body(HoreliaColors colors) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Image(
        image: image,
        height: coverHeight,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          HoreliaSpacing.s16,
          HoreliaSpacing.s14,
          HoreliaSpacing.s16,
          HoreliaSpacing.s16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: HoreliaSpacing.s8,
              children: [
                Expanded(child: _name(colors)),
                if (rating != null) _rating(colors),
              ],
            ),
            const SizedBox(height: 2),
            _details(colors),
            if (nextSlot != null) ...[
              const SizedBox(height: HoreliaSpacing.s10),
              _slot(colors),
            ],
          ],
        ),
      ),
    ],
  );

  Widget _sideBody(HoreliaColors colors, {required int detailsLines}) =>
      Padding(
        padding: const EdgeInsets.all(HoreliaSpacing.s12),
        child: Row(
          spacing: _row ? HoreliaSpacing.s14 : HoreliaSpacing.s12,
          children: [
            ClipRRect(
              borderRadius: HoreliaRadii.thumbRadius,
              child: Image(
                image: image,
                width: _row ? _rowThumb : _thumb,
                height: _row ? _rowThumb : _thumb,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Padding(
                    // Room for the heart in the corner.
                    padding: EdgeInsetsDirectional.only(
                      end: favorite == null ? 0 : HoreliaSpacing.s32,
                    ),
                    child: _name(colors),
                  ),
                  _details(colors, maxLines: detailsLines),
                  if (rating != null) _rating(colors),
                  if (nextSlot != null) _slot(colors),
                ],
              ),
            ),
          ],
        ),
      );
}

/// The place card while the list loads (CLI-15a): the same shape, in
/// shimmering blocks.
class HPlaceCardSkeleton extends StatelessWidget {
  /// Creates the placeholder.
  const HPlaceCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return ExcludeSemantics(
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: HoreliaRadii.cardRadius,
          boxShadow: HoreliaShadows.card,
        ),
        clipBehavior: Clip.antiAlias,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HSkeleton(
              height: HPlaceCard.coverHeight,
              borderRadius: BorderRadius.zero,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                HoreliaSpacing.s16,
                17,
                HoreliaSpacing.s16,
                HoreliaSpacing.s20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(flex: 52, child: HSkeleton()),
                      Spacer(flex: 28),
                      HSkeleton(width: 64, height: 14),
                    ],
                  ),
                  SizedBox(height: HoreliaSpacing.s8),
                  FractionallySizedBox(
                    widthFactor: 0.74,
                    child: HSkeleton(height: 12),
                  ),
                  SizedBox(height: 18),
                  FractionallySizedBox(
                    widthFactor: 0.58,
                    child: HSkeleton(height: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
