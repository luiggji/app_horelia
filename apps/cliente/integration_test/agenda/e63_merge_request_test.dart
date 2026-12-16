// Spec 008, E63 (US-086; FR-017, FR-018, FR-029, FR-030, FR-032), the
// Android side. Runs paired with
// apps/negocios/integration_test/e63_merge_request_test.dart in Chrome:
//
//   The front desk of Studio Bela Flor asks to join the record of paper
//   with Lívia's phone to her account (`e63_requested`). The notice "Juntar
//   o seu histórico" is in her list; she opens the request (CLI-47), accepts
//   it, and the time of the record of paper is hers, in Agendamentos
//   (`e63_app_done`).
//
// The request opens by its link, as the push and the e-mail open it: the
// list of notices of the database (list_my_notifications) does not bring
// `merge_request_id` yet, so the notice in the list cannot open it (said in
// the report of the front of spec 008).
//
// With E2E_CROSS=solo each side runs alone: here, the salon asks by the
// function the web calls, as its owner.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../support/app.dart';
import '../support/bridge.dart';
import '../support/salon_booking.dart';

const bool _solo = String.fromEnvironment('E2E_CROSS') == 'solo';

void main() {
  patrolTest(
    'E63: Lívia accepts to join her record of paper, the app side',
    config: e2eConfig,
    ($) async {
      await startApp($);
      await signInLivia($);

      final String requestId;
      final String appointmentId;
      if (_solo) {
        final asked = await requestAsSalon();
        requestId = asked.request;
        appointmentId = asked.appointment;
      } else {
        final asked =
            (await Bridge.waitSignal('e63_requested'))! as Map<String, Object?>;
        requestId = '${asked['id']}';
        appointmentId = '${asked['appointment']}';
      }

      // The notice in her list.
      final title = await noticeTitle('client_merge_request');
      await openLink($, '/notifications');
      await waitFor($, find.text(title));

      // CLI-47: she accepts.
      await openLink($, '/merge-requests/$requestId');
      await waitFor($, find.text(l10n.mergeRequestAccept));
      await $(l10n.mergeRequestAccept).tap();
      await waitFor($, find.text(l10n.mergeRequestAcceptedTitle));
      expect(
        await Bridge.value(
          'select status::text from public.client_merge_requests '
          "where id = '$requestId'",
        ),
        'accepted',
      );

      // The time of the record of paper is hers now.
      await openLink($, '/appointments/$appointmentId');
      await waitFor($, find.text(l10n.appointmentDetailTitle));
      // The service and who attends share a line ("Escova modelada · Bia").
      await waitFor($, find.textContaining(blowDryName));
      // The detail opened by its link is over the notices and the request,
      // without the bottom bar: the tab is opened by its address.
      await goToLink($, '/appointments');
      await waitFor($, find.textContaining(blowDryName));
      if (!_solo) await Bridge.signal('e63_app_done');
    },
  );
}
