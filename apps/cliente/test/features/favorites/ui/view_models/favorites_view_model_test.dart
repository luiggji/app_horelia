import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_state.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_favorites.dart';
import '../../../../helpers/flow_f_fixtures.dart';
import '../../../../helpers/recording_analytics.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late FakeFavoritesRepository favorites;
  late _MockAuthRepository auth;
  late RecordingAnalytics analytics;
  late StreamController<AuthSession> sessions;
  final studio = savedPlaces[0];
  final dalia = savedPlaces[1];
  final iris = savedPlaces[2];
  final extra = savedPlaces[0].copyWith(id: 'extra', slug: 'extra');

  setUp(() {
    favorites = FakeFavoritesRepository()
      ..page = (_) => Success(FavoritesPage(places: savedPlaces, total: 3));
    auth = _MockAuthRepository();
    analytics = RecordingAnalytics();
    sessions = StreamController<AuthSession>.broadcast();
    when(() => auth.watchSession()).thenAnswer((_) => sessions.stream);
  });

  tearDown(() async {
    await sessions.close();
    await favorites.dispose();
  });

  FavoritesViewModel build() =>
      FavoritesViewModel(favorites, auth, analytics: analytics);

  FavoritesState showing(List<PlaceSummary> places, {int? total}) =>
      FavoritesState.success(places: places, total: total ?? places.length);

  test('starts before the first load', () {
    final viewModel = build();
    addTearDown(viewModel.close);
    expect(viewModel.state, const FavoritesState.initial());
  });

  group('load', () {
    blocTest<FavoritesViewModel, FavoritesState>(
      'loads the saved places with the total',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [const FavoritesState.loading(), showing(savedPlaces)],
      verify: (_) => expect(favorites.offsets, [0]),
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'is empty with nothing saved',
      setUp: () => favorites.page = (_) => const Success(FavoritesPage.none),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [FavoritesState.loading(), FavoritesState.empty()],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'invites a guest to sign in',
      setUp: () =>
          favorites.page = (_) => const Failure(UnauthenticatedFailure()),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [FavoritesState.loading(), FavoritesState.guest()],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'fails without a connection',
      setUp: () => favorites.page = (_) => const Failure(NetworkFailure()),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        FavoritesState.loading(),
        FavoritesState.failure(NetworkFailure()),
      ],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'reloads when she comes back signed in (rule 16)',
      build: build,
      seed: () => const FavoritesState.guest(),
      act: (viewModel) async {
        sessions.add(AuthSession.signedIn);
        await pumpEventQueue();
      },
      expect: () => [const FavoritesState.loading(), showing(savedPlaces)],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'shows only the answer of the latest load',
      build: build,
      act: (viewModel) async {
        favorites.gate = Completer<void>();
        final first = viewModel.load();
        favorites.page = (_) => const Success(FavoritesPage.none);
        final second = viewModel.load();
        favorites.gate!.complete();
        await Future.wait([first, second]);
      },
      expect: () => const [FavoritesState.loading(), FavoritesState.empty()],
    );
  });

  group('more pages', () {
    blocTest<FavoritesViewModel, FavoritesState>(
      'brings the next page as she scrolls',
      setUp: () => favorites.page = (offset) => Success(
        FavoritesPage(places: offset == 0 ? savedPlaces : [extra], total: 4),
      ),
      build: build,
      seed: () => showing(savedPlaces, total: 4),
      act: (viewModel) => viewModel.loadMore(),
      expect: () => [
        FavoritesState.success(
          places: savedPlaces,
          total: 4,
          loadingMore: true,
        ),
        showing([...savedPlaces, extra]),
      ],
      verify: (_) => expect(favorites.offsets, [3]),
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'leaves out a place already on screen',
      setUp: () =>
          favorites.page = (_) =>
              Success(FavoritesPage(places: [iris, extra], total: 4)),
      build: build,
      seed: () => showing(savedPlaces, total: 4),
      act: (viewModel) => viewModel.loadMore(),
      expect: () => [
        FavoritesState.success(
          places: savedPlaces,
          total: 4,
          loadingMore: true,
        ),
        showing([...savedPlaces, extra]),
      ],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'keeps the list when the page fails, to ask again',
      setUp: () => favorites.page = (_) => const Failure(NetworkFailure()),
      build: build,
      seed: () => showing(savedPlaces, total: 4),
      act: (viewModel) => viewModel.loadMore(),
      expect: () => [
        FavoritesState.success(
          places: savedPlaces,
          total: 4,
          loadingMore: true,
        ),
        showing(savedPlaces, total: 4),
      ],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'asks nothing when all are on screen or a page is on its way',
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        await viewModel.loadMore();
        viewModel.emit(
          FavoritesState.success(
            places: savedPlaces,
            total: 4,
            loadingMore: true,
          ),
        );
        await viewModel.loadMore();
      },
      expect: () => [
        FavoritesState.success(
          places: savedPlaces,
          total: 4,
          loadingMore: true,
        ),
      ],
      verify: (_) => expect(favorites.offsets, isEmpty),
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'drops a page that comes after the list loaded again',
      build: build,
      seed: () => showing(savedPlaces, total: 4),
      act: (viewModel) async {
        favorites.gate = Completer<void>();
        final more = viewModel.loadMore();
        final reload = viewModel.load();
        favorites.gate!.complete();
        await Future.wait([more, reload]);
      },
      expect: () => [
        FavoritesState.success(
          places: savedPlaces,
          total: 4,
          loadingMore: true,
        ),
        const FavoritesState.loading(),
        showing(savedPlaces),
      ],
    );
  });

  group('remove', () {
    blocTest<FavoritesViewModel, FavoritesState>(
      'takes the card out at once, without asking (FR-005)',
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        favorites.gate = Completer<void>();
        final removing = viewModel.remove('dalia');
        await pumpEventQueue();
        expect(viewModel.state, showing([studio, iris]));
        favorites.gate!.complete();
        expect(await removing, isTrue);
      },
      expect: () => [
        showing([studio, iris]),
      ],
      verify: (_) {
        expect(favorites.calls, [(placeId: 'dalia', favorite: false)]);
        expect(analytics.described, [
          'favorite_set {favorite: false, screen: favorites}',
        ]);
      },
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'puts the card back where it was when it fails',
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        favorites.answer = (_, _) => const Failure(NetworkFailure());
        expect(await viewModel.remove('dalia'), isFalse);
        await pumpEventQueue();
      },
      expect: () => [
        showing([studio, iris]),
        showing(savedPlaces),
      ],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'the last card leaving shows the empty state',
      build: build,
      seed: () => showing([studio]),
      act: (viewModel) async {
        await viewModel.remove('studio');
        await pumpEventQueue();
      },
      expect: () => const [FavoritesState.empty()],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'the last card loaded leaving brings the next ones',
      build: build,
      seed: () => showing([studio], total: 4),
      act: (viewModel) async {
        await viewModel.remove('studio');
        await pumpEventQueue();
      },
      expect: () => [const FavoritesState.empty(), showing(savedPlaces)],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'ignores a place that is not on screen',
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        expect(await viewModel.remove('nowhere'), isFalse);
      },
      expect: () => const <FavoritesState>[],
      verify: (_) => expect(favorites.calls, isEmpty),
    );
  });

  group('"Desfazer"', () {
    blocTest<FavoritesViewModel, FavoritesState>(
      'saves the place again, where it was',
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        await viewModel.remove('dalia');
        await pumpEventQueue();
        await viewModel.undoRemove();
        await pumpEventQueue();
      },
      expect: () => [
        showing([studio, iris]),
        showing(savedPlaces),
      ],
      verify: (_) => expect(favorites.calls, [
        (placeId: 'dalia', favorite: false),
        (placeId: 'dalia', favorite: true),
      ]),
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'takes it out again when saving fails',
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        await viewModel.remove('dalia');
        await pumpEventQueue();
        favorites.answer = (_, _) => const Failure(NetworkFailure());
        await viewModel.undoRemove();
        await pumpEventQueue();
      },
      expect: () => [
        showing([studio, iris]),
        showing(savedPlaces),
        showing([studio, iris]),
      ],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'does nothing with nothing taken out, or the place already back',
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        await viewModel.undoRemove();
        favorites.answer = (_, _) => const Failure(NetworkFailure());
        await viewModel.remove('dalia');
        await pumpEventQueue();
        await viewModel.undoRemove();
      },
      expect: () => [
        showing([studio, iris]),
        showing(savedPlaces),
      ],
      verify: (_) =>
          expect(favorites.calls, [(placeId: 'dalia', favorite: false)]),
    );

    test('after the screen closed, it does nothing', () async {
      final viewModel = build()..emit(showing(savedPlaces));
      await viewModel.remove('dalia');
      await viewModel.close();
      await viewModel.undoRemove();
      expect(favorites.calls, [(placeId: 'dalia', favorite: false)]);
    });
  });

  group('hearts on other screens', () {
    blocTest<FavoritesViewModel, FavoritesState>(
      'a place removed elsewhere leaves the list',
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        favorites.emit('iris', isFavorite: false);
        await pumpEventQueue();
      },
      expect: () => [
        showing([studio, dalia]),
      ],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'a place saved elsewhere brings its card',
      setUp: () =>
          favorites.page = (_) =>
              Success(FavoritesPage(places: [extra, ...savedPlaces], total: 4)),
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        favorites.emit('extra', isFavorite: true);
        await pumpEventQueue();
      },
      expect: () => [
        showing([extra, ...savedPlaces]),
      ],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'ignores what changes nothing here, and hearts while loading',
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        favorites
          ..emit('studio', isFavorite: true)
          ..emit('nowhere', isFavorite: false);
        await pumpEventQueue();
        viewModel.emit(const FavoritesState.loading());
        favorites.emit('studio', isFavorite: false);
        await pumpEventQueue();
      },
      expect: () => const [FavoritesState.loading()],
    );
  });
}
