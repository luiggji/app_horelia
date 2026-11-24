import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_cliente/features/splash/domain/use_cases/get_start_destination.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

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
}
