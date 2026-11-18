import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Runs before every test file of the app.
///
/// Loads the fonts of the design system, so page goldens show real text, and
/// sets the golden tests up as in `horelia_ui`: CI goldens everywhere and
/// platform goldens (real fonts, compared with the V2 renders) on Linux only.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  EditableText.debugDeterministicCursor = true;
  await _loadDesignSystemFonts();
  await AlchemistConfig.runWithConfig<FutureOr<void>>(
    config: AlchemistConfig(
      theme: HoreliaTheme.light(),
      goldenTestTheme: GoldenTestTheme(
        backgroundColor: HoreliaColors.light.surface,
        borderColor: HoreliaColors.light.line,
        nameTextStyle: HoreliaTextStyles.caption.copyWith(
          color: HoreliaColors.light.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
      platformGoldensConfig: PlatformGoldensConfig(
        platforms: {HostPlatform.linux},
      ),
    ),
    run: testMain,
  );
}

/// The app sees the fonts of `horelia_ui` under the package prefix, the name
/// the text styles use; tests have to load them by hand.
Future<void> _loadDesignSystemFonts() async {
  const base = 'packages/horelia_ui/assets';
  const fonts = {
    'packages/horelia_ui/Montserrat': [
      '$base/fonts/Montserrat-Regular.ttf',
      '$base/fonts/Montserrat-Medium.ttf',
      '$base/fonts/Montserrat-SemiBold.ttf',
    ],
    'packages/horelia_ui/Playfair Display': [
      '$base/fonts/PlayfairDisplay-SemiBold.ttf',
    ],
    'packages/horelia_ui/PhosphorRegular': ['$base/icons/Phosphor-Regular.ttf'],
    'packages/horelia_ui/PhosphorFill': ['$base/icons/Phosphor-Fill.ttf'],
  };
  for (final MapEntry(key: family, value: assets) in fonts.entries) {
    final loader = FontLoader(family);
    for (final asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}
