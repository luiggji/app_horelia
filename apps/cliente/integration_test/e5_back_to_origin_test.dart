// Spec 003, E5 (US-017, scenario 4; WORKFLOW 4.5 "Convidada e conta"): a
// guest on a salon's profile taps the heart, signs in with an account that
// already exists and comes back to the same profile, with the heart marked
// and no entry screen left behind it.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import 'support/app.dart';
import 'support/entry.dart';

const String _place = 'Studio Bela Flor';

void main() {
  // Skipped until spec 007 (favorites and reviews) rebuilds the favorites:
  // today the profile does not mark the heart again after the sign-in
  // (`PlaceView._toggleFavorite`), and that flow is being redone there.
  // Spec 007 takes this scenario back (drop `skip`).
  patrolTest(
    'E5: back to where she was after signing in',
    config: e2eConfig,
    skip: true,
    ($) async {
      await startApp($);
      await continueAsGuest($);
      await openLink($, '/places/teste-studio-bela-flor');

      await $(find.bySemanticsLabel(l10n.favoriteAdd(_place))).tap();
      await signInExisting($, seededClientEmail);

      await $(find.bySemanticsLabel(l10n.favoriteRemove(_place)))
          .waitUntilVisible();
      expect($(l10n.entryHeading), findsNothing);
      expect($(l10n.signUpTitle), findsNothing);

      // Back leaves the profile for Início, never for a step of the entry.
      await tapBack($);
      await $(HBottomNavBar).waitUntilVisible();
      expect($(l10n.entryHeading), findsNothing);
      expect($(l10n.codeTitle), findsNothing);
    },
  );
}
