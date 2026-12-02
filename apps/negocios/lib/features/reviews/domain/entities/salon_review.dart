import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/review_report.dart';

export 'package:horelia_negocios/features/reviews/domain/entities/review_report.dart';

part 'salon_review.freezed.dart';

/// What a client praised (`public.review_highlight`), in the order of
/// CLI-44.
enum ReviewHighlight { service, punctuality, result, ambience, fairPrice }

/// Where a review of the salon is (rpc-salao-e-admin.md,
/// `list_salon_reviews`): the salon sees the ones on the air and the ones
/// Horélia took down, never the replaced or the cancelled ones.
enum SalonReviewStatus { published, takenDown }

/// Why a reply of the salon is not public.
enum ReplyNotPublicReason {
  /// The author deleted her account: the reply leaves every public reading
  /// (FR-043, owner's decision of 02/12/2026).
  authorAccountDeleted,

  /// A reason this version of the app does not know.
  other,
}

/// A photo of a review. The file is in the private bucket `review-media`:
/// [path] and [smallPath] are names there, never addresses.
@freezed
abstract class ReviewPhoto with _$ReviewPhoto {
  const factory ReviewPhoto({
    required String id,
    required String path,
    required String smallPath,
    @Default(false) bool takenDown,
  }) = _ReviewPhoto;
}

/// The salon's reply to a review.
@freezed
abstract class ReviewReply with _$ReviewReply {
  const factory ReviewReply({
    required String body,
    required DateTime updatedAt,
    @Default(false) bool edited,
    @Default(true) bool public,
    ReplyNotPublicReason? notPublicReason,
  }) = _ReviewReply;
}

/// A review as the salon sees it. Who wrote it shows only by the name the
/// contract brings ("Juliana M.") and its initials: never an id, an e-mail
/// or a phone.
@freezed
abstract class SalonReview with _$SalonReview {
  const factory SalonReview({
    required String id,
    required String authorName,
    required String initials,
    required DateTime publishedAt,
    required int rating,
    required SalonReviewStatus status,
    @Default(<String>[]) List<String> serviceNames,
    @Default(<ReviewHighlight>[]) List<ReviewHighlight> highlights,
    String? body,
    @Default(<ReviewPhoto>[]) List<ReviewPhoto> photos,
    String? takenDownReason,
    ReviewReply? reply,

    /// Only for the owner and the manager; the professional never gets it.
    ReviewReport? report,

    /// The author deleted her account: a reply never reaches her nor any
    /// public reading (FR-043). Absent in the answer reads as false.
    @Default(false) bool authorAccountDeleted,
  }) = _SalonReview;

  const SalonReview._();

  bool get isPublished => status == SalonReviewStatus.published;

  /// On the air and without a reply: the "Sem resposta" mark.
  bool get unanswered => isPublished && reply == null;

  /// A photo of it was taken down while the review stays on the air.
  bool get hasPhotoTakenDown =>
      isPublished && photos.any((photo) => photo.takenDown);

  /// Whether the salon may ask for an analysis now: only of a review on the
  /// air, not while one is open, and never again after Horélia kept it
  /// (`report_already_decided`).
  bool get canRequestAnalysis =>
      isPublished &&
      switch (report?.status) {
        null || ReviewReportStatus.upheld => true,
        ReviewReportStatus.open || ReviewReportStatus.dismissed => false,
      };
}
