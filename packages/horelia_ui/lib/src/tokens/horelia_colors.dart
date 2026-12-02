import 'package:flutter/material.dart';

/// The color tokens of `docs/design/design-system.md`, as a theme extension.
///
/// Widgets read them with `HoreliaColors.of(context)`, never with a color
/// literal (CLAUDE.md, section 6). Only the light theme exists in the MVP; a
/// dark instance can be added later with the same token names.
@immutable
class HoreliaColors extends ThemeExtension<HoreliaColors> {
  /// Creates a full set of color tokens.
  const HoreliaColors({
    required this.raspberry,
    required this.raspberryPressed,
    required this.plum,
    required this.babyPink,
    required this.lilac,
    required this.taupe,
    required this.offWhite,
    required this.ink,
    required this.muted,
    required this.surface,
    required this.line,
    required this.white,
    required this.success,
    required this.successBg,
    required this.warning,
    required this.warningBg,
    required this.error,
    required this.errorBg,
    required this.scrim,
    required this.skeleton,
    required this.skeletonShine,
  });

  /// The light theme, with the values of the V2 screens.
  static const HoreliaColors light = HoreliaColors(
    raspberry: Color(0xFFB63B64),
    raspberryPressed: Color(0xFFA03458),
    plum: Color(0xFF6B3B52),
    babyPink: Color(0xFFFAD8E2),
    lilac: Color(0xFFC9A1D9),
    taupe: Color(0xFFC9A7A3),
    offWhite: Color(0xFFF8F5F2),
    ink: Color(0xFF45243A),
    muted: Color(0xFF7A5A67),
    surface: Color(0xFFFFFDFB),
    line: Color(0xFFEBDDDC),
    white: Color(0xFFFFFFFF),
    success: Color(0xFF2F6B4F),
    successBg: Color(0xFFE4F0E8),
    warning: Color(0xFF8A5A0B),
    warningBg: Color(0xFFFBF0DC),
    error: Color(0xFFA3262E),
    errorBg: Color(0xFFFBE9E7),
    scrim: Color(0x7545243A),
    skeleton: Color(0xFFEBDDDC),
    skeletonShine: Color(0xFFF6EEED),
  );

  /// The tokens of the closest theme, or [light] when the theme has none.
  static HoreliaColors of(BuildContext context) =>
      Theme.of(context).extension<HoreliaColors>() ?? light;

  /// Framboesa: main button, link, selection and what is active.
  final Color raspberry;

  /// Main button while it is pressed.
  final Color raspberryPressed;

  /// Ameixa: titles, icons and names.
  final Color plum;

  /// Rosa bebê: tags, notices and small highlighted backgrounds.
  final Color babyPink;

  /// Lilás: decoration only, never text.
  final Color lilac;

  /// Taupe: field border, sheet handle and empty option. Never text.
  final Color taupe;

  /// Background of every screen.
  final Color offWhite;

  /// Tinta: reading text.
  final Color ink;

  /// Apoio: supporting text, captions and secondary icons.
  final Color muted;

  /// How much of an icon shows while a control is locked, as the close
  /// button of CLI-44 while the review is sent (`opacity: .38`). Only for
  /// a control that cannot be used then: its text keeps a token color.
  static const double lockedIconOpacity = 0.38;

  /// How much of a picture shows while a control is locked, as the stars of
  /// CLI-44 while the review is sent (`opacity: .48`). Only for a control
  /// that cannot be used then: its text keeps a token color.
  static const double lockedOpacity = 0.48;

  /// The veil over a row, card or chip while it is pressed (DS-03,
  /// "tocado"): ink at 4%.
  Color get pressed => ink.withValues(alpha: 0.04);

  /// Cards, fields, bars and sheets.
  final Color surface;

  /// Dividers, chip borders, tracks and the disabled button.
  final Color line;

  /// Text on raspberry and on photos.
  final Color white;

  /// Success text and icons: done, available, open.
  final Color success;

  /// Background behind [success].
  final Color successBg;

  /// Warning text and icons: few slots left, outside the deadline.
  final Color warning;

