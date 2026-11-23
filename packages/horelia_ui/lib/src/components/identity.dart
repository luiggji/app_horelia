import 'package:flutter/material.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The rules of DS-02 for the color a salon chooses.
///
/// The color shows only in details: the ring of the logo and of the photos
/// of the team, the marker of a category, the border of the salon's reply and
/// the line beside its phrase. It never fills a button, a banner or any large
/// area, and nothing to tap takes it.
abstract final class HSalonAccent {
  /// The contrast text needs over its background (WCAG AA).
  static const double minContrast = 4.5;

  /// [accent] as it can be read over [background]: the same hue, darkened
  /// step by step until it reaches [minContrast]. A color that already reads
  /// well comes back unchanged.
  static Color readable(Color accent, Color background) {
    var hsl = HSLColor.fromColor(accent.withValues(alpha: 1));
    while (HoreliaColors.contrastRatio(hsl.toColor(), background) <
            minContrast &&
        hsl.lightness > 0) {
      hsl = hsl.withLightness((hsl.lightness - 0.02).clamp(0, 1));
    }
    return hsl.toColor();
  }
}

/// The logo of a salon (DS-02, DS-04): always a light circle with a ring in
/// the salon's color. Without an image, its initials in the same color,
/// darkened when it would not read. The circle is never filled with the color.
class HSalonLogo extends StatelessWidget {
  /// Creates the logo. Sizes of the screens: 20 on a list card, 24 on small
  /// headers, 28 in the booking bar, 32 next to a title, 44 on the
  /// appointment ticket and 64 over the cover.
  const HSalonLogo({
    required this.initials,
    required this.accent,
    this.image,
    this.size = defaultSize,
    this.onCover = false,
    super.key,
  });

  /// The size when none is given: the booking bar and the bar of a place.
  static const double defaultSize = 28;

  /// One or two letters shown while the salon has no logo image.
  final String initials;

  /// The color the salon chose.
  final Color accent;

  /// The logo the salon sent.
  final ImageProvider? image;

  /// Width and height.
  final double size;

  /// Over the cover photo: a light edge and a shadow lift it from the photo.
  final bool onCover;

  // Ring and initials as the screens draw them: 1.5 and 8 in the logo of
  // 20, 2 and 18 in the one of 44, 3 and 22 over the cover.
  double get _ring => size <= 28
      ? 1.5
      : size < 64
      ? 2
      : 3;

  double get _fontSize => size >= 64 ? 22 : (size * 0.415).roundToDouble();

  static final List<BoxShadow> _coverShadow = [
    HoreliaShadows.css(0, 6, 16, const Color.fromRGBO(69, 36, 58, 0.3)),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final readable = HSalonAccent.readable(accent, colors.surface);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.surface,
          boxShadow: onCover
              ? [
                  BoxShadow(color: colors.surface, spreadRadius: 2),
                  ..._coverShadow,
                ]
              : null,
        ),
        // The ring goes over the image, so the logo never covers it.
        foregroundDecoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: accent, width: _ring),
        ),
        child: image != null
            ? ClipOval(
                child: Image(
                  image: image!,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                ),
              )
            : Text(
                initials,
                maxLines: 1,
                textScaler: TextScaler.noScaling,
                style: HoreliaTextStyles.titleSm.copyWith(
                  fontSize: _fontSize,
                  height: 1.3,
                  color: readable,
                ),
              ),
      ),
    );
  }
}

/// The photo of a professional (DS-04): a circle with a light edge and a ring
/// in the salon's color around it.
class HPersonPhoto extends StatelessWidget {
  /// Creates the photo. Sizes of the screens: 32, 64 and 96.
  const HPersonPhoto({
    required this.image,
    required this.ringColor,
    this.size = 64,
    this.raised = false,
    super.key,
  });

  /// The photo.
  final ImageProvider image;

  /// The color of the ring: the salon's.
  final Color ringColor;

  /// Width and height of the photo; the ring is drawn outside it.
  final double size;

  /// Adds the soft shadow of the professional's own page (CLI-23).
  final bool raised;

  static final List<BoxShadow> _raisedShadow = [
    HoreliaShadows.css(0, 8, 20, const Color.fromRGBO(107, 59, 82, 0.14)),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final edge = size >= 96 ? 3.0 : 2.0;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        // The light edge between the photo and the ring.
        padding: EdgeInsets.all(edge),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.surface,
          boxShadow: [
            BoxShadow(color: ringColor, spreadRadius: size < 44 ? 1.5 : 2),
            if (raised) ..._raisedShadow,
          ],
        ),
        child: ClipOval(
          child: ColoredBox(
            color: colors.line,
            child: Image(
              image: image,
              width: size - 2 * edge,
              height: size - 2 * edge,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}

/// A person without a photo (DS-04): the initials on a baby pink circle, as
/// the author of a review.
class HInitials extends StatelessWidget {
  /// Creates the circle.
  const HInitials({required this.initials, this.size = 40, super.key});

  /// One or two letters.
  final String initials;

  /// Width and height.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.babyPink,
        ),
        child: Text(
          initials,
          maxLines: 1,
          textScaler: TextScaler.noScaling,
          style: HoreliaTextStyles.body.copyWith(
            // 14 on the circle of 40, and in proportion on larger ones.
            fontSize: size * 0.35,
            color: colors.plum,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// The title of a category of services (CLI-20), with the small marker in
/// the salon's color.
class HCategoryTitle extends StatelessWidget {
  /// Creates the title.
  const HCategoryTitle({required this.title, required this.accent, super.key});

  /// The category: "Cabelo".
  final String title;

  /// The color the salon chose.
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Row(
      spacing: HoreliaSpacing.s8,
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: const BorderRadius.all(Radius.circular(2)),
          ),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: HoreliaTextStyles.headline.copyWith(color: colors.plum),
            ),
          ),
        ),
      ],
    );
  }
}

/// The phrase of the salon on its "Sobre" tab (CLI-25): Playfair, with a line
/// in the salon's color beside it and a short text below.
class HSalonPhrase extends StatelessWidget {
  /// Creates the block.
  const HSalonPhrase({
    required this.phrase,
    required this.accent,
    this.text,
    super.key,
  });

  /// The phrase the salon chose: "Beleza com calma, do seu jeito."
  final String phrase;

  /// The color the salon chose.
  final Color accent;

  /// What the salon says about itself, in one or two sentences.
  final String? text;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s12,
        children: [
          Container(
            width: 3,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: const BorderRadius.all(Radius.circular(2)),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  phrase,
                  style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
                ),
                if (text != null) ...[
                  const SizedBox(height: HoreliaSpacing.s4),
                  Text(
                    text!,
                    style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
