import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_slots.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';

/// The photos of a salon (spec 004, US-028; spec 009, US-095): the records
/// in the database and the reads of NGW-15.
abstract interface class CatalogPhotosRepository {
  /// The gallery, the services with their photo and the team with hers.
  Future<Result<SalonPhotos>> load(String establishmentId);

  /// The portfolio of a professional, in its order.
  Future<Result<List<CatalogPhoto>>> portfolio(
    String establishmentId,
    String staffMemberId,
  );

  /// Saves a photo already in the Storage (`add_photo`) with the
  /// declaration; returns its id and the files of the one it replaced.
  Future<Result<AddedPhoto>> add(
    String establishmentId,
    PhotoTarget target,
    UploadedPhoto files,
    PhotoDetails details,
  );

  /// Changes the description and, in the portfolio, the title, the label
  /// and the service (`update_photo`); [kind] says which fields apply.
  Future<Result<void>> update(
    String photoId,
    PhotoKind kind,
    PhotoDetails details,
  );

  /// Deletes it (`delete_photo`); returns both files, to leave the Storage.
  Future<Result<List<String>>> delete(String photoId);

  /// The new order of the gallery or of a portfolio (`reorder_photos`).
  Future<Result<void>> reorder(
    String establishmentId,
    PhotoKind kind,
    List<String> photoIds, {
    String? staffMemberId,
  });
}

/// The files of a photo: choosing it in the browser, the two JPEG versions
/// and the Storage (`catalog-media`).
abstract interface class CatalogPhotoFiles {
  /// Opens the browser's file chooser; null when she cancels.
  Future<Result<PickedPhoto?>> pick();

  /// Checks the format and the size, then makes both versions (ADR-0037).
  /// Refused before: `ConflictFailure` with a [PhotoCodes] code.
  Future<Result<PreparedPhoto>> prepare(PickedPhoto photo);

  /// Sends both versions with a new random name; when the second fails the
  /// first is removed, so nothing is left half sent.
  Future<Result<UploadedPhoto>> upload(
    String establishmentId,
    PhotoTarget target,
    PreparedPhoto photo,
  );

  /// Removes files from the Storage.
  Future<Result<void>> remove(List<String> paths);
}
