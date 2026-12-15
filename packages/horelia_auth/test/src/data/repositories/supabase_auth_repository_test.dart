import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/src/data/mappers/profile_row_mapper.dart';
import 'package:horelia_auth/src/data/repositories/supabase_auth_repository.dart';
import 'package:horelia_auth/src/data/services/device_entry_store.dart';
import 'package:horelia_auth/src/data/services/profile_service.dart';
import 'package:horelia_auth/src/data/services/supabase_auth_service.dart';
import 'package:horelia_auth/src/domain/entities/auth_session.dart';
import 'package:horelia_auth/src/domain/entities/client_profile.dart';
import 'package:horelia_auth/src/domain/entities/sign_in_outcome.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/fake_supabase.dart';

class _MockAuthService extends Mock implements SupabaseAuthService;

class _MockProfileService extends Mock implements ProfileService;

final Session _session = Session.fromJson(sessionJson())!;
final EmailAddress _email = EmailAddress.parse(fakeEmail).valueOrNull!;

const Map<String, dynamic> _complete = {
  'full_name': 'Ana Souza',
  'phone_e164': '+5543999998888',
};

/// A plain preference with personal data, named by the app (in the client
/// app, the recent searches of Descobrir).
const String _personalKey = 'app.recent_searches';

void main() {
  late _MockAuthService auth;
  late _MockProfileService profiles;
  late StreamController<AuthState> changes;
  late Map<String, String> secure;
  late SharedPreferences preferences;
  late DeviceEntryStore device;
  late SupabaseAuthRepository repository;

  Session? currentSession;

  setUp(() async {
    auth = _MockAuthService();
    profiles = _MockProfileService();
    changes = StreamController<AuthState>.broadcast();
    secure = {};
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      secure,
    );
    SharedPreferences.setMockInitialValues({
      DeviceEntryStore.installedKey: true,
    });
    preferences = await SharedPreferences.getInstance();
    device = DeviceEntryStore(
      preferences: preferences,
      secure: SecureValueStore(const FlutterSecureStorage()),
      personalDataKeys: const [_personalKey],
    );
    currentSession = null;
    when(() => auth.authStateChanges).thenAnswer((_) => changes.stream);
    when(() => auth.currentSession).thenAnswer((_) => currentSession);
    when(() => auth.currentUser).thenAnswer((_) => currentSession?.user);
    when(() => auth.signOutHere()).thenAnswer((_) async {
      currentSession = null;
    });
    when(() => profiles.acceptLegalTerms())
        .thenAnswer((_) async => {'terms_version': '2026-11-rascunho'});
    repository = SupabaseAuthRepository(
      auth: auth,
      profiles: profiles,
      device: device,
    );
  });

  tearDown(() async {
    await repository.dispose();
    await changes.close();
  });

  void signedIn() => currentSession = _session;

  void profileRow(Map<String, dynamic>? row) =>
      when(() => profiles.readOwn(fakeAccountId)).thenAnswer((_) async => row);

  void verifies() =>
      when(() => auth.verifyEmailCode(email: fakeEmail, code: '123456'))
          .thenAnswer((_) async {
            signedIn();
            return AuthResponse(session: _session);
          });

  group('the session at start', () {
    test('nobody on a clean device', () async {
      expect(
        await repository.currentSession(),
        const Success(AuthSession.none),
      );
    });

    test('a guest after "Continuar como convidada", with no server', () async {
      expect(await repository.continueAsGuest(), const Success<void>(null));

      expect(device.isGuest, isTrue);
      expect(
        await repository.currentSession(),
        const Success(AuthSession.guest),
      );
      verifyNever(
        () => auth.sendEmailCode(any(), createUser: any(named: 'createUser')),
      );
    });

    test('signed in without a connection when the mark is there', () async {
      signedIn();
      await device.markCompletedProfile(fakeAccountId);
      when(() => profiles.acceptLegalTerms())
          .thenThrow(const SocketExceptionLike());

      expect(
        await repository.currentSession(),
        const Success(AuthSession.signedIn),
      );
      verifyNever(() => profiles.readOwn(any()));
    });

    test('the mark of another account does not count', () async {
      signedIn();
      await device.markCompletedProfile('another-account');
      profileRow({'full_name': 'Ana', 'phone_e164': null});

      expect(
        await repository.currentSession(),
        const Success(AuthSession.needsProfile),
      );
    });

    test('without the mark, a complete profile is marked', () async {
      signedIn();
      profileRow(_complete);

      expect(
        await repository.currentSession(),
        const Success(AuthSession.signedIn),
      );
      expect(await device.hasCompletedProfile(fakeAccountId), isTrue);
    });

    test('a network error never ends the session', () async {
      signedIn();
      when(() => profiles.readOwn(fakeAccountId))
          .thenThrow(AuthRetryableFetchException(message: 'offline'));

      expect(
        await repository.currentSession(),
        isA<Failure<AuthSession>>().having(
          (f) => f.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      );
      verifyNever(() => auth.signOutHere());
    });

    test('a deleted account ends the session and goes on as a guest', () async {
      signedIn();
      final ended = <void>[];
      repository.sessionEnded().listen(ended.add);
      when(() => profiles.readOwn(fakeAccountId)).thenThrow(
        const PostgrestException(message: 'account_deleted', code: 'P0001'),
      );

      expect(
        await repository.currentSession(),
        const Success(AuthSession.guest),
      );
      await pumpEventQueue();
      expect(ended, hasLength(1));
      expect(device.isGuest, isTrue);
      expect(currentSession, isNull);
    });
  });

  group('the code by e-mail', () {
    test('asks for the code creating the account', () async {
      when(() => auth.sendEmailCode(fakeEmail, createUser: true))
          .thenAnswer((_) async {});

      expect(
        await repository.requestEmailCode(_email),
        const Success<void>(null),
      );
    });

    test('passes the token of the entry check, and not an empty one', () async {
      when(
        () => auth.sendEmailCode(
          fakeEmail,
          createUser: true,
          captchaToken: any(named: 'captchaToken'),
        ),
      ).thenAnswer((_) async {});

      await repository.requestEmailCode(_email, captchaToken: 'token');
      await repository.requestEmailCode(_email, captchaToken: '');
      await repository.requestEmailCode(_email);

      verify(
        () => auth.sendEmailCode(
          fakeEmail,
          createUser: true,
          captchaToken: 'token',
        ),
      ).called(1);
      verify(() => auth.sendEmailCode(fakeEmail, createUser: true)).called(2);
    });

    test('a refused entry check comes as a server failure', () async {
      when(
        () => auth.sendEmailCode(
          fakeEmail,
          createUser: true,
          captchaToken: 'token',
        ),
      ).thenThrow(
        const AuthApiException('x', statusCode: '400', code: 'captcha_failed'),
      );

      expect(
        await repository.requestEmailCode(_email, captchaToken: 'token'),
        const Failure<void>(ServerFailure(code: 'captcha_failed')),
      );
    });

    test('a rate limit comes as a conflict', () async {
      when(() => auth.sendEmailCode(fakeEmail, createUser: true)).thenThrow(
        const AuthApiException('x', code: 'over_email_send_rate_limit'),
      );

      expect(
        await repository.requestEmailCode(_email),
        const Failure<void>(ConflictFailure(code: ConflictCodes.rateLimited)),
      );
    });

    test('a new account goes on to the sign-up', () async {
      verifies();
      profileRow({'full_name': null, 'phone_e164': null});
      final sessions = <AuthSession>[];
      repository.watchSession().listen(sessions.add);

      expect(
        await repository.verifyEmailCode(_email, '123456'),
        const Success(SignInOutcome.needsProfile),
      );
      expect(device.lastSignInMethod, SignInMethod.emailCode);
      await pumpEventQueue();
      expect(sessions, [AuthSession.needsProfile]);
      verify(() => profiles.acceptLegalTerms()).called(1);
    });

    test('an account with the sign-up done goes straight in', () async {
      verifies();
      profileRow(_complete);

      expect(
        await repository.verifyEmailCode(_email, '123456'),
        const Success(SignInOutcome.signedIn),
      );
      expect(await device.hasCompletedProfile(fakeAccountId), isTrue);
      expect(repository.profile?.name.value, 'Ana Souza');
    });

    test('a failure to accept the terms does not hold the sign-in', () async {
      verifies();
      profileRow(_complete);
      when(() => profiles.acceptLegalTerms())
          .thenThrow(const PostgrestException(message: 'boom', code: '500'));

      expect(
        await repository.verifyEmailCode(_email, '123456'),
        const Success(SignInOutcome.signedIn),
      );
    });

    test('a wrong code is a validation of the code', () async {
      when(() => auth.verifyEmailCode(email: fakeEmail, code: '000000'))
          .thenThrow(const AuthApiException('x', code: 'otp_expired'));

      expect(
        await repository.verifyEmailCode(_email, '000000'),
        const Failure<SignInOutcome>(
          ValidationFailure(
            field: 'code',
            reason: ValidationReason.invalidCode,
          ),
        ),
      );
      expect(device.lastSignInMethod, isNull);
    });

    test('no connection while checking', () async {
      when(() => auth.verifyEmailCode(email: fakeEmail, code: '123456'))
          .thenThrow(AuthRetryableFetchException(message: 'offline'));

      final result = await repository.verifyEmailCode(_email, '123456');

      expect((result as Failure).failure, isA<NetworkFailure>());
    });

    test('a profile that cannot be read still opens the sign-up', () async {
      verifies();
      when(() => profiles.readOwn(fakeAccountId))
          .thenThrow(AuthRetryableFetchException(message: 'offline'));

      expect(
        await repository.verifyEmailCode(_email, '123456'),
        const Success(SignInOutcome.needsProfile),
      );
    });
  });

  test('without the Google window, and Apple, not available', () async {
    for (final call in [
      repository.signInWithGoogle,
      repository.signInWithApple,
    ]) {
      expect(
        await call(),
        const Failure<SignInOutcome>(
          ConflictFailure(code: ConflictCodes.providerUnavailable),
        ),
      );
    }
  });

  group('signing out', () {
    test('ends the session here, also when the server fails', () async {
      signedIn();
      await preferences.setStringList(_personalKey, ['escova']);
      await device.markCompletedProfile(fakeAccountId);
      await device.saveLastSignInMethod(SignInMethod.emailCode);
      await device.markGuest();
      when(() => auth.signOutHere()).thenAnswer((_) async {
        currentSession = null;
        throw AuthRetryableFetchException(message: 'offline');
      });
      final ended = <void>[];
      repository.sessionEnded().listen(ended.add);

      expect(await repository.signOut(), const Success<void>(null));

      expect(currentSession, isNull);
      expect(await device.hasCompletedProfile(fakeAccountId), isFalse);
      expect(device.isGuest, isFalse);
      // The personal data of the app goes with the session (FR-030).
      expect(preferences.getStringList(_personalKey), isNull);
      // The badge stays (FR-027).
      expect(device.lastSignInMethod, SignInMethod.emailCode);
      expect(
        await repository.currentSession(),
        const Success(AuthSession.none),
      );
      await pumpEventQueue();
      expect(ended, isEmpty);
    });

    test('everywhere: records it, then ends every session', () async {
      signedIn();
      await device.markCompletedProfile(fakeAccountId);
      when(() => profiles.signOutEverywhere()).thenAnswer((_) async => null);
      when(() => auth.signOutEverywhere()).thenAnswer((_) async {
        currentSession = null;
      });

      expect(
        await repository.signOut(everywhere: true),
        const Success<void>(null),
      );

      verifyInOrder([
        () => profiles.signOutEverywhere(),
        () => auth.signOutEverywhere(),
      ]);
      verifyNever(() => auth.signOutHere());
      expect(currentSession, isNull);
      expect(await device.hasCompletedProfile(fakeAccountId), isFalse);
      expect(
        await repository.currentSession(),
        const Success(AuthSession.none),
      );
    });

    test('everywhere without the server changes nothing', () async {
      signedIn();
      when(() => profiles.signOutEverywhere())
          .thenThrow(http.ClientException('offline'));

      expect(
        await repository.signOut(everywhere: true),
        isA<Failure<void>>().having(
          (result) => result.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      );

      verifyNever(() => auth.signOutEverywhere());
      expect(currentSession, isNotNull);
    });

    test('everywhere with a deleted account ends the session', () async {
      signedIn();
      when(() => profiles.signOutEverywhere()).thenThrow(
        const PostgrestException(message: 'account_deleted', code: 'P0001'),
      );

      expect(
        await repository.signOut(everywhere: true),
        const Success<void>(null),
      );
      expect(currentSession, isNull);
    });

    test(
      'everywhere: the server failing after it ended here comes back',
      () async {
        signedIn();
        when(() => profiles.signOutEverywhere()).thenAnswer((_) async => null);
        when(() => auth.signOutEverywhere()).thenAnswer((_) async {
          currentSession = null;
          throw AuthRetryableFetchException(message: 'offline');
        });

        expect(
          await repository.signOut(everywhere: true),
          isA<Failure<void>>().having(
            (result) => result.failure,
            'failure',
            isA<NetworkFailure>(),
          ),
        );
        expect(currentSession, isNull);
        expect(
          await repository.currentSession(),
          const Success(AuthSession.none),
        );
      },
    );

    test('leaving the sign-up ends the session too', () async {
      verifies();
      profileRow({'full_name': null, 'phone_e164': null});
      await repository.verifyEmailCode(_email, '123456');

      expect(await repository.abandonSignUp(), const Success<void>(null));

      expect(currentSession, isNull);
      expect(
        await repository.currentSession(),
        const Success(AuthSession.none),
      );
    });

    test('a deleted account forgets the badge as well', () async {
      signedIn();
      await device.saveLastSignInMethod(SignInMethod.google);
      await preferences.setStringList(_personalKey, ['escova']);

      await repository.accountDeleted();

      expect(device.lastSignInMethod, isNull);
      expect(preferences.getStringList(_personalKey), isNull);
      expect(currentSession, isNull);
    });
  });

  group('a session the server ended', () {
    test('goes on as a guest and tells the shell once', () async {
      verifies();
      profileRow(_complete);
      await repository.verifyEmailCode(_email, '123456');
      await preferences.setStringList(_personalKey, ['unhas']);
      final ended = <void>[];
      final sessions = <AuthSession>[];
      repository.sessionEnded().listen(ended.add);
      repository.watchSession().listen(sessions.add);

      currentSession = null;
      changes
        ..add(
          const AuthState(
            AuthChangeEvent.signedOut,
            null,
            signOutReason: SignOutReason.sessionExpired,
          ),
        )
        ..add(
          const AuthState(
            AuthChangeEvent.signedOut,
            null,
            signOutReason: SignOutReason.sessionExpired,
          ),
        );
      await pumpEventQueue();

      expect(ended, hasLength(1));
      expect(sessions, [AuthSession.guest]);
      expect(repository.profile, isNull);
      expect(device.isGuest, isTrue);
      expect(await device.hasCompletedProfile(fakeAccountId), isFalse);
      expect(preferences.getStringList(_personalKey), isNull);
    });

    test('her own sign-out is not taken for one', () async {
      signedIn();
      final ended = <void>[];
      repository.sessionEnded().listen(ended.add);

      changes.add(
        const AuthState(
          AuthChangeEvent.signedOut,
          null,
          signOutReason: SignOutReason.userInitiated,
        ),
      );
      await pumpEventQueue();

      expect(ended, isEmpty);
    });

    test(
      'account_deleted from any call ends it; other failures do not',
      () async {
        signedIn();
        final ended = <void>[];
        repository.sessionEnded().listen(ended.add);

        expect(await repository.endIfRefused(const NetworkFailure()), isFalse);
        expect(await repository.endIfRefused(const ServerFailure()), isFalse);
        expect(
          await repository.endIfRefused(
            const ConflictFailure(code: ConflictCodes.accountDeleted),
          ),
          isTrue,
        );
        expect(
          await repository.endIfRefused(const UnauthenticatedFailure()),
          isFalse,
        );
        await pumpEventQueue();
        expect(ended, hasLength(1));
      },
    );

    group('refusals of any guarded call (AccountRefusals)', () {
      setUp(() => repository.handleAccountRefusals());

      Future<Result<int>> refusedCall() => guardSupabase<int>(
        () => throw const PostgrestException(
          message: 'account_deleted',
          code: 'P0001',
        ),
      );

      test('one refusal ends the session before the call returns', () async {
        signedIn();
        final ended = <void>[];
        repository.sessionEnded().listen(ended.add);

        final result = await refusedCall();

        expect(result.failureOrNull, isA<UnauthenticatedFailure>());
        expect(AccountRefusals.refuses(result.failureOrNull!), isTrue);
        expect(repository.session, AuthSession.guest);
        expect(device.isGuest, isTrue);
        await pumpEventQueue();
        expect(ended, hasLength(1));
      });

      test('several refusals at once end it once', () async {
        signedIn();
        // The device signs out a little later, while the others arrive.
        when(() => auth.signOutHere()).thenAnswer((_) async {
          await Future<void>.delayed(Duration.zero);
          currentSession = null;
        });
        final ended = <void>[];
        final sessions = <AuthSession>[];
        repository.sessionEnded().listen(ended.add);
        repository.watchSession().listen(sessions.add);

        await Future.wait([refusedCall(), refusedCall(), refusedCall()]);
        await refusedCall();
        await pumpEventQueue();

        expect(ended, hasLength(1));
        expect(sessions, [AuthSession.guest]);
        verify(() => auth.signOutHere()).called(1);
      });

      test('another refusal keeps the session', () async {
        signedIn();
        final ended = <void>[];
        repository.sessionEnded().listen(ended.add);

        await guardSupabase<int>(
          () => throw const PostgrestException(
            message: 'slot_unavailable',
            code: 'P0001',
          ),
        );
        await guardSupabase<int>(
          () =>
              throw const PostgrestException(message: 'jwt', code: 'PGRST301'),
        );
        await pumpEventQueue();

        expect(ended, isEmpty);
        expect(currentSession, isNotNull);
      });

      test('a guest is never touched', () async {
        await repository.continueAsGuest();
        final ended = <void>[];
        repository.sessionEnded().listen(ended.add);

        await refusedCall();
        await pumpEventQueue();

        expect(ended, isEmpty);
        expect(repository.session, AuthSession.guest);
        verifyNever(() => auth.signOutHere());
      });

      test('dispose stops handing refusals to it', () async {
        await repository.dispose();
        repository = SupabaseAuthRepository(
          auth: auth,
          profiles: profiles,
          device: device,
        );

        expect(AccountRefusals.hasHandler, isFalse);
      });
    });

    test('a refused session with the device signed in ends it', () async {
      signedIn();

      expect(
        await repository.endIfRefused(const UnauthenticatedFailure()),
        isTrue,
      );
      expect(device.isGuest, isTrue);
    });
  });

  test('completing the profile marks it and signs in', () async {
    final sessions = <AuthSession>[];
    final profiles = <ClientProfile?>[];
    repository.watchSession().listen(sessions.add);
    repository.watchProfile().listen(profiles.add);
    final profile = ProfileRowMapper.toProfile(_complete)!;

    await repository.completeProfile(fakeAccountId, profile);

    expect(repository.profile, same(profile));
    await pumpEventQueue();
    expect(profiles, [profile]);

    expect(await device.hasCompletedProfile(fakeAccountId), isTrue);
    await pumpEventQueue();
    expect(sessions, [AuthSession.signedIn]);
    expect(repository.session, AuthSession.signedIn);
  });

  test('the account id and the last method', () async {
    expect(repository.currentAccountId(), isNull);
    signedIn();
    expect(repository.currentAccountId(), fakeAccountId);
    await device.saveLastSignInMethod(SignInMethod.google);
    expect(
      await repository.lastSignInMethod(),
      const Success<SignInMethod?>(SignInMethod.google),
    );
  });
}

/// A socket failure without `dart:io`, as the browser reports it.
class SocketExceptionLike implements Exception {
  const SocketExceptionLike();
}
