// Spec 004, E26 (US-026, T078; contracts/app.md, "Testes do app"): with the
// example sheet imported in the local stack and the phone in Santo Antônio
// da Platina, a new account allows the location and, on Descobrir, the
// cards show how far each place is and "Mais perto" can be used; she
// searches without accents, filters by "Atende a domicílio" and opens a
// place of the sheet. E27 is the same with the location denied (Q10a).
// The location is granted to the app before "Ativar localização" (the
// bridge, `pm grant`); the dialog of Android stays for the proof on the
// phone.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../support/app.dart';
import '../support/bridge.dart';
import '../support/discover.dart';
import '../support/entry.dart';

void main() {
  patrolTest('E26: Descobrir with the location', config: e2eConfig, ($) async {
    final person = TestPerson(email: newEmail(), name: 'Clara Localizada');
    await ensureExampleSheet();
    await $.platform.mobile.setMockLocation(nearLatitude, nearLongitude);
    addTearDown($.platform.mobile.stopMockLocation);
    // The app asks the approximate location (the fused provider), which the
    // mock of Patrol (GPS) may not reach: the emulator itself there too.
    await Bridge.geoFix(nearLatitude, nearLongitude);

    await startApp($);
    await expectEntryScreen($);
    final code = await requestCode($, person.email);
    await enterCode($, code);
    await fillSignUp($, person);
    await answerLocation($, allow: true);
    await expectAccountHome($, person);

    // With the location: the distance on the cards and "Mais perto" on.
    await openDiscover($);
    await waitFor($, distanceOnCard);
    expect(quickChip($, l10n.quickNearest).onPressed, isNotNull);

    // Without accents, the place of the sheet, closest first.
    await searchFor($, 'atelie iris');
    await waitFor($, resultCard(sheetIris));
    await $(l10n.quickNearest).tap();
    await waitFor($, resultCard(sheetIris));
    expect(quickChip($, l10n.quickNearest).selected, isTrue);
    expect($(distanceOnCard), findsWidgets);

    // Open it: the profile of the sheet, with its phrase.
    await $(resultCard(sheetIris)).tap();
    await $(sheetIrisPhrase).waitUntilVisible();
    await tapBack($);
    await waitFor($, resultCard(sheetIris));

    // A misspelled service and "Atende a domicílio": only who goes to the
    // client stays.
    await searchFor($, 'manicuri');
    await waitFor($, resultCard(sheetBelaFlor));
    await $(find.bySemanticsLabel(l10n.filtersLabel)).tap();
    await $(l10n.filterHomeService).waitUntilVisible();
    await $(l10n.filterHomeService).tap();
    await $(find.textContaining(RegExp(r'^Ver \d+ luga'))).tap();
    await waitFor($, resultCard(sheetDalia));
    expect($(resultCard(sheetBelaFlor)), findsNothing);
    expect($(find.bySemanticsLabel(l10n.filtersActive(1))), findsOneWidget);

    await $(resultCard(sheetDalia)).tap();
    await $(sheetDalia).waitUntilVisible();
    await tapBack($);
    await waitFor($, resultCard(sheetDalia));
  });
}
