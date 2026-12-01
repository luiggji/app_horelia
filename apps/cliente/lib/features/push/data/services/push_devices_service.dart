import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The device functions of the database (contracts/rpc-push.md). It only
/// wraps them; the repository reads the answers and the failures.
class PushDevicesService {
  /// The service over [_rpc]; tests pass a fake server.
  PushDevicesService(this._rpc, {required this._accountId});

  /// The service over the Supabase client.
  factory PushDevicesService.supabase(SupabaseClient client) =>
      PushDevicesService(
        (function, params) => client.rpc<Object?>(function, params: params),
        accountId: () => client.auth.currentUser?.id,
      );

  final AgendaRpc _rpc;
  final String? Function() _accountId;

  /// The account of the session; null for a guest.
  String? get accountId => _accountId();

  /// `register_push_device`: answers `{ "device_id" }`.
  Future<Object?> register({
    required String token,
    required String flavor,
    String? appVersion,
  }) => _rpc('register_push_device', {
    'p_token': token,
    'p_flavor': flavor,
    'p_app_version': appVersion,
  });

  /// `unregister_push_device`.
  Future<Object?> unregister(String deviceId) =>
      _rpc('unregister_push_device', {'p_device_id': deviceId});
}
