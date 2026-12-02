import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// Where one photo of a review being sent stands.
enum PhotoUploadStep {
  /// On its way to the storage.
  uploading,

  /// In the storage.
  uploaded,

  /// It did not go; the rest of the review waits.
  failed,
}

/// What sending a review ended in: the draft with every photo that went
/// up marked as such, so trying again does not send it twice, and the
/// result. The failed photo id names the photo that stopped it, if one did.
typedef SubmitReviewOutcome = ({
  ReviewDraft draft,
  Result<MyReview> result,
  String? failedPhotoId,
});

/// Sends a review (spec 007, FR-019, rule 13): uploads the photos still
/// missing, one at a time, telling `onPhoto` where each stands;
/// only with all of them up does it publish, with the `requestId` of the
/// draft, so a double tap and trying again land on the same review. A photo
/// that fails leaves the draft as it is, with the others already up.
class SubmitReview {
  SubmitReview(this._reviews);

  final ReviewsRepository _reviews;

  /// The sending in progress of each request: a second tap joins it.
  final Map<String, Future<SubmitReviewOutcome>> _running = {};

  Future<SubmitReviewOutcome> call(
    ReviewDraft draft, {
    void Function(String photoId, PhotoUploadStep step)? onPhoto,
  }) async {
    final running = _running[draft.requestId];
    if (running != null) return await running;
    final sending = _send(draft, onPhoto);
    _running[draft.requestId] = sending;
    try {
      return await sending;
    } finally {
      _running.removeWhere((id, _) => id == draft.requestId);
    }
  }

  Future<SubmitReviewOutcome> _send(
    ReviewDraft draft,
    void Function(String photoId, PhotoUploadStep step)? onPhoto,
  ) async {
    var current = draft;
    for (final photo in draft.photos) {
      if (photo.isUploaded) continue;
      onPhoto?.call(photo.id, PhotoUploadStep.uploading);
      final uploaded = await _reviews.uploadPhoto(
        photo,
        appointmentId: draft.appointmentId,
      );
      switch (uploaded) {
        case Success(:final value):
          current = current.copyWith(
            photos: [
              for (final item in current.photos)
                if (item.id == photo.id)
                  item.copyWith(uploaded: value)
                else
                  item,
            ],
          );
          onPhoto?.call(photo.id, PhotoUploadStep.uploaded);
        case Failure(:final failure):
          onPhoto?.call(photo.id, PhotoUploadStep.failed);
          return (
            draft: current,
            result: Failure<MyReview>(failure),
            failedPhotoId: photo.id,
          );
      }
    }
    final result = await _reviews.submit(current);
    // The database refused a photo it found in the storage: none of them
    // stays marked as up, so trying again sends them anew.
    if (result case Failure(
      failure: ConflictFailure(code: ConflictCodes.reviewPhotoInvalid),
    )) {
      for (final photo in current.photos) {
        if (photo.isUploaded) onPhoto?.call(photo.id, PhotoUploadStep.failed);
      }
      current = current.copyWith(
        photos: [
          for (final photo in current.photos) photo.copyWith(uploaded: null),
        ],
      );
    }
    return (draft: current, result: result, failedPhotoId: null);
  }
}

/// The photos of a draft that still have to go up.
extension PendingPhotos on ReviewDraft {
  /// Not in the storage yet.
  List<ReviewPhotoDraft> get pendingPhotos => [
    for (final photo in photos)
      if (!photo.isUploaded) photo,
  ];
}
