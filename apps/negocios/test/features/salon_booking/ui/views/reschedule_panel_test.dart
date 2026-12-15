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
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/salon_booking/domain/repositories/salon_booking_repository.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/time_step.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/rpc_fixture.dart';
import '../../booking_fixtures.dart';
import '../../../../helpers/test_app.dart';

class _Agenda extends Mock implements SalonAgendaRepository;

const _salon = '/e/${DemoIds.belaFlor}';

Future<GoRouter> _open(
  WidgetTester tester,
  String location, {
  Size size = wideScreen,
  double textScale = 1,
  Future<void> Function()? override,
}) async {
  await setUpApp();
  await override?.call();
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

/// The agenda of the demonstration with the detail of Sônia Mendes (today,
/// 17:00 with Bianca) and "Remarcar" open.
Future<GoRouter> _toPanel(
  WidgetTester tester, {
  Size size = wideScreen,
  double textScale = 1,
  Future<void> Function()? override,
}) async {
  final router = await _open(
    tester,
    '$_salon/agenda',
    size: size,
    textScale: textScale,
    override: override,
  );
  final sonia = find.text('Sônia Mendes');
  if (size == phoneScreen) {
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
  return router;
}

void main() {
  setUpAll(() {
    registerFallbackValue(const SalonDate(2026, 12, 2));
    registerFallbackValue(AgendaView.day);
  });

  testWidgets('the panel: who does it, the day and the slots', (tester) async {
    await _toPanel(tester);
    expect(find.text(l10n.rescheduleTitle), findsOneWidget);
    expect(find.text(l10n.rescheduleServicesFixed), findsOneWidget);
    expect(find.text('Esmaltação'), findsWidgets);
    expect(find.textContaining(l10n.rescheduleBefore), findsOneWidget);
    expect(find.text(l10n.rescheduleNotice('Sônia Mendes')), findsOneWidget);
  });

  testWidgets('nobody does the service: the reason, and no free day', (
    tester,
  ) async {
    const refused = ConflictFailure(code: ConflictCodes.serviceUnavailable);
    await _toPanel(
      tester,
      override: () async {
        final booking = FakeSalonBookingRepository()
          ..monthResult = const Failure(refused)
          ..slotsResult = const Failure(refused);
        await getIt.unregister<SalonBookingRepository>();
        getIt.registerSingleton<SalonBookingRepository>(booking);
      },
    );

    expect(find.text(l10n.rescheduleServiceUnavailable), findsOneWidget);
    expect(find.byType(BookingCalendar), findsNothing);
    expect(find.text(l10n.retry), findsNothing);
    expect(find.text(l10n.errorGenericTitle), findsNothing);
    // A fit-in still shows the days to choose.
    await _tap(tester, find.widgetWithText(HChip, l10n.bookFitIn));
    expect(find.byType(BookingCalendar), findsOneWidget);
    expect(find.text(l10n.rescheduleServiceUnavailable), findsNothing);
  });

  testWidgets('reschedules to another professional and day', (tester) async {
    await _toPanel(tester);
    await _tap(
      tester,
      find.descendant(
        of: find.byType(HSidePanel),
        matching: find.widgetWithText(HChip, 'Ana Paula'),
      ),
    );
    // Tuesday 1 December, the first free slot.
    await _tap(
      tester,
      find.descendant(of: find.byType(HSidePanel), matching: find.text('1')),
    );
    final slot = find
        .descendant(
          of: find.byType(HTimeSlotGroup<DateTime>),
          matching: find.textContaining(RegExp(r'^\d\d:\d\d$')),
        )
        .first;
    await _tap(tester, slot);
    expect(find.textContaining(l10n.rescheduleAfter), findsOneWidget);
    await _tap(
      tester,
      find.descendant(
        of: find.byType(HSidePanel),
        matching: find.widgetWithText(HButton, l10n.detailReschedule),
      ),
    );
    expect(find.text(l10n.rescheduleDone), findsOneWidget);
    expect(find.text(l10n.detailTitle), findsOneWidget);
  });

  testWidgets('a fit-in before the hours asks inside the panel', (
    tester,
  ) async {
    await _toPanel(tester);
    await _tap(
      tester,
      find.descendant(
        of: find.byType(HSidePanel),
        matching: find.widgetWithText(HChip, l10n.bookFitIn),
      ),
    );
    // Saturday 28 November, open, before the hours of Bianca.
    await _tap(
      tester,
      find.descendant(of: find.byType(HSidePanel), matching: find.text('28')),
    );
    await tester.enterText(
      find.descendant(
        of: find.byType(HSidePanel),
        matching: find.byType(TextField),
      ),
      '06:00',
    );
    await tester.settle();
    await _tap(
      tester,
      find.descendant(
        of: find.byType(HSidePanel),
        matching: find.widgetWithText(HButton, l10n.detailReschedule),
      ),
    );
    expect(find.text(l10n.bookOutsideHours('Bianca')), findsOneWidget);
    await _tap(tester, find.text(l10n.rescheduleConfirmYes));
    expect(find.text(l10n.rescheduleDone), findsOneWidget);
  });

  testWidgets('"Voltar ao detalhe" and closing', (tester) async {
    await _toPanel(tester);
    await _tap(tester, find.text(l10n.rescheduleBackToDetail));
    expect(find.text(l10n.detailTitle), findsOneWidget);
    await _tap(tester, find.text(l10n.detailReschedule));
    await tester.tap(find.bySemanticsLabel(l10n.detailClose).first);
    await tester.settle();
    expect(find.text(l10n.rescheduleTitle), findsNothing);
  });

  testWidgets('on a phone and with text at 2.0', (tester) async {
    await _toPanel(tester, size: phoneScreen, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.rescheduleTitle), findsOneWidget);
  });

  group('opened by its link', () {
    const salon = '/e/5eed0000-0000-4000-8000-0000000000e1';
    const id = '3f6b8d21-9c4e-4a7b-8e10-5d2c7a9b0c01';

    Future<void> withDetail(Map<String, Object?> change) async {
      final agenda = _Agenda();
      final json = Map<String, dynamic>.of(
        JsonReader.map(
          rpcFixture('get_salon_appointment.booked_by_establishment'),
        ),
      );
      json['appointment'] = {...JsonReader.map(json['appointment']), ...change};
      json['actions'] = {
        ...JsonReader.map(json['actions']),
        'can_reschedule': false,
      };
      when(
        () => agenda.agenda(
          establishmentId: any(named: 'establishmentId'),
          from: any(named: 'from'),
          view: any(named: 'view'),
          staffMemberId: any(named: 'staffMemberId'),
        ),
      ).thenAnswer(
        (_) async => Success(
          SalonAgendaMapper.fromJson(
            rpcFixture('get_salon_agenda.booked_by_establishment'),
          ),
        ),
      );
      when(
        () => agenda.watchChanges(
          any(),
          staffMemberId: any(named: 'staffMemberId'),
        ),
      ).thenAnswer((_) => const Stream.empty());
      when(() => agenda.appointment(any())).thenAnswer(
        (_) async => Success(SalonAppointmentMapper.fromJson(json)!),
      );
      await getIt.unregister<SalonAgendaRepository>();
      getIt.registerSingleton<SalonAgendaRepository>(agenda);
    }

    testWidgets('a cancelled appointment says so, with the detail', (
      tester,
    ) async {
      await _open(
        tester,
        '$salon/appointments/$id/reschedule',
        override: () => withDetail({'status': 'cancelled_by_client'}),
      );
      expect(find.text(l10n.rescheduleCancelled), findsOneWidget);
      await _tap(tester, find.text(l10n.rescheduleSeeDetail));
      expect(find.text(l10n.detailTitle), findsOneWidget);
    });

    testWidgets('a closed appointment says so', (tester) async {
      await _open(
        tester,
        '$salon/appointments/$id/reschedule',
        override: () => withDetail({'status': 'completed'}),
      );
      expect(find.text(l10n.rescheduleClosed), findsOneWidget);
    });
  });
}
