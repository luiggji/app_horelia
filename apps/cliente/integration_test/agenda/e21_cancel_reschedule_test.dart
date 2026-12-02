// Spec 005, E21 (US-045, US-046): inside the 24 h of the salon she
// reschedules and cancels with no warning; with less than 24 h left the
// screens warn her (reschedule once, cancel anyway) before she cancels.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../support/agenda.dart';
import '../support/app.dart';
import '../support/bridge.dart';
import '../support/entry.dart';

/// An appointment of Corte feminino with Marina in about 3 hours, written
/// straight in the database as the seed writes them: the app could not book
/// it at night (outside the hours of the salon), and the test needs one
/// inside the 24 h whatever the time of the run. It takes the first whole
/// hour, from 3 to 12 hours ahead, where Marina's agenda is empty for the
/// 60 minutes and the cleaning, so it never meets an appointment of the
/// seed or of another scenario.
Future<String> _appointmentInThreeHours(String profileId) async {
  final id = '${await Bridge.value('select gen_random_uuid() as id')}';
  await Bridge.sql('''
    do \$\$
    declare
      v_service public.services;
      v_client uuid;
      v_starts timestamptz;
      v_ends timestamptz;
    begin
      select h.starts into v_starts
      from generate_series(3, 12) as g (n)
      cross join lateral (
        select date_trunc('hour', now()) + make_interval(hours => g.n) as starts
      ) as h
      where not exists (
        select 1 from public.agenda_blocks b
        where b.agenda_owner_id = private.agenda_owner_of('$marinaId'::uuid)
          and b.active
          and b.period && tstzrange(h.starts, h.starts + interval '80 minutes')
      )
      order by g.n
      limit 1;
      if v_starts is null then
        raise exception 'no empty hour of Marina in the next 12 hours';
      end if;
      v_ends := v_starts + interval '60 minutes';
      select * into v_service from public.services where id = '$haircutId';
      select id into v_client from public.clients
      where establishment_id = '$salonId' and profile_id = '$profileId';
      insert into public.appointments (id, establishment_id, client_id,
        client_profile_id, starts_at, ends_at, total_cents,
        cancel_notice_hours, late_tolerance_minutes, request_id)
      values ('$id', '$salonId', v_client, '$profileId', v_starts, v_ends,
        v_service.price_cents, 24, 15, gen_random_uuid());
      insert into public.appointment_items (id, establishment_id,
        appointment_id, position, service_id, service_name, price_mode,
        price_cents, duration_minutes, buffer_after_minutes, staff_member_id,
        starts_at, ends_at)
      values (gen_random_uuid(), '$salonId', '$id', 1, v_service.id,
        v_service.name, v_service.price_mode, v_service.price_cents, 60,
        v_service.buffer_after_minutes, '$marinaId', v_starts, v_ends);
      perform private.write_appointment_blocks('$id');
    end
    \$\$;
  ''');
  return id;
}

void main() {
  patrolTest(
    'E21: cancel and reschedule, inside and outside the deadline',
    config: e2eConfig,
    ($) async {
      final person = TestPerson(email: newEmail(), name: 'Dora Vinte Teste');
      final days = await freeDays(fromDays: AgendaWindow.e21);

      await startApp($);
      await createAccount($, person);
      await bookHaircut($, days.first);

      // Inside the deadline: reschedule to the next free day.
      await $(l10n.appointmentsSeeMine).tap();
      await $(find.textContaining(haircutName)).first.tap();
      await $(l10n.appointmentDetailTitle).waitUntilVisible();
      await $(l10n.appointmentReschedule).scrollTo();
      await $(l10n.appointmentReschedule).tap();
      await $(l10n.rescheduleHeading).waitUntilVisible();
      expect($(alertPart(l10n.lateRescheduleLead(24))), findsNothing);
      await pickDay($, days.last);
      await pickFirstTime($);
      await $(l10n.rescheduleConfirm).tap();
      await $(l10n.appointmentDetailTitle).waitUntilVisible();
      final moved = await Bridge.value('''
      select private.local_date(a.starts_at, '$salonZone')::text as day
      from public.appointments a join auth.users u on u.id = a.client_profile_id
      where u.email = ${sqlText(person.email)}
    ''');
      expect(moved, dayText(days.last));

      // Inside the deadline: cancel with no warning.
      await $(l10n.appointmentCancel).scrollTo();
      await $(l10n.appointmentCancel).tap();
      await $(alertPart(l10n.cancelWithinLead)).waitUntilVisible();
      await $(l10n.cancelConfirm).tap();
      await $(l10n.appointmentStatusCancelledByYou).waitUntilVisible();
      final cancelled = await latestAppointment(person.email);
      expect(cancelled['status'], 'cancelled_by_client');

      // Outside the deadline: the detail and the reschedule warn, and the
      // cancel asks again.
      final profileId = await profileIdOf(person.email);
      final late = await _appointmentInThreeHours(profileId);
      await openLink($, '/appointments/$late');
      await $(l10n.appointmentNoticePassed(24)).waitUntilVisible();
      await $(l10n.appointmentReschedule).scrollTo();
      await $(l10n.appointmentReschedule).tap();
      await $(alertPart(l10n.lateRescheduleLead(24))).waitUntilVisible();
      await tapBack($);

      await $(l10n.appointmentCancel).scrollTo();
      await $(l10n.appointmentCancel).tap();
      await $(l10n.cancelLateTitle(24)).waitUntilVisible();
      await $(l10n.cancelAnyway).tap();
      await $(l10n.appointmentStatusCancelledByYou).waitUntilVisible();
      expect(
        await Bridge.rows(
          'select status, cancelled_late from public.appointments '
          "where id = '$late'",
        ),
        [
          {'status': 'cancelled_by_client', 'cancelled_late': true},
        ],
      );
    },
  );
}
