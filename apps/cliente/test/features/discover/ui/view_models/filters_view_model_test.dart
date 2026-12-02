import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_b_fixtures.dart';

class _MockSearchRepository extends Mock implements SearchRepository;

void main() {
  late _MockSearchRepository search;
  const today = SearchFilters(when: SearchWhen.today);
  const near = SearchFilters(when: SearchWhen.today, maxDistanceKm: 1);

  setUpAll(() => registerFallbackValue(const SearchFilters()));

  setUp(() {
    search = _MockSearchRepository();
    when(() => search.search(any(), any()))
        .thenAnswer((_) async => Success(twoPlaces));
  });

  FiltersViewModel build() =>
      FiltersViewModel(search, query: 'manicure', filters: today);

  test('starts with the filters in use, before counting', () {
    final viewModel = build();
    expect(viewModel.state, const FiltersState.initial(filters: today));
    expect(viewModel.query, 'manicure');
  });

  blocTest<FiltersViewModel, FiltersState>(
    'counts the places for the filters in use',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      FiltersState.loading(filters: today),
      FiltersState.success(filters: today, total: 2),
    ],
    verify: (_) => verify(() => search.search('manicure', today)).called(1),
  );

  group('the line "Nota" (spec 007, P1)', () {
    const four = SearchFilters(when: SearchWhen.today, minRating: 4);
    const fourHalf = SearchFilters(when: SearchWhen.today, minRating: 4.5);

    blocTest<FiltersViewModel, FiltersState>(
      'one rating at a time, each counting again',
      build: build,
      act: (viewModel) async {
        await viewModel.chooseMinRating(4);
        await viewModel.chooseMinRating(4.5);
      },
      expect: () => const [
        FiltersState.loading(filters: four),
        FiltersState.success(filters: four, total: 2),
        FiltersState.loading(filters: fourHalf),
        FiltersState.success(filters: fourHalf, total: 2),
      ],
      verify: (_) {
        verify(() => search.search('manicure', four)).called(1);
        verify(() => search.search('manicure', fourHalf)).called(1);
      },
    );

    blocTest<FiltersViewModel, FiltersState>(
      'tapping the chosen one takes it off',
      build: () =>
          FiltersViewModel(search, query: 'manicure', filters: fourHalf),
      act: (viewModel) => viewModel.chooseMinRating(4.5),
      expect: () => const [
        FiltersState.loading(filters: today),
        FiltersState.success(filters: today, total: 2),
      ],
    );

    blocTest<FiltersViewModel, FiltersState>(
      '"limpar" takes it off too',
      build: () =>
          FiltersViewModel(search, query: 'manicure', filters: fourHalf),
      act: (viewModel) => viewModel.clear(),
      verify: (viewModel) => expect(viewModel.state.filters.minRating, isNull),
    );
  });

  blocTest<FiltersViewModel, FiltersState>(
    'counts again at each change',
    build: build,
    act: (viewModel) => viewModel.change(near),
    expect: () => const [
      FiltersState.loading(filters: near),
      FiltersState.success(filters: near, total: 2),
    ],
    verify: (_) => verify(() => search.search('manicure', near)).called(1),
  );

  blocTest<FiltersViewModel, FiltersState>(
    'says when no place matches',
    setUp: () =>
        when(() => search.search(any(), any()))
            .thenAnswer((_) async => const Success(noPlaces)),
    build: build,
    act: (viewModel) => viewModel.change(near),
    expect: () => const [
      FiltersState.loading(filters: near),
      FiltersState.empty(filters: near),
    ],
  );

  blocTest<FiltersViewModel, FiltersState>(
    'keeps the choice when the places cannot be counted',
    setUp: () =>
        when(() => search.search(any(), any()))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.change(near),
    expect: () => const [
      FiltersState.loading(filters: near),
      FiltersState.failure(filters: near, failure: NetworkFailure()),
    ],
  );

  blocTest<FiltersViewModel, FiltersState>(
    '"limpar" goes back to no filter',
    build: build,
    act: (viewModel) => viewModel.clear(),
    expect: () => const [
      FiltersState.loading(filters: SearchFilters()),
      FiltersState.success(filters: SearchFilters(), total: 2),
    ],
  );

  blocTest<FiltersViewModel, FiltersState>(
    'shows only the count of the latest choice',
    setUp: () {
      final slow = Completer<Result<SearchResults>>();
      when(() => search.search(any(), near)).thenAnswer((_) => slow.future);
      addTearDown(() => slow.complete(const Success(noPlaces)));
    },
    build: build,
    act: (viewModel) async {
      unawaited(viewModel.change(near));
      await viewModel.clear();
    },
    expect: () => const [
      FiltersState.loading(filters: near),
      FiltersState.loading(filters: SearchFilters()),
      FiltersState.success(filters: SearchFilters(), total: 2),
    ],
  );
}
