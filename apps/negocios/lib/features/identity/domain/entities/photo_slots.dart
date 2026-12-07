import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';

part 'photo_slots.freezed.dart';

/// A service of the salon and its photo (one at most).
@freezed
abstract class ServicePhotoSlot with _$ServicePhotoSlot {
  const factory ServicePhotoSlot({
    required String serviceId,
    required String name,
    CatalogPhoto? photo,
  }) = _ServicePhotoSlot;
}

/// A professional and her photo, with how many photos her portfolio has
/// and the services she does (the portfolio picks one of them).
@freezed
abstract class StaffPhotoSlot with _$StaffPhotoSlot {
  const factory StaffPhotoSlot({
    required String staffMemberId,
    required String name,
    CatalogPhoto? photo,
    @Default(0) int portfolioCount,
    @Default([]) List<String> serviceIds,
    @Default(true) bool active,

    /// She may change this professional's photo and portfolio: the owner,
    /// or the professional herself (`can_edit_profile`).
    @Default(false) bool canEdit,
  }) = _StaffPhotoSlot;
}

/// Everything NGW-15 shows: the gallery, the services and the team.
@freezed
abstract class SalonPhotos with _$SalonPhotos {
  const factory SalonPhotos({
    /// The owner changes the gallery and the photos of the services.
    required bool canEdit,
    @Default([]) List<CatalogPhoto> gallery,
    @Default([]) List<ServicePhotoSlot> services,
    @Default([]) List<StaffPhotoSlot> team,
    @Default(PhotoLimits()) PhotoLimits limits,
  }) = _SalonPhotos;

  const SalonPhotos._();

  StaffPhotoSlot? staffById(String id) {
    for (final staff in team) {
      if (staff.staffMemberId == id) return staff;
    }
    return null;
  }

  String? serviceName(String? id) {
    for (final service in services) {
      if (service.serviceId == id) return service.name;
    }
    return null;
  }

  /// A professional who is not the owner (T077): the database lets her
  /// change only her own photo and portfolio, so she sees only those, not
  /// the gallery nor the services. The management, which changes nothing,
  /// still sees everything to consult.
  bool get onlyHers => !canEdit && team.any((staff) => staff.canEdit);

  /// The professionals shown in the portfolio: only herself for
  /// [onlyHers], everyone otherwise.
  List<StaffPhotoSlot> get shownTeam => onlyHers
      ? [
          for (final staff in team)
            if (staff.canEdit) staff,
        ]
      : team;

  /// Gallery spots still free (taken down photos count until they leave).
  int get galleryLeft => (limits.gallery - gallery.length).clamp(0, 99);
}
