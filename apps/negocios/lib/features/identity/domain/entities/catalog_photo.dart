import 'package:freezed_annotation/freezed_annotation.dart';

part 'catalog_photo.freezed.dart';

/// The kinds of photo of a salon (spec 004, `photo_kind`): one logo, one
/// cover, the gallery (up to 12), one per service, one per professional and
/// her portfolio (up to 30).
enum PhotoKind {
  logo('logo'),
  cover('cover'),
  gallery('gallery'),
  service('service'),
  staff('staff'),
  portfolio('portfolio');

  PhotoKind(this.key);

  /// The name the database uses.
  final String key;

  static PhotoKind? byKey(String? key) {
    for (final kind in values) {
      if (kind.key == key) return kind;
    }
    return null;
  }

  /// The kinds that hold one photo only: a new one replaces it.
  bool get single => this != gallery && this != portfolio;
}

/// Taken down by Horélia, with the reason the owner reads (FR-039).
@freezed
abstract class PhotoTakenDown with _$PhotoTakenDown {
  const factory PhotoTakenDown({required String reason, DateTime? at}) =
      _PhotoTakenDown;
}

/// A published photo as the screens of the salon read it.
@freezed
abstract class CatalogPhoto with _$CatalogPhoto {
  const factory CatalogPhoto({
    required String id,
    required String path,
    required String smallPath,

    /// The public addresses of both files; null when they cannot be built
    /// (the screen draws the neutral image).
    String? url,
    String? smallUrl,

    /// For the screen reader.
    String? description,

    /// Portfolio only.
    String? title,
    String? tag,
    String? serviceId,
    @Default(0) int position,
    PhotoTakenDown? takenDown,
  }) = _CatalogPhoto;

  const CatalogPhoto._();

  /// The client sees it (not taken down).
  bool get live => takenDown == null;
}

/// How many photos each kind holds (spec 004, Q8d).
@freezed
abstract class PhotoLimits with _$PhotoLimits {
  const factory PhotoLimits({
    @Default(12) int gallery,
    @Default(30) int portfolio,
    @Default(1) int service,
  }) = _PhotoLimits;
}
