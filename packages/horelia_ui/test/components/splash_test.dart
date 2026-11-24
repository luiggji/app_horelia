import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

HSplash _splash([HSplashEntrance entrance = HSplashEntrance.opening]) =>
    HSplash(
      tagline: 'Beleza no seu tempo',
      semanticLabel: 'Horélia. Beleza no seu tempo',
      loadingLabel: 'Carregando',
      entrance: entrance,
    );

void main() {
  group('splash goldens', () {
    Widget screen(HSplashEntrance entrance) => SizedBox(
      width: HoreliaSizes.screenWidth,
      height: HoreliaSizes.screenHeight,
      child: _splash(entrance),
    );

    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'splash$suffix',
          fileName: 'splash$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => GoldenTestGroup(
            children: scenarios(scale, [
              ('CLI-01 Splash', screen(HSplashEntrance.open)),
              (
                'Primeiro quadro: só o fundo, igual à splash do sistema',
                screen(HSplashEntrance.waiting),
              ),
            ]),
          ),
        ),
      );
    }
  });

  group('splash', () {
    Widget app({
      bool reduceMotion = false,
      HSplashEntrance entrance = HSplashEntrance.opening,
    }) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: MaterialApp(home: Scaffold(body: _splash(entrance))),
    );

    double flowerCentre(WidgetTester tester) =>
        tester.getCenter(find.byType(HBrandLoader)).dy;

    double nameOpacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.text('BELEZA NO SEU TEMPO'),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    double screenCentre(WidgetTester tester) =>
        tester.getCenter(find.byType(HSplash)).dy;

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

    double flowerOpacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byType(HBrandLoader),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    double flowerScale(WidgetTester tester) => tester
        .widget<ScaleTransition>(
          find.ancestor(
            of: find.byType(HBrandLoader),
            matching: find.byType(ScaleTransition),
          ),
        )
        .scale
        .value;

    testWidgets('plays its whole entrance from the first frame, the flower '
        'opening in its place', (tester) async {
      await tester.pumpWidget(app(entrance: HSplashEntrance.open));
      final place = flowerCentre(tester);
      await tester.pumpWidget(const SizedBox.shrink());

      await tester.pumpWidget(app());

      // First frame: the off-white of the system splash, nothing still on it.
      expect(flowerOpacity(tester), 0);
      expect(nameOpacity(tester), 0);
      expect(flowerScale(tester), lessThan(1));

      await tester.pump(HoreliaMotion.splashOpening ~/ 3);
      expect(flowerOpacity(tester), greaterThan(0));
      expect(flowerScale(tester), inExclusiveRange(0.6, 1));
      expect(flowerCentre(tester), moreOrLessEquals(place));

      await tester.pump(HoreliaMotion.splashOpening);
      expect(flowerOpacity(tester), 1);
      expect(flowerScale(tester), 1);
      expect(nameOpacity(tester), 1);
      expect(flowerCentre(tester), moreOrLessEquals(place));
      // The hand keeps turning and the bar keeps sliding.
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('waits as the system splash until it is told to open', (
      tester,
    ) async {
      await tester.pumpWidget(app(entrance: HSplashEntrance.waiting));
      await tester.pump(HoreliaMotion.splashOpening * 2);

      expect(flowerOpacity(tester), 0);
      expect(nameOpacity(tester), 0);

      await tester.pumpWidget(app());
      await tester.pump(HoreliaMotion.splashOpening);
      await tester.pump(HoreliaMotion.splashOpening);

      expect(flowerOpacity(tester), 1);
      expect(nameOpacity(tester), 1);
    });

    testWidgets('is whole at once when already open or with reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(app(entrance: HSplashEntrance.open));
      final open = flowerCentre(tester);
      expect(open, lessThan(screenCentre(tester)));
      expect(flowerOpacity(tester), 1);
      expect(nameOpacity(tester), 1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(app(reduceMotion: true));
      expect(flowerCentre(tester), moreOrLessEquals(open));
      expect(flowerOpacity(tester), 1);
      expect(flowerScale(tester), 1);
      expect(nameOpacity(tester), 1);
    });
  });
}
