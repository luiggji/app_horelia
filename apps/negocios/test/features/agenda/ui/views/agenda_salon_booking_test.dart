import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/agenda_presenter.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/rpc_fixture.dart';
import '../../../../helpers/test_app.dart';

class _MockRepository extends Mock implements SalonAgendaRepository;

/// The answer the database generates for the detail of a time the salon
/// booked (spec 008, T082): the ids and names below come from it.
final Map<String, dynamic> _detailJson = JsonReader.map(
  rpcFixture('get_salon_appointment.booked_by_establishment'),
);
final Map<String, dynamic> _detailRaw = JsonReader.map(
  _detailJson['appointment'],
);
final String _appointmentId = _detailRaw['id']! as String;
final String _record = _detailRaw['client_id']! as String;
final String _clientName =
    JsonReader.map(_detailRaw['client'])['name']! as String;
final String _bookedBy = _detailRaw['booked_by_name']! as String;
final String _staffNote = _detailRaw['staff_note']! as String;

/// The agenda the database generates for a time the salon booked, as [role]
/// sees it, plus a fit-in for a client without the app outside the schedule
/// (the seed has no example of one): the generated entry with those keys
/// and another record and time.
SalonAgenda _agenda({String role = 'owner'}) {
  final json = Map<String, dynamic>.of(
    JsonReader.map(rpcFixture('get_salon_agenda.booked_by_establishment')),
  );
  final entries = JsonReader.list(json['entries']);
  final booked = JsonReader.map(
    entries.firstWhere((e) => JsonReader.map(e)['type'] == 'appointment'),
  );
  final starts = DateTime.parse(booked['starts_at']! as String);
  final ends = DateTime.parse(booked['ends_at']! as String);
  const later = Duration(hours: 2);
  json['entries'] = [
    ...entries,
    {
      ...booked,
      'appointment_id': 'fit-in-appointment',
      'item_id': 'fit-in-item',
      'client_id': 'fit-in-record',
      'starts_at': starts.add(later).toIso8601String(),
      'ends_at': ends.add(later).toIso8601String(),
      'fit_in': true,
      'flags': ['outside_schedule'],
      'client': {
        ...JsonReader.map(booked['client']),
        'name': 'Dona Cida',
        'has_app': false,
      },
    },
  ];
  json['viewer'] = {
    'role': role,
    'staff_member_id': '5eed0004-0000-4000-8000-00000000f102',
  };
  return SalonAgendaMapper.fromJson(json);
}

/// The generated detail; with [hasApp] false, as a client without the app.
SalonAppointment _detail({
  Map<String, Object?> actions = const {},
  bool hasApp = false,
}) {
  final json = Map<String, dynamic>.of(_detailJson);
  json['actions'] = {...JsonReader.map(json['actions']), ...actions};
  json['appointment'] = {
    ..._detailRaw,
    'client': {...JsonReader.map(_detailRaw['client']), 'has_app': hasApp},
  };
  return SalonAppointmentMapper.fromJson(json)!;
}

