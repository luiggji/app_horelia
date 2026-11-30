// Spec 003, E11 (US-020, FR-037): Privacidade → "Baixar uma cópia" → the
// notice of the 15 days; asking again answers with the same request, with no
// second one in the database.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'support/app.dart';
import 'support/bridge.dart';
import 'support/entry.dart';
import 'support/privacy.dart';

void main() {
  patrolTest('E11: asking for a copy of the data', config: e2eConfig, (
    $,
  ) async {
    final person = TestPerson(email: newEmail());

    await startApp($);
    await createAccount($, person);
    await openPrivacy($);

    await $(l10n.privacyExportTitle).scrollTo();
    await $(l10n.privacyExportTitle).tap();
    await waitFor($, find.text(l10n.dataCopyRequested));

    // The toast goes away before the second tap.
    await $.pump(const Duration(seconds: 6));
    await $(l10n.privacyExportTitle).tap();
    await waitFor($, find.text(l10n.dataCopyRequested));

    expect(
      await Bridge.value('''
        select count(*) from private.data_copy_requests r
        join auth.users u on u.id = r.profile_id
        where u.email = ${sqlText(person.email)}
      '''),
      1,
    );
  });
}
