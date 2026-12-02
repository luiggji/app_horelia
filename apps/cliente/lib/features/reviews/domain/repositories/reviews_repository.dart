import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo_draft.dart';
import 'package:horelia_core/horelia_core.dart';

/// The reviews of the client and the reviews of a place (spec 007,
/// contracts/app.md, "Feature reviews"). Every rule is the database's: the
/// repository asks and turns each refusal into a failure.
abstract interface class ReviewsRepository {
  /// Whether [appointmentId] can be reviewed now, with what the screen
  /// shows. `NotFoundFailure` when it does not exist or is not hers (the
  /// same answer, so ids are not revealed); `UnauthenticatedFailure` for a
  /// guest.
  Future<Result<ReviewContext>> context(String appointmentId);

  /// Puts both versions of [photo] of the review of [appointmentId] in the
  /// storage. On a failure nothing of the draft changes; `NetworkFailure`
  /// without internet.
  Future<Result<UploadedPhoto>> uploadPhoto(
    ReviewPhotoDraft photo, {
    required String appointmentId,
  });

  /// Publishes the review. Every photo of [draft] must be uploaded first.
  /// The same `requestId` answers the review already made (rule 13).
  /// Refusals: `ConflictFailure` with `review_window_closed`,
  /// `review_already_exists`, `review_not_allowed`,
  /// `photo_authorization_required`, `review_photo_invalid` or
  /// `account_deleted`; `NotFoundFailure`.
  Future<Result<MyReview>> submit(ReviewDraft draft);

  /// Deletes her review, in whatever situation. `NotFoundFailure` when it
  /// does not exist or is not hers.
  Future<Result<void>> delete(String reviewId);

  /// One page of the reviews of a place, the latest first. A [cursor] from
  /// the page before brings the next one. `NotFoundFailure` when the place
  /// is not public.
  Future<Result<PlaceReviewsPage>> placeReviews(
    String placeId, {
    ReviewFilter filter = ReviewFilter.all,
    String? cursor,
  });
}
