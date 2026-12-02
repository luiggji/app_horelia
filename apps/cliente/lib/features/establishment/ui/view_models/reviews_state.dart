import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_core/horelia_core.dart';

part 'reviews_state.freezed.dart';

/// What the list of a loaded tab is doing below the summary and the
/// filters.
enum ReviewsListStatus {
  /// Showing the reviews of the chosen filter.
  ready,

  /// Reading the first page of a filter just chosen.
  filtering,

  /// Reading the next page, below the reviews already shown.
  loadingMore,
}

/// The "Avaliações" tab of a place (CLI-24, spec 007).
@freezed
sealed class ReviewsState with _$ReviewsState {
  /// Before the reviews are asked for.
  const factory ReviewsState.initial() = ReviewsInitial;

  /// Asking for the first page.
  const factory ReviewsState.loading() = ReviewsLoading;

  /// The place has reviews: the latest answer of the database (its summary,
  /// filters and color), the chosen filter and the reviews read so far.
  const factory ReviewsState.success({
    required PlaceReviewsPage page,
    required List<PublicReview> reviews,
    @Default(ReviewFilter.all) ReviewFilter filter,

    /// The name of the chosen niche ("Tranças") as it was offered, so its
    /// chip keeps it when a new answer no longer offers that filter.
    String? filterName,
    @Default(ReviewsListStatus.ready) ReviewsListStatus status,

    /// The first page of the chosen filter could not be read: the list
    /// shows the failure with "Tentar de novo" under the filters.
    AppFailure? listFailure,

    /// The next page could not be read: the reviews stay, with a way to
    /// try again below them.
    AppFailure? moreFailure,
  }) = ReviewsSuccess;

  /// Nobody has a review of the place on the air (CLI-24 vazio).
  const factory ReviewsState.empty() = ReviewsEmpty;

  /// The first page could not be read.
  const factory ReviewsState.failure(AppFailure failure) = ReviewsFailure;
}

/// What the tab shows of a loaded state.
extension ReviewsShown on ReviewsSuccess {
  /// The summary, only from 3 reviews on the air (answer 5): below that the
  /// tab shows how many there are and no average, bars or highlights.
  RatingSummary? get summary =>
      page.totalLive >= minimumForSummary ? page.summary : null;

  /// How many reviews the place has on the air.
  int get totalLive => page.totalLive;

  /// The chosen filter brought nothing ("Nenhuma avaliação com este
  /// filtro." with "Ver todas").
  bool get filterIsEmpty =>
      status == ReviewsListStatus.ready &&
      listFailure == null &&
      reviews.isEmpty;

  /// Another page can be asked for now.
  bool get canLoadMore =>
      page.hasMore &&
      status == ReviewsListStatus.ready &&
      listFailure == null &&
      moreFailure == null;
}

/// From how many reviews on the air a place shows its rating (answer 5).
const int minimumForSummary = 3;
