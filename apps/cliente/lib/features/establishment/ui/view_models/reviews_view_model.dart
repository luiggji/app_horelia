import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The "Avaliações" tab of a place (CLI-24): the summary and what clients
/// wrote.
class ReviewsViewModel extends Cubit<ReviewsState> {
  ReviewsViewModel(this._places, {required this._placeId})
    : super(const ReviewsState.initial());

  final PlaceRepository _places;
  final String _placeId;

  /// Reads the reviews of the place.
  Future<void> load() async {
    emit(const ReviewsState.loading());
    final result = await _places.getReviews(_placeId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) when value.isEmpty => const ReviewsState.empty(),
      Success(:final value) => ReviewsState.success(reviews: value),
      Failure(:final failure) => ReviewsState.failure(failure),
    });
  }

  /// Shows the reviews of [filter].
  void selectFilter(ReviewFilter filter) {
    if (state case final ReviewsSuccess current) {
      emit(current.copyWith(filter: filter));
    }
  }
}
