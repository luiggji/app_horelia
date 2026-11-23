import 'package:flutter/material.dart';
import 'package:horelia_ui/src/fonts/horelia_fonts.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';

/// The logo of a place (DS-04 and DS-02): always a white circle with a ring
/// in the color of the place. Without an [image], its initials in the same
/// color. The circle is never filled with the color of the place.
///
/// Sizes of the V2 screens: 20 on a list card, 24 on small headers, 32 next
/// to a title, 44 on the appointment ticket and 64 over the cover.
class HPlaceMonogram extends StatelessWidget {
  /// Creates the logo. It is a drawing: name the place in the text next to
  /// it.
  const HPlaceMonogram({
    required this.initials,
    required this.color,
    this.size = 44,
    this.image,
    super.key,
  });

  /// Two letters of the name of the place, such as "BF".
  final String initials;

  /// The color the place chose.
  final Color color;

  /// Width and height.
  final double size;

  /// The logo the place sent, when it has one.
  final ImageProvider? image;

  /// The lowest contrast the initials may have on the circle (AA for text).
  static const double minContrast = 4.5;

  /// [color], darkened step by step until it reads on [background] (DS-02,
  /// "Cor clara demais?").
  static Color readable(Color color, Color background) {
    var tone = color;
    for (
      var step = 0;
      step < 12 && HoreliaColors.contrastRatio(tone, background) < minContrast;
      step++
    ) {
      tone = Color.lerp(tone, const Color(0xFF000000), 0.12)!;
    }
    return tone;
  }

  double get _ring => size <= 28
      ? 1.5
      : size < 64
      ? 2
      : 3;

  // The initials follow the logo: 8 in the logo of 20, 18 in the one of 44.
  double get _fontSize => size >= 64 ? 22 : (size * 0.415).roundToDouble();

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final tone = readable(color, colors.surface);
    final logo = image;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.surface,
          border: Border.all(color: tone, width: _ring),
          image: logo == null
              ? null
              : DecorationImage(image: logo, fit: BoxFit.cover),
        ),
        child: logo == null
            ? Text(
                initials,
                maxLines: 1,
                // A drawing, not text: it keeps the size of the logo.
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: HoreliaFonts.playfair,
                  package: HoreliaFonts.package,
                  fontSize: _fontSize,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: tone,
                ),
              )
            : null,
      ),
    );
  }
}
