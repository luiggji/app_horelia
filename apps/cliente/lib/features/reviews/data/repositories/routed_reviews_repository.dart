import 'package:horelia_cliente/features/establishment/data/repositories/supabase_place_repository.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [ReviewsRepository] with the real data on (spec 007, T090): what belongs
/// to the database (ids that are uuids) goes to [_real]; what belongs to the
/// demonstration places and appointments stays in [_demo], which never calls
/// the database.
class RoutedReviewsRepository implements ReviewsRepository {
  RoutedReviewsRepository({required this._real, required this._demo});

  final ReviewsRepository _real;
  final ReviewsRepository _demo;

  ReviewsRepository _by(String id) => isCatalogId(id) ? _real : _demo;

  @override
  Future<Result<ReviewContext>> context(String appointmentId) =>
      _by(appointmentId).context(appointmentId);

  @override
  Future<Result<UploadedPhoto>> uploadPhoto(
    ReviewPhotoDraft photo, {
    required String appointmentId,
  }) => _by(appointmentId).uploadPhoto(photo, appointmentId: appointmentId);

  @override
  Future<Result<MyReview>> submit(ReviewDraft draft) =>
      _by(draft.appointmentId).submit(draft);

  @override
  Future<Result<void>> delete(String reviewId) =>
      _by(reviewId).delete(reviewId);

  @override
  Future<Result<PlaceReviewsPage>> placeReviews(
    String placeId, {
    ReviewFilter filter = ReviewFilter.all,
    String? cursor,
  }) => _by(placeId).placeReviews(placeId, filter: filter, cursor: cursor);
}
