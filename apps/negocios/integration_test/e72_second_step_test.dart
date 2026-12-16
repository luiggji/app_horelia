// Spec 010, E72 (US-104, P2; FR-023 to FR-028, SC-008), in Chrome with
// `flutter drive`, against the local stack only. The switch of the second
// step of the salons (M5, off in the seed) is on only while this runs.
//
//   1. A new manager of Salão Jasmim (fresh each run) signs in with "Este é
//      o computador do salão": the session lives only in this tab (nothing
//      of it in the localStorage) and the database keeps the 8 hours of the
//      salon computer.
//   2. The gate asks her to create the second step: she reads the key off
//      the screen, types the code of the authenticator (computed here),
//      keeps the 10 recovery codes and opens the salon.
//   3. Another tab (window.open, which copies the sessionStorage as
//      "duplicate tab" does) asks for the sign-in; so does a tab opened
//      afresh, as after closing the browser. Each of those tabs runs this
//      same file, sees `?e72tab=` in its address and only reports what it
//      shows through the bridge.
//   4. She signs out and in again, on a normal computer: the gate asks the
//      code of the app; she uses a recovery code instead, it is spent, the
//      reset signs her out everywhere, and once in again, as a manager, she
//      is asked to create the second step again.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:integration_test/integration_test.dart';
import 'package:web/web.dart' as web;

import 'support/access.dart';
import 'support/bridge.dart';
import 'support/salon.dart';
import 'support/totp.dart';

const String _switch = 'salon_second_step';
const String _sessionKey = 'horelia.supabase.session';

/// Any of [texts] on the screen.
Finder _anyText(List<String> texts) => find.byWidgetPredicate(
  (widget) => widget is Text && texts.contains(widget.data),
);

/// The texts she can select on the screen (the key, the codes): plain
/// texts inside a [SelectionArea], as the copy buttons are the controls
/// (spec 010, T114).
List<String> _selectable() => [
  for (final element
      in find
          .descendant(
            of: find.byType(SelectionArea),
            matching: find.byType(Text),
          )
          .evaluate())
    ?(element.widget as Text).data,
];

/// Whether the localStorage holds anything of a session.
bool _sessionInLocalStorage() {
  final store = web.window.localStorage;
  for (var i = 0; i < store.length; i++) {
    final key = store.key(i) ?? '';
    if (key == _sessionKey || key.contains('auth-token')) return true;
  }
  return false;
}

/// A tab opened by the test (step 3): report what it shows and stop.
Future<void> _reportTab(WidgetTester tester, String tab) async {
  // tab_guard.js already ran (it runs before the app): a copied session is
  // gone by now, so the tab says whether it is a copy (it has an opener).
  final copy = web.window.opener != null;
  await bootstrap(AppFlavor.dev);
  final inOrOut = find.byWidgetPredicate(
    (widget) =>
        (widget is Text && widget.data == l10n.signInSubmit) ||
        (widget is PopupMenuButton &&
            (widget.tooltip?.startsWith(
                  l10n.accountMenu('\u0000').split('\u0000').first,
                ) ??
                false)),
  );
  await waitFor(tester, inOrOut);
  await idle(tester, const Duration(seconds: 3));
  await Bridge.signal('e72.$tab', {
    'copy': copy,
    'session_left': web.window.sessionStorage.getItem(_sessionKey) != null,
    'sign_in': find.text(l10n.signInSubmit).evaluate().isNotEmpty,
  });
  // Gives the front back to the scenario: a tab in the back draws no frame,
  // and its pumps would wait.
  web.window.close();
}

