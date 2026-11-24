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

const String _longTitle =
    'Preferências de notificação do Studio Bela Flor no centro da cidade';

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
    Future<List<int>> pumpBar(WidgetTester tester, double inset) async {
      final tapped = <int>[];
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            padding: EdgeInsets.only(bottom: inset),
          ),
          child: MaterialApp(
            theme: HoreliaTheme.light(),
            home: Scaffold(
              bottomNavigationBar: HBottomNavBar(
                items: _tabs,
                currentIndex: 0,
                onSelected: tapped.add,
              ),
            ),
          ),
        ),
      );
      return tapped;
    }

    // Bottom inset of the phone -> room under the names of the tabs: the
    // line an action fixed at the bottom ends on (HoreliaSpacing). Over a
    // bar of three buttons (48) the tabs stay whole above it, 10 higher.
    for (final (inset, room) in [
      (0.0, 16.0),
      (16.0, 16.0),
      (24.0, 24.0),
      (34.0, 34.0),
      (48.0, 58.0),
    ]) {
      testWidgets('keeps $room under the names over a bottom inset of '
          '$inset', (tester) async {
        await pumpBar(tester, inset);

        expect(844 - tester.getRect(find.text('Início')).bottom, room);
        // Each tab keeps its touch area above the room it lends.
        expect(
          tester.getSize(find.byType(HPressable).first).height,
          greaterThanOrEqualTo(HoreliaSizes.touchTarget),
        );
      });
    }

    for (final inset in [24.0, 34.0, 48.0]) {
      testWidgets('a touch right above a bottom inset of $inset selects the '
          'tab', (tester) async {
        final tapped = await pumpBar(tester, inset);
        final tab = tester.getRect(
          find.ancestor(
            of: find.text('Favoritos'),
            matching: find.byType(HPressable),
          ),
        );

        await tester.tapAt(Offset(tab.center.dx, 844 - inset - 1));

        expect(tapped, [3]);
        // Above a bar of buttons, no part of the tab is under it.
        if (inset > HoreliaSizes.gestureArea) {
          expect(tab.bottom, lessThanOrEqualTo(844 - inset));
        }
        // The touch area above the inset is never under 48.
        expect(
          844 - inset - tab.top,
          greaterThanOrEqualTo(HoreliaSizes.touchTarget),
        );
      });
    }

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
        844 - 300 - HoreliaSpacing.bottomFloor,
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
        844 - 300 - HoreliaSpacing.bottomFloor,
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

    testWidgets('a long title wraps and the bar grows, keeping the text size', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: HTopBar.inner(
              title: _longTitle,
              onBack: () {},
              actions: [
                HIconButton(
                  icon: HoreliaIcons.share,
                  label: 'Enviar',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      final title = tester.renderObject<RenderParagraph>(
        find.text(
          'Preferências de notificação do Studio Bela Flor no centro da cidade',
        ),
      );
      expect(title.didExceedMaxLines, isFalse);
      expect(title.size.height, greaterThan(24));
      // Not scaled: it takes the whole room of the title.
      expect(tester.getSize(find.byType(HWrapText)).width, title.size.width);
      expect(
        tester.getSize(find.byType(HTopBar)).height,
        greaterThan(HoreliaSizes.topBar),
      );
    });

    testWidgets('the control of a tab goes under a title it does not fit '
        'beside', (tester) async {
      Future<(Offset, Offset)> layout(double width) async {
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
              child: Scaffold(
                body: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: width,
                    child: HTopBar.tab(
                      title: 'Descobrir',
                      trailing: HChip(
                        label: 'Lista e mapa',
                        selected: true,
                        onPressed: () {},
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final bar = tester.getTopLeft(find.byType(HTopBar));
        return (
          tester.getTopLeft(find.text('Descobrir')) - bar,
          tester.getTopLeft(find.byType(HChip)) - bar,
        );
      }

      final (wideTitle, wideControl) = await layout(600);
      expect(wideControl.dx, greaterThan(wideTitle.dx));
      expect(
        tester.getCenter(find.byType(HChip)).dy,
        moreOrLessEquals(tester.getCenter(find.text('Descobrir')).dy),
      );

      final (narrowTitle, narrowControl) = await layout(300);
      expect(narrowControl.dy, greaterThan(narrowTitle.dy));
      expect(narrowControl.dx, HoreliaSpacing.s20);
    });

    testWidgets('a word longer than the line shrinks just enough to fit', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 120,
              child: HWrapText(
                'Extraordinariamente',
                style: HoreliaTextStyles.titleLg,
              ),
            ),
          ),
        ),
      );

      final word = tester.renderObject<RenderParagraph>(
        find.text('Extraordinariamente'),
      );
      // Laid out on one line, wider than the room, then drawn smaller.
      expect(word.size.width, greaterThan(120));
      expect(
        tester.getSize(find.byType(HWrapText)).width,
        lessThanOrEqualTo(120),
      );
      expect(
        tester.getSize(find.byType(HWrapText)).height,
        lessThan(word.size.height),
      );
      expect(
        tester.getRect(find.text('Extraordinariamente')).width,
        moreOrLessEquals(120, epsilon: 0.5),
      );
    });

    testWidgets('the title answers the intrinsic sizes of a sheet', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 200,
              child: IntrinsicHeight(
                child: HWrapText(
                  'Um título que quebra em duas linhas',
                  style: HoreliaTextStyles.bodyLg,
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(HWrapText)).height, greaterThan(24));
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
