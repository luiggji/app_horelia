@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_data/src/session/tab_store.dart';

// Runs only in a browser: `flutter test --platform chrome` on this file.
void main() {
  test('the store of the tab is the sessionStorage', () async {
    final store = currentTabStore()..write('horelia.test', 'value');

    expect(currentTabStore().read('horelia.test'), 'value');

    store.remove('horelia.test');
    expect(store.read('horelia.test'), isNull);
  });

  test('the session of the salon computer lives in the tab', () async {
    final storage = BrowserSessionStorage();

    await storage.persistSession('{"access_token":"t"}');
    expect(
      currentTabStore().read(BrowserSessionStorage.sessionKey),
      '{"access_token":"t"}',
    );

    await storage.removePersistedSession();
    expect(await storage.hasAccessToken(), isFalse);
  });
}
