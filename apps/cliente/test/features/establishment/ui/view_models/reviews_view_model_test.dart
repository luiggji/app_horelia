import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/private_media_access.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_view_model.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/place_reviews_fixtures.dart';

class _MockReviewsRepository extends Mock implements ReviewsRepository;

class _Media implements PrivateMediaAccess {
  @override
  Map<String, String> headersFor(String url) => {'apikey': 'key:$url'};
}

const ReviewFilter _unhas = ReviewFilter('unhas');
const ReviewFilter _cabelo = ReviewFilter('cabelo');

/// The ViewModel of the "Avaliações" tab (CLI-24, spec 007, T081).
void main() {
  late _MockReviewsRepository reviews;

  setUpAll(() => registerFallbackValue(ReviewFilter.all));

  setUp(() => reviews = _MockReviewsRepository());

  ReviewsViewModel build() => ReviewsViewModel(reviews, placeId: 'studio');

  void answer(
    Result<PlaceReviewsPage> result, {
    ReviewFilter filter = ReviewFilter.all,
    String? cursor,
  }) =>
      when(() => reviews.placeReviews('studio', filter: filter, cursor: cursor))
          .thenAnswer((_) async => result);

  /// A ViewModel already showing the first page of the board.
  Future<ReviewsViewModel> loaded() async {
    answer(Success(boardPage));
    final viewModel = build();
    addTearDown(viewModel.close);
    await viewModel.load();
    return viewModel;
  }

  ReviewsSuccess loadedWith(PlaceReviewsPage page) =>
      ReviewsState.success(page: page, reviews: page.reviews) as ReviewsSuccess;

  group('load', () {
    blocTest<ReviewsViewModel, ReviewsState>(
      'reads the first page of every review',
      setUp: () => answer(Success(boardPage)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ReviewsState.loading(),
        ReviewsState.success(page: boardPage, reviews: boardPage.reviews),
      ],
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'a place with no review on the air is empty',
      setUp: () => answer(const Success(emptyPage)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [ReviewsState.loading(), ReviewsState.empty()],
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'a failure is shown as it came, and "Tentar de novo" reads again',
      setUp: () => answer(const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        answer(Success(boardPage));
        await viewModel.retry();
      },
      expect: () => [
        const ReviewsState.loading(),
        const ReviewsState.failure(NetworkFailure()),
        const ReviewsState.loading(),
        ReviewsState.success(page: boardPage, reviews: boardPage.reviews),
      ],
    );

    test('an answer that comes after the tab closed is dropped', () async {
      final later = Completer<Result<PlaceReviewsPage>>();
      when(
        () => reviews.placeReviews(
          any(),
          filter: any(named: 'filter'),
          cursor: any(named: 'cursor'),
        ),
      ).thenAnswer((_) => later.future);
      final viewModel = build();

      final loading = viewModel.load();
      await viewModel.close();
      later.complete(Success(boardPage));
      await loading;

      expect(viewModel.state, const ReviewsState.loading());
    });
  });

  group('the rule of the 3 (answer 5)', () {
    test('below 3 reviews there is no summary', () {
      final few = loadedWith(fewPage);

      expect(few.summary, isNull);
      expect(few.totalLive, 2);
    });

    test('a summary the answer brings below 3 is not shown', () {
      final odd = loadedWith(
        fewPage.copyWith(summary: boardSummary, totalLive: 2),
      );

      expect(odd.summary, isNull);
    });

    test('from 3 reviews on the summary shows', () {
      expect(loadedWith(boardPage).summary, boardSummary);
      expect(
        loadedWith(boardPage.copyWith(totalLive: 3)).summary,
        boardSummary,
      );
    });
  });

  group('selectFilter (rule 14)', () {
    blocTest<ReviewsViewModel, ReviewsState>(
      'reads the filter from its first page, with nothing of the one before',
      setUp: () =>
          answer(Success(fewPage.copyWith(reviews: [juliana])), filter: _unhas),
      build: build,
      seed: () => loadedWith(boardPage),
      act: (viewModel) => viewModel.selectFilter(_unhas),
      expect: () => [
        ReviewsState.success(
          page: boardPage,
          reviews: const [],
          filter: _unhas,
          status: ReviewsListStatus.filtering,
        ),
        ReviewsState.success(
          page: fewPage.copyWith(reviews: [juliana]),
          reviews: [juliana],
          filter: _unhas,
        ),
      ],
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'a filter with no review is empty, and "Ver todas" goes back',
      setUp: () {
        answer(
          boardPage.copyWith(reviews: const []).asSuccess,
          filter: _cabelo,
        );
        answer(Success(boardPage));
      },
      build: build,
      seed: () => loadedWith(boardPage),
      act: (viewModel) async {
        await viewModel.selectFilter(_cabelo);
        expect((viewModel.state as ReviewsSuccess).filterIsEmpty, isTrue);
        await viewModel.showAll();
      },
      skip: 2,
      expect: () => [
        isA<ReviewsSuccess>().having(
          (state) => state.status,
          'status',
          ReviewsListStatus.filtering,
        ),
        ReviewsState.success(page: boardPage, reviews: boardPage.reviews),
      ],
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'the same filter again reads nothing',
      build: build,
      seed: () => loadedWith(boardPage),
      act: (viewModel) => viewModel.selectFilter(ReviewFilter.all),
      expect: () => const <ReviewsState>[],
      verify: (_) => verifyNever(
        () => reviews.placeReviews(
          any(),
          filter: any(named: 'filter'),
          cursor: any(named: 'cursor'),
        ),
      ),
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'a filter that fails keeps the summary and offers to try again',
      setUp: () => answer(const Failure(ServerFailure()), filter: _unhas),
      build: build,
      seed: () => loadedWith(boardPage),
      act: (viewModel) async {
        await viewModel.selectFilter(_unhas);
        answer(Success(fewPage), filter: _unhas);
        await viewModel.retry();
      },
      expect: () => [
        isA<ReviewsSuccess>(),
        ReviewsState.success(
          page: boardPage,
          reviews: const [],
          filter: _unhas,
          listFailure: const ServerFailure(),
        ),
        isA<ReviewsSuccess>().having(
          (state) => state.status,
          'status',
          ReviewsListStatus.filtering,
        ),
        ReviewsState.success(
          page: fewPage,
          reviews: fewPage.reviews,
          filter: _unhas,
        ),
      ],
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'every review leaving the air meanwhile shows the empty tab',
      setUp: () => answer(const Success(emptyPage), filter: _unhas),
      build: build,
      seed: () => loadedWith(boardPage),
      act: (viewModel) => viewModel.selectFilter(_unhas),
      skip: 1,
      expect: () => const [ReviewsState.empty()],
    );

    test('the answer of a filter left behind never lands', () async {
      final slow = Completer<Result<PlaceReviewsPage>>();
      when(() => reviews.placeReviews('studio', filter: _cabelo))
          .thenAnswer((_) => slow.future);
      answer(Success(fewPage), filter: _unhas);
      final viewModel = await loaded();

      final first = viewModel.selectFilter(_cabelo);
      await viewModel.selectFilter(_unhas);
      slow.complete(Success(boardPage));
      await first;

      final state = viewModel.state as ReviewsSuccess;
      expect(state.filter, _unhas);
      expect(state.reviews, fewPage.reviews);
    });

    test('nothing is chosen before the reviews are there', () async {
      final viewModel = build();
      addTearDown(viewModel.close);

      await viewModel.selectFilter(_unhas);

      expect(viewModel.state, const ReviewsState.initial());
    });
  });

  group('loadMore', () {
    final second = boardPage.copyWith(
      reviews: [reviewNumber(3), reviewNumber(4)],
      nextCursor: null,
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'adds the next page below, until the last one',
      setUp: () => answer(Success(second), cursor: 'cursor-2'),
      build: build,
      seed: () => loadedWith(boardPage),
      act: (viewModel) async {
        await viewModel.loadMore();
        // The last page: nothing more to ask.
        await viewModel.loadMore();
      },
      expect: () => [
        ReviewsState.success(
          page: boardPage,
          reviews: boardPage.reviews,
          status: ReviewsListStatus.loadingMore,
        ),
        ReviewsState.success(
          page: second,
          reviews: [...boardPage.reviews, reviewNumber(3), reviewNumber(4)],
        ),
      ],
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'a review already shown comes once',
      setUp: () => answer(
        Success(second.copyWith(reviews: [renata, reviewNumber(3)])),
        cursor: 'cursor-2',
      ),
      build: build,
      seed: () => loadedWith(boardPage),
      act: (viewModel) => viewModel.loadMore(),
      skip: 1,
      expect: () => [
        isA<ReviewsSuccess>().having((state) => state.reviews, 'reviews', [
          juliana,
          renata,
          reviewNumber(3),
        ]),
      ],
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'a page that fails keeps the reviews and can be asked again',
      setUp: () => answer(const Failure(NetworkFailure()), cursor: 'cursor-2'),
      build: build,
      seed: () => loadedWith(boardPage),
      act: (viewModel) async {
        await viewModel.loadMore();
        // Not again by the scroll while the failure shows.
        await viewModel.loadMore();
        answer(Success(second), cursor: 'cursor-2');
        await viewModel.retryMore();
      },
      expect: () => [
        isA<ReviewsSuccess>(),
        ReviewsState.success(
          page: boardPage,
          reviews: boardPage.reviews,
          moreFailure: const NetworkFailure(),
        ),
        ReviewsState.success(page: boardPage, reviews: boardPage.reviews),
        isA<ReviewsSuccess>(),
        isA<ReviewsSuccess>().having(
          (state) => state.reviews.length,
          'reviews',
          4,
        ),
      ],
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'the next page follows the chosen filter',
      setUp: () => answer(Success(second), filter: _unhas, cursor: 'cursor-2'),
      build: build,
      seed: () => ReviewsState.success(
        page: boardPage,
        reviews: boardPage.reviews,
        filter: _unhas,
      ),
      act: (viewModel) => viewModel.loadMore(),
      verify: (_) => verify(
        () =>
            reviews.placeReviews('studio', filter: _unhas, cursor: 'cursor-2'),
      ).called(1),
    );

    blocTest<ReviewsViewModel, ReviewsState>(
      'a page that comes after the filter changed is dropped',
      setUp: () {
        when(() => reviews.placeReviews('studio', cursor: 'cursor-2'))
            .thenAnswer(
              (_) => Future.delayed(Duration.zero, () => Success(second)),
            );
        answer(Success(fewPage), filter: _unhas);
      },
      build: build,
      seed: () => loadedWith(boardPage),
      act: (viewModel) async {
        final more = viewModel.loadMore();
        await viewModel.selectFilter(_unhas);
        await more;
      },
      verify: (viewModel) {
        final state = viewModel.state as ReviewsSuccess;
        expect(state.filter, _unhas);
        expect(state.reviews, fewPage.reviews);
      },
    );

    test('retryMore without a failure does nothing', () async {
      final viewModel = await loaded();

      await viewModel.retryMore();

      expect(viewModel.state, loadedWith(boardPage));
    });
  });

  test('the photos open with what the media access says', () {
    final viewModel = ReviewsViewModel(
      reviews,
      placeId: 'studio',
      media: _Media(),
    );
    addTearDown(viewModel.close);

    expect(viewModel.photoHeaders('u'), {'apikey': 'key:u'});
    expect(build().photoHeaders('u'), isEmpty);
  });
}

extension on PlaceReviewsPage {
  Result<PlaceReviewsPage> get asSuccess => Success(this);
}
