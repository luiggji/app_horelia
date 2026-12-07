// Spec 008, E63 (US-086; FR-017, FR-018, FR-029), the web side, in Chrome
// with `flutter drive`. Runs paired with the Patrol test
// apps/cliente/integration_test/agenda/e63_merge_request_test.dart:
//
//   The front desk of Studio Bela Flor opens the record of paper with the
//   phone of Lívia (the pair the record suggests), with a time to come,
//   taps "Juntar" and "Pedir para juntar": the record says it waits for the
//   client, and the app is told (`e63_requested`). The app opens the
//   request from its notice, accepts, and the time of the record of paper
//   shows in her appointments (checked there); then (`e63_app_done`) the
//   record of paper is joined to hers.
//
// With E2E_CROSS=solo each side runs alone: here, the request stays pending
// (the solo side of the app asks and accepts by itself).
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:integration_test/integration_test.dart';

import 'support/bela_flor.dart';
import 'support/bridge.dart';
import 'support/salon.dart';

const bool _solo = String.fromEnvironment('E2E_CROSS') == 'solo';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E63: the front desk asks Lívia to join her record of paper, the web side',
    timeout: const Timeout(Duration(minutes: 30)),
    (tester) async {
      // The note of the record is a text field: the test keyboard, as in
      // e24_e25_agenda_live_test.dart.
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);
      final paper = await paperRecord(runMark());
      final linked = await liviaRecord();

      await bootstrap(AppFlavor.dev);
      await signIn(tester, belaFlorOwnerEmail);

      go(tester, '/e/$belaFlor/clients/${paper.record}');
      // "Pode ser a mesma cliente", with "Juntar".
      await tap(tester, button(l10n.clientMergeAction));
      await tap(tester, button(l10n.clientMergeSubmit));
      // "Aguardando a cliente até <dia>": the toast and the record say it.
      final pending = l10n.clientMergePending('\u0000').split('\u0000').first;
      await waitFor(tester, find.textContaining(pending));
      final request = await Bridge.rows('''
        select r.id, r.status, r.linked_client_id from public.client_merge_requests r
        where r.unlinked_client_id = '${paper.record}'
        order by r.requested_at desc limit 1
      ''');
      expect(request.single['status'], 'pending');
      expect(request.single['linked_client_id'], linked);
      if (_solo) return;

      await Bridge.signal('e63_requested', {
        'id': request.single['id'],
        'appointment': paper.appointment,
      });
      await Bridge.waitSignal(
        'e63_app_done',
        timeout: const Duration(minutes: 20),
      );
      expect(
        await Bridge.value('''
          select merged_into_client_id from public.clients
          where id = '${paper.record}'
        '''),
        linked,
      );
      expect(
        await Bridge.value('''
          select client_id from public.appointments
          where id = '${paper.appointment}'
        '''),
        linked,
      );
    },
  );
}
