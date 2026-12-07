// Spec 008, E62 (US-085, SC-005; FR-013, FR-021, FR-026, FR-030), the web
// side, in Chrome with `flutter drive`. Runs paired with the Patrol test
// apps/cliente/integration_test/agenda/e62_booked_by_salon_test.dart:
//
//   1. The front desk of Studio Bela Flor books a haircut with Bia for
//      Lívia (who has the app) and says so to the app (`e62_booked`); the
//      app shows "Marcado pelo salão" and the notice (checked there).
//   2. When the app is on her time (`e62_app_ready`), the front desk moves
//      it to a later start of the same day from the detail ("Remarcar") and
//      says so (`e62_moved`); the app shows the new time within 5 s and
//      the notice "Seu horário mudou" (checked there).
//
// With E2E_CROSS=solo each side runs alone: here, without waiting for the
// app.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:integration_test/integration_test.dart';

import 'support/bela_flor.dart';
import 'support/bridge.dart';
import 'support/salon.dart';

const bool _solo = String.fromEnvironment('E2E_CROSS') == 'solo';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E62: the salon books and moves a time of Lívia, the web side',
    timeout: const Timeout(Duration(minutes: 30)),
    (tester) async {
      // Typing goes to the test keyboard (see e24_e25_agenda_live_test.dart).
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      // A day of Bia (she works in the mornings) with nothing yet: the
      // first start for the booking, the last one for the move.
      final day = await freeDay(
        staffId: biaId,
        serviceId: haircutId,
        fromDays: Window008.e62,
      );
      final record = await liviaRecord();

      await bootstrap(AppFlavor.dev);
      await signIn(tester, belaFlorOwnerEmail);

      // 1. The first free start of the day, for Lívia, with Bia.
      go(tester, '/e/$belaFlor/book?date=$day&staff=$biaId');
      await chooseClient(tester, 'Lívia', liviaName);
      await chooseService(tester, haircutName, biaName);
      await tap(tester, slotChips.first);
      await continueBooking(tester);
      await tap(tester, button(l10n.bookAction).last);
      await waitFor(tester, find.textContaining(l10n.detailBookedBySalon));
      final booked = await latestOf(record);
      final appointmentId = '${booked['id']}';
      expect(booked['source'], 'establishment');
      if (!_solo) await Bridge.signal('e62_booked', {'id': appointmentId});

      // 2. "Remarcar" from the detail, to the last free start of the day.
      if (!_solo) await Bridge.waitSignal('e62_app_ready');
      go(tester, '/e/$belaFlor/appointments/$appointmentId');
      await tap(tester, button(l10n.detailReschedule));
      await waitFor(tester, find.text(l10n.rescheduleTitle));
      await waitFor(tester, slotChips);
      await tap(tester, slotChips.last);
      final submit = button(l10n.detailReschedule).last;
      await waitFor(tester, submit);
      expect(
        tester.widget<HButton>(submit).onPressed,
        isNotNull,
        reason: 'Remarcar is off; on the screen: ${screenTexts()}',
      );
      await tap(tester, submit);
      await waitFor(tester, find.text(l10n.rescheduleDone));
      final moved = await Bridge.rows('''
        select a.starts_at, a.status from public.appointments a
        where a.id = '$appointmentId'
      ''');
      expect(moved.single['status'], 'confirmed');
      expect(moved.single['starts_at'], isNot(booked['starts_at']));
      if (!_solo) {
        await Bridge.signal('e62_moved', {
          'id': appointmentId,
          'starts_at': moved.single['starts_at'],
        });
        // The app checks its side before the run of this one ends.
        await Bridge.waitSignal(
          'e62_app_done',
          timeout: const Duration(minutes: 20),
        );
      }
    },
  );
}
