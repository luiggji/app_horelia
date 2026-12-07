import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/change_preview_repository.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:horelia_negocios/features/schedule/ui/views/business_hours_page.dart';
import 'package:horelia_negocios/features/schedule/ui/widgets/schedule_widgets.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../schedule_fixtures.dart';

class _MockPreview extends Mock implements ChangePreviewRepository;

class _MockRepository extends Mock implements SalonScheduleRepository;

const _salon = '/e/${DemoIds.belaFlor}';

Future<GoRouter> _open(
  WidgetTester tester, {
  String location = '$_salon/hours',
  Size size = wideScreen,
  double textScale = 1,
}) async {
  useScreen(tester, size);
  await getIt<SessionListenable>().start();
  final router = createRouter(
    session: getIt<SessionListenable>(),
    initialLocation: location,
  );
  addTearDown(router.dispose);
  await tester.pumpRouter(router, textScale: textScale);
  await tester.settle();
  return router;
}

Future<_MockPreview> _mockPreview(ChangePreview preview) async {
  final repository = _MockPreview();
  when(() => repository.preview(any(), any()))
      .thenAnswer((_) async => Success(preview));
  await getIt.unregister<ChangePreviewRepository>();
  getIt.registerSingleton<ChangePreviewRepository>(repository);
  return repository;
}

Future<_MockRepository> _mockSchedule(SalonSchedule schedule) async {
  final repository = _MockRepository();
  when(() => repository.load(any())).thenAnswer((_) async => Success(schedule));
  await getIt.unregister<SalonScheduleRepository>();
  getIt.registerSingleton<SalonScheduleRepository>(repository);
  return repository;
}

Finder _time(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (w) => w is ScheduleTimeField && w.semanticLabel == label,
  ),
  matching: find.byType(TextField),
);

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text(l10n.hoursSave));
  await tester.settle();
}

