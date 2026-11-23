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

  group('delayed loading', () {
    final skeleton = HDelayedLoading(
      child: Semantics(
        label: 'Carregando',
        child: const HSkeleton(width: 100, height: 40),
      ),
    );

    bool shown(WidgetTester tester) =>
        tester.widget<Visibility>(find.byType(Visibility)).visible;

    testWidgets('waits before it shows the skeleton, keeping its room', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: skeleton)),
        ),
      );

      expect(shown(tester), isFalse);
      expect(find.bySemanticsLabel('Carregando'), findsNothing);
      expect(tester.getSize(find.byType(HDelayedLoading)), const Size(100, 40));

      await tester.pump(HoreliaMotion.loadingDelay);

      expect(shown(tester), isTrue);
      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    });

    testWidgets('a quick answer never shows it', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: skeleton)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(shown(tester), isFalse);

      // The content took its place: the pending wait goes with it.
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Pronto'))),
      );
      await tester.pump(HoreliaMotion.loadingDelay);

      expect(find.byType(HSkeleton), findsNothing);
      expect(find.text('Pronto'), findsOneWidget);
    });

    testWidgets('a screen that is coming in shows it at once', (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(navigatorKey: navigator, home: const SizedBox()),
      );

      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(body: Center(child: skeleton)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(shown(tester), isTrue);
    });

    testWidgets('with no delay it shows at once', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HDelayedLoading(delay: Duration.zero, child: HSkeleton()),
        ),
      );

      expect(shown(tester), isTrue);
    });
  });
}
