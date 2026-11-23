import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_state.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_f_fixtures.dart';

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockFavoritesRepository favorites;
  late _MockAuthRepository auth;
  late StreamController<AuthSession> sessions;
  late StreamController<FavoriteChange> hearts;
  final studio = savedPlaces[0];
  final dalia = savedPlaces[1];
  final iris = savedPlaces[2];

  setUp(() {
    favorites = _MockFavoritesRepository();
    auth = _MockAuthRepository();
    sessions = StreamController<AuthSession>.broadcast();
    hearts = StreamController<FavoriteChange>.broadcast();
    when(() => auth.watchSession()).thenAnswer((_) => sessions.stream);
    when(() => favorites.changes()).thenAnswer((_) => hearts.stream);
    when(() => favorites.list()).thenAnswer((_) async => Success(savedPlaces));
  });

  tearDown(() async {
    await sessions.close();
    await hearts.close();
  });

  FavoritesViewModel build() => FavoritesViewModel(favorites, auth);

  FavoritesState showing(List<PlaceSummary> places) =>
      FavoritesState.success(places);

  test('starts before the first load', () {
    final viewModel = build();
    addTearDown(viewModel.close);
    expect(viewModel.state, const FavoritesState.initial());
  });

  blocTest<FavoritesViewModel, FavoritesState>(
    'loads the saved places',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const FavoritesState.loading(), showing(savedPlaces)],
  );

  blocTest<FavoritesViewModel, FavoritesState>(
    'is empty with nothing saved',
    setUp: () =>
        when(() => favorites.list())
            .thenAnswer((_) async => const Success(<PlaceSummary>[])),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [FavoritesState.loading(), FavoritesState.empty()],
  );

  blocTest<FavoritesViewModel, FavoritesState>(
    'invites a guest to sign in',
    setUp: () =>
        when(() => favorites.list())
            .thenAnswer((_) async => const Failure(UnauthenticatedFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [FavoritesState.loading(), FavoritesState.guest()],
  );

  blocTest<FavoritesViewModel, FavoritesState>(
    'shows the failure',
    setUp: () =>
        when(() => favorites.list())
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      FavoritesState.loading(),
      FavoritesState.failure(NetworkFailure()),
    ],
  );

  blocTest<FavoritesViewModel, FavoritesState>(
    'loads again when the session changes',
    build: build,
    act: (viewModel) async {
      sessions.add(AuthSession.signedIn);
      await pumpEventQueue();
    },
    expect: () => [const FavoritesState.loading(), showing(savedPlaces)],
  );

  group('taking a place out', () {
    blocTest<FavoritesViewModel, FavoritesState>(
      'removes it at once',
      setUp: () =>
          when(() => favorites.toggle('dalia'))
              .thenAnswer((_) async => const Success(false)),
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        expect(await viewModel.remove('dalia'), isTrue);
      },
      expect: () => [
        showing([studio, iris]),
      ],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'leaves the list empty after the last one',
      setUp: () =>
          when(() => favorites.toggle('dalia'))
              .thenAnswer((_) async => const Success(false)),
      build: build,
      seed: () => showing([dalia]),
      act: (viewModel) => viewModel.remove('dalia'),
      expect: () => const [FavoritesState.empty()],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'a removal that fails brings back only its own place',
      setUp: () {
        // Dália answers late and fails; Íris, removed meanwhile, works.
        final daliaAnswer = Completer<Result<bool>>();
        when(() => favorites.toggle('dalia'))
            .thenAnswer((_) => daliaAnswer.future);
        when(() => favorites.toggle('iris')).thenAnswer((_) async {
          daliaAnswer.complete(const Failure(NetworkFailure()));
          return const Success(false);
        });
      },
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        final first = viewModel.remove('dalia');
        final second = viewModel.remove('iris');
        expect(await first, isFalse);
        expect(await second, isTrue);
      },
      expect: () => [
        showing([studio, iris]),
        showing([studio]),
        // Íris stays out: it was removed.
        showing([studio, dalia]),
      ],
    );

    test('"Desfazer" after the screen closed does nothing', () async {
      when(() => favorites.toggle('dalia'))
          .thenAnswer((_) async => const Success(false));
      final viewModel = build()..emit(showing(savedPlaces));
      await viewModel.remove('dalia');
      await viewModel.close();

      // The notice with the action is still on screen for a few seconds.
      await expectLater(viewModel.undoRemove(), completes);
      verify(() => favorites.toggle('dalia')).called(1);
    });

    blocTest<FavoritesViewModel, FavoritesState>(
      'puts it back when it could not be removed',
      setUp: () =>
          when(() => favorites.toggle('dalia'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        expect(await viewModel.remove('dalia'), isFalse);
        // Nothing to undo after a failure.
        await viewModel.undoRemove();
      },
      expect: () => [
        showing([studio, iris]),
        showing(savedPlaces),
      ],
      verify: (_) => verify(() => favorites.toggle('dalia')).called(1),
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'does nothing for a place that is not listed, or without a list',
      build: build,
      act: (viewModel) async {
        expect(await viewModel.remove('dalia'), isFalse);
        await viewModel.load();
        expect(await viewModel.remove('other'), isFalse);
      },
      expect: () => [const FavoritesState.loading(), showing(savedPlaces)],
      verify: (_) => verifyNever(() => favorites.toggle(any())),
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      '"desfazer" saves it again, where it was',
      setUp: () {
        final answers = [const Success(false), const Success(true)];
        when(() => favorites.toggle('dalia'))
            .thenAnswer((_) async => answers.removeAt(0));
      },
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        await viewModel.remove('dalia');
        await viewModel.undoRemove();
        // Only once.
        await viewModel.undoRemove();
      },
      expect: () => [
        showing([studio, iris]),
        showing(savedPlaces),
      ],
      verify: (_) => verify(() => favorites.toggle('dalia')).called(2),
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      '"desfazer" brings back the only place of the list',
      setUp: () {
        final answers = [const Success(false), const Success(true)];
        when(() => favorites.toggle('dalia'))
            .thenAnswer((_) async => answers.removeAt(0));
      },
      build: build,
      seed: () => showing([dalia]),
      act: (viewModel) async {
        await viewModel.remove('dalia');
        await viewModel.undoRemove();
      },
      expect: () => [
        const FavoritesState.empty(),
        showing([dalia]),
      ],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      '"desfazer" takes it out again when it could not be saved',
      setUp: () {
        final answers = <Result<bool>>[
          const Success(false),
          const Failure(NetworkFailure()),
        ];
        when(() => favorites.toggle('dalia'))
            .thenAnswer((_) async => answers.removeAt(0));
      },
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        await viewModel.remove('dalia');
        await viewModel.undoRemove();
      },
      expect: () => [
        showing([studio, iris]),
        showing(savedPlaces),
        showing([studio, iris]),
      ],
    );
  });

  group('a heart tapped on another screen', () {
    blocTest<FavoritesViewModel, FavoritesState>(
      'takes the place out of the list',
      build: build,
      seed: () => showing(savedPlaces),
      act: (viewModel) async {
        hearts.add((placeId: 'iris', isFavorite: false));
        await pumpEventQueue();
      },
      expect: () => [
        showing([studio, dalia]),
      ],
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'brings the card of a place saved there',
      build: build,
      seed: () => showing([studio]),
      act: (viewModel) async {
        hearts.add((placeId: 'dalia', isFavorite: true));
        await pumpEventQueue();
      },
      expect: () => [showing(savedPlaces)],
      verify: (_) => verify(() => favorites.list()).called(1),
    );

    blocTest<FavoritesViewModel, FavoritesState>(
      'changes nothing when the list already agrees, or is not on screen',
      build: build,
      act: (viewModel) async {
        hearts.add((placeId: 'dalia', isFavorite: true));
        await pumpEventQueue();
        await viewModel.load();
        hearts
          ..add((placeId: 'dalia', isFavorite: true))
          ..add((placeId: 'other', isFavorite: false));
        await pumpEventQueue();
      },
      expect: () => [const FavoritesState.loading(), showing(savedPlaces)],
      verify: (_) => verify(() => favorites.list()).called(1),
    );
  });
}
