import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/data/services/device_entry_store.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/profile/data/repositories/supabase_account_repository.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../helpers/fake_account_services.dart';
import '../../../../helpers/fake_supabase.dart';

T _valueOf<T>(Result<T> result) => (result as Success<T>).value;

void main() {
  late FakeAccountServices services;
  late SupabaseAccountRepository repository;

  setUp(() async {
    services = await FakeAccountServices.create();
    repository = SupabaseAccountRepository(
      auth: services.auth,
      session: services.session,
      profiles: services.profiles,
    );
  });

  tearDown(() => services.dispose());

  void updates(Object answer) => when(
    () => services.profiles.updateOwn(
      any(),
      fullName: any(named: 'fullName'),
      phoneE164: any(named: 'phoneE164'),
    ),
  ).thenAnswer((_) async => answer as Map<String, dynamic>);

  group('getAccount', () {
    test('a guest gets UnauthenticatedFailure', () async {
      expect(
        await repository.getAccount(),
        const Failure<Account>(UnauthenticatedFailure()),
      );
    });

    test('an open sign-up counts as a guest', () async {
      services
        ..signIn()
        ..profileRow({'full_name': 'Ana', 'phone_e164': null});

      expect(
        await repository.getAccount(),
        const Failure<Account>(UnauthenticatedFailure()),
      );
      // Nothing ended: she finishes the sign-up.
      expect(services.current, isNotNull);
    });

    test('the profile, the e-mail and the ways in from Auth', () async {
      services
        ..signIn(userJson(providers: ['email', 'google']))
        ..profileRow(completeRow);

      final account = _valueOf(await repository.getAccount());

      expect(account.name.value, 'Ana Souza');
      expect(account.phone.e164, '+5543999998888');
      expect(account.email, fakeEmail);
      expect(account.signInMethods, {
        SignInMethod.emailCode,
        SignInMethod.google,
      });
      expect(services.session.profile?.name.value, 'Ana Souza');
    });

    test('a deleted account ends the session', () async {
      services.signIn();
      when(() => services.profiles.readOwn(any())).thenThrow(
        const PostgrestException(message: 'account_deleted', code: 'P0001'),
      );

      final result = await repository.getAccount();

      expect(
        (result as Failure).failure,
        const ConflictFailure(code: ConflictCodes.accountDeleted),
      );
      expect(services.current, isNull);
    });
  });

  group('updateAccount', () {
    final name = _valueOf(PersonName.parse('Ana Lima'));
    final phone = _valueOf(BrazilianMobilePhone.parse('43 98888-7777'));

    test('saves and updates the memory Início and Perfil read', () async {
      services.signIn();
      updates({'full_name': 'Ana Lima', 'phone_e164': '+5543988887777'});

      final account = _valueOf(
        await repository.updateAccount(name: name, phone: phone),
      );

      expect(account.name, name);
      expect(services.session.profile?.phone, phone);
      verify(
        () => services.profiles.updateOwn(
          fakeAccountId,
          fullName: 'Ana Lima',
          phoneE164: '+5543988887777',
        ),
      ).called(1);
    });

    test('a refused mobile is an error in its field', () async {
      services.signIn();
      when(
        () => services.profiles.updateOwn(
          any(),
          fullName: any(named: 'fullName'),
          phoneE164: any(named: 'phoneE164'),
        ),
      ).thenThrow(
        const PostgrestException(message: 'invalid_phone', code: 'P0001'),
      );

      final result = await repository.updateAccount(name: name, phone: phone);

      expect(
        (result as Failure).failure,
        isA<ValidationFailure>().having(
          (f) => f.field,
          'field',
          BrazilianMobilePhone.field,
        ),
      );
    });

    test('an answer without a complete profile is a failure', () async {
      services.signIn();
      updates({'full_name': null, 'phone_e164': null});

      final result = await repository.updateAccount(name: name, phone: phone);

      expect((result as Failure).failure, isA<ServerFailure>());
    });

    test('a guest cannot save', () async {
      expect(
        await repository.updateAccount(name: name, phone: phone),
        const Failure<Account>(UnauthenticatedFailure()),
      );
    });
  });

  group('deletionSummary', () {
    test('reads the summary with the e-mail of the account', () async {
      services.signIn();
      when(() => services.profiles.accountDeletionSummary()).thenAnswer(
        (_) async => {
          'first_name': 'Ana',
          'upcoming_appointments': 0,
          'blocking_establishments': ['Studio Bela'],
          'drafts_to_close': <String>[],
        },
      );

      expect(
        _valueOf(await repository.deletionSummary()),
        const AccountDeletionSummary(
          firstName: 'Ana',
          upcomingAppointments: 0,
          email: fakeEmail,
          blockingEstablishments: ['Studio Bela'],
        ),
      );
    });

    test('an answer of another shape is a failure, not a crash', () async {
      services.signIn();
      when(() => services.profiles.accountDeletionSummary())
          .thenAnswer((_) async => 'nope');

      final result = await repository.deletionSummary();

      expect((result as Failure).failure, isA<UnexpectedFailure>());
    });

    test('a guest has nothing to delete', () async {
      expect(
        await repository.deletionSummary(),
        const Failure<AccountDeletionSummary>(UnauthenticatedFailure()),
      );
    });
  });

  group('requestDeletionCode', () {
    test('sends the code to the e-mail without creating an account', () async {
      services.signIn();
      when(() => services.auth.sendEmailCode(fakeEmail, createUser: false))
          .thenAnswer((_) async {});

      expect(await repository.requestDeletionCode(), const Success<void>(null));
    });

    test('a guest gets UnauthenticatedFailure', () async {
      expect(
        await repository.requestDeletionCode(),
        const Failure<void>(UnauthenticatedFailure()),
      );
    });

    test('a rate limit comes as a conflict', () async {
      services.signIn();
      when(() => services.auth.sendEmailCode(fakeEmail, createUser: false))
          .thenThrow(const AuthApiException('x', statusCode: '429'));

      expect(
        await repository.requestDeletionCode(),
        const Failure<void>(ConflictFailure(code: ConflictCodes.rateLimited)),
      );
    });
  });

  group('deleteAccount', () {
    void codeChecks() => when(
      () => services.auth.verifyEmailCode(email: fakeEmail, code: '123456'),
    ).thenAnswer((_) async => AuthResponse(session: services.current));

    test('checks the code, deletes and clears the device', () async {
      services.signIn();
      await services.device.saveLastSignInMethod(SignInMethod.emailCode);
      await services.device.markCompletedProfile(fakeAccountId);
      codeChecks();
      when(() => services.profiles.deleteMyAccount())
          .thenAnswer((_) async => {'deleted_at': '2026-11-24T12:00:00Z'});

      expect(
        await repository.deleteAccount(code: '123456'),
        const Success(AccountDeletion.deleted),
      );

      expect(services.current, isNull);
      expect(services.device.lastSignInMethod, isNull);
      expect(await services.device.hasCompletedProfile(fakeAccountId), isFalse);
      expect(
        services.secure.containsKey(DeviceEntryStore.completedProfileKey),
        isFalse,
      );
    });

    test('a wrong code deletes nothing', () async {
      services.signIn();
      when(
        () => services.auth.verifyEmailCode(email: fakeEmail, code: '000000'),
      ).thenThrow(const AuthApiException('x', code: 'otp_expired'));

      expect(
        await repository.deleteAccount(code: '000000'),
        const Failure<AccountDeletion>(
          ValidationFailure(
            field: 'code',
            reason: ValidationReason.invalidCode,
          ),
        ),
      );
      verifyNever(() => services.profiles.deleteMyAccount());
      expect(services.current, isNotNull);
    });

    test('the refusals of the database keep the session', () async {
      for (final code in [
        ConflictCodes.soleOwner,
        ConflictCodes.reauthenticationRequired,
      ]) {
        services.signIn();
        codeChecks();
        when(() => services.profiles.deleteMyAccount())
            .thenThrow(PostgrestException(message: code, code: 'P0001'));

        expect(
          await repository.deleteAccount(code: '123456'),
          Failure<AccountDeletion>(ConflictFailure(code: code)),
        );
        expect(services.current, isNotNull, reason: code);
      }
    });

    test('no connection deletes nothing', () async {
      services.signIn();
      codeChecks();
      when(() => services.profiles.deleteMyAccount())
          .thenThrow(AuthRetryableFetchException(message: 'offline'));

      final result = await repository.deleteAccount(code: '123456');

      expect((result as Failure).failure, isA<NetworkFailure>());
      expect(services.current, isNotNull);
    });

    test('a guest cannot delete', () async {
      expect(
        await repository.deleteAccount(code: '123456'),
        const Failure<AccountDeletion>(UnauthenticatedFailure()),
      );
    });
  });

  group('requestDataCopy', () {
    test('asks for the copy and reads the answer', () async {
      services.signIn();
      when(() => services.profiles.requestDataCopy()).thenAnswer(
        (_) async => {
          'requested_at': '2026-11-24T12:00:00-03:00',
          'already_requested': true,
        },
      );

      expect(
        _valueOf(await repository.requestDataCopy()),
        DataCopyRequest(
          requestedAt: DateTime.utc(2026, 11, 24, 15),
          alreadyRequested: true,
        ),
      );
    });

    test('a guest cannot ask', () async {
      expect(
        await repository.requestDataCopy(),
        const Failure<DataCopyRequest>(UnauthenticatedFailure()),
      );
    });

    test('a deleted account ends the session', () async {
      services.signIn();
      when(() => services.profiles.requestDataCopy()).thenThrow(
        const PostgrestException(message: 'account_deleted', code: 'P0001'),
      );

      final result = await repository.requestDataCopy();

      expect(
        (result as Failure).failure,
        const ConflictFailure(code: ConflictCodes.accountDeleted),
      );
      expect(services.current, isNull);
    });
  });
}
