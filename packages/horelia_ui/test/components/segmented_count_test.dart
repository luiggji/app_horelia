import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

/// The filter of NGW-05: [HSegmentedControl] with a number on each choice,
/// and the icons the salon reviews added to [HoreliaIcons].
void main() {
  // Filling the stage, so twice the text shrinks the choices instead of
  // running past it.
  Widget filter(String value) => HSegmentedControl<String>(
    semanticLabel: 'Filtrar avaliações',
    expand: true,
    value: value,
    onChanged: (_) {},
    segments: const [
      HSegment(value: 'all', label: 'Todas', count: 128),
      HSegment(
        value: 'unanswered',
        label: 'Sem resposta',
        count: 3,
        countLabel: 'Sem resposta, 3',
      ),
    ],
  );

  GoldenTestGroup components(double textScale) => GoldenTestGroup(
    columns: 2,
    children: scenarios(textScale, [
      (
        'Filtro com números',
        stage(
          width: 360,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [filter('all'), filter('unanswered')],
          ),
        ),
      ),
      (
        'Ícones das avaliações do salão',
        stage(
          width: 360,
          Builder(
            builder: (context) => Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                for (final icon in const [
                  HoreliaIcons.reply,
                  HoreliaIcons.edit,
                  HoreliaIcons.delete,
                  HoreliaIcons.report,
                  HoreliaIcons.kept,
                  HoreliaIcons.imageRemoved,
                ])
                  Icon(
                    icon,
                    size: HoreliaSizes.iconLg,
                    color: HoreliaColors.of(context).plum,
                  ),
              ],
            ),
          ),
        ),
      ),
    ]),
  );

  group('segmented count goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'segmented count$suffix',
          fileName: 'segmented_count$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => components(scale),
        ),
      );
    }
  });

  group('segmented count', () {
    Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: HoreliaTheme.light(),
          home: Scaffold(body: Center(child: child)),
        ),
      ),
    );

    testWidgets('the number shows in a badge and is read with the text', (
      tester,
    ) async {
      var chosen = 'all';
      await pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => HSegmentedControl<String>(
            semanticLabel: 'Filtrar avaliações',
            value: chosen,
            onChanged: (next) => setState(() => chosen = next),
            segments: const [
              HSegment(value: 'all', label: 'Todas', count: 128),
              HSegment(
                value: 'unanswered',
                label: 'Sem resposta',
                count: 3,
                countLabel: 'Sem resposta, 3',
              ),
            ],
          ),
        ),
      );
      expect(find.text('128'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.bySemanticsLabel('Todas 128'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Sem resposta, 3'));
      await tester.pump();
      expect(chosen, 'unanswered');
      expect(
        tester.getSemantics(find.bySemanticsLabel('Sem resposta, 3')),
        isSemantics(isSelected: true, isButton: true),
      );
      expect(
        tester.getSize(find.byType(HSegmentedControl<String>)).height,
        HoreliaSizes.touchTarget,
      );
    });

    testWidgets('without a number nothing changes', (tester) async {
      await pump(
        tester,
        HSegmentedControl<String>(
          semanticLabel: 'Ver em lista ou em mapa',
          value: 'lista',
          onChanged: (_) {},
          segments: const [
            HSegment(value: 'lista', label: 'Lista'),
            HSegment(value: 'mapa', label: 'Mapa'),
          ],
        ),
      );
      expect(find.bySemanticsLabel('Lista'), findsOneWidget);
      expect(find.byType(Text), findsNWidgets(2));
    });

    test('the badges read AA over their backgrounds', () {
      const colors = HoreliaColors.light;
      expect(
        HoreliaColors.contrastRatio(colors.raspberry, colors.white),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        HoreliaColors.contrastRatio(colors.plum, colors.babyPink),
        greaterThanOrEqualTo(4.5),
      );
    });
  });
}
