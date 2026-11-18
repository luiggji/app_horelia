import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Text scale of the "fonte ampliada" page goldens.
const double largeText = 2;

/// A page golden: [page] on a 390 × 844 screen, with the app's theme and texts,
/// no animations, and its images loaded before the frame. Writes
/// `<fileName>.png` (normal text) and `<fileName>_large.png` (2×).
///
/// The platform golden (Linux) is compared side by side with
/// `node tools/design/render_v2.cjs <screen>` (spec 002, research R5).
void pageGolden(
  String fileName, {
  required Widget Function() page,
  String? description,
}) {
  for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
    unawaited(
      goldenTest(
        description == null ? '$fileName$suffix' : '$description$suffix',
        fileName: '$fileName$suffix',
        pumpBeforeTest: _precacheAndPump,
        builder: () => SizedBox(
          width: HoreliaSizes.screenWidth,
          height: HoreliaSizes.screenHeight,
          child: MediaQuery(
            data: MediaQueryData(
              size: const Size(
                HoreliaSizes.screenWidth,
                HoreliaSizes.screenHeight,
              ),
              disableAnimations: true,
              textScaler: TextScaler.linear(scale),
            ),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: HoreliaTheme.light(),
              locale: const Locale('pt', 'BR'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: page(),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _precacheAndPump(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pump();
}
