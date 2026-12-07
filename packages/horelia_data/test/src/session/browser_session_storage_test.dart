import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_data/horelia_data.dart';

const String _session = '{"access_token":"t"}';
const String _key = SecureSessionStorage.sessionKey;

void main() {
  late Map<String, String> device;
  late MemoryTabStore tab;

  setUp(() {
    device = {};
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      device,
    );
    tab = MemoryTabStore();
  });

  group('BrowserSessionStorage', () {
    test('keeps, reads and removes the session in the tab', () async {
      final storage = BrowserSessionStorage(tab);
      await storage.initialize();

      expect(await storage.hasAccessToken(), isFalse);

      await storage.persistSession(_session);
      expect(await storage.hasAccessToken(), isTrue);
      expect(await storage.accessToken(), _session);
      expect(tab.values, {_key: _session});

      await storage.removePersistedSession();
      expect(await storage.hasAccessToken(), isFalse);
      expect(await storage.accessToken(), isNull);
    });

    test('off the web, the tab lives in memory', () async {
      final storage = BrowserSessionStorage();

      await storage.persistSession(_session);

      expect(await storage.accessToken(), _session);
      expect(device, isEmpty);
    });
  });

  group('PanelSessionStorage', () {
    PanelSessionStorage panel() => PanelSessionStorage(
      device: SecureSessionStorage(const FlutterSecureStorage()),
      tab: BrowserSessionStorage(tab),
    );

    test('by default the session is kept in the browser, as before', () async {
      final storage = panel();
      await storage.initialize();

      await storage.persistSession(_session);

      expect(storage.sharedDevice, isFalse);
      expect(device, {_key: _session});
      expect(tab.values, isEmpty);
      expect(await storage.accessToken(), _session);
    });

    test('on the salon computer it lives only in the tab', () async {
      final storage = panel();
      await storage.initialize();
      await storage.useSharedDevice(shared: true);

      await storage.persistSession(_session);

      expect(storage.sharedDevice, isTrue);
      expect(tab.values, {_key: _session});
      expect(device, isEmpty);
      expect(await storage.hasAccessToken(), isTrue);
    });

    test('a session in the tab at start means the salon computer', () async {
      tab.write(_key, _session);
      final storage = panel();

      await storage.initialize();

      expect(storage.sharedDevice, isTrue);
      expect(await storage.accessToken(), _session);
    });

    test('changing the place moves the session, never keeping two', () async {
      final storage = panel();
      await storage.initialize();
      await storage.persistSession(_session);

      await storage.useSharedDevice(shared: true);
      expect(tab.values, {_key: _session});
      expect(device, isEmpty);

      await storage.useSharedDevice(shared: true);
      expect(tab.values, {_key: _session});

      await storage.useSharedDevice(shared: false);
      expect(device, {_key: _session});
      expect(tab.values, isEmpty);
    });

    test('changing the place without a session keeps nothing', () async {
      final storage = panel();
      await storage.initialize();

      await storage.useSharedDevice(shared: true);

      expect(device, isEmpty);
      expect(tab.values, isEmpty);
      expect(await storage.hasAccessToken(), isFalse);
    });

    test('signing out clears both places', () async {
      device[_key] = _session;
      tab.write(_key, _session);
      final storage = panel();
      await storage.initialize();

      await storage.removePersistedSession();

      expect(device, isEmpty);
      expect(tab.values, isEmpty);
    });

    test('with no places given it uses the secure storage and the tab', () {
      expect(PanelSessionStorage().sharedDevice, isFalse);
    });
  });
}
