import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/src/data/repositories/supabase_auth_repository.dart';
import 'package:horelia_auth/src/data/services/device_entry_store.dart';
import 'package:horelia_auth/src/data/services/profile_service.dart';
import 'package:horelia_auth/src/data/services/supabase_auth_service.dart';
import 'package:horelia_auth/src/domain/entities/auth_session.dart';
import 'package:horelia_auth/src/domain/entities/sign_in_outcome.dart';
import 'package:horelia_auth/src/domain/services/provider_sign_in.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/fake_supabase.dart';

class _MockAuthService extends Mock implements SupabaseAuthService;

class _MockProfileService extends Mock implements ProfileService;

class _Google implements ProviderSignIn {
  Result<ProviderToken?> answer = const Success(
    ProviderToken(idToken: 'google-id-token', nonce: 'raw-nonce'),
  );
  int calls = 0;

  @override
  Future<Result<ProviderToken?>> signIn() async {
    calls++;
    return answer;
  }
}

final Session _session = Session.fromJson(sessionJson())!;

/// "Continuar com Google" (spec 003, US-016, T080).
void main() {
  late _MockAuthService auth;
  late _MockProfileService profiles;
  late StreamController<AuthState> changes;
  late DeviceEntryStore device;
  late _Google google;
  late SupabaseAuthRepository repository;
  Session? current;

  setUpAll(() => registerFallbackValue(OAuthProvider.google));

  setUp(() async {
    auth = _MockAuthService();
    profiles = _MockProfileService();
    changes = StreamController<AuthState>.broadcast();
    google = _Google();
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      <String, String>{},
    );
    SharedPreferences.setMockInitialValues({
      DeviceEntryStore.installedKey: true,
    });
    device = DeviceEntryStore(
      preferences: await SharedPreferences.getInstance(),
      secure: SecureValueStore(const FlutterSecureStorage()),
    );
    current = null;
    when(() => auth.authStateChanges).thenAnswer((_) => changes.stream);
    when(() => auth.currentSession).thenAnswer((_) => current);
    when(() => auth.currentUser).thenAnswer((_) => current?.user);
    when(profiles.acceptLegalTerms).thenAnswer((_) async => null);
    when(
      () => auth.signInWithIdToken(
        provider: any(named: 'provider'),
        idToken: any(named: 'idToken'),
        nonce: any(named: 'nonce'),
      ),
    ).thenAnswer((_) async {
      current = _session;
      return AuthResponse(session: _session);
    });
    repository = SupabaseAuthRepository(
      auth: auth,
      profiles: profiles,
      device: device,
      google: google,
    );
  });

  tearDown(() async {
    await repository.dispose();
    await changes.close();
  });

  test('a new account goes to the sign-up, with Google as last', () async {
    when(() => profiles.readOwn(fakeAccountId)).thenAnswer((_) async => null);

    expect(
      await repository.signInWithGoogle(),
      const Success(SignInOutcome.needsProfile),
    );
    verify(
      () => auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: 'google-id-token',
        nonce: 'raw-nonce',
      ),
    ).called(1);
    expect(
      await repository.lastSignInMethod(),
      const Success<SignInMethod?>(SignInMethod.google),
    );
    expect(
      await repository.currentSession(),
      const Success(AuthSession.needsProfile),
    );
  });

  test('an account with its sign-up done is in', () async {
    when(() => profiles.readOwn(fakeAccountId)).thenAnswer(
      (_) async => {'full_name': 'Ana Souza', 'phone_e164': '+5543999998888'},
    );

    expect(
      await repository.signInWithGoogle(),
      const Success(SignInOutcome.signedIn),
    );
  });

  test(
    'closing the window is cancelled, with nothing asked of Supabase',
    () async {
      google.answer = const Success(null);

      expect(
        await repository.signInWithGoogle(),
        const Success(SignInOutcome.cancelled),
      );
      verifyNever(
        () => auth.signInWithIdToken(
          provider: any(named: 'provider'),
          idToken: any(named: 'idToken'),
          nonce: any(named: 'nonce'),
        ),
      );
      expect(
        await repository.lastSignInMethod(),
        const Success<SignInMethod?>(null),
      );
    },
  );

  test('a device without Google says so', () async {
    google.answer = const Failure(
      ConflictFailure(code: ConflictCodes.providerUnavailable),
    );

    expect(
      await repository.signInWithGoogle(),
      const Failure<SignInOutcome>(
        ConflictFailure(code: ConflictCodes.providerUnavailable),
      ),
    );
  });

  test('Supabase refusing the token is the failure', () async {
    when(
      () => auth.signInWithIdToken(
        provider: any(named: 'provider'),
        idToken: any(named: 'idToken'),
        nonce: any(named: 'nonce'),
      ),
    ).thenThrow(AuthRetryableFetchException(message: 'offline'));

    expect(
      await repository.signInWithGoogle(),
      const Failure<SignInOutcome>(NetworkFailure()),
    );
  });

  test('without the window in the build: unavailable', () async {
    final none = SupabaseAuthRepository(
      auth: auth,
      profiles: profiles,
      device: device,
    );
    addTearDown(none.dispose);

    expect(
      await none.signInWithGoogle(),
      const Failure<SignInOutcome>(
        ConflictFailure(code: ConflictCodes.providerUnavailable),
      ),
    );
    expect(google.calls, 0);
  });
}
