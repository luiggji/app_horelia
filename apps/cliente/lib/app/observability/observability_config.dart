import 'package:flutter/foundation.dart';

/// Keys of the error and analytics services, read from the build config file
/// (`--dart-define-from-file=config/<flavor>.json`).
///
/// They are public keys: both ship inside the app. An empty value turns the
/// service off, so a build without them still runs (ADR-0023).
@immutable
class ObservabilityConfig {
  const ObservabilityConfig({
    this.sentryDsn = '',
    this.posthogKey = '',
    this.posthogHost = defaultPosthogHost,
    this.sendSentryTestEvent = false,
  });

  /// Reads `SENTRY_DSN`, `POSTHOG_KEY`, `POSTHOG_HOST` and
  /// `SENTRY_TEST_EVENT` from the build defines.
  factory ObservabilityConfig.fromEnvironment() => ObservabilityConfig(
    sentryDsn: const String.fromEnvironment(sentryDsnKey).trim(),
    posthogKey: const String.fromEnvironment(posthogKeyKey).trim(),
    posthogHost: _orDefault(const String.fromEnvironment(posthogHostKey)),
    // The analyzer sees the define as `false`, the default; the build may not.
    // ignore: avoid_redundant_argument_values
    sendSentryTestEvent: const bool.fromEnvironment(sentryTestEventKey),
  );

  static const String sentryDsnKey = 'SENTRY_DSN';
  static const String posthogKeyKey = 'POSTHOG_KEY';
  static const String posthogHostKey = 'POSTHOG_HOST';
  static const String sentryTestEventKey = 'SENTRY_TEST_EVENT';

  /// PostHog Cloud in the US, the default of the PostHog SDK.
  static const String defaultPosthogHost = 'https://us.i.posthog.com';

  /// Where Sentry sends errors; empty turns Sentry off.
  final String sentryDsn;

  /// The PostHog project key; empty turns PostHog off.
  final String posthogKey;

  /// The PostHog instance.
  final String posthogHost;

  /// Sends one test message to Sentry at start, to check the setup.
  final bool sendSentryTestEvent;

  bool get sentryEnabled => sentryDsn.isNotEmpty;

  bool get posthogEnabled => posthogKey.isNotEmpty;

  static String _orDefault(String value) =>
      value.trim().isEmpty ? defaultPosthogHost : value.trim();
}
