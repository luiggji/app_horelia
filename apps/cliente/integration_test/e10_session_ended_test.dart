// Spec 003, E10 (US-017, scenario 5; FR-023): the account is deleted outside
// the app (SQL on the local stack, as when the owner deletes it in the
// panel). The next action that reaches the server shows "A sua sessão
// terminou…" once, and the app goes on as a guest.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'support/app.dart';
import 'support/bridge.dart';
import 'support/entry.dart';

void main() {
  patrolTest('E10: the server ends the session', config: e2eConfig, ($) async {
    final person = TestPerson(email: newEmail());

    await startApp($);
    await createAccount($, person);

    await Bridge.sql(
      'delete from auth.users where email = ${sqlText(person.email)}',
    );

    await openTab($, l10n.tabAppointments);
    await waitFor($, find.text(l10n.sessionEndedNotice));

    // Signed out on this phone: a guest from now on.
    await openTab($, l10n.tabProfile);
    await $(l10n.profileGuestTitle).waitUntilVisible();

    // Once: the notice does not come back on the next screens.
    await $.pump(const Duration(seconds: 6));
    await openTab($, l10n.tabAppointments);
    await $(l10n.appointmentsGuestTitle).waitUntilVisible();
    await openTab($, l10n.tabHome);
    await expectGuestHome($);
    expect(find.text(l10n.sessionEndedNotice), findsNothing);
  });
}
