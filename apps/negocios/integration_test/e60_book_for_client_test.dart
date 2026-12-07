// Spec 008, E60 (US-080, SC-002; FR-001, FR-004, FR-005, FR-013), in Chrome
// with `flutter drive`, against the local stack only.
//
//   1. The front desk of Studio Bela Flor (its owner, the only login of the
//      seed there) opens "Marcar" on a day where Carla is free at 14:00,
//      finds Lívia by her name, books a manicure with Carla at 14:00 and
//      lands on the detail: "Marcado pelo salão", and on the agenda the
//      time shows marked "Pelo salão".
//   2. She books again on the same day, and the start she chose is taken
//      meanwhile (another person of the front desk blocks it): "horário
//      indisponível", with the nearest free starts to choose from (rule 17).
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:integration_test/integration_test.dart';

import 'support/bela_flor.dart';
import 'support/bridge.dart';
import 'support/salon.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E60: the front desk books Lívia at 14:00 and is told when a time is gone',
    timeout: const Timeout(Duration(minutes: 15)),
    (tester) async {
      // Typing goes to the test keyboard (see e24_e25_agenda_live_test.dart).
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      final day = await freeDay(
        staffId: carlaId,
        serviceId: manicureId,
        fromDays: Window008.e60,
        // 14:00, and a later start that does not touch her time.
        where: "y.t = '14:00'",
      );
      final record = await liviaRecord();
      final mark = runMark();
      addTearDown(
        () => Bridge.sql('''
          delete from public.agenda_blocks
          where staff_member_id = '$carlaId' and note = 'E60 $mark'
        '''),
      );

      await bootstrap(AppFlavor.dev);
      await signIn(tester, belaFlorOwnerEmail);

      // 1. Marcar: Lívia, a manicure with Carla, 14:00.
      go(tester, '/e/$belaFlor/book?date=$day&staff=$carlaId');
      await chooseClient(tester, 'Lívia', liviaName);
      await chooseService(tester, manicureName, carlaName);
      await tap(tester, slot('14:00'));
      await continueBooking(tester);
      await tap(tester, button(l10n.bookAction).last);
      // The detail: "Marcado pelo salão, por <who booked>".
      await waitFor(tester, find.textContaining(l10n.detailBookedBySalon));
      final booked = await latestOf(record);
      expect(booked['status'], 'confirmed');
      expect(booked['source'], 'establishment');
      expect(
        await Bridge.value('''
          select to_char(a.starts_at at time zone '$zone', 'YYYY-MM-DD HH24:MI')
          from public.appointments a where a.id = '${booked['id']}'
        '''),
        '$day 14:00',
      );
      final marks = await agendaMarks(
        tester,
        appointmentId: '${booked['id']}',
        day: day,
        staffId: carlaId,
      );
      expect(marks, contains(l10n.agendaBySalon));

      // 2. Again on the day: a later start is taken before "Marcar".
      final later =
          '${await Bridge.value('''
        select min(to_char(x.s at time zone '$zone', 'HH24:MI'))
        from private.compute_slots(
          '$belaFlor'::uuid,
          array(select l from private.resolve_booking_lines(
            '$belaFlor'::uuid,
            '[{"service_id": "$manicureId",'
            ' "staff_member_id": "$carlaId"}]'::jsonb) as l),
          '$day'::date, '$day'::date, now()) as x (s)
        where (x.s at time zone '$zone')::time >= '16:00'
      ''')}';
      go(tester, '/e/$belaFlor/book?date=$day&staff=$carlaId');
      await chooseClient(tester, 'Lívia', liviaName);
      await chooseService(tester, manicureName, carlaName);
      expect(find.text('14:00'), findsNothing, reason: 'her time is taken');
      await tap(tester, slot(later));
      await continueBooking(tester);
      await callAs(belaFlorOwnerId, '''
        public.block_agenda_time('$belaFlor'::uuid, '$carlaId'::uuid,
          private.local_instant('$day'::date, '$later'::time, '$zone'),
          private.local_instant('$day'::date, '$later'::time, '$zone')
            + interval '40 minutes',
          'E60 $mark')
      ''');
      await tap(tester, button(l10n.bookAction).last);
      await waitFor(tester, find.text(l10n.bookNearest));
      expect(find.byType(HTimeSlotGroup<DateTime>), findsWidgets);
      expect(find.textContaining(l10n.detailBookedBySalon), findsNothing);
    },
  );
}
