import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_data/horelia_data.dart';

void main() {
  late Map<String, String> stored;

  setUp(() {
    stored = {};
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      stored,
    );
  });

  group('SecureSessionStorage', () {
    test('keeps, reads and removes the session', () async {
      final storage = SecureSessionStorage();
      await storage.initialize();

      expect(await storage.hasAccessToken(), isFalse);

      await storage.persistSession('{"access_token":"t"}');
      expect(await storage.hasAccessToken(), isTrue);
      expect(await storage.accessToken(), '{"access_token":"t"}');
      expect(stored, contains(SecureSessionStorage.sessionKey));

      await storage.removePersistedSession();
      expect(await storage.hasAccessToken(), isFalse);
      expect(await storage.accessToken(), isNull);
    });
  });

  group('SecurePkceStorage', () {
    test('keeps the verifier under its own prefix', () async {
      final storage = SecurePkceStorage(const FlutterSecureStorage());

      await storage.setItem(key: 'verifier', value: 'abc');

      expect(await storage.getItem(key: 'verifier'), 'abc');
      expect(stored.keys, ['${SecurePkceStorage.keyPrefix}verifier']);

      await storage.removeItem(key: 'verifier');
      expect(await storage.getItem(key: 'verifier'), isNull);
    });
  });

  test('the iOS session never moves to another device', () {
    expect(
      horeliaSecureStorage().iOptions.accessibility,
      KeychainAccessibility.first_unlock_this_device,
    );
  });
}
