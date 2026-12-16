// Spec 010, E75 (US7, FR-030, SC-010): the code by e-mail goes through the
// entry check. With the test key of Turnstile that always passes, she signs
// in as before, without seeing anything of the check; with the one that
// always fails, the screen says "Não conseguimos confirmar agora. Tente de
// novo em instantes." and no code is asked for (no e-mail reaches
// Mailpit).
//
// Runs for real only with the CAPTCHA of the local Auth on, with the test
// secret key that always passes, and `turnstile.html` served at
// `TURNSTILE_PAGE_URL` of `config/e2e.json` (T112). The phone must reach
// challenges.cloudflare.com.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'support/app.dart';
import 'support/bridge.dart';
import 'support/entry.dart';
import 'support/entry_check.dart';

void main() {
  patrolTest(
    'E75: the always-passing key signs in; the failing one asks no code',
    config: e2eConfig,
    ($) async {
      final person = TestPerson(email: newEmail());

      // The key that always fails: the message, and no code (SC-010).
      await startApp($);
      await useTurnstileKey(TurnstileTestKeys.alwaysFails);
      await expectEntryScreen($);
      final before = await Bridge.mailCount(person.email);
      await $(l10n.signInEmail).tap();
      await $(textField(l10n.emailLabel)).enterText(person.email);
      await $(l10n.signInSendCode).tap();
      await waitFor(
        $,
        find.text(l10n.entryCheckFailed),
        timeout: const Duration(seconds: 75),
      );
      expect(isShown(find.text(l10n.codeTitle)), isFalse);
      // Time for an e-mail that should not exist to land.
      await $.pump(const Duration(seconds: 3));
      expect(await Bridge.mailCount(person.email), before);

      // The key that always passes: the code, as before the check existed.
      await useTurnstileKey(TurnstileTestKeys.alwaysPasses);
      await tapBack($);
      await expectEntryScreen($);
      final String code;
      try {
        code = await requestCode($, person.email);
      } on Object catch (error) {
        // Where it stopped: the sheet of the check, its message or the
        // e-mail screen (the page and the Auth print theirs in run.sh).
        throw TestFailure('$error; on screen: ${screenTexts()}');
      }
      await enterCode($, code);
      await fillSignUp($, person);
      await skipPermissions($);
      await expectAccountHome($, person);
    },
  );
}
