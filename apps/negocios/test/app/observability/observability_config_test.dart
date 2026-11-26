import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/observability/observability_config.dart';

void main() {
  test('without keys both services stay off', () {
    const config = ObservabilityConfig();

    expect(config.sentryEnabled, isFalse);
    expect(config.posthogEnabled, isFalse);
    expect(config.posthogHost, ObservabilityConfig.defaultPosthogHost);
    expect(config.sendSentryTestEvent, isFalse);
  });

  test('a key turns its service on', () {
    const config = ObservabilityConfig(
      sentryDsn: 'https://key@o1.ingest.sentry.io/1',
      posthogKey: 'phc_test',
    );

    expect(config.sentryEnabled, isTrue);
    expect(config.posthogEnabled, isTrue);
  });

  test('a build without the defines runs with everything off', () {
    final config = ObservabilityConfig.fromEnvironment();

    expect(config.sentryEnabled, isFalse);
    expect(config.posthogEnabled, isFalse);
    expect(config.posthogHost, ObservabilityConfig.defaultPosthogHost);
  });

  test('names the defines of the config file', () {
    expect(ObservabilityConfig.sentryDsnKey, 'SENTRY_DSN');
    expect(ObservabilityConfig.posthogKeyKey, 'POSTHOG_KEY');
    expect(ObservabilityConfig.posthogHostKey, 'POSTHOG_HOST');
    expect(ObservabilityConfig.sentryTestEventKey, 'SENTRY_TEST_EVENT');
  });
}
