import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';

part 'salon_reviews_state.freezed.dart';

/// NGW-05: the reviews of the salon under one filter.
@freezed
sealed class SalonReviewsState with _$SalonReviewsState {
  const factory SalonReviewsState.initial() = SalonReviewsInitial;

  /// The first page of [filter] is on its way (skeleton).
  const factory SalonReviewsState.loading({required ReviewFilter filter}) =
      SalonReviewsLoading;

  /// [page] holds every review loaded so far; [loadingMore] while the next
  /// page comes, [moreFailure] when it did not.
  const factory SalonReviewsState.success({
    required ReviewFilter filter,
    required SalonReviewsPage page,
    @Default(false) bool loadingMore,
    AppFailure? moreFailure,
  }) = SalonReviewsSuccess;

  /// No review under [filter]: "Ainda sem avaliações" for all, "Tudo
  /// respondido" for the unanswered. [page] still brings the summary.
  const factory SalonReviewsState.empty({
    required ReviewFilter filter,
    required SalonReviewsPage page,
  }) = SalonReviewsEmpty;

  const factory SalonReviewsState.failure({
    required ReviewFilter filter,
    required AppFailure failure,
  }) = SalonReviewsFailure;
}
