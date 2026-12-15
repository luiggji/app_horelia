import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_entry_check.dart';
import '../../../../helpers/recording_analytics.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

/// The entry check before the code (spec 010, FR-030, SC-010).
void main() {
  late _MockAuthRepository auth;
  late FakeEntryCheck check;
  late RecordingAnalytics analytics;
  final email =
      (EmailAddress.parse('marina@email.com') as Success<EmailAddress>).value;

  setUpAll(() => registerFallbackValue(email));

  setUp(() {
    auth = _MockAuthRepository();
    check = FakeEntryCheck(next: const Success('turnstile-token'));
    analytics = RecordingAnalytics();
    when(
      () => auth.requestEmailCode(
        any(),
        captchaToken: any(named: 'captchaToken'),
      ),
    ).thenAnswer((_) async => const Success(null));
    when(() => auth.requestEmailCode(any()))
        .thenAnswer((_) async => const Success(null));
  });

  tearDown(() => check.dispose());

  SignInViewModel build() =>
      SignInViewModel(auth, analytics: analytics, check: check);

  blocTest<SignInViewModel, SignInState>(
    '"Conferindo…", then the code with the token',
    build: build,
    act: (viewModel) => viewModel.requestCode('marina@email.com'),
    expect: () => const [
      SignInState.loading(busy: SignInBusy.checking),
      SignInState.loading(busy: SignInBusy.email),
      SignInState.codeSent(email: 'marina@email.com'),
    ],
    verify: (_) {
      verify(
        () => auth.requestEmailCode(email, captchaToken: 'turnstile-token'),
      ).called(1);
      expect(check.calls, 1);
    },
  );

  blocTest<SignInViewModel, SignInState>(
    'a check that fails asks for no code (SC-010)',
    setUp: () => check.next = const Failure(
      ConflictFailure(code: EntryCheckCodes.failed),
    ),
    build: build,
    act: (viewModel) => viewModel.requestCode('marina@email.com'),
    expect: () => const [
      SignInState.loading(busy: SignInBusy.checking),
      SignInState.failure(
        failure: ConflictFailure(code: EntryCheckCodes.failed),
      ),
    ],
    verify: (_) {
      verifyNever(
        () => auth.requestEmailCode(
          any(),
          captchaToken: any(named: 'captchaToken'),
        ),
      );
      verifyNever(() => auth.requestEmailCode(any()));
      expect(analytics.names, ['sign_in_started', 'sign_in_failed']);
    },
  );

  blocTest<SignInViewModel, SignInState>(
    'closing the challenge goes back to the e-mail, with no message',
    setUp: () => check.next = const Failure(
      ConflictFailure(code: EntryCheckCodes.cancelled),
    ),
    build: build,
    act: (viewModel) => viewModel.requestCode('marina@email.com'),
    expect: () => const [
      SignInState.loading(busy: SignInBusy.checking),
      SignInState.initial(),
    ],
  );

  blocTest<SignInViewModel, SignInState>(
    'the Auth refusing the token says the check failed, not the e-mail',
    setUp: () =>
        when(
          () => auth.requestEmailCode(
            any(),
            captchaToken: any(named: 'captchaToken'),
          ),
        ).thenAnswer(
          (_) async => const Failure(
            ServerFailure(code: EntryCheckCodes.refusedByServer),
          ),
        ),
    build: build,
    act: (viewModel) => viewModel.requestCode('marina@email.com'),
    expect: () => const [
      SignInState.loading(busy: SignInBusy.checking),
      SignInState.loading(busy: SignInBusy.email),
      SignInState.failure(
        failure: ServerFailure(code: EntryCheckCodes.refusedByServer),
      ),
    ],
  );

  blocTest<SignInViewModel, SignInState>(
    'a second tap while it checks does nothing (rule 13)',
    setUp: () => check.next = null,
    build: build,
    act: (viewModel) async {
      final first = viewModel.requestCode('marina@email.com');
      await viewModel.requestCode('marina@email.com');
      check.answer(const Success('token'));
      await first;
    },
    expect: () => const [
      SignInState.loading(busy: SignInBusy.checking),
      SignInState.loading(busy: SignInBusy.email),
      SignInState.codeSent(email: 'marina@email.com'),
    ],
    verify: (_) => expect(check.calls, 1),
  );

  blocTest<SignInViewModel, SignInState>(
    'an invalid e-mail does not start the check',
    build: build,
    act: (viewModel) => viewModel.requestCode('marina@'),
    expect: () => const [
      SignInState.invalidEmail(reason: ValidationReason.invalidFormat),
    ],
    verify: (_) => expect(check.calls, 0),
  );

  blocTest<SignInViewModel, SignInState>(
    'without the check in the build, the code goes as before',
    build: () => SignInViewModel(auth, check: FakeEntryCheck(enabled: false)),
    act: (viewModel) => viewModel.requestCode('marina@email.com'),
    expect: () => const [
      SignInState.loading(busy: SignInBusy.email),
      SignInState.codeSent(email: 'marina@email.com'),
    ],
    verify: (_) => verify(() => auth.requestEmailCode(email)).called(1),
  );

  blocTest<SignInViewModel, SignInState>(
    'closed while it checks: nothing more',
    setUp: () => check.next = null,
    build: build,
    act: (viewModel) async {
      final asked = viewModel.requestCode('marina@email.com');
      await viewModel.close();
      check.answer(const Success('token'));
      await asked;
    },
    expect: () => const [SignInState.loading(busy: SignInBusy.checking)],
    verify: (_) => verifyNever(() => auth.requestEmailCode(any())),
  );
}
