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

  /// The least room under the last thing seen at the bottom of a screen, on
  /// a phone whose system bar takes no room in the app (an old phone, or one
  /// that keeps its navigation bar outside the app): the edge of a button,
  /// the names of the tabs.
  static const double bottomFloor = s16;

  /// Space under an action fixed at the bottom of the screen (a button, the
  /// actions of a sheet, the action bar): the bottom inset of the phone
  /// itself, so the action sits right above the system bar, and never less
  /// than [bottomFloor], so it never touches the edge.
  ///
  /// Bottom inset 0, 16, 24, 34 (iPhone) and 48 (three buttons): 16, 16, 24,
  /// 34 and 48. The tab bar keeps the same line for the names of its tabs
  /// over a gesture area, and stays whole above a bar of buttons
  /// ([bottomGap]).
  static double bottomAction(BuildContext context) =>
      math.max(MediaQuery.paddingOf(context).bottom, bottomFloor);

  /// Space under a bar whose controls keep [air] of their own under what is
  /// seen of them (the tabs keep room under their names), so what is seen
  /// sits on the same line as an action: [bottomAction] less [air], never
  /// below zero.
  ///
  /// The air is lent only to a gesture area, up to the 34 of the iPhone
  /// ([HoreliaSizes.gestureArea]), where a tap still reaches the app. A
  /// taller inset is a bar of three buttons, which takes the taps over it:
  /// the controls stay whole above it, and what is seen of them sits [air]
  /// higher. Bottom inset 0, 16, 24, 34 and 48, with an air of 10: 6, 6, 14,
  /// 24 and 48.
  static double bottomGap(BuildContext context, {required double air}) {
    final inset = MediaQuery.paddingOf(context).bottom;
    if (inset > HoreliaSizes.gestureArea) return inset;
    return math.max(0, bottomAction(context) - air);
  }
}
