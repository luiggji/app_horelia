import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_entry_check.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

/// A new code also goes through the entry check (spec 010, FR-030).
void main() {
  late _MockAuthRepository auth;
  late FakeEntryCheck check;
  final email =
      (EmailAddress.parse('marina@email.com') as Success<EmailAddress>).value;

  setUpAll(() => registerFallbackValue(email));

  setUp(() {
    auth = _MockAuthRepository();
    check = FakeEntryCheck(next: const Success('turnstile-token'));
    when(() => auth.requestEmailCode(email, captchaToken: 'turnstile-token'))
        .thenAnswer((_) async => const Success(null));
  });

  tearDown(() => check.dispose());

  CodeViewModel build() => CodeViewModel(
    auth,
    email: email,
    check: check,
    resendAfter: const Duration(seconds: 3),
  );

  blocTest<CodeViewModel, CodeState>(
    'the new code goes with a new token',
    build: build,
    seed: () => const CodeState.initial(secondsToResend: 0),
    act: (viewModel) => viewModel.resend(),
    expect: () => const [CodeState.initial(secondsToResend: 3)],
    verify: (_) {
      verify(
        () => auth.requestEmailCode(email, captchaToken: 'turnstile-token'),
      ).called(1);
      expect(check.calls, 1);
    },
  );

  blocTest<CodeViewModel, CodeState>(
    'a check that fails asks for no code and says so',
    setUp: () => check.next = const Failure(
      ConflictFailure(code: EntryCheckCodes.failed),
    ),
    build: build,
    seed: () => const CodeState.initial(secondsToResend: 0),
    act: (viewModel) => viewModel.resend(),
    expect: () => const [
      CodeState.failure(
        failure: ConflictFailure(code: EntryCheckCodes.failed),
        secondsToResend: 0,
      ),
    ],
    verify: (_) => verifyNever(
      () => auth.requestEmailCode(
        any(),
        captchaToken: any(named: 'captchaToken'),
      ),
    ),
  );

  blocTest<CodeViewModel, CodeState>(
    'closing the challenge changes nothing, and a new tap works',
    setUp: () => check.next = const Failure(
      ConflictFailure(code: EntryCheckCodes.cancelled),
    ),
    build: build,
    seed: () => const CodeState.initial(secondsToResend: 0),
    act: (viewModel) async {
      await viewModel.resend();
      check.next = const Success('turnstile-token');
      await viewModel.resend();
    },
    expect: () => const [CodeState.initial(secondsToResend: 3)],
    verify: (_) => expect(check.calls, 2),
  );

  blocTest<CodeViewModel, CodeState>(
    'without the check in the build, as before',
    setUp: () =>
        when(() => auth.requestEmailCode(email))
            .thenAnswer((_) async => const Success(null)),
    build: () => CodeViewModel(
      auth,
      email: email,
      check: FakeEntryCheck(enabled: false, next: const Success(null)),
      resendAfter: const Duration(seconds: 3),
    ),
    seed: () => const CodeState.initial(secondsToResend: 0),
    act: (viewModel) => viewModel.resend(),
    expect: () => const [CodeState.initial(secondsToResend: 3)],
    verify: (_) => verify(() => auth.requestEmailCode(email)).called(1),
  );
}
