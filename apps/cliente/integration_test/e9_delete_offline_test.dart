// Spec 003, E9 (US-019, scenario 6): without internet on the final sheet,
// "Não deu para excluir a sua conta. Nada foi apagado." and everything stays
// in the database.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import 'support/app.dart';
import 'support/bridge.dart';
import 'support/entry.dart';
import 'support/privacy.dart';

void main() {
  patrolTest(
    'E9: deleting without internet deletes nothing',
    config: e2eConfig,
    ($) async {
      final person = TestPerson(email: newEmail());

      await startApp($);
      final sentAt = await createAccount($, person);
      await openPrivacy($);
      await waitForNextCode(sentAt);
      final code = await openFinalDeleteSheet($, person.email);

      await goOffline($);
      try {
        await $(HCodeField).enterText(code);
        await $(l10n.deleteConfirmAction).tap();
        await $(alertPart(l10n.deleteAccountFailedLead)).waitUntilVisible();
        await $(alertPart(l10n.deleteAccountFailedMessage)).waitUntilVisible();
        // The sheet stays open, with the code, to try again.
        expect(codeFieldText($), code);
      } finally {
        await goOnline($);
      }

      expect(
        await Bridge.rows('''
        select p.full_name, p.phone_e164
        from public.profiles p join auth.users u on u.id = p.id
        where u.email = ${sqlText(person.email)}
      '''),
        [
          {'full_name': person.name, 'phone_e164': '+55${person.phone}'},
        ],
      );
    },
  );
}
