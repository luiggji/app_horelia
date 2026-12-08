// Spec 010, E73 (US-107; FR-040, ADR-0040), in Chrome with `flutter drive`,
// against the local stack only. Built with `--dart-define=NEGOCIOS_BUILD=7`
// (tools/e2e/run.sh does it for this scenario only): a development build
// (0) never compares.
//
//   1. The owner of Salão Jasmim types a street in the details of the salon
//      and does not save. The site publishes a newer build: here the page
//      answers `version.json` with build 8 (the dev server of `flutter
//      drive` has no publishing), and the tab comes back to the front.
//   2. The banner of the new version shows; nothing reloads by itself and
//      what she typed stays.
//   3. "Atualizar" reloads the page on the same screen. The test page
//      reloads with it: this same file runs again, finds its mark in the
//      sessionStorage and checks the second half: the reload aimed at the
//      same address, and the street she typed comes back in the form
//      (the test binding starts on its own first route, so the scenario
//      opens that address itself). It then asks the binding for
//      the result itself, as `flutter drive` asked the page that is gone.
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/access/panel_watch.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:integration_test/integration_test.dart';
import 'package:web/web.dart' as web;

import 'support/access.dart';
import 'support/salon.dart';

const String _phase = 'e2e.e73';

/// Makes the page answer `version.json` with [build], as a site that has
/// just published it.
void _publish(int build) => globalContext.callMethod<JSAny?>(
  'eval'.toJS,
  '''
  (function () {
    const original = window.fetch.bind(window);
    window.fetch = function (input, init) {
      const url = typeof input === 'string' ? input : (input && input.url) || '';
      if (/version\\.json(\\?|\$)/.test(url)) {
        return Promise.resolve(new Response(
          JSON.stringify({app_name: 'horelia_negocios', build_number: '$build'}),
          {status: 200, headers: {'content-type': 'application/json'}}));
      }
      return original(input, init);
    };
  })();
  '''
      .toJS,
);

/// The street field of the details of the salon.
Finder _street() => input(l10n.registrationStreet);

String _streetText(WidgetTester tester) =>
    tester.widget<TextField>(_street().first).controller?.text ?? '';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final saved = web.window.sessionStorage.getItem(_phase);

  if (saved != null) {
    testWidgets(
      'E73: after "Atualizar", the same screen with what she typed',
      timeout: const Timeout(Duration(minutes: 5)),
      (tester) async {
        // `flutter drive` asked the page before the reload for the result;
        // this page answers it once the test is over.
        globalContext.callMethod<JSAny?>(
          r'$flutterDriver'.toJS,
          jsonEncode({'command': 'request_data'}).toJS,
        );
        final mark = jsonDecode(saved) as Map<String, Object?>;
        web.window.sessionStorage.removeItem(_phase);
        // "Atualizar" reloaded on the screen she was on.
        expect(web.window.location.hash, '#${mark['location']}');
        tester.testTextInput.register();
        addTearDown(tester.testTextInput.unregister);
        await bootstrap(AppFlavor.dev);
        // The test binding starts the router on its own first route, not on
        // the address of the browser (the published panel opens on it):
        // the scenario opens it, and the form puts back what she typed.
        await waitFor(tester, accountButton());
        // The first screen may still move once (see enter in access.dart).
        await idle(tester, const Duration(seconds: 3));
        go(tester, mark['location']! as String);
        await waitFor(tester, _street(), timeout: const Duration(minutes: 1));
        await waitFor(
          tester,
          find.byWidgetPredicate(
            (widget) =>
                widget is TextField &&
                widget.controller?.text == mark['street'],
          ),
        );
      },
    );
    return;
  }

  testWidgets(
    'E73: the new version waits for the tap and keeps what she typed',
    timeout: const Timeout(Duration(minutes: 10)),
    (tester) async {
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      await bootstrap(AppFlavor.dev);
      final build = getIt<NegociosConfig>().build;
      expect(
        build,
        greaterThan(0),
        reason: 'E73 runs with --dart-define=NEGOCIOS_BUILD=7 (run.sh)',
      );
      await enter(tester, jasmimOwnerEmail);

      // 1. The details of the salon, with a street not saved.
      const location = '/e/$jasmim/registration';
      go(tester, location);
      await waitFor(
        tester,
        find.byWidgetPredicate(
          (widget) =>
              (widget is HTextField &&
                  widget.label == l10n.registrationStreet) ||
              (widget is Text && widget.data == l10n.termsAccept),
        ),
      );
      if (find.text(l10n.termsAccept).evaluate().isNotEmpty) {
        await acceptTerms(tester, salon: 'Salão Jasmim');
        go(tester, location);
      }
      await waitFor(tester, _street());
      final street = 'Rua E73 ${runMark()}';
      await type(tester, _street(), street);

      _publish(build + 1);
      // Through `inactive`, as the browser does, and no frame in between: a
      // hidden app draws none, and a pump would wait.
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);

      // 2. The banner, and nothing else.
      await waitFor(tester, find.text(l10n.bannerVersionAction));
      await idle(tester, const Duration(seconds: 8));
      expect(getIt<VersionWatch>().state.updating, isFalse);
      expect(_streetText(tester), street);
      expect(find.text(l10n.bannerVersionAction), findsOneWidget);
      expect(getIt<VersionWatch>().state.newVersion, isTrue);

      // 3. The tap: the page reloads, and the second half runs.
      web.window.sessionStorage.setItem(
        _phase,
        jsonEncode({'location': location, 'street': street}),
      );
      await tap(tester, find.text(l10n.bannerVersionAction));
      // The page goes away here; this test never ends on its own.
      await Completer<void>().future;
    },
  );
}
