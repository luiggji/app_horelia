// Spec 005, E22 (US-047, FR-041, FR-044): Marina's day is full, so she joins
// the waitlist; the salon opens time (a direct call to the database, as the
// owner releasing a block); the notice reaches the app, "Quero a vaga" opens
// the booking on that day and she books it.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../support/agenda.dart';
import '../support/app.dart';
import '../support/bridge.dart';
import '../support/entry.dart';

void main() {
  patrolTest('E22: a time opens for the waitlist', config: e2eConfig, (
    $,
  ) async {
    final person = TestPerson(email: newEmail(), name: 'Elisa Vinte Teste');
    // A day of its own, with nothing in Marina's agenda, so the whole day
    // can be blocked (another scenario's booking would be agenda_conflict).
    final day = (await freeDays(fromDays: AgendaWindow.e22, count: 1)).single;

    // The owner blocks Marina's whole day: the day is full for her.
    final block = await callAs(salonOwnerId, '''
      public.block_agenda_time(
        '$salonId'::uuid, '$marinaId'::uuid,
        private.local_instant('${dayText(day)}'::date, '07:00', '$salonZone'),
        private.local_instant('${dayText(day)}'::date, '21:00', '$salonZone'),
        'E2E'
      )
    ''');
    // Released at the end even when a step fails, so the day of this
    // scenario does not stay blocked on the stack.
    addTearDown(
      () => callAs(salonOwnerId, "public.release_agenda_block('$block'::uuid)"),
    );
    // The engine of the free times has to see the block before the app can
    // (on 02/12/2026 it did not: private.compute_slots skipped every block
    // without an appointment, because `null is distinct from null` is false).
    expect(
      await hasFreeTimes(day),
      isFalse,
      reason:
          'a block of the salon over the whole day leaves no free time '
          '(private.compute_slots)',
    );

    await startApp($);
    await createAccount($, person);
    await startBooking($);
    await chooseMarina($);
    await pickDay($, day);
    final weekday = $(
      find.textContaining(l10n.bookingJoinWaitlistOf('').trim()),
    );
    await weekday.waitUntilVisible();
    await weekday.tap();
    await $(l10n.waitlistTitle).waitUntilVisible();
    await $(l10n.waitlistJoin).scrollTo();
    await $(l10n.waitlistJoin).tap();
    await $(l10n.waitlistJoined).waitUntilVisible();

    // The owner releases the block. The round of the minute would tell the
    // entry; the test runs it now, and delivers the notice now even in the
    // quiet hours of a nightly run (the quiet hours are proven by pgTAP 128).
    await callAs(salonOwnerId, "public.release_agenda_block('$block'::uuid)");
    final profileId = await profileIdOf(person.email);
    await Bridge.sql('''
      select private.enqueue_opening(
        '$salonId'::uuid, '${dayText(day)}'::date, 'e2e'
      );
      select private.process_agenda_openings(now());
      update public.notifications set deliver_at = now()
      where recipient_profile_id = '$profileId' and status = 'scheduled'
        and kind = 'waitlist_opening';
      select private.deliver_due_notifications(now());
    ''');

    await openLink($, '/notifications');
    await $(l10n.notificationWaitlistAction).waitUntilVisible();
    await $(l10n.notificationWaitlistAction).tap();

    // The booking opens on that day, with Marina: a time and confirm.
    await $(l10n.bookingWhenTitle).waitUntilVisible();
    await pickFirstTime($);
    await continueToReview($);
    await confirmBooking($);

    final appointment = await latestAppointment(person.email);
    expect(appointment['status'], 'confirmed');
    expect(
      await Bridge.value(
        'select status::text from public.waitlist_entries '
        "where client_profile_id = '$profileId'",
      ),
      'booked',
      reason: 'the entry of that salon and day is served (FR-043)',
    );
  });
}
