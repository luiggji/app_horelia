import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps `get_booking_rules` and `update_booking_rules`
/// (contracts/rpc.md). Answers come raw. No rule here.
abstract interface class BookingRulesService {
  Future<Object?> getBookingRules(String establishmentId);

  Future<Object?> updateBookingRules(
    String establishmentId,
    Map<String, Object> rules,
  );
}

/// [BookingRulesService] on Supabase.
class SupabaseBookingRulesService implements BookingRulesService {
  SupabaseBookingRulesService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> getBookingRules(String establishmentId) =>
      _client.rpc<Object?>(
        'get_booking_rules',
        params: {'p_establishment_id': establishmentId},
      );

  @override
  Future<Object?> updateBookingRules(
    String establishmentId,
    Map<String, Object> rules,
  ) => _client.rpc<Object?>(
    'update_booking_rules',
    params: {'p_establishment_id': establishmentId, 'p_rules': rules},
  );
}
