import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/change_preview_repository.dart';
import 'package:horelia_negocios/features/salon_changes/ui/widgets/change_preview_sheet.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/test_app.dart';

class _MockRepository extends Mock implements ChangePreviewRepository;

class _MockAgenda extends Mock implements SalonAgendaRepository;

const _texts = ChangePreviewTexts(
  title: 'Pausar Escova modelada?',
  intro: 'O serviço some do perfil do salão para as clientes.',
  confirmLabel: 'Pausar serviço',
  refusedTitle: 'Não dá para fechar nesses dias',
  doneTitle: 'Escova modelada está pausada',
  directMessage: 'Escova modelada pausada.',
);

AffectedAppointment _appointment(int n) => AffectedAppointment(
  appointmentId: 'a$n',
  // Wednesday, 9 December 2026, 09:00 in São Paulo.
  startsAt: DateTime.utc(2026, 12, 9, 12),
  endsAt: DateTime.utc(2026, 12, 9, 13),
  clientLabel: 'Cliente $n',
  staffDisplayName: 'Ana Paula',
  services: const ['Escova modelada'],
);

ChangePreview _reached({int listed = 2, int count = 2}) => ChangePreview(
  kind: ChangeKind.servicePause,
  appointmentsCount: count,
  appointments: [for (var i = 1; i <= listed; i++) _appointment(i)],
);

late _MockRepository _repository;
late int _commits;
late Result<void> Function() _answer;
bool? _made;

