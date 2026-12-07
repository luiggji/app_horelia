import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/skip_to_content.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../features/clients/fake_clients_repository.dart';
import '../features/clients/record_fixtures.dart';
import '../helpers/test_app.dart';

/// Accessibility of the screens of spec 008 (NGW-20 to NGW-27 and the
/// changes of NGW-03 and NGW-04), FR-041: the keyboard alone, the screen
/// reader, the zoom of 200% and the touch of 48.

const _salon = '/e/${DemoIds.belaFlor}';
const _cida = '0c0c0c0c-0000-4000-8000-000000000002';

/// A 1280 × 800 window at a zoom of 200%.
const Size _zoom200 = Size(640, 900);

Future<GoRouter> _open(
  WidgetTester tester,
  String location, {
  Size size = wideScreen,
  double textScale = 1,
  bool withRecord = false,
}) async {
  await setUpApp();
  if (withRecord) {
    final repository = FakeClientsRepository()
      ..recordResult = Success(ClientRecordFound(cidaRecord()));
    await getIt.unregister<ClientsRepository>();
    getIt.registerSingleton<ClientsRepository>(repository);
  }
  await getIt<SessionListenable>().start();
  useScreen(tester, size);
  final router = createRouter(
    session: getIt<SessionListenable>(),
    initialLocation: location,
  );
  addTearDown(router.dispose);
  await tester.pumpRouter(router, textScale: textScale);
  await tester.settle();
  return router;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.settle();
  await tester.tap(finder.first);
  await tester.settle();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.settle();
}

BuildContext? get _focused => FocusManager.instance.primaryFocus?.context;

bool _focusInside(Finder finder) {
  final focused = _focused;
  if (focused == null) return false;
  return find
      .ancestor(of: find.byWidget(focused.widget), matching: finder)
      .evaluate()
      .isNotEmpty;
}

/// Every target can be touched (48 × 48, ADR-0018) and is named for the
/// screen reader.
Future<void> _expectTargets(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    await tester.pump();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  } finally {
    semantics.dispose();
  }
}

