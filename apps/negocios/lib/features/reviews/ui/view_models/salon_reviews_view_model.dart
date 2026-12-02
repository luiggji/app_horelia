import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/review_photo_request.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/salon_reviews_state.dart';

/// NGW-05: the reviews of a salon, the newest first, with the filters
/// "Todas" and "Sem resposta" and the pages (FR-029). What each person may
/// do comes from the server (`can_reply`); the professional gets the list
/// without actions.
class SalonReviewsViewModel extends Cubit<SalonReviewsState> {
  SalonReviewsViewModel(this._repository, {required this.establishmentId})
    : super(const SalonReviewsState.initial());

  final SalonReviewsRepository _repository;
  final String establishmentId;

  /// Each load has its number; an answer to an older one is dropped, so a
  /// filter changed meanwhile never shows the other filter (rule 14).
  int _request = 0;

  ReviewFilter get filter => switch (state) {
    SalonReviewsInitial() => ReviewFilter.all,
    SalonReviewsLoading(:final filter) ||
    SalonReviewsSuccess(:final filter) ||
    SalonReviewsEmpty(:final filter) ||
    SalonReviewsFailure(:final filter) => filter,
  };

  /// The page as loaded, while there is one.
  SalonReviewsPage? get page => switch (state) {
    SalonReviewsSuccess(:final page) || SalonReviewsEmpty(:final page) => page,
    _ => null,
  };

  Future<void> open() => _load(ReviewFilter.all);

  Future<void> retry() => _load(filter);

  /// Changing the filter forgets the reviews of the other one and loads
  /// the first page again (rule 14).
  Future<void> setFilter(ReviewFilter value) async {
    if (value == filter && state is! SalonReviewsFailure) return;
    await _load(value);
  }

  Future<void> _load(ReviewFilter value) async {
    final request = ++_request;
    if (!isSalonId(establishmentId)) {
      emit(
        SalonReviewsState.failure(
          filter: value,
          failure: const NotFoundFailure(),
        ),
      );
      return;
    }
    emit(SalonReviewsState.loading(filter: value));
    final result = await _repository.list(establishmentId, filter: value);
    if (isClosed || request != _request) return;
    emit(switch (result) {
      Success(value: final page) when page.reviews.isEmpty =>
        SalonReviewsState.empty(filter: value, page: page),
      Success(value: final page) => SalonReviewsState.success(
        filter: value,
        page: page,
      ),
      Failure(:final failure) => SalonReviewsState.failure(
        filter: value,
        failure: failure,
      ),
    });
  }

  /// The next page, when there is one; a failure keeps what is on screen.
  Future<void> loadMore() async {
    final current = state;
    if (current is! SalonReviewsSuccess ||
        current.loadingMore ||
        current.page.nextCursor == null) {
      return;
    }
    final request = _request;
    emit(current.copyWith(loadingMore: true, moreFailure: null));
    final result = await _repository.list(
      establishmentId,
      filter: current.filter,
      cursor: current.page.nextCursor,
    );
    if (isClosed || request != _request) return;
    final latest = state;
    if (latest is! SalonReviewsSuccess) return;
    emit(switch (result) {
      Success(:final value) => latest.copyWith(
        loadingMore: false,
        page: latest.page.copyWith(
          reviews: [
            ...latest.page.reviews,
            for (final review in value.reviews)
              if (!latest.page.reviews.any((r) => r.id == review.id)) review,
          ],
          nextCursor: value.nextCursor,
          summary: value.summary,
          canReply: value.canReply,
          role: value.role,
        ),
      ),
      Failure(:final failure) => latest.copyWith(
        loadingMore: false,
        moreFailure: failure,
      ),
    });
  }

  /// [review] as the server answered after a reply was published, edited
  /// or removed. The "Sem resposta" count follows the change of the mark.
  void replaced(SalonReview review) {
    final current = state;
    if (current is! SalonReviewsSuccess) return;
    final index = current.page.reviews.indexWhere((r) => r.id == review.id);
    if (index < 0) return;
    final before = current.page.reviews[index];
    final summary = current.page.summary;
    final delta = (review.unanswered ? 1 : 0) - (before.unanswered ? 1 : 0);
    emit(
      current.copyWith(
        page: current.page.copyWith(
          reviews: [...current.page.reviews]..[index] = review,
          summary: summary.copyWith(
            unanswered: (summary.unanswered + delta).clamp(0, summary.count),
          ),
        ),
      ),
    );
  }

  /// The request for analysis registered (or the one already open).
  void reportOpened(String reviewId, ReviewReport report) {
    final current = state;
    if (current is! SalonReviewsSuccess) return;
    emit(
      current.copyWith(
        page: current.page.copyWith(
          reviews: [
            for (final review in current.page.reviews)
              if (review.id == reviewId)
                review.copyWith(report: report)
              else
                review,
          ],
        ),
      ),
    );
  }

  /// How the card loads the file [path] of a photo.
  ReviewPhotoRequest? photo(String path) => _repository.photo(path);
}