Future<void> _open(WidgetTester tester, {Size size = wideScreen}) async {
  useScreen(tester, size);
  await tester.pumpApp(
    Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () async {
              _made = await showChangePreview(
                context,
                establishmentId: 'e',
                change: const ServicePauseChange('s'),
                commit: () async {
                  _commits++;
                  return _answer();
                },
                texts: _texts,
                zone: EstablishmentTimeZone.saoPaulo,
              );
            },
            child: const Text('pausar'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('pausar'));
  await tester.settle();
}

void _preview(Result<ChangePreview> result) =>
    when(() => _repository.preview('e', any())).thenAnswer((_) async => result);

void main() {
  setUpAll(() => registerFallbackValue(const ServicePauseChange('s')));

  setUp(() async {
    await setUpApp();
    _repository = _MockRepository();
    getIt
      ..unregister<ChangePreviewRepository>()
      ..registerSingleton<ChangePreviewRepository>(_repository);
    _commits = 0;
    _answer = () => const Success(null);
    _made = null;
  });

  testWidgets('loading the preview', (tester) async {
    final completer = Completer<Result<ChangePreview>>();
    when(() => _repository.preview('e', any()))
        .thenAnswer((_) => completer.future);
    await _open(tester);
    expect(find.bySemanticsLabel(l10n.previewLoading), findsOneWidget);
    completer.complete(Success(_reached()));
    await tester.settle();
    expect(find.text(_texts.title), findsOneWidget);
  });

  testWidgets('the list, then "Confirmar", then each with "Cancelar"', (
    tester,
  ) async {
    _preview(Success(_reached()));
    await _open(tester);
    expect(find.text(_texts.title), findsOneWidget);
    expect(find.text(_texts.intro!), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text(l10n.previewKeptAppointments(2)), findsOneWidget);
    expect(find.text('Qua, 09/12'), findsNWidgets(2));
    expect(find.text('09:00'), findsNWidgets(2));
    expect(find.text('Cliente 1'), findsOneWidget);
    expect(
      find.text(l10n.previewServiceWith('Escova modelada', 'Ana Paula')),
      findsNWidgets(2),
    );
    expect(find.text(l10n.previewKeptNote), findsOneWidget);
    expect(_commits, 0);

    await tester.tap(find.text(_texts.confirmLabel));
    await tester.settle();
    expect(_commits, 1);
    expect(find.text(_texts.doneTitle), findsOneWidget);
    expect(find.text(l10n.previewCancelWithNotice), findsNWidgets(2));
    expect(find.text(l10n.previewSeeToDecide), findsOneWidget);

    await tester.tap(find.text(l10n.previewClose));
    await tester.settle();
    expect(_made, isTrue);
  });

  testWidgets('"Cancelar com aviso" asks the reason and cancels one', (
    tester,
  ) async {
    final agenda = _MockAgenda();
    when(() => agenda.cancelBySalon('a1', 'cliente pediu'))
        .thenAnswer((_) async => const Success(null));
    getIt
      ..unregister<SalonAgendaRepository>()
      ..registerSingleton<SalonAgendaRepository>(agenda);
    _preview(Success(_reached()));
    await _open(tester);
    await tester.tap(find.text(_texts.confirmLabel));
    await tester.settle();
    await tester.tap(
      find.bySemanticsLabel(l10n.previewCancelSemantic('Cliente 1')),
    );
    await tester.settle();
    expect(find.text(l10n.cancelReasonLabel), findsOneWidget);
    await tester.tap(find.text(l10n.cancelConfirm));
    await tester.settle();
    expect(find.text(l10n.cancelReasonRequired), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'cliente pediu');
    await tester.tap(find.text(l10n.cancelConfirm));
    await tester.settle();
    expect(find.text(l10n.previewCancelled), findsOneWidget);
    verify(() => agenda.cancelBySalon('a1', 'cliente pediu')).called(1);
  });

  testWidgets('"Remarcar" closes the sheet and goes to NGW-26', (tester) async {
    _preview(Success(_reached()));
    useScreen(tester, wideScreen);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showChangePreview(
                  context,
                  establishmentId: 'e',
                  change: const ServicePauseChange('s'),
                  commit: () async => const Success(null),
                  texts: _texts,
                  zone: EstablishmentTimeZone.saoPaulo,
                ),
                child: const Text('pausar'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/e/:e/appointments/:a/reschedule',
          builder: (_, state) => Text('ngw26 ${state.pathParameters['a']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.tap(find.text('pausar'));
    await tester.settle();
    // Before the change, only the list: nothing to move yet.
    expect(find.text(l10n.detailReschedule), findsNothing);
    await tester.tap(find.text(_texts.confirmLabel));
    await tester.settle();
    expect(find.text(l10n.detailReschedule), findsNWidgets(2));
    await tester.tap(
      find.bySemanticsLabel(l10n.previewRescheduleSemantic('Cliente 2')),
    );
    await tester.settle();
    expect(find.text('ngw26 a2'), findsOneWidget);
    expect(find.text(_texts.doneTitle), findsNothing);
  });

  testWidgets('a long list says "e mais 12" with the way to the agenda', (
    tester,
  ) async {
    _preview(Success(_reached(listed: 3, count: 15)));
    await _open(tester);
    expect(
      find.text('${l10n.previewMore(12)} · ${l10n.previewSeeAgenda}'),
      findsOneWidget,
    );
  });

  testWidgets('reaching nothing makes the change without the sheet', (
    tester,
  ) async {
    _preview(const Success(ChangePreview(kind: ChangeKind.servicePause)));
    await _open(tester);
    expect(_commits, 1);
    expect(find.text(_texts.title), findsNothing);
    expect(find.text(_texts.directMessage), findsOneWidget);
    expect(_made, isTrue);
  });

  testWidgets('a change that will be refused offers "Entendi" only', (
    tester,
  ) async {
    _preview(
      Success(
        ChangePreview(
          kind: ChangeKind.closure,
          blocking: true,
          appointmentsCount: 1,
          appointments: [_appointment(1)],
        ),
      ),
    );
    await _open(tester);
    expect(find.text(_texts.refusedTitle!), findsOneWidget);
    expect(find.text(l10n.agendaConflictRefusal), findsOneWidget);
    expect(find.text(l10n.previewBlockingAppointments(1)), findsOneWidget);
    expect(find.text(_texts.confirmLabel), findsNothing);
    expect(find.text(l10n.previewSeeAgenda), findsOneWidget);
    await tester.tap(find.text(l10n.previewUnderstood));
    await tester.settle();
    expect(_commits, 0);
    expect(_made, isFalse);
  });

  testWidgets('a refusal already known is written', (tester) async {
    _preview(
      const Success(
        ChangePreview(
          kind: ChangeKind.timeOff,
          refusal: 'staff_member_inactive',
        ),
      ),
    );
    await _open(tester);
    expect(find.text(l10n.refusalStaffMemberInactive), findsOneWidget);
    expect(find.text(l10n.previewUnderstood), findsOneWidget);
  });

  testWidgets('a booking meanwhile brings the new list (rule 17)', (
    tester,
  ) async {
    _preview(Success(_reached()));
    _answer = () =>
        const Failure(ConflictFailure(code: ConflictCodes.agendaConflict));
    await _open(tester);
    _preview(Success(_reached(listed: 3, count: 3)));
    await tester.tap(find.text(_texts.confirmLabel));
    await tester.settle();
    expect(find.textContaining(l10n.agendaConflictChanged), findsOneWidget);
    expect(find.text('Cliente 3'), findsOneWidget);
    expect(find.text(_texts.confirmLabel), findsOneWidget);
  });

  testWidgets('a failed confirmation keeps the sheet with the reason', (
    tester,
  ) async {
    _preview(Success(_reached()));
    _answer = () => const Failure(NetworkFailure());
    await _open(tester);
    await tester.tap(find.text(_texts.confirmLabel));
    await tester.settle();
    expect(find.textContaining(l10n.errorOfflineMessage), findsOneWidget);
    expect(find.text(_texts.title), findsOneWidget);
  });

  testWidgets('confirming locks the sheet: a second tap does nothing', (
    tester,
  ) async {
    _preview(Success(_reached()));
    final made = Completer<Result<void>>();
    var calls = 0;
    useScreen(tester, wideScreen);
    await tester.pumpApp(
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showChangePreview(
              context,
              establishmentId: 'e',
              change: const ServicePauseChange('s'),
              commit: () {
                calls++;
                return made.future;
              },
              texts: _texts,
              zone: EstablishmentTimeZone.saoPaulo,
            ),
            child: const Text('pausar'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('pausar'));
    await tester.settle();
    await tester.tap(find.text(_texts.confirmLabel));
    await tester.pump();
    await tester.tap(find.text(_texts.confirmLabel), warnIfMissed: false);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(calls, 1);
    expect(find.text(_texts.title), findsOneWidget);
    made.complete(const Success(null));
    await tester.settle();
    expect(find.text(_texts.doneTitle), findsOneWidget);
  });

  testWidgets('the preview fails: offline, retry and back', (tester) async {
    _preview(const Failure(NetworkFailure()));
    await _open(tester);
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    _preview(const Failure(ServerFailure()));
    await tester.tap(find.text(l10n.previewRetry));
    await tester.settle();
    expect(find.text(l10n.previewFailureTitle), findsOneWidget);
    await tester.tap(find.text(l10n.previewBack));
    await tester.settle();
    expect(_made, isFalse);
    expect(_commits, 0);
  });

  testWidgets('Esc closes without changing anything', (tester) async {
    _preview(Success(_reached()));
    await _open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.settle();
    expect(find.text(_texts.title), findsNothing);
    expect(_made, isFalse);
  });

  testWidgets('the screen reader hears each appointment in one line', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    _preview(Success(_reached(listed: 1, count: 1)));
    await _open(tester);
    expect(
      find.bySemanticsLabel(
        l10n.previewAppointmentSemantic(
          'Qua, 09/12',
          '09:00',
          'Cliente 1',
          'Escova modelada',
          'Ana Paula',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('1 ${l10n.previewKeptAppointments(1)}'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('phone: from the bottom, with font 2.0', (tester) async {
    _preview(
      Success(
        ChangePreview(
          kind: ChangeKind.staffDeactivate,
          appointmentsCount: 16,
          appointments: [_appointment(1), _appointment(2), _appointment(3)],
          released: const ReleasedAgenda(timeOff: 1, blocks: 2),
          servicesWithoutStaff: const [
            ServiceRef(id: 's', name: 'Extensão de cílios'),
          ],
          schedules: [
            ScheduleDiff(
              staffMemberId: 'p',
              displayName: 'Paula',
              // Sunday is 7, as the database counts.
              before: [_hours(6, 8, 18), _hours(7, 9, 13)],
              after: [_hours(6, 8, 14)],
            ),
          ],
        ),
      ),
    );
    useScreen(tester, phoneScreen);
    await tester.pumpApp(
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showChangePreview(
              context,
              establishmentId: 'e',
              change: const StaffDeactivateChange('p'),
              commit: () async => const Success(null),
              texts: _texts,
              zone: EstablishmentTimeZone.saoPaulo,
            ),
            child: const Text('pausar'),
          ),
        ),
      ),
      textScale: 2,
    );
    await tester.tap(find.text('pausar'));
    await tester.settle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text(l10n.previewReleased(3)), findsOneWidget);
    expect(
      find.text(l10n.staffNobodyElse('Extensão de cílios')),
      findsOneWidget,
    );
    expect(find.text(l10n.previewTrimmed('Paula')), findsOneWidget);
    expect(
      find.text(
        '${l10n.previewScheduleBefore}: SÁB 08:00–18:00 · DOM 09:00–13:00',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a price change says how many keep the old price', (
    tester,
  ) async {
    _preview(
      const Success(
        ChangePreview(kind: ChangeKind.serviceUpdate, appointmentsCount: 3),
      ),
    );
    await _open(tester);
    expect(find.text(l10n.servicePriceChangePreview(3)), findsOneWidget);
    await tester.tap(find.text(_texts.confirmLabel));
    await tester.settle();
    // Nothing to decide after a price change: the sheet closes.
    expect(find.text(_texts.doneTitle), findsNothing);
    expect(_made, isTrue);
  });

  test('previewDay writes the salon day', () {
    expect(
      previewDay(
        l10n,
        DateTime.utc(2026, 12, 13, 2),
        EstablishmentTimeZone.saoPaulo,
      ),
      'Sáb, 12/12',
    );
  });
}

HourRange _hours(int weekday, int from, int to) => HourRange(
  weekday: weekday,
  range: WallClockRange.of(
    WallClockTime(from, 0),
    WallClockTime(to, 0),
  ).valueOrNull!,
);
