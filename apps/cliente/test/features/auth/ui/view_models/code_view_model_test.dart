import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository auth;
  final email =
      (EmailAddress.parse('marina@email.com') as Success).value as EmailAddress;

  setUp(() {
    auth = _MockAuthRepository();
    when(() => auth.requestEmailCode(email))
        .thenAnswer((_) async => const Success(null));
  });

  CodeViewModel build({Duration resendAfter = const Duration(seconds: 3)}) =>
      CodeViewModel(auth, email: email, resendAfter: resendAfter);

  test('starts waiting for the code, with the whole countdown', () {
    final viewModel = CodeViewModel(auth, email: email);
    expect(viewModel.state, const CodeState.initial(secondsToResend: 45));
    expect(viewModel.email, email);
    addTearDown(viewModel.close);
  });

  test('counts down to zero and stops', () {
    fakeAsync((async) {
      final viewModel = build()..start();
      final seconds = <int>[];
      viewModel.stream.listen((state) => seconds.add(state.secondsToResend));

      async.elapse(const Duration(seconds: 5));

      expect(seconds, [2, 1, 0]);
      unawaited(viewModel.close());
      async.flushMicrotasks();
    });
  });

  test('the countdown keeps the state it is in', () {
    fakeAsync((async) {
      when(() => auth.verifyEmailCode(email, '111111'))
          .thenAnswer((_) async => const Failure(_wrongCode));
      final viewModel = build()..start();
      async.flushMicrotasks();
      unawaited(viewModel.verify('111111'));
      async
        ..flushMicrotasks()
        ..elapse(const Duration(seconds: 1));

      expect(viewModel.state, const CodeState.wrongCode(secondsToResend: 2));
      unawaited(viewModel.close());
      async.flushMicrotasks();
    });
  });

  blocTest<CodeViewModel, CodeState>(
    'the right code goes on to the sign-up the first time',
    setUp: () =>
        when(() => auth.verifyEmailCode(email, '123456'))
            .thenAnswer((_) async => const Success(SignInOutcome.needsProfile)),
    build: build,
    act: (viewModel) => viewModel.verify('123456'),
    expect: () => const [
      CodeState.loading(secondsToResend: 3),
      CodeState.success(needsProfile: true, secondsToResend: 3),
    ],
  );

  blocTest<CodeViewModel, CodeState>(
    'a wrong code shows the error',
    setUp: () =>
        when(() => auth.verifyEmailCode(email, '111111'))
            .thenAnswer((_) async => const Failure(_wrongCode)),
    build: build,
    act: (viewModel) => viewModel.verify('111111'),
    expect: () => const [
      CodeState.loading(secondsToResend: 3),
      CodeState.wrongCode(secondsToResend: 3),
    ],
  );

  blocTest<CodeViewModel, CodeState>(
    'other failures are shown as they are',
    setUp: () =>
        when(() => auth.verifyEmailCode(email, '123456'))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.verify('123456'),
    expect: () => const [
      CodeState.loading(secondsToResend: 3),
      CodeState.failure(failure: NetworkFailure(), secondsToResend: 3),
    ],
  );

  blocTest<CodeViewModel, CodeState>(
    'editing clears the error, and only the error',
    build: build,
    seed: () => const CodeState.wrongCode(secondsToResend: 0),
    act: (viewModel) => viewModel
      ..edit()
      ..edit(),
    expect: () => const [CodeState.initial(secondsToResend: 0)],
  );

  blocTest<CodeViewModel, CodeState>(
    'editing also clears a failure',
    build: build,
    seed: () =>
        const CodeState.failure(failure: NetworkFailure(), secondsToResend: 1),
    act: (viewModel) => viewModel.edit(),
    expect: () => const [CodeState.initial(secondsToResend: 1)],
  );

  blocTest<CodeViewModel, CodeState>(
    'a new code restarts the countdown',
    build: build,
    seed: () => const CodeState.wrongCode(secondsToResend: 0),
    act: (viewModel) => viewModel.resend(),
    expect: () => const [CodeState.initial(secondsToResend: 3)],
    verify: (_) => verify(() => auth.requestEmailCode(email)).called(1),
  );

  blocTest<CodeViewModel, CodeState>(
    'shows a failure to send a new code',
    setUp: () => when(() => auth.requestEmailCode(email)).thenAnswer(
      (_) async =>
          const Failure(ConflictFailure(code: ConflictCodes.rateLimited)),
    ),
    build: build,
    seed: () => const CodeState.initial(secondsToResend: 0),
    act: (viewModel) => viewModel.resend(),
    expect: () => const [
      CodeState.failure(
        failure: ConflictFailure(code: ConflictCodes.rateLimited),
        secondsToResend: 0,
      ),
    ],
  );
}

const _wrongCode = ValidationFailure(
  field: 'code',
  reason: ValidationReason.invalidCode,
);
