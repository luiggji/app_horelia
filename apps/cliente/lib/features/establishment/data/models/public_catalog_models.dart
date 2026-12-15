import 'package:freezed_annotation/freezed_annotation.dart';

part 'public_catalog_models.freezed.dart';
part 'public_catalog_models.g.dart';

// The answers of the public reads of the catalog (spec 004,
// contracts/public-read.md), as they come: only the keys the contract
// lists. The mappers in `data/mappers` turn them into entities.

/// `photo`: a published picture in the `catalog-media` bucket.
@freezed
abstract class PhotoDto with _$PhotoDto {
  const factory PhotoDto({
    required String id,
    required String path,
    String? smallPath,

    /// Null when the salon wrote none: the app writes one (FR-033).
    String? description,
  }) = _PhotoDto;

  factory PhotoDto.fromJson(Map<String, dynamic> json) =>
      _$PhotoDtoFromJson(json);
}

/// One stretch of a day, in minutes from midnight in the zone of the place.
@freezed
abstract class OpenRangeDto with _$OpenRangeDto {
  const factory OpenRangeDto({
    required int startMinute,
    required int endMinute,
  }) = _OpenRangeDto;

  factory OpenRangeDto.fromJson(Map<String, dynamic> json) =>
      _$OpenRangeDtoFromJson(json);
}

/// `week_hours`: one entry per day of the week, 1 (Monday) to 7.
@freezed
abstract class DayHoursDto with _$DayHoursDto {
  const factory DayHoursDto({
    required int weekday,
    @Default(<OpenRangeDto>[]) List<OpenRangeDto> ranges,
  }) = _DayHoursDto;

  factory DayHoursDto.fromJson(Map<String, dynamic> json) =>
      _$DayHoursDtoFromJson(json);
}

/// `place_summary` and, from `get_public_place`, the profile: the keys of
/// the profile are absent in the summary.
@freezed
abstract class PublicPlaceDto with _$PublicPlaceDto {
  const factory PublicPlaceDto({
    required String id,
    required String slug,
    required String name,
    required String kind,

    /// Null while the salon has no point on the map yet: the database
    /// accepts it (spec 010, P1-A), and the profile opens without it.
    double? latitude,
    double? longitude,
    String? district,
    String? city,
    String? state,
    int? distanceMeters,
    PhotoDto? cover,
    String? accentColor,
    String? initials,
    @Default(<String>[]) List<String> nicheCodes,
    @Default(<String>[]) List<String> nicheNames,
    int? minPriceCents,
    @Default(false) bool goesToClient,
    double? rating,
    @Default(0) int reviewCount,
    String? nextFreeSlot,

    /// Whether the account of the session saved the place; always false
    /// for a guest (spec 007, contracts/rpc-cliente.md).
    @Default(false) bool isFavorite,
    // The profile (`get_public_place`).
    String? tagline,
    String? description,
    String? instagramHandle,
    String? whatsappE164,
    @Default(<String>[]) List<String> amenities,
    @Default(<String>[]) List<String> paymentMethods,
    String? timezone,
    String? postalCode,
    String? street,
    String? streetNumber,
    String? addressComplement,
    PhotoDto? logo,
    @Default(<PhotoDto>[]) List<PhotoDto> photos,
    @Default(<DayHoursDto>[]) List<DayHoursDto> weekHours,

    /// Local days, `YYYY-MM-DD`.
    @Default(<String>[]) List<String> closedDays,
    @Default(true) bool hasVisibleServices,
    int? freeCancelHours,
    int? lateToleranceMinutes,

    /// Whether the salon takes "sem preferência" (spec 005, R19).
    @Default(true) bool acceptsNoPreference,
  }) = _PublicPlaceDto;

  factory PublicPlaceDto.fromJson(Map<String, dynamic> json) =>
      _$PublicPlaceDtoFromJson(json);
}

/// An option (`variants`) or an extra (`addons`) of a service.
@freezed
abstract class ServicePartDto with _$ServicePartDto {
  const factory ServicePartDto({
    required String id,
    required String name,
    required int durationMinutes,
    required int priceCents,
  }) = _ServicePartDto;

  factory ServicePartDto.fromJson(Map<String, dynamic> json) =>
      _$ServicePartDtoFromJson(json);
}

/// "Serviço público" of `list_public_services` and `get_public_service`.
@freezed
abstract class PublicServiceDto with _$PublicServiceDto {
  const factory PublicServiceDto({
    required String id,
    required String establishmentId,
    required String nicheCode,
    required String nicheName,
    required String name,

    /// `fixed`, `from` or `on_evaluation`.
    required String priceMode,
    required int durationMinutes,
    String? nicheImagePath,
    String? description,
    String? preparationNote,
    int? priceCents,
    String? optionsTitle,
    @Default(<ServicePartDto>[]) List<ServicePartDto> variants,
    @Default(<ServicePartDto>[]) List<ServicePartDto> addons,
    PhotoDto? photo,

    /// Only from `get_public_service`.
    String? establishmentSlug,
  }) = _PublicServiceDto;

