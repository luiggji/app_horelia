import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_cliente/features/splash/domain/use_cases/get_start_destination.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_state.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetStartDestination extends Mock implements GetStartDestination;

void main() {
  late _MockGetStartDestination getStartDestination;

  setUp(() {
    getStartDestination = _MockGetStartDestination();
    when(() => getStartDestination())
        .thenAnswer((_) async => const Success(StartDestination.home));
  });

  SplashViewModel build({Duration minimumDisplay = Duration.zero}) =>
      SplashViewModel(
        getStartDestination: getStartDestination,
        minimumDisplay: minimumDisplay,
      );

  test('starts in the initial state', () {
    expect(build().state, const SplashState.initial());
  });

  blocTest<SplashViewModel, SplashState>(
    'shows the splash, then goes to the destination',
    build: build,
    act: (cubit) => cubit.start(),
    expect: () => const [
      SplashState.loading(),
      SplashState.success(StartDestination.home),
    ],
  );

  blocTest<SplashViewModel, SplashState>(
    'shows the failure when the app cannot get ready',
    setUp: () =>
        when(() => getStartDestination())
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (cubit) => cubit.start(),
    expect: () => const [
      SplashState.loading(),
      SplashState.failure(NetworkFailure()),
    ],
  );

  blocTest<SplashViewModel, SplashState>(
    'tries again after a failure',
    build: build,
    seed: () => const SplashState.failure(NetworkFailure()),
    act: (cubit) => cubit.start(),
    expect: () => const [
      SplashState.loading(),
      SplashState.success(StartDestination.home),
    ],
  );

  test('stays on screen for the minimum time', () {
    fakeAsync((async) {
      final cubit = build(minimumDisplay: const Duration(milliseconds: 1500));
      final states = <SplashState>[];
      cubit.stream.listen(states.add);

      cubit.start().ignore();
      async.elapse(const Duration(milliseconds: 1499));
      expect(states, const [SplashState.loading()]);

      async.elapse(const Duration(milliseconds: 1));
      expect(states.last, const SplashState.success(StartDestination.home));
      cubit.close().ignore();
    });
  });

  test('does not emit after being closed', () async {
    final cubit = build(minimumDisplay: const Duration(milliseconds: 10));
    final done = cubit.start();
    await cubit.close();

    await expectLater(done, completes);
  });

  test('uses two seconds by default: the splash opens and stays a moment', () {
    final minimum = SplashViewModel(getStartDestination: getStartDestination)
        .minimumDisplay;

    expect(minimum, const Duration(seconds: 2));
  });
}
