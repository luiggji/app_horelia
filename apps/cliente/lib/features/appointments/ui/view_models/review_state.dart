import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/use_cases/submit_review.dart';
import 'package:horelia_core/horelia_core.dart';

part 'review_state.freezed.dart';

/// Why there is nothing to review here (CLI-44, opened by a link or an old
/// notice; rule 15). Each one says why and has its way out.
enum ReviewUnavailableReason {
  /// The visit is still to happen.
  notYet,

  /// Cancelled, missed, or the place closed.
  notAllowed,

  /// More than 30 days went by.
  windowClosed,

  /// It does not exist or is not hers.
  notFound,

  /// It stopped being possible while she wrote (refused when sending).
  noLongerAllowed,
}

@freezed
sealed class ReviewState with _$ReviewState {
  /// Before anything is known.
  const factory ReviewState.initial() = ReviewInitial;

  /// Asking whether the visit can be reviewed.
  const factory ReviewState.loading() = ReviewLoading;

  /// A guest: invited to sign in, it loads again when she comes back
  /// signed in (rule 16).
  const factory ReviewState.guest() = ReviewGuest;

  /// Writing the review (CLI-44).
  const factory ReviewState.success({
    required ReviewContext context,
    required ReviewDraft draft,

    /// Sending: everything is locked until the answer (rule 13).
    @Default(false) bool submitting,

    /// Where each photo stands while it goes up, by its id.
    @Default(<String, PhotoUploadStep>{}) Map<String, PhotoUploadStep> photos,

    /// Why sending did not work; what she did stays.
    AppFailure? failure,
  }) = ReviewSuccess;

  /// She already reviewed this visit: her review, with "Apagar avaliação".
  const factory ReviewState.reviewed({
    required ReviewContext context,
    required MyReview review,

    /// Deleting: locked until the answer.
    @Default(false) bool deleting,

    /// Why deleting did not work.
    AppFailure? failure,
  }) = ReviewReviewed;

  /// Nothing to review, and why.
  const factory ReviewState.unavailable({
    required ReviewUnavailableReason reason,
    ReviewContext? context,
  }) = ReviewUnavailable;

  /// Sent: the screen goes back to where she came from.
  const factory ReviewState.done({required MyReview review}) = ReviewDone;

  /// The visit could not load.
  const factory ReviewState.failure(AppFailure failure) = ReviewFailure;
}

/// Where the screen was opened from, for the measure (`review_opened`).
enum ReviewOrigin {
  /// "Anteriores" or the detail of the appointment.
  past,

  /// The notice in the app.
  notification,

  /// A push notification.
  push,

  /// A link.
  link;

  /// The origin named [value]; a link when unknown.
  static ReviewOrigin parse(String? value) {
    for (final origin in values) {
      if (origin.name == value) return origin;
    }
    return link;
  }
}
