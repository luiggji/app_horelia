import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/place_review_stats.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/review_photo_request.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';

/// The salon's reviews (NGW-05; rpc-salao-e-admin.md, "Salão"). The server
/// decides who replies, what is on the air and whether a request is
/// accepted (rule 17); the app only shows it.
///
/// Refusals: `PermissionFailure` (`forbidden`), `NotFoundFailure`
/// (`not_found`, also for a review of another salon) and the
/// `ConflictFailure` codes of [SalonReviewCodes].
abstract interface class SalonReviewsRepository {
  /// One page of the reviews of [establishmentId], from [cursor].
  Future<Result<SalonReviewsPage>> list(
    String establishmentId, {
    ReviewFilter filter = ReviewFilter.all,
    String? cursor,
  });

  /// Publishes or edits the reply; the same text again changes nothing.
  Future<Result<SalonReview>> saveReply(String reviewId, String body);

  /// Removes the reply; without one, answers the same.
  Future<Result<SalonReview>> deleteReply(String reviewId);

  /// Asks Horélia to analyse the review; with one open, answers the open
  /// one.
  Future<Result<ReviewReport>> requestAnalysis(
    String reviewId,
    ReviewReportReason reason, {
    String? note,
  });

  /// What the clients see of the salon's rating (the public read of its
  /// place): the reviews for each number of stars, the highlights and the
  /// salon's zone. `NotFoundFailure` when the salon has no public place.
  Future<Result<PlaceReviewStats>> publicStats(String establishmentId);

  /// How to load the file [path] of `review-media` with the signed-in
  /// session; null when it cannot be loaded (no session, the
  /// demonstration).
  ReviewPhotoRequest? photo(String path);
}

/// Whether [id] has the shape of a salon id (a UUID). A link with anything
/// else is not a salon: the screen says so without asking the server
/// (rule 15).
bool isSalonId(String id) => _uuid.hasMatch(id);

final RegExp _uuid = RegExp(
  '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
  r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Whether [failure] means the review can no longer take this action (it
/// left the air, it is gone, or Horélia already decided): trying again
/// cannot work, so the sheet keeps the refusal and only closing is left.
bool isFinalRefusal(AppFailure? failure) => switch (failure) {
  ConflictFailure(code: SalonReviewCodes.reviewNotPublished) ||
  ConflictFailure(code: SalonReviewCodes.reportAlreadyDecided) ||
  NotFoundFailure() => true,
  _ => false,
};

/// The codes the review functions refuse with (rpc-salao-e-admin.md) and
/// the limits of what the salon writes.
abstract final class SalonReviewCodes {
  static const String reviewNotPublished = 'review_not_published';
  static const String invalidRequest = 'invalid_request';
  static const String reportAlreadyDecided = 'report_already_decided';

  /// The longest reply (FR-030).
  static const int maxReplyLength = 500;

  /// The note of "Outro motivo": 10 to 300 characters.
  static const int minNoteLength = 10;
  static const int maxNoteLength = 300;
}
