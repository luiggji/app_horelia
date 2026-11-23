import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

void main() {
  GoldenTestGroup fields(double textScale) => GoldenTestGroup(
    columns: 3,
    children: scenarios(textScale, [
      (
        'Vazio',
        stage(
          const HTextField(
            label: 'E-mail',
            hintText: 'voce@email.com',
            leadingIcon: HoreliaIcons.email,
          ),
          width: 300,
        ),
      ),
      (
        'Em foco',
        stage(
          HTextField(
            label: 'Nome completo',
            controller: TextEditingController(text: 'Marina Sou'),
            autofocus: true,
          ),
          width: 300,
        ),
      ),
      (
        'Preenchido',
        stage(
          HTextField(
            label: 'Nome completo',
            controller: TextEditingController(text: 'Marina Souza'),
          ),
          width: 300,
        ),
      ),
      (
        'Com erro',
        stage(
          HTextField(
            label: 'E-mail',
            leadingIcon: HoreliaIcons.email,
            controller: TextEditingController(text: 'marina@email'),
            errorText: 'Falta o final do e-mail, como .com',
          ),
          width: 300,
        ),
      ),
      (
        'Travado',
        stage(
          HTextField(
            label: 'E-mail',
            controller: TextEditingController(text: 'marina@email.com'),
            enabled: false,
            helperText: 'É o e-mail da sua conta.',
          ),
          width: 300,
        ),
      ),
      (
        'Com prefixo e ajuda',
        stage(
          HTextField(
            label: 'Celular com WhatsApp',
            prefixText: '+55',
            controller: TextEditingController(text: '(43) 99812-3456'),
            helperText: 'É por aqui que o salão fala com você.',
          ),
          width: 300,
        ),
      ),
      (
        'Texto longo',
        stage(
          const HTextField(
            label: 'Quer contar como foi?',
            labelSuffix: '(opcional)',
            hintText: 'Ex.: a Bianca foi caprichosa e o esmalte durou.',
            maxLines: 4,
          ),
          width: 300,
        ),
      ),
    ]),
  );

  group('HTextField goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'states$suffix',
          fileName: 'text_field_states$suffix',
          pumpBeforeTest: pumpOnce,
          builder: () => fields(scale),
        ),
      );
    }
  });

  group('HTextField', () {
    Widget app(Widget child) => MaterialApp(
      theme: HoreliaTheme.light(),
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );

    testWidgets('the field keeps 52 of height inside a roomy parent', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: HoreliaTheme.light(),
          home: const Center(
            child: SizedBox(width: 300, child: HTextField(label: 'E-mail')),
          ),
        ),
      );

      expect(tester.getSize(find.byType(AnimatedContainer)).height, 52);
    });

    testWidgets('reports what is typed', (tester) async {
      String? typed;
      await tester.pumpWidget(
        app(HTextField(label: 'Nome completo', onChanged: (v) => typed = v)),
      );

      await tester.enterText(find.byType(TextField), 'Marina Souza');

      expect(typed, 'Marina Souza');
    });

    testWidgets('shows the error instead of the help', (tester) async {
      await tester.pumpWidget(
        app(
          const HTextField(
            label: 'E-mail',
            helperText: 'Ajuda',
            errorText: 'Falta o final do e-mail',
          ),
        ),
      );

      expect(find.text('Falta o final do e-mail'), findsOneWidget);
      expect(find.text('Ajuda'), findsNothing);
      expect(find.byIcon(HoreliaIcons.warning), findsOneWidget);
    });

    testWidgets('a locked field cannot be edited and shows a padlock', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(const HTextField(label: 'E-mail', enabled: false)),
      );

      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      expect(find.byIcon(HoreliaIcons.locked), findsOneWidget);
    });

    testWidgets('the label names the field for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const HTextField(label: 'Nome completo')));

      expect(
        tester.getSemantics(find.byType(TextField)),
        matchesSemantics(
          label: 'Nome completo',
          isTextField: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a touch outside the field closes the keyboard', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const Column(
            children: [
              HTextField(label: 'Celular com WhatsApp'),
              SizedBox(height: 200),
              Text('fora do campo'),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tap(find.text('fora do campo'));
      await tester.pump();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.focusNode!.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('follows focus from an outside focus node', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        app(HTextField(label: 'Nome completo', focusNode: focus)),
      );

      focus.requestFocus();
      await tester.pump();

      expect(focus.hasFocus, isTrue);
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        app(HTextField(label: 'Nome completo', focusNode: other)),
      );
      expect(find.byType(HTextField), findsOneWidget);
    });
  });
}
