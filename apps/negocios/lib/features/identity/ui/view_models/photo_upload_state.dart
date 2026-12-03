import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';

part 'photo_upload_state.freezed.dart';

/// Sending one new photo (NGW-14 logo and cover, NGW-15 the rest): choose
/// the file, see it, describe it, declare the authorization, publish.
@freezed
sealed class PhotoUploadState with _$PhotoUploadState {
  /// Nothing chosen yet.
  const factory PhotoUploadState.choosing({AppFailure? failure}) =
      PhotoUploadChoosing;

  /// Making the two versions in the browser.
  const factory PhotoUploadState.preparing() = PhotoUploadPreparing;

  /// Chosen: she describes it and declares the authorization. [failure]:
  /// the last try to publish failed, with the photo still chosen and
  /// everything typed kept (rule 13).
  const factory PhotoUploadState.ready(
    PreparedPhoto photo,
    PhotoDetails details, {
    AppFailure? failure,
  }) = PhotoUploadReady;

  /// Sending both files and the record: locked (rule 13).
  const factory PhotoUploadState.sending(
    PreparedPhoto photo,
    PhotoDetails details,
  ) = PhotoUploadSending;

  /// Published.
  const factory PhotoUploadState.sent(AddedPhoto photo) = PhotoUploadSent;
}
