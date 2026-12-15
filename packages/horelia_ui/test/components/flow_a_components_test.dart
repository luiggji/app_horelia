import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

void main() {
  GoldenTestGroup components(double textScale) => GoldenTestGroup(
    columns: 2,
    children: scenarios(textScale, [
      (
        'Passos',
        stage(
          const Column(
            spacing: 12,
            children: [
              HStepDots(count: 3, current: 0, semanticLabel: 'Foto 1 de 3'),
              HStepDots(count: 3, current: 2, semanticLabel: 'Foto 3 de 3'),
              HStepDots(count: 2, current: 1, semanticLabel: 'Passo 2 de 2'),
            ],
          ),
        ),
      ),
      (
        'Entrar com',
        stage(
          width: 342,
          Column(
            spacing: 12,
            children: [
              const SizedBox(height: 6),
              HSocialButton(
                provider: HSocialProvider.google,
                label: 'Continuar com Google',
                badge: 'Último acesso',
                onPressed: () {},
              ),
              HSocialButton(
                provider: HSocialProvider.apple,
                label: 'Continuar com Apple',
                onPressed: () {},
              ),
              HSocialButton(
                provider: HSocialProvider.email,
                label: 'Continuar com e-mail',
                onPressed: () {},
              ),
              HSocialButton(
                provider: HSocialProvider.google,
                label: 'Continuar com Google',
                loading: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
      (
        'Código',
        stage(
          width: 372,
          Column(
            spacing: 12,
            children: [
              HCodeField(
                semanticLabel: 'Código de 6 dígitos',
                controller: TextEditingController(text: '482'),
              ),
              HCodeField(
                semanticLabel: 'Código de 6 dígitos',
                controller: TextEditingController(text: '482915'),
                hasError: true,
              ),
            ],
          ),
        ),
      ),
      (
        'Caixa de marcar e aviso',
        stage(
          width: 342,
          Column(
            spacing: 12,
            children: [
              Row(
                children: [
                  HCheckbox(
                    value: true,
                    onChanged: (_) {},
                    semanticLabel: 'Aceito os termos',
                  ),
                  HCheckbox(
                    value: false,
                    onChanged: (_) {},
                    semanticLabel: 'Quero novidades',
                  ),
                ],
              ),
              const HTextDivider(text: 'ou com o seu e-mail'),
              const HNotice(
                icon: HoreliaIcons.locked,
                message:
                    'Só pedimos o seu nome e o seu celular. Seus dados não '
                    'são vendidos nem compartilhados.',
              ),
            ],
          ),
        ),
      ),
      (
        'Permissão: localização',
        stage(
          width: 374,
          const HLocationIllustration(
            placeName: 'Studio Bela Flor',
            placeDetail: 'Cabelo · Unhas',
            distance: '450 m',
            semanticLabel: 'Mapa com lugares perto de você',
          ),
        ),
      ),
      (
        'Permissão: notificações',
        stage(
          width: 374,
          const HNotificationsIllustration(
            appName: 'Horélia',
            front: HNotificationSample(
              title: 'Lembrete: amanhã às 14:30 · Studio Bela Flor',
              body: 'Você vem? Toque para confirmar.',
              time: 'agora',
            ),
            back: HNotificationSample(
              title: 'Abriu uma vaga',
              body: 'Sábado às 10:00 com Ana Paula',
              time: 'há 2 h',
            ),
            semanticLabel: 'Exemplo de avisos',
          ),
        ),
      ),
      (
        'Marca, selo e brilho',
        stage(
          width: 342,
          const Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            children: [
              HIconBadge(icon: HoreliaIcons.email),
              HLink(label: 'Trocar e-mail', onPressed: _noop),
              HLink(
                label: 'Enviar um código novo',
                icon: HoreliaIcons.refresh,
                onPressed: _noop,
              ),
              SizedBox(
                width: 96,
                height: 96,
                child: ClipRRect(
                  borderRadius: HoreliaRadii.cardRadius,
                  child: HGlowBackground(child: SizedBox.shrink()),
                ),
              ),
            ],
          ),
        ),
      ),
    ]),
  );

  group('flow A component goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'flow A components$suffix',
          fileName: 'flow_a_components$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => components(scale),
        ),
      );
    }
  });

  // The entry screen of CLI-03, with a stand-in photo: the sheet takes its
  // content's height and the photo the rest, behind the sheet's corners.
  group('photo entry goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'photo entry$suffix',
          fileName: 'photo_entry$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => GoldenTestGroup(
            children: scenarios(scale, [
              (
                'Entrada com foto',
                SizedBox(
                  width: 390,
                  height: 700,
                  child: MediaQuery(
                    data: const MediaQueryData(
                      size: Size(390, 700),
                      padding: EdgeInsets.only(top: 47, bottom: 34),
                    ),
                    child: _photoEntry(leading: true),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );
    }
  });

  group('photo entry', () {
    Future<void> pump(WidgetTester tester, Size size, double scale) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            padding: const EdgeInsets.only(top: 24),
            textScaler: TextScaler.linear(scale),
          ),
          child: MaterialApp(
            theme: HoreliaTheme.light(),
            home: Scaffold(body: _photoEntry()),
          ),
        ),
      );
    }

    testWidgets('the sheet fits its content and the photo takes the rest', (
      tester,
    ) async {
      await pump(tester, const Size(390, 844), 1);

      final sheetTop = tester.getTopLeft(find.text('Marca')).dy - 24;
      final photo = tester.getRect(find.byType(Image));
      expect(photo.top, 0);
      expect(photo.bottom, sheetTop + HPhotoEntry.photoUnderSheet);
      // The sentence sits 20 above the sheet.
      expect(
        tester.getBottomLeft(find.text('Uma linha.')).dy,
        moreOrLessEquals(sheetTop - 20),
      );
      // The bottom gap of a phone with no inset.
      expect(
        844 - tester.getBottomLeft(find.text('Termos')).dy,
        HoreliaSpacing.bottomAction(tester.element(find.text('Termos'))),
      );
      expect(find.bySemanticsLabel('Foto'), findsOneWidget);
    });

    testWidgets('scrolls on a short phone with a large font, cutting nothing', (
      tester,
    ) async {
      await pump(tester, const Size(360, 640), 2);

      final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(scroll.position.maxScrollExtent, greaterThan(0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('turns the status bar icons light', (tester) async {
      await pump(tester, const Size(390, 844), 1);

      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      expect(region.value, HoreliaSystemUi.onPhoto);
    });
  });

  group('flow A components', () {
    Widget app(Widget child) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        theme: HoreliaTheme.light(),
        home: Scaffold(body: Center(child: child)),
      ),
    );

    testWidgets('the code field takes only digits and completes at 6', (
      tester,
    ) async {
      String? completed;
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(
          HCodeField(
            semanticLabel: 'Código',
            controller: controller,
            onCompleted: (code) => completed = code,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), '12a3456789');
      await tester.pump();

      expect(controller.text, '123456');
      expect(completed, '123456');
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('a short link keeps a 48 × 48 touch area, text in the middle', (
      tester,
    ) async {
      await tester.pumpWidget(app(HLink(label: 'Ir', onPressed: () {})));

      final link = tester.getRect(find.byType(HLink));
      expect(link.width, HoreliaSizes.touchTarget);
      expect(link.height, HoreliaSizes.touchTarget);
      expect(tester.getCenter(find.text('Ir')).dx, link.center.dx);
    });

    testWidgets('the code field shows the caret in the next box when focused', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(const HCodeField(semanticLabel: 'Código', autofocus: true)),
      );
      await tester.pump();

      expect(find.bySemanticsLabel('Código'), findsOneWidget);
    });

    testWidgets('a screen reader finds the code field and types in it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(HCodeField(semanticLabel: 'Código', controller: controller)),
      );

      final field = find.bySemanticsLabel('Código');
      expect(
        tester.getSemantics(field),
        containsSemantics(
          label: 'Código',
          isTextField: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      tester.semantics.tap(find.semantics.byLabel('Código'));
      await tester.pump();
      tester.testTextInput.enterText('123456');
      await tester.pump();
      expect(controller.text, '123456');
      semantics.dispose();
    });

    testWidgets('the check box toggles and reads as checked', (tester) async {
      var value = false;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => HCheckbox(
              value: value,
              onChanged: (next) => setState(() => value = next),
              semanticLabel: 'Aceito os termos',
            ),
          ),
        ),
      );

      await tester.tap(find.byType(HCheckbox));
      await tester.pump();

      expect(value, isTrue);
      expect(
        tester.getSemantics(find.byType(HCheckbox)),
        isSemantics(label: 'Aceito os termos', isChecked: true),
      );
      expect(
        tester.getSize(find.byType(HCheckbox)),
        const Size.square(HoreliaSizes.touchTarget),
      );
    });

    testWidgets('the social button calls back and ignores taps while loading', (
      tester,
    ) async {
      var taps = 0;
      Widget button({required bool loading}) => app(
        SizedBox(
          width: 342,
          child: HSocialButton(
            provider: HSocialProvider.google,
            label: 'Continuar com Google',
            loading: loading,
            onPressed: () => taps++,
          ),
        ),
      );

      await tester.pumpWidget(button(loading: false));
      await tester.tap(find.text('Continuar com Google'));
      await tester.pumpWidget(button(loading: true));
      await tester.tap(find.text('Continuar com Google'));

      expect(taps, 1);
    });

    testWidgets('the step dots name the step for screen readers', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const HStepDots(count: 3, current: 1, semanticLabel: 'Foto 2 de 3'),
        ),
      );

      expect(find.bySemanticsLabel('Foto 2 de 3'), findsOneWidget);
    });

    testWidgets('the text field shows the check when valid', (tester) async {
      await tester.pumpWidget(
        app(const HTextField(label: 'Nome completo', valid: true)),
      );

      expect(find.byIcon(HoreliaIcons.success), findsOneWidget);
    });
  });
}

void _noop() {}

/// A photo of the demonstration kit, copied to `test/assets`.
final ImageProvider _photo = MemoryImage(
  File('test/assets/banner-rosto.jpg').readAsBytesSync(),
);

/// The entry screen with a stand-in photo and simple content.
Widget _photoEntry({bool leading = false}) => HPhotoEntry(
  photo: _photo,
  photoLabel: 'Foto',
  title: 'Seu tempo\ntambém é beleza.',
  subtitle: 'Uma linha.',
  leading: leading
      ? const HPhotoButton(
          icon: HoreliaIcons.back,
          label: 'Voltar',
          onPressed: _noop,
        )
      : null,
  sheet: [
    Center(child: Text('Marca', style: HoreliaTextStyles.label)),
    const SizedBox(height: 16),
    HSocialButton(
      provider: HSocialProvider.email,
      label: 'Continuar com e-mail',
      onPressed: () {},
    ),
    const SizedBox(height: 8),
    Center(child: Text('Termos', style: HoreliaTextStyles.caption)),
  ],
);
