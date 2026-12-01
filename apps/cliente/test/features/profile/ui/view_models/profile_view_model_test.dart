import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_f_fixtures.dart';
import '../../../../helpers/recording_analytics.dart';

class _MockAccountRepository extends Mock implements AccountRepository;

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAccountRepository accounts;
  late _MockAuthRepository auth;
  late StreamController<AuthSession> sessions;

  setUp(() {
    accounts = _MockAccountRepository();
    auth = _MockAuthRepository();
    sessions = StreamController<AuthSession>.broadcast();
    when(() => auth.watchSession()).thenAnswer((_) => sessions.stream);
    when(() => accounts.getAccount()).thenAnswer((_) async => Success(marina));
  });

  tearDown(() => sessions.close());

  ProfileViewModel build() => ProfileViewModel(accounts, auth);

  test('starts before the first load', () {
    final viewModel = build();
    addTearDown(viewModel.close);
    expect(viewModel.state, const ProfileState.initial());
  });

  blocTest<ProfileViewModel, ProfileState>(
    'loads the account',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const ProfileState.loading(), ProfileState.success(marina)],
  );

  blocTest<ProfileViewModel, ProfileState>(
    'shows the invitation to a guest',
    setUp: () =>
        when(() => accounts.getAccount())
            .thenAnswer((_) async => const Failure(UnauthenticatedFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [ProfileState.loading(), ProfileState.guest()],
  );

  blocTest<ProfileViewModel, ProfileState>(
    'shows the failure',
    setUp: () =>
        when(() => accounts.getAccount())
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      ProfileState.loading(),
      ProfileState.failure(NetworkFailure()),
    ],
  );

  blocTest<ProfileViewModel, ProfileState>(
    'loads again when the session changes',
    build: build,
    seed: () => const ProfileState.guest(),
    act: (viewModel) async {
      sessions.add(AuthSession.signedIn);
      await pumpEventQueue();
    },
    expect: () => [const ProfileState.loading(), ProfileState.success(marina)],
  );

  blocTest<ProfileViewModel, ProfileState>(
    'reads the account again without the loading state',
    setUp: () {
      final renamed = marina.copyWith(email: 'nova@email.com');
      when(() => accounts.getAccount())
          .thenAnswer((_) async => Success(renamed));
    },
    build: build,
    seed: () => ProfileState.success(marina),
    act: (viewModel) => viewModel.refresh(),
    expect: () => [
      ProfileState.success(marina.copyWith(email: 'nova@email.com')),
    ],
  );

  blocTest<ProfileViewModel, ProfileState>(
    'a quiet refresh that fails keeps the Perfil that was on screen',
    setUp: () =>
        when(() => accounts.getAccount())
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    seed: () => ProfileState.success(marina),
    // Back from "Meus dados" with the connection gone.
    act: (viewModel) => viewModel.refresh(),
    expect: () => const <ProfileState>[],
    verify: (viewModel) =>
        expect(viewModel.state, ProfileState.success(marina)),
  );

  blocTest<ProfileViewModel, ProfileState>(
    'a quiet refresh still turns to the invitation when the session ended',
    setUp: () =>
        when(() => accounts.getAccount())
            .thenAnswer((_) async => const Failure(UnauthenticatedFailure())),
    build: build,
    seed: () => ProfileState.success(marina),
    act: (viewModel) => viewModel.refresh(),
    expect: () => const [ProfileState.guest()],
  );

  group('signing out', () {
    blocTest<ProfileViewModel, ProfileState>(
      'goes through the sign-out with the notifications (spec 006)',
      build: () => ProfileViewModel(
        accounts,
        auth,
        signOut: () async => const Success(null),
      ),
      seed: () => ProfileState.success(marina),
      act: (viewModel) async {
        await viewModel.signOut();
        await viewModel.signOut();
      },
      expect: () => [
        ProfileState.success(marina, signingOut: true),
        const ProfileState.signedOut(),
      ],
      verify: (_) => verifyNever(() => auth.signOut()),
    );

    blocTest<ProfileViewModel, ProfileState>(
      'ends on the entry screens',
      setUp: () => when(() => auth.signOut()).thenAnswer((_) async {
        // The session changes before the answer comes back.
        sessions.add(AuthSession.none);
        await pumpEventQueue();
        return const Success(null);
      }),
      build: build,
      seed: () => ProfileState.success(marina),
      act: (viewModel) async {
        await viewModel.signOut();
        await pumpEventQueue();
      },
      expect: () => [
        ProfileState.success(marina, signingOut: true),
        const ProfileState.loading(),
        ProfileState.success(marina),
        const ProfileState.signedOut(),
      ],
    );

    blocTest<ProfileViewModel, ProfileState>(
      'stays signed out whatever the session says afterwards',
      setUp: () =>
          when(() => auth.signOut())
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => ProfileState.success(marina),
      act: (viewModel) async {
        await viewModel.signOut();
        sessions.add(AuthSession.none);
        await pumpEventQueue();
        await viewModel.refresh();
      },
      expect: () => [
        ProfileState.success(marina, signingOut: true),
        const ProfileState.signedOut(),
      ],
    );

    blocTest<ProfileViewModel, ProfileState>(
      'says when it could not be done',
      setUp: () =>
          when(() => auth.signOut())
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: () => ProfileState.success(marina),
      act: (viewModel) => viewModel.signOut(),
      expect: () => [
        ProfileState.success(marina, signingOut: true),
        ProfileState.success(marina, signOutFailure: const NetworkFailure()),
      ],
    );

    blocTest<ProfileViewModel, ProfileState>(
      'needs an account on screen, and happens once',
      setUp: () =>
          when(() => auth.signOut())
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => const ProfileState.guest(),
      act: (viewModel) async {
        await viewModel.signOut();
        viewModel.emit(ProfileState.success(marina, signingOut: true));
        await viewModel.signOut();
      },
      expect: () => [ProfileState.success(marina, signingOut: true)],
      verify: (_) => verifyNever(() => auth.signOut()),
    );
  });

  test('signing out records signed_out, with nothing else', () async {
    when(() => auth.signOut()).thenAnswer((_) async => const Success(null));
    final analytics = RecordingAnalytics();
    final viewModel = ProfileViewModel(accounts, auth, analytics: analytics);
    addTearDown(viewModel.close);
    await viewModel.load();

    await viewModel.signOut();
    await viewModel.signOut();

    expect(viewModel.state, const ProfileState.signedOut());
    expect(analytics.described, ['signed_out {}']);
    verify(() => auth.signOut()).called(1);
  });
}
