import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/salon_changes/data/mappers/change_preview_mapper.dart';
import 'package:horelia_negocios/features/salon_changes/data/models/change_preview_dto.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/team/data/models/salon_team_dto.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_week.dart';

/// Between the team functions and the entities. Rows that cannot be read
/// are left out; the team keeps the order of `position`.
abstract final class SalonTeamMapper {
  static StaffAccess _access(String? code) => switch (code) {
    'linked' => StaffAccess.linked,
    'no_access' => StaffAccess.noAccess,
    _ => StaffAccess.none,
  };

  static StaffMember? member(StaffMemberDto dto) {
    final id = dto.id;
    final name = dto.displayName;
    if (id == null || name == null) return null;
    return StaffMember(
      id: id,
      displayName: name,
      roleShort: dto.roleShort,
      roleLong: dto.roleLong,
      bio: dto.bio,
      active: dto.active,
      position: dto.position ?? 0,
      access: _access(dto.access),
      isMe: dto.isMe,
      photo: dto.photoPath == null
          ? null
          : StaffPhoto(path: dto.photoPath!, smallPath: dto.photoSmallPath),
      serviceIds: dto.serviceIds,
      portfolioCount: dto.portfolioCount,
      dataErasedAt: dto.dataErasedAt,
      canEditProfile: dto.canEditProfile,
    );
  }

  static PlanUsage? plan(PlanUsageDto? dto) {
    if (dto == null || dto.code == null || dto.name == null) return null;
    return PlanUsage(
      code: dto.code!,
      name: dto.name!,
      activeStaff: dto.activeStaff ?? 0,
      maxActiveStaff: dto.maxActiveStaff,
      next:
          dto.nextCode == null ||
              dto.nextName == null ||
              dto.nextMaxActiveStaff == null
          ? null
          : NextPlan(
              code: dto.nextCode!,
              name: dto.nextName!,
              maxActiveStaff: dto.nextMaxActiveStaff!,
            ),
    );
  }

  static SalonTeam team(SalonTeamDto dto) {
    final staff = [for (final item in dto.staff) ?member(item)]
      ..sort((a, b) => a.position.compareTo(b.position));
    return SalonTeam(
      canEdit: dto.canEdit,
      canManageTimeOff: dto.canManageTimeOff,
      plan: plan(dto.plan),
      staff: staff,
    );
  }

  static String? _text(String value) {
    final clean = value.trim();
    return clean.isEmpty ? null : clean;
  }

  /// The `p_staff` of `save_staff_member` and `add_me_as_staff_member`.
  /// `active` never goes: saving does not change it.
  static Map<String, Object?> draft(StaffDraft draft) => {
    'id': ?draft.id,
    'display_name': draft.displayName.trim(),
    'role_short': _text(draft.roleShort),
    'role_long': _text(draft.roleLong),
    'bio': _text(draft.bio),
  };

  /// The `p_profile` of `update_staff_profile`: never the name.
  static Map<String, Object?> profile(StaffDraft draft) => {
    'role_short': _text(draft.roleShort),
    'role_long': _text(draft.roleLong),
    'bio': _text(draft.bio),
  };

  /// The files `erase_staff_member_data` returns.
  static List<String> paths(Object? json) => JsonReader.strings(json);

  static List<HourRange> _ranges(Object? json) => [
    for (final item in JsonReader.list(json))
      ?ChangePreviewMapper.hourRange(HourRangeDto.fromJson(item)),
  ];

  /// The salon's hours and the work schedule of [staffMemberId] in the
  /// answer of `get_salon_schedule`.
  static StaffWeek week(Object? json, String staffMemberId) {
    final map = JsonReader.map(json);
    final timezone = JsonReader.string(map['timezone']);
    final schedule = JsonReader.list(map['work_schedules'])
        .map(JsonReader.map)
        .where((item) => item['staff_member_id'] == staffMemberId)
        .firstOrNull;
    return StaffWeek(
      zone: timezone == null
          ? EstablishmentTimeZone.saoPaulo
          : EstablishmentTimeZone.parse(timezone).valueOrNull ??
                EstablishmentTimeZone.saoPaulo,
      canEdit: JsonReader.boolean(map['can_edit']),
      businessHours: _ranges(map['business_hours']),
      workSchedule: _ranges(schedule?['ranges']),
    );
  }
}
