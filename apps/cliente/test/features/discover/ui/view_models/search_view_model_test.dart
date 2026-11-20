import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/search_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/search_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockSearchRepository extends Mock implements SearchRepository;

void main() {
  late _MockSearchRepository search;
  const recent = SearchSuggestions(recent: ['manicure']);
  const forEs = SearchSuggestions(
    services: [
      ServiceSuggestion(
        name: 'Escova modelada',
        nicheName: 'Cabelo',
        placeCount: 8,
      ),
    ],
    recent: ['manicure'],
  );

  setUp(() {
    search = _MockSearchRepository();
    when(() => search.suggestions(''))
        .thenAnswer((_) async => const Success(recent));
    when(() => search.suggestions('es'))
        .thenAnswer((_) async => const Success(forEs));
    when(() => search.clearRecent())
        .thenAnswer((_) async => const Success(null));
  });

  SearchViewModel build() => SearchViewModel(search);

  test('starts with nothing typed', () {
    expect(build().state, const SearchState.initial());
  });

  blocTest<SearchViewModel, SearchState>(
    'brings the recent searches, then suggestions for what is typed',
    build: build,
    act: (viewModel) async {
      await viewModel.queryChanged('');
      await viewModel.queryChanged('es');
    },
    expect: () => const [
      SearchState.loading(query: ''),
      SearchState.success(query: '', suggestions: recent),
      SearchState.loading(query: 'es'),
      SearchState.success(query: 'es', suggestions: forEs),
    ],
  );

  blocTest<SearchViewModel, SearchState>(
    'is empty when there is nothing to suggest',
    setUp: () =>
        when(() => search.suggestions('xyz'))
            .thenAnswer((_) async => const Success(SearchSuggestions())),
    build: build,
    act: (viewModel) => viewModel.queryChanged('xyz'),
    expect: () => const [
      SearchState.loading(query: 'xyz'),
      SearchState.empty(query: 'xyz'),
    ],
  );

  blocTest<SearchViewModel, SearchState>(
    'shows the failure',
    setUp: () =>
        when(() => search.suggestions('es'))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.queryChanged('es'),
    expect: () => const [
      SearchState.loading(query: 'es'),
      SearchState.failure(query: 'es', failure: NetworkFailure()),
    ],
  );

  blocTest<SearchViewModel, SearchState>(
    'shows only the suggestions for the latest text',
    setUp: () {
      final slow = Completer<Result<SearchSuggestions>>();
      when(() => search.suggestions('e')).thenAnswer((_) => slow.future);
      addTearDown(() => slow.complete(const Success(SearchSuggestions())));
    },
    build: build,
    act: (viewModel) async {
      unawaited(viewModel.queryChanged('e'));
      await viewModel.queryChanged('es');
    },
    expect: () => const [
      SearchState.loading(query: 'e'),
      SearchState.loading(query: 'es'),
      SearchState.success(query: 'es', suggestions: forEs),
    ],
  );

  group('recent searches', () {
    blocTest<SearchViewModel, SearchState>(
      'are forgotten at once, keeping the other suggestions',
      build: build,
      seed: () => const SearchState.success(query: 'es', suggestions: forEs),
      act: (viewModel) => viewModel.clearRecent(),
      expect: () => [
        SearchState.success(
          query: 'es',
          suggestions: forEs.copyWith(recent: const []),
        ),
      ],
      verify: (_) => verify(() => search.clearRecent()).called(1),
    );

    blocTest<SearchViewModel, SearchState>(
      'leave the screen empty when they were all there was',
      build: build,
      seed: () => const SearchState.success(query: '', suggestions: recent),
      act: (viewModel) => viewModel.clearRecent(),
      expect: () => const [SearchState.empty(query: '')],
    );

    blocTest<SearchViewModel, SearchState>(
      'come back when they could not be forgotten',
      setUp: () =>
          when(() => search.clearRecent())
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: () => const SearchState.success(query: '', suggestions: recent),
      act: (viewModel) => viewModel.clearRecent(),
      expect: () => const [
        SearchState.empty(query: ''),
        SearchState.success(query: '', suggestions: recent),
      ],
    );

    blocTest<SearchViewModel, SearchState>(
      'need suggestions on screen',
      build: build,
      act: (viewModel) => viewModel.clearRecent(),
      expect: () => const <SearchState>[],
      verify: (_) => verifyNever(() => search.clearRecent()),
    );
  });
}
