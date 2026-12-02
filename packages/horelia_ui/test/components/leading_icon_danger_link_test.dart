import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

/// The actions of a review card in NGW-05: [HButton] with an icon before
/// the text ("Responder") and the red [HLink] ("Apagar resposta").
void main() {
  GoldenTestGroup components(double textScale) => GoldenTestGroup(
    columns: 2,
    children: scenarios(textScale, [
      (
        'Botão com ícone antes do texto',
        stage(
          width: 300,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              HButton.primary(
                label: 'Responder',
                leadingIcon: HoreliaIcons.reply,
                size: HButtonSize.compact,
                onPressed: () {},
              ),
              const HButton.primary(
                label: 'Publicando…',
                leadingIcon: HoreliaIcons.reply,
                size: HButtonSize.compact,
                loading: true,
                onPressed: null,
              ),
            ],
          ),
        ),
      ),
      (
        'Link vermelho',
        stage(
          width: 300,
          Wrap(
            spacing: 16,
            children: [
              HLink(
                label: 'Editar resposta',
                icon: HoreliaIcons.edit,
                onPressed: () {},
              ),
              HLink(
                label: 'Apagar resposta',
                icon: HoreliaIcons.delete,
                danger: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    ]),
  );

  group('leading icon and danger link goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'leading icon and danger link$suffix',
          fileName: 'leading_icon_danger_link$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => components(scale),
        ),
      );
    }
  });

  group('leading icon and danger link', () {
    Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: HoreliaTheme.light(),
          home: Scaffold(body: Center(child: child)),
        ),
      ),
    );

    testWidgets('the icon comes before the text and gives way to the ring', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        HButton.primary(
          label: 'Responder',
          leadingIcon: HoreliaIcons.reply,
          expand: false,
          onPressed: () => taps++,
        ),
      );
      final icon = tester.getCenter(find.byIcon(HoreliaIcons.reply));
      final text = tester.getCenter(find.text('Responder'));
      expect(icon.dx, lessThan(text.dx));
      await tester.tap(find.text('Responder'));
      expect(taps, 1);

      await pump(
        tester,
        const HButton.primary(
          label: 'Publicando…',
          leadingIcon: HoreliaIcons.reply,
          loading: true,
          onPressed: null,
        ),
      );
      expect(find.byIcon(HoreliaIcons.reply), findsNothing);
      expect(find.byType(HRing), findsOneWidget);
    });

    testWidgets('the danger link is red, taps and keeps the 48 area', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        HLink(
          label: 'Apagar resposta',
          icon: HoreliaIcons.delete,
          danger: true,
          onPressed: () => taps++,
        ),
      );
      final text = tester.widget<Text>(find.text('Apagar resposta'));
      expect(text.style?.color, HoreliaColors.light.error);
      await tester.tap(find.text('Apagar resposta'));
      expect(taps, 1);
      expect(
        tester.getSize(find.byType(HLink)).height,
        greaterThanOrEqualTo(HoreliaSizes.touchTarget),
      );
    });

    test('the red link reads AA over the card and the page', () {
      const colors = HoreliaColors.light;
      for (final background in [colors.surface, colors.offWhite]) {
        expect(
          HoreliaColors.contrastRatio(colors.error, background),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  });
}
