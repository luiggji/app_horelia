import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';

part 'identity_dto.freezed.dart';

/// The raw answers of `get_salon_identity`, `suggest_accent_color`,
/// `add_photo` and the photos in `get_salon_services` and `get_salon_team`
/// (contracts/rpc.md), read field by field: a value of the wrong type reads
/// as missing, so one odd row never breaks the screen.

int? _int(Object? value) => value is num ? value.toInt() : null;

@freezed
abstract class CatalogPhotoDto with _$CatalogPhotoDto {
  const factory CatalogPhotoDto({
    String? id,
    String? path,
    String? smallPath,
    String? description,
    String? title,
    String? tag,
    String? serviceId,
    int? position,
    String? takenDownReason,
    DateTime? takenDownAt,
    @Default(false) bool takenDown,
  }) = _CatalogPhotoDto;

  /// Null for anything that is not a photo.
  static CatalogPhotoDto? fromJson(Object? json) {
    if (json is! Map) return null;
    final map = JsonReader.map(json);
    final takenDown = map['taken_down'];
    final down = JsonReader.map(takenDown);
    return CatalogPhotoDto(
      id: JsonReader.string(map['id']),
      path: JsonReader.string(map['path']),
      smallPath: JsonReader.string(map['small_path']),
      description: JsonReader.string(map['description']),
      title: JsonReader.string(map['title']),
      tag: JsonReader.string(map['tag']),
      serviceId: JsonReader.string(map['service_id']),
      position: _int(map['position']),
      takenDown: takenDown is Map,
      takenDownReason: JsonReader.string(down['reason']),
      takenDownAt: JsonReader.instant(down['at']),
    );
  }

  static List<CatalogPhotoDto> listFromJson(Object? json) => [
    for (final item in JsonReader.list(json)) ?fromJson(item),
  ];
}

@freezed
abstract class SalonIdentityDto with _$SalonIdentityDto {
  const factory SalonIdentityDto({
    @Default(false) bool canEdit,
    String? name,
    String? accentColor,
    String? tagline,
    String? initials,
    String? suggestedInitials,
    String? description,
    String? instagramHandle,
    @Default([]) List<String> amenities,
    @Default([]) List<String> paymentMethods,
    CatalogPhotoDto? logo,
    CatalogPhotoDto? cover,
    @Default([]) List<CatalogPhotoDto> gallery,
    int? galleryLimit,
    int? portfolioLimit,
    int? serviceLimit,
  }) = _SalonIdentityDto;

  factory SalonIdentityDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final photos = JsonReader.map(map['photos']);
    final limits = JsonReader.map(photos['limits']);
    return SalonIdentityDto(
      canEdit: JsonReader.boolean(map['can_edit']),
      name: JsonReader.string(map['name']),
      accentColor: JsonReader.string(map['accent_color']),
      tagline: JsonReader.string(map['tagline']),
      initials: JsonReader.string(map['initials']),
      suggestedInitials: JsonReader.string(map['suggested_initials']),
      description: JsonReader.string(map['description']),
      instagramHandle: JsonReader.string(map['instagram_handle']),
      amenities: JsonReader.strings(map['amenities']),
      paymentMethods: JsonReader.strings(map['payment_methods']),
      logo: CatalogPhotoDto.fromJson(map['logo']),
      cover: CatalogPhotoDto.fromJson(map['cover']),
      gallery: CatalogPhotoDto.listFromJson(photos['gallery']),
      galleryLimit: _int(limits['gallery']),
      portfolioLimit: _int(limits['portfolio']),
      serviceLimit: _int(limits['service']),
    );
  }
}

@freezed
abstract class ColorSuggestionDto with _$ColorSuggestionDto {
  const factory ColorSuggestionDto({
    String? chosen,
    @Default(false) bool valid,
    String? suggested,
  }) = _ColorSuggestionDto;

  factory ColorSuggestionDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ColorSuggestionDto(
      chosen: JsonReader.string(map['chosen']),
      valid: JsonReader.boolean(map['valid']),
      suggested: JsonReader.string(map['suggested']),
    );
  }
}

/// A service and its photo, from `get_salon_services`.
@freezed
abstract class ServicePhotoDto with _$ServicePhotoDto {
  const factory ServicePhotoDto({
    String? id,
    String? name,
    String? status,
    CatalogPhotoDto? photo,
  }) = _ServicePhotoDto;

  /// The services of every category, in the order of the client.
  static List<ServicePhotoDto> listFromJson(Object? json) => [
    for (final category in JsonReader.list(JsonReader.map(json)['categories']))
      for (final service in JsonReader.list(
        JsonReader.map(category)['services'],
      ))
        ServicePhotoDto(
          id: JsonReader.string(JsonReader.map(service)['id']),
          name: JsonReader.string(JsonReader.map(service)['name']),
          status: JsonReader.string(JsonReader.map(service)['status']),
          photo: CatalogPhotoDto.fromJson(JsonReader.map(service)['photo']),
        ),
  ];
}

/// A professional and her photo, from `get_salon_team`; with one
/// professional asked, also her portfolio.
@freezed
abstract class StaffPhotoDto with _$StaffPhotoDto {
  const factory StaffPhotoDto({
    String? id,
    String? displayName,
    CatalogPhotoDto? photo,
    int? portfolioCount,
    @Default([]) List<String> serviceIds,
    @Default(true) bool active,
    @Default(false) bool canEditProfile,
    @Default([]) List<CatalogPhotoDto> portfolio,
  }) = _StaffPhotoDto;

  factory StaffPhotoDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return StaffPhotoDto(
      id: JsonReader.string(map['id']),
      displayName: JsonReader.string(map['display_name']),
      photo: CatalogPhotoDto.fromJson(map['photo']),
      portfolioCount: _int(map['portfolio_count']),
      serviceIds: JsonReader.strings(map['service_ids']),
      active: map['active'] != false,
      canEditProfile: JsonReader.boolean(map['can_edit_profile']),
      portfolio: CatalogPhotoDto.listFromJson(map['portfolio']),
    );
  }

  /// The team of `get_salon_team` (a list), or the one professional asked.
  static List<StaffPhotoDto> listFromJson(Object? json) {
    final staff = JsonReader.map(json)['staff'];
    if (staff is Map) return [StaffPhotoDto.fromJson(staff)];
    return [
      for (final item in JsonReader.list(staff)) StaffPhotoDto.fromJson(item),
    ];
  }
}

/// The answer of `add_photo` (a table of one row, or the row itself).
@freezed
abstract class AddedPhotoDto with _$AddedPhotoDto {
  const factory AddedPhotoDto({
    String? photoId,
    @Default([]) List<String> replacedPaths,
  }) = _AddedPhotoDto;

  factory AddedPhotoDto.fromJson(Object? json) {
    final row = json is List && json.isNotEmpty ? json.first : json;
    final map = JsonReader.map(row);
    return AddedPhotoDto(
      photoId: JsonReader.string(map['photo_id']),
      replacedPaths: JsonReader.strings(map['replaced_paths']),
    );
  }
}