  factory PublicServiceDto.fromJson(Map<String, dynamic> json) =>
      _$PublicServiceDtoFromJson(json);
}

/// A photo of the portfolio of a professional.
@freezed
abstract class PortfolioDto with _$PortfolioDto {
  const factory PortfolioDto({
    required String id,
    required String path,
    required String title,
    String? smallPath,
    String? tag,
    String? description,

    /// Null when the service is not visible or she no longer does it.
    String? serviceId,
  }) = _PortfolioDto;

  factory PortfolioDto.fromJson(Map<String, dynamic> json) =>
      _$PortfolioDtoFromJson(json);
}

/// "Profissional pública" of `list_public_team` and
/// `get_public_staff_member`.
@freezed
abstract class PublicStaffDto with _$PublicStaffDto {
  const factory PublicStaffDto({
    required String id,
    required String establishmentId,
    required String displayName,
    String? roleShort,
    String? roleLong,
    String? bio,
    PhotoDto? photo,
    @Default(<String>[]) List<String> serviceIds,
    @Default(<PortfolioDto>[]) List<PortfolioDto> portfolio,
    String? nextFreeSlot,

    /// The IANA zone of the place, next to [nextFreeSlot] (spec 005).
    String? timezone,

    /// Only from `get_public_staff_member`.
    String? establishmentSlug,
  }) = _PublicStaffDto;

  factory PublicStaffDto.fromJson(Map<String, dynamic> json) =>
      _$PublicStaffDtoFromJson(json);
}

/// A type of service of `list_public_taxonomy`.
@freezed
abstract class ServiceTypeDto with _$ServiceTypeDto {
  const factory ServiceTypeDto({
    required String id,
    required String code,
    required String name,
    @Default(false) bool isOther,
  }) = _ServiceTypeDto;

  factory ServiceTypeDto.fromJson(Map<String, dynamic> json) =>
      _$ServiceTypeDtoFromJson(json);
}

/// A niche of `list_public_taxonomy`, in the order of Horélia.
@freezed
abstract class NicheDto with _$NicheDto {
  const factory NicheDto({
    required String code,
    required String name,
    String? imagePath,
    @Default(0) int listedPlaceCount,
    @Default(<ServiceTypeDto>[]) List<ServiceTypeDto> types,
  }) = _NicheDto;

  factory NicheDto.fromJson(Map<String, dynamic> json) =>
      _$NicheDtoFromJson(json);
}

/// The city of the title of Descobrir (FR-045).
@freezed
abstract class CityDto with _$CityDto {
  const factory CityDto({
    required String name,
    required double latitude,
    required double longitude,
    String? state,
  }) = _CityDto;

  factory CityDto.fromJson(Map<String, dynamic> json) =>
      _$CityDtoFromJson(json);
}

/// The answer of `search_public_places`.
@freezed
abstract class SearchAnswerDto with _$SearchAnswerDto {
  const factory SearchAnswerDto({
    required CityDto city,
    @Default(<PublicPlaceDto>[]) List<PublicPlaceDto> places,
    @Default(0) int total,
    @Default(false) bool locationKnown,
    @Default(<String>[]) List<String> alternatives,
  }) = _SearchAnswerDto;

  factory SearchAnswerDto.fromJson(Map<String, dynamic> json) =>
      _$SearchAnswerDtoFromJson(json);
}

/// A type of service suggested while typing.
@freezed
abstract class SuggestedTypeDto with _$SuggestedTypeDto {
  const factory SuggestedTypeDto({
    required String name,
    required String nicheName,
    required int placeCount,
    String? nicheCode,
  }) = _SuggestedTypeDto;

  factory SuggestedTypeDto.fromJson(Map<String, dynamic> json) =>
      _$SuggestedTypeDtoFromJson(json);
}

/// The answer of `suggest_public_search`.
@freezed
abstract class SuggestAnswerDto with _$SuggestAnswerDto {
  const factory SuggestAnswerDto({
    @Default(<SuggestedTypeDto>[]) List<SuggestedTypeDto> serviceTypes,
    @Default(<PublicPlaceDto>[]) List<PublicPlaceDto> places,

    /// Up to 3 places near with a free time still today (spec 005, M13).
    @Default(<PublicPlaceDto>[]) List<PublicPlaceDto> placesWithSlotToday,
  }) = _SuggestAnswerDto;

  factory SuggestAnswerDto.fromJson(Map<String, dynamic> json) =>
      _$SuggestAnswerDtoFromJson(json);
}
