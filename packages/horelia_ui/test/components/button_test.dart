import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

void main() {
  void noop() {}

  GoldenTestGroup states(double textScale) => GoldenTestGroup(
    columns: 4,
    children: scenarios(textScale, [
      (
        'Principal',
        stage(const HButton.primary(label: 'Continuar', onPressed: _tap)),
      ),
      (
        'Principal · desligado',
        stage(const HButton.primary(label: 'Continuar', onPressed: null)),
      ),
      (
        'Principal · carregando',
        stage(
          const HButton.primary(
            label: 'Confirmando…',
            onPressed: _tap,
            loading: true,
          ),
        ),
      ),
      (
        'Contorno · carregando',
        stage(
          const HButton.outline(
            label: 'Buscando horários…',
            onPressed: _tap,
            loading: true,
          ),
        ),
      ),
      (
        'Contorno',
        stage(const HButton.outline(label: 'Remarcar', onPressed: _tap)),
      ),
      (
        'Contorno compacto',
        stage(
          const Column(
            spacing: 10,
            children: [
              HButton.outline(
                label: 'Confirmar presença',
                onPressed: _tap,
                size: HButtonSize.compact,
              ),
              HButton.outline(
                label: 'Agendar',
                onPressed: _tap,
                size: HButtonSize.compact,
              ),
            ],
          ),
        ),
      ),
      (
        'Texto',
        stage(
          const Column(
            children: [
              HButton.text(label: 'Prefiro remarcar', onPressed: _tap),
              HButton.text(
                label: 'Como chegar',
                onPressed: _tap,
                trailingIcon: HoreliaIcons.external,
              ),
            ],
          ),
        ),
      ),
      (
        'Contorno · desligado',
        stage(const HButton.outline(label: 'Remarcar', onPressed: null)),
      ),
      (
        'Apagar · cheio',
        stage(
          const HButton.primary(
            label: 'Excluir minha conta',
            onPressed: _tap,
            danger: true,
          ),
        ),
      ),
      (
        'Cancelar · contorno',
        stage(
          const HButton.outline(
            label: 'Cancelar agendamento',
            onPressed: _tap,
            danger: true,
          ),
        ),
      ),
      (
        'Cancelar · texto',
        stage(
          const Center(
            child: HButton.text(
              label: 'Cancelar',
              onPressed: _tap,
              danger: true,
              size: HButtonSize.regular,
            ),
          ),
        ),
      ),
    ]),
  );

  group('HButton goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'states${suffix.replaceAll('_', ' ')}',
          fileName: 'button_states$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => states(scale),
        ),
      );
    }

    unawaited(
      goldenTest(
        'pressed',
        fileName: 'button_pressed',
        pumpBeforeTest: precacheAndPumpOnce,
        whilePerforming: press(find.byType(HButton)),
        builder: () => GoldenTestGroup(
          columns: 4,
          children: [
            GoldenTestScenario(
              name: 'Principal · tocado',
              child: stage(
                HButton.primary(label: 'Continuar', onPressed: noop),
              ),
            ),
            GoldenTestScenario(
              name: 'Contorno · tocado',
              child: stage(HButton.outline(label: 'Remarcar', onPressed: noop)),
            ),
            GoldenTestScenario(
              name: 'Texto · tocado',
              child: stage(
                Center(
                  child: HButton.text(
                    label: 'Prefiro remarcar',
                    onPressed: noop,
                  ),
                ),
              ),
            ),
            GoldenTestScenario(
              name: 'Apagar · tocado',
              child: stage(
                HButton.primary(
                  label: 'Excluir minha conta',
                  onPressed: noop,
                  danger: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  });

  group('HButton', () {
    Widget app(Widget child) => MaterialApp(
      theme: HoreliaTheme.light(),
      home: Scaffold(body: Center(child: child)),
    );

    testWidgets('calls onPressed on tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(HButton.primary(label: 'Continuar', onPressed: () => taps++)),
      );

      await tester.tap(find.text('Continuar'));

      expect(taps, 1);
    });

    testWidgets('ignores taps while disabled or loading', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          Column(
            children: [
              const HButton.primary(label: 'Desligado', onPressed: null),
              HButton.primary(
                label: 'Confirmando…',
                onPressed: () => taps++,
                loading: true,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Desligado'));
      await tester.tap(find.text('Confirmando…'));

      expect(taps, 0);
    });

    testWidgets('is announced as a button with its label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          Column(
            children: [
              HButton.primary(label: 'Continuar', onPressed: noop),
              const HButton.outline(label: 'Remarcar', onPressed: null),
            ],
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(HButton).first),
        matchesSemantics(
          label: 'Continuar',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.byType(HButton).last),
        matchesSemantics(
          label: 'Remarcar',
          isButton: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('answers the keyboard', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(HButton.primary(label: 'Continuar', onPressed: () => taps++)),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(taps, 1);
    });

    testWidgets('keeps a 44 touch area for text buttons', (tester) async {
      await tester.pumpWidget(app(HButton.text(label: 'Ok', onPressed: noop)));

      final size = tester.getSize(find.byType(AnimatedContainer));
      expect(size.height, greaterThanOrEqualTo(44));
      expect(size.width, greaterThanOrEqualTo(44));
    });

    testWidgets('keeps its height inside a roomy parent', (tester) async {
      await tester.pumpWidget(
        app(HButton.primary(label: 'Continuar', onPressed: noop)),
      );

      expect(tester.getSize(find.byType(AnimatedContainer)).height, 52);
    });

    testWidgets('fills the width only for regular main and outline', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 300,
            child: Column(
              children: [
                HButton.primary(label: 'A', onPressed: noop),
                HButton.outline(
                  label: 'B',
                  onPressed: noop,
                  size: HButtonSize.compact,
                ),
              ],
            ),
          ),
        ),
      );

      final boxes = find.byType(AnimatedContainer);
      expect(tester.getSize(boxes.first).width, 300);
      expect(tester.getSize(boxes.last).width, lessThan(300));
    });
  });
}

void _tap() {}
