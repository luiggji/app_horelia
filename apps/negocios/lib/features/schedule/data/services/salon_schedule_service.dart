import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the schedule functions (contracts/rpc.md). Answers come raw. No
/// rule here.
abstract interface class SalonScheduleService {
  Future<Object?> getSalonSchedule(
    String establishmentId, {
    String? staffMemberId,
  });

  Future<Object?> updateBusinessHours(
    String establishmentId,
    List<Map<String, Object>> week, {
    required bool trim,
  });

  Future<void> setWorkSchedule(
    String staffMemberId,
    List<Map<String, Object>> week,
  );

  Future<Object?> addClosure(
    String establishmentId, {
    required String startsOn,
    required String endsOn,
    String? note,
  });

  Future<void> removeClosure(String closureId);

  Future<void> setHolidayOpening(
    String establishmentId,
    String holidayId, {
    required bool opens,
  });

  Future<Object?> createTimeOff({
    required String staffMemberId,
    required String kind,
    required String startsAt,
    required String endsAt,
    required bool allDay,
    String? reason,
  });

  Future<void> cancelTimeOff(String timeOffId);
}

/// [SalonScheduleService] on Supabase.
class SupabaseSalonScheduleService implements SalonScheduleService {
  SupabaseSalonScheduleService(this._client);

  final SupabaseClient _client;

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
  Future<Object?> updateBusinessHours(
    String establishmentId,
    List<Map<String, Object>> week, {
    required bool trim,
  }) => _client.rpc<Object?>(
    'update_business_hours',
    params: {
      'p_establishment_id': establishmentId,
      'p_week': week,
      'p_trim_schedules': trim,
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

  @override
  Future<Object?> addClosure(
    String establishmentId, {
    required String startsOn,
    required String endsOn,
    String? note,
  }) => _client.rpc<Object?>(
    'add_establishment_closure',
    params: {
      'p_establishment_id': establishmentId,
      'p_starts_on': startsOn,
      'p_ends_on': endsOn,
      'p_note': ?note,
    },
  );

  @override
  Future<void> removeClosure(String closureId) => _client.rpc<void>(
    'remove_establishment_closure',
    params: {'p_closure_id': closureId},
  );

  @override
  Future<void> setHolidayOpening(
    String establishmentId,
    String holidayId, {
    required bool opens,
  }) => _client.rpc<void>(
    'set_holiday_opening',
    params: {
      'p_establishment_id': establishmentId,
      'p_holiday_id': holidayId,
      'p_opens': opens,
    },
  );

  @override
  Future<Object?> createTimeOff({
    required String staffMemberId,
    required String kind,
    required String startsAt,
    required String endsAt,
    required bool allDay,
    String? reason,
  }) => _client.rpc<Object?>(
    'create_time_off',
    params: {
      'p_staff_member_id': staffMemberId,
      'p_kind': kind,
      'p_starts_at': startsAt,
      'p_ends_at': endsAt,
      'p_all_day': allDay,
      'p_reason': ?reason,
    },
  );

  @override
  Future<void> cancelTimeOff(String timeOffId) => _client.rpc<void>(
    'cancel_time_off',
    params: {'p_time_off_id': timeOffId},
  );
}
