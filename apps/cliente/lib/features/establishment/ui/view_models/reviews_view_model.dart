import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/private_media_access.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_state.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// The "Avaliações" tab of a place (CLI-24, spec 007): the summary, the
/// filters and the reviews, page by page, as the database answers them.
/// Everyone reads it, with an account or not.
class ReviewsViewModel extends Cubit<ReviewsState> {
  ReviewsViewModel(
    this._reviews, {
    required this._placeId,
    this._media = PrivateMediaAccess.none,
  }) : super(const ReviewsState.initial());

  final ReviewsRepository _reviews;
  final String _placeId;
  final PrivateMediaAccess _media;

  /// Grows with every read, so the answer of a filter left behind (or of a
  /// page of it) never lands on the one chosen after it (rule 14).
  int _request = 0;

  /// What a photo of a review needs to open: the photos live in a private
  /// bucket, read with the publishable key and the session (contracts/app.md).
  Map<String, String> photoHeaders(String url) => _media.headersFor(url);

  /// Reads the first page of every review.
  Future<void> load() async {
    final request = ++_request;
    emit(const ReviewsState.loading());
    final result = await _reviews.placeReviews(_placeId);
    if (isClosed || request != _request) return;
    emit(switch (result) {
      Success(value: final page) when page.isEmpty =>
        const ReviewsState.empty(),
      Success(value: final page) => ReviewsState.success(
        page: page,
        reviews: page.reviews,
      ),
      Failure(:final failure) => ReviewsState.failure(failure),
    });
  }

  /// Shows the reviews of [filter]: the list starts again from its first
  /// page, nothing of the filter before stays (rule 14).
  Future<void> selectFilter(ReviewFilter filter) async {
    final current = state;
    if (current is! ReviewsSuccess) return;
    if (current.filter == filter &&
        current.listFailure == null &&
        current.status != ReviewsListStatus.filtering) {
      return;
    }
    final request = ++_request;
    emit(
      current.copyWith(
        filter: filter,
        reviews: const [],
        status: ReviewsListStatus.filtering,
        listFailure: null,
        moreFailure: null,
      ),
    );
    final result = await _reviews.placeReviews(_placeId, filter: filter);
    if (isClosed || request != _request) return;
    final now = state;
    if (now is! ReviewsSuccess) return;
    emit(switch (result) {
      // Every review left the air meanwhile.
      Success(value: final page) when page.isEmpty =>
        const ReviewsState.empty(),
      Success(value: final page) => now.copyWith(
        page: page,
        reviews: page.reviews,
        status: ReviewsListStatus.ready,
      ),
      Failure(:final failure) => now.copyWith(
        status: ReviewsListStatus.ready,
        listFailure: failure,
      ),
    });
  }

  /// "Ver todas", from a filter with no review.
  Future<void> showAll() => selectFilter(ReviewFilter.all);

  /// "Tentar de novo": the first page again, of the chosen filter when the
  /// tab is already loaded.
  Future<void> retry() async {
    if (state case ReviewsSuccess(:final filter, listFailure: _?)) {
      await selectFilter(filter);
    } else {
      await load();
    }
  }

  /// Reads the next page of the chosen filter, below the ones shown. Does
  /// nothing on the last page or while another read is going.
  Future<void> loadMore() async {
    final current = state;
    if (current is! ReviewsSuccess || !current.canLoadMore) return;
    final request = ++_request;
    emit(current.copyWith(status: ReviewsListStatus.loadingMore));
    final result = await _reviews.placeReviews(
      _placeId,
      filter: current.filter,
      cursor: current.page.nextCursor,
    );
    if (isClosed || request != _request) return;
    final now = state;
    if (now is! ReviewsSuccess) return;
    emit(switch (result) {
      Success(value: final page) => now.copyWith(
        page: page,
        reviews: [
          ...now.reviews,
          // A review already shown (one published between two pages moves
          // the rest down) comes once.
          for (final review in page.reviews)
            if (!now.reviews.any((shown) => shown.id == review.id)) review,
        ],
        status: ReviewsListStatus.ready,
      ),
      Failure(:final failure) => now.copyWith(
        status: ReviewsListStatus.ready,
        moreFailure: failure,
      ),
    });
  }

  /// "Tentar de novo" below the list, after a page that failed.
  Future<void> retryMore() async {
    if (state case final ReviewsSuccess current
        when current.moreFailure != null) {
      emit(current.copyWith(moreFailure: null));
      await loadMore();
    }
  }
}
