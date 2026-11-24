import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/profile_repository.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/recording_analytics.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

class _MockAuthRepository extends Mock implements AuthRepository;

class _FakeProfile extends Fake implements ClientProfile;

void main() {
  late _MockProfileRepository profiles;
  late _MockAuthRepository auth;
  late RecordingAnalytics analytics;

  setUpAll(() => registerFallbackValue(_FakeProfile()));

  setUp(() {
    profiles = _MockProfileRepository();
    auth = _MockAuthRepository();
    analytics = RecordingAnalytics();
    when(() => auth.currentSession())
        .thenAnswer((_) async => const Success(AuthSession.needsProfile));
    when(() => auth.lastSignInMethod())
        .thenAnswer((_) async => const Success(SignInMethod.google));
    when(() => auth.abandonSignUp())
        .thenAnswer((_) async => const Success(null));
    when(() => profiles.getProfile())
        .thenAnswer((_) async => const Success(ClientProfileDraft.empty));
    when(() => profiles.saveProfile(any())).thenAnswer(
      (invocation) async =>
          Success(invocation.positionalArguments.single as ClientProfile),
    );
  });

  SignUpViewModel build() =>
      SignUpViewModel(profiles, auth, analytics: analytics);

  Future<void> submitValid(SignUpViewModel viewModel) =>
      viewModel.submit(name: 'Marina Souza', phone: '(43) 99876-5432');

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
    act: (viewModel) => viewModel.submit(name: '', phone: ''),
    expect: () => const [
      SignUpState.initial(
        nameError: ValidationReason.required,
        phoneError: ValidationReason.required,
      ),
    ],
    verify: (_) => verifyNever(() => profiles.saveProfile(any())),
  );

  blocTest<SignUpViewModel, SignUpState>(
    'asks for the surname and a mobile number',
    build: build,
    act: (viewModel) =>
        viewModel.submit(name: 'Marina', phone: '(43) 3333-4444'),
    expect: () => [
      isA<SignUpInitial>()
          .having((s) => s.nameError, 'name', ValidationReason.fullNameRequired)
          .having((s) => s.phoneError, 'phone', isNotNull),
    ],
  );

  blocTest<SignUpViewModel, SignUpState>(
    'keeps the check on a valid name while the mobile is wrong',
    build: build,
    act: (viewModel) =>
        viewModel.submit(name: 'Marina Souza', phone: '(43) 3333-4444'),
    expect: () => [
      isA<SignUpInitial>()
          .having((s) => s.nameValid, 'name valid', isTrue)
          .having((s) => s.nameError, 'name', isNull)
          .having((s) => s.phoneError, 'phone', isNotNull),
    ],
    verify: (_) => verifyNever(() => profiles.saveProfile(any())),
  );

  blocTest<SignUpViewModel, SignUpState>(
    'a valid name and mobile are enough: saves the profile, without '
    'marketing consent',
    build: build,
    act: submitValid,
    expect: () => const [SignUpState.loading(), SignUpState.success()],
    verify: (_) {
      final saved =
          verify(() => profiles.saveProfile(captureAny())).captured.single
              as ClientProfile;
      expect(saved.name.value, 'Marina Souza');
      expect(saved.phone.e164, '+5543998765432');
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

  group('load', () {
    blocTest<SignUpViewModel, SignUpState>(
      'fills the form with the name Google sent',
      setUp: () => when(() => profiles.getProfile()).thenAnswer(
        (_) async => const Success(ClientProfileDraft(name: 'Marina Souza')),
      ),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        SignUpState.initial(
          draft: ClientProfileDraft(name: 'Marina Souza'),
          nameValid: true,
        ),
      ],
    );

    blocTest<SignUpViewModel, SignUpState>(
      'a single word from the provider shows the error in the field',
      setUp: () => when(() => profiles.getProfile()).thenAnswer(
        (_) async => const Success(ClientProfileDraft(name: 'Marina')),
      ),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        SignUpState.initial(
          draft: ClientProfileDraft(name: 'Marina'),
          nameError: ValidationReason.fullNameRequired,
        ),
      ],
    );

    blocTest<SignUpViewModel, SignUpState>(
      'an empty draft shows no error',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        SignUpState.initial(draft: ClientProfileDraft.empty),
      ],
    );

    blocTest<SignUpViewModel, SignUpState>(
      'a draft that does not load leaves the form empty',
      setUp: () =>
          when(() => profiles.getProfile())
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const <SignUpState>[],
    );

    for (final session in [AuthSession.none, AuthSession.guest]) {
      blocTest<SignUpViewModel, SignUpState>(
        'opened with no session ($session) sends her to the entry',
        setUp: () =>
            when(() => auth.currentSession())
                .thenAnswer((_) async => Success(session)),
        build: build,
        act: (viewModel) => viewModel.load(),
        expect: () => const [SignUpState.noSession()],
        verify: (_) => verifyNever(() => profiles.getProfile()),
      );
    }

    blocTest<SignUpViewModel, SignUpState>(
      'opened with the sign-up done goes to the destination',
      setUp: () =>
          when(() => auth.currentSession())
              .thenAnswer((_) async => const Success(AuthSession.signedIn)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [SignUpState.alreadyComplete()],
    );
  });

  blocTest<SignUpViewModel, SignUpState>(
    'back ends the session of the open sign-up (FR-019)',
    build: build,
    act: (viewModel) => viewModel.leave(),
    expect: () => const [SignUpState.leaving(), SignUpState.left()],
    verify: (_) => verify(() => auth.abandonSignUp()).called(1),
  );

  blocTest<SignUpViewModel, SignUpState>(
    'back while saving does nothing',
    build: build,
    seed: () => const SignUpState.loading(),
    act: (viewModel) => viewModel.leave(),
    expect: () => const <SignUpState>[],
    verify: (_) => verifyNever(() => auth.abandonSignUp()),
  );

  for (final (field, expected) in [
    (
      PersonName.field,
      const SignUpState.initial(nameError: ValidationReason.invalidCharacters),
    ),
    (
      BrazilianMobilePhone.field,
      const SignUpState.initial(
        nameValid: true,
        phoneError: ValidationReason.invalidCharacters,
      ),
    ),
  ]) {
    blocTest<SignUpViewModel, SignUpState>(
      'a refusal of the database for $field goes to the field',
      setUp: () => when(() => profiles.saveProfile(any())).thenAnswer(
        (_) async => Failure(
          ValidationFailure(
            field: field,
            reason: ValidationReason.invalidCharacters,
          ),
        ),
      ),
      build: build,
      act: submitValid,
      expect: () => [const SignUpState.loading(), expected],
    );
  }

  test('a second tap on "Concluir" saves once', () async {
    final answer = Completer<Result<ClientProfile>>();
    when(() => profiles.saveProfile(any())).thenAnswer((_) => answer.future);
    final viewModel = build();
    addTearDown(viewModel.close);

    final first = submitValid(viewModel);
    await submitValid(viewModel);
    answer.complete(Success(_FakeProfile()));
    await first;

    verify(() => profiles.saveProfile(any())).called(1);
  });

  test('records the sign-up with the method only', () async {
    final viewModel = build();
    addTearDown(viewModel.close);

    await submitValid(viewModel);
    await pumpEventQueue();

    expect(analytics.described, ['sign_up_completed {method: google}']);
  });
}
