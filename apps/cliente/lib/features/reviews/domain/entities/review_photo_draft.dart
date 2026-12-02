import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_photo_draft.freezed.dart';

/// A photo in a review being written, already turned into the two JPEG
/// versions the storage takes (contracts/rpc-cliente.md, "Fotos").
@freezed
abstract class ReviewPhotoDraft with _$ReviewPhotoDraft {
  const factory ReviewPhotoDraft({
    /// A random uuid v4, chosen once: the name of both files, so that
    /// trying again overwrites nothing and never names the account.
    required String id,

    /// The large version, up to 2048 px on the longer side.
    required Uint8List large,

    /// The small version, up to 800 px on the longer side.
    required Uint8List small,

    /// Of the large version.
    required int width,
    required int height,

    /// Set once both versions are in the storage, so trying again does not
    /// send them a second time.
    UploadedPhoto? uploaded,
  }) = _ReviewPhotoDraft;

  const ReviewPhotoDraft._();

  /// Both versions are in the storage.
  bool get isUploaded => uploaded != null;
}

/// A photo in the storage, as `submit_review` takes it (`p_photos`).
@freezed
abstract class UploadedPhoto with _$UploadedPhoto {
  const factory UploadedPhoto({
    /// `<uuid v4>.jpg`; the small version is `<uuid v4>.sm.jpg`.
    required String path,
    required int width,
    required int height,

    /// Of the large version.
    required int byteSize,
  }) = _UploadedPhoto;
}
