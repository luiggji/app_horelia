import 'package:flutter/material.dart';
import 'package:horelia_ui/src/fonts/horelia_fonts.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The Material theme of the Horélia apps, built only from tokens.
///
/// Component themes (buttons, fields, chips, bars) come with the components
/// in block 5 of Sprint 0.
abstract final class HoreliaTheme {
  /// The light theme, the only one in the MVP.
  static ThemeData light() => _build(HoreliaColors.light, Brightness.light);

  static ThemeData _build(HoreliaColors colors, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.raspberry,
      onPrimary: colors.white,
      primaryContainer: colors.babyPink,
      onPrimaryContainer: colors.plum,
      secondary: colors.plum,
      onSecondary: colors.white,
      secondaryContainer: colors.babyPink,
      onSecondaryContainer: colors.plum,
      tertiary: colors.lilac,
      onTertiary: colors.plum,
      error: colors.error,
      onError: colors.white,
      errorContainer: colors.errorBg,
      onErrorContainer: colors.error,
      surface: colors.surface,
      onSurface: colors.ink,
      onSurfaceVariant: colors.muted,
      surfaceContainerLowest: colors.surface,
      surfaceContainerLow: colors.surface,
      surfaceContainer: colors.surface,
      surfaceContainerHigh: colors.surface,
      surfaceContainerHighest: colors.line,
      outline: colors.taupe,
      outlineVariant: colors.line,
      scrim: colors.scrim,
      shadow: colors.plum,
      inverseSurface: colors.ink,
      onInverseSurface: colors.white,
      inversePrimary: colors.babyPink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.offWhite,
      canvasColor: colors.offWhite,
      fontFamily: HoreliaFonts.montserrat,
      package: HoreliaFonts.package,
      textTheme: _textTheme(colors),
      iconTheme: IconThemeData(color: colors.plum, size: HoreliaSizes.iconLg),
      dividerTheme: DividerThemeData(
        color: colors.line,
        thickness: HoreliaSizes.strokeHairline,
        space: HoreliaSizes.strokeHairline,
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: [colors],
    );
  }

  /// Maps the token styles onto the Material roles, with the default color of
  /// each role: titles in plum, reading text in ink, small text in muted.
  static TextTheme _textTheme(HoreliaColors colors) => TextTheme(
    displayLarge: HoreliaTextStyles.displayLg.copyWith(color: colors.plum),
    displayMedium: HoreliaTextStyles.displayMd.copyWith(color: colors.plum),
    displaySmall: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
    headlineLarge: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
    headlineMedium: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
    headlineSmall: HoreliaTextStyles.titleSm.copyWith(color: colors.plum),
    titleLarge: HoreliaTextStyles.headline.copyWith(color: colors.plum),
    titleMedium: HoreliaTextStyles.label.copyWith(color: colors.plum),
    titleSmall: HoreliaTextStyles.body.copyWith(
      color: colors.plum,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
    bodyMedium: HoreliaTextStyles.body.copyWith(color: colors.ink),
    bodySmall: HoreliaTextStyles.caption.copyWith(color: colors.muted),
    labelLarge: HoreliaTextStyles.button.copyWith(color: colors.ink),
    labelMedium: HoreliaTextStyles.caption.copyWith(
      color: colors.muted,
      fontWeight: FontWeight.w600,
    ),
    labelSmall: HoreliaTextStyles.overline.copyWith(color: colors.muted),
  );
}
