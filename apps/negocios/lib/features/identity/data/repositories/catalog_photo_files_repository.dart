import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/data/repositories/guard_with_detail.dart';
import 'package:horelia_negocios/features/identity/data/services/catalog_photo_uploader.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/catalog_photos_repository.dart';

/// [CatalogPhotoFiles] over the [CatalogPhotoUploader]: every step returns
/// a `Result`, and a refusal before sending stays as it was made.
class CatalogPhotoFilesRepository implements CatalogPhotoFiles {
  CatalogPhotoFilesRepository(this._uploader);

  final CatalogPhotoUploader _uploader;

  @override
  Future<Result<PickedPhoto?>> pick() => guardWithDetail(_uploader.pick);

  @override
  Future<Result<PreparedPhoto>> prepare(PickedPhoto photo) async {
    try {
      return Success(await _uploader.prepare(photo));
    } on PhotoRefused catch (refusal) {
      return Failure(ConflictFailure(code: refusal.code));
    } on Object catch (error, stackTrace) {
      return Failure(UnexpectedFailure(cause: error, stackTrace: stackTrace));
    }
  }

  @override
  Future<Result<UploadedPhoto>> upload(
    String establishmentId,
    PhotoTarget target,
    PreparedPhoto photo,
  ) => guardWithDetail(() => _uploader.upload(establishmentId, target, photo));

  @override
  Future<Result<void>> remove(List<String> paths) =>
      guardWithDetail(() => _uploader.remove(paths));
}