void main() {
  setUpAll(() {
    registerFallbackValue(const HolidayCloseChange('h'));
    registerFallbackValue(WeekHours.closed);
  });

  setUp(() => setUpApp(salonSettings: true));

  testWidgets('the week, closures and holidays, with the zone written', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text(l10n.hoursTitle), findsOneWidget);
    expect(
      find.text(l10n.hoursTimeZone('horário de Brasília')),
      findsOneWidget,
    );
    expect(find.text('Domingo'), findsOneWidget);
    expect(find.text('Sábado'), findsOneWidget);
    // Sunday and Monday closed.
    expect(find.text(l10n.hoursClosed), findsNWidgets(2));
    expect(_time(l10n.hoursRangeStart('Quarta', 2)), findsOneWidget);
    expect(find.text('Recesso de fim de ano'), findsOneWidget);
    expect(find.text(l10n.hoursClosureRange('24/12', '02/01')), findsOneWidget);
    // Holidays already past do not show (today is 27/11).
    expect(find.textContaining('Finados'), findsOneWidget);
    expect(
      find.text(l10n.hoursHolidayLine('25/12', 'Natal', l10n.hoursClosed)),
      // This year's and the next.
      findsNWidgets(2),
    );
    expect(find.text(l10n.hoursSave), findsOneWidget);
    expect(find.text(l10n.hoursUnsaved), findsNothing);
  });

  testWidgets('a wrong range is pointed at, the rest stays typed', (
    tester,
  ) async {
    await _open(tester);
    await tester.enterText(_time(l10n.hoursRangeStart('Terça', 1)), '19:00');
    await tester.enterText(_time(l10n.hoursRangeEnd('Terça', 1)), '09:00');
    await tester.enterText(_time(l10n.hoursRangeEnd('Sexta', 1)), '01:00');
    await tester.enterText(_time(l10n.hoursRangeStart('Quarta', 2)), '11:30');
    await tester.pump();
    expect(find.text(l10n.hoursUnsaved), findsOneWidget);
    expect(find.text('${l10n.previewScheduleBefore}: 19:00'), findsNWidgets(2));
    await _save(tester);
    expect(find.text(l10n.hoursIssueInverted), findsOneWidget);
    expect(find.text(l10n.hoursIssuePastMidnight), findsOneWidget);
    expect(
      find.text(l10n.hoursIssueOverlaps('quarta', '11:30')),
      findsOneWidget,
    );
    expect(find.text(l10n.hoursIssuesCount(3)), findsOneWidget);
    // Nothing was sent, and what she typed is there.
    expect(find.text(l10n.hoursSaveTitle), findsNothing);
    expect(find.text('11:30'), findsOneWidget);
    // Fixing a range takes its warning away.
    await tester.enterText(_time(l10n.hoursRangeEnd('Sexta', 1)), '19:00');
    await tester.pump();
    expect(find.text(l10n.hoursIssuePastMidnight), findsNothing);
    expect(find.text(l10n.hoursIssuesCount(2)), findsOneWidget);
  });

  testWidgets('opening a day, adding and removing ranges, discarding', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.text('Domingo'));
    await tester.pump();
    expect(_time(l10n.hoursRangeStart('Domingo', 1)), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.hoursAddRange('domingo')));
    await tester.pump();
    expect(_time(l10n.hoursRangeStart('Domingo', 2)), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.hoursRemoveRange('domingo', 2)));
    await tester.pump();
    expect(_time(l10n.hoursRangeStart('Domingo', 2)), findsNothing);
    await tester.tap(find.text(l10n.hoursDiscard));
    await tester.pump();
    expect(_time(l10n.hoursRangeStart('Domingo', 1)), findsNothing);
    expect(find.text(l10n.hoursUnsaved), findsNothing);
  });

  testWidgets('saving reaching nothing saves at once; the schedules cut are '
      'said', (tester) async {
    await _open(tester);
    await tester.enterText(_time(l10n.hoursRangeEnd('Sábado', 1)), '14:00');
    await tester.pump();
    await _save(tester);
    expect(
      find.text(l10n.hoursTrimmedToast('Ana Paula, Bianca e Carla')),
      findsOneWidget,
    );
    expect(find.text(l10n.hoursUnsaved), findsNothing);
    expect(find.text('${l10n.previewScheduleBefore}: 18:00'), findsNothing);
  });

  testWidgets('lowering a day shows the schedules that change before '
      'confirming (choice 3B)', (tester) async {
    await _mockPreview(
      ChangePreview(
        kind: ChangeKind.businessHours,
        schedules: [
          ScheduleDiff(
            staffMemberId: DemoIds.anaPaula,
            displayName: 'Ana Paula',
            before: [hourRange(6, '08:00', '18:00')],
            after: [hourRange(6, '08:00', '14:00')],
          ),
        ],
      ),
    );
    await _open(tester);
    await tester.enterText(_time(l10n.hoursRangeEnd('Sábado', 1)), '14:00');
    await tester.pump();
    await _save(tester);
    expect(find.text(l10n.hoursSaveTitle), findsOneWidget);
    expect(
      find.text(l10n.hoursSaveIntro('horário de Brasília')),
      findsOneWidget,
    );
    expect(find.text(l10n.previewTrimmed('Ana Paula')), findsOneWidget);
    await tester.tap(find.text(l10n.hoursSaveConfirm));
    await tester.settle();
    expect(find.text(l10n.hoursSaveTitle), findsNothing);
    expect(
      find.text(l10n.hoursTrimmedToast('Ana Paula, Bianca e Carla')),
      findsOneWidget,
    );
  });

  testWidgets('a closure over a booked time is refused with the list', (
    tester,
  ) async {
    await _mockPreview(
      ChangePreview(
        kind: ChangeKind.closure,
        blocking: true,
        appointmentsCount: 1,
        appointments: [
          AffectedAppointment(
            appointmentId: 'a',
            startsAt: DateTime.utc(2026, 12, 5, 13),
            endsAt: DateTime.utc(2026, 12, 5, 14),
            clientLabel: 'Juliana Martins',
            staffDisplayName: 'Paula',
            services: const ['Manicure em gel'],
          ),
        ],
      ),
    );
    await _open(tester);
    await tester.tap(find.text(l10n.hoursClosureAdd));
    await tester.settle();
    final fields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    // Missing days are pointed at before asking anything.
    await tester.tap(find.text(l10n.hoursClosureAdd).last);
    await tester.pump();
    expect(find.text(l10n.hoursDateMissing), findsNWidgets(2));
    await tester.enterText(fields.at(1), '05/12/2026');
    await tester.enterText(fields.at(2), '04/12/2026');
    await tester.pump();
    expect(find.text(l10n.hoursClosureEndBefore), findsOneWidget);
    await tester.enterText(fields.at(2), '07/12/26');
    await tester.tap(find.text(l10n.hoursClosureAdd).last);
    await tester.settle();
    expect(find.text(l10n.hoursClosureRefusedTitle), findsOneWidget);
    expect(find.text('Juliana Martins'), findsOneWidget);
    expect(find.text(l10n.previewUnderstood), findsOneWidget);
    await tester.tap(find.text(l10n.previewUnderstood));
    await tester.settle();
    expect(find.text(l10n.hoursClosureRefusedTitle), findsNothing);
  });

  testWidgets('a closure reaching nothing is added; removing says so', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.text(l10n.hoursClosureAdd));
    await tester.settle();
    final fields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), 'Carnaval');
    await tester.enterText(fields.at(1), '16/02/2027');
    await tester.enterText(fields.at(2), '17/02/2027');
    await tester.tap(find.text(l10n.hoursClosureAdd).last);
    await tester.settle();
    expect(find.text(l10n.hoursClosureAddedToast), findsOneWidget);
    expect(find.text('Carnaval'), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.hoursClosureRemove('Carnaval')));
    await tester.settle();
    expect(find.text('Carnaval'), findsNothing);
    expect(find.text(l10n.hoursClosureRemovedToast), findsOneWidget);
    // The dialog closes without a closure.
    await tester.tap(find.text(l10n.hoursClosureAdd));
    await tester.settle();
    await tester.tap(find.byTooltip(l10n.timeOffClose));
    await tester.settle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('opening and closing a holiday', (tester) async {
    await _open(tester);
    await tester.tap(
      find
          .text(l10n.hoursHolidayLine('25/12', 'Natal', l10n.hoursClosed))
          .first,
    );
    await tester.settle();
    expect(find.text(l10n.hoursHolidayOpenedToast('Natal')), findsOneWidget);
    await tester.tap(
      find.text(l10n.hoursHolidayLine('25/12', 'Natal', l10n.hoursOpen)),
    );
    await tester.settle();
    expect(find.text(l10n.hoursHolidayClosedToast('Natal')), findsOneWidget);
  });

  testWidgets('a holiday with a booked time cannot close', (tester) async {
    await _mockPreview(
      ChangePreview(
        kind: ChangeKind.holidayClose,
        blocking: true,
        appointmentsCount: 1,
        appointments: [
          AffectedAppointment(
            appointmentId: 'a',
            startsAt: DateTime.utc(2027, 4, 21, 13),
            endsAt: DateTime.utc(2027, 4, 21, 14),
            clientLabel: 'Débora Nunes',
            staffDisplayName: 'Ana Paula',
          ),
        ],
      ),
    );
    await _open(tester);
    await tester.scrollUntilVisible(
      find.textContaining('Tiradentes'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.textContaining('Tiradentes'));
    await tester.settle();
    expect(find.text(l10n.hoursHolidayRefusedTitle('21/04')), findsOneWidget);
    expect(find.text('Débora Nunes'), findsOneWidget);
  });

  testWidgets('who only reads sees a summary, without actions (FR-008)', (
    tester,
  ) async {
    await _open(tester, location: '/e/${DemoIds.dalia}/hours');
    expect(find.text(l10n.hoursOnlyOwner), findsOneWidget);
    expect(find.text(l10n.readOnlyBadge), findsWidgets);
    expect(find.text(l10n.hoursSave), findsNothing);
    expect(find.text(l10n.hoursClosureAdd), findsNothing);
    expect(find.byType(ScheduleTimeField), findsNothing);
    expect(
      find.text(
        l10n.listAnd(
          '09:00 ${l10n.hoursRangeTo} 12:00',
          '13:00 ${l10n.hoursRangeTo} 20:00',
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.hoursHolidaysHint), findsNothing);
  });

  testWidgets('a salon in another zone writes its own', (tester) async {
    await _mockSchedule(
      boardSchedule(
        zone: EstablishmentTimeZone.parse('America/Manaus').valueOrNull,
      ),
    );
    await _open(tester);
    expect(
      find.text(l10n.hoursTimeZone('horário do Amazonas')),
      findsOneWidget,
    );
  });

  testWidgets('a zone without a name is written by its code', (tester) async {
    await _mockSchedule(
      boardSchedule(
        zone: EstablishmentTimeZone.parse('Europe/Lisbon').valueOrNull,
      ),
    );
    await _open(tester);
    expect(find.text(l10n.hoursTimeZone('fuso Europe/Lisbon')), findsOneWidget);
  });

  testWidgets('while saving everything waits (rule 13)', (tester) async {
    final repository = await _mockSchedule(boardSchedule());
    final gate = Completer<Result<List<TrimmedSchedule>>>();
    when(() => repository.saveBusinessHours(any(), any(), trim: true))
        .thenAnswer((_) => gate.future);
    await _open(tester);
    await tester.tap(find.text('Domingo'));
    await tester.pump();
    await _save(tester);
    expect(find.text(l10n.hoursDiscard), findsOneWidget);
    await tester.tap(find.text('Segunda'));
    await tester.pump();
    expect(_time(l10n.hoursRangeStart('Segunda', 1)), findsNothing);
    gate.complete(const Success([]));
    await tester.settle();
  });

  testWidgets('a failed removal is said', (tester) async {
    final repository = await _mockSchedule(boardSchedule());
    when(() => repository.removeClosure(any()))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    await _open(tester);
    await tester.tap(find.byTooltip(l10n.hoursClosureRemove('Recesso')));
    await tester.settle();
    expect(find.text('Recesso'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('offline, it says so and tries again', (tester) async {
    final repository = _MockRepository();
    when(() => repository.load(any()))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    await getIt.unregister<SalonScheduleRepository>();
    getIt.registerSingleton<SalonScheduleRepository>(repository);
    await _open(tester);
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    expect(find.text(l10n.hoursOfflineMessage), findsOneWidget);
    when(() => repository.load(any()))
        .thenAnswer((_) async => const Failure(ServerFailure()));
    await tester.tap(find.text(l10n.previewRetry));
    await tester.settle();
    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
  });

  testWidgets('loading shows the skeleton', (tester) async {
    final gate = Completer<Result<SalonSchedule>>();
    final repository = _MockRepository();
    when(() => repository.load(any())).thenAnswer((_) => gate.future);
    await getIt.unregister<SalonScheduleRepository>();
    getIt.registerSingleton<SalonScheduleRepository>(repository);
    await _open(tester);
    expect(find.byType(ScheduleLoading), findsOneWidget);
    gate.complete(Success(boardSchedule()));
    await tester.settle();
    expect(find.byType(BusinessHoursPage), findsOneWidget);
  });

  for (final (name, size, scale) in [
    ('a phone', phoneScreen, 1.0),
    ('640 px (zoom of 200%)', const Size(640, 900), 1.0),
    ('text at 2.0', wideScreen, 2.0),
  ]) {
    testWidgets('fits $name', (tester) async {
      await _open(tester, size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      expect(find.text(l10n.hoursTitle), findsWidgets);
    });
  }

  testWidgets('a salon out of her reach, by its link: "não encontrada"', (
    tester,
  ) async {
    final repository = _MockRepository();
    when(() => repository.load(any()))
        .thenAnswer((_) async => const Failure(NotFoundFailure()));
    await getIt.unregister<SalonScheduleRepository>();
    getIt.registerSingleton<SalonScheduleRepository>(repository);
    final router = await _open(tester);
    expect(find.text(l10n.notFoundTitle), findsOneWidget);
    expect(find.text(l10n.notFoundMessage), findsOneWidget);
    expect(find.text(l10n.errorGenericTitle), findsNothing);
    await tester.tap(find.text(l10n.notFoundAction));
    await tester.settle();
    expect(router.state.uri.path, '/establishments');
  });
}
