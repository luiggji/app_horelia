// Spec 003, E7 (US-014, scenario 6; WORKFLOW 4.5 "Trocar uma escolha
// anterior"): "Trocar e-mail" goes back with the address to correct it; after
// the 60 s, "Enviar um código novo" sends another code, the one before is
// refused and the new one goes in.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'support/app.dart';
import 'support/entry.dart';

void main() {
  patrolTest(
    'E7: change the address and ask for a new code',
    config: e2eConfig,
    ($) async {
      final typo = newEmail();
      final person = TestPerson(email: newEmail());

      await startApp($);
      await expectEntryScreen($);
      await requestCode($, typo);

      // "Trocar e-mail": back to the address, kept for the correction.
      await $(l10n.codeChangeEmail).tap();
      await $(l10n.emailTitle).waitUntilVisible();
      expect(fieldText($, l10n.emailLabel), typo);
      await $(textField(l10n.emailLabel)).enterText(person.email);
      final first = await codeSentBy(person.email, () async {
        await $(l10n.signInSendCode).tap();
        await $(l10n.codeTitle).waitUntilVisible();
      });

      // The link to a new code comes after the 60 s of the countdown.
      await $(l10n.codeResend)
          .waitUntilVisible(timeout: const Duration(seconds: 75));
      final second = await codeSentBy(
        person.email,
        () => $(l10n.codeResend).tap(),
      );
      expect(second, isNot(first));

      await enterCode($, first);
      await $(l10n.codeError).waitUntilVisible();

      await enterCode($, second);
      await fillSignUp($, person);
      await skipPermissions($);
      await expectAccountHome($, person);
    },
  );
}
