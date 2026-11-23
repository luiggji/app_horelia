import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_core/horelia_core.dart';

part 'reviews_state.freezed.dart';

/// Which reviews the "Avaliações" tab shows (the chips of CLI-24).
@freezed
sealed class ReviewFilter with _$ReviewFilter {
  /// Every review ("Todas").
  const factory ReviewFilter.all() = ReviewFilterAll;

  /// Only the ones with photos ("Com fotos").
  const factory ReviewFilter.withPhotos() = ReviewFilterWithPhotos;

  /// Only the ones about a type of service ("Cabelo").
  const factory ReviewFilter.category(String name) = ReviewFilterCategory;
}

/// The "Avaliações" tab of a place (CLI-24).
@freezed
sealed class ReviewsState with _$ReviewsState {
  /// Before the reviews are asked for.
  const factory ReviewsState.initial() = ReviewsInitial;

  /// Asking for the reviews.
  const factory ReviewsState.loading() = ReviewsLoading;

  /// The reviews of the place and the chip chosen above them.
  const factory ReviewsState.success({
    required PlaceReviews reviews,
    @Default(ReviewFilter.all()) ReviewFilter filter,
  }) = ReviewsSuccess;

  /// Nobody reviewed the place yet (CLI-24 vazio).
  const factory ReviewsState.empty() = ReviewsEmpty;

  /// The reviews could not be read.
  const factory ReviewsState.failure(AppFailure failure) = ReviewsFailure;
}

/// What the tab shows of its reviews.
extension ReviewsShown on ReviewsSuccess {
  /// The reviews the chosen chip lets through.
  List<Review> get visible => [
    for (final review in reviews.reviews)
      if (switch (filter) {
        ReviewFilterAll() => true,
        ReviewFilterWithPhotos() => review.photos.isNotEmpty,
        ReviewFilterCategory(:final name) => review.category == name,
      })
        review,
  ];
}
