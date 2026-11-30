// Spec 003, E4 (US-017, scenarios 1 and 2): the session survives the app
// closed; without internet the app still opens on Início with the account,
// and the screens that need the network say there is no connection.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import 'support/app.dart';
import 'support/entry.dart';

void main() {
  patrolTest(
    'E4: the session stays, even without internet',
    config: e2eConfig,
    ($) async {
      final person = TestPerson(email: newEmail());

      await startApp($);
      await createAccount($, person);

      await restartApp($);
      await expectAccountHome($, person);

      await goOffline($);
      try {
        await restartApp($);
        await $(HBottomNavBar).waitUntilVisible();
        expect($(l10n.entryHeading), findsNothing);
        expect($(l10n.homeGreetingGuest), findsNothing);
        await openTab($, l10n.tabAppointments);
        await $(l10n.errorOfflineTitle).waitUntilVisible();
      } finally {
        await goOnline($);
      }
    },
  );
}
