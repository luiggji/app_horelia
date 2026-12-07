import 'package:meta/meta.dart';

/// Where the notices of this browser stand (NGW-37, FR-043 to FR-046).
enum WebPushStatus {
  /// The browser sends no notices: Chrome or Edge.
  unsupported,

  /// iPhone in Safari: only from the home screen (iOS 16.4 or newer).
  appleInstallFirst,

  /// The browser was never asked here: the invitation first.
  notAsked,

  /// The person refused: how to turn it back on; never asked again alone.
  denied,

  /// Allowed, but this browser is not subscribed (turned off).
  off,

  /// This browser receives the notices of the salons of the account.
  on,
}

/// The subscription of this browser at the push service (Web Push).
@immutable
class PushSubscriptionKeys {
  const PushSubscriptionKeys({
    required this.endpoint,
    required this.p256dh,
    required this.auth,
  });

  final String endpoint;
  final String p256dh;
  final String auth;

  @override
  bool operator ==(Object other) =>
      other is PushSubscriptionKeys &&
      other.endpoint == endpoint &&
      other.p256dh == p256dh &&
      other.auth == auth;

  @override
  int get hashCode => Object.hash(endpoint, p256dh, auth);
}
