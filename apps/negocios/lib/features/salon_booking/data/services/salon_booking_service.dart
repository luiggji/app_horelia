import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the functions of booking for the client (spec 008,
/// contracts/rpc-salao.md, and the free slots of spec 005). Answers come
/// raw. No rule here.
abstract interface class SalonBookingService {
  Future<Object?> getAvailabilityMonth({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required int year,
    required int month,
  });

  Future<Object?> getAvailableSlots({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required String date,
  });

  Future<Object?> getNearestSlots({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required DateTime around,
  });

  Future<Object?> bookAppointmentByEstablishment({
    required String establishmentId,
    required String clientId,
    required List<Map<String, Object?>> lines,
    required DateTime startsAt,
    required String requestId,
    String? staffNote,
  });

  Future<Object?> fitInAppointment({
    required String establishmentId,
    required String clientId,
    required List<Map<String, Object?>> lines,
    required String localDate,
    required String localTime,
    required bool confirmOutsideHours,
    required String requestId,
    String? staffNote,
  });

  Future<Object?> getSalonRescheduleMonth({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    required int year,
    required int month,
  });

  Future<Object?> getSalonRescheduleSlots({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    required String date,
  });

  Future<Object?> rescheduleAppointmentByEstablishment({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    DateTime? startsAt,
    String? localDate,
    String? localTime,
    bool confirmOutsideHours = false,
  });
}

/// [SalonBookingService] on Supabase.
class SupabaseSalonBookingService implements SalonBookingService {
  SupabaseSalonBookingService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> getAvailabilityMonth({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required int year,
    required int month,
  }) => _client.rpc<Object?>(
    'get_availability_month',
    params: {
      'p_establishment_id': establishmentId,
      'p_lines': lines,
      'p_year': year,
      'p_month': month,
    },
  );

  @override
  Future<Object?> getAvailableSlots({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required String date,
  }) => _client.rpc<Object?>(
    'get_available_slots',
    params: {
      'p_establishment_id': establishmentId,
      'p_lines': lines,
      'p_date': date,
    },
  );

  @override
  Future<Object?> getNearestSlots({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required DateTime around,
  }) => _client.rpc<Object?>(
    'get_nearest_slots',
    params: {
      'p_establishment_id': establishmentId,
      'p_lines': lines,
      'p_around': around.toUtc().toIso8601String(),
    },
  );

  @override
  Future<Object?> bookAppointmentByEstablishment({
    required String establishmentId,
    required String clientId,
    required List<Map<String, Object?>> lines,
    required DateTime startsAt,
    required String requestId,
    String? staffNote,
  }) => _client.rpc<Object?>(
    'book_appointment_by_establishment',
    params: {
      'p_establishment_id': establishmentId,
      'p_client_id': clientId,
      'p_lines': lines,
      'p_starts_at': startsAt.toUtc().toIso8601String(),
      'p_request_id': requestId,
      'p_staff_note': staffNote,
    },
  );

  @override
  Future<Object?> fitInAppointment({
    required String establishmentId,
    required String clientId,
    required List<Map<String, Object?>> lines,
    required String localDate,
    required String localTime,
    required bool confirmOutsideHours,
    required String requestId,
    String? staffNote,
  }) => _client.rpc<Object?>(
    'fit_in_appointment',
    params: {
      'p_establishment_id': establishmentId,
      'p_client_id': clientId,
      'p_lines': lines,
      'p_local_date': localDate,
      'p_local_time': localTime,
      'p_confirm_outside_hours': confirmOutsideHours,
      'p_request_id': requestId,
      'p_staff_note': staffNote,
    },
  );

  @override
  Future<Object?> getSalonRescheduleMonth({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    required int year,
    required int month,
  }) => _client.rpc<Object?>(
    'get_salon_reschedule_month',
    params: {
      'p_appointment_id': appointmentId,
      'p_year': year,
      'p_month': month,
      'p_moves': moves,
    },
  );

  @override
  Future<Object?> getSalonRescheduleSlots({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    required String date,
  }) => _client.rpc<Object?>(
    'get_salon_reschedule_slots',
    params: {
      'p_appointment_id': appointmentId,
      'p_date': date,
      'p_moves': moves,
    },
  );

  @override
  Future<Object?> rescheduleAppointmentByEstablishment({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    DateTime? startsAt,
    String? localDate,
    String? localTime,
    bool confirmOutsideHours = false,
  }) => _client.rpc<Object?>(
    'reschedule_appointment_by_establishment',
    params: {
      'p_appointment_id': appointmentId,
      'p_moves': moves,
      'p_starts_at': startsAt?.toUtc().toIso8601String(),
      'p_local_date': localDate,
      'p_local_time': localTime,
      'p_confirm_outside_hours': confirmOutsideHours,
    },
  );
}
