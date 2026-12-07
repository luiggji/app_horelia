import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/team/data/models/salon_team_dto.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';

/// The public address of a file of `catalog-media`, from its path; null
/// when it cannot be built (the demonstration).
typedef StaffMediaUrl = String? Function(String path);

/// Between the team functions and the entities. Rows that cannot be read
/// are left out; the team keeps the order of `position`.
abstract final class SalonTeamMapper {
  /// `.jpg` → `.sm.jpg`, as `private.small_path` does.
  static String _smallPathOf(String path) =>
      path.replaceFirst(RegExp(r'\.jpg$'), '.sm.jpg');

  static StaffPhoto? _photo(StaffMemberDto dto, StaffMediaUrl? url) {
    final path = dto.photoPath;
    if (path == null) return null;
    final small = dto.photoSmallPath ?? _smallPathOf(path);
    return StaffPhoto(path: path, smallPath: small, smallUrl: url?.call(small));
  }

  static StaffAccess _access(String? code) => switch (code) {
    'linked' => StaffAccess.linked,
    'no_access' => StaffAccess.noAccess,
    _ => StaffAccess.none,
  };

  static StaffMember? member(StaffMemberDto dto, {StaffMediaUrl? url}) {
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
      photo: _photo(dto, url),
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

  static SalonTeam team(SalonTeamDto dto, {StaffMediaUrl? url}) {
    final staff = [for (final item in dto.staff) ?member(item, url: url)]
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
}
