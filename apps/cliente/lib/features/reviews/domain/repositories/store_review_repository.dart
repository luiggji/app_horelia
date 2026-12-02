import 'package:horelia_core/horelia_core.dart';

/// The review of the app in the store, asked for after a good review of a
/// visit (spec 007, US-077, FR-037). Off on the web, on the iPhone and in a
/// build without the store: then it never calls anything.
abstract interface class StoreReviewRepository {
  /// Whether this build can ask for it at all.
  bool get isEnabled;

  /// Asks the database whether it is time, after [reviewId] (3 months since
  /// the last time, a rating of 4 or 5, sent a moment ago). A `true` already
  /// counts as asked.
  Future<Result<bool>> claim(String reviewId);

  /// Opens the review panel of the system, which may show nothing.
  Future<Result<void>> requestReview();
}
