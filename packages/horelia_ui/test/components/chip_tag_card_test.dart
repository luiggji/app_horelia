import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

void main() {
  void noop() {}

  GoldenTestGroup chipsAndTags(double textScale) => GoldenTestGroup(
    columns: 4,
    children: scenarios(textScale, [
      (
        'Chip de filtro',
        stage(
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              HChip(label: 'Horário hoje', selected: true, onPressed: noop),
              HChip(label: 'Mais perto', selected: false, onPressed: noop),
            ],
          ),
        ),
      ),
      (
        'Chip de horário',
        stage(
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: HChip(
                  label: '14:00',
                  selected: false,
                  onPressed: noop,
                  variant: HChipVariant.time,
                ),
              ),
              Expanded(
                child: HChip(
                  label: '15:00',
                  selected: true,
                  onPressed: noop,
                  variant: HChipVariant.time,
                ),
              ),
            ],
          ),
        ),
      ),
      (
        'Etiqueta de situação',
        stage(
          const Column(
            spacing: 8,
            children: [
              HTag(
                label: 'Confirmado',
                tone: HTagTone.success,
                icon: HoreliaIcons.selected,
              ),
              HTag(
                label: 'Aguardando o salão',
                tone: HTagTone.warning,
                icon: HoreliaIcons.time,
              ),
              HTag(label: 'Cancelado por você', tone: HTagTone.neutral),
            ],
          ),
        ),
      ),
      (
        'Etiqueta neutra',
        stage(
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              HTag(label: 'Serviço 1 de 2'),
              HTag(label: 'Último acesso'),
            ],
          ),
        ),
      ),
    ]),
  );

  GoldenTestGroup cards(double textScale) => GoldenTestGroup(
    columns: 2,
    children: scenarios(textScale, [
      (
        'Cartão',
        stage(
          HCard(
            onPressed: noop,
            child: const _CardSample(
              title: 'Escova modelada',
              subtitle: r'45 min · R$ 60,00',
            ),
          ),
          width: 320,
        ),
      ),
      (
        'Cartão de destaque',
        stage(
          const HCard(
            large: true,
            padding: EdgeInsets.all(20),
            child: _CardSample(
              title: 'Studio Bela Flor',
              subtitle: 'Sexta, 13 de novembro · 15:00',
            ),
          ),
          width: 320,
        ),
      ),
    ]),
  );

  group('HChip, HTag and HCard goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'chips and tags$suffix',
          fileName: 'chips_tags$suffix',
          builder: () => chipsAndTags(scale),
        ),
      );
      unawaited(
        goldenTest(
          'cards$suffix',
          fileName: 'cards$suffix',
          builder: () => cards(scale),
        ),
      );
    }
  });

  group('HChip', () {
    testWidgets('calls onPressed and is announced as selected', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: HChip(
              label: '15:00',
              selected: true,
              onPressed: () => taps++,
            ),
          ),
        ),
      );

      await tester.tap(find.text('15:00'));

      expect(taps, 1);
      expect(
        tester.getSemantics(find.byType(HChip)),
        matchesSemantics(
          label: '15:00',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(tester.getSize(find.byType(HChip)).height, 44);
      handle.dispose();
    });
  });

  group('HCard', () {
    testWidgets('is a button only when it has onPressed', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              HCard(onPressed: () => taps++, child: const Text('Abrir')),
              const HCard(child: Text('Só leitura')),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Abrir'));
      await tester.tap(find.text('Só leitura'));

      expect(taps, 1);
      expect(find.byType(HPressable), findsOneWidget);
    });
  });
}

class _CardSample extends StatelessWidget {
  const _CardSample({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          title,
          style: HoreliaTextStyles.label.copyWith(color: colors.plum),
        ),
        Text(
          subtitle,
          style: HoreliaTextStyles.body.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}
