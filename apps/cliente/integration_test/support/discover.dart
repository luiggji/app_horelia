import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import 'app.dart';
import 'bridge.dart';

// The example sheet of spec 004 (tools/catalog_import/test/fixtures/
// demonstracao.xlsx), imported by the bridge (POST /catalog/sample). The
// seed has salons with the same names (Studio Bela Flor and Espaço Dália in
// the search, Ateliê Íris out of it), so the ones of the sheet are told
// apart by what only the sheet has: Ateliê Íris in the search, and the
// phrases of the salons.

/// Ateliê Íris of the sheet: the only one in the search (the one of the seed
/// is not listed).
const String sheetIris = 'Ateliê Íris';

/// The phrase of Ateliê Íris in the sheet (the seed has none).
const String sheetIrisPhrase = 'Olhar de quem se cuida';

/// Espaço Dália goes to the client ("Atende a domicílio").
const String sheetDalia = 'Espaço Dália';

/// Studio Bela Flor does not.
const String sheetBelaFlor = 'Studio Bela Flor';

/// The city of the launch, the reference without the location (Q10a).
const String launchCity = 'Santo Antônio da Platina';

/// Near the salons of the sheet, in the center of Santo Antônio da Platina.
const double nearLatitude = -23.2925;
const double nearLongitude = -50.0800;

/// The example sheet in the local stack, approved and in the search. The
/// first call of a run imports it with the import tool (a minute or two).
Future<void> ensureExampleSheet() => Bridge.catalogSample();

/// A distance on a card of the results ("450 m", "1,2 km").
final Finder distanceOnCard = find.textContaining(
  RegExp(r'\d(,\d+)? (m|km)\b'),
);

/// The location screen of a new account (CLI-06): "Ativar localização" and
/// the answer to the phone, then the offer of notifications skipped, when
/// it shows, up to Início (as `skipPermissions`).
Future<void> answerLocation(
  PatrolIntegrationTester $, {
  required bool allow,
}) async {
  await $(l10n.locationTitle).waitUntilVisible();
  await $(l10n.locationAllow).tap();
  if (await $.platform.mobile.isPermissionDialogVisible(
    timeout: const Duration(seconds: 10),
  )) {
    if (allow) {
      await $.platform.mobile.grantPermissionWhenInUse();
    } else {
      await $.platform.mobile.denyPermission();
    }
  } else if (allow) {
    throw TestFailure('The phone did not ask for the location');
  }
  final offer = find.text(l10n.notificationsTitle);
  final home = find.byType(HBottomNavBar);
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (!isShown(offer) && !isShown(home)) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure(
        'Neither the offer of notifications nor Início; on screen: '
        '${screenTexts()}',
      );
    }
    await $.pump(const Duration(milliseconds: 200));
  }
  if (isShown(offer)) await $(l10n.notNow).tap();
}

/// Descobrir, with the first search done.
Future<void> openDiscover(PatrolIntegrationTester $) async {
  await openTab($, l10n.tabDiscover);
  await waitFor($, find.text(launchCity));
}

/// Searches [query] from the field of Descobrir, as she types it and taps
/// the search key of the keyboard.
Future<void> searchFor(PatrolIntegrationTester $, String query) async {
  await $(HSearchField).tap();
  await $(TextField).waitUntilVisible();
  await $(TextField).enterText(query);
  await $.tester.testTextInput.receiveAction(TextInputAction.search);
  // Back on Descobrir, with the words in the field.
  await $(HBottomNavBar).waitUntilVisible();
  await waitFor($, find.text(query));
}

/// The chip of a quick filter of Descobrir, such as "Mais perto".
HChip quickChip(PatrolIntegrationTester $, String label) =>
    $.tester.widget<HChip>(find.widgetWithText(HChip, label).first);

/// The card of a place on the results.
Finder resultCard(String name) => find.text(name);
