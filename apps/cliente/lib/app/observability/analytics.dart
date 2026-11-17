import 'package:flutter/foundation.dart';
import 'package:horelia_cliente/app/observability/observability_config.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

/// Product events and feature flags (PostHog). Events carry no personal data:
/// names of screens and actions, never a name, e-mail or phone (ADR-0023).
abstract interface class Analytics {
  /// Records [event], such as `booking_confirmed`.
  Future<void> track(String event, {Map<String, Object>? properties});

  /// Whether the feature [flag] is on for this person.
  Future<bool> isFeatureEnabled(String flag);
}

/// Used when PostHog has no key, on the web preview and in tests: records
/// nothing and keeps every flag off.
class DisabledAnalytics implements Analytics {
  const DisabledAnalytics();

  @override
  Future<void> track(String event, {Map<String, Object>? properties}) async {}

  @override
  Future<bool> isFeatureEnabled(String flag) async => false;
}

/// [Analytics] backed by PostHog.
class PostHogAnalytics implements Analytics {
  PostHogAnalytics(this._posthog);

  final Posthog _posthog;

  @override
  Future<void> track(String event, {Map<String, Object>? properties}) =>
      _posthog.capture(eventName: event, properties: properties);

  @override
  Future<bool> isFeatureEnabled(String flag) => _posthog.isFeatureEnabled(flag);
}

/// PostHog without personal data: a person profile only after sign-in
/// (identified with the account id, never contact data) and no session
/// replay.
PostHogConfig posthogConfig(ObservabilityConfig config) =>
    PostHogConfig(config.posthogKey)
      ..host = config.posthogHost
      ..personProfiles = PostHogPersonProfiles.identifiedOnly
      ..sessionReplay = false
      ..captureApplicationLifecycleEvents = true;

/// Starts PostHog when it has a key and the app is not the web preview, which
/// would need the PostHog script in `web/index.html`.
Future<Analytics> startAnalytics(
  ObservabilityConfig config, {
  Posthog? posthog,
  bool isWeb = kIsWeb,
}) async {
  if (!config.posthogEnabled || isWeb) return const DisabledAnalytics();
  final client = posthog ?? Posthog();
  await client.setup(posthogConfig(config));
  return PostHogAnalytics(client);
}
