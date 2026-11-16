import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

void main() {
  GoldenTestGroup loaders(double textScale) => GoldenTestGroup(
    columns: 3,
    children: scenarios(textScale, [
      (
        'Carregador da marca',
        stage(
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              HBrandLoader(),
              HBrandLoader(size: HBrandLoader.small),
              HRing(),
            ],
          ),
        ),
      ),
      (
        'Tela cheia',
        stage(
          const SizedBox(
            height: 200,
            child: HLoadingView(message: 'Preparando tudo para você'),
          ),
        ),
      ),
      (
        'Esqueleto',
        stage(
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              HSkeleton(height: 96, borderRadius: HoreliaRadii.cardRadius),
              HSkeleton(width: 150, height: 12),
              HSkeleton(width: 96, height: 10),
              Row(
                spacing: 8,
                children: [
                  HSkeleton(
                    width: 64,
                    height: 32,
                    borderRadius: HoreliaRadii.pillRadius,
                  ),
                  HSkeleton(
                    width: 64,
                    height: 32,
                    borderRadius: HoreliaRadii.pillRadius,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      (
        'Quando demora',
        stage(
          HSlowLoadingView(
            title: 'Está demorando mais que o normal',
            message: 'Sua internet pode estar lenta.',
            actionLabel: 'Tentar de novo',
            onAction: () {},
          ),
        ),
      ),
    ]),
  );

  group('loader goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'loaders$suffix',
          fileName: 'loaders$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => loaders(scale),
        ),
      );
    }
  });

  group('loaders', () {
    Widget app(Widget child, {bool reduceMotion = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: MaterialApp(
        home: Scaffold(body: Center(child: child)),
      ),
    );

    const all = Column(
      children: [
        HBrandLoader(semanticLabel: 'Carregando'),
        HRing(),
        HSkeleton(width: 100),
      ],
    );

    testWidgets('animate by default', (tester) async {
      await tester.pumpWidget(app(all));
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('stand still when motion is reduced', (tester) async {
      await tester.pumpWidget(app(all, reduceMotion: true));
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('restart when reduced motion is turned off', (tester) async {
      await tester.pumpWidget(app(all, reduceMotion: true));
      await tester.pumpWidget(app(all));
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('the brand loader can be named for screen readers', (
      tester,
    ) async {
      await tester.pumpWidget(app(all, reduceMotion: true));

      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    });

    testWidgets('the slow view offers a way out', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          HSlowLoadingView(
            title: 'Está demorando',
            message: 'Sua internet pode estar lenta.',
            actionLabel: 'Tentar de novo',
            onAction: () => taps++,
          ),
          reduceMotion: true,
        ),
      );

      await tester.tap(find.text('Tentar de novo'));

      expect(taps, 1);
    });
  });
}
