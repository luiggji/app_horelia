import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:horelia_cliente/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:horelia_cliente/features/auth/data/services/device_entry_store.dart';
import 'package:horelia_cliente/features/auth/data/services/profile_service.dart';
import 'package:horelia_cliente/features/auth/data/services/supabase_auth_service.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'fake_supabase.dart';

class MockAuthService extends Mock implements SupabaseAuthService;

class MockProfileService extends Mock implements ProfileService;

/// The services of the account, faked, behind a real [SupabaseAuthRepository]
/// and a real [DeviceEntryStore] over in-memory storage.
class FakeAccountServices {
  FakeAccountServices._(this.device, this.secure);

  /// Builds the services with nobody signed in.
  static Future<FakeAccountServices> create() async {
    final secure = <String, String>{};
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      secure,
    );
    SharedPreferences.setMockInitialValues({
      DeviceEntryStore.installedKey: true,
    });
    final device = DeviceEntryStore(
      preferences: await SharedPreferences.getInstance(),
      secure: SecureValueStore(const FlutterSecureStorage()),
    );
    return FakeAccountServices._(device, secure).._wire();
  }

  final MockAuthService auth = MockAuthService();
  final MockProfileService profiles = MockProfileService();
  final StreamController<AuthState> changes =
      StreamController<AuthState>.broadcast();
  final DeviceEntryStore device;
  final Map<String, String> secure;
  late final SupabaseAuthRepository session;

  /// The session on the device; null signed out.
  Session? current;

  void _wire() {
    when(() => auth.authStateChanges).thenAnswer((_) => changes.stream);
    when(() => auth.currentSession).thenAnswer((_) => current);
    when(() => auth.currentUser).thenAnswer((_) => current?.user);
    when(auth.signOutHere).thenAnswer((_) async => current = null);
    when(profiles.acceptLegalTerms).thenAnswer((_) async => null);
    session = SupabaseAuthRepository(
      auth: auth,
      profiles: profiles,
      device: device,
    );
  }

  /// Signs in [user] on the device.
  void signIn([Map<String, Object?>? user]) =>
      current = Session.fromJson(sessionJson(user: user));

  /// The line of `profiles` the server answers.
  void profileRow(Map<String, dynamic>? row) =>
      when(() => profiles.readOwn(any())).thenAnswer((_) async => row);

  Future<void> dispose() async {
    await session.dispose();
    await changes.close();
  }
}

/// A complete line of `profiles`.
const Map<String, dynamic> completeRow = {
  'full_name': 'Ana Souza',
  'phone_e164': '+5543999998888',
};
