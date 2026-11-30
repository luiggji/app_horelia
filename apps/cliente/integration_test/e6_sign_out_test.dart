// Spec 003, E6 (US-018, FR-027): "Sair da conta" goes to the entry screen,
// nothing of the account stays on screen, and the "Último acesso" mark
// remembers how she came in.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/app.dart';
import 'support/entry.dart';

void main() {
  patrolTest('E6: signing out', config: e2eConfig, ($) async {
    final person = TestPerson(email: newEmail());

    await startApp($);
    await createAccount($, person);

    await openTab($, l10n.tabProfile);
    await $(l10n.profileSignOut).scrollTo();
    await $(l10n.profileSignOut).tap();

    await expectEntryScreen($);
    await $(l10n.signInLastUsed).waitUntilVisible();
    expect($(person.name), findsNothing);
    expect(Supabase.instance.client.auth.currentSession, isNull);

    // Reopened, still signed out, and the mark is still there.
    await restartApp($);
    await expectEntryScreen($);
    await $(l10n.signInLastUsed).waitUntilVisible();

    // As a guest, the profile is the guest's.
    await continueAsGuest($);
    await openTab($, l10n.tabProfile);
    await $(l10n.profileGuestTitle).waitUntilVisible();
    expect($(person.name), findsNothing);
  });
}
