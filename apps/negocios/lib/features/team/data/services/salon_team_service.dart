import 'package:supabase_flutter/supabase_flutter.dart';

/// The bucket of the catalog's pictures (spec 004).
const String catalogMediaBucket = 'catalog-media';

/// Wraps the team functions (contracts/rpc.md), the work schedule of one
/// professional and the removal of files from `catalog-media`. Answers come
/// raw. No rule here.
abstract interface class SalonTeamService {
  Future<Object?> getSalonTeam(String establishmentId, {String? staffMemberId});

  Future<Object?> saveStaffMember(
    String establishmentId,
    Map<String, Object?> staff,
  );

  Future<void> updateStaffProfile(
    String staffMemberId,
    Map<String, Object?> profile,
  );

  Future<void> setStaffMemberActive(
    String staffMemberId, {
    required bool active,
  });

  Future<void> setStaffServices(String staffMemberId, List<String> serviceIds);

  Future<void> reorderStaffMembers(
    String establishmentId,
    List<String> staffMemberIds,
  );

  Future<Object?> addMeAsStaffMember(
    String establishmentId,
    Map<String, Object?> staff,
  );

  Future<Object?> eraseStaffMemberData(String staffMemberId);

  Future<void> removeFiles(List<String> paths);

  Future<Object?> getSalonSchedule(
    String establishmentId, {
    String? staffMemberId,
  });

  Future<void> setWorkSchedule(
    String staffMemberId,
    List<Map<String, Object>> week,
  );
}

/// [SalonTeamService] on Supabase.
class SupabaseSalonTeamService implements SalonTeamService {
  SupabaseSalonTeamService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> getSalonTeam(
    String establishmentId, {
    String? staffMemberId,
  }) => _client.rpc<Object?>(
    'get_salon_team',
    params: {
      'p_establishment_id': establishmentId,
      'p_staff_member_id': ?staffMemberId,
    },
  );

  @override
  Future<Object?> saveStaffMember(
    String establishmentId,
    Map<String, Object?> staff,
  ) => _client.rpc<Object?>(
    'save_staff_member',
    params: {'p_establishment_id': establishmentId, 'p_staff': staff},
  );

  @override
  Future<void> updateStaffProfile(
    String staffMemberId,
    Map<String, Object?> profile,
  ) => _client.rpc<void>(
    'update_staff_profile',
    params: {'p_staff_member_id': staffMemberId, 'p_profile': profile},
  );

  @override
  Future<void> setStaffMemberActive(
    String staffMemberId, {
    required bool active,
  }) => _client.rpc<void>(
    'set_staff_member_active',
    params: {'p_staff_member_id': staffMemberId, 'p_active': active},
  );

  @override
  Future<void> setStaffServices(
    String staffMemberId,
    List<String> serviceIds,
  ) => _client.rpc<void>(
    'set_staff_services',
    params: {'p_staff_member_id': staffMemberId, 'p_service_ids': serviceIds},
  );

  @override
  Future<void> reorderStaffMembers(
    String establishmentId,
    List<String> staffMemberIds,
  ) => _client.rpc<void>(
    'reorder_staff_members',
    params: {
      'p_establishment_id': establishmentId,
      'p_staff_member_ids': staffMemberIds,
    },
  );

  @override
  Future<Object?> addMeAsStaffMember(
    String establishmentId,
    Map<String, Object?> staff,
  ) => _client.rpc<Object?>(
    'add_me_as_staff_member',
    params: {'p_establishment_id': establishmentId, 'p_staff': staff},
  );

  @override
  Future<Object?> eraseStaffMemberData(String staffMemberId) =>
      _client.rpc<Object?>(
        'erase_staff_member_data',
        params: {'p_staff_member_id': staffMemberId},
      );

  @override
  Future<void> removeFiles(List<String> paths) =>
      _client.storage.from(catalogMediaBucket).remove(paths);

  @override
  Future<Object?> getSalonSchedule(
    String establishmentId, {
    String? staffMemberId,
  }) => _client.rpc<Object?>(
    'get_salon_schedule',
    params: {
      'p_establishment_id': establishmentId,
      'p_staff_member_id': ?staffMemberId,
    },
  );

  @override
  Future<void> setWorkSchedule(
    String staffMemberId,
    List<Map<String, Object>> week,
  ) => _client.rpc<void>(
    'set_work_schedule',
    params: {'p_staff_member_id': staffMemberId, 'p_week': week},
  );
}
