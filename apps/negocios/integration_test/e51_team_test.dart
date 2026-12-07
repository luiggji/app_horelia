// Spec 009, E51 (US-091; FR-003, FR-020 to FR-022), in Chrome with
// `flutter drive`, against the local stack only. The owner of Studio Lírio
// (009 seed) deactivates Paula, who has times booked and a day off ahead:
//
//   1. the sheet "O que muda" shows the times that stay booked and how many
//      days off and blocks stop counting, the same numbers the database
//      gives (preview_salon_change);
//   2. she confirms; on the sheet she cancels one of the times with a
//      notice ("Cancelar com aviso", with the reason); the other stays;
//   3. with choice P1-A there is no "Para decidir": the time that stayed
//      shows on the agenda marked "Profissional desativada";
//   4. she reactivates Paula: the mark leaves the time, and the day off
//      does not come back.
//
// The times and the day off are written by the bridge before the screens,
// so the scenario does not depend on what the seed or a run before left.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:integration_test/integration_test.dart';

import 'support/bridge.dart';
import 'support/salon.dart';

/// Whether the day off [id] still counts (not released).
Future<bool> _counts(String id) async =>
    await Bridge.value('''
      select t.deleted_at is null from public.staff_time_off t
      where t.id = '$id'
    ''') ==
    true;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E51: the owner deactivates a professional and brings her back',
    timeout: const Timeout(Duration(minutes: 15)),
    (tester) async {
      // Typing goes to the test keyboard (see e24_e25_agenda_live_test.dart).
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      // Paula active, with two times booked and a day off on a day of her
      // agenda with nothing else.
      if (await Bridge.value(
            "select active from public.staff_members where id = '$paula'",
          ) !=
          true) {
        await callAs(ownerId, "public.set_staff_member_active('$paula', true)");
      }
      final cancelled = await book(serviceId: manicure, staffId: paula);
      final kept = await book(serviceId: manicure, staffId: paula);
      final day = await Bridge.value('''
        select min(x.day)::text
        from generate_series(
          private.local_date(now(), '$zone') + 12,
          private.local_date(now(), '$zone') + 60,
          interval '1 day'
        ) as g (at)
        cross join lateral (select g.at::date as day) as x
        where not exists (
          select 1 from public.agenda_blocks b
          where b.staff_member_id = '$paula' and b.active
            and b.period && tstzrange(
              private.local_day_start(x.day, '$zone'),
              private.local_day_start(x.day + 1, '$zone'), '[)')
        )
      ''');
      final dayOff =
          '${await callAs(ownerId, '''
        public.create_time_off(
          '$paula', 'day_off',
          private.local_day_start('$day'::date, '$zone'),
          private.local_day_start('$day'::date + 1, '$zone'),
          true, 'Consulta e2e', null
        )
      ''')}';
      expect(await _counts(dayOff), isTrue);

      // What the sheet must say, from the database itself.
      final preview = await callAs(ownerId, '''
        public.preview_salon_change(
          '$lirio',
          '{"kind": "staff_deactivate", "staff_member_id": "$paula"}'::jsonb
        )
      ''');
      final expected = jsonDecode('$preview') as Map<String, dynamic>;
      final releasedJson =
          (expected['released'] as Map<String, dynamic>?) ?? const {};
      final released =
          ((releasedJson['time_off'] as int?) ?? 0) +
          ((releasedJson['blocks'] as int?) ?? 0);
      expect(expected['appointments_count'], greaterThanOrEqualTo(2));
      expect(released, greaterThanOrEqualTo(1));

      await bootstrap(AppFlavor.dev);
      await signIn(tester, ownerEmail);

      // 1. "Desativar" from her row: the sheet with the numbers.
      go(tester, '/e/$lirio/team');
      await waitFor(tester, find.text('Paula'));
      await tap(tester, find.byTooltip(l10n.teamActions('Paula')));
      await tap(tester, find.text(l10n.teamDeactivate).last);
      await waitFor(tester, find.text(l10n.teamDeactivateTitle('Paula')));
      await waitFor(tester, find.text(l10n.previewReleased(released)));
      expect(find.text(clientName), findsWidgets);

      // 2. Confirmed; one time cancelled with a notice from the sheet.
      await tap(tester, button(l10n.teamDeactivate).last);
      final row = find.byKey(ValueKey('cancel-$cancelled'));
      await waitFor(tester, row);
      await tap(
        tester,
        find.descendant(
          of: row,
          matching: button(l10n.previewCancelWithNotice),
        ),
      );
      final reason = find.descendant(
        of: row,
        matching: input(l10n.cancelReasonLabel),
      );
      await type(tester, reason, 'Paula saiu da equipe');
      await tap(
        tester,
        find.descendant(of: row, matching: button(l10n.cancelConfirm)),
      );
      await waitFor(
        tester,
        find.descendant(of: row, matching: find.text(l10n.previewCancelled)),
      );
      await tap(tester, button(l10n.previewClose).last);
      await waitFor(tester, button(l10n.teamReactivate));
      expect(
        await Bridge.value(
          "select active from public.staff_members where id = '$paula'",
        ),
        isFalse,
      );
      expect(await statusOf(cancelled), 'cancelled_by_establishment');
      expect(await statusOf(kept), 'confirmed');
      expect(await _counts(dayOff), isFalse);

      // 3. The time that stayed, marked on the agenda.
      await expectAgendaMark(
        tester,
        appointmentId: kept,
        mark: l10n.markStaffInactive,
      );

      // 4. Back in the team: the mark leaves; the day off stays released.
      go(tester, '/e/$lirio/team');
      await tap(tester, button(l10n.teamReactivate));
      await toast(tester, l10n.teamReactivatedToast('Paula'));
      expect(
        await Bridge.value(
          "select active from public.staff_members where id = '$paula'",
        ),
        isTrue,
      );
      expect(await _counts(dayOff), isFalse);
      await expectAgendaMark(tester, appointmentId: kept, mark: null);
    },
  );
}
