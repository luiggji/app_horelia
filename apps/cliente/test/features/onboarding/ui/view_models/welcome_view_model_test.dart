import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/onboarding/ui/view_models/welcome_state.dart';
import 'package:horelia_cliente/features/onboarding/ui/view_models/welcome_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository auth;

  setUp(() => auth = _MockAuthRepository());

  test('starts waiting', () {
    expect(WelcomeViewModel(auth).state, const WelcomeState.initial());
  });

  blocTest<WelcomeViewModel, WelcomeState>(
    'goes on as a guest',
    setUp: () =>
        when(() => auth.continueAsGuest())
            .thenAnswer((_) async => const Success(null)),
    build: () => WelcomeViewModel(auth),
    act: (viewModel) => viewModel.continueAsGuest(),
    expect: () => const [WelcomeState.loading(), WelcomeState.success()],
  );

  blocTest<WelcomeViewModel, WelcomeState>(
    'shows the failure',
    setUp: () =>
        when(() => auth.continueAsGuest())
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: () => WelcomeViewModel(auth),
    act: (viewModel) => viewModel.continueAsGuest(),
    expect: () => const [
      WelcomeState.loading(),
      WelcomeState.failure(NetworkFailure()),
    ],
  );
}
