// Spec 003, E8 (US-019, scenarios 1 to 4 and 8): Privacidade → Excluir →
// the box → the final sheet → a wrong code → the right code → the entry
// screen. In the database the profile is anonymous and the account is gone
// from auth.users; signing in again with the same address starts an empty
// sign-up.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import 'support/app.dart';
import 'support/bridge.dart';
import 'support/entry.dart';
import 'support/privacy.dart';

void main() {
  patrolTest('E8: deleting the account', config: e2eConfig, ($) async {
    final person = TestPerson(email: newEmail());

    await startApp($);
    final sentAt = await createAccount($, person);
    final id = await Bridge.value(
      'select id from auth.users where email = ${sqlText(person.email)}',
    );

    await openPrivacy($);
    await waitForNextCode(sentAt);
    final code = await openFinalDeleteSheet($, person.email);

    await $(HCodeField).enterText(wrongCode(code));
    await $(l10n.deleteConfirmAction).tap();
    await $(l10n.codeError).waitUntilVisible();

    await $(HCodeField).enterText(code);
    await $(l10n.deleteConfirmAction).tap();
    await expectEntryScreen($);

    expect(
      await Bridge.value(
        'select count(*) from auth.users '
        'where email = ${sqlText(person.email)}',
      ),
      0,
    );
    expect(
      await Bridge.rows(
        'select full_name, phone_e164 from public.profiles '
        "where id = ${sqlText('$id')}",
      ),
      [
        {'full_name': null, 'phone_e164': null},
      ],
      reason: 'the profile stays, without anything personal',
    );

    // The same address again: a new account, with an empty sign-up.
    final again = await requestCode($, person.email);
    await enterCode($, again);
    await $(l10n.signUpTitle).waitUntilVisible();
    expect(fieldText($, l10n.nameLabel), isEmpty);
    expect(fieldText($, l10n.phoneLabel), isEmpty);
  });
}