/// Opens this page again in another tab with `?e72tab=[tab]` (with
/// [copy], a window.open that keeps the opener, which copies the
/// sessionStorage), and waits for its report.
Future<Map<String, Object?>> _openTab(String tab, {required bool copy}) async {
  final here = Uri.parse(web.window.location.href);
  final url = here.replace(queryParameters: {'e72tab': tab}).toString();
  web.window.open(url, '_blank', copy ? '' : 'noopener');
  // The scenario's tab is in the back now and draws no frame: no pump
  // until the other tab reported and closed itself.
  final report = await Bridge.waitSignal(
    'e72.$tab',
    timeout: const Duration(minutes: 5),
  );
  web.window.focus();
  for (var i = 0; i < 40 && web.document.visibilityState != 'visible'; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  if (web.document.visibilityState != 'visible') {
    throw TestFailure('the tab of the scenario stayed in the back');
  }
  return (report! as Map).cast<String, Object?>();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final tab = Uri.base.queryParameters['e72tab'];

  if (tab != null) {
    testWidgets(
      'E72: a tab opened by the scenario ($tab)',
      timeout: const Timeout(Duration(minutes: 5)),
      (tester) => _reportTab(tester, tab),
    );
    return;
  }

  testWidgets(
    'E72: the second step, a recovery code and the salon computer',
    timeout: const Timeout(Duration(minutes: 20)),
    (tester) async {
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      final mark = runMark();
      final email = 'gerente.e72.$mark@horelia.test';
      final person = await newPerson(email, 'Gerente E72');
      await Bridge.sql('''
        insert into public.memberships (establishment_id, profile_id, role)
        values ('$jasmim', '$person', 'manager');
      ''');
      await setSwitch(_switch, on: true);
      addTearDown(() => setSwitch(_switch, on: false));

      // 1. The salon computer.
      await bootstrap(AppFlavor.dev);
      await enter(
        tester,
        email,
        sharedDevice: true,
        until: _anyText([
          l10n.establishmentsTitle,
          l10n.secondStepEnrollTitle,
          l10n.termsAccept,
        ]),
      );
      expect(web.window.sessionStorage.getItem(_sessionKey), isNotNull);
      expect(_sessionInLocalStorage(), isFalse);
      final shared = (await Bridge.rows('''
        select round(extract(epoch from d.expires_at - d.started_at) / 3600)
          as hours
        from private.shared_device_sessions d where d.profile_id = '$person'
      ''')).single;
      expect(shared['hours'], 8);

      // 2. The second step, created.
      go(tester, '/e/$jasmim/agenda');
      await waitFor(tester, find.text(l10n.secondStepEnrollTitle));
      final secret = _selectable()
          .map((text) => text.replaceAll(' ', ''))
          .firstWhere((text) => RegExp(r'^[A-Z2-7]{16,}$').hasMatch(text));
      await tester.enterText(find.byType(HCodeField), totp(secret));
      await waitFor(tester, find.text(l10n.secondStepCodesSaved));
      final codes = _selectable()
          .where((text) => !RegExp(r'^[A-Z2-7 ]{16,}$').hasMatch(text))
          .toList();
      expect(codes, hasLength(10), reason: '$codes');
      await tap(tester, find.byType(HCheckbox));
      expect(
        tester.widget<HButton>(button(l10n.secondStepCodesDone)).onPressed,
        isNotNull,
        reason: '"${l10n.secondStepCodesSaved}" did not turn on',
      );
      await tap(tester, button(l10n.secondStepCodesDone));
      await waitFor(
        tester,
        _anyText([l10n.liveLabel, l10n.termsAccept]),
        timeout: const Duration(seconds: 45),
      );
      if (find.text(l10n.termsAccept).evaluate().isNotEmpty) {
        await acceptTerms(tester, salon: 'Salão Jasmim');
      }
      await waitFor(tester, find.text(l10n.liveLabel));
      expect(
        await Bridge.value('''
          select count(*) from auth.mfa_factors f
          where f.user_id = '$person' and f.status = 'verified'
        '''),
        1,
      );

      // 3. The other tabs.
      final copied = await _openTab('copy-$mark', copy: true);
      expect(copied['copy'], isTrue, reason: '$copied');
      expect(copied['sign_in'], isTrue, reason: '$copied');
      expect(copied['session_left'], isFalse, reason: '$copied');
      final fresh = await _openTab('fresh-$mark', copy: false);
      expect(fresh['copy'], isFalse, reason: '$fresh');
      expect(fresh['sign_in'], isTrue, reason: '$fresh');
      // This tab keeps its session.
      await idle(tester, const Duration(seconds: 2));
      expect(find.text(l10n.liveLabel), findsOneWidget);

      // 4. Again, with a recovery code.
      await signOut(tester);
      await enter(
        tester,
        email,
        until: _anyText([l10n.establishmentsTitle, l10n.secondStepVerifyTitle]),
      );
      go(tester, '/e/$jasmim/agenda');
      await waitFor(tester, find.text(l10n.secondStepVerifyTitle));
      await tap(tester, button(l10n.secondStepUseRecovery));
      await type(tester, input(l10n.secondStepRecoveryLabel), codes.first);
      await tap(tester, button(l10n.secondStepRecoveryEnter));
      await waitFor(tester, find.text(l10n.secondStepRecoveryUsedTitle));
      // The code was spent, and the factor and the other codes went with
      // it: the management creates the second step again.
      final recovered = (await Bridge.rows('''
        select
          (select count(*) from public.audit_log a
           where a.action = 'second_factor.recovery_used'
             and a.record_id = '$person') as used,
          (select count(*) from auth.mfa_factors f
           where f.user_id = '$person') as factors,
          (select count(*) from private.second_factor_recovery_codes c
           where c.profile_id = '$person' and c.used_at is null) as left_codes
      ''')).single;
      expect(recovered, {'used': 1, 'factors': 0, 'left_codes': 0});
      // The reset also signed her out everywhere, this tab included
      // (contracts/rpc.md, reset_second_factor): she enters again before
      // creating the second step.
      expect(
        await Bridge.value(
          'select count(*) from auth.sessions '
          "where user_id = '$person'",
        ),
        0,
      );
      await tap(tester, button(l10n.secondStepCreateAgain));
      await waitFor(tester, find.text(l10n.signInSubmit));
      // And the sign-in tells her why.
      await waitFor(tester, find.text(l10n.sessionEndedNotice));
      await enter(
        tester,
        email,
        until: _anyText([l10n.establishmentsTitle, l10n.secondStepEnrollTitle]),
      );
      go(tester, '/e/$jasmim/agenda');
      await waitFor(tester, find.text(l10n.secondStepEnrollTitle));
    },
  );
}
