import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

void main() {
  void noop() {}

  Widget cancelSheet() => Builder(
    builder: (context) {
      final colors = HoreliaColors.of(context);
      return ColoredBox(
        color: colors.scrim,
        child: Padding(
          padding: const EdgeInsets.only(top: 120),
          child: SizedBox(
            width: HoreliaSizes.screenWidth,
            child: MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(padding: const EdgeInsets.only(bottom: 34)),
              child: HBottomSheet(
                title: 'Cancelar este horário?',
                message:
                    'Sexta, 13 de novembro, às 15:00, no Studio Bela Flor.',
                children: [
                  const SizedBox(height: 24),
                  HButton.primary(label: 'Manter meu horário', onPressed: noop),
                  const SizedBox(height: 10),
                  HButton.outline(
                    label: 'Cancelar agendamento',
                    onPressed: noop,
                    danger: true,
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: HButton.text(
                      label: 'Prefiro remarcar',
                      onPressed: noop,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  GoldenTestGroup states(double textScale) => GoldenTestGroup(
    columns: 3,
    children: scenarios(textScale, [
      (
        'Vazio',
        SizedBox(
          width: 340,
          child: HStateView(
            icon: HoreliaIcons.calendar,
            title: 'Nenhum horário marcado',
            message:
                'Quando você agendar, seu horário aparece aqui, com lembrete '
                'e o caminho até o salão.',
            actionLabel: 'Encontrar um horário',
            onAction: noop,
          ),
        ),
      ),
      (
        'Sem internet',
        SizedBox(
          width: 340,
          child: HStateView(
            icon: HoreliaIcons.offline,
            title: 'Você está sem conexão',
            message:
                'Confira o Wi-Fi ou os dados móveis. Quando a internet voltar, '
                'é só tentar de novo.',
            actionLabel: 'Tentar de novo',
            onAction: noop,
          ),
        ),
      ),
      (
        'Erro',
        SizedBox(
          width: 340,
          child: HStateView(
            icon: HoreliaIcons.warning,
            title: 'Algo deu errado do nosso lado',
            message: 'Não foi nada que você fez. Tente de novo em instantes.',
            actionLabel: 'Tentar de novo',
            onAction: noop,
          ),
        ),
      ),
    ]),
  );

  group('sheet and state goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'bottom sheet$suffix',
          fileName: 'bottom_sheet$suffix',
          builder: () => GoldenTestGroup(
            children: scenarios(scale, [('Folha inferior', cancelSheet())]),
          ),
        ),
      );
      unawaited(
        goldenTest(
          'screen states$suffix',
          fileName: 'screen_states$suffix',
          builder: () => states(scale),
        ),
      );
    }
  });

  group('HBottomSheet.show', () {
    Widget app(void Function(BuildContext) open) => MaterialApp(
      theme: HoreliaTheme.light(),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            // A plain tap, so no ink animation is left running.
            child: GestureDetector(
              onTap: () => open(context),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );

    testWidgets('opens over the screen and closes with a value', (
      tester,
    ) async {
      String? result;
      await tester.pumpWidget(
        app(
          (context) async => result = await HBottomSheet.show<String>(
            context,
            title: 'Lembrete',
            message: 'Quando avisar?',
            children: [
              Builder(
                builder: (context) => HButton.primary(
                  label: 'Salvar',
                  onPressed: () => Navigator.of(context).pop('salvo'),
                ),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('Lembrete'), findsOneWidget);

      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();
      expect(find.text('Lembrete'), findsNothing);
      expect(result, 'salvo');
    });

    testWidgets('builds a content of its own', (tester) async {
      await tester.pumpWidget(
        app(
          (context) => HBottomSheet.show<void>(
            context,
            builder: (context) =>
                const HBottomSheet(title: 'Excluir a sua conta?'),
          ),
        ),
      );

      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();

      expect(find.text('Excluir a sua conta?'), findsOneWidget);
    });

    testWidgets('closes when tapping outside', (tester) async {
      await tester.pumpWidget(
        app((context) => HBottomSheet.show<void>(context, title: 'Filtros')),
      );

      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(find.text('Filtros'), findsNothing);
    });

    testWidgets('opens without animation when motion is reduced', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: app((context) => HBottomSheet.show<void>(context, title: 'A')),
        ),
      );

      await tester.tap(find.text('abrir'));
      await tester.pump();

      expect(find.text('A'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('HStateView', () {
    testWidgets('the action calls back and the title is a header', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HStateView(
              icon: HoreliaIcons.offline,
              title: 'Você está sem conexão',
              message: 'Confira o Wi-Fi.',
              actionLabel: 'Tentar de novo',
              onAction: () => taps++,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tentar de novo'));

      expect(taps, 1);
      expect(find.byIcon(HoreliaIcons.offline), findsOneWidget);
    });

    testWidgets('works without an action', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HStateView(
              icon: HoreliaIcons.search,
              title: 'Nada encontrado',
              message: 'Tente outro filtro.',
            ),
          ),
        ),
      );

      expect(find.byType(HButton), findsNothing);
    });
  });
}
