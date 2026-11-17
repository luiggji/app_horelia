import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

const _splash = HSplash(
  tagline: 'Beleza no seu tempo',
  semanticLabel: 'Horélia. Beleza no seu tempo',
  loadingLabel: 'Carregando',
);

void main() {
  group('splash goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'splash$suffix',
          fileName: 'splash$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => GoldenTestGroup(
            children: scenarios(scale, [
              (
                'CLI-01 Splash',
                const SizedBox(
                  width: HoreliaSizes.screenWidth,
                  height: HoreliaSizes.screenHeight,
                  child: _splash,
                ),
              ),
            ]),
          ),
        ),
      );
    }
  });

  group('splash', () {
    Widget app({bool reduceMotion = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: const MaterialApp(home: Scaffold(body: _splash)),
    );

    testWidgets('shows the phrase in upper case', (tester) async {
      await tester.pumpWidget(app(reduceMotion: true));

      expect(find.text('BELEZA NO SEU TEMPO'), findsOneWidget);
    });

    testWidgets('names the brand and the bar for screen readers', (
      tester,
    ) async {
      await tester.pumpWidget(app(reduceMotion: true));

      expect(find.bySemanticsLabel('Horélia. Beleza no seu tempo'), findsOne);
      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    });

    testWidgets('moves by default', (tester) async {
      await tester.pumpWidget(app());
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('stands still when motion is reduced', (tester) async {
      await tester.pumpWidget(app(reduceMotion: true));
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('loads its images ahead', (tester) async {
      await tester.pumpWidget(app(reduceMotion: true));
      final context = tester.element(find.byType(HSplash));

      await tester.runAsync(() => HSplash.precache(context));

      expect(HSplash.images, hasLength(2));
    });

    testWidgets('starts moving when reduced motion is turned off', (
      tester,
    ) async {
      await tester.pumpWidget(app(reduceMotion: true));
      await tester.pumpWidget(app());
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.hasRunningAnimations, isTrue);
    });
  });
}
