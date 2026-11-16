import 'package:flutter/widgets.dart';

/// The spacing scale of `docs/design/design-system.md`.
///
/// Steps of 4 between blocks of a screen. The half steps (6, 10 and 14) only
/// go inside a component, never between blocks.
abstract final class HoreliaSpacing {
  /// 4.
  static const double s4 = 4;

  /// 8.
  static const double s8 = 8;

  /// 12.
  static const double s12 = 12;

  /// 16.
  static const double s16 = 16;

  /// 20.
  static const double s20 = 20;

  /// 24.
  static const double s24 = 24;

  /// 32.
  static const double s32 = 32;

  /// Half step of 6, only inside a component.
  static const double s6 = 6;

  /// Half step of 10, only inside a component.
  static const double s10 = 10;

  /// Half step of 14, only inside a component.
  static const double s14 = 14;

  /// The full scale, in order.
  static const List<double> scale = [s4, s8, s12, s16, s20, s24, s32];

  /// The half steps, in order.
  static const List<double> halfSteps = [s6, s10, s14];

  /// Side margin of list screens.
  static const double listMargin = s20;

  /// Side margin of reading screens.
  static const double readingMargin = s24;

  /// Horizontal padding of list screens.
  static const EdgeInsets listPadding = EdgeInsets.symmetric(
    horizontal: listMargin,
  );

  /// Horizontal padding of reading screens.
  static const EdgeInsets readingPadding = EdgeInsets.symmetric(
    horizontal: readingMargin,
  );
}
