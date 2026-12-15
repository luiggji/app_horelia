import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/not_found_view.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/flagged_appointment.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/to_decide_repository.dart';
import 'package:horelia_negocios/features/salon_changes/ui/views/to_decide_page.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../to_decide_fixtures.dart';

class _MockRepository extends Mock implements ToDecideRepository;

class _MockAgenda extends Mock implements SalonAgendaRepository;

final _empty = FlaggedAppointments(zone: EstablishmentTimeZone.saoPaulo);

Future<GoRouter> _open(
  WidgetTester tester, {
  String salon = DemoIds.belaFlor,
  Size size = wideScreen,
  double textScale = 1,
}) async {
  useScreen(tester, size);
  await getIt<SessionListenable>().start();
  final router = createRouter(
    session: getIt<SessionListenable>(),
    initialLocation: '/e/$salon/to-decide',
  );
  addTearDown(router.dispose);
  await tester.pumpRouter(router, textScale: textScale);
  await tester.settle();
  return router;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.settle();
}

Finder _row(String id) => find.byKey(ValueKey('to-decide-$id'));

Finder _inRow(String id, String text) =>
    find.descendant(of: _row(id), matching: find.text(text));

Finder get _reason => find.descendant(
  of: find.byWidgetPredicate(
    (w) => w is HTextField && w.label == l10n.cancelReasonLabel,
  ),
  matching: find.byType(TextField),
);

Finder get _sheetConfirm => find.widgetWithText(HButton, l10n.cancelConfirm);

