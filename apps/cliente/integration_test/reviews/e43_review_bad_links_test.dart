// Spec 007, E43 (US-072; FR-010, FR-013, FR-014; flow rule 15;
// quickstart.md, section 5): "Avaliar" opened by a link that cannot be
// reviewed says why and has its way out. The visits are written by the
// bridge: one of another account (the client of the seed), one of hers 40
// days ago (past the 30 days) and one the salon marked as "faltou".
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import '../support/app.dart';
import '../support/bridge.dart';
import '../support/entry.dart';

void main() {
  patrolTest('E43: links to reviews that cannot be', config: e2eConfig, (
    $,
  ) async {
    final person = TestPerson(email: newEmail(), name: 'Lara Links');

    await startApp($);
    await createAccount($, person);
    // A visit of the client of the seed (spec 005), not hers.
    final othersVisit = await Bridge.visit(seededClientEmail, daysAgo: 3);
    final old = await Bridge.visit(person.email, daysAgo: 40);
    final missed = await Bridge.visit(
      person.email,
      daysAgo: 5,
      status: 'no_show',
    );

    // Another account's visit: as if it did not exist.
    await openLink($, '/appointments/$othersVisit/review');
    await $(l10n.reviewNotFoundTitle).waitUntilVisible();
    await $(l10n.reviewNotFoundMessage).waitUntilVisible();
    await $(l10n.reviewSeeAppointments).tap();
    await $(l10n.appointmentsUpcoming).waitUntilVisible();
    expect($(l10n.reviewNotFoundTitle), findsNothing);

    // Hers, 40 days ago: the window is over.
    await openLink($, '/appointments/$old/review');
    await $(l10n.reviewWindowClosedTitle).waitUntilVisible();
    await $(l10n.reviewWindowClosedMessage).waitUntilVisible();
    expect($(l10n.reviewSend), findsNothing);
    await $(l10n.reviewSeePast).tap();
    await $(HBottomNavBar).waitUntilVisible();
    expect($(l10n.reviewWindowClosedTitle), findsNothing);
    // Anteriores lists it, without "Avaliar".
    await $(l10n.appointmentBookAgain).waitUntilVisible();
    expect($(l10n.appointmentReview), findsNothing);

    // Hers, marked "faltou": it cannot be reviewed.
    await openLink($, '/appointments/$missed/review');
    await $(l10n.reviewNotPossibleTitle).waitUntilVisible();
    await $(l10n.reviewNoLongerAllowed).waitUntilVisible();
    await $(l10n.reviewSeePast).tap();
    await $(HBottomNavBar).waitUntilVisible();
    expect($(l10n.reviewNotPossibleTitle), findsNothing);

    expect(
      await Bridge.value(
        'select count(*) from public.reviews '
        "where appointment_id in ('$othersVisit', '$old', '$missed')",
      ),
      0,
      reason: 'no review was written',
    );
  });
}
