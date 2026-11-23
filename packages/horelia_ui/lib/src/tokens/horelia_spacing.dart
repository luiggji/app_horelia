import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';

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

  /// 2: the gap between two lines of text that belong together, as a name
  /// and the note under it. Inside a component only.
  static const double s2 = 2;

  /// How far down an icon or a dot of [item] goes so it sits in the middle
  /// of the first line of a text in [style]: 2 for an icon of 16 on the body
  /// text, 3 for a dot of 14.
  static double onFirstLine(double item, TextStyle style) =>
      (style.fontSize! * style.height! - item) / 2;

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

  /// Space under an action fixed at the bottom of the screen (a button, the
  /// actions of a sheet, a bar), so it never touches the edge of the screen
  /// nor the system bar.
  ///
  /// On the phone of the V2 designs it is the gesture area
  /// ([HoreliaSizes.gestureArea], 34). A phone with a thinner bar under the
  /// app gets up to the same 34, so the action stays clear of that bar.
  /// Where the app ends above the system bar it keeps [min]: 24 for an
  /// action on the screen, 12 inside a bar with its own background. A taller
  /// system bar is kept whole.
  static double bottomAction(BuildContext context, {double min = s24}) {
    final inset = MediaQuery.paddingOf(context).bottom;
    return math.max(inset, math.min(inset + min, HoreliaSizes.gestureArea));
  }
}
