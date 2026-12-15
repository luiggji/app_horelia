import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/features/security/domain/repositories/second_factor_repository.dart';
import 'package:horelia_negocios/features/security/ui/view_models/enroll_view_model.dart';
import 'package:horelia_negocios/features/security/ui/view_models/second_step_state.dart';
import 'package:horelia_negocios/features/security/ui/view_models/verify_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/test_app.dart';

class _MockRepository extends Mock implements SecondFactorRepository;

const MfaEnrollment _enrollment = MfaEnrollment(
  factorId: 'f1',
  qrCode: 'data:image/svg+xml;utf8,<svg/>',
  secret: 'JBSWY3DPEHPK3PXP',
  uri: 'otpauth://totp/x',
);

const ValidationFailure _wrongFromAuth = ValidationFailure(
  field: 'code',
  reason: ValidationReason.invalidCode,
);

const ConflictFailure _alreadyUsed = ConflictFailure(
  code: NegociosConflictCodes.codeAlreadyUsed,
);

const ConflictFailure _lockedNoTime = ConflictFailure(
  code: ConflictCodes.secondStepLocked,
);

// Spec 010, T075, with the second step checked by the function inside
// horelia_auth: its wrong code (a ValidationFailure) is the wrong code of
// the screen, and a lock with no time still has its sentence.
void main() {
  setUpAll(() => registerFallbackValue(_enrollment));

  late _MockRepository repository;
  setUp(() => repository = _MockRepository());

  blocTest<VerifyViewModel, VerifyState>(
    'asking: the wrong code of horelia_auth, then a lock with no time',
    build: () {
      final answers = <Result<void>>[
        const Failure(_wrongFromAuth),
        const Failure(_lockedNoTime),
      ];
      when(() => repository.verify(any()))
          .thenAnswer((_) async => answers.removeAt(0));
      return VerifyViewModel(repository);
    },
    act: (viewModel) async {
      await viewModel.verify('000000');
      await viewModel.verify('000000');
    },
    expect: () => const [
      VerifyState.checking(VerifyMode.app),
      VerifyState.ready(wrongCode: true),
      VerifyState.checking(VerifyMode.app),
      VerifyState.ready(failure: _lockedNoTime),
    ],
  );

  blocTest<EnrollViewModel, EnrollState>(
    'creating: the wrong code of horelia_auth',
    build: () {
      when(repository.enroll)
          .thenAnswer((_) async => const Success(_enrollment));
      when(() => repository.confirm(any(), any()))
          .thenAnswer((_) async => const Failure(_wrongFromAuth));
      return EnrollViewModel(repository);
    },
    act: (viewModel) async {
      await viewModel.start();
      await viewModel.confirm('000000');
    },
    skip: 2,
    expect: () => const [
      EnrollState.confirming(_enrollment),
      EnrollState.scanning(_enrollment, wrongCode: true),
    ],
  );

  test('a lock with no time has its sentence', () {
    expect(
      failureLine(l10n, _lockedNoTime),
      'Muitas tentativas. Por segurança, espere alguns minutos e tente de '
      'novo.',
    );
  });

  // Finding M2 of the audit: a code that already opened a session.
  blocTest<VerifyViewModel, VerifyState>(
    'asking: a code already used keeps the screen ready, with its sentence',
    build: () {
      when(() => repository.verify(any()))
          .thenAnswer((_) async => const Failure(_alreadyUsed));
      return VerifyViewModel(repository);
    },
    act: (viewModel) => viewModel.verify('123456'),
    expect: () => const [
      VerifyState.checking(VerifyMode.app),
      VerifyState.ready(failure: _alreadyUsed),
    ],
  );

  blocTest<EnrollViewModel, EnrollState>(
    'creating: a code already used asks for the next one',
    build: () {
      when(repository.enroll)
          .thenAnswer((_) async => const Success(_enrollment));
      when(() => repository.confirm(any(), any()))
          .thenAnswer((_) async => const Failure(_alreadyUsed));
      return EnrollViewModel(repository);
    },
    act: (viewModel) async {
      await viewModel.start();
      await viewModel.confirm('123456');
    },
    skip: 2,
    expect: () => const [
      EnrollState.confirming(_enrollment),
      EnrollState.scanning(_enrollment, failure: _alreadyUsed),
    ],
  );

  test('a code already used has its sentence', () {
    expect(
      failureLine(l10n, _alreadyUsed),
      'Este código já foi usado. Espere o próximo aparecer no aplicativo.',
    );
  });

  test('a factor that is not the one of record has its sentence', () {
    expect(
      failureLine(
        l10n,
        const ConflictFailure(code: NegociosConflictCodes.factorNotRegistered),
      ),
      'Este aplicativo autenticador não é o cadastrado na sua conta. Use um '
      'código de recuperação ou fale com a Horélia.',
    );
  });

  test('a session ended by the reset has its sentence', () {
    expect(
      failureLine(
        l10n,
        const ConflictFailure(code: ConflictCodes.sessionEnded),
      ),
      'A sua sessão terminou. Entre de novo para continuar.',
    );
  });
}
