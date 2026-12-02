import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_cliente/features/splash/domain/use_cases/get_start_destination.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockAccountRepository extends Mock implements AccountRepository;

void main() {
  late _MockAuthRepository auth;

  setUp(() => auth = _MockAuthRepository());

  void session(Result<AuthSession> result) =>
      when(() => auth.currentSession()).thenAnswer((_) async => result);

  test('opens the entry screen when nobody is in yet', () async {
    session(const Success(AuthSession.none));
    expect(
      await GetStartDestination(auth)(),
      const Success(StartDestination.entry),
    );
  });

  test('goes to the Início tab for a guest or a signed-in client', () async {
    for (final value in [AuthSession.guest, AuthSession.signedIn]) {
      session(Success(value));
      expect(
        await GetStartDestination(auth)(),
        const Success(StartDestination.home),
      );
    }
  });

  test('reopens the sign-up for an account that did not finish it', () async {
    session(const Success(AuthSession.needsProfile));
    expect(
      await GetStartDestination(auth)(),
      const Success(StartDestination.signUp),
    );
  });

  test('passes the failure on', () async {
    session(const Failure(NetworkFailure()));
    expect(
      await GetStartDestination(auth)(),
      const Failure<StartDestination>(NetworkFailure()),
    );
  });

  group('the name of a client reopening the app (research R17)', () {
    late _MockAccountRepository account;

    setUp(() => account = _MockAccountRepository());

    test('reads her account before Início, so it greets her by name', () async {
      session(const Success(AuthSession.signedIn));
      when(() => account.getAccount())
          .thenAnswer((_) async => const Failure(NetworkFailure()));

      expect(
        await GetStartDestination(auth, account)(),
        const Success(StartDestination.home),
      );
      verify(() => account.getAccount()).called(1);
    });

    test('asks nothing for a guest, the entry or the sign-up', () async {
      for (final value in [
        AuthSession.guest,
        AuthSession.none,
        AuthSession.needsProfile,
      ]) {
        session(Success(value));
        await GetStartDestination(auth, account)();
      }
      verifyNever(() => account.getAccount());
    });

    test('does not wait for a server that does not answer', () async {
      session(const Success(AuthSession.signedIn));
      final never = Completer<Result<Account>>();
      when(() => account.getAccount()).thenAnswer((_) => never.future);

      final destination = await GetStartDestination(
        auth,
        account,
        const Duration(milliseconds: 10),
      )().timeout(const Duration(seconds: 5));

      expect(destination, const Success(StartDestination.home));
    });
  });
}