void main() {
  group('"Pular para o conteúdo"', () {
    for (final (name, location) in [
      ('the list of clients (NGW-24)', '$_salon/clients'),
      ('"Marcar" (NGW-20)', '$_salon/book'),
      ('the agenda (NGW-03)', '$_salon/agenda'),
    ]) {
      testWidgets('is the first stop and skips the menus on $name', (
        tester,
      ) async {
        await _open(tester, location);
        final link = find.widgetWithText(HButton, l10n.skipToContent);
        Opacity opacity() => tester.widget<Opacity>(
          find.ancestor(of: link, matching: find.byType(Opacity)).first,
        );
        expect(opacity().opacity, 0, reason: 'hidden until it has the focus');

        await _key(tester, LogicalKeyboardKey.tab);
        expect(_focusInside(find.byType(SkipToContent)), isTrue);
        expect(opacity().opacity, 1, reason: 'the focus is visible');

        await _key(tester, LogicalKeyboardKey.enter);
        expect(_focused, isNotNull);
        expect(_focusInside(find.byType(NegociosTopBar)), isFalse);
        expect(_focusInside(find.byType(NegociosNav)), isFalse);
        expect(opacity().opacity, 0);
      });
    }

    testWidgets('on the list of clients, the search takes the keyboard', (
      tester,
    ) async {
      await _open(tester, '$_salon/clients');
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.enter);
      // "Marcar para uma cliente" beside the title, then the search.
      for (var i = 0; i < 3 && !_focusInside(find.byType(TextField)); i++) {
        await _key(tester, LogicalKeyboardKey.tab);
      }
      expect(_focusInside(find.byType(TextField)), isTrue);
    });
  });

  group('the keyboard alone', () {
    testWidgets('"Marcar" goes from the client to the services', (
      tester,
    ) async {
      await _open(tester, '$_salon/book');
      // Tab until "Dona Cida" (a recent client) has the focus, then Enter.
      for (var i = 0; i < 60; i++) {
        await _key(tester, LogicalKeyboardKey.tab);
        if (_focusInside(find.widgetWithText(InkWell, 'Dona Cida'))) break;
      }
      expect(_focusInside(find.widgetWithText(InkWell, 'Dona Cida')), isTrue);
      await _key(tester, LogicalKeyboardKey.enter);
      final next = find.widgetWithText(HButton, l10n.bookContinue);
      for (var i = 0; i < 60; i++) {
        await _key(tester, LogicalKeyboardKey.tab);
        if (_focusInside(next)) break;
      }
      expect(_focusInside(next), isTrue);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(find.text('Manicure em gel'), findsWidgets);
    });

    testWidgets('the order of the focus follows the reading', (tester) async {
      await _open(tester, '$_salon/clients');
      double? lastTop;
      var backwards = 0;
      for (var i = 0; i < 12; i++) {
        await _key(tester, LogicalKeyboardKey.tab);
        final node = FocusManager.instance.primaryFocus;
        if (node == null || _focusInside(find.byType(SkipToContent))) continue;
        final top = node.rect.top;
        if (lastTop != null && top < lastTop - 1) backwards++;
        lastTop = top;
      }
      // The top bar, then the tabs, then the list: at most one jump back up
      // (from the end of the top bar to the start of the content row).
      expect(backwards, lessThanOrEqualTo(1));
    });
  });

  group('the screen reader and the touch of 48', () {
    testWidgets('the list of clients (NGW-24), wide and on a phone', (
      tester,
    ) async {
      await _open(tester, '$_salon/clients');
      await _expectTargets(tester);
      await _open(tester, '$_salon/clients', size: phoneScreen);
      await _expectTargets(tester);
    });

    testWidgets('the record (NGW-25) and its dialogs (NGW-27)', (tester) async {
      await _open(tester, '$_salon/clients/$_cida', withRecord: true);
      await _expectTargets(tester);
      await _tap(tester, find.text(l10n.clientEditContact));
      await _expectTargets(tester);
      await _tap(tester, find.widgetWithText(HButton, l10n.clientEditCancel));
      await _tap(tester, find.text(l10n.clientMergeAction));
      await _expectTargets(tester);
      await _tap(tester, find.text(l10n.clientMergeNotNow));
      await _tap(tester, find.byTooltip(l10n.clientMenu));
      await _tap(tester, find.text(l10n.clientErase));
      await _expectTargets(tester);
    });

    testWidgets('"Marcar": the client, the services, the time and the review '
        '(NGW-20 to NGW-23)', (tester) async {
      await _open(tester, '$_salon/book?date=2026-12-01');
      await _expectTargets(tester);
      await _tap(tester, find.text('Dona Cida'));
      await _tap(tester, find.text(l10n.bookContinue));
      await _expectTargets(tester);
      await _tap(tester, find.text('Escova modelada'));
      await _tap(tester, find.text('Ana Paula'));
      await _tap(tester, find.text(l10n.bookContinue));
      await _expectTargets(tester);
      await _tap(tester, find.text(l10n.bookFitIn));
      await _expectTargets(tester);
      await _tap(tester, find.text(l10n.bookFreeSlots));
      await _tap(
        tester,
        find.descendant(
          of: find.byType(HTimeSlotGroup<DateTime>),
          matching: find.textContaining(RegExp(r'^\d\d:\d\d$')),
        ),
      );
      await _tap(tester, find.text(l10n.bookContinue));
      expect(find.widgetWithText(HButton, l10n.bookAction), findsOneWidget);
      await _expectTargets(tester);
    });

    testWidgets('"Cliente nova" (NGW-21)', (tester) async {
      await _open(tester, '$_salon/book');
      await _tap(tester, find.text(l10n.bookNewClient));
      await _expectTargets(tester);
    });

    testWidgets('the agenda with "Marcar" and the detail with "Remarcar" '
        '(NGW-03, NGW-04) and the panel (NGW-26)', (tester) async {
      await _open(tester, '$_salon/agenda');
      await _expectTargets(tester);
      await _tap(tester, find.text('Sônia Mendes'));
      await _expectTargets(tester);
      await _tap(tester, find.text(l10n.detailReschedule));
      await _expectTargets(tester);
    });

    testWidgets('a result is read aloud: the slot taken', (tester) async {
      await _open(tester, '$_salon/book?date=2026-12-01');
      await _tap(tester, find.text('Dona Cida'));
      await _tap(tester, find.text(l10n.bookContinue));
      await _tap(tester, find.text('Escova modelada'));
      await _tap(tester, find.text('Ana Paula'));
      await _tap(tester, find.text(l10n.bookContinue));
      final live = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && (widget.properties.liveRegion ?? false),
      );
      expect(live, findsWidgets);
    });
  });

  group('the zoom of 200%', () {
    for (final (name, location, record) in [
      ('the list of clients', '$_salon/clients', false),
      ('the record', '$_salon/clients/$_cida', true),
      ('"Marcar"', '$_salon/book', false),
      ('the agenda', '$_salon/agenda', false),
    ]) {
      testWidgets('$name fits 640 px', (tester) async {
        await _open(tester, location, size: _zoom200, withRecord: record);
        expect(tester.takeException(), isNull);
        await _expectTargets(tester);
      });
    }

    testWidgets('the reschedule panel fits 640 px', (tester) async {
      await _open(tester, '$_salon/agenda', size: _zoom200);
      final sonia = find.text('Sônia Mendes');
      if (sonia.evaluate().isEmpty) {
        // The list of the phone builds as it scrolls.
        await tester.scrollUntilVisible(
          sonia,
          300,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
      }
      await _tap(tester, sonia);
      await _tap(tester, find.text(l10n.detailReschedule));
      expect(find.text(l10n.rescheduleTitle), findsWidgets);
      expect(tester.takeException(), isNull);
      await _expectTargets(tester);
    });
  });
}
