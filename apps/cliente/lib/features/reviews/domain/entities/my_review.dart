import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_author.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_reply.dart';
import 'package:horelia_core/horelia_core.dart';

part 'my_review.freezed.dart';

/// Where a review of the client stands (spec 007, FR-020). Decided by the
/// database; the app only shows it.
enum MyReviewStatus {
  /// On the profile of the place.
  published,

  /// Off it: a newer review of hers at the same place took its place.
  replaced,

  /// Off it: the place marked that she did not come.
  cancelledNoShow,

  /// Off it: Horélia took it down, with a reason.
  takenDown,
}

/// A review of the client, as she sees it (the `author` shape of
/// contracts/rpc-cliente.md): the answer of sending one and the review of
/// "Você já avaliou".
@freezed
abstract class MyReview with _$MyReview {
  const factory MyReview({
    required String id,
    required String appointmentId,
    required MyReviewStatus status,

    /// From 1 to 5. The rating is of the place, never of a professional.
    required int rating,

    /// "Lívia S.": the name the place and the other clients see.
    required String authorName,

    /// When it was published, in the time zone of the place.
    required ZonedDateTime publishedAt,
    @Default(<ReviewHighlight>[]) List<ReviewHighlight> highlights,
    @Default(<String>[]) List<String> serviceNames,
    @Default(<ReviewPhoto>[]) List<ReviewPhoto> photos,
    String? body,

    /// The older review of hers at the same place that this one replaced.
    String? replacedReviewId,

    /// Why Horélia took it down, when it did.
    String? takenDownReason,

    /// When the review that replaced this one was published.
    ZonedDateTime? replacedByPublishedAt,
    ReviewReply? reply,

    /// The rating allows asking for a review in the store (4 or 5); the
    /// database still decides whether it is time (FR-037).
    @Default(false) bool storePromptEligible,
  }) = _MyReview;

  const MyReview._();

  /// The letters of the circle beside the name: "LS".
  String get authorInitials => ReviewAuthor.initialsOf(authorName);
}

/// What the card of an appointment in "Anteriores" shows of her review
/// (CLI-40): the `review` of `appointment_json`.
@freezed
abstract class MyReviewSummary with _$MyReviewSummary {
  const factory MyReviewSummary({
    required String id,
    required MyReviewStatus status,
    required int rating,

    /// In the time zone of the place.
    required ZonedDateTime publishedAt,

    /// Only while taken down.
    String? takenDownReason,

    /// When the review that replaced this one was published.
    ZonedDateTime? replacedByPublishedAt,
  }) = _MyReviewSummary;
}
