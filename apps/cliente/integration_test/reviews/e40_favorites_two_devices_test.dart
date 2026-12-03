// Spec 007, E40 (US-070; FR-001 to FR-005; SC-002; quickstart.md, section
// 5): the favorites are of the account, not of the phone. She favorites one
// place on Descobrir and another on its profile; the app closed and opened
// again keeps both; with the data of the app wiped (a phone where it was
// just installed) and the same account again, Favoritos counts both and the
// hearts are full on Início, Descobrir and the profile. Taking one out on
// Favoritos offers "Desfazer", which brings it back.
//
// With the real catalog on, the app still shows the three places of the
// demonstration (T090), with the same names as the three test salons of the
// seed, and one of them (Espaço Dália) saved from the start. So on
// Descobrir she saves the real Espaço Dália, the only one with an empty
// heart; Bela Flor is saved on its own profile (by its slug) and its full
// heart is only the real one; and Favoritos counts the saved places of the
// demonstration too.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:patrol/patrol.dart';

import '../support/agenda.dart';
import '../support/app.dart';
import '../support/entry.dart';
import '../support/reviews.dart';

void main() {
  patrolTest('E40: favorites on two phones', config: e2eConfig, ($) async {
    final person = TestPerson(email: newEmail(), name: 'Bianca Favorita');

    await startApp($);
    final sentAt = await createAccount($, person);

    // Descobrir: the heart of Espaço Dália on its card.
    await openTab($, l10n.tabDiscover);
    await $(heartToAdd(daliaName)).scrollTo();
    await $(heartToAdd(daliaName)).tap();
    await _expectFullHearts($, daliaName);

    // The profile of Studio Bela Flor: its heart.
    await openLink($, '/places/$salonSlug');
    await $(heartToAdd(salonName)).tap();
    await $(heartToRemove(salonName)).waitUntilVisible();
    await tapBack($);

    // The heart turns at the tap; the account has it a moment later.
    final profileId = await profileIdOf(person.email);
    final favorites =
        'select count(*) from public.favorites '
        "where profile_id = '$profileId'";
    await waitForValue(favorites, 2, reason: 'both saved in the account');

    // Closed and opened again.
    await restartApp($);
    await expectAccountHome($, person);
    await _expectBothOnFavorites($);

    // Another phone: nothing of the app on this one, the same account.
    await wipeAppData($);
    await waitForNextCode(sentAt);
    await signInExisting($, person.email);
    await finishSignIn($, person);

    await _expectBothOnFavorites($);
    for (final tab in [l10n.tabHome, l10n.tabDiscover]) {
      await openTab($, tab);
      await $(heartToRemove(salonName)).scrollTo();
      await _expectFullHearts($, daliaName);
    }
    await openLink($, '/places/$salonSlug');
    await $(heartToRemove(salonName)).waitUntilVisible();
    await tapBack($);

    // Taken out on Favoritos, "Desfazer" brings it back.
    await openTab($, l10n.tabFavorites);
    await $(heartToRemove(salonName)).tap();
    await waitFor($, find.text(l10n.favoritesCount(_demoSaved + 1)));
    await $(l10n.undo).waitUntilVisible();
    await $(l10n.undo).tap();
    await waitFor($, find.text(l10n.favoritesCount(_demoSaved + 2)));
    await $(heartToRemove(salonName)).waitUntilVisible();
    await waitForValue(favorites, 2, reason: 'back in the account');
  });
}

const String daliaName = 'Espaço Dália';

/// The places of the demonstration saved from the start.
final int _demoSaved = DemoPlaces.all.where((place) => place.favorite).length;

/// No card of [place] with an empty heart: the real one and its twin of the
/// demonstration are both full.
Future<void> _expectFullHearts(PatrolIntegrationTester $, String place) async {
  await $(heartToRemove(place)).scrollTo();
  await waitForGone($, heartToAdd(place));
}

/// Favoritos with both places, counted with those of the demonstration.
Future<void> _expectBothOnFavorites(PatrolIntegrationTester $) async {
  await openTab($, l10n.tabFavorites);
  await waitFor($, find.text(l10n.favoritesCount(_demoSaved + 2)));
  await $(heartToRemove(salonName)).waitUntilVisible();
  expect(
    heartToRemove(daliaName),
    findsNWidgets(2),
    reason: 'the real Espaço Dália and its twin of the demonstration',
  );
}
