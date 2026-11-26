import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the database functions of the salon agenda (rpc-salao.md). Answers
/// come raw; the mappers read them. No rule here.
abstract interface class SalonAgendaService {
  Future<Object?> getSalonAgenda({
    required String establishmentId,
    required String from,
    required int days,
    String? staffMemberId,
  });

  Future<Object?> getSalonAppointment(String appointmentId);

  Future<Object?> blockAgendaTime({
    required String establishmentId,
    required String staffMemberId,
    required DateTime startsAt,
    required DateTime endsAt,
    String? note,
  });

  Future<void> releaseAgendaBlock(String blockId);

  Future<Object?> cancelAppointmentByEstablishment(
    String appointmentId,
    String reason,
  );

  Future<Object?> closeAppointment(String appointmentId, String outcome);
}

/// [SalonAgendaService] on Supabase. Used once the functions of spec 005
/// are in the project (`HORELIA_REAL_DATA`).
class SupabaseSalonAgendaService implements SalonAgendaService {
  SupabaseSalonAgendaService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> getSalonAgenda({
    required String establishmentId,
    required String from,
    required int days,
    String? staffMemberId,
  }) => _client.rpc<Object?>(
    'get_salon_agenda',
    params: {
      'p_establishment_id': establishmentId,
      'p_from': from,
      'p_days': days,
      'p_staff_member_id': staffMemberId,
    },
  );

  @override
  Future<Object?> getSalonAppointment(String appointmentId) =>
      _client.rpc<Object?>(
        'get_salon_appointment',
        params: {'p_appointment_id': appointmentId},
      );

  @override
  Future<Object?> blockAgendaTime({
    required String establishmentId,
    required String staffMemberId,
    required DateTime startsAt,
    required DateTime endsAt,
    String? note,
  }) => _client.rpc<Object?>(
    'block_agenda_time',
    params: {
      'p_establishment_id': establishmentId,
      'p_staff_member_id': staffMemberId,
      'p_starts_at': startsAt.toUtc().toIso8601String(),
      'p_ends_at': endsAt.toUtc().toIso8601String(),
      'p_note': note,
    },
  );

  @override
  Future<void> releaseAgendaBlock(String blockId) => _client.rpc<void>(
    'release_agenda_block',
    params: {'p_block_id': blockId},
  );

  @override
  Future<Object?> cancelAppointmentByEstablishment(
    String appointmentId,
    String reason,
  ) => _client.rpc<Object?>(
    'cancel_appointment_by_establishment',
    params: {'p_appointment_id': appointmentId, 'p_reason': reason},
  );

  @override
  Future<Object?> closeAppointment(String appointmentId, String outcome) =>
      _client.rpc<Object?>(
        'close_appointment',
        params: {'p_appointment_id': appointmentId, 'p_outcome': outcome},
      );
}