  /// Background behind [warning].
  final Color warningBg;

  /// Error text and icons: field errors, cancel and delete.
  final Color error;

  /// Background behind [error].
  final Color errorBg;

  /// Darkens the screen behind a bottom sheet (ink at 46%).
  final Color scrim;

  /// Base of the loading skeleton.
  final Color skeleton;

  /// Highlight that sweeps across the loading skeleton.
  final Color skeletonShine;

  @override
  HoreliaColors copyWith({
    Color? raspberry,
    Color? raspberryPressed,
    Color? plum,
    Color? babyPink,
    Color? lilac,
    Color? taupe,
    Color? offWhite,
    Color? ink,
    Color? muted,
    Color? surface,
    Color? line,
    Color? white,
    Color? success,
    Color? successBg,
    Color? warning,
    Color? warningBg,
    Color? error,
    Color? errorBg,
    Color? scrim,
    Color? skeleton,
    Color? skeletonShine,
  }) => HoreliaColors(
    raspberry: raspberry ?? this.raspberry,
    raspberryPressed: raspberryPressed ?? this.raspberryPressed,
    plum: plum ?? this.plum,
    babyPink: babyPink ?? this.babyPink,
    lilac: lilac ?? this.lilac,
    taupe: taupe ?? this.taupe,
    offWhite: offWhite ?? this.offWhite,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    surface: surface ?? this.surface,
    line: line ?? this.line,
    white: white ?? this.white,
    success: success ?? this.success,
    successBg: successBg ?? this.successBg,
    warning: warning ?? this.warning,
    warningBg: warningBg ?? this.warningBg,
    error: error ?? this.error,
    errorBg: errorBg ?? this.errorBg,
    scrim: scrim ?? this.scrim,
    skeleton: skeleton ?? this.skeleton,
    skeletonShine: skeletonShine ?? this.skeletonShine,
  );

  @override
  HoreliaColors lerp(HoreliaColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return HoreliaColors(
      raspberry: mix(raspberry, other.raspberry),
      raspberryPressed: mix(raspberryPressed, other.raspberryPressed),
      plum: mix(plum, other.plum),
      babyPink: mix(babyPink, other.babyPink),
      lilac: mix(lilac, other.lilac),
      taupe: mix(taupe, other.taupe),
      offWhite: mix(offWhite, other.offWhite),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      surface: mix(surface, other.surface),
      line: mix(line, other.line),
      white: mix(white, other.white),
      success: mix(success, other.success),
      successBg: mix(successBg, other.successBg),
      warning: mix(warning, other.warning),
      warningBg: mix(warningBg, other.warningBg),
      error: mix(error, other.error),
      errorBg: mix(errorBg, other.errorBg),
      scrim: mix(scrim, other.scrim),
      skeleton: mix(skeleton, other.skeleton),
      skeletonShine: mix(skeletonShine, other.skeletonShine),
    );
  }

  /// Every token by its name in `design-system.md`, in the order of the
  /// document. Used by the tokens sheet and the contrast tests.
  Map<String, Color> toMap() => {
    'raspberry': raspberry,
    'raspberryPressed': raspberryPressed,
    'plum': plum,
    'babyPink': babyPink,
    'lilac': lilac,
    'taupe': taupe,
    'offWhite': offWhite,
    'ink': ink,
    'muted': muted,
    'surface': surface,
    'line': line,
    'white': white,
    'success': success,
    'successBg': successBg,
    'warning': warning,
    'warningBg': warningBg,
    'error': error,
    'errorBg': errorBg,
    'scrim': scrim,
    'skeleton': skeleton,
    'skeletonShine': skeletonShine,
  };

  /// The WCAG contrast ratio between [foreground] and [background], from 1
  /// to 21. Text needs 4.5 or more (AA).
  static double contrastRatio(Color foreground, Color background) {
    final a = foreground.computeLuminance();
    final b = background.computeLuminance();
    final lighter = a > b ? a : b;
    final darker = a > b ? b : a;
    return (lighter + 0.05) / (darker + 0.05);
  }
}
