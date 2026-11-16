import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Runs before every test file of this package.
///
/// Golden tests come in two kinds (alchemist):
/// - CI goldens (`goldens/ci/`): text drawn as blocks, the same on any
///   machine. They run everywhere.
/// - Platform goldens (`goldens/linux/`): real fonts, used to compare with the
///   V2 sheets. Text rendering changes between systems, so they only run on
///   Linux, which is also the CI system.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  // A steady cursor, so a focused field looks the same in every golden.
  EditableText.debugDeterministicCursor = true;
  await _loadPackageFonts();
  await AlchemistConfig.runWithConfig<FutureOr<void>>(
    config: AlchemistConfig(
      theme: HoreliaTheme.light(),
      // Scenario frames in the Horélia colors, with the names in Montserrat.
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

/// Apps see the fonts as `packages/horelia_ui/<family>`, the name the text
/// styles use. In this package's own tests the font manifest lists them
/// without the prefix, so they are loaded here under the prefixed name.
Future<void> _loadPackageFonts() async {
  const fonts = {
    'packages/horelia_ui/Montserrat': [
      'assets/fonts/Montserrat-Regular.ttf',
      'assets/fonts/Montserrat-Medium.ttf',
      'assets/fonts/Montserrat-SemiBold.ttf',
    ],
    'packages/horelia_ui/Playfair Display': [
      'assets/fonts/PlayfairDisplay-SemiBold.ttf',
    ],
    'packages/horelia_ui/PhosphorRegular': [
      'assets/icons/Phosphor-Regular.ttf',
    ],
    'packages/horelia_ui/PhosphorFill': ['assets/icons/Phosphor-Fill.ttf'],
  };
  for (final MapEntry(key: family, value: assets) in fonts.entries) {
    final loader = FontLoader(family);
    for (final asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}
