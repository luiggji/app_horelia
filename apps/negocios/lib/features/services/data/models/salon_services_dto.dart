import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';

part 'salon_services_dto.freezed.dart';

/// The raw answer of `get_salon_services` (contracts/rpc.md, "Leituras
/// novas"), read field by field: a value of the wrong type reads as
/// missing, so one odd row never breaks the screen.

int? _int(Object? value) => value is num ? value.toInt() : null;

@freezed
abstract class ServiceItemDto with _$ServiceItemDto {
  const factory ServiceItemDto({
    String? id,
    String? name,
    int? durationMinutes,
    int? priceCents,
  }) = _ServiceItemDto;

  factory ServiceItemDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ServiceItemDto(
      id: JsonReader.string(map['id']),
      name: JsonReader.string(map['name']),
      durationMinutes: _int(map['duration_minutes']),
      priceCents: _int(map['price_cents']),
    );
  }
}

@freezed
abstract class ServiceStaffDto with _$ServiceStaffDto {
  const factory ServiceStaffDto({
    String? id,
    String? displayName,
    @Default(true) bool active,
    String? roleShort,
  }) = _ServiceStaffDto;

  factory ServiceStaffDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ServiceStaffDto(
      id: JsonReader.string(map['id']),
      displayName: JsonReader.string(map['display_name']),
      active: map['active'] != false,
      roleShort: JsonReader.string(map['role_short']),
    );
  }
}

@freezed
abstract class SalonServiceDto with _$SalonServiceDto {
  const factory SalonServiceDto({
    String? id,
    String? name,
    String? serviceTypeId,
    String? serviceTypeName,
    String? status,
    String? takenDownReason,
    DateTime? takenDownAt,
    String? priceMode,
    int? priceCents,
    int? priceFromCents,
    int? durationMinutes,
    String? photoPath,
    @Default([]) List<ServiceStaffDto> staff,
    @Default([]) List<String> warnings,
    String? description,
    String? preparationNote,
    String? optionsTitle,
    int? bufferAfterMinutes,
    int? maintenanceCycleDays,
    @Default([]) List<ServiceItemDto> variants,
    @Default([]) List<ServiceItemDto> addons,
  }) = _SalonServiceDto;

  factory SalonServiceDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final type = JsonReader.map(map['service_type']);
    final takenDown = JsonReader.map(map['taken_down']);
    final photo = JsonReader.map(map['photo']);
    return SalonServiceDto(
      id: JsonReader.string(map['id']),
      name: JsonReader.string(map['name']),
      serviceTypeId: JsonReader.string(type['id']),
      serviceTypeName: JsonReader.string(type['name']),
      status: JsonReader.string(map['status']),
      takenDownReason: JsonReader.string(takenDown['reason']),
      takenDownAt: JsonReader.instant(takenDown['at']),
      priceMode: JsonReader.string(map['price_mode']),
      priceCents: _int(map['price_cents']),
      priceFromCents: _int(map['price_from_cents']),
      durationMinutes: _int(map['duration_minutes']),
      photoPath: JsonReader.string(photo['path']),
      staff: [
        for (final item in JsonReader.list(map['staff']))
          ServiceStaffDto.fromJson(item),
      ],
      warnings: JsonReader.strings(map['warnings']),
      description: JsonReader.string(map['description']),
      preparationNote: JsonReader.string(map['preparation_note']),
      optionsTitle: JsonReader.string(map['options_title']),
      bufferAfterMinutes: _int(map['buffer_after_minutes']),
      maintenanceCycleDays: _int(map['maintenance_cycle_days']),
      variants: [
        for (final item in JsonReader.list(map['variants']))
          ServiceItemDto.fromJson(item),
      ],
      addons: [
        for (final item in JsonReader.list(map['addons']))
          ServiceItemDto.fromJson(item),
      ],
    );
  }
}

@freezed
abstract class ServiceCategoryDto with _$ServiceCategoryDto {
  const factory ServiceCategoryDto({
    String? nicheId,
    String? nicheName,
    String? nicheSlug,
    @Default([]) List<SalonServiceDto> services,
  }) = _ServiceCategoryDto;

  factory ServiceCategoryDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final niche = JsonReader.map(map['niche']);
    return ServiceCategoryDto(
      nicheId: JsonReader.string(niche['id']),
      nicheName: JsonReader.string(niche['name']),
      nicheSlug: JsonReader.string(niche['slug']),
      services: [
        for (final item in JsonReader.list(map['services']))
          SalonServiceDto.fromJson(item),
      ],
    );
  }
}

@freezed
abstract class SalonServicesDto with _$SalonServicesDto {
  const factory SalonServicesDto({
    String? status,
    String? timezone,
    @Default(false) bool canEdit,
    @Default([]) List<ServiceCategoryDto> categories,
  }) = _SalonServicesDto;

  /// With `p_service_id` the database answers the one service, with its
  /// niche inside (`service.niche`), instead of `categories`: read as a
  /// category of that one service.
  factory SalonServicesDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final establishment = JsonReader.map(map['establishment']);
    final single = map['service'];
    return SalonServicesDto(
      status: JsonReader.string(establishment['status']),
      timezone: JsonReader.string(establishment['timezone']),
      canEdit: JsonReader.boolean(map['can_edit']),
      categories: [
        if (single is Map && !map.containsKey('categories'))
          ServiceCategoryDto.fromJson({
            'niche': JsonReader.map(single)['niche'],
            'services': [single],
          })
        else
          for (final item in JsonReader.list(map['categories']))
            ServiceCategoryDto.fromJson(item),
      ],
    );
  }
}
