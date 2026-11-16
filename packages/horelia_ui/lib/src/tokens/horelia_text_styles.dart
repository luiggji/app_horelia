import 'package:flutter/painting.dart';
import 'package:horelia_ui/src/fonts/horelia_fonts.dart';

/// The text styles of `docs/design/design-system.md`.
///
/// They carry font, size, line height and weight, but no color: each widget
/// picks the color from `HoreliaColors`. Nothing is smaller than 12.
abstract final class HoreliaTextStyles {
  static const List<FontFeature> _liningFigures = [FontFeature.liningFigures()];

  static TextStyle _playfair(double size, double lineHeight) => TextStyle(
    fontFamily: HoreliaFonts.playfair,
    package: HoreliaFonts.package,
    fontSize: size,
    height: lineHeight / size,
    fontWeight: FontWeight.w600,
    fontFeatures: _liningFigures,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static TextStyle _montserrat(
    double size,
    double lineHeight, [
    FontWeight weight = FontWeight.w400,
  ]) => TextStyle(
    fontFamily: HoreliaFonts.montserrat,
    package: HoreliaFonts.package,
    fontSize: size,
    height: lineHeight / size,
    fontWeight: weight,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Playfair 600, 32/40: the highlighted number (the place's rating).
  static final TextStyle displayLg = _playfair(32, 40);

  /// Playfair 600, 30/36: the welcome phrases.
  static final TextStyle displayMd = _playfair(30, 36);

  /// Playfair 600, 28/36: screen title and salon name over the cover.
  static final TextStyle titleLg = _playfair(28, 36);

  /// Playfair 600, 22/28: sheet title, empty state title, date on the ticket.
  static final TextStyle titleMd = _playfair(22, 28);

  /// Playfair 600, 18/24: salon name on the appointment card.
  static final TextStyle titleSm = _playfair(18, 24);

  /// Montserrat 600, 18/24: section title and totals in reais.
  static final TextStyle headline = _montserrat(18, 24, FontWeight.w600);

  /// Montserrat 600, 16/22: card and row titles.
  static final TextStyle label = _montserrat(16, 22, FontWeight.w600);

  /// Montserrat 400, 16/24: reading text and fields.
  static final TextStyle bodyLg = _montserrat(16, 24);

  /// Montserrat 600, 16/24: button text.
  static final TextStyle button = _montserrat(16, 24, FontWeight.w600);

  /// Montserrat 400, 14/20: the default text of the app. Use 500 or 600
  /// through [TextStyle.copyWith] when the screen asks for it.
  static final TextStyle body = _montserrat(14, 20);

  /// Montserrat 400, 12/16: captions, tags and the bottom bar labels.
  static final TextStyle caption = _montserrat(12, 16);

  /// Montserrat 600, 12/16, upper case with 0.6 of letter spacing: a short
  /// label above a value. Write the text in upper case.
  static final TextStyle overline = _montserrat(
    12,
    16,
    FontWeight.w600,
  ).copyWith(letterSpacing: 0.6);

  /// Every style by its token name, in the order of the document.
  static Map<String, TextStyle> get all => {
    'displayLg': displayLg,
    'displayMd': displayMd,
    'titleLg': titleLg,
    'titleMd': titleMd,
    'titleSm': titleSm,
    'headline': headline,
    'label': label,
    'bodyLg': bodyLg,
    'body': body,
    'caption': caption,
    'overline': overline,
  };
}
