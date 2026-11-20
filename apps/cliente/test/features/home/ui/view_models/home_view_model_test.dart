import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/favorites/domain/favorite_toggle.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_state.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_b_fixtures.dart';

class _MockHomeRepository extends Mock implements HomeRepository;

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockHomeRepository home;
  late _MockFavoritesRepository favorites;
  late _MockAuthRepository auth;
  late StreamController<AuthSession> sessions;

  setUp(() {
    home = _MockHomeRepository();
    favorites = _MockFavoritesRepository();
    auth = _MockAuthRepository();
    sessions = StreamController<AuthSession>.broadcast();
    when(() => auth.watchSession()).thenAnswer((_) => sessions.stream);
    when(() => home.getHome()).thenAnswer((_) async => Success(guestFeed));
  });

  tearDown(() => sessions.close());

  HomeViewModel build() => HomeViewModel(home, favorites, auth);

  HomeState marked({required bool studioFavorite}) => HomeState.success(
    guestFeed.copyWith(
      nearby: [
        studio.copyWith(isFavorite: studioFavorite),
        dalia,
      ],
    ),
  );

  test('starts before the first load', () {
    final viewModel = build();
    addTearDown(viewModel.close);
    expect(viewModel.state, const HomeState.initial());
  });

  blocTest<HomeViewModel, HomeState>(
    'loads Início',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const HomeState.loading(), HomeState.success(guestFeed)],
  );

  blocTest<HomeViewModel, HomeState>(
    'is empty without a place nearby',
    setUp: () => when(() => home.getHome())
        .thenAnswer((_) async => Success(guestFeed.copyWith(nearby: const []))),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const HomeState.loading(),
      HomeState.empty(guestFeed.copyWith(nearby: const [])),
    ],
  );

  blocTest<HomeViewModel, HomeState>(
    'shows the failure',
    setUp: () =>
        when(() => home.getHome())
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      HomeState.loading(),
      HomeState.failure(NetworkFailure()),
    ],
  );

  blocTest<HomeViewModel, HomeState>(
    'loads again when the session changes',
    setUp: () {
      final answers = [Success(guestFeed), Success(accountFeed)];
      when(() => home.getHome()).thenAnswer((_) async => answers.removeAt(0));
    },
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      sessions.add(AuthSession.signedIn);
      await pumpEventQueue();
    },
    expect: () => [
      const HomeState.loading(),
      HomeState.success(guestFeed),
      const HomeState.loading(),
      HomeState.success(accountFeed),
    ],
  );

  group('the heart', () {
    blocTest<HomeViewModel, HomeState>(
      'saves a place, changing at once',
      setUp: () =>
          when(() => favorites.toggle('studio'))
              .thenAnswer((_) async => const Success(true)),
      build: build,
      seed: () => HomeState.success(guestFeed),
      act: (viewModel) async {
        expect(await viewModel.toggleFavorite('studio'), FavoriteToggle.done);
      },
      expect: () => [marked(studioFavorite: true)],
    );

    blocTest<HomeViewModel, HomeState>(
      'asks a guest to sign in and goes back',
      setUp: () =>
          when(() => favorites.toggle('studio'))
              .thenAnswer((_) async => const Failure(UnauthenticatedFailure())),
      build: build,
      seed: () => HomeState.success(guestFeed),
      act: (viewModel) async {
        expect(
          await viewModel.toggleFavorite('studio'),
          FavoriteToggle.needsSignIn,
        );
      },
      expect: () => [
        marked(studioFavorite: true),
        marked(studioFavorite: false),
      ],
    );

    blocTest<HomeViewModel, HomeState>(
      'goes back when the place could not be saved',
      setUp: () =>
          when(() => favorites.toggle('dalia'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: () => HomeState.success(guestFeed),
      act: (viewModel) async {
        expect(await viewModel.toggleFavorite('dalia'), FavoriteToggle.failed);
      },
      expect: () => [
        HomeState.success(
          guestFeed.copyWith(
            nearby: [studio, dalia.copyWith(isFavorite: false)],
          ),
        ),
        HomeState.success(guestFeed),
      ],
    );

    blocTest<HomeViewModel, HomeState>(
      'does nothing before Início loads',
      build: build,
      act: (viewModel) async {
        expect(await viewModel.toggleFavorite('studio'), FavoriteToggle.failed);
      },
      expect: () => const <HomeState>[],
      verify: (_) => verifyNever(() => favorites.toggle(any())),
    );
  });
}
