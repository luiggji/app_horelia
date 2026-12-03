// Spec 003, E5 (US-017, scenario 4; WORKFLOW 4.5 "Convidada e conta"): a
// guest on a salon's profile taps the heart, signs in with an account that
// already exists and comes back to the same profile, with the heart marked
// and no entry screen left behind it.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import 'support/app.dart';
import 'support/bridge.dart';
import 'support/entry.dart';

const String _place = 'Studio Bela Flor';

void main() {
  // Back since spec 007 rebuilt the favorites (E41 is the same with a new
  // account).
  patrolTest('E5: back to where she was after signing in', config: e2eConfig, (
    $,
  ) async {
    // The account of the seed is shared by the runs on the same stack:
    // the place starts out of her favorites.
    await Bridge.sql('''
        delete from public.favorites f
        using auth.users u
        where u.id = f.profile_id and u.email = ${sqlText(seededClientEmail)}
          and f.establishment_id = '5eed0000-0000-4000-8000-0000000000e1'
      ''');
    await startApp($);
    await continueAsGuest($);
    await openLink($, '/places/teste-studio-bela-flor');

    await $(find.bySemanticsLabel(l10n.favoriteAdd(_place))).tap();
    await signInExisting($, seededClientEmail);

    await $(find.bySemanticsLabel(l10n.favoriteRemove(_place)))
        .waitUntilVisible();
    // The heart turns as soon as the entry closes, while its screens still
    // slide away on top of the profile: they leave the tree when the
    // transition ends. Once gone, nothing of the entry is left behind it.
    await waitForGone($, find.text(l10n.entryHeading));
    await waitForGone($, find.text(l10n.codeTitle));
    expect($(l10n.signUpTitle), findsNothing);
    // Not even under the profile, out of sight (flow rule 16).
    expect(find.text(l10n.entryHeading, skipOffstage: false), findsNothing);
    expect(find.text(l10n.codeTitle, skipOffstage: false), findsNothing);

    // Back leaves the profile for Início, never for a step of the entry.
    await tapBack($);
    await $(HBottomNavBar).waitUntilVisible();
    expect($(l10n.entryHeading), findsNothing);
    expect($(l10n.codeTitle), findsNothing);
  });
}
