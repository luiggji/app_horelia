import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/catalog_photos_repository.dart';

/// Publishes a photo already prepared (ADR-0028, ADR-0037): without the
/// declaration nothing is sent (FR-038); then both versions go to the
/// Storage and the record to the database. When the record fails, the
/// files just sent are removed; when it works, the files of the photo it
/// replaced leave (a failure there is left to the daily clean-up).
class UploadCatalogPhoto {
  UploadCatalogPhoto(this._files, this._photos);

  final CatalogPhotoFiles _files;
  final CatalogPhotosRepository _photos;

  Future<Result<AddedPhoto>> call(
    String establishmentId,
    PhotoTarget target,
    PreparedPhoto photo,
    PhotoDetails details,
  ) async {
    if (!details.authorized) {
      return const Failure(
        ConflictFailure(code: ConflictCodes.photoAuthorizationRequired),
      );
    }
    final uploaded = await _files.upload(establishmentId, target, photo);
    final files = uploaded.valueOrNull;
    if (files == null) return Failure(uploaded.failureOrNull!);
    final added = await _photos.add(establishmentId, target, files, details);
    switch (added) {
      case Failure():
        await _files.remove([files.path, files.smallPath]);
      case Success(:final value) when value.replacedPaths.isNotEmpty:
        await _files.remove(value.replacedPaths);
      case Success():
    }
    return added;
  }
}
