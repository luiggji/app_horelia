import 'package:horelia_negocios/features/web_notifications/domain/entities/web_push.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The subscriptions of the account in the database (contracts/rpc.md):
/// `register_web_push_subscription` is idempotent by the endpoint.
abstract interface class WebPushService {
  Future<void> register(PushSubscriptionKeys keys, String deviceLabel);

  Future<void> unregister(String endpoint);
}

class SupabaseWebPushService implements WebPushService {
  SupabaseWebPushService(this._client);

  final SupabaseClient _client;

  @override
  Future<void> register(PushSubscriptionKeys keys, String deviceLabel) =>
      _client.rpc<void>(
        'register_web_push_subscription',
        params: {
          'p_endpoint': keys.endpoint,
          'p_p256dh': keys.p256dh,
          'p_auth': keys.auth,
          'p_device_label': deviceLabel,
        },
      );

  @override
  Future<void> unregister(String endpoint) => _client.rpc<void>(
    'unregister_web_push_subscription',
    params: {'p_endpoint': endpoint},
  );
}

/// The subscriptions of the demonstration, in memory.
class DemoWebPushService implements WebPushService {
  /// Endpoint to the device label.
  final Map<String, String> registered = {};

  @override
  Future<void> register(PushSubscriptionKeys keys, String deviceLabel) async =>
      registered[keys.endpoint] = deviceLabel;

  @override
  Future<void> unregister(String endpoint) async => registered.remove(endpoint);
}
