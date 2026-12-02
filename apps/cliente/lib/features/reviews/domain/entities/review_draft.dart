import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo_draft.dart';

part 'review_draft.freezed.dart';

/// A review being written (CLI-44). Its [requestId] is chosen once, when the
/// screen opens, so that a double tap and trying again after a failure land
/// on the same review (rule 13; `p_request_id`).
@freezed
abstract class ReviewDraft with _$ReviewDraft {
  const factory ReviewDraft({
    required String appointmentId,
    required String requestId,

    /// From 1 to 5; 0 while no star is chosen.
    @Default(0) int rating,
    @Default(<ReviewHighlight>{}) Set<ReviewHighlight> highlights,
    @Default('') String body,

    /// Up to 3, in the order they show.
    @Default(<ReviewPhotoDraft>[]) List<ReviewPhotoDraft> photos,

    /// "Tenho autorização de quem aparece nestas fotos".
    @Default(false) bool photosAuthorized,
  }) = _ReviewDraft;

  const ReviewDraft._();

  /// The longest text a review takes, after trimming.
  static const int maxBodyLength = 500;

  /// The most photos a review takes.
  static const int maxPhotos = 3;

  /// What she wrote, trimmed; null when nothing is left.
  String? get trimmedBody {
    final text = body.trim();
    return text.isEmpty ? null : text;
  }

  /// Why it cannot be sent yet; null when it can. The database checks all
  /// of it again: this only explains the switched-off button.
  ReviewDraftBlocker? get blocker {
    if (rating < 1 || rating > 5) return ReviewDraftBlocker.noRating;
    if (body.trim().length > maxBodyLength) {
      return ReviewDraftBlocker.bodyTooLong;
    }
    if (photos.isNotEmpty && !photosAuthorized) {
      return ReviewDraftBlocker.photoStatementMissing;
    }
    return null;
  }
}

/// Why a [ReviewDraft] cannot be sent yet.
enum ReviewDraftBlocker {
  /// No star chosen.
  noRating,

  /// More than 500 characters.
  bodyTooLong,

  /// With photos, the statement is not marked.
  photoStatementMissing,
}
