import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/observability/observability_config.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// The share of screen loads and requests timed by Sentry. Low, to stay in
/// the free quota.
const double sentryTracesSampleRate = 0.1;

/// Sets Sentry up for [flavor] without personal data: no IP or user data,
/// no screenshots and no view hierarchy (CLAUDE.md, section 13; ADR-0023).
void configureSentry(
  SentryFlutterOptions options, {
  required ObservabilityConfig config,
  required AppFlavor flavor,
}) {
  options
    ..dsn = config.sentryDsn
    ..environment = flavor.name
    ..sendDefaultPii = false
    ..attachScreenshot = false
    ..attachViewHierarchy = false
    ..tracesSampleRate = sentryTracesSampleRate;
}

/// The message sent when `SENTRY_TEST_EVENT` is on.
String sentryTestMessage(AppFlavor flavor) =>
    'Horelia test event from the ${flavor.name} build';
