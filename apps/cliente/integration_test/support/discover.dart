import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/discover/ui/views/filters_view.dart';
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

/// The location screen of a new account (CLI-06), answered without the
/// dialog of Android, which stays for the proof on the phone: allowed, the
/// location is granted to the app first (`pm grant`, through the bridge), so
/// "Ativar localização" finds it allowed and asks nothing; not allowed,
/// "Agora não" of the screen, the path of the app without the location
/// (Q10a). Then the offer of notifications skipped, when it shows, up to
/// Início (as `skipPermissions`).
///
/// Why not the dialog: on the emulator of e2e.yml (03/12/2026) the app asks
/// and Android opens it (GrantPermissionsActivity of
/// `com.google.android.permissioncontroller` on top), but Patrol never finds
/// its buttons: it looks for the ids of `com.android.permissioncontroller`.
Future<void> answerLocation(
  PatrolIntegrationTester $, {
  required bool allow,
}) async {
  await $(l10n.locationTitle).waitUntilVisible();
  if (allow) {
    await Bridge.setLocationGrant(granted: true);
    await keyboardClosed($);
    await $(l10n.locationAllow).tap();
  } else {
    await $(l10n.notNow).tap();
  }
  final offer = find.text(l10n.notificationsTitle);
  final home = find.byType(HBottomNavBar);
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (!isShown(offer) && !isShown(home)) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure(
        'Neither the offer of notifications nor Início; on screen: '
        '${screenTexts()}; ${await Bridge.androidScreen()}; '
        'logcat of the location:\n${await Bridge.locationLog()}',
      );
    }
    await $.pump(const Duration(milliseconds: 200));
  }
  if (isShown(offer)) await $(l10n.notNow).tap();
}

/// Waits up to 5 s for the keyboard to be closed for half a second.
Future<void> keyboardClosed(PatrolIntegrationTester $) async {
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

/// Searches [query] from the field of Descobrir: the search screen, the
/// words, and the search of the keyboard. The key of the keyboard is the
/// field's own `onSubmitted` (the function the keyboard calls): on the
/// emulator the test keyboard is not the one the app listens to, so
/// `receiveAction` never reached it (third run, 03/12/2026).
Future<void> searchFor(PatrolIntegrationTester $, String query) async {
  await $(HSearchField).tap();
  await $(TextField).waitUntilVisible();
  await $(TextField).enterText(query);
  final field = find.byWidgetPredicate(
    (widget) => widget is HSearchField && widget.onSubmitted != null,
  );
  $.tester.widget<HSearchField>(field.last).onSubmitted!(query);
  // Back on Descobrir, with the words in the field.
  await $(HBottomNavBar).waitUntilVisible();
  await waitFor($, find.text(query));
}

/// The list of results of Descobrir (the quick filters above it scroll
/// sideways).
final Finder _resultsList = find.byWidgetPredicate(
  (widget) =>
      widget is Scrollable && widget.axisDirection == AxisDirection.down,
);

/// The card of [name] on the results, scrolled into view: the list builds
/// only the cards near the screen, so a place further down is not there
/// until the list gets to it. From the top again while the results load.
Future<void> showResult(
  PatrolIntegrationTester $,
  String name, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (true) {
    try {
      await $(resultCard(name)).scrollTo(view: _resultsList.first);
      return;
    } on Object {
      if (DateTime.now().isAfter(deadline)) {
        throw TestFailure(
          'No card of $name on the results; on screen: ${screenTexts()}',
        );
      }
      if (isShown(_resultsList)) {
        await $.tester.fling(_resultsList.first, const Offset(0, 3000), 5000);
      }
      await $.pump(const Duration(milliseconds: 500));
    }
  }
}

/// The profile of a place opened, with [text] (its name or phrase) on the
/// cover. The cover's texts are under an IgnorePointer (the photos take the
/// swipes), so they are never "hit-testable": the tabs of the profile say it
/// opened, and [text] only has to be there.
Future<void> expectPlaceProfile(PatrolIntegrationTester $, String text) async {
  await $(l10n.placeTabServices).waitUntilVisible();
  await $(text).waitUntilExists();
}

/// Taps the option [label] of the filters, scrolled into view inside the
/// sheet (not the results under it).
Future<void> tapFilter(PatrolIntegrationTester $, String label) async {
  final sheet = find.descendant(
    of: find.byType(FiltersView),
    matching: find.byType(Scrollable),
  );
  if (isShown(sheet)) await $(label).scrollTo(view: sheet.first);
  await $(label).tap();
}

/// The chip of a quick filter of Descobrir, such as "Mais perto".
HChip quickChip(PatrolIntegrationTester $, String label) =>
    $.tester.widget<HChip>(find.widgetWithText(HChip, label).first);

/// The card of a place on the results.
Finder resultCard(String name) => find.text(name);
