// Spec 003, E1 (US-013, FR-001, FR-002): a guest browses without an account,
// reopening keeps her choice, everything that needs an account invites her to
// sign in, and no account is created on the way.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'support/app.dart';
import 'support/bridge.dart';
import 'support/entry.dart';

void main() {
  patrolTest(
    'E1: a guest browses and is invited to sign in',
    config: e2eConfig,
    ($) async {
      final usersBefore = await Bridge.value('select count(*) from auth.users');

      await startApp($);
      await continueAsGuest($);

      // Reopened, the app goes straight to Início.
      await restartApp($);
      await expectGuestHome($);

      // The heart of a place opens the entry screen over it.
      await openLink($, '/places/teste-studio-bela-flor');
      await $(find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')))
          .tap();
      await expectEntryScreen($);
      await tapBack($);
      await $(find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')))
          .waitUntilVisible();
      await tapBack($);

      await openTab($, l10n.tabAppointments);
      await $(l10n.appointmentsGuestTitle).waitUntilVisible();

      await openTab($, l10n.tabFavorites);
      await $(l10n.favoritesGuestTitle).waitUntilVisible();

      // The bell: a guest's Início has "Entrar" in its place, so the
      // notifications open by their link.
      await openTab($, l10n.tabHome);
      await openLink($, '/notifications');
      await $(l10n.notificationsGuestTitle).waitUntilVisible();
      await tapBack($);

      await openTab($, l10n.tabProfile);
      await $(l10n.profileGuestTitle).waitUntilVisible();
      await $(l10n.signInOrCreate).tap();
      await expectEntryScreen($);
      await tapBack($);
      await $(l10n.profileGuestTitle).waitUntilVisible();

      expect(
        await Bridge.value('select count(*) from auth.users'),
        usersBefore,
        reason: 'browsing as a guest creates no account',
      );
    },
  );
}
