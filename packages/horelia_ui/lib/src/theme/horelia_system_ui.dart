import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The system bars around the app: the status bar and the navigation bar of
/// Android (three buttons or the thin gesture bar).
///
/// The app draws edge to edge: its screens go on behind both bars, which
/// stay transparent, with dark icons over the light screens of the MVP. The
/// tab bar, the action bar and the sheets paint their own background down to
/// the edge and keep their content above the bar by the bottom inset of the
/// phone (`MediaQuery.paddingOf(context).bottom`): about 48 with three
/// buttons, 16 to 24 with the gesture bar, 34 on the iPhone and zero where
/// the system bar sits outside the app. So no band of another color shows
/// under the app.
abstract final class HoreliaSystemUi {
  /// Transparent bars with dark icons, and no contrast scrim added by the
  /// system: the bars of the app already give the icons their contrast.
  static const SystemUiOverlayStyle light = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    // Android reads the icons, the iPhone the background behind them.
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  );

  /// The [light] bars with light status bar icons, for a screen whose top
  /// is a photo under a plum shade, as the entry screen (CLI-03). The
  /// navigation bar keeps dark icons over the light sheet below.
  static final SystemUiOverlayStyle onPhoto = light.copyWith(
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );

  /// Draws the app behind the system bars with the [light] style. Called
  /// once, as the app starts, before the first screen.
  static Future<void> drawEdgeToEdge() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(light);
  }
}