void main() {
  late _MockRepository repository;
  late _MockAgenda agenda;

  setUp(() async {
    await setUpApp(salonSettings: true, now: toDecideNow);
    repository = _MockRepository();
    agenda = _MockAgenda();
    when(() => repository.listFlagged(any()))
        .thenAnswer((_) async => Success(toDecideList));
    await getIt.unregister<ToDecideRepository>();
    getIt.registerSingleton<ToDecideRepository>(repository);
    await getIt.unregister<SalonAgendaRepository>();
    getIt.registerSingleton<SalonAgendaRepository>(agenda);
  });

  testWidgets('the times by day, with the marks, the zone and the filter', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text(l10n.toDecideIntro), findsOneWidget);
    expect(
      find.text(l10n.hoursTimeZone('horário de Brasília')),
      findsOneWidget,
    );
    expect(find.text('Ter, 08/12'), findsOneWidget);
    expect(find.text('Qua, 09/12'), findsOneWidget);
    expect(_inRow('a1', '10:00'), findsOneWidget);
    expect(_inRow('a1', 'Fernanda Lima'), findsOneWidget);
    expect(
      _inRow('a1', l10n.previewServiceWith('Extensão de cílios', 'Juliana')),
      findsOneWidget,
    );
    expect(_inRow('a1', l10n.toDecideFlagStaffInactive), findsOneWidget);
    expect(_inRow('a4', l10n.toDecideFlagOutsideSchedule), findsOneWidget);
    expect(_inRow('a4', l10n.toDecideFlagStaffServiceRemoved), findsOneWidget);
    expect(_inRow('a3', l10n.toDecideFlagServiceUnavailable), findsOneWidget);
    expect(find.text(l10n.toDecideKeep), findsNWidgets(4));
    expect(find.text(l10n.previewCancelWithNotice), findsNWidgets(4));
    for (final chip in [
      l10n.toDecideFilterChip(l10n.toDecideFilterAll, 4),
      l10n.toDecideFilterChip(l10n.toDecideFlagStaffInactive, 2),
      l10n.toDecideFilterChip(l10n.toDecideFlagOutsideSchedule, 1),
      l10n.toDecideFilterChip(l10n.toDecideFlagServiceUnavailable, 1),
      l10n.toDecideFilterChip(l10n.toDecideFilterStaffServiceRemoved, 1),
    ]) {
      expect(find.widgetWithText(HChip, chip), findsOneWidget);
    }
    // The menu shows the number, from the list itself.
    expect(find.bySemanticsLabel(l10n.navToDecideCount(4)), findsOneWidget);

    await _tap(
      tester,
      find.widgetWithText(
        HChip,
        l10n.toDecideFilterChip(l10n.toDecideFlagOutsideSchedule, 1),
      ),
    );
    expect(_row('a4'), findsOneWidget);
    expect(_row('a1'), findsNothing);
    expect(find.text('Ter, 08/12'), findsNothing);
    await _tap(
      tester,
      find.widgetWithText(
        HChip,
        l10n.toDecideFilterChip(l10n.toDecideFilterAll, 4),
      ),
    );
    expect(_row('a1'), findsOneWidget);
  });

  testWidgets('each time reads whole on the screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    expect(
      find.bySemanticsLabel(
        l10n.toDecideRowSemantic(
          'Ter, 08/12',
          '10:00',
          'Fernanda Lima',
          l10n.previewServiceWith('Extensão de cílios', 'Juliana'),
          l10n.toDecideFlagStaffInactive,
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(l10n.toDecideKeepSemantic('Renata Alves')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(l10n.previewCancelSemantic('Renata Alves')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        l10n.toDecideFilterSemantic(l10n.toDecideFlagStaffInactive, 2),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('"Manter": the time leaves the list, with the notice', (
    tester,
  ) async {
    final answer = Completer<Result<void>>();
    when(() => repository.keep('a1')).thenAnswer((_) => answer.future);
    await _open(tester);
    await tester.tap(
      find.descendant(
        of: _row('a1'),
        matching: find.widgetWithText(HButton, l10n.toDecideKeep),
      ),
    );
    await tester.pump();
    // Sending: every other action, the filter and the menu wait (rule 13).
    final others = tester.widget<HButton>(
      find.descendant(
        of: _row('a2'),
        matching: find.widgetWithText(HButton, l10n.toDecideKeep),
      ),
    );
    expect(others.onPressed, isNull);
    final move = tester.widget<HButton>(
      find.descendant(
        of: _row('a2'),
        matching: find.widgetWithText(HButton, l10n.detailReschedule),
      ),
    );
    expect(move.onPressed, isNull);
    await tester.tap(
      find.descendant(of: _row('a1'), matching: find.byType(HButton)).first,
      warnIfMissed: false,
    );
    answer.complete(const Success(null));
    await tester.settle();
    verify(() => repository.keep('a1')).called(1);
    expect(_row('a1'), findsNothing);
    expect(find.text(l10n.toDecideKept), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.navToDecideCount(3)), findsOneWidget);
  });

  testWidgets('"Cancelar com aviso": the reason, sending locks, then it '
      'leaves the list', (tester) async {
    final answer = Completer<Result<void>>();
    when(() => agenda.cancelBySalon('a3', 'O serviço foi pausado.'))
        .thenAnswer((_) => answer.future);
    await _open(tester);
    await _tap(
      tester,
      find.descendant(
        of: _row('a3'),
        matching: find.text(l10n.previewCancelWithNotice),
      ),
    );
    expect(find.text(l10n.cancelNotice), findsOneWidget);
    expect(find.text('Paula Ramos'), findsNWidgets(2));
    await _tap(tester, _sheetConfirm);
    expect(find.text(l10n.cancelReasonRequired), findsOneWidget);
    verifyNever(() => agenda.cancelBySalon(any(), any()));

    await tester.enterText(_reason, 'O serviço foi pausado.');
    await tester.pump();
    expect(find.text(l10n.textCounter(22, 300)), findsOneWidget);
    await tester.tap(_sheetConfirm);
    await tester.pump();
    expect(find.text(l10n.toDecideCancelling), findsOneWidget);
    // Closing waits, and a second tap does not send again.
    expect(tester.widget<HButton>(_sheetConfirm).onPressed, isNull);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text(l10n.cancelNotice), findsOneWidget);

    answer.complete(const Success(null));
    await tester.settle();
    verify(() => agenda.cancelBySalon('a3', 'O serviço foi pausado.'))
        .called(1);
    expect(find.text(l10n.cancelNotice), findsNothing);
    expect(_row('a3'), findsNothing);
    expect(find.text(l10n.toDecideCancelled), findsOneWidget);
  });

  testWidgets('a failed cancellation keeps the reason typed and says why', (
    tester,
  ) async {
    when(() => agenda.cancelBySalon(any(), any()))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    await _open(tester, size: phoneScreen);
    await _tap(
      tester,
      find.descendant(
        of: _row('a1'),
        matching: find.text(l10n.previewCancelWithNotice),
      ),
    );
    await tester.enterText(_reason, 'Profissional saiu.');
    await _tap(tester, _sheetConfirm);
    expect(find.text(l10n.cancelNotice), findsOneWidget);
    expect(find.text('Profissional saiu.'), findsOneWidget);
    expect(_row('a1'), findsOneWidget);
    await _tap(tester, find.text(l10n.cancelKeep));
    expect(find.text(l10n.cancelNotice), findsNothing);
    expect(_row('a1'), findsOneWidget);
  });

  testWidgets('resolved by someone else: the list is read again, with why', (
    tester,
  ) async {
    when(() => repository.keep('a1')).thenAnswer(
      (_) async => const Failure(
        ConflictFailure(code: SalonConflictCodes.invalidAppointmentStatus),
      ),
    );
    await _open(tester);
    when(() => repository.listFlagged(any()))
        .thenAnswer((_) async => Success(toDecideList.without('a1')));
    await _tap(
      tester,
      find.descendant(
        of: _row('a1'),
        matching: find.widgetWithText(HButton, l10n.toDecideKeep),
      ),
    );
    expect(
      find.textContaining(l10n.toDecideResolvedMessage, findRichText: true),
      findsOneWidget,
    );
    expect(_row('a1'), findsNothing);
  });

  testWidgets('nothing to decide', (tester) async {
    when(() => repository.listFlagged(any()))
        .thenAnswer((_) async => Success(_empty));
    await _open(tester);
    expect(find.text(l10n.toDecideEmptyTitle), findsOneWidget);
    expect(find.text(l10n.toDecideEmptyMessage), findsOneWidget);
  });

  testWidgets('offline and error, with "Tentar de novo"', (tester) async {
    when(() => repository.listFlagged(any()))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    await _open(tester);
    expect(find.text(l10n.errorOfflineTitle), findsWidgets);
    expect(find.text(l10n.toDecideOfflineMessage), findsOneWidget);
    when(() => repository.listFlagged(any()))
        .thenAnswer((_) async => const Failure(UnexpectedFailure()));
    await _tap(tester, find.text(l10n.previewRetry));
    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
    when(() => repository.listFlagged(any()))
        .thenAnswer((_) async => Success(toDecideList));
    await _tap(tester, find.text(l10n.previewRetry));
    expect(_row('a1'), findsOneWidget);
  });

  testWidgets('loading reads as one line', (tester) async {
    final answer = Completer<Result<FlaggedAppointments>>();
    when(() => repository.listFlagged(any())).thenAnswer((_) => answer.future);
    final semantics = tester.ensureSemantics();
    await _open(tester);
    expect(find.bySemanticsLabel(l10n.toDecideLoading), findsOneWidget);
    answer.complete(Success(toDecideList));
    await tester.settle();
    semantics.dispose();
  });

  testWidgets('a professional, or a salon not hers: "não encontrada"', (
    tester,
  ) async {
    when(() => repository.listFlagged(any()))
        .thenAnswer((_) async => const Failure(PermissionFailure()));
    await _open(tester, salon: DemoIds.dalia);
    expect(find.text(l10n.notFoundTitle), findsOneWidget);
    expect(find.text(l10n.notFoundAction), findsOneWidget);
  });

  testWidgets('a closed salon only shows the list', (tester) async {
    await _open(tester, salon: DemoIds.primavera);
    expect(_row('a1'), findsOneWidget);
    expect(find.text(l10n.toDecideKeep), findsNothing);
    expect(find.text(l10n.detailReschedule), findsNothing);
    expect(find.text(l10n.previewCancelWithNotice), findsNothing);
  });

  testWidgets('"Remarcar" goes to the reschedule by the salon (NGW-26)', (
    tester,
  ) async {
    final router = await _open(tester);
    expect(find.text(l10n.detailReschedule), findsNWidgets(4));
    await _tap(
      tester,
      find.bySemanticsLabel(l10n.previewRescheduleSemantic('Fernanda Lima')),
    );
    expect(
      router.routeInformationProvider.value.uri.path,
      '/e/${DemoIds.belaFlor}/appointments/a1/reschedule',
    );
  });

  testWidgets('on a phone, at 640 px and with the font at 200%', (
    tester,
  ) async {
    await _open(tester, size: phoneScreen);
    expect(find.text(l10n.toDecideIntroShort), findsOneWidget);
    expect(_inRow('a1', '10:00  Fernanda Lima'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _open(tester, size: const Size(640, 900), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(_row('a1'), findsOneWidget);
    // The actions keep the 48 touch area.
    final keep = find.descendant(
      of: _row('a1'),
      matching: find.widgetWithText(HButton, l10n.toDecideKeep),
    );
    expect(tester.getSize(keep).height, greaterThanOrEqualTo(48));
  });

  testWidgets('the keyboard reaches the filter and the actions', (
    tester,
  ) async {
    await _open(tester);
    var reached = false;
    for (var i = 0; i < 40 && !reached; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focus = FocusManager.instance.primaryFocus?.context;
      reached =
          focus != null &&
          find
              .descendant(of: _row('a1'), matching: find.byWidget(focus.widget))
              .evaluate()
              .isNotEmpty;
    }
    expect(reached, isTrue);
  });

  testWidgets('without the menu of the salon, the address is not found', (
    tester,
  ) async {
    await setUpApp(now: toDecideNow);
    await _open(tester);
    expect(find.byType(NotFoundView), findsOneWidget);
    expect(find.byType(ToDecidePage), findsNothing);
  });
}
