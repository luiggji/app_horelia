import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/data/repositories/shared_preferences_agenda_preferences.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/views/agenda_view.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/agenda_fixtures.dart';
import '../../../../helpers/test_app.dart';

class _MockRepository extends Mock implements SalonAgendaRepository;

void main() {
  setUpAll(() {
    registerFallbackValue(const SalonDate(2026, 11, 27));
    registerFallbackValue(AgendaView.day);
    registerFallbackValue(DateTime.utc(2026));
  });

  Future<_MockRepository> withRepository(
    Future<Result<SalonAgenda>> Function() answer,
  ) async {
    await setUpApp();
    final repository = _MockRepository();
    when(
      () => repository.agenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        view: any(named: 'view'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => answer());
    when(
      () => repository.watchChanges(
        any(),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => const Stream.empty());
    getIt
      ..unregister<SalonAgendaRepository>()
      ..registerSingleton<SalonAgendaRepository>(repository);
    return repository;
  }

  const page = AgendaPage(establishmentId: DemoIds.belaFlor);

  group('states', () {
    testWidgets('loading shows the skeleton of the columns', (tester) async {
      await withRepository(
        () => Future.delayed(
          const Duration(seconds: 1),
          () => const Failure(NetworkFailure()),
        ),
      );
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.pump();
      expect(find.byType(HAgendaTimelineSkeleton), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('loading on a phone shows the skeleton of the list', (
      tester,
    ) async {
      await withRepository(
        () => Future.delayed(
          const Duration(seconds: 1),
          () => const Failure(NetworkFailure()),
        ),
      );
      useScreen(tester, phoneScreen);
      await tester.pumpApp(page);
      await tester.pump();
      expect(find.byType(HSkeleton), findsWidgets);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('an empty day, with the way to the week', (tester) async {
      await withRepository(
        () async => Success(agendaOf(agendaJson(entries: const []))),
      );
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      expect(find.text(l10n.agendaEmptyTitle), findsOneWidget);
      await tester.tap(find.text(l10n.agendaEmptyAction));
      await tester.settle();
      expect(find.text(l10n.agendaEmptyWeekTitle), findsOneWidget);
    });

    testWidgets('no permission', (tester) async {
      await withRepository(() async => const Failure(PermissionFailure()));
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      expect(find.text(l10n.agendaNoPermissionTitle), findsOneWidget);
      expect(find.text(l10n.agendaChooseOther), findsOneWidget);
    });

    testWidgets('not found', (tester) async {
      await withRepository(() async => const Failure(NotFoundFailure()));
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      expect(find.text(l10n.notFoundTitle), findsOneWidget);
    });

    testWidgets('no connection when opening, then an error, with retry', (
      tester,
    ) async {
      var calls = 0;
      await withRepository(
        () async => calls++ == 0
            ? const Failure(NetworkFailure())
            : const Failure(ServerFailure(code: '500')),
      );
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      expect(find.text(l10n.agendaOfflineTitle), findsOneWidget);
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      expect(find.text(l10n.errorGenericTitle), findsOneWidget);
    });

    testWidgets('no connection with the agenda open keeps it, with the '
        'actions off', (tester) async {
      var calls = 0;
      await withRepository(
        () async => calls++ == 0
            ? Success(agendaOf())
            : const Failure(NetworkFailure()),
      );
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      // A tab coming back to the front fetches again.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.settle();
      expect(_rich(l10n.agendaOfflineSince('14:20')), findsOneWidget);
      expect(find.text('Maria Souza'), findsOneWidget);
      final block = tester.widget<HButton>(
        find.widgetWithText(HButton, l10n.blockTimeButton),
      );
      expect(block.onPressed, isNull);
    });

    testWidgets('a closed salon is read-only', (tester) async {
      await withRepository(
        () async => Success(agendaOf(agendaJson(status: 'closed'))),
      );
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      expect(find.text(l10n.agendaReadOnly), findsOneWidget);
    });
  });

  testWidgets('a block refused by a block and a time off says so, without '
      'speaking of an appointment', (tester) async {
    final repository = await withRepository(() async => Success(agendaOf()));
    when(
      () => repository.blockTime(
        establishmentId: any(named: 'establishmentId'),
        staffMemberId: any(named: 'staffMemberId'),
        startsAt: any(named: 'startsAt'),
        endsAt: any(named: 'endsAt'),
        note: any(named: 'note'),
      ),
    ).thenAnswer(
      (_) async => Success(
        BlockConflict([
          AgendaConflictItem(
            startsAt: DateTime.utc(2026, 11, 27, 18),
            endsAt: DateTime.utc(2026, 11, 27, 19),
            kind: 'block',
          ),
          AgendaConflictItem(
            startsAt: DateTime.utc(2026, 11, 27, 19),
            endsAt: DateTime.utc(2026, 11, 27, 20),
            kind: 'time_off',
          ),
          AgendaConflictItem(
            startsAt: DateTime.utc(2026, 11, 27, 20),
            endsAt: DateTime.utc(2026, 11, 27, 20, 15),
            kind: 'buffer',
          ),
        ]),
      ),
    );
    useScreen(tester, wideScreen);
    await tester.pumpApp(
      const AgendaPage(establishmentId: DemoIds.belaFlor, staffMemberId: ana),
    );
    await tester.settle();
    await tester.tap(find.widgetWithText(HButton, l10n.blockTimeButton));
    await tester.settle();
    await tester.tap(find.widgetWithText(HButton, l10n.blockSubmit));
    await tester.settle();
    expect(_rich(l10n.blockConflictOccupiedTitle), findsOneWidget);
    expect(_rich(l10n.blockConflictBlocked('15:00', '16:00')), findsOneWidget);
    expect(_rich(l10n.blockConflictTimeOff('16:00', '17:00')), findsOneWidget);
    expect(_rich(l10n.blockConflictBuffer('17:00', '17:15')), findsOneWidget);
    expect(_rich(l10n.blockConflictTitle), findsNothing);
  });

  group('with the demonstration', () {
    testWidgets('the day in columns, the now line, the unclosed and the '
        'legend', (tester) async {
      await setUpApp();
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      expect(find.text('Sexta, 27 de novembro'), findsOneWidget);
      expect(find.byType(HAgendaTimeline), findsOneWidget);
      expect(find.text('Ana Paula'), findsWidgets);
      expect(
        find.text(l10n.dayOffWholeDay(l10n.timeOffDayOff)),
        findsOneWidget,
      );
      expect(find.text(l10n.unclosedTitle), findsOneWidget);
      expect(find.text(l10n.legendTitle), findsOneWidget);
      expect(find.bySemanticsLabel(l10n.nowSemantic('14:20')), findsOneWidget);
      expect(find.text(l10n.liveLabel), findsOneWidget);
    });

    testWidgets('a new link to the open agenda shows the day it names', (
      tester,
    ) async {
      await setUpApp();
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      expect(find.text('Sexta, 27 de novembro'), findsOneWidget);

      // The same page of the salon, now with a day in the link (rule 15).
      await tester.pumpApp(
        const AgendaPage(
          establishmentId: DemoIds.belaFlor,
          date: SalonDate(2026, 11, 30),
        ),
      );
      await tester.settle();

      expect(find.text('Segunda, 30 de novembro'), findsOneWidget);
    });

    testWidgets('closing the legend is remembered, and "Como ler" opens it', (
      tester,
    ) async {
      await setUpApp();
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      await tester.tap(find.bySemanticsLabel(l10n.legendClose));
      await tester.settle();
      expect(find.text(l10n.legendTitle), findsNothing);
      final preferences = await SharedPreferences.getInstance();
      expect(
        preferences.getBool(SharedPreferencesAgendaPreferences.legendOpenKey),
        isFalse,
      );
      await tester.tap(find.text(l10n.legendOpen));
      await tester.settle();
      expect(find.text(l10n.legendTitle), findsOneWidget);
    });

    testWidgets('the week grid opens the day of a professional', (
      tester,
    ) async {
      await setUpApp();
      useScreen(tester, wideScreen);
      await tester.pumpApp(
        const AgendaPage(
          establishmentId: DemoIds.belaFlor,
          view: AgendaView.week,
        ),
      );
      await tester.settle();
      expect(find.text('22 a 28 de novembro'), findsOneWidget);
      expect(find.byType(HAgendaWeekCell), findsNWidgets(28));
      expect(find.text(l10n.weekClosed), findsNWidgets(8));
      expect(find.text(l10n.unclosedChip(2)), findsOneWidget);
      await tester.tap(find.byType(HAgendaWeekCell).at(5));
      await tester.settle();
      expect(find.text('Sexta, 27 de novembro'), findsOneWidget);
    });

    testWidgets('the professional sees only her agenda, without the picker', (
      tester,
    ) async {
      await setUpApp();
      useScreen(tester, wideScreen);
      await tester.pumpApp(const AgendaPage(establishmentId: DemoIds.dalia));
      await tester.settle();
      expect(find.text(l10n.allProfessionals), findsNothing);
      expect(find.text('Olga Martins'), findsWidgets);
      expect(find.text(l10n.roleProfessional), findsOneWidget);
    });

    testWidgets('the phone shows the list, the week strip and the chips', (
      tester,
    ) async {
      await setUpApp();
      useScreen(tester, phoneScreen);
      await tester.pumpApp(page);
      await tester.settle();
      expect(find.byType(HAgendaTimeline), findsNothing);
      expect(find.text(l10n.allShort), findsOneWidget);
      expect(_rich(l10n.unclosedBanner(2)), findsOneWidget);
      await tester.tap(find.text('Bianca').first);
      await tester.settle();
      expect(find.text('Luana Martins'), findsOneWidget);
      expect(find.text('Fernanda Lima'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Sábado, 28 de novembro'));
      await tester.settle();
      expect(find.text('Sábado, 28 de novembro'), findsWidgets);
    });

    testWidgets('a tap opens the detail in the side panel; Esc closes it', (
      tester,
    ) async {
      await setUpApp();
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      await tester.tap(find.text('Paula Ramos').first);
      await tester.settle();
      expect(find.text(l10n.detailTitle), findsOneWidget);
      expect(_rich(l10n.detailEnded), findsOneWidget);
      expect(find.text(l10n.detailComplete), findsOneWidget);
      expect(find.text(l10n.detailNoShow), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.settle();
      expect(find.text(l10n.detailTitle), findsNothing);
    });

    testWidgets('Enter opens the detail and Esc gives the focus back to the '
        'piece', (tester) async {
      await setUpApp();
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      final node = Focus.of(tester.element(find.text('Paula Ramos').first))
        ..requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.settle();
      expect(find.text(l10n.detailTitle), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.settle();
      expect(find.text(l10n.detailTitle), findsNothing);
      expect(node.hasFocus, isTrue);
    });

    testWidgets('a link to a detail on a phone opens the sheet over the '
        'agenda, and closing goes to the agenda of that day', (tester) async {
      await setUpApp(now: DateTime.utc(2026, 11, 27, 13, 20));
      await getIt<SessionListenable>().start();
      useScreen(tester, phoneScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation:
            '/e/${DemoIds.belaFlor}/appointments/a0000000-0000-4000-8000-000000000010',
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.text(l10n.detailTitle), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(l10n.detailClose));
      await tester.settle();
      expect(find.text(l10n.detailTitle), findsNothing);
      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        '/e/${DemoIds.belaFlor}/agenda?date=2026-11-27',
      );
    });

    testWidgets('marking a no-show asks first, then closes', (tester) async {
      await setUpApp();
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      await tester.tap(find.text('Paula Ramos').first);
      await tester.settle();
      await tester.tap(find.text(l10n.detailNoShow));
      await tester.settle();
      expect(find.text(l10n.noShowTitle), findsOneWidget);
      await tester.tap(find.text(l10n.noShowConfirm));
      await tester.settle();
      expect(find.text(l10n.noShowTitle), findsNothing);
      expect(find.text(l10n.detailTitle), findsNothing);
    });

    testWidgets('cancelling needs the reason and goes to the client', (
      tester,
    ) async {
      await setUpApp(now: DateTime.utc(2026, 11, 27, 13, 20));
      useScreen(tester, wideScreen);
      // Beatriz Costa, at 17:00, opened by its link.
      await getIt<SessionListenable>().start();
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation:
            '/e/${DemoIds.belaFlor}/appointments/a0000000-0000-4000-8000-000000000010',
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.text('Beatriz Costa'), findsWidgets);
      await tester.tap(find.text(l10n.detailCancel));
      await tester.settle();
      expect(find.text(l10n.cancelNotice), findsOneWidget);
      await tester.tap(find.widgetWithText(HButton, l10n.cancelConfirm));
      await tester.settle();
      expect(find.text(l10n.cancelReasonRequired), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Ana Paula saiu cedo');
      await tester.tap(find.widgetWithText(HButton, l10n.cancelConfirm));
      await tester.settle();
      expect(find.text(l10n.cancelNotice), findsNothing);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/e/${DemoIds.belaFlor}/agenda',
      );
    });

    testWidgets('a block over an appointment shows what is in the way, and '
        'a free one goes in', (tester) async {
      await setUpApp(now: DateTime.utc(2026, 11, 27, 13, 20));
      useScreen(tester, wideScreen);
      await tester.pumpApp(
        const AgendaPage(
          establishmentId: DemoIds.belaFlor,
          staffMemberId: DemoIds.anaPaula,
        ),
      );
      await tester.settle();
      await tester.tap(find.widgetWithText(HButton, l10n.blockTimeButton));
      await tester.settle();
      expect(find.text(l10n.blockMessage), findsOneWidget);
      // 10:30 to 11:30 is over Paula Ramos.
      await tester.tap(find.widgetWithText(HButton, l10n.blockSubmit));
      await tester.settle();
      expect(_rich(l10n.blockConflictTitle), findsOneWidget);
      // Sunday the 29th is free.
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.bySemanticsLabel(l10n.nextDay).last);
        await tester.settle();
      }
      await tester.enterText(find.byType(TextField), 'Curso');
      await tester.tap(find.widgetWithText(HButton, l10n.blockSubmit));
      await tester.settle();
      expect(find.text(l10n.blockMessage), findsNothing);
    });

    testWidgets('a block opens with "Liberar horário"', (tester) async {
      await setUpApp(now: DateTime.utc(2026, 11, 27, 13, 20));
      useScreen(tester, wideScreen);
      await tester.pumpApp(page);
      await tester.settle();
      final inTimeline = find.descendant(
        of: find.byType(HAgendaTimeline),
        matching: find.text(l10n.entryBlocked),
      );
      await tester.tap(inTimeline.first);
      await tester.settle();
      expect(find.text(l10n.blockDetailTitle), findsOneWidget);
      await tester.tap(find.text(l10n.blockRelease));
      await tester.settle();
      expect(find.text(l10n.blockDetailTitle), findsNothing);
      expect(inTimeline, findsNothing);
    });

    testWidgets('with large text nothing overflows, wide or on a phone', (
      tester,
    ) async {
      await setUpApp();
      useScreen(tester, wideScreen);
      await tester.pumpApp(page, textScale: 2);
      await tester.settle();
      expect(tester.takeException(), isNull);
      useScreen(tester, phoneScreen);
      await tester.pumpApp(page, textScale: 2);
      await tester.settle();
      expect(tester.takeException(), isNull);
    });
  });
}

Finder _rich(String text) => find.textContaining(text, findRichText: true);
