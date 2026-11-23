import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

const _tabs = [
  HNavItem(icon: HoreliaIcons.home, label: 'Início'),
  HNavItem(icon: HoreliaIcons.calendar, label: 'Agendamentos'),
  HNavItem(icon: HoreliaIcons.discover, label: 'Descobrir'),
  HNavItem(icon: HoreliaIcons.favorite, label: 'Favoritos'),
  HNavItem(icon: HoreliaIcons.profile, label: 'Perfil'),
];

/// A 390 wide frame with the system gesture area of 34 below, as in DS-05.
Widget phoneBottom(Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      size: const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
      padding: const EdgeInsets.only(bottom: 34),
    ),
    child: SizedBox(width: HoreliaSizes.screenWidth, child: child),
  ),
);

/// A 390 wide frame on the screen background, for the top bars.
Widget phoneTop(Widget child) => Builder(
  builder: (context) => ColoredBox(
    color: HoreliaColors.of(context).offWhite,
    child: SizedBox(width: HoreliaSizes.screenWidth, child: child),
  ),
);

void main() {
  void noop() {}

  GoldenTestGroup bottomBars(double textScale) => GoldenTestGroup(
    columns: 1,
    children: scenarios(textScale, [
      (
        'Navegação',
        phoneBottom(
          HBottomNavBar(items: _tabs, currentIndex: 1, onSelected: (_) {}),
        ),
      ),
      (
        'Ação com resumo',
        phoneBottom(
          HActionBar(
            children: [
              Expanded(
                child: Builder(
                  builder: (context) {
                    final colors = HoreliaColors.of(context);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '2 serviços · 2h',
                          style: HoreliaTextStyles.body.copyWith(
                            color: colors.muted,
                          ),
                        ),
                        Text(
                          r'R$ 145,00',
                          style: HoreliaTextStyles.headline.copyWith(
                            color: colors.plum,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              HButton.primary(
                label: 'Continuar',
                onPressed: noop,
                expand: false,
              ),
            ],
          ),
        ),
      ),
      (
        'Duas ações',
        phoneBottom(
          HActionBar(
            children: [
              HButton.text(
                label: 'Cancelar',
                onPressed: noop,
                danger: true,
                size: HButtonSize.regular,
              ),
              Expanded(
                child: HButton.outline(label: 'Remarcar', onPressed: noop),
              ),
            ],
          ),
        ),
      ),
    ]),
  );

  GoldenTestGroup topBars(double textScale) => GoldenTestGroup(
    columns: 1,
    children: scenarios(textScale, [
      (
        'Aba',
        phoneTop(
          HTopBar.tab(
            title: 'Descobrir',
            trailing: HChip(label: 'Lista', selected: true, onPressed: noop),
          ),
        ),
      ),
      (
        'Tela interna',
        phoneTop(
          HTopBar.inner(
            title: 'Seu horário',
            onBack: noop,
            actions: const [
              HTag(
                label: 'Confirmado',
                tone: HTagTone.success,
                icon: HoreliaIcons.selected,
              ),
            ],
          ),
        ),
      ),
      (
        'Tela interna com ações',
        phoneTop(
          HTopBar.inner(
            title: 'Studio Bela Flor',
            onBack: noop,
            actions: [
              HIconButton(
                icon: HoreliaIcons.share,
                label: 'Enviar',
                onPressed: noop,
              ),
              HIconButton(
                icon: HoreliaIcons.favorite,
                label: 'Favoritar',
                onPressed: noop,
              ),
            ],
          ),
        ),
      ),
      ('Sem voltar', phoneTop(const HTopBar.inner(title: 'Notificações'))),
    ]),
  );

  group('bar goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'bottom bars$suffix',
          fileName: 'bottom_bars$suffix',
          builder: () => bottomBars(scale),
        ),
      );
      unawaited(
        goldenTest(
          'top bars$suffix',
          fileName: 'top_bars$suffix',
          builder: () => topBars(scale),
        ),
      );
    }
  });

  group('HBottomNavBar', () {
    testWidgets('reports the tapped tab and marks the active one', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      int? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: HBottomNavBar(
              items: _tabs,
              currentIndex: 1,
              onSelected: (index) => tapped = index,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Favoritos'));

      expect(tapped, 3);
      expect(
        tester.getSemantics(find.text('Agendamentos')),
        matchesSemantics(
          label: 'Agendamentos',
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
      handle.dispose();
    });

    for (final scale in [1.0, 2.0, 3.0]) {
      testWidgets('keeps every tab 48 wide to the touch at ${scale}x text', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(
            HoreliaSizes.screenWidth,
            HoreliaSizes.screenHeight,
          )
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: const Size(
                HoreliaSizes.screenWidth,
                HoreliaSizes.screenHeight,
              ),
              padding: const EdgeInsets.only(bottom: 34),
              textScaler: TextScaler.linear(scale),
            ),
            child: MaterialApp(
              home: Scaffold(
                bottomNavigationBar: HBottomNavBar(
                  items: _tabs,
                  currentIndex: 1,
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        final tabs = find.byType(HPressable);
        expect(tabs, findsNWidgets(_tabs.length));
        final sizes = [
          for (var i = 0; i < _tabs.length; i++) tester.getSize(tabs.at(i)),
        ];
        expect(
          sizes.fold<double>(0, (total, size) => total + size.width),
          lessThanOrEqualTo(HoreliaSizes.screenWidth - 2 * HoreliaSpacing.s12),
        );
        for (final size in sizes) {
          expect(size.width, greaterThanOrEqualTo(HoreliaSizes.touchTarget));
          expect(size.height, greaterThanOrEqualTo(HoreliaSizes.touchTarget));
        }
        // No name is ever cut: in full, or only the icons.
        for (final tab in _tabs) {
          final label = find.text(tab.label);
          if (scale == 1) {
            expect(
              tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
              isFalse,
            );
          } else {
            expect(label, findsNothing);
          }
        }
        handle.dispose();
      });
    }

    Future<void> pumpLarge(WidgetTester tester, {int currentIndex = 1}) async {
      tester.view
        ..physicalSize = const Size(
          HoreliaSizes.screenWidth,
          HoreliaSizes.screenHeight,
        )
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
            textScaler: TextScaler.linear(2),
          ),
          child: MaterialApp(
            home: Scaffold(
              bottomNavigationBar: HBottomNavBar(
                items: _tabs,
                currentIndex: currentIndex,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('with only icons, each tab keeps its name for screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpLarge(tester);

      final tabs = find.byType(HPressable);
      expect(
        tester.getSemantics(tabs.at(1)),
        matchesSemantics(
          label: 'Agendamentos',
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
      expect(
        tester.getSemantics(tabs.at(0)),
        matchesSemantics(
          label: 'Início',
          isButton: true,
          hasSelectedState: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('with only icons, a long press shows the name', (tester) async {
      await pumpLarge(tester);
      expect(find.text('Favoritos'), findsNothing);

      await tester.longPress(find.byIcon(HoreliaIcons.favorite));
      await tester.pump();

      expect(find.text('Favoritos'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    });

    testWidgets('with only icons, a tap still opens the tab', (tester) async {
      int? tapped;
      tester.view
        ..physicalSize = const Size(
          HoreliaSizes.screenWidth,
          HoreliaSizes.screenHeight,
        )
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
            textScaler: TextScaler.linear(2),
          ),
          child: MaterialApp(
            home: Scaffold(
              bottomNavigationBar: HBottomNavBar(
                items: _tabs,
                currentIndex: 1,
                onSelected: (index) => tapped = index,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(HoreliaIcons.profile));

      expect(tapped, 4);
    });

    testWidgets('without a known screen size, shows the names', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: MaterialApp(
            home: Scaffold(
              bottomNavigationBar: HBottomNavBar(
                items: _tabs,
                currentIndex: 1,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Agendamentos'), findsOneWidget);
    });
  });

  group('HActionBar', () {
    testWidgets('keeps its button above the keyboard', (tester) async {
      // A phone of the designs with the keyboard open: 300 of 844.
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: HoreliaTheme.light(),
          home: Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: HActionBar(
              children: [
                Expanded(
                  child: HButton.primary(label: 'Salvar', onPressed: noop),
                ),
              ],
            ),
          ),
        ),
      );

      // As `bottomNavigationBar` the bar is laid out behind the keyboard;
      // the button rides above it, with the smallest breathing room.
      expect(
        tester.getRect(find.byType(HButton)).bottom,
        844 - 300 - HoreliaSpacing.s12,
      );
    });

    testWidgets('adds nothing where the keyboard is already accounted for', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: HoreliaTheme.light(),
          home: Scaffold(
            // The body of a Scaffold already ends at the keyboard.
            body: Column(
              children: [
                const Spacer(),
                HActionBar(
                  children: [
                    Expanded(
                      child: HButton.primary(label: 'Salvar', onPressed: noop),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        tester.getRect(find.byType(HButton)).bottom,
        844 - 300 - HoreliaSpacing.s12,
      );
    });
  });

  group('HTopBar', () {
    testWidgets('the back button calls onBack and has a name', (tester) async {
      var back = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: HTopBar.inner(title: 'Seu horário', onBack: () => back++),
          ),
        ),
      );

      await tester.tap(find.byType(HIconButton));

      expect(back, 1);
      expect(find.bySemanticsLabel('Back'), findsOneWidget);
      expect(tester.getSize(find.byType(HTopBar)).height, HoreliaSizes.topBar);
    });

    testWidgets('the title is a header', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(appBar: HTopBar.tab(title: 'Início')),
        ),
      );

      expect(
        tester.getSemantics(find.text('Início')),
        matchesSemantics(label: 'Início', isHeader: true),
      );
      handle.dispose();
    });
  });
}
