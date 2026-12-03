// Spec 007, E41 (US-071; FR-007; flow rule 16; quickstart.md, section 5):
// a guest taps the heart on a salon's profile, creates her account with the
// e-mail code (Mailpit) and comes back to the same profile with the heart
// full; back leaves the profile for Início, never for a step of the entry.
// E5 (spec 003) is the same with an account that already exists.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import '../support/agenda.dart';
import '../support/app.dart';
import '../support/entry.dart';
import '../support/reviews.dart';

void main() {
  patrolTest('E41: a guest favorites a place', config: e2eConfig, ($) async {
    final person = TestPerson(email: newEmail(), name: 'Gabriela Convidada');

    await startApp($);
    await continueAsGuest($);
    await openLink($, '/places/$salonSlug');

    // The heart asks for an account: the entry, over the profile.
    await $(heartToAdd(salonName)).tap();
    await expectEntryScreen($);
    final code = await requestCode($, person.email);
    await enterCode($, code);
    await fillSignUp($, person);

    // Back on the profile, with no permission screen in between, and the
    // heart she tapped as a guest now full.
    await $(heartToRemove(salonName)).waitUntilVisible();
    expect($(l10n.entryHeading), findsNothing);
    expect($(l10n.locationTitle), findsNothing);
    final profileId = await profileIdOf(person.email);
    await waitForValue(
      'select count(*) from public.favorites '
      "where profile_id = '$profileId' and establishment_id = '$salonId'",
      1,
      reason: 'the place saved in her new account',
    );

    // Back leaves the profile for Início, never for a step of the entry.
    await tapBack($);
    await $(HBottomNavBar).waitUntilVisible();
    expect($(l10n.entryHeading), findsNothing);
    expect($(l10n.codeTitle), findsNothing);
    expect($(l10n.signUpTitle), findsNothing);
  });
}
