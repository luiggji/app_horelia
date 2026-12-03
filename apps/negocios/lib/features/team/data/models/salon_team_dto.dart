import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';

part 'salon_team_dto.freezed.dart';

/// The raw answer of `get_salon_team` (contracts/rpc.md, "Leituras novas"),
/// read field by field: a value of the wrong type reads as missing, so one
/// odd row never breaks the screen.

int? _int(Object? value) => value is num ? value.toInt() : null;

@freezed
abstract class StaffMemberDto with _$StaffMemberDto {
  const factory StaffMemberDto({
    String? id,
    String? displayName,
    String? roleShort,
    String? roleLong,
    String? bio,
    @Default(true) bool active,
    int? position,
    String? access,
    @Default(false) bool isMe,
    String? photoPath,
    String? photoSmallPath,
    @Default([]) List<String> serviceIds,
    int? portfolioCount,
    DateTime? dataErasedAt,
    @Default(false) bool canEditProfile,
  }) = _StaffMemberDto;

  factory StaffMemberDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final photo = JsonReader.map(map['photo']);
    return StaffMemberDto(
      id: JsonReader.string(map['id']),
      displayName: JsonReader.string(map['display_name']),
      roleShort: JsonReader.string(map['role_short']),
      roleLong: JsonReader.string(map['role_long']),
      bio: JsonReader.string(map['bio']),
      active: map['active'] != false,
      position: _int(map['position']),
      access: JsonReader.string(map['access']),
      isMe: JsonReader.boolean(map['is_me']),
      photoPath: JsonReader.string(photo['path']),
      photoSmallPath: JsonReader.string(photo['small_path']),
      serviceIds: JsonReader.strings(map['service_ids']),
      portfolioCount: _int(map['portfolio_count']),
      dataErasedAt: JsonReader.instant(map['data_erased_at']),
      canEditProfile: JsonReader.boolean(map['can_edit_profile']),
    );
  }
}

@freezed
abstract class PlanUsageDto with _$PlanUsageDto {
  const factory PlanUsageDto({
    String? code,
    String? name,
    int? maxActiveStaff,
    int? activeStaff,
    String? nextCode,
    String? nextName,
    int? nextMaxActiveStaff,
  }) = _PlanUsageDto;

  factory PlanUsageDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final next = JsonReader.map(map['next']);
    return PlanUsageDto(
      code: JsonReader.string(map['code']),
      name: JsonReader.string(map['name']),
      maxActiveStaff: _int(map['max_active_staff']),
      activeStaff: _int(map['active_staff']),
      nextCode: JsonReader.string(next['code']),
      nextName: JsonReader.string(next['name']),
      nextMaxActiveStaff: _int(next['max_active_staff']),
    );
  }
}

@freezed
abstract class SalonTeamDto with _$SalonTeamDto {
  const factory SalonTeamDto({
    @Default(false) bool canEdit,
    @Default(false) bool canManageTimeOff,
    PlanUsageDto? plan,
    @Default([]) List<StaffMemberDto> staff,
  }) = _SalonTeamDto;

  /// `staff` is a list for the team and one object when a single record
  /// was asked (`p_staff_member_id`).
  factory SalonTeamDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final staff = map['staff'];
    return SalonTeamDto(
      canEdit: JsonReader.boolean(map['can_edit']),
      canManageTimeOff: JsonReader.boolean(map['can_manage_time_off']),
      plan: map['plan'] is Map ? PlanUsageDto.fromJson(map['plan']) : null,
      staff: [
        if (staff is Map)
          StaffMemberDto.fromJson(staff)
        else
          for (final item in JsonReader.list(staff))
            StaffMemberDto.fromJson(item),
      ],
    );
  }
}
