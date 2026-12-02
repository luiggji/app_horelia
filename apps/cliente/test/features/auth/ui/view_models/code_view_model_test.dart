import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/recording_analytics.dart';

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
    expect(viewModel.state, const CodeState.initial(secondsToResend: 60));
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

  test('an accepted code stops the countdown: the success comes once', () {
    fakeAsync((async) {
      when(() => auth.verifyEmailCode(email, '123456'))
          .thenAnswer((_) async => const Success(SignInOutcome.needsProfile));
      final viewModel = build()..start();
      final states = <CodeState>[];
      viewModel.stream.listen(states.add);
      unawaited(viewModel.verify('123456'));
      async
        ..flushMicrotasks()
        ..elapse(const Duration(seconds: 5));

      expect(states, const [
        CodeState.loading(secondsToResend: 3),
        CodeState.success(needsProfile: true, secondsToResend: 3),
      ]);
      unawaited(viewModel.close());
      async.flushMicrotasks();
    });
  });

  test('no new code once the code was accepted', () async {
    when(() => auth.verifyEmailCode(email, '123456'))
        .thenAnswer((_) async => const Success(SignInOutcome.needsProfile));
    final viewModel = build();
    addTearDown(viewModel.close);
    await viewModel.verify('123456');

    await viewModel.resend();

    verifyNever(() => auth.requestEmailCode(email));
    expect(viewModel.state, isA<CodeSuccess>());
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

  test('the default wait is the 60 s of the server, counted to zero', () {
    expect(EmailCodePolicy.resendInterval, const Duration(seconds: 60));
    fakeAsync((async) {
      final viewModel = CodeViewModel(auth, email: email)..start();
      async.elapse(const Duration(seconds: 59));
      expect(viewModel.state.secondsToResend, 1);
      async.elapse(const Duration(seconds: 5));
      expect(viewModel.state.secondsToResend, 0);
      unawaited(viewModel.close());
      async.flushMicrotasks();
    });
  });

  group('events without personal data', () {
    late RecordingAnalytics analytics;

    setUp(() => analytics = RecordingAnalytics());

    CodeViewModel tracked() =>
        CodeViewModel(auth, email: email, analytics: analytics);

    test('a new account completes the sign-in as new', () async {
      when(() => auth.verifyEmailCode(email, '123456'))
          .thenAnswer((_) async => const Success(SignInOutcome.needsProfile));
      final viewModel = tracked();
      addTearDown(viewModel.close);

      await viewModel.verify('123456');

      expect(analytics.described, [
        'sign_in_completed {method: email_code, account: new}',
      ]);
    });

    test('an existing account, and a wrong code as invalid_code', () async {
      when(() => auth.verifyEmailCode(email, '123456'))
          .thenAnswer((_) async => const Success(SignInOutcome.signedIn));
      when(() => auth.verifyEmailCode(email, '000000'))
          .thenAnswer((_) async => const Failure(_wrongCode));
      final viewModel = tracked();
      addTearDown(viewModel.close);

      await viewModel.verify('000000');
      await viewModel.verify('123456');

      expect(analytics.described, [
        'sign_in_failed {method: email_code, failure: invalid_code}',
        'sign_in_completed {method: email_code, account: existing}',
      ]);
      expect(analytics.events.toString(), isNot(contains('marina')));
    });

    test('a new code sent is recorded', () async {
      final viewModel = tracked();
      addTearDown(viewModel.close);

      await viewModel.resend();

      expect(analytics.names, ['sign_in_code_requested']);
    });
  });

  blocTest<CodeViewModel, CodeState>(
    'too many attempts while checking is a failure of its own (FR-013)',
    setUp: () => when(() => auth.verifyEmailCode(email, '123456')).thenAnswer(
      (_) async =>
          const Failure(ConflictFailure(code: ConflictCodes.rateLimited)),
    ),
    build: build,
    act: (viewModel) => viewModel.verify('123456'),
    expect: () => const [
      CodeState.loading(secondsToResend: 3),
      CodeState.failure(
        failure: ConflictFailure(code: ConflictCodes.rateLimited),
        secondsToResend: 3,
      ),
    ],
  );

  blocTest<CodeViewModel, CodeState>(
    'only six numbers are checked',
    build: build,
    act: (viewModel) async {
      await viewModel.verify('12345');
      await viewModel.verify('12345a');
      await viewModel.verify('1234567');
    },
    expect: () => const <CodeState>[],
    verify: (_) => verifyNever(() => auth.verifyEmailCode(email, any())),
  );

  test('a second tap while checking checks once', () async {
    final answer = Completer<Result<SignInOutcome>>();
    when(() => auth.verifyEmailCode(email, '123456'))
        .thenAnswer((_) => answer.future);
    final viewModel = build();
    addTearDown(viewModel.close);

    final first = viewModel.verify('123456');
    await viewModel.verify('123456');
    answer.complete(const Success(SignInOutcome.signedIn));
    await first;

    verify(() => auth.verifyEmailCode(email, '123456')).called(1);
    await viewModel.verify('123456');
    verifyNever(() => auth.verifyEmailCode(email, '123456'));
  });

  test('a second tap on "enviar um código novo" sends once', () async {
    final answer = Completer<Result<void>>();
    when(() => auth.requestEmailCode(email)).thenAnswer((_) => answer.future);
    final viewModel = build();
    addTearDown(viewModel.close);

    final first = viewModel.resend();
    await viewModel.resend();
    answer.complete(const Success(null));
    await first;

    verify(() => auth.requestEmailCode(email)).called(1);
  });
}

const _wrongCode = ValidationFailure(
  field: 'code',
  reason: ValidationReason.invalidCode,
);
