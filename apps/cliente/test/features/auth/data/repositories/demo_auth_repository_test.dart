import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_account.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/features/auth/data/repositories/demo_auth_repository.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:horelia_core/horelia_core.dart';

T _valueOf<T>(Result<T> result) => (result as Success<T>).value;

void main() {
  late DemoController demo;
  late DemoAuthRepository repository;
  final email = _valueOf(EmailAddress.parse(DemoData.email));

  setUp(() {
    demo = DemoController(latency: Duration.zero);
    repository = DemoAuthRepository(demo);
  });

  tearDown(() => demo.dispose());

  test('starts with nobody in and no last method', () async {
    expect(await repository.currentSession(), const Success(AuthSession.none));
    expect(
      await repository.lastSignInMethod(),
      const Success<SignInMethod?>(null),
    );
  });

  test('the demonstration code signs in and asks for the profile', () async {
    expect(await repository.requestEmailCode(email), isA<Success<void>>());
    expect(demo.memory(DemoAccount.new).email, DemoData.email);

    expect(
      await repository.verifyEmailCode(email, DemoData.signInCode),
      const Success(SignInOutcome.needsProfile),
    );
    expect(
      await repository.lastSignInMethod(),
      const Success<SignInMethod?>(SignInMethod.emailCode),
    );
    expect(demo.session.value, DemoSession.none);
  });

  test('any other code is wrong', () async {
    expect(
      await repository.verifyEmailCode(email, '111111'),
      const Failure<SignInOutcome>(
        ValidationFailure(field: 'code', reason: ValidationReason.invalidCode),
      ),
    );
  });

  test('with a profile already saved, signs in straight away', () async {
    demo.memory(DemoAccount.new).profile = ClientProfile(
      name: _valueOf(PersonName.parse(DemoData.fullName)),
      phone: _valueOf(BrazilianMobilePhone.parse(DemoData.phone)),
    );

    expect(
      await repository.signInWithGoogle(),
      const Success(SignInOutcome.signedIn),
    );
    expect(demo.session.value, DemoSession.signedIn);
    expect(
      await repository.currentSession(),
      const Success(AuthSession.signedIn),
    );
  });

  test('Google and Apple remember the method', () async {
    expect(
      await repository.signInWithApple(),
      const Success(SignInOutcome.needsProfile),
    );
    expect(
      await repository.lastSignInMethod(),
      const Success<SignInMethod?>(SignInMethod.apple),
    );
    await repository.signInWithGoogle();
    expect(
      await repository.lastSignInMethod(),
      const Success<SignInMethod?>(SignInMethod.google),
    );
  });

  test('continues as a guest', () async {
    await repository.continueAsGuest();
    expect(await repository.currentSession(), const Success(AuthSession.guest));
  });

  test('follows the scenario of the demonstration panel', () async {
    demo.scenario.value = DemoScenario.offline;
    expect(
      await repository.verifyEmailCode(email, DemoData.signInCode),
      const Failure<SignInOutcome>(NetworkFailure()),
    );
    expect(demo.session.value, DemoSession.none);
  });

  test('goes on as a guest at once, with no wait and in any scenario', () {
    final slow = DemoController(latency: const Duration(minutes: 1))
      ..scenario.value = DemoScenario.offline;
    addTearDown(slow.dispose);
    Result<void>? result;

    // Nothing is asked of a server: the session changes on the spot and the
    // answer is there before any timer could run.
    fakeAsync((async) {
      unawaited(
        DemoAuthRepository(slow).continueAsGuest().then((r) => result = r),
      );
      expect(slow.session.value, DemoSession.guest);
      async.flushMicrotasks();
      expect(result, isA<Success<void>>());
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('tells whoever watches about each change of session', () async {
    final seen = <AuthSession>[];
    final watching = repository.watchSession().listen(seen.add);

    await repository.continueAsGuest();
    demo.session.value = DemoSession.signedIn;
    demo.session.value = DemoSession.none;
    await pumpEventQueue();
    await watching.cancel();
    demo.session.value = DemoSession.guest;
    await pumpEventQueue();

    expect(seen, [AuthSession.guest, AuthSession.signedIn, AuthSession.none]);
  });
}
