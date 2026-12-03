import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_view_model.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_favorites.dart';
import '../../../../helpers/flow_b_fixtures.dart';
import '../../../../helpers/recording_analytics.dart';

class _MockSearchRepository extends Mock implements SearchRepository;

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockSearchRepository search;
  late _MockFavoritesRepository favorites;
  late _MockAuthRepository auth;
  late StreamController<AuthSession> sessions;
  late StreamController<FavoriteChange> hearts;
  const none = SearchFilters();
  const today = SearchFilters(when: SearchWhen.today);

  setUpAll(() => registerFallbackValue(const SearchFilters()));

  setUp(() {
    search = _MockSearchRepository();
    favorites = _MockFavoritesRepository();
    auth = _MockAuthRepository();
    sessions = StreamController<AuthSession>.broadcast();
    hearts = StreamController<FavoriteChange>.broadcast();
    when(() => auth.watchSession()).thenAnswer((_) => sessions.stream);
    when(() => favorites.changes()).thenAnswer((_) => hearts.stream);
    when(() => search.search(any(), any()))
        .thenAnswer((_) async => Success(twoPlaces));
  });

  tearDown(() async {
    await sessions.close();
    await hearts.close();
  });

  DiscoverViewModel build() => DiscoverViewModel(search, favorites, auth);

  DiscoverState loading({
    String query = '',
    SearchFilters filters = none,
    DiscoverLayout layout = DiscoverLayout.list,
  }) => DiscoverState.loading(query: query, filters: filters, layout: layout);

  DiscoverState found({
    String query = '',
    SearchFilters filters = none,
    DiscoverLayout layout = DiscoverLayout.list,
    SearchResults? results,
    String selected = 'studio',
  }) => DiscoverState.success(
    query: query,
    filters: filters,
    layout: layout,
    results: results ?? twoPlaces,
    selectedPlaceId: selected,
  );

  test('starts before the first search, on the list', () {
    final viewModel = build();
    addTearDown(viewModel.close);
    expect(viewModel.state, const DiscoverState.initial());
    expect(viewModel.state.layout, DiscoverLayout.list);
  });

  blocTest<DiscoverViewModel, DiscoverState>(
    'searches and chooses the first place for the map',
    build: build,
    act: (viewModel) =>
        viewModel.search(query: 'manicure', layout: DiscoverLayout.map),
    expect: () => [
      loading(query: 'manicure', layout: DiscoverLayout.map),
      found(query: 'manicure', layout: DiscoverLayout.map),
    ],
    verify: (_) => verify(() => search.search('manicure', none)).called(1),
  );

  blocTest<DiscoverViewModel, DiscoverState>(
    'is empty when nothing is found',
    setUp: () =>
        when(() => search.search(any(), any()))
            .thenAnswer((_) async => const Success(noPlaces)),
    build: build,
    act: (viewModel) => viewModel.search(query: 'tatuagem'),
    expect: () => [
      loading(query: 'tatuagem'),
      const DiscoverState.empty(
        query: 'tatuagem',
        filters: none,
        layout: DiscoverLayout.list,
        results: noPlaces,
      ),
    ],
  );

  blocTest<DiscoverViewModel, DiscoverState>(
    'shows the failure and tries again with the same search',
    setUp: () {
      final answers = <Result<SearchResults>>[
        const Failure(NetworkFailure()),
        Success(twoPlaces),
      ];
      when(() => search.search(any(), any()))
          .thenAnswer((_) async => answers.removeAt(0));
    },
    build: build,
    act: (viewModel) async {
      await viewModel.search(query: 'manicure', filters: today);
      await viewModel.retry();
    },
    expect: () => [
      loading(query: 'manicure', filters: today),
      const DiscoverState.failure(
        query: 'manicure',
        filters: today,
        layout: DiscoverLayout.list,
        failure: NetworkFailure(),
      ),
      loading(query: 'manicure', filters: today),
      found(query: 'manicure', filters: today),
    ],
    verify: (_) => verify(() => search.search('manicure', today)).called(2),
  );

  blocTest<DiscoverViewModel, DiscoverState>(
    'shows only the answer of the latest search',
    setUp: () {
      final slow = Completer<Result<SearchResults>>();
      when(() => search.search('lento', any())).thenAnswer((_) => slow.future);
      addTearDown(() => slow.complete(const Success(noPlaces)));
    },
    build: build,
    act: (viewModel) async {
      unawaited(viewModel.search(query: 'lento'));
      await viewModel.search(query: 'manicure');
    },
    expect: () => [
      loading(query: 'lento'),
      loading(query: 'manicure'),
      found(query: 'manicure'),
    ],
  );

  blocTest<DiscoverViewModel, DiscoverState>(
    'switches between list and map without searching again',
    build: build,
    seed: found,
    act: (viewModel) => viewModel
      ..setLayout(DiscoverLayout.map)
      ..selectPlace('dalia'),
    expect: () => [
      found(layout: DiscoverLayout.map),
      found(layout: DiscoverLayout.map, selected: 'dalia'),
    ],
    verify: (_) => verifyNever(() => search.search(any(), any())),
  );

  blocTest<DiscoverViewModel, DiscoverState>(
    'a pin can only be chosen among results',
    build: build,
    act: (viewModel) => viewModel.selectPlace('dalia'),
    expect: () => const <DiscoverState>[],
  );

  group('"Buscar nesta área" (US-030)', () {
    const area = SearchArea(
      latitude: -23.18,
      longitude: -50.08,
      radiusMeters: 2400,
    );
    const inArea = SearchFilters(openNow: true, area: area);

    blocTest<DiscoverViewModel, DiscoverState>(
      'searches the part of the map with the same words and filters',
      build: build,
      seed: () => found(
        query: 'manicure',
        filters: const SearchFilters(openNow: true),
        layout: DiscoverLayout.map,
      ),
      act: (viewModel) => viewModel.searchArea(area),
      expect: () => [
        loading(query: 'manicure', filters: inArea, layout: DiscoverLayout.map),
        found(query: 'manicure', filters: inArea, layout: DiscoverLayout.map),
      ],
      verify: (_) => verify(() => search.search('manicure', inArea)).called(1),
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      'new words search the whole city again (rule 14)',
      build: build,
      seed: () => found(query: 'manicure', filters: inArea),
      act: (viewModel) => viewModel.search(query: 'tranças'),
      expect: () => [
        loading(query: 'tranças', filters: const SearchFilters(openNow: true)),
        found(query: 'tranças', filters: const SearchFilters(openNow: true)),
      ],
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      'the same words, or filters given, keep what was asked',
      build: build,
      seed: () => found(query: 'manicure', filters: inArea),
      act: (viewModel) async {
        await viewModel.search(query: 'manicure');
        await viewModel.retry();
      },
      verify: (_) => verify(() => search.search('manicure', inArea)).called(2),
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      '"limpar filtros" leaves the area too',
      build: build,
      seed: () => found(query: 'manicure', filters: inArea),
      act: (viewModel) => viewModel.clearFilters(),
      expect: () => [loading(query: 'manicure'), found(query: 'manicure')],
    );
  });

  group('quick filters', () {
    for (final (quick, on) in [
      (QuickFilter.availableToday, today),
      (QuickFilter.nearest, const SearchFilters(sort: SearchSort.nearest)),
      (QuickFilter.bestRated, const SearchFilters(sort: SearchSort.bestRated)),
      (QuickFilter.openNow, const SearchFilters(openNow: true)),
    ]) {
      blocTest<DiscoverViewModel, DiscoverState>(
        '${quick.name} turns on and off, searching each time',
        build: build,
        act: (viewModel) async {
          await viewModel.toggleQuick(quick);
          expect(viewModel.state.isOn(quick), isTrue);
          await viewModel.toggleQuick(quick);
          expect(viewModel.state.isOn(quick), isFalse);
        },
        expect: () => [
          loading(filters: on),
          found(filters: on),
          loading(),
          found(),
        ],
      );
    }

    blocTest<DiscoverViewModel, DiscoverState>(
      '"ver os próximos dias" drops only the day',
      build: build,
      seed: () => const DiscoverState.empty(
        query: 'manicure',
        filters: SearchFilters(when: SearchWhen.today, openNow: true),
        layout: DiscoverLayout.list,
        results: noPlaces,
      ),
      act: (viewModel) => viewModel.showNextDays(),
      expect: () => [
        loading(query: 'manicure', filters: const SearchFilters(openNow: true)),
        found(query: 'manicure', filters: const SearchFilters(openNow: true)),
      ],
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      '"limpar filtros" keeps the words',
      build: build,
      seed: () => found(query: 'manicure', filters: today),
      act: (viewModel) => viewModel.clearFilters(),
      expect: () => [loading(query: 'manicure'), found(query: 'manicure')],
    );
  });

  group('the heart', () {
    late FakeFavoritesRepository repository;
    late RecordingAnalytics analytics;

    setUp(() {
      repository = FakeFavoritesRepository();
      analytics = RecordingAnalytics();
      when(() => auth.currentSession())
          .thenAnswer((_) async => const Success(AuthSession.signedIn));
    });

    tearDown(() => repository.dispose());

    DiscoverViewModel withHearts() => DiscoverViewModel(
      search,
      repository,
      auth,
      hearts: FavoriteHearts(repository, auth, analytics: analytics),
    );

    SearchResults marked({required bool studioFavorite}) => twoPlaces.copyWith(
      places: [
        studio.copyWith(isFavorite: studioFavorite),
        dalia,
      ],
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      'saves a place from the list, changing at once',
      build: withHearts,
      seed: found,
      act: (viewModel) async {
        expect(await viewModel.tapFavorite('studio'), FavoriteTap.done);
        await pumpEventQueue();
      },
      expect: () => [found(results: marked(studioFavorite: true))],
      verify: (_) => expect(analytics.described, [
        'favorite_set {favorite: true, screen: discover}',
      ]),
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      'tells the map apart in the event',
      build: withHearts,
      seed: () => found(layout: DiscoverLayout.map),
      act: (viewModel) async {
        await viewModel.tapFavorite('studio');
        await pumpEventQueue();
      },
      expect: () => [
        found(
          layout: DiscoverLayout.map,
          results: marked(studioFavorite: true),
        ),
      ],
      verify: (_) => expect(analytics.described, [
        'favorite_set {favorite: true, screen: map}',
      ]),
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      'goes back when the place could not be saved (FR-003)',
      build: withHearts,
      seed: found,
      act: (viewModel) async {
        repository.answer = (_, _) => const Failure(ServerFailure());
        expect(await viewModel.tapFavorite('studio'), FavoriteTap.failed);
        await pumpEventQueue();
      },
      expect: () => [
        found(results: marked(studioFavorite: true)),
        found(results: marked(studioFavorite: false)),
      ],
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      'two taps end on the last one',
      build: withHearts,
      seed: found,
      act: (viewModel) async {
        await viewModel.tapFavorite('studio');
        await pumpEventQueue();
        await viewModel.tapFavorite('studio');
        await pumpEventQueue();
      },
      expect: () => [
        found(results: marked(studioFavorite: true)),
        found(results: marked(studioFavorite: false)),
      ],
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      'a guest signs in and comes back with the place saved (FR-007)',
      setUp: () =>
          when(() => auth.currentSession())
              .thenAnswer((_) async => const Success(AuthSession.guest)),
      build: withHearts,
      seed: found,
      act: (viewModel) async {
        expect(await viewModel.tapFavorite('studio'), FavoriteTap.needsSignIn);
        expect(repository.calls, isEmpty);
        when(() => auth.currentSession())
            .thenAnswer((_) async => const Success(AuthSession.signedIn));
        expect(await viewModel.resumeFavorite(), FavoriteTap.done);
        await pumpEventQueue();
      },
      expect: () => [found(results: marked(studioFavorite: true))],
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      'needs the place on screen',
      build: withHearts,
      act: (viewModel) async {
        expect(await viewModel.tapFavorite('studio'), FavoriteTap.ignored);
      },
      expect: () => const <DiscoverState>[],
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      'ignores a place that is not among the results',
      build: withHearts,
      seed: found,
      act: (viewModel) async {
        expect(await viewModel.tapFavorite('nowhere'), FavoriteTap.ignored);
      },
      expect: () => const <DiscoverState>[],
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      'follows a heart tapped on another screen',
      build: build,
      seed: found,
      act: (viewModel) async {
        hearts.add((placeId: 'studio', isFavorite: true));
        await pumpEventQueue();
      },
      expect: () => [found(results: marked(studioFavorite: true))],
    );
  });

  group('the session', () {
    blocTest<DiscoverViewModel, DiscoverState>(
      'searches again when it changes',
      build: build,
      seed: () => found(query: 'manicure'),
      act: (viewModel) async {
        sessions.add(AuthSession.signedIn);
        await pumpEventQueue();
      },
      expect: () => [loading(query: 'manicure'), found(query: 'manicure')],
    );

    blocTest<DiscoverViewModel, DiscoverState>(
      'waits for the first search',
      build: build,
      act: (viewModel) async {
        sessions.add(AuthSession.signedIn);
        await pumpEventQueue();
      },
      expect: () => const <DiscoverState>[],
    );
  });
}
