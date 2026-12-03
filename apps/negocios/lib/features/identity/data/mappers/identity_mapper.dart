import 'package:horelia_negocios/features/identity/data/models/identity_dto.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_slots.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';

/// The public address of a file of `catalog-media`, from its path; null
/// when it cannot be built.
typedef MediaUrl = String? Function(String path);

/// Between the answers of the database and the identity and photos of the
/// screens.
class IdentityMapper {
  const IdentityMapper(this._url);

  final MediaUrl _url;

  /// `.jpg` → `.sm.jpg`, as `private.small_path` does.
  static String smallPathOf(String path) =>
      path.replaceFirst(RegExp(r'\.jpg$'), '.sm.jpg');

  CatalogPhoto? photo(CatalogPhotoDto? dto) {
    final id = dto?.id;
    final path = dto?.path;
    if (dto == null || id == null || path == null) return null;
    final small = dto.smallPath ?? smallPathOf(path);
    return CatalogPhoto(
      id: id,
      path: path,
      smallPath: small,
      url: _url(path),
      smallUrl: _url(small),
      description: dto.description,
      title: dto.title,
      tag: dto.tag,
      serviceId: dto.serviceId,
      position: dto.position ?? 0,
      takenDown: dto.takenDown
          ? PhotoTakenDown(
              reason: dto.takenDownReason ?? '',
              at: dto.takenDownAt,
            )
          : null,
    );
  }

  List<CatalogPhoto> photos(List<CatalogPhotoDto> dtos) => [
    for (final dto in dtos) ?photo(dto),
  ];

  static PhotoLimits limits(SalonIdentityDto dto) => PhotoLimits(
    gallery: dto.galleryLimit ?? 12,
    portfolio: dto.portfolioLimit ?? 30,
    service: dto.serviceLimit ?? 1,
  );

  SalonIdentity identity(SalonIdentityDto dto) => SalonIdentity(
    canEdit: dto.canEdit,
    name: dto.name ?? '',
    suggestedInitials: dto.suggestedInitials,
    saved: IdentityDraft(
      accentColor: dto.accentColor?.toUpperCase(),
      tagline: dto.tagline ?? '',
      initials: dto.initials ?? '',
      description: dto.description ?? '',
      instagramHandle: dto.instagramHandle ?? '',
      amenities: {for (final key in dto.amenities) ?Amenity.byKey(key)},
      paymentMethods: {
        for (final key in dto.paymentMethods) ?PaymentMethod.byKey(key),
      },
    ),
    logo: photo(dto.logo),
    cover: photo(dto.cover),
    gallery: photos(dto.gallery),
    limits: limits(dto),
  );

  /// The columns of `establishments` the owner updates (text and color).
  static Map<String, Object?> draft(IdentityDraft draft) {
    String? text(String value) => value.trim().isEmpty ? null : value.trim();
    return {
      'accent_color': draft.accentColor,
      'tagline': text(draft.tagline),
      'initials': text(draft.initials)?.toUpperCase(),
      'description': text(draft.description),
      'instagram_handle': text(draft.instagramHandle.replaceFirst('@', '')),
      'amenities': [
        for (final amenity in Amenity.values)
          if (draft.amenities.contains(amenity)) amenity.key,
      ],
      'payment_methods': [
        for (final method in PaymentMethod.values)
          if (draft.paymentMethods.contains(method)) method.key,
      ],
    };
  }

  static ColorSuggestion suggestion(ColorSuggestionDto dto, String asked) =>
      ColorSuggestion(
        chosen: dto.chosen?.toUpperCase() ?? asked,
        valid: dto.valid,
        suggested: dto.suggested?.toUpperCase(),
      );

  SalonPhotos salonPhotos({
    required SalonIdentityDto identity,
    required List<ServicePhotoDto> services,
    required List<StaffPhotoDto> team,
  }) => SalonPhotos(
    canEdit: identity.canEdit,
    gallery: photos(identity.gallery),
    limits: limits(identity),
    services: [
      for (final service in services)
        if (service.id case final id? when service.status != 'deleted')
          ServicePhotoSlot(
            serviceId: id,
            name: service.name ?? '',
            photo: photo(service.photo),
          ),
    ],
    team: [
      for (final staff in team)
        if (staff.id case final id?)
          StaffPhotoSlot(
            staffMemberId: id,
            name: staff.displayName ?? '',
            photo: photo(staff.photo),
            portfolioCount: staff.portfolioCount ?? 0,
            serviceIds: staff.serviceIds,
            active: staff.active,
            canEdit: staff.canEditProfile,
          ),
    ],
  );

  /// The fields of `add_photo` (spec 004, contracts/rpc.md).
  static Map<String, Object?> newPhoto(
    PhotoTarget target,
    UploadedPhoto files,
    PhotoDetails details,
  ) {
    String? text(String value) => value.trim().isEmpty ? null : value.trim();
    final portfolio = target.kind == PhotoKind.portfolio;
    return {
      'kind': target.kind.key,
      'path': files.path,
      'width': files.width,
      'height': files.height,
      'byte_size': files.byteSize,
      'description': text(details.description),
      'service_id': portfolio ? details.serviceId : target.serviceId,
      'staff_member_id': target.staffMemberId,
      if (portfolio) 'title': text(details.title),
      if (portfolio) 'tag': text(details.tag),
      if (details.authorized)
        'authorization': {'statement_version': PhotoRules.statementVersion},
    };
  }

  /// The fields of `update_photo`.
  static Map<String, Object?> photoFields(
    PhotoDetails details, {
    required bool portfolio,
  }) {
    String? text(String value) => value.trim().isEmpty ? null : value.trim();
    return {
      'description': text(details.description),
      if (portfolio) 'title': text(details.title),
      if (portfolio) 'tag': text(details.tag),
      if (portfolio) 'service_id': details.serviceId,
    };
  }
}
