import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps `list_flagged_appointments` and `keep_flagged_appointment`
/// (migration `20261203120600_add_flagged_appointments`). The answer comes
/// raw; the mapper reads it. No rule here.
abstract interface class ToDecideService {
  Future<Object?> listFlaggedAppointments(String establishmentId);

  Future<void> keepFlaggedAppointment(String appointmentId);
}

/// [ToDecideService] on Supabase.
class SupabaseToDecideService implements ToDecideService {
  SupabaseToDecideService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> listFlaggedAppointments(String establishmentId) =>
      _client.rpc<Object?>(
        'list_flagged_appointments',
        params: {'p_establishment_id': establishmentId},
      );

  @override
  Future<void> keepFlaggedAppointment(String appointmentId) =>
      _client.rpc<void>(
        'keep_flagged_appointment',
        params: {'p_appointment_id': appointmentId},
      );
}
