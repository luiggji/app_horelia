import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

/// The locked look of CLI-44 while the review is sent: [HChip],
/// [HRatingInput] and [HIconButton] with `disabled`, beside the resting
/// ones. Faded and not tappable; the text of a chip stays readable.
void main() {
  Widget chips({required bool disabled}) => Wrap(
    spacing: HoreliaSpacing.s8,
    children: [
      HChip(
        label: 'Atendimento',
        selected: true,
        disabled: disabled,
        onPressed: () {},
      ),
      HChip(
        label: 'Pontualidade',
        selected: false,
        disabled: disabled,
        onPressed: () {},
      ),
    ],
  );

  Widget stars({required bool disabled}) => HRatingInput(
    value: 4,
    disabled: disabled,
    onChanged: (_) {},
    starLabel: (stars) => '$stars estrelas',
    semanticLabel: 'Nota de 1 a 5 para o lugar',
  );

  Widget close({required bool disabled}) => HIconButton(
    icon: HoreliaIcons.close,
    label: 'Fechar',
    disabled: disabled,
    onPressed: () {},
  );

  Widget pair(Widget Function({required bool disabled}) build) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: HoreliaSpacing.s12,
    children: [build(disabled: false), build(disabled: true)],
  );

  GoldenTestGroup components(double textScale) => GoldenTestGroup(
    columns: 1,
    children: scenarios(textScale, [
      ('Chips · repouso e travados', stage(width: 360, pair(chips))),
      ('Estrelas · repouso e travadas', stage(width: 360, pair(stars))),
      ('Fechar · repouso e travado', stage(width: 360, pair(close))),
    ]),
  );

  group('locked controls goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'locked controls$suffix',
          fileName: 'locked_controls$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => components(scale),
        ),
      );
    }
  });

  group('locked controls', () {
    Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
      MaterialApp(
        theme: HoreliaTheme.light(),
        home: Scaffold(body: Center(child: child)),
      ),
    );

    testWidgets('a locked chip does not take the tap, and reads plain', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        HChip(
          label: 'Atendimento',
          selected: true,
          disabled: true,
          onPressed: () => taps++,
        ),
      );
      final handle = tester.ensureSemantics();

      await tester.tap(find.byType(HChip));
      expect(taps, 0);
      expect(
        tester.getSemantics(find.byType(HChip)),
        isSemantics(
          label: 'Atendimento',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: false,
        ),
      );
      final text = tester.widget<Text>(find.text('Atendimento'));
      expect(text.style?.color, HoreliaColors.light.plum);
      handle.dispose();
    });

    testWidgets('a resting chip looks and works as before', (tester) async {
      var taps = 0;
      await pump(
        tester,
        HChip(label: 'Ambiente', selected: false, onPressed: () => taps++),
      );

      await tester.tap(find.byType(HChip));

      expect(taps, 1);
      final text = tester.widget<Text>(find.text('Ambiente'));
      expect(text.style?.color, HoreliaColors.light.ink);
    });

    testWidgets('a locked chip not chosen reads muted', (tester) async {
      await pump(
        tester,
        HChip(
          label: 'Ambiente',
          selected: false,
          disabled: true,
          onPressed: () {},
        ),
      );

      final text = tester.widget<Text>(find.text('Ambiente'));
      expect(text.style?.color, HoreliaColors.light.muted);
    });

    testWidgets('locked stars fade and do not change the rating', (
      tester,
    ) async {
      final given = <int>[];
      await pump(
        tester,
        HRatingInput(
          value: 4,
          disabled: true,
          onChanged: given.add,
          starLabel: (stars) => '$stars estrelas',
          semanticLabel: 'Nota',
        ),
      );
      final handle = tester.ensureSemantics();

      await tester.tap(find.bySemanticsLabel('2 estrelas'));
      expect(given, isEmpty);
      expect(
        tester.getSemantics(find.bySemanticsLabel('4 estrelas')),
        isSemantics(
          label: '4 estrelas',
          hasEnabledState: true,
          isEnabled: false,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: false,
        ),
      );
      final icons = tester.widgetList<Icon>(find.byType(Icon)).toList();
      expect(
        icons.first.color,
        HoreliaColors.light.raspberry.withValues(
          alpha: HoreliaColors.lockedOpacity,
        ),
      );
      expect(
        icons.last.color,
        HoreliaColors.light.taupe.withValues(
          alpha: HoreliaColors.lockedOpacity,
        ),
      );
      handle.dispose();
    });

    testWidgets('without an action it has the same one locked look', (
      tester,
    ) async {
      await pump(
        tester,
        const HIconButton(
          icon: HoreliaIcons.previous,
          label: 'Mês anterior',
          onPressed: null,
        ),
      );

      final opacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byType(HIconButton),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacity.opacity, HoreliaColors.lockedIconOpacity);
      final icon = tester.widget<Icon>(find.byIcon(HoreliaIcons.previous));
      expect(icon.color, HoreliaColors.light.plum);
    });

    testWidgets('a locked close button fades and does not close', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        HIconButton(
          icon: HoreliaIcons.close,
          label: 'Fechar',
          disabled: true,
          onPressed: () => taps++,
        ),
      );
      final handle = tester.ensureSemantics();

      await tester.tap(find.byType(HIconButton));
      expect(taps, 0);
      expect(
        tester.getSemantics(find.byType(HIconButton)),
        isSemantics(
          label: 'Fechar',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      final opacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byType(HIconButton),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacity.opacity, HoreliaColors.lockedIconOpacity);
      handle.dispose();
    });
  });
}
