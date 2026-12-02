// Spec 005, E20 (US-041, SC-010): a guest chooses the service, the
// professional, the day and the time, signs up on the review and comes back
// to it as she left it, confirms, sees "Horário marcado!" and finds the
// appointment in Agendamentos. From the choice of the service to "Horário
// marcado!" under 90 s, not counting the sign-up.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../support/agenda.dart';
import '../support/app.dart';
import '../support/entry.dart';

void main() {
  patrolTest('E20: a guest books a time', config: e2eConfig, ($) async {
    final person = TestPerson(email: newEmail(), name: 'Carla Vinte Teste');
    final day = (await freeDays(fromDays: AgendaWindow.e20, count: 1)).single;

    await startApp($);
    await continueAsGuest($);

    final booking = Stopwatch()..start();
    await startBooking($);
    await chooseMarina($);
    await pickDay($, day);
    final time = await pickFirstTime($);
    await continueToReview($);

    // A guest is asked to sign in over the review.
    await $(l10n.bookingConfirm).tap();
    booking.stop();
    await expectEntryScreen($);
    final code = await requestCode($, person.email);
    await enterCode($, code);
    await fillSignUp($, person);

    // Back on the review, as she left it: no permission screens between.
    await $(l10n.bookingReviewTitle).waitUntilVisible();
    expect(find.textContaining(time), findsWidgets);
    booking.start();
    await confirmBooking($);
    booking.stop();
    expect(
      booking.elapsed,
      lessThan(const Duration(seconds: 90)),
      reason: 'SC-010: from the service to "Horário marcado!"',
    );

    final appointment = await latestAppointment(person.email);
    expect(appointment['status'], 'confirmed');

    await $(l10n.appointmentsSeeMine).tap();
    await $(l10n.appointmentsUpcoming).waitUntilVisible();
    await $(find.textContaining(haircutName)).first.waitUntilVisible();
  });
}
