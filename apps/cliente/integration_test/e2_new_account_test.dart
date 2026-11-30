// Spec 003, E2 (US-014, US-015): a new account by the e-mail code. The
// address goes in with capitals and spaces; a wrong code shows the error and
// keeps the digits; the right one opens the sign-up, then the permissions,
// then Início with her first name.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'support/app.dart';
import 'support/bridge.dart';
import 'support/entry.dart';

void main() {
  patrolTest('E2: a new account by the e-mail code', config: e2eConfig, (
    $,
  ) async {
    final person = TestPerson(email: newEmail());

    await startApp($);
    await expectEntryScreen($);
    final code = await requestCode(
      $,
      person.email,
      typed: '  ${person.email.toUpperCase()} ',
    );

    final wrong = wrongCode(code);
    await enterCode($, wrong);
    await $(l10n.codeError).waitUntilVisible();
    expect(codeFieldText($), wrong, reason: 'the digits stay after the error');

    await enterCode($, code);
    await fillSignUp($, person);
    await skipPermissions($);
    await expectAccountHome($, person);

    final saved = await Bridge.rows('''
      select p.full_name, p.phone_e164
      from public.profiles p join auth.users u on u.id = p.id
      where u.email = ${sqlText(person.email)}
    ''');
    expect(saved, [
      {'full_name': person.name, 'phone_e164': '+55${person.phone}'},
    ]);
  });
}
