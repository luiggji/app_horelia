import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/src/data/services/device_entry_store.dart';
import 'package:horelia_auth/src/domain/entities/auth_session.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Map<String, String> secure;

  Future<DeviceEntryStore> store([
    Map<String, Object> values = const {},
    List<String> personalDataKeys = const [],
  ]) async {
    SharedPreferences.setMockInitialValues(values);
    return DeviceEntryStore(
      preferences: await SharedPreferences.getInstance(),
      secure: SecureValueStore(const FlutterSecureStorage()),
      personalDataKeys: personalDataKeys,
    );
  }

  setUp(() {
    secure = {};
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      secure,
    );
  });

  group('first opening', () {
    test('erases secure storage once and marks the app as installed', () async {
      secure[SecureSessionStorage.sessionKey] = '{"from":"before"}';
      final device = await store();

      await device.prepareFirstOpening();

      expect(secure, isEmpty);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getBool(DeviceEntryStore.installedKey), isTrue);

      secure[SecureSessionStorage.sessionKey] = '{"from":"now"}';
      await device.prepareFirstOpening();
      expect(secure, contains(SecureSessionStorage.sessionKey));
    });

    test('keeps the session when the app already opened', () async {
      secure[SecureSessionStorage.sessionKey] = '{}';
      final device = await store({DeviceEntryStore.installedKey: true});

      await device.prepareFirstOpening();

      expect(secure, contains(SecureSessionStorage.sessionKey));
    });
  });

  test('keeps and forgets the guest choice', () async {
    final device = await store();
    expect(device.isGuest, isFalse);

    await device.markGuest();
    expect(device.isGuest, isTrue);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString(DeviceEntryStore.entryChoiceKey), 'guest');

    await device.clearEntryChoice();
    expect(device.isGuest, isFalse);
  });

  test('keeps the method of the last sign-in by its name', () async {
    final device = await store();
    expect(device.lastSignInMethod, isNull);
    final preferences = await SharedPreferences.getInstance();

    for (final (method, name) in [
      (SignInMethod.google, 'google'),
      (SignInMethod.apple, 'apple'),
      (SignInMethod.emailCode, 'email_code'),
    ]) {
      await device.saveLastSignInMethod(method);
      expect(device.lastSignInMethod, method);
      expect(preferences.getString(DeviceEntryStore.lastSignInMethodKey), name);
    }

    await device.clearLastSignInMethod();
    expect(device.lastSignInMethod, isNull);
  });

  test('an unknown method name reads as none', () async {
    final device = await store({DeviceEntryStore.lastSignInMethodKey: 'sms'});

    expect(device.lastSignInMethod, isNull);
  });

  test('the sign-up mark belongs to one account, in secure storage', () async {
    final device = await store();
    expect(await device.hasCompletedProfile('account-a'), isFalse);

    await device.markCompletedProfile('account-a');

    expect(await device.hasCompletedProfile('account-a'), isTrue);
    expect(await device.hasCompletedProfile('account-b'), isFalse);
    expect(secure[DeviceEntryStore.completedProfileKey], 'account-a');
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getKeys(), isNot(contains('account-a')));

    await device.clearCompletedProfile();
    expect(await device.hasCompletedProfile('account-a'), isFalse);
  });

  group('personal data', () {
    test(
      'clearPersonalData forgets the keys of the app, and only them',
      () async {
        final device = await store(
          {
            'app.recent_searches': ['escova'],
            'app.last_place': 'place-1',
            'app.theme': 'light',
            DeviceEntryStore.installedKey: true,
            DeviceEntryStore.lastSignInMethodKey: 'email_code',
          },
          ['app.recent_searches', 'app.last_place'],
        );

        await device.clearPersonalData();

        final preferences = await SharedPreferences.getInstance();
        expect(preferences.getStringList('app.recent_searches'), isNull);
        expect(preferences.getString('app.last_place'), isNull);
        expect(preferences.getString('app.theme'), 'light');
        expect(preferences.getBool(DeviceEntryStore.installedKey), isTrue);
        expect(device.lastSignInMethod, SignInMethod.emailCode);
      },
    );

    test('without keys of the app, nothing goes', () async {
      final device = await store({
        'app.recent_searches': ['escova'],
        DeviceEntryStore.installedKey: true,
      });

      await device.clearPersonalData();

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getStringList('app.recent_searches'), ['escova']);
      expect(preferences.getBool(DeviceEntryStore.installedKey), isTrue);
    });
  });
}
