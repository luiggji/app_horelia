import 'package:flutter/painting.dart';

/// The shadows of `docs/design/design-system.md`: soft and purple, never grey.
///
/// The values are written as in the CSS of the V2 screens (offset, blur,
/// color). Flutter blurs a bit more than CSS for the same number, so [css]
/// converts the blur to keep the same look.
abstract final class HoreliaShadows {
  static const Color _plum8 = Color.fromRGBO(107, 59, 82, 0.08);
  static const Color _plum12 = Color.fromRGBO(107, 59, 82, 0.12);
  static const Color _plum6 = Color.fromRGBO(107, 59, 82, 0.06);
  static const Color _ink20 = Color.fromRGBO(69, 36, 58, 0.20);
  static const Color _raspberry24 = Color.fromRGBO(182, 59, 100, 0.24);
  static const Color _raspberry12 = Color.fromRGBO(182, 59, 100, 0.12);

  /// A shadow written as CSS `box-shadow: x y blur spread color`.
  ///
  /// CSS uses a Gaussian with sigma = blur / 2; Flutter uses
  /// sigma = blurRadius × 0.57735 + 0.5. The blur is converted so both match.
  static BoxShadow css(
    double x,
    double y,
    double blur,
    Color color, {
    double spread = 0,
  }) {
    final sigma = blur / 2;
    final blurRadius = sigma <= 0.5 ? 0.0 : (sigma - 0.5) / 0.57735;
    return BoxShadow(
      offset: Offset(x, y),
      blurRadius: blurRadius,
      spreadRadius: spread,
      color: color,
    );
  }

  /// 0 8 24, plum 8%: cards.
  static final List<BoxShadow> card = [css(0, 8, 24, _plum8)];

  /// 0 12 28, plum 12%: the appointment ticket.
  static final List<BoxShadow> raised = [css(0, 12, 28, _plum12)];

  /// Light shadow of outlined buttons on the screen background, such as the
  /// sign-in buttons of CLI-03.
  static final List<BoxShadow> soft = [css(0, 4, 14, _plum6)];

  /// 0 4 12, ink 20%: buttons and cards over photos and maps.
  static final List<BoxShadow> float = [css(0, 4, 12, _ink20)];

  /// 0 −8 24, plum 6%: bottom bars.
  static final List<BoxShadow> bar = [css(0, -8, 24, _plum6)];

  /// 0 −12 40, ink 20%: the bottom sheet.
  static final List<BoxShadow> sheet = [css(0, -12, 40, _ink20)];

  /// 0 8 20, raspberry 24%: main button and chosen item.
  static final List<BoxShadow> action = [css(0, 8, 20, _raspberry24)];

  /// 0 0 0 4, raspberry 12%: the halo around a focused field.
  static final List<BoxShadow> focusRing = [
    css(0, 0, 0, _raspberry12, spread: 4),
  ];

  /// Every shadow by its token name, in the order of the document.
  static Map<String, List<BoxShadow>> get all => {
    'shadowCard': card,
    'shadowRaised': raised,
    'shadowFloat': float,
    'shadowBar': bar,
    'shadowSheet': sheet,
    'shadowAction': action,
    'focusRing': focusRing,
  };
}
