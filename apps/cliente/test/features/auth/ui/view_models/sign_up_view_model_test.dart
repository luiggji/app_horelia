import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/profile_repository.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

class _FakeProfile extends Fake implements ClientProfile;

void main() {
  late _MockProfileRepository profiles;

  setUpAll(() => registerFallbackValue(_FakeProfile()));

  setUp(() {
    profiles = _MockProfileRepository();
    when(() => profiles.saveProfile(any())).thenAnswer(
      (invocation) async =>
          Success(invocation.positionalArguments.single as ClientProfile),
    );
  });

  SignUpViewModel build() => SignUpViewModel(profiles);

  Future<void> submitValid(SignUpViewModel viewModel) => viewModel.submit(
    name: 'Marina Souza',
    phone: '(43) 99876-5432',
    adult: true,
    marketing: true,
  );

  test('starts with the empty form', () {
    expect(build().state, const SignUpState.initial());
  });

  blocTest<SignUpViewModel, SignUpState>(
    'shows the check only while the full name is valid',
    build: build,
    act: (viewModel) => viewModel
      ..nameChanged('Marina Souza')
      ..nameChanged('Marina'),
    expect: () => const [
      SignUpState.initial(nameValid: true),
      SignUpState.initial(),
    ],
  );

  blocTest<SignUpViewModel, SignUpState>(
    'typing the name clears its error',
    build: build,
    seed: () => const SignUpState.initial(nameError: ValidationReason.required),
    act: (viewModel) => viewModel.nameChanged('Mari'),
    expect: () => const [SignUpState.initial()],
  );

  blocTest<SignUpViewModel, SignUpState>(
    'the name is not checked while saving',
    build: build,
    seed: () => const SignUpState.loading(),
    act: (viewModel) => viewModel.nameChanged('Marina Souza'),
    expect: () => const <SignUpState>[],
  );

  blocTest<SignUpViewModel, SignUpState>(
    'points out every missing field at once',
    build: build,
    act: (viewModel) =>
        viewModel.submit(name: '', phone: '', adult: false, marketing: false),
    expect: () => const [
      SignUpState.initial(
        nameError: ValidationReason.required,
        phoneError: ValidationReason.required,
        adultMissing: true,
      ),
    ],
    verify: (_) => verifyNever(() => profiles.saveProfile(any())),
  );

  blocTest<SignUpViewModel, SignUpState>(
    'asks for the surname and a mobile number',
    build: build,
    act: (viewModel) => viewModel.submit(
      name: 'Marina',
      phone: '(43) 3333-4444',
      adult: true,
      marketing: false,
    ),
    expect: () => [
      isA<SignUpInitial>()
          .having((s) => s.nameError, 'name', ValidationReason.fullNameRequired)
          .having((s) => s.phoneError, 'phone', isNotNull)
          .having((s) => s.adultMissing, 'adult', isFalse),
    ],
  );

  blocTest<SignUpViewModel, SignUpState>(
    'requires the age and terms confirmation',
    build: build,
    act: (viewModel) => viewModel.submit(
      name: 'Marina Souza',
      phone: '(43) 99876-5432',
      adult: false,
      marketing: false,
    ),
    expect: () => const [
      SignUpState.initial(nameValid: true, adultMissing: true),
    ],
  );

  blocTest<SignUpViewModel, SignUpState>(
    'saves the profile with the marketing choice',
    build: build,
    act: submitValid,
    expect: () => const [SignUpState.loading(), SignUpState.success()],
    verify: (_) {
      final saved =
          verify(() => profiles.saveProfile(captureAny())).captured.single
              as ClientProfile;
      expect(saved.name.value, 'Marina Souza');
      expect(saved.phone.e164, '+5543998765432');
      expect(saved.acceptsMarketing, isTrue);
    },
  );

  blocTest<SignUpViewModel, SignUpState>(
    'shows the failure to save, then goes back to the form',
    setUp: () =>
        when(() => profiles.saveProfile(any()))
            .thenAnswer((_) async => const Failure(ServerFailure())),
    build: build,
    act: (viewModel) async {
      await submitValid(viewModel);
      viewModel.reset();
    },
    expect: () => const [
      SignUpState.loading(),
      SignUpState.failure(ServerFailure()),
      SignUpState.initial(),
    ],
  );
}
