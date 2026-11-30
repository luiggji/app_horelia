// Spec 003, E3 (FR-019): leaving the sign-up of a new account goes back to
// the entry screen with no session, and reopening the app shows the entry
// screen again, not the sign-up.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/app.dart';
import 'support/entry.dart';

void main() {
  patrolTest('E3: leaving the sign-up ends the session', config: e2eConfig, (
    $,
  ) async {
    final email = newEmail();

    await startApp($);
    await expectEntryScreen($);
    final code = await requestCode($, email);
    await enterCode($, code);
    await $(l10n.signUpTitle).waitUntilVisible();

    await tapBack($);
    await expectEntryScreen($);
    expect(Supabase.instance.client.auth.currentSession, isNull);

    await restartApp($);
    await expectEntryScreen($);
    expect($(l10n.signUpTitle), findsNothing);
    expect(Supabase.instance.client.auth.currentSession, isNull);
  });
}
