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
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:horelia_negocios/features/schedule/ui/views/time_off_page.dart';
import 'package:horelia_negocios/features/schedule/ui/widgets/schedule_widgets.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../schedule_fixtures.dart';

class _MockPreview extends Mock implements ChangePreviewRepository;

class _MockRepository extends Mock implements SalonScheduleRepository;

const _salon = '/e/${DemoIds.belaFlor}';

Future<GoRouter> _open(
  WidgetTester tester, {
  String location = '$_salon/time-off',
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

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.settle();
}

Finder _field(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is HTextField && w.label == label),
  matching: find.byType(TextField),
);

Finder get _panel => find.byType(HSidePanel);

Finder _inPanel(String text) =>
    find.descendant(of: _panel, matching: find.text(text));

Future<void> _openForm(WidgetTester tester) =>
    _tap(tester, find.text(l10n.timeOffAdd).first);

Future<void> _submit(WidgetTester tester) => _tap(
  tester,
  find.descendant(of: _panel, matching: find.text(l10n.timeOffSave)).last,
);

void main() {
  setUpAll(() => registerFallbackValue(const HolidayCloseChange('h')));

  setUp(() => setUpApp(salonSettings: true));

  testWidgets('under way and ahead, with kinds, days and the reason', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text(l10n.timeOffTitle), findsWidgets);
    expect(
      find.text(l10n.hoursTimeZone('horário de Brasília')),
      findsOneWidget,
    );
    expect(find.text(l10n.timeOffUnderWay), findsNWidgets(2));
    expect(find.text('${l10n.timeOffAhead} · 3'), findsOneWidget);
    expect(find.text(l10n.timeOffDays('25/11', '29/11')), findsOneWidget);
    expect(find.text(l10n.timeOffOneDay('Dom, 13/12')), findsOneWidget);
    expect(
      find.text(l10n.timeOffHours('Sex, 18/12', '14:00', '17:00')),
      findsOneWidget,
    );
    expect(find.text(l10n.timeOffReasonLine('viagem')), findsNWidgets(2));
    expect(find.text(l10n.timeOffKindName('other')), findsOneWidget);
    expect(find.text(l10n.timeOffEnd), findsOneWidget);
    expect(find.text(l10n.timeOffCancel), findsNWidgets(3));
    expect(find.text(l10n.timeOffAll), findsOneWidget);
  });

  testWidgets('the filter shows one professional, or says she has none', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, find.widgetWithText(HChip, 'Bianca'));
    expect(find.text('${l10n.timeOffAhead} · 2'), findsOneWidget);
    expect(find.text(l10n.timeOffUnderWay), findsNothing);
    await _tap(tester, find.widgetWithText(HChip, 'Juliana'));
    expect(find.text(l10n.timeOffFilterEmptyTitle('Juliana')), findsOneWidget);
    await _tap(tester, find.text(l10n.timeOffSeeAll));
    expect(find.text('${l10n.timeOffAhead} · 3'), findsOneWidget);
  });

  testWidgets('the link opens one professional', (tester) async {
    await _open(tester, location: '$_salon/time-off?staff=${DemoIds.carla}');
    expect(find.text(l10n.timeOffDays('25/11', '29/11')), findsOneWidget);
    expect(find.textContaining(l10n.timeOffAhead), findsNothing);
  });

  testWidgets('launching: what is missing is pointed at, then it is saved', (
    tester,
  ) async {
    await _open(tester);
    await _openForm(tester);
    expect(_panel, findsOneWidget);
    await _submit(tester);
    expect(find.text(l10n.timeOffStaffMissing), findsOneWidget);
    expect(find.text(l10n.hoursDateMissing), findsNWidgets(2));
    await _tap(
      tester,
      find.descendant(
        of: _panel,
        matching: find.widgetWithText(HChip, 'Ana Paula'),
      ),
    );
    await _tap(tester, _inPanel(l10n.timeOffKindName('vacation')));
    await tester.enterText(_field(l10n.timeOffFrom), '08/02/2027');
    await tester.enterText(_field(l10n.timeOffTo), '06/02/2027');
    await tester.pump();
    expect(find.text(l10n.timeOffEndBefore), findsOneWidget);
    await tester.enterText(_field(l10n.timeOffTo), '12/02/2027');
    await tester.enterText(_field(l10n.timeOffReason), 'viagem');
    await tester.pump();
    expect(find.text(l10n.timeOffEndBefore), findsNothing);
    await _submit(tester);
    expect(find.text(l10n.timeOffSavedToast), findsOneWidget);
    expect(_panel, findsNothing);
    expect(find.text(l10n.timeOffDays('08/02', '12/02')), findsOneWidget);
    expect(find.text('${l10n.timeOffAhead} · 4'), findsOneWidget);
  });

  testWidgets('another professional clears the days (rule 14); one not '
      'active is said at once (FR-021)', (tester) async {
    await _open(tester);
    await _openForm(tester);
    await _tap(
      tester,
      find.descendant(
        of: _panel,
        matching: find.widgetWithText(HChip, 'Bianca'),
      ),
    );
    await tester.enterText(_field(l10n.timeOffFrom), '08/02/2027');
    await tester.pump();
    await _tap(
      tester,
      find.descendant(
        of: _panel,
        matching: find.widgetWithText(
          HChip,
          l10n.timeOffStaffInactiveOption('Juliana'),
        ),
      ),
    );
    expect(find.text('08/02/2027'), findsNothing);
    expect(find.text(l10n.scheduleRefusalStaffInactive), findsOneWidget);
  });

  testWidgets('hours of one day', (tester) async {
    await _open(tester);
    await _openForm(tester);
    await _tap(tester, _inPanel(l10n.timeOffAllDay));
    expect(_field(l10n.timeOffDay), findsOneWidget);
    expect(_field(l10n.timeOffTo), findsNothing);
    await _tap(
      tester,
      find.descendant(
        of: _panel,
        matching: find.widgetWithText(HChip, 'Carla'),
      ),
    );
    await tester.enterText(_field(l10n.timeOffDay), '10/12/2026');
    await tester.enterText(_field(l10n.timeOffStartTime), '14h');
    await tester.enterText(_field(l10n.timeOffEndTime), '17:00');
    await _submit(tester);
    expect(find.text(l10n.timeOffTimeInvalid), findsOneWidget);
    await tester.enterText(_field(l10n.timeOffStartTime), '14:00');
    await tester.pump();
    await _submit(tester);
    expect(
      find.text(l10n.timeOffHours('Qui, 10/12', '14:00', '17:00')),
      findsOneWidget,
    );
  });

  testWidgets('over a booked time it is refused with the list; the form '
      'stays', (tester) async {
    final preview = _MockPreview();
    when(() => preview.preview(any(), any())).thenAnswer(
      (_) async => Success(
        ChangePreview(
          kind: ChangeKind.timeOff,
          blocking: true,
          appointmentsCount: 1,
          appointments: [
            AffectedAppointment(
              appointmentId: 'a',
              startsAt: DateTime.utc(2027, 1, 8, 13),
              endsAt: DateTime.utc(2027, 1, 8, 14),
              clientLabel: 'Fernanda Lima',
              staffDisplayName: 'Ana Paula',
              services: const ['Coloração'],
            ),
          ],
        ),
      ),
    );
    await getIt.unregister<ChangePreviewRepository>();
    getIt.registerSingleton<ChangePreviewRepository>(preview);
    await _open(tester, location: '$_salon/time-off?staff=${DemoIds.bianca}');
    await _openForm(tester);
    await tester.enterText(_field(l10n.timeOffFrom), '06/01/2027');
    await tester.enterText(_field(l10n.timeOffTo), '15/01/2027');
    await _submit(tester);
    expect(find.text(l10n.timeOffRefusedTitle), findsOneWidget);
    expect(find.text('Fernanda Lima'), findsOneWidget);
    await _tap(tester, find.text(l10n.previewUnderstood));
    expect(_panel, findsOneWidget);
    expect(find.text('06/01/2027'), findsOneWidget);
    // Closing the form.
    await _tap(tester, find.byTooltip(l10n.timeOffClose));
    expect(_panel, findsNothing);
  });

  testWidgets('one already begun ends only the rest', (tester) async {
    await _open(tester);
    await _tap(tester, find.text(l10n.timeOffEnd));
    expect(
      find.text(
        l10n.timeOffEndTitle(l10n.timeOffKindWithArticle('vacation'), 'Carla'),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.timeOffEndMessage), findsOneWidget);
    await _tap(tester, find.text(l10n.timeOffEndConfirm).last);
    expect(find.text(l10n.timeOffEndedToast), findsOneWidget);
    expect(find.text(l10n.timeOffDays('25/11', '29/11')), findsNothing);
  });

  testWidgets('one ahead is cancelled; giving up keeps it', (tester) async {
    await _open(tester, location: '$_salon/time-off?staff=${DemoIds.anaPaula}');
    await _tap(tester, find.text(l10n.timeOffCancel));
    expect(find.text(l10n.timeOffCancelMessage), findsOneWidget);
    await _tap(tester, find.text(l10n.timeOffBack));
    expect(find.text(l10n.timeOffDays('06/01', '15/01')), findsOneWidget);
    await _tap(tester, find.text(l10n.timeOffCancel));
    await _tap(tester, find.text(l10n.timeOffCancelConfirm).last);
    expect(find.text(l10n.timeOffCancelledToast), findsOneWidget);
    expect(
      find.text(l10n.timeOffFilterEmptyTitle('Ana Paula')),
      findsOneWidget,
    );
  });

  testWidgets('empty: it says so and launches from there', (tester) async {
    final repository = _MockRepository();
    when(() => repository.load(any()))
        .thenAnswer((_) async => Success(boardSchedule()));
    await getIt.unregister<SalonScheduleRepository>();
    getIt.registerSingleton<SalonScheduleRepository>(repository);
    await _open(tester);
    expect(find.text(l10n.timeOffEmptyTitle), findsOneWidget);
    expect(find.text(l10n.timeOffEmptyMessage), findsOneWidget);
    await _tap(tester, find.text(l10n.timeOffAdd).last);
    expect(_panel, findsOneWidget);
  });

  testWidgets('a professional sees only herself, chosen already', (
    tester,
  ) async {
    await _open(tester, location: '/e/${DemoIds.dalia}/time-off');
    expect(find.byType(HChip), findsNothing);
    expect(find.text(l10n.readOnlyBadge), findsNothing);
    expect(find.text('${l10n.timeOffAhead} · 2'), findsOneWidget);
    await _openForm(tester);
    expect(_inPanel('Bianca'), findsOneWidget);
    expect(
      find.descendant(of: _panel, matching: find.byType(HChip)),
      findsNWidgets(4),
    );
  });

  testWidgets('who may not launch sees no action (FR-008)', (tester) async {
    await _open(tester, location: '/e/${DemoIds.primavera}/time-off');
    expect(find.text(l10n.timeOffEmptyTitle), findsOneWidget);
    expect(find.text(l10n.timeOffEmptyReadOnly), findsOneWidget);
    expect(find.text(l10n.timeOffAdd), findsNothing);
  });

  testWidgets('offline, it says so and tries again', (tester) async {
    final repository = _MockRepository();
    when(() => repository.load(any()))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    await getIt.unregister<SalonScheduleRepository>();
    getIt.registerSingleton<SalonScheduleRepository>(repository);
    await _open(tester);
    expect(find.text(l10n.timeOffOfflineMessage), findsOneWidget);
    when(() => repository.load(any()))
        .thenAnswer((_) async => const Failure(ServerFailure()));
    await _tap(tester, find.text(l10n.previewRetry));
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
    expect(find.byType(TimeOffPage), findsOneWidget);
  });

  testWidgets('a failed cancellation keeps the list and says why', (
    tester,
  ) async {
    final demo = await getIt<SalonScheduleRepository>().load(DemoIds.belaFlor);
    final repository = _MockRepository();
    when(() => repository.load(any())).thenAnswer((_) async => demo);
    when(() => repository.cancelTimeOff(any()))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    await getIt.unregister<SalonScheduleRepository>();
    getIt.registerSingleton<SalonScheduleRepository>(repository);
    await _open(tester);
    await _tap(tester, find.text(l10n.timeOffEnd));
    await _tap(tester, find.text(l10n.timeOffEndConfirm).last);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text(l10n.timeOffEnd), findsOneWidget);
  });

  testWidgets('on a phone the form takes the place of the list', (
    tester,
  ) async {
    await _open(tester, size: phoneScreen);
    expect(tester.takeException(), isNull);
    await _openForm(tester);
    expect(_panel, findsOneWidget);
    expect(find.text('${l10n.timeOffAhead} · 3'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (name, size, scale) in [
    ('640 px (zoom of 200%)', const Size(640, 900), 1.0),
    ('text at 2.0', wideScreen, 2.0),
  ]) {
    testWidgets('fits $name', (tester) async {
      await _open(tester, size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      await _openForm(tester);
      expect(tester.takeException(), isNull);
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
