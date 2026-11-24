import 'package:flutter/widgets.dart';

/// Animation times of `docs/design/design-system.md` (a proposal until the
/// owner reviews it).
///
/// Use [of] instead of the raw values: when the device asks for reduced
/// motion, every animation becomes instant (CLAUDE.md, section 8).
abstract final class HoreliaMotion {
  /// 120 ms: a button darkens and comes back on touch.
  static const Duration tap = Duration(milliseconds: 120);

  /// 200 ms: chip, tab, switch and chosen item.
  static const Duration stateChange = Duration(milliseconds: 200);

  /// 280 ms: a sheet rises; a new screen comes in.
  static const Duration sheet = Duration(milliseconds: 280);

  /// 2.4 s: one turn of the clock hand in the brand loader.
  static const Duration loaderTurn = Duration(milliseconds: 2400);

  /// 1.3 s: one way of the bar under the splash (CLI-01), back and forth.
  static const Duration splashBar = Duration(milliseconds: 1300);

  /// 900 ms: the entrance of the splash after the plain system splash (the
  /// flower opens while the name and the bar appear).
  static const Duration splashOpening = Duration(milliseconds: 900);

  /// 360 ms: the splash gives way to the first screen, which fades in.
  static const Duration screenFade = Duration(milliseconds: 360);

  /// 300 ms: how long an answer may take before a screen that is already
  /// open shows its skeleton (DS-01), so a quick answer never flashes it.
  static const Duration loadingDelay = Duration(milliseconds: 300);

  /// [duration], or zero when the device asks for reduced motion.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
