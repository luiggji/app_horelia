import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';

part 'photo_upload.freezed.dart';

/// The refusals the screen tells before anything is sent (ADR-0028,
/// ADR-0037), as `ConflictFailure` codes, beside the ones of the database.
abstract final class PhotoCodes {
  /// Not JPEG, PNG nor WebP, or the browser cannot open it (HEIC).
  static const String formatNotAccepted = 'photo_format_not_accepted';

  /// Over 15 MB.
  static const String tooLarge = 'photo_too_large';

  // The database (spec 004).
  static const String limitReached = 'photo_limit_reached';
  static const String authorizationRequired = 'photo_authorization_required';
  static const String invalidMediaPath = 'invalid_media_path';
  static const String portfolioServiceRequired = 'portfolio_service_required';
  static const String portfolioServiceNotDone = 'portfolio_service_not_done';
  static const String titleRequired = 'title_required';
  static const String invalidAccentColor = 'invalid_accent_color';
  static const String invalidTagline = 'invalid_tagline';
  static const String invalidDescription = 'invalid_description';
  static const String invalidInstagram = 'invalid_instagram';
  static const String invalidInitials = 'invalid_initials';
}

/// The rules of the file chosen (ADR-0028): what is accepted before it is
/// reduced.
abstract final class PhotoRules {
  static const int maxSourceBytes = 15 * 1024 * 1024;
  static const Set<String> acceptedTypes = {
    'image/jpeg',
    'image/png',
    'image/webp',
  };

  /// The versions sent: up to 2048 px and up to 800 px, JPEG 0,82.
  static const int largeSide = 2048;
  static const int smallSide = 800;
  static const double quality = 0.82;

  /// The text the owner declares, and its version saved with the photo
  /// (`photo_authorizations.statement_version`).
  static const String statementVersion = '2026-12-negocios';
}

/// A file she chose, before it is reduced.
@freezed
abstract class PickedPhoto with _$PickedPhoto {
  const factory PickedPhoto({
    required String name,
    required Uint8List bytes,

    /// The type the browser gives, when it gives one.
    String? mimeType,
  }) = _PickedPhoto;

  const PickedPhoto._();

  int get byteSize => bytes.length;
}

/// The two JPEG versions of a photo, ready to send.
@freezed
abstract class PreparedPhoto with _$PreparedPhoto {
  const factory PreparedPhoto({
    required String name,
    required int sourceBytes,
    required Uint8List large,
    required int width,
    required int height,
    required Uint8List small,
  }) = _PreparedPhoto;
}

/// Where a photo goes: the kind and, for a service, a professional or a
/// portfolio, which one.
@freezed
abstract class PhotoTarget with _$PhotoTarget {
  const factory PhotoTarget({
    required PhotoKind kind,
    String? serviceId,
    String? staffMemberId,
  }) = _PhotoTarget;

  const PhotoTarget._();

  /// The folder of the salon's files in `catalog-media` (spec 004).
  String get area => switch (kind) {
    PhotoKind.logo || PhotoKind.cover => 'brand',
    PhotoKind.gallery => 'gallery',
    PhotoKind.service => 'services',
    PhotoKind.staff || PhotoKind.portfolio => 'staff/${staffMemberId ?? ''}',
  };
}

/// What she fills about a photo: the description for the screen reader,
/// and in the portfolio the title, the label and the service.
@freezed
abstract class PhotoDetails with _$PhotoDetails {
  const factory PhotoDetails({
    @Default('') String description,
    @Default('') String title,
    @Default('') String tag,
    String? serviceId,

    /// "Tenho autorização de quem aparece nesta foto" (FR-038).
    @Default(false) bool authorized,
  }) = _PhotoDetails;
}

/// Both files sent to the Storage.
@freezed
abstract class UploadedPhoto with _$UploadedPhoto {
  const factory UploadedPhoto({
    required String path,
    required String smallPath,
    required int width,
    required int height,
    required int byteSize,
  }) = _UploadedPhoto;
}

/// The photo saved, with the files of the one it replaced.
@freezed
abstract class AddedPhoto with _$AddedPhoto {
  const factory AddedPhoto({
    required String id,
    @Default([]) List<String> replacedPaths,
  }) = _AddedPhoto;
}
