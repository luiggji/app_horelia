import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/review_photo_request.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/salon_reviews_state.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/salon_reviews_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/review_fixtures.dart';

class _MockRepository extends Mock implements SalonReviewsRepository;

const salonId = '7b1e0c62-4f0a-4c39-9a51-0000000000e1';

void main() {
  late _MockRepository repository;
  final patricia = salonReview('r1');
  final juliana = salonReview('r2', author: 'Juliana M.', reply: reviewReply());
  final page = reviewsPage([patricia, juliana], nextCursor: 'c1');
  final empty = reviewsPage([]);

  setUpAll(() => registerFallbackValue(ReviewFilter.all));

  setUp(() => repository = _MockRepository());

  void answer(
    Result<SalonReviewsPage> result, {
    ReviewFilter? filter,
    String? cursor,
  }) {
    when(
      () => repository.list(
        salonId,
        filter: filter ?? any(named: 'filter'),
        cursor: cursor ?? any(named: 'cursor'),
      ),
    ).thenAnswer((_) async => result);
  }

  SalonReviewsViewModel build() =>
      SalonReviewsViewModel(repository, establishmentId: salonId);

  test('starts empty-handed', () {
    final viewModel = build();
    expect(viewModel.state, const SalonReviewsState.initial());
    expect(viewModel.filter, ReviewFilter.all);
    expect(viewModel.page, isNull);
  });

  blocTest<SalonReviewsViewModel, SalonReviewsState>(
    'opens "Todas" with the reviews',
    setUp: () => answer(Success(page)),
    build: build,
    act: (viewModel) => viewModel.open(),
    expect: () => [
      const SalonReviewsState.loading(filter: ReviewFilter.all),
      SalonReviewsState.success(filter: ReviewFilter.all, page: page),
    ],
  );

  blocTest<SalonReviewsViewModel, SalonReviewsState>(
    'without reviews it is empty, with the summary',
    setUp: () => answer(Success(empty)),
    build: build,
    act: (viewModel) => viewModel.open(),
    expect: () => [
      const SalonReviewsState.loading(filter: ReviewFilter.all),
      SalonReviewsState.empty(filter: ReviewFilter.all, page: empty),
    ],
  );

  blocTest<SalonReviewsViewModel, SalonReviewsState>(
    'a failure shows the error and "Tentar de novo" loads again',
    setUp: () => answer(const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) async {
      await viewModel.open();
      answer(Success(page));
      await viewModel.retry();
    },
    expect: () => [
      const SalonReviewsState.loading(filter: ReviewFilter.all),
      const SalonReviewsState.failure(
        filter: ReviewFilter.all,
        failure: NetworkFailure(),
      ),
      const SalonReviewsState.loading(filter: ReviewFilter.all),
      SalonReviewsState.success(filter: ReviewFilter.all, page: page),
    ],
  );

  blocTest<SalonReviewsViewModel, SalonReviewsState>(
    '"Sem resposta" loads its own first page; all answered is empty',
    setUp: () {
      answer(Success(page), filter: ReviewFilter.all);
      answer(Success(empty), filter: ReviewFilter.unanswered);
    },
    build: build,
    act: (viewModel) async {
      await viewModel.open();
      await viewModel.setFilter(ReviewFilter.unanswered);
      // The same filter again does nothing.
      await viewModel.setFilter(ReviewFilter.unanswered);
    },
    skip: 2,
    expect: () => [
      const SalonReviewsState.loading(filter: ReviewFilter.unanswered),
      SalonReviewsState.empty(filter: ReviewFilter.unanswered, page: empty),
    ],
    verify: (_) =>
        verify(() => repository.list(salonId, filter: ReviewFilter.unanswered))
            .called(1),
  );

  test('a filter changed meanwhile drops the older answer (rule 14)', () async {
    final slow = Completer<Result<SalonReviewsPage>>();
    when(() => repository.list(salonId)).thenAnswer((_) => slow.future);
    when(() => repository.list(salonId, filter: ReviewFilter.unanswered))
        .thenAnswer((_) async => Success(reviewsPage([patricia])));
    final viewModel = build();
    final opening = viewModel.open();
    await viewModel.setFilter(ReviewFilter.unanswered);
    slow.complete(Success(page));
    await opening;
    expect(viewModel.filter, ReviewFilter.unanswered);
    expect(viewModel.page?.reviews, [patricia]);
    await viewModel.close();
  });

  blocTest<SalonReviewsViewModel, SalonReviewsState>(
    'the next page joins the list, without repeating a review',
    setUp: () {
      answer(Success(page));
      final next = reviewsPage([juliana, salonReview('r3')]);
      when(() => repository.list(salonId, cursor: 'c1'))
          .thenAnswer((_) async => Success(next));
    },
    build: build,
    act: (viewModel) async {
      await viewModel.open();
      await viewModel.loadMore();
      // No cursor left: nothing more is asked.
      await viewModel.loadMore();
    },
    skip: 2,
    expect: () => [
      SalonReviewsState.success(
        filter: ReviewFilter.all,
        page: page,
        loadingMore: true,
      ),
      isA<SalonReviewsSuccess>()
          .having((s) => s.loadingMore, 'loadingMore', isFalse)
          .having((s) => [for (final r in s.page.reviews) r.id], 'reviews', [
            'r1',
            'r2',
            'r3',
          ])
          .having((s) => s.page.nextCursor, 'cursor', isNull),
    ],
  );

  blocTest<SalonReviewsViewModel, SalonReviewsState>(
    'a failed next page keeps the list and says so',
    setUp: () {
      answer(Success(page));
      when(() => repository.list(salonId, cursor: 'c1'))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
    },
    build: build,
    act: (viewModel) async {
      await viewModel.open();
      await viewModel.loadMore();
    },
    skip: 3,
    expect: () => [
      SalonReviewsState.success(
        filter: ReviewFilter.all,
        page: page,
        moreFailure: const NetworkFailure(),
      ),
    ],
  );

  blocTest<SalonReviewsViewModel, SalonReviewsState>(
    'the professional gets the list without replying',
    setUp: () => answer(Success(reviewsPage([patricia], owner: false))),
    build: build,
    act: (viewModel) => viewModel.open(),
    verify: (viewModel) {
      expect(viewModel.page?.canReply, isFalse);
      expect(viewModel.page?.reviews, [patricia]);
    },
  );

  blocTest<SalonReviewsViewModel, SalonReviewsState>(
    'a reply published or removed updates the card and the count',
    setUp: () => answer(Success(page)),
    build: build,
    act: (viewModel) async {
      await viewModel.open();
      viewModel
        ..replaced(patricia.copyWith(reply: reviewReply()))
        ..replaced(juliana.copyWith(reply: null))
        // A review that is not on the list changes nothing.
        ..replaced(salonReview('other'));
    },
    skip: 2,
    expect: () => [
      isA<SalonReviewsSuccess>()
          .having((s) => s.page.summary.unanswered, 'unanswered', 0)
          .having((s) => s.page.reviews.first.reply, 'reply', isNotNull),
      isA<SalonReviewsSuccess>()
          .having((s) => s.page.summary.unanswered, 'unanswered', 1)
          .having((s) => s.page.reviews.last.reply, 'reply', isNull),
    ],
  );

  blocTest<SalonReviewsViewModel, SalonReviewsState>(
    'a request registered shows on its card',
    setUp: () => answer(Success(page)),
    build: build,
    act: (viewModel) async {
      await viewModel.open();
      viewModel.reportOpened('r1', reviewReport(ReviewReportStatus.open));
    },
    skip: 2,
    expect: () => [
      isA<SalonReviewsSuccess>().having(
        (s) => s.page.reviews.first.report?.status,
        'report',
        ReviewReportStatus.open,
      ),
    ],
  );

  blocTest<SalonReviewsViewModel, SalonReviewsState>(
    'nothing to replace or load before the list is there',
    build: build,
    act: (viewModel) async {
      viewModel
        ..replaced(patricia)
        ..reportOpened('r1', reviewReport(ReviewReportStatus.open));
      await viewModel.loadMore();
    },
    expect: () => <SalonReviewsState>[],
  );

  blocTest<SalonReviewsViewModel, SalonReviewsState>(
    'a link with an id that is not a salon is not found, without asking '
    '(rule 15)',
    build: () => SalonReviewsViewModel(repository, establishmentId: 'abc'),
    act: (viewModel) => viewModel.open(),
    expect: () => [
      const SalonReviewsState.failure(
        filter: ReviewFilter.all,
        failure: NotFoundFailure(),
      ),
    ],
    verify: (_) => verifyNever(
      () => repository.list(
        any(),
        filter: any(named: 'filter'),
        cursor: any(named: 'cursor'),
      ),
    ),
  );

  test('the photo address comes from the repository', () {
    final request = ReviewPhotoRequest(
      url: Uri.parse('https://x/a.jpg'),
      headers: const {},
    );
    when(() => repository.photo('a.jpg')).thenReturn(request);
    expect(build().photo('a.jpg'), request);
  });
}
