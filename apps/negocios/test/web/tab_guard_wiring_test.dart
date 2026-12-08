import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/app/access/draft_store.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/features/access/access_di.dart';
import 'package:horelia_negocios/features/security/data/repositories/panel_session_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuth extends Mock implements AuthRepository;

// Spec 010, FR-028 (B4): the session of the salon computer only in this tab.
// The Dart side marks the tab before the code is checked and drops the PKCE
// verifier; web/tab_guard.js (tested with node) keeps the tab isolated.
void main() {
  test('choosing the salon computer marks the tab, and unmarks it', () async {
    final browser = MemoryBrowser();
    final storage = PanelSessionStorage(
      device: BrowserSessionStorage(MemoryTabStore()),
      tab: BrowserSessionStorage(MemoryTabStore()),
    );
    await storage.initialize();
    final repository = PanelSessionRepository(
      auth: _MockAuth(),
      storage: storage,
      drafts: DraftStore(browser),
      browser: browser,
      forgetImages: () {},
    );
    await repository.useSharedDevice(shared: true);
    expect(browser.readTab(PanelSessionRepository.tabOnlyKey), '1');
    expect(repository.sharedDevice, isTrue);
    await repository.useSharedDevice(shared: false);
    expect(browser.readTab(PanelSessionRepository.tabOnlyKey), isNull);
  });

  test('the PKCE verifier leaves the browser after the sign-in', () async {
    SharedPreferences.setMockInitialValues({
      codeVerifierKey: 'verifier/',
      'other': 'kept',
    });
    await forgetCodeVerifier();
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString(codeVerifierKey), isNull);
    expect(preferences.getString('other'), 'kept');
  });

  test('tab_guard.js reads the same keys as the app', () {
    final guard = File('web/tab_guard.js').readAsStringSync();
    expect(
      guard,
      contains("SESSION_KEY = '${BrowserSessionStorage.sessionKey}'"),
    );
    expect(
      guard,
      contains("TAB_ONLY = '${PanelSessionRepository.tabOnlyKey}'"),
    );
    final index = File('web/index.html').readAsStringSync();
    expect(
      index.indexOf('tab_guard.js'),
      lessThan(index.indexOf('flutter_bootstrap.js')),
    );
  });

  test('tab_guard.js under node', () async {
    final result = await Process.run('node', [
      '--test',
      'test/web/tab_guard_test.cjs',
    ]);
    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
  }, skip: _hasNode() ? false : 'node is not installed here');
}

bool _hasNode() {
  try {
    return Process.runSync('node', ['--version']).exitCode == 0;
  } on ProcessException {
    return false;
  }
}
