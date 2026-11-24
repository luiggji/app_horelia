import 'package:horelia_data/src/realtime/horelia_realtime.dart';
import 'package:horelia_data/src/realtime/supabase_realtime_transport.dart';

/// State of the link to a topic, as the transport reports it.
enum RealtimeLinkStatus {
  /// The topic was joined and messages can arrive.
  subscribed,

  /// The join or the link failed; the transport retries by itself.
  error,

  /// The link was closed (by the server, or by a call to
  /// [RealtimeLink.close]).
  closed,

  /// The join took too long; the transport retries by itself.
  timedOut,
}

/// One open link to a topic. Closing it stops its messages.
abstract interface class RealtimeLink {
  /// Leaves the topic and releases the link.
  Future<void> close();
}

/// The part of the Realtime client that [HoreliaRealtime] needs.
///
/// [SupabaseRealtimeTransport] is the real one; tests pass a fake channel.
abstract interface class RealtimeTransport {
  /// Joins the private [topic]. [onMessage] runs for every message (its
  /// content is ignored on purpose: signals carry no data, ADR-0029) and
  /// [onStatus] for every change of the link.
  RealtimeLink open(
    String topic, {
    required void Function() onMessage,
    required void Function(RealtimeLinkStatus status) onStatus,
  });

  /// Emits the new access token every time the session is renewed.
  Stream<String> get accessTokenRefreshes;

  /// Hands a renewed access token to the open channels.
  Future<void> updateAccessToken(String token);
}
