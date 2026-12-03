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
///
/// The first run of E26 and E27 on the emulator (02/12/2026) saw no dialog:
/// Patrol looked for 10 s and found none, and the screen stayed. So this
/// waits for the keyboard of the sign-up to close before the tap (the button
/// moves while it closes), taps once more when the first tap started nothing,
/// looks for the dialog with Patrol and, when Patrol does not see it, with
/// adb through the bridge (`/android/permission`), and fails with what the
/// phone shows outside the app (`/android/screen`).
Future<void> answerLocation(
  PatrolIntegrationTester $, {
  required bool allow,
}) async {
  await $(l10n.locationTitle).waitUntilVisible();
  await _keyboardClosed($);
  final title = find.text(l10n.locationTitle);
  final button = find.widgetWithText(HButton, l10n.locationAllow);
  bool asking() =>
      isShown(button) && $.tester.widget<HButton>(button.first).loading;

  await $(button).tap();
  final started = DateTime.now();
  var tappedAgain = false;
  String? answeredBy;
  while (isShown(title)) {
    if (await $.platform.mobile.isPermissionDialogVisible(
      timeout: const Duration(seconds: 2),
    )) {
      if (allow) {
        await $.platform.mobile.grantPermissionWhenInUse();
      } else {
        await $.platform.mobile.denyPermission();
      }
      answeredBy = 'Patrol';
      break;
    }
    final tapped = await Bridge.answerPermission(allow: allow);
    if (tapped != null) {
      answeredBy = 'adb ($tapped)';
      break;
    }
    final waited = DateTime.now().difference(started);
    if (!tappedAgain && !asking() && waited > const Duration(seconds: 5)) {
      debugPrint('e2e: "${l10n.locationAllow}" started nothing; tapping again');
      tappedAgain = true;
      await $(button).tap();
    } else if (waited > const Duration(seconds: 40)) {
      throw TestFailure(
        'The phone did not ask for the location (the button '
        '${asking() ? 'waits for the phone' : 'is idle'}); '
        '${await Bridge.androidScreen()}',
      );
    }
    await $.pump(const Duration(milliseconds: 300));
  }
  if (answeredBy == null) {
    throw TestFailure(
      'The location screen moved on without a dialog of the phone; '
      '${await Bridge.androidScreen()}',
    );
  }
  debugPrint('e2e: location ${allow ? 'allowed' : 'denied'} by $answeredBy');

  final offer = find.text(l10n.notificationsTitle);
  final home = find.byType(HBottomNavBar);
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (!isShown(offer) && !isShown(home)) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure(
        'Neither the offer of notifications nor Início; on screen: '
        '${screenTexts()}; ${await Bridge.androidScreen()}',
      );
    }
    await $.pump(const Duration(milliseconds: 200));
  }
  if (isShown(offer)) await $(l10n.notNow).tap();
}

/// Waits up to 5 s for the keyboard to be closed for half a second.
Future<void> _keyboardClosed(PatrolIntegrationTester $) async {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  var closedSince = DateTime.now();
  while (DateTime.now().isBefore(deadline)) {
    await $.pump(const Duration(milliseconds: 100));
    if (view.viewInsets.bottom > 0) {
      closedSince = DateTime.now();
    } else if (DateTime.now().difference(closedSince) >
        const Duration(milliseconds: 500)) {
      return;
    }
  }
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
