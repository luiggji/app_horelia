// Spec 004, E27 (US-026, T078; scenario 9 of US-026, Q10a, FR-045): with
// the example sheet imported in the local stack, a new account denies the
// location. On Descobrir the search takes the city of the launch, Santo
// Antônio da Platina, as the reference; the cards show no distance; "Mais
// perto" and the distances of the filters are off, with the invitation to
// allow the location; the search, the other filters and the places work the
// same. E26 is the same with the location allowed. She says "Agora não" on
// the screen of the app; the dialog of Android stays for the proof on the
// phone.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import '../support/app.dart';
import '../support/discover.dart';
import '../support/entry.dart';

void main() {
  patrolTest('E27: Descobrir without the location', config: e2eConfig, (
    $,
  ) async {
    final person = TestPerson(email: newEmail(), name: 'Rita Sem Mapa');
    await ensureExampleSheet();

    await startApp($);
    await expectEntryScreen($);
    final code = await requestCode($, person.email);
    await enterCode($, code);
    await fillSignUp($, person);
    await answerLocation($, allow: false);
    await expectAccountHome($, person);

    // The city of the launch as the reference, no distance, "Mais perto"
    // off.
    await openDiscover($);
    await waitFor($, resultCard(sheetIris));
    expect($(launchCity), findsWidgets);
    expect($(distanceOnCard), findsNothing);
    expect(quickChip($, l10n.quickNearest).onPressed, isNull);

    // The filters: the distances off, with the invitation to allow the
    // location; the rest works.
    await $(find.bySemanticsLabel(l10n.filtersLabel)).tap();
    await $(l10n.filtersLocationOff).waitUntilVisible();
    final oneKm = $.tester.widget<HChip>(
      find.widgetWithText(HChip, l10n.distanceInKm('1')),
    );
    expect(oneKm.onPressed, isNull);
    await $(l10n.filterHomeService).tap();
    await $(find.textContaining(RegExp(r'^Ver \d+ luga'))).tap();
    await waitFor($, resultCard(sheetDalia));
    expect($(resultCard(sheetIris)), findsNothing);
    expect($(distanceOnCard), findsNothing);

    // The search without accents, and a place of the sheet.
    await $(find.bySemanticsLabel(l10n.filtersActive(1))).tap();
    await $(l10n.filterHomeService).waitUntilVisible();
    await $(l10n.filterHomeService).tap();
    await $(find.textContaining(RegExp(r'^Ver \d+ luga'))).tap();
    await searchFor($, 'atelie iris');
    await waitFor($, resultCard(sheetIris));
    expect($(launchCity), findsWidgets);
    expect($(distanceOnCard), findsNothing);
    await $(resultCard(sheetIris)).tap();
    await $(sheetIrisPhrase).waitUntilVisible();
    await tapBack($);
    await waitFor($, resultCard(sheetIris));
  });
}
