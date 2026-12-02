// Spec 005, E24 and E25 (US-044, SC-005), the Android side. Runs paired with
// apps/negocios/integration_test/e24_e25_agenda_live_test.dart in Chrome:
//
// E24: the agenda of the salon is open on the web on the day; she books in
//      the app; the web shows the time within 5 s (checked on the web side).
// E25: the web cancels with a reason; the app shows "Cancelado pelo salão"
//      within 5 s (checked here).
//
// The two sides meet through the signals of the bridge. With
// E2E_CROSS=solo (research R24, plan B) each side runs alone and the other
// one is a direct call to the database: here, the owner cancels by the
// function the web calls.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../support/agenda.dart';
import '../support/app.dart';
import '../support/bridge.dart';
import '../support/entry.dart';

const bool _solo = String.fromEnvironment('E2E_CROSS') == 'solo';

/// The name the web looks for on the agenda.
const String crossClientName = 'Bruna Cruzada Teste';

/// What the app has to show, at most this long after the database changed.
const Duration _live = Duration(seconds: 5);

void main() {
  patrolTest(
    'E24 and E25: the app and the web agenda, live',
    config: e2eConfig,
    ($) async {
      final person = TestPerson(email: newEmail(), name: crossClientName);

      await startApp($);
      await createAccount($, person);

      // E24: the web opens the agenda on a day with free times and says which.
      final SalonDay day;
      if (_solo) {
        day = (await freeDays(fromDays: AgendaWindow.e24, count: 1)).single;
      } else {
        final ready =
            (await Bridge.waitSignal('e24_web_ready'))! as Map<String, Object?>;
        final parts = '${ready['day']}'.split('-').map(int.parse).toList();
        day = (year: parts[0], month: parts[1], day: parts[2]);
      }
      await bookHaircut($, day);
      final appointmentId = '${(await latestAppointment(person.email))['id']}';
      if (!_solo) await Bridge.signal('e24_booked', {'id': appointmentId});

      // E25: her appointment open in the app while the salon cancels it.
      await openLink($, '/appointments/$appointmentId');
      await $(l10n.appointmentDetailTitle).waitUntilVisible();
      if (_solo) {
        await callAs(
          salonOwnerId,
          'public.cancel_appointment_by_establishment('
          "'$appointmentId'::uuid, 'Imprevisto no salão')",
        );
      } else {
        await Bridge.signal('e25_app_ready', {'id': appointmentId});
      }

      // Measured from when the database says it, not from the signal: the
      // poll every 300 ms is the only slack.
      final deadline = DateTime.now().add(const Duration(minutes: 10));
      while (await Bridge.value(
            'select status::text from public.appointments '
            "where id = '$appointmentId'",
          ) !=
          'cancelled_by_establishment') {
        if (DateTime.now().isAfter(deadline)) {
          fail('the salon did not cancel the appointment');
        }
        await $.pump(const Duration(milliseconds: 300));
      }
      final took = await waitFor(
        $,
        find.text(l10n.appointmentStatusCancelledByPlace),
        timeout: _live,
      );
      // Shown in the log of the run, for SC-005.
      // ignore: avoid_print
      print(
        'E25: "Cancelado pelo salão" ${took.inMilliseconds} ms '
        'after the database',
      );
    },
  );
}
