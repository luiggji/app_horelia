import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Text scale of the "fonte ampliada" page goldens.
const double largeText = 2;

/// A page golden: [page] on a 390 × 844 screen with the status bar (47) and
/// home indicator (34) insets of the V2 frames, the app's theme and texts,
/// no animations, and its images loaded before the frame. [before] can type
/// or tap before the picture is taken. Writes `<fileName>.png` (normal text)
/// and `<fileName>_large.png` (2×).
///
/// [insets] takes the picture on another phone: [androidInsets],
/// [androidGestureInsets] or [androidButtonsInsets], for what is fixed at
/// the bottom of the screen.
///
/// The platform golden (Linux) is compared side by side with
/// `node tools/design/render_v2.cjs <screen>` (spec 002, research R5).
void pageGolden(
  String fileName, {
  required Widget Function() page,
  String? description,
  Future<void> Function(WidgetTester tester)? before,
  EdgeInsets insets = _insets,
}) {
  for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
    unawaited(
      goldenTest(
        description == null ? '$fileName$suffix' : '$description$suffix',
        fileName: '$fileName$suffix',
        pumpBeforeTest: (tester) async {
          await _precacheAndPump(tester);
          if (before != null) {
            await before(tester);
            await tester.pump();
          }
        },
        whilePerforming: (tester) async {
          await _expectTouchTargets(tester);
          return null;
        },
        builder: () => SizedBox(
          width: HoreliaSizes.screenWidth,
          height: HoreliaSizes.screenHeight,
          child: MediaQuery(
            data: MediaQueryData(
              size: const Size(
                HoreliaSizes.screenWidth,
                HoreliaSizes.screenHeight,
              ),
              padding: insets,
              viewPadding: insets,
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

/// The status bar and home indicator of the phone in the V2 frames.
const EdgeInsets _insets = EdgeInsets.only(top: 47, bottom: 34);

/// An Android phone where the app ends above the system navigation bar:
/// only the status bar takes room.
const EdgeInsets androidInsets = EdgeInsets.only(top: 24);

/// An Android phone with gesture navigation, where the app goes on under the
/// thin gesture bar.
const EdgeInsets androidGestureInsets = EdgeInsets.only(top: 24, bottom: 24);

/// An Android phone with the three buttons below, the app drawn edge to edge
/// behind them (as on a Xiaomi with the button navigation).
const EdgeInsets androidButtonsInsets = EdgeInsets.only(top: 24, bottom: 48);

/// Every target on the page, as it is in the picture, can be touched: at
/// least 48 × 48 on Android (ADR-0018), 44 × 44 on the iPhone, and named for
/// screen readers. The guidelines skip links and targets cut by the edge of
/// the screen or of a list that scrolls.
Future<void> _expectTouchTargets(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    await tester.pump();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  } finally {
    semantics.dispose();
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
  // A screen that loads shows its skeleton only after a moment (DS-01).
  await tester.pump(HoreliaMotion.loadingDelay);
}
