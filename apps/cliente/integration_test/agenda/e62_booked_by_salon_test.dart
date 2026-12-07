// Spec 008, E62 (US-085, SC-005; FR-026, FR-030), the Android side. Runs
// paired with apps/negocios/integration_test/e62_book_and_move_test.dart in
// Chrome:
//
//   1. Lívia (with the app) is signed in; the front desk books her a
//      haircut with Bia (`e62_booked`). Her time says "Marcado pelo salão",
//      and the notice of the booking is in her list.
//   2. With her time open (`e62_app_ready`), the front desk moves it
//      (`e62_moved`): the app shows the new start within 5 s of the
//      database, and the notice "Seu horário mudou" is in her list.
//
// With E2E_CROSS=solo each side runs alone: here, the salon books and moves
// by the functions the web calls, as its owner.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../support/app.dart';
import '../support/bridge.dart';
import '../support/salon_booking.dart';

const bool _solo = String.fromEnvironment('E2E_CROSS') == 'solo';

/// What the app has to show, at most this long after the database changed.
const Duration _live = Duration(seconds: 5);

void main() {
  patrolTest(
    'E62: the salon books and moves a time of Lívia, the app side',
    config: e2eConfig,
    ($) async {
      await startApp($);
      await signInLivia($);

      // 1. Booked by the salon: the label and the notice.
      final String appointmentId;
      if (_solo) {
        appointmentId = await bookAsSalon();
      } else {
        final booked =
            (await Bridge.waitSignal('e62_booked'))! as Map<String, Object?>;
        appointmentId = '${booked['id']}';
      }
      await openLink($, '/appointments/$appointmentId');
      await waitFor($, find.text(l10n.appointmentDetailTitle));
      await waitFor($, find.text(l10n.appointmentBySalon));
      final bookedTitle = await noticeTitle(
        'appointment_booked_by_establishment',
      );
      await openLink($, '/notifications');
      await waitFor($, find.text(bookedTitle));
      // Her time open again, as she would leave it.
      await openLink($, '/appointments/$appointmentId');
      await waitFor($, find.text(l10n.appointmentBySalon));

      // 2. Moved by the salon while her time is open.
      final before = await salonTimeOf(appointmentId);
      if (_solo) {
        await moveAsSalon(appointmentId);
      } else {
        await Bridge.signal('e62_app_ready', {'id': appointmentId});
      }
      final deadline = DateTime.now().add(const Duration(minutes: 10));
      var after = before;
      while (after == before) {
        if (DateTime.now().isAfter(deadline)) {
          fail('the salon did not move the time');
        }
        await $.pump(const Duration(milliseconds: 300));
        after = await salonTimeOf(appointmentId);
      }
      // Measured from when the database says it (the poll every 300 ms is
      // the only slack).
      final took = await waitFor($, find.text(after), timeout: _live);
      // Shown in the log of the run, for SC-005.
      // ignore: avoid_print
      print(
        'E62: the new time showed ${took.inMilliseconds} ms after the database',
      );
      expect(find.text(l10n.appointmentBySalon), findsWidgets);
      final movedTitle = await noticeTitle(
        'appointment_rescheduled_by_establishment',
      );
      await openLink($, '/notifications');
      await waitFor($, find.text(movedTitle));
      if (!_solo) await Bridge.signal('e62_app_done');
    },
  );
}