// Spec 008, T063: "Marcar" on the agenda, the marks "Sem app", "Pelo
// salão" and "Encaixe", and in the detail the record link, who booked,
// the note for the team, WhatsApp also without the app and "Remarcar".
void main() {
  setUpAll(() {
    registerFallbackValue(const SalonDate(2026, 12, 2));
    registerFallbackValue(AgendaView.day);
  });

  Future<GoRouter> open(
    WidgetTester tester,
    String location, {
    SalonAgenda? agenda,
    SalonAppointment? detail,
    Size size = wideScreen,
  }) async {
    await setUpApp(now: DateTime.utc(2026, 12, 2, 12));
    final repository = _MockRepository();
    when(
      () => repository.agenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        view: any(named: 'view'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) async => Success(agenda ?? _agenda()));
    when(
      () => repository.watchChanges(
        any(),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => const Stream.empty());
    when(() => repository.appointment(any()))
        .thenAnswer((_) async => Success(detail ?? _detail()));
    getIt
      ..unregister<SalonAgendaRepository>()
      ..registerSingleton<SalonAgendaRepository>(repository);
    await getIt<SessionListenable>().start();
    useScreen(tester, size);
    final router = createRouter(
      session: getIt<SessionListenable>(),
      initialLocation: location,
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.settle();
    return router;
  }

  String path(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.toString();

  const salon = '/e/${DemoIds.belaFlor}';

  test('the marks of an appointment booked by the salon', () {
    final presenter = AgendaPresenter(l10n, _agenda());
    final [booked, cida] = _agenda().appointments.toList();
    expect(booked.source, BookingSource.establishment);
    expect(presenter.entryMarks(booked).map((mark) => mark.label), [
      l10n.agendaBySalon,
    ]);
    expect(presenter.entryMarks(cida).map((mark) => mark.label), [
      l10n.markOutsideSchedule,
      l10n.clientNoApp,
      l10n.agendaFitIn,
    ]);
    expect(
      presenter.appointmentSemantics(cida),
      contains(l10n.clientNoApp.toLowerCase()),
    );
  });

  testWidgets('the cards show "Sem app" and "Encaixe"', (tester) async {
    await open(tester, '$salon/agenda?date=2026-12-02');
    expect(find.text(l10n.clientNoApp), findsWidgets);
    expect(find.text(l10n.agendaFitIn), findsWidgets);
  });

  testWidgets('"Marcar" opens on the day shown, for the owner', (tester) async {
    final router = await open(tester, '$salon/agenda?date=2026-12-02');
    await tester.tap(find.text(l10n.bookAction));
    await tester.settle();
    expect(path(router), '$salon/book?date=2026-12-02');
  });

  testWidgets('"Marcar" opens with herself, for a professional', (
    tester,
  ) async {
    final router = await open(
      tester,
      '$salon/agenda?date=2026-12-02',
      agenda: _agenda(role: 'professional'),
    );
    await tester.tap(find.text(l10n.bookAction));
    await tester.settle();
    expect(
      path(router),
      '$salon/book?date=2026-12-02'
      '&staff=5eed0004-0000-4000-8000-00000000f102',
    );
  });

  testWidgets('"Marcar" on a phone', (tester) async {
    final router = await open(
      tester,
      '$salon/agenda?date=2026-12-02',
      size: phoneScreen,
    );
    await tester.ensureVisible(find.text(l10n.bookAction));
    await tester.tap(find.text(l10n.bookAction));
    await tester.settle();
    expect(path(router), '$salon/book?date=2026-12-02');
  });

  group('the detail (NGW-04)', () {
    // The salon of the sample answers.
    const salon = '/e/5eed0000-0000-4000-8000-0000000000e1';

    testWidgets('who booked, the marks, the team note and WhatsApp', (
      tester,
    ) async {
      await open(tester, '$salon/appointments/$_appointmentId');
      expect(find.text(l10n.detailBookedBy(_bookedBy)), findsOneWidget);
      expect(find.text(l10n.agendaBySalon), findsWidgets);
      expect(find.text(l10n.clientNoApp), findsWidgets);
      expect(find.text(l10n.detailStaffNote.toUpperCase()), findsOneWidget);
      expect(find.text(_staffNote), findsOneWidget);
      expect(find.text(l10n.detailStaffNoteHint), findsOneWidget);
      // FR-028: the WhatsApp of the salon also for a client without the app.
      expect(find.text(l10n.detailWhatsapp), findsOneWidget);
      expect(
        find.text(l10n.historyBookedByEstablishment(_bookedBy)),
        findsNothing,
      );
      expect(
        find.textContaining(l10n.historyBookedByEstablishment(_bookedBy)),
        findsOneWidget,
      );
    });

    testWidgets('the name opens the record', (tester) async {
      final router = await open(tester, '$salon/appointments/$_appointmentId');
      await tester.tap(
        find.bySemanticsLabel(l10n.detailOpenRecordSemantic(_clientName)),
      );
      await tester.settle();
      expect(path(router), '$salon/clients/$_record');
    });

    testWidgets('"Remarcar" opens the reschedule panel', (tester) async {
      await open(tester, '$salon/appointments/$_appointmentId');
      await tester.tap(find.text(l10n.detailReschedule));
      await tester.settle();
      expect(find.text(l10n.rescheduleTitle), findsOneWidget);
    });

    testWidgets('without the actions, neither the link nor "Remarcar"', (
      tester,
    ) async {
      await open(
        tester,
        '$salon/appointments/$_appointmentId',
        detail: _detail(
          actions: {'can_reschedule': false, 'can_open_record': false},
        ),
      );
      expect(find.text(l10n.detailReschedule), findsNothing);
      expect(
        find.bySemanticsLabel(l10n.detailOpenRecordSemantic(_clientName)),
        findsNothing,
      );
      expect(find.text(_clientName), findsWidgets);
    });

    testWidgets('a fit-in reads "Encaixe" in its history', (tester) async {
      final json = Map<String, dynamic>.of(_detailJson);
      json['appointment'] = {
        ..._detailRaw,
        'fit_in': true,
        'booked_by_name': null,
      };
      json['history'] = [
        {
          'at': '2026-12-02T11:20:00Z',
          'action': 'appointment.fit_in',
          'actor_role': 'manager',
          'actor_name': 'Renata',
        },
        {
          'at': '2026-12-02T11:50:00Z',
          'action': 'appointment.rescheduled_by_establishment',
          'actor_role': 'owner',
          'actor_name': 'Ana',
        },
      ];
      await open(
        tester,
        '$salon/appointments/$_appointmentId',
        detail: SalonAppointmentMapper.fromJson(json),
      );
      expect(find.text(l10n.detailBookedBySalon), findsOneWidget);
      expect(find.text(l10n.agendaFitIn), findsWidgets);
      expect(find.textContaining(l10n.historyFitIn('Renata')), findsOneWidget);
      expect(
        find.textContaining(l10n.historyRescheduledByEstablishment('Ana')),
        findsOneWidget,
      );
    });
  });
}
