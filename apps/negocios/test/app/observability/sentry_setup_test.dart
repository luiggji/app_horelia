import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/app/observability/observability_config.dart';
import 'package:horelia_negocios/app/observability/sentry_setup.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthApiException;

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
    expect(options.beforeSend, isNotNull);
    expect(options.beforeBreadcrumb, isNotNull);
  });

  group('the filter of personal data (FR-040, SC-006)', () {
    const jwt =
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJhYmMifQ.c2lnbmF0dXJl';
    // Built at run time, so the secret scanner does not take the test data
    // for real keys.
    final publishable = ['sb', 'publishable', 'AbC123', 'xyz'].join('_');
    final secret = ['sb', 'secret', 'ZZZ999'].join('_');
    final secrets = <String, String>{
      'e-mail': 'Ana.Souza+teste@example.com.br',
      'stored phone': '+5543999998888',
      'typed phone': '(43) 99999-8888',
      'phone with spaces': '43 99999-8888',
      'six-digit code': '123456',
      'JWT': jwt,
      'publishable key': publishable,
      'secret key': secret,
    };

    test('scrubText hides each kind of data', () {
      for (final MapEntry(key: kind, :value) in secrets.entries) {
        final scrubbed = scrubText('before $value after');
        expect(scrubbed, isNot(contains(value)), reason: kind);
        expect(scrubbed, startsWith('before '), reason: kind);
        expect(scrubbed, endsWith(' after'), reason: kind);
      }
    });

    test('keeps what is not personal', () {
      expect(
        scrubText('slot_unavailable at 2026-11-24'),
        'slot_unavailable at 2026-11-24',
      );
      expect(scrubText('status 500 in 12 ms'), 'status 500 in 12 ms');
    });

    test('an event leaves with no user and no personal data', () {
      final all = secrets.values.join(' ');
      final event = SentryEvent(
        message: SentryMessage(all, template: all, params: [all]),
        user: SentryUser(id: 'account-id', email: 'ana@example.com'),
        tags: {'screen': all},
        // Deprecated by Sentry, but still sent when a plugin fills it.
        // ignore: deprecated_member_use
        extra: {
          'nested': {
            'list': [all],
          },
        },
        transaction: '/sign-in/code?email=ana@example.com',
        exceptions: [SentryException(type: 'StateError', value: all)],
        breadcrumbs: [
          Breadcrumb(message: all, data: {'url': all}),
        ],
        request: SentryRequest(
          url: 'https://x.supabase.co/auth/v1/otp?email=ana@example.com',
          queryString: 'email=ana@example.com',
          fragment: 'access_token=$jwt',
          cookies: 'sb=$jwt',
        ),
      );

      final scrubbed = scrubEvent(event, Hint());
      final json = scrubbed.toJson().toString();

      expect(scrubbed.user, isNull);
      for (final MapEntry(key: kind, :value) in secrets.entries) {
        expect(json, isNot(contains(value)), reason: kind);
      }
      expect(json, isNot(contains('ana@example.com')));
      expect(scrubbed.request?.cookies, isNull);
    });

    test('an Auth error goes with its code only', () {
      const error = AuthApiException(
        'Email address "ana@example.com" is invalid',
        code: 'email_address_invalid',
        statusCode: '400',
      );
      final event = SentryEvent(
        throwable: error,
        exceptions: [
          SentryException(
            type: 'AuthApiException',
            value: error.toString(),
            throwable: error,
          ),
        ],
      );

      final value = scrubEvent(event, Hint()).exceptions!.single.value;

      expect(value, 'code: email_address_invalid');
    });

    test('a breadcrumb loses the data but stays', () {
      final breadcrumb = scrubBreadcrumb(
        Breadcrumb(message: 'code 654321 for ana@example.com', data: {'n': 1}),
        Hint(),
      );

      expect(breadcrumb?.message, 'code [code] for [email]');
      expect(breadcrumb?.data, {'n': 1});
      expect(scrubBreadcrumb(null, Hint()), isNull);
    });
  });

  test('the test message names the flavor', () {
    expect(sentryTestMessage(AppFlavor.dev), contains('dev build'));
  });
}
