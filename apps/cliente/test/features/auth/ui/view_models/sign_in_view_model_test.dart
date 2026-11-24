import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/recording_analytics.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository auth;

  setUpAll(
    () => registerFallbackValue(
      (EmailAddress.parse('fallback@email.com') as Success<EmailAddress>).value,
    ),
  );

  setUp(() {
    auth = _MockAuthRepository();
    when(() => auth.lastSignInMethod())
        .thenAnswer((_) async => const Success(SignInMethod.google));
    when(() => auth.currentSession())
        .thenAnswer((_) async => const Success(AuthSession.guest));
    when(() => auth.requestEmailCode(any()))
        .thenAnswer((_) async => const Success(null));
  });

  SignInViewModel build() => SignInViewModel(auth);

  test('starts waiting, with no last method', () {
    expect(build().state, const SignInState.initial());
  });

  blocTest<SignInViewModel, SignInState>(
    'loads the last method for the badge',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [SignInState.initial(lastMethod: SignInMethod.google)],
  );

  blocTest<SignInViewModel, SignInState>(
    'keeps what the client did while the last method loads',
    build: build,
    seed: () =>
        const SignInState.invalidEmail(reason: ValidationReason.required),
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      SignInState.invalidEmail(
        reason: ValidationReason.required,
        lastMethod: SignInMethod.google,
      ),
    ],
  );

  blocTest<SignInViewModel, SignInState>(
    'ignores a failure to read the last method',
    setUp: () =>
        when(() => auth.lastSignInMethod())
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const <SignInState>[],
  );

  group('Google and Apple', () {
    blocTest<SignInViewModel, SignInState>(
      'closing the window goes back to the choice, with no message',
      setUp: () =>
          when(() => auth.signInWithGoogle())
              .thenAnswer((_) async => const Success(SignInOutcome.cancelled)),
      build: build,
      seed: () => const SignInState.initial(lastMethod: SignInMethod.google),
      act: (viewModel) => viewModel.signInWithGoogle(),
      expect: () => const [
        SignInState.loading(
          busy: SignInBusy.google,
          lastMethod: SignInMethod.google,
        ),
        SignInState.initial(lastMethod: SignInMethod.google),
      ],
    );

    blocTest<SignInViewModel, SignInState>(
      'Google goes on to the sign-up the first time',
      setUp: () => when(() => auth.signInWithGoogle())
          .thenAnswer((_) async => const Success(SignInOutcome.needsProfile)),
      build: build,
      act: (viewModel) => viewModel.signInWithGoogle(),
      expect: () => const [
        SignInState.loading(busy: SignInBusy.google),
        SignInState.success(needsProfile: true),
      ],
    );

    blocTest<SignInViewModel, SignInState>(
      'Apple signs in straight away with a profile',
      setUp: () =>
          when(() => auth.signInWithApple())
              .thenAnswer((_) async => const Success(SignInOutcome.signedIn)),
      build: build,
      seed: () => const SignInState.initial(lastMethod: SignInMethod.apple),
      act: (viewModel) => viewModel.signInWithApple(),
      expect: () => const [
        SignInState.loading(
          busy: SignInBusy.apple,
          lastMethod: SignInMethod.apple,
        ),
        SignInState.success(
          needsProfile: false,
          lastMethod: SignInMethod.apple,
        ),
      ],
    );

    blocTest<SignInViewModel, SignInState>(
      'shows the failure',
      setUp: () =>
          when(() => auth.signInWithGoogle())
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.signInWithGoogle(),
      expect: () => const [
        SignInState.loading(busy: SignInBusy.google),
        SignInState.failure(failure: NetworkFailure()),
      ],
    );
  });

  group('code by e-mail', () {
    blocTest<SignInViewModel, SignInState>(
      'asks for the e-mail when it is empty',
      build: build,
      act: (viewModel) => viewModel.requestCode('  '),
      expect: () => const [
        SignInState.invalidEmail(reason: ValidationReason.required),
      ],
      verify: (_) => verifyNever(() => auth.requestEmailCode(any())),
    );

    blocTest<SignInViewModel, SignInState>(
      'points out an incomplete e-mail',
      build: build,
      act: (viewModel) => viewModel.requestCode('marina@'),
      expect: () => [isA<SignInInvalidEmail>()],
    );

    blocTest<SignInViewModel, SignInState>(
      'sends the code to the e-mail, trimmed and in lowercase',
      build: build,
      act: (viewModel) => viewModel.requestCode(' Marina@Email.com '),
      expect: () => const [
        SignInState.loading(busy: SignInBusy.email),
        SignInState.codeSent(email: 'marina@email.com'),
      ],
    );

    for (final (name, failure) in const <(String, AppFailure)>[
      ('a limit on codes', ConflictFailure(code: ConflictCodes.rateLimited)),
      ('a failure of the e-mail service', ServerFailure(code: 'smtp')),
    ]) {
      blocTest<SignInViewModel, SignInState>(
        '$name says the code did not leave, never that it was sent',
        setUp: () =>
            when(() => auth.requestEmailCode(any()))
                .thenAnswer((_) async => Failure(failure)),
        build: build,
        act: (viewModel) => viewModel.requestCode('marina@email.com'),
        expect: () => const [
          SignInState.loading(busy: SignInBusy.email),
          SignInState.codeNotSent(),
        ],
      );
    }

    blocTest<SignInViewModel, SignInState>(
      'no connection keeps the failure, for the e-mail to stay',
      setUp: () =>
          when(() => auth.requestEmailCode(any()))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.requestCode('marina@email.com'),
      expect: () => const [
        SignInState.loading(busy: SignInBusy.email),
        SignInState.failure(failure: NetworkFailure()),
      ],
    );

    test('a second tap on "Receber código" sends once', () async {
      final answer = Completer<Result<void>>();
      when(() => auth.requestEmailCode(any())).thenAnswer((_) => answer.future);
      final viewModel = build();
      addTearDown(viewModel.close);

      final first = viewModel.requestCode('marina@email.com');
      await viewModel.requestCode('marina@email.com');
      answer.complete(const Success(null));
      await first;

      verify(() => auth.requestEmailCode(any())).called(1);
    });
  });

  test('a second tap on Google signs in once', () async {
    final answer = Completer<Result<SignInOutcome>>();
    when(() => auth.signInWithGoogle()).thenAnswer((_) => answer.future);
    final viewModel = build();
    addTearDown(viewModel.close);

    final first = viewModel.signInWithGoogle();
    await viewModel.signInWithGoogle();
    await viewModel.continueAsGuest();
    answer.complete(const Success(SignInOutcome.signedIn));
    await first;

    verify(() => auth.signInWithGoogle()).called(1);
    verifyNever(() => auth.continueAsGuest());
  });

  blocTest<SignInViewModel, SignInState>(
    'opened with an account signed in, sends her to Início',
    setUp: () =>
        when(() => auth.currentSession())
            .thenAnswer((_) async => const Success(AuthSession.signedIn)),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [SignInState.alreadySignedIn()],
    verify: (_) => verifyNever(() => auth.lastSignInMethod()),
  );

  blocTest<SignInViewModel, SignInState>(
    'an open sign-up still shows the entry, with the badge',
    setUp: () =>
        when(() => auth.currentSession())
            .thenAnswer((_) async => const Success(AuthSession.needsProfile)),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [SignInState.initial(lastMethod: SignInMethod.google)],
  );

  group('funnel events, with the method only', () {
    late RecordingAnalytics analytics;

    setUp(() => analytics = RecordingAnalytics());

    SignInViewModel tracked() => SignInViewModel(auth, analytics: analytics);

    test('asking for the code', () async {
      final viewModel = tracked();
      addTearDown(viewModel.close);

      await viewModel.requestCode('marina@email.com');

      expect(analytics.described, [
        'sign_in_started {method: email_code}',
        'sign_in_code_requested {method: email_code}',
      ]);
      expect(analytics.described.join(), isNot(contains('marina')));
    });

    test('a code that did not leave', () async {
      when(() => auth.requestEmailCode(any())).thenAnswer(
        (_) async =>
            const Failure(ConflictFailure(code: ConflictCodes.rateLimited)),
      );
      final viewModel = tracked();
      addTearDown(viewModel.close);

      await viewModel.requestCode('marina@email.com');

      expect(
        analytics.described.last,
        'sign_in_failed {method: email_code, '
        'failure: rate_limited}',
      );
    });

    test(
      'Google: completed, failed, and a closed window is no failure',
      () async {
        final viewModel = tracked();
        addTearDown(viewModel.close);

        when(() => auth.signInWithGoogle())
            .thenAnswer((_) async => const Success(SignInOutcome.needsProfile));
        await viewModel.signInWithGoogle();
        viewModel.reset();
        when(() => auth.signInWithGoogle()).thenAnswer(
          (_) async => const Failure(
            ConflictFailure(code: ConflictCodes.providerUnavailable),
          ),
        );
        await viewModel.signInWithGoogle();
        viewModel.reset();
        when(() => auth.signInWithGoogle())
            .thenAnswer((_) async => const Success(SignInOutcome.cancelled));
        await viewModel.signInWithGoogle();

        expect(analytics.described, [
          'sign_in_started {method: google}',
          'sign_in_completed {method: google, account: new}',
          'sign_in_started {method: google}',
          'sign_in_failed {method: google, failure: provider_unavailable}',
          'sign_in_started {method: google}',
        ]);
      },
    );
  });

  blocTest<SignInViewModel, SignInState>(
    'goes back to waiting, keeping the last method',
    build: build,
    seed: () => const SignInState.codeSent(
      email: 'marina@email.com',
      lastMethod: SignInMethod.emailCode,
    ),
    act: (viewModel) => viewModel.reset(),
    expect: () => const [
      SignInState.initial(lastMethod: SignInMethod.emailCode),
    ],
  );

  group('continuar como convidada', () {
    blocTest<SignInViewModel, SignInState>(
      'starts the guest session, keeping the last method',
      setUp: () =>
          when(() => auth.continueAsGuest())
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => const SignInState.initial(lastMethod: SignInMethod.apple),
      act: (viewModel) => viewModel.continueAsGuest(),
      expect: () => const [
        SignInState.loading(
          busy: SignInBusy.guest,
          lastMethod: SignInMethod.apple,
        ),
        SignInState.guest(lastMethod: SignInMethod.apple),
      ],
    );

    blocTest<SignInViewModel, SignInState>(
      'shows why the guest session did not start',
      setUp: () =>
          when(() => auth.continueAsGuest())
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.continueAsGuest(),
      expect: () => const [
        SignInState.loading(busy: SignInBusy.guest),
        SignInState.failure(failure: NetworkFailure()),
      ],
    );

    blocTest<SignInViewModel, SignInState>(
      'does nothing once the screen is gone',
      setUp: () =>
          when(() => auth.continueAsGuest())
              .thenAnswer((_) async => const Success(null)),
      build: build,
      act: (viewModel) {
        final pending = viewModel.continueAsGuest();
        unawaited(viewModel.close());
        return pending;
      },
      expect: () => const [SignInState.loading(busy: SignInBusy.guest)],
    );
  });
}
