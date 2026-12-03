import 'dart:math';
import 'dart:typed_data';

import 'package:horelia_negocios/features/identity/data/services/reduced_image.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The bucket of the catalog photos (spec 004, ADR-0028).
const String catalogMediaBucket = 'catalog-media';

/// A file refused before anything is sent, with a [PhotoCodes] code.
class PhotoRefused implements Exception {
  const PhotoRefused(this.code);

  final String code;
}

/// Opens the browser's file chooser; null when she cancels.
typedef PhotoChooser = Future<PickedPhoto?> Function();

/// Sends one file to `catalog-media`, and removes files.
abstract interface class CatalogMediaStorage {
  Future<void> upload(String path, Uint8List bytes);

  Future<void> remove(List<String> paths);
}

/// [CatalogMediaStorage] on Supabase Storage.
class SupabaseCatalogMediaStorage implements CatalogMediaStorage {
  SupabaseCatalogMediaStorage(this._client);

  final SupabaseClient _client;

  @override
  Future<void> upload(String path, Uint8List bytes) => _client.storage
      .from(catalogMediaBucket)
      .uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(contentType: 'image/jpeg'),
      );

  @override
  Future<void> remove(List<String> paths) =>
      _client.storage.from(catalogMediaBucket).remove(paths);
}

/// The browser's file chooser through `image_picker` (ADR-0037): only to
/// choose the file, without reducing it, so it comes as it is.
Future<PickedPhoto?> chooseWithImagePicker() async {
  final file = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (file == null) return null;
  return PickedPhoto(
    name: file.name,
    bytes: await file.readAsBytes(),
    mimeType: file.mimeType,
  );
}

/// A random UUID (version 4) from the secure generator of the system: the
/// name of a new file.
String randomFileId([Random? random]) {
  final source = random ?? Random.secure();
  final bytes = List<int>.generate(16, (_) => source.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')]
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// The files of a catalog photo (ADR-0037, T075): chooses the file,
/// refuses what spec 004 does not accept before reducing (over 15 MB, not
/// JPEG, PNG nor WebP, or a file the browser cannot open), makes the two
/// JPEG versions (2048 and 800 px, quality 0,82) in the `canvas`, and sends
/// them as `<salão>/<área>/<uuid>.jpg` and `.sm.jpg`. The browser's code is
/// behind [PhotoReducer]; the tests pass a fake one.
class CatalogPhotoUploader {
  CatalogPhotoUploader({
    required this._choose,
    required this._reduce,
    required this._storage,
    String Function()? newId,
  }) : _newId = newId ?? randomFileId;

  final PhotoChooser _choose;
  final PhotoReducer _reduce;
  final CatalogMediaStorage _storage;
  final String Function() _newId;

  Future<PickedPhoto?> pick() => _choose();

  /// The type of [photo]: the one the browser gave, else its extension.
  static String? typeOf(PickedPhoto photo) {
    final given = photo.mimeType?.toLowerCase();
    if (given != null && given.isNotEmpty) return given;
    final name = photo.name.toLowerCase();
    if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';
    if (name.endsWith('.png')) return 'image/png';
    if (name.endsWith('.webp')) return 'image/webp';
    return null;
  }

  /// Both versions of [photo], or a refusal before sending anything.
  Future<PreparedPhoto> prepare(PickedPhoto photo) async {
    if (photo.byteSize > PhotoRules.maxSourceBytes) {
      throw const PhotoRefused(PhotoCodes.tooLarge);
    }
    if (!PhotoRules.acceptedTypes.contains(typeOf(photo))) {
      throw const PhotoRefused(PhotoCodes.formatNotAccepted);
    }
    try {
      final large = await _reduce(
        photo.bytes,
        maxSide: PhotoRules.largeSide,
        quality: PhotoRules.quality,
      );
      final small = await _reduce(
        large.bytes,
        maxSide: PhotoRules.smallSide,
        quality: PhotoRules.quality,
      );
      return PreparedPhoto(
        name: photo.name,
        sourceBytes: photo.byteSize,
        large: large.bytes,
        width: large.width,
        height: large.height,
        small: small.bytes,
      );
    } on UnsupportedPhotoException {
      throw const PhotoRefused(PhotoCodes.formatNotAccepted);
    }
  }

  /// Sends both versions; when the small one fails, the large one leaves.
  Future<UploadedPhoto> upload(
    String establishmentId,
    PhotoTarget target,
    PreparedPhoto photo,
  ) async {
    final base = '$establishmentId/${target.area}/${_newId()}';
    final path = '$base.jpg';
    final smallPath = '$base.sm.jpg';
    await _storage.upload(path, photo.large);
    try {
      await _storage.upload(smallPath, photo.small);
    } on Object {
      try {
        await _storage.remove([path]);
      } on Object {
        // Left for the daily clean-up (spec 004, FR-037).
      }
      rethrow;
    }
    return UploadedPhoto(
      path: path,
      smallPath: smallPath,
      width: photo.width,
      height: photo.height,
      byteSize: photo.large.length,
    );
  }

  Future<void> remove(List<String> paths) => _storage.remove(paths);
}
