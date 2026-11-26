import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_view_model.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_b_fixtures.dart';

class _MockSearchRepository extends Mock implements SearchRepository;

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

class _MockAuthRepository extends Mock implements AuthRepository;

/// Descobrir with the real catalog (spec 004): no free times (P2), no map
/// (Q11) and the chips that need the location off without it (Q10a).
void main() {
  late _MockSearchRepository search;
  late _MockFavoritesRepository favorites;
  late _MockAuthRepository auth;
  late StreamController<AuthSession> sessions;
  late StreamController<FavoriteChange> hearts;
  const real = DiscoverOptions(freeTime: false, map: false);
  const none = SearchFilters();
  final unknown = twoPlaces.copyWith(locationKnown: false);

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
        .thenAnswer((_) async => Success(unknown));
  });

  tearDown(() async {
    await sessions.close();
    await hearts.close();
  });

  DiscoverViewModel build() =>
      DiscoverViewModel(search, favorites, auth, options: real);

  test('offers no "Horário hoje" and keeps "Mais perto" off', () {
    const known = DiscoverState.initial(options: real);
    const blind = DiscoverState.initial(options: real, locationKnown: false);

    expect(known.quickFilters, [
      QuickFilter.nearest,
      QuickFilter.bestRated,
      QuickFilter.openNow,
    ]);
    expect(known.canUse(QuickFilter.nearest), isTrue);
    expect(blind.canUse(QuickFilter.nearest), isFalse);
    expect(blind.canUse(QuickFilter.bestRated), isTrue);
    expect(
      const DiscoverState.initial().quickFilters,
      QuickFilter.values,
      reason: 'the demonstration keeps all of them',
    );
  });

  blocTest<DiscoverViewModel, DiscoverState>(
    'never asks for a day, and keeps whether the location was known',
    build: build,
    act: (viewModel) => viewModel.search(
      query: 'escova',
      filters: const SearchFilters(when: SearchWhen.today),
    ),
    expect: () => [
      const DiscoverState.loading(
        query: 'escova',
        filters: none,
        layout: DiscoverLayout.list,
        options: real,
      ),
      DiscoverState.success(
        query: 'escova',
        filters: none,
        layout: DiscoverLayout.list,
        results: unknown,
        selectedPlaceId: 'studio',
        options: real,
        locationKnown: false,
      ),
    ],
    verify: (_) => verify(() => search.search('escova', none)).called(1),
  );

  blocTest<DiscoverViewModel, DiscoverState>(
    'without the map, the layout stays on the list',
    build: build,
    act: (viewModel) => viewModel.setLayout(DiscoverLayout.map),
    expect: () => <DiscoverState>[],
  );

  blocTest<DiscoverViewModel, DiscoverState>(
    '"Mais perto" refused without the location searches without it',
    setUp: () {
      when(() => search.search(any(), any()))
          .thenAnswer((_) async => Success(unknown));
      when(
        () => search.search(
          '',
          const SearchFilters(sort: SearchSort.nearest, maxDistanceKm: 3),
        ),
      ).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: ConflictCodes.locationRequired),
        ),
      );
    },
    build: build,
    act: (viewModel) => viewModel.search(
      filters: const SearchFilters(sort: SearchSort.nearest, maxDistanceKm: 3),
    ),
    skip: 3,
    expect: () => [
      DiscoverState.success(
        query: '',
        filters: none,
        layout: DiscoverLayout.list,
        results: unknown,
        selectedPlaceId: 'studio',
        options: real,
        locationKnown: false,
      ),
    ],
    verify: (_) => verify(() => search.search('', none)).called(1),
  );

  blocTest<DiscoverViewModel, DiscoverState>(
    'another refusal is a failure with the search kept to try again',
    setUp: () => when(() => search.search(any(), any())).thenAnswer(
      (_) async =>
          const Failure(ConflictFailure(code: ConflictCodes.invalidFilter)),
    ),
    build: build,
    act: (viewModel) => viewModel.search(query: 'x'),
    skip: 1,
    expect: () => [
      const DiscoverState.failure(
        query: 'x',
        filters: none,
        layout: DiscoverLayout.list,
        failure: ConflictFailure(code: ConflictCodes.invalidFilter),
        options: real,
      ),
    ],
  );

  blocTest<DiscoverViewModel, DiscoverState>(
    'nothing found keeps the alternatives of the database (CLI-15b)',
    setUp: () => when(() => search.search(any(), any())).thenAnswer(
      (_) async => const Success(
        SearchResults(
          places: [],
          total: 0,
          cityName: 'Santo Antônio da Platina',
          latitude: -23.29,
          longitude: -50.07,
          alternatives: ['Escova', 'Corte'],
          locationKnown: false,
        ),
      ),
    ),
    build: build,
    act: (viewModel) => viewModel.search(query: 'escovaa'),
    skip: 1,
    verify: (viewModel) {
      final state = viewModel.state as DiscoverEmpty;
      expect(state.results.alternatives, ['Escova', 'Corte']);
      expect(state.locationKnown, isFalse);
    },
  );

  group('the filters sheet', () {
    blocTest<FiltersViewModel, FiltersState>(
      'has no "Quando", and learns that the location is unknown',
      build: () =>
          FiltersViewModel(search, query: '', filters: none, freeTime: false),
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const FiltersState.loading(filters: none, freeTime: false),
        const FiltersState.success(
          filters: none,
          total: 2,
          freeTime: false,
          locationKnown: false,
        ),
      ],
    );

    blocTest<FiltersViewModel, FiltersState>(
      'a distance refused without the location turns the chips off',
      setUp: () => when(() => search.search(any(), any())).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: ConflictCodes.locationRequired),
        ),
      ),
      build: () =>
          FiltersViewModel(search, query: '', filters: none, freeTime: false),
      act: (viewModel) =>
          viewModel.change(const SearchFilters(maxDistanceKm: 3)),
      skip: 1,
      expect: () => [
        const FiltersState.failure(
          filters: SearchFilters(maxDistanceKm: 3),
          failure: ConflictFailure(code: ConflictCodes.locationRequired),
          freeTime: false,
          locationKnown: false,
        ),
      ],
    );

    blocTest<FiltersViewModel, FiltersState>(
      'empty and other failures keep what was known',
      setUp: () {
        final answers = <Result<SearchResults>>[
          const Success(noPlaces),
          const Failure(NetworkFailure()),
        ];
        when(() => search.search(any(), any()))
            .thenAnswer((_) async => answers.removeAt(0));
      },
      build: () => FiltersViewModel(search, query: '', filters: none),
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.load();
      },
      expect: () => [
        const FiltersState.loading(filters: none),
        const FiltersState.empty(filters: none),
        const FiltersState.loading(filters: none),
        const FiltersState.failure(filters: none, failure: NetworkFailure()),
      ],
    );
  });
}
