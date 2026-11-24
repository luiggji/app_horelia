import 'package:horelia_data/src/realtime/realtime_transport.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [RealtimeTransport] over the Supabase Realtime client: private Broadcast
/// channels authorized by the policies on `realtime.messages` (ADR-0029).
final class SupabaseRealtimeTransport implements RealtimeTransport {
  /// Creates the transport over the Supabase client.
  SupabaseRealtimeTransport(this._client);

  final SupabaseClient _client;

  @override
  RealtimeLink open(
    String topic, {
    required void Function() onMessage,
    required void Function(RealtimeLinkStatus status) onStatus,
  }) {
    final channel = _client.channel(
      topic,
      opts: const RealtimeChannelConfig(private: true),
    );
    channel
        .onBroadcast(event: '*', callback: (_) => onMessage())
        .subscribe((status, _) => onStatus(_statusOf(status)));
    return _SupabaseRealtimeLink(_client, channel);
  }

  @override
  Stream<String> get accessTokenRefreshes => _client.auth.onAuthStateChange
      .where((state) => state.event == AuthChangeEvent.tokenRefreshed)
      .map((state) => state.session?.accessToken)
      .where((token) => token != null)
      .cast<String>();

  /// The Supabase client already forwards a renewed token to its channels;
  /// handing it again is a no-op then, and keeps the channel authorized when
  /// that forwarding was skipped (it ignores an invalid token on start).
  @override
  Future<void> updateAccessToken(String token) =>
      _client.realtime.setAuth(token);

  static RealtimeLinkStatus _statusOf(RealtimeSubscribeStatus status) =>
      switch (status) {
        RealtimeSubscribeStatus.subscribed => RealtimeLinkStatus.subscribed,
        RealtimeSubscribeStatus.channelError => RealtimeLinkStatus.error,
        RealtimeSubscribeStatus.closed => RealtimeLinkStatus.closed,
        RealtimeSubscribeStatus.timedOut => RealtimeLinkStatus.timedOut,
      };
}

final class _SupabaseRealtimeLink implements RealtimeLink {
  _SupabaseRealtimeLink(this._client, this._channel);

  final SupabaseClient _client;
  final RealtimeChannel _channel;

  @override
  Future<void> close() async {
    await _client.removeChannel(_channel);
  }
}
