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
}
