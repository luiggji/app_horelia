import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/observability/observability_config.dart';
import 'package:horelia_cliente/app/observability/sentry_setup.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  const dsn = 'https://key@o1.ingest.sentry.io/1';

  test('tags the flavor and sends no personal data', () {
    final options = SentryFlutterOptions();

    configureSentry(
      options,
      config: const ObservabilityConfig(sentryDsn: dsn),
      flavor: AppFlavor.stg,
    );

    expect(options.dsn, dsn);
    expect(options.environment, 'stg');
    expect(options.sendDefaultPii, isFalse);
    expect(options.attachScreenshot, isFalse);
    expect(options.attachViewHierarchy, isFalse);
    expect(options.tracesSampleRate, sentryTracesSampleRate);
  });

  test('the test message names the flavor', () {
    expect(sentryTestMessage(AppFlavor.dev), contains('dev build'));
  });
}
