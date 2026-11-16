import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The secure storage the Horélia apps use for the session (OWASP MASVS,
/// CLAUDE.md, section 13): the Keychain on iOS and encrypted storage on
/// Android.
///
/// On iOS the items are readable after the first unlock, so a background
/// refresh still works, and they never move to another device through a
/// backup.
FlutterSecureStorage horeliaSecureStorage() => const FlutterSecureStorage(
  iOptions: IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  ),
);

/// Keeps the Supabase session in the device's secure storage instead of the
/// plain preferences the package uses by default.
class SecureSessionStorage extends LocalStorage {
  /// Creates the storage. Pass [storage] in tests.
  SecureSessionStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? horeliaSecureStorage();

  /// The key of the stored session.
  static const String sessionKey = 'horelia.supabase.session';

  final FlutterSecureStorage _storage;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() => _storage.containsKey(key: sessionKey);

  @override
  Future<String?> accessToken() => _storage.read(key: sessionKey);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: sessionKey, value: persistSessionString);

  @override
  Future<void> removePersistedSession() => _storage.delete(key: sessionKey);
}

/// Keeps the PKCE code verifier of the sign-in flow in secure storage, so a
/// sign-in that leaves the app (Google, Apple) comes back safely.
class SecurePkceStorage extends GotrueAsyncStorage {
  /// Creates the storage. Pass [storage] in tests.
  SecurePkceStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? horeliaSecureStorage();

  /// Prefix of the stored keys.
  static const String keyPrefix = 'horelia.supabase.pkce.';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> getItem({required String key}) =>
      _storage.read(key: '$keyPrefix$key');

  @override
  Future<void> setItem({required String key, required String value}) =>
      _storage.write(key: '$keyPrefix$key', value: value);

  @override
  Future<void> removeItem({required String key}) =>
      _storage.delete(key: '$keyPrefix$key');
}
