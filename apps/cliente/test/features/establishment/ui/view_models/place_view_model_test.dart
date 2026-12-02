import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_view_model.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_favorites.dart';
import '../../../../helpers/flow_c_fixtures.dart';

class _MockPlaceRepository extends Mock implements PlaceRepository;

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockPlaceRepository places;
  late _MockFavoritesRepository favorites;
  late _MockAuthRepository auth;
  late StreamController<AuthSession> sessions;
  late StreamController<FavoriteChange> hearts;

  setUp(() {
    places = _MockPlaceRepository();
    favorites = _MockFavoritesRepository();
    auth = _MockAuthRepository();
    sessions = StreamController<AuthSession>.broadcast();
    when(() => auth.watchSession()).thenAnswer((_) => sessions.stream);
    hearts = StreamController<FavoriteChange>.broadcast();
    when(() => favorites.changes()).thenAnswer((_) => hearts.stream);
    when(() => places.getPlace('studio-bela-flor'))
        .thenAnswer((_) async => Success(belaFlor));
  });

  tearDown(() async {
    await sessions.close();
    await hearts.close();
  });

  PlaceViewModel build() =>
      PlaceViewModel(places, favorites, auth, slug: 'studio-bela-flor');

  final saved = belaFlor.copyWith(isFavorite: true);
  const escovaChosen = ServiceChoice(service: escova);
  const manicureChosen = ServiceChoice(service: manicure);

  group('load', () {
    blocTest<PlaceViewModel, PlaceState>(
      'opens the place of the slug',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const PlaceState.loading(),
        PlaceState.success(place: belaFlor),
      ],
    );

    blocTest<PlaceViewModel, PlaceState>(
      'a place that does not exist is a failure',
      setUp: () =>
          when(() => places.getPlace(any()))
              .thenAnswer((_) async => const Failure(NotFoundFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const PlaceState.loading(),
        isA<PlaceFailure>().having(
          (state) => state.failure,
          'failure',
          isA<NotFoundFailure>(),
        ),
      ],
    );

    test('an answer that comes after the screen closed is dropped', () async {
      final answer = Completer<Result<Never>>();
      when(() => places.getPlace(any())).thenAnswer((_) => answer.future);
      final viewModel = build();

      final loading = viewModel.load();
      await viewModel.close();
      answer.complete(const Failure(ServerFailure()));
      await loading;

      expect(viewModel.state, const PlaceState.loading());
    });
  });

  group('tapFavorite', () {
    late FakeFavoritesRepository repository;

    setUp(() {
      repository = FakeFavoritesRepository();
      when(() => auth.currentSession())
          .thenAnswer((_) async => const Success(AuthSession.signedIn));
    });

    tearDown(() => repository.dispose());

    PlaceViewModel withHearts() =>
        PlaceViewModel(places, repository, auth, slug: 'studio-bela-flor');

    blocTest<PlaceViewModel, PlaceState>(
      'saves the place, the heart changing at once',
      build: withHearts,
      seed: () => PlaceState.success(place: belaFlor),
      act: (viewModel) async {
        expect(await viewModel.tapFavorite(), FavoriteTap.done);
        await pumpEventQueue();
      },
      expect: () => [PlaceState.success(place: saved)],
      verify: (_) =>
          expect(repository.calls, [(placeId: belaFlor.id, favorite: true)]),
    );

    blocTest<PlaceViewModel, PlaceState>(
      'removes a saved place',
      build: withHearts,
      seed: () => PlaceState.success(place: saved),
      act: (viewModel) async {
        expect(await viewModel.tapFavorite(), FavoriteTap.done);
        await pumpEventQueue();
      },
      expect: () => [PlaceState.success(place: belaFlor)],
      verify: (_) =>
          expect(repository.calls, [(placeId: belaFlor.id, favorite: false)]),
    );

    blocTest<PlaceViewModel, PlaceState>(
      'goes back when it could not be saved (FR-003)',
      build: withHearts,
      seed: () => PlaceState.success(place: belaFlor),
      act: (viewModel) async {
        repository.answer = (_, _) => const Failure(NetworkFailure());
        expect(await viewModel.tapFavorite(), FavoriteTap.failed);
        await pumpEventQueue();
      },
      expect: () => [
        PlaceState.success(place: saved),
        PlaceState.success(place: belaFlor),
      ],
    );

    blocTest<PlaceViewModel, PlaceState>(
      'says when the account is at the limit, the heart going back',
      build: withHearts,
      seed: () => PlaceState.success(place: belaFlor),
      act: (viewModel) async {
        repository.answer = (_, _) => const Failure(
          ConflictFailure(code: ConflictCodes.favoritesLimitReached),
        );
        expect(await viewModel.tapFavorite(), FavoriteTap.limitReached);
        await pumpEventQueue();
      },
      expect: () => [
        PlaceState.success(place: saved),
        PlaceState.success(place: belaFlor),
      ],
    );

    blocTest<PlaceViewModel, PlaceState>(
      'a guest is invited, and comes back with the place saved (US-071)',
      setUp: () =>
          when(() => auth.currentSession())
              .thenAnswer((_) async => const Success(AuthSession.guest)),
      build: withHearts,
      seed: () => PlaceState.success(place: belaFlor),
      act: (viewModel) async {
        expect(await viewModel.tapFavorite(), FavoriteTap.needsSignIn);
        expect(repository.calls, isEmpty);
        when(() => auth.currentSession())
            .thenAnswer((_) async => const Success(AuthSession.signedIn));
        expect(await viewModel.resumeFavorite(), FavoriteTap.done);
        await pumpEventQueue();
      },
      expect: () => [PlaceState.success(place: saved)],
    );

    blocTest<PlaceViewModel, PlaceState>(
      'a guest who closes the invitation keeps the heart empty',
      setUp: () =>
          when(() => auth.currentSession())
              .thenAnswer((_) async => const Success(AuthSession.guest)),
      build: withHearts,
      seed: () => PlaceState.success(place: belaFlor),
      act: (viewModel) async {
        await viewModel.tapFavorite();
        expect(await viewModel.resumeFavorite(), FavoriteTap.ignored);
      },
      expect: () => const <PlaceState>[],
      verify: (_) => expect(repository.calls, isEmpty),
    );

    test('needs the place on screen', () async {
      final viewModel = withHearts();
      addTearDown(viewModel.close);
      expect(await viewModel.tapFavorite(), FavoriteTap.ignored);
      expect(repository.calls, isEmpty);
    });
  });

  group('a heart tapped on another screen', () {
    blocTest<PlaceViewModel, PlaceState>(
      'shows on the profile of the same place, and only there',
      build: build,
      seed: () => PlaceState.success(place: belaFlor),
      act: (viewModel) async {
        hearts
          ..add((placeId: 'outro', isFavorite: true))
          ..add((placeId: 'studio', isFavorite: true))
          // The same again changes nothing.
          ..add((placeId: 'studio', isFavorite: true));
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [PlaceState.success(place: saved)],
    );

    test('is ignored while there is no place on screen', () async {
      final viewModel = build();
      addTearDown(viewModel.close);

      hearts.add((placeId: 'studio', isFavorite: true));
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state, const PlaceState.initial());
    });
  });

  group('the services chosen to book', () {
    blocTest<PlaceViewModel, PlaceState>(
      'a simple service goes in and comes out with the same button',
      build: build,
      seed: () => PlaceState.success(place: belaFlor),
      act: (viewModel) {
        expect(viewModel.toggleService(escova), ServiceToggle.added);
        expect(viewModel.toggleService(manicure), ServiceToggle.added);
        expect(viewModel.toggleService(escova), ServiceToggle.removed);
      },
      expect: () => [
        PlaceState.success(place: belaFlor, selection: const [escovaChosen]),
        PlaceState.success(
          place: belaFlor,
          selection: const [escovaChosen, manicureChosen],
        ),
        PlaceState.success(place: belaFlor, selection: const [manicureChosen]),
      ],
    );

    blocTest<PlaceViewModel, PlaceState>(
      'a service with options waits for its own screen',
      build: build,
      seed: () => PlaceState.success(place: belaFlor),
      act: (viewModel) {
        expect(
          viewModel.toggleService(progressiva),
          ServiceToggle.needsOptions,
        );
      },
      expect: () => <PlaceState>[],
    );

    blocTest<PlaceViewModel, PlaceState>(
      'choosing again replaces the earlier choice, in the same place',
      build: build,
      seed: () => PlaceState.success(
        place: belaFlor,
        selection: const [
          ServiceChoice(service: progressiva, optionId: 'curto'),
          manicureChosen,
        ],
      ),
      act: (viewModel) => viewModel.choose(
        const ServiceChoice(service: progressiva, optionId: 'medio'),
      ),
      expect: () => [
        PlaceState.success(
          place: belaFlor,
          selection: const [
            ServiceChoice(service: progressiva, optionId: 'medio'),
            manicureChosen,
          ],
        ),
      ],
    );

    blocTest<PlaceViewModel, PlaceState>(
      'a chosen service with options comes out with the button',
      build: build,
      seed: () => PlaceState.success(
        place: belaFlor,
        selection: const [
          ServiceChoice(service: progressiva, optionId: 'curto'),
        ],
      ),
      act: (viewModel) {
        expect(viewModel.toggleService(progressiva), ServiceToggle.removed);
      },
      expect: () => [PlaceState.success(place: belaFlor)],
    );

    test('nothing is chosen while there is no place on screen', () {
      final viewModel = build();
      addTearDown(viewModel.close);

      expect(viewModel.toggleService(escova), ServiceToggle.ignored);
      viewModel
        ..choose(escovaChosen)
        ..remove('escova');

      expect(viewModel.state, const PlaceState.initial());
    });
  });

  group('when who uses the app changes', () {
    blocTest<PlaceViewModel, PlaceState>(
      'asks for the place again and keeps what was chosen',
      build: build,
      seed: () =>
          PlaceState.success(place: belaFlor, selection: const [escovaChosen]),
      act: (viewModel) async {
        when(() => places.getPlace(any()))
            .thenAnswer((_) async => Success(saved));
        sessions.add(AuthSession.signedIn);
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [
        PlaceState.success(place: saved, selection: const [escovaChosen]),
      ],
    );

    blocTest<PlaceViewModel, PlaceState>(
      'a failure of that second answer leaves the screen as it is',
      build: build,
      seed: () => PlaceState.success(place: belaFlor),
      act: (viewModel) async {
        when(() => places.getPlace(any()))
            .thenAnswer((_) async => const Failure(NetworkFailure()));
        sessions.add(AuthSession.guest);
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => <PlaceState>[],
      verify: (_) => verify(() => places.getPlace(any())).called(1),
    );

    test('does not ask before the place is on screen', () async {
      final viewModel = build();
      addTearDown(viewModel.close);

      sessions.add(AuthSession.signedIn);
      await Future<void>.delayed(Duration.zero);

      verifyNever(() => places.getPlace(any()));
    });

    test('an answer that comes after the screen closed is dropped', () async {
      final answer = Completer<Result<Never>>();
      final viewModel = build()..emit(PlaceState.success(place: belaFlor));
      when(() => places.getPlace(any())).thenAnswer((_) => answer.future);

      sessions.add(AuthSession.signedIn);
      await Future<void>.delayed(Duration.zero);
      await viewModel.close();
      answer.complete(const Failure(ServerFailure()));
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state, PlaceState.success(place: belaFlor));
    });
  });
}
