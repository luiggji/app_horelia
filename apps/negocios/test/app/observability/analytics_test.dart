import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/app/observability/observability_config.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

class _MockPosthog extends Mock implements Posthog;

void main() {
  setUpAll(() => registerFallbackValue(PostHogConfig('fallback')));

  group('DisabledAnalytics', () {
    test('records nothing and keeps flags off', () async {
      const analytics = DisabledAnalytics();

      await analytics.track('anything', properties: {'a': 1});
      expect(await analytics.isFeatureEnabled('any_flag'), isFalse);
    });
  });

  group('PostHogAnalytics', () {
    late _MockPosthog posthog;

    setUp(() => posthog = _MockPosthog());

    test('sends events and asks for flags', () async {
      when(
        () => posthog.capture(
          eventName: any(named: 'eventName'),
          properties: any(named: 'properties'),
        ),
      ).thenAnswer((_) async {});
      when(() => posthog.isFeatureEnabled('new_home'))
          .thenAnswer((_) async => true);
      final analytics = PostHogAnalytics(posthog);

      await analytics.track('tab_opened', properties: {'tab': 'discover'});

      verify(
        () => posthog.capture(
          eventName: 'tab_opened',
          properties: {'tab': 'discover'},
        ),
      ).called(1);
      expect(await analytics.isFeatureEnabled('new_home'), isTrue);
    });

    test('identifies by the account id and resets', () async {
      when(() => posthog.identify(userId: 'account-id'))
          .thenAnswer((_) async {});
      when(() => posthog.reset()).thenAnswer((_) async {});
      final analytics = PostHogAnalytics(posthog);

      await analytics.identify('account-id');
      await analytics.reset();

      verify(() => posthog.identify(userId: 'account-id')).called(1);
      verify(() => posthog.reset()).called(1);
    });
  });

  group('posthogConfig', () {
    test('profiles only after sign-in and no session replay', () {
      final config = posthogConfig(
        const ObservabilityConfig(
          posthogKey: ' phc_test ',
          posthogHost: 'https://eu.i.posthog.com',
        ),
      );

      expect(config.projectToken, 'phc_test');
      expect(config.host, 'https://eu.i.posthog.com');
      expect(config.personProfiles, PostHogPersonProfiles.identifiedOnly);
      expect(config.sessionReplay, isFalse);
      expect(config.captureApplicationLifecycleEvents, isTrue);
    });
  });

  group('startAnalytics', () {
    test('stays off without a key', () async {
      final posthog = _MockPosthog();

      final analytics = await startAnalytics(
        const ObservabilityConfig(),
        posthog: posthog,
        isWeb: false,
      );

      expect(analytics, isA<DisabledAnalytics>());
      verifyNever(() => posthog.setup(any()));
    });

    test('stays off on the web preview', () async {
      final analytics = await startAnalytics(
        const ObservabilityConfig(posthogKey: 'phc_test'),
        posthog: _MockPosthog(),
        isWeb: true,
      );

      expect(analytics, isA<DisabledAnalytics>());
    });

    test('sets PostHog up when it has a key', () async {
      final posthog = _MockPosthog();
      when(() => posthog.setup(any())).thenAnswer((_) async {});

      final analytics = await startAnalytics(
        const ObservabilityConfig(posthogKey: 'phc_test'),
        posthog: posthog,
        isWeb: false,
      );

      expect(analytics, isA<PostHogAnalytics>());
      verify(() => posthog.setup(any())).called(1);
    });
  });

  test('names a failure by its kind, never by its message', () {
    expect(failureEventName(const NetworkFailure()), 'network');
    expect(
      failureEventName(
        const ValidationFailure(
          field: 'code',
          reason: ValidationReason.invalidCode,
        ),
      ),
      'invalid_code',
    );
    expect(
      failureEventName(
        const ValidationFailure(
          field: 'email',
          reason: ValidationReason.invalidFormat,
        ),
      ),
      'validation',
    );
    expect(
      failureEventName(const ConflictFailure(code: ConflictCodes.rateLimited)),
      'rate_limited',
    );
    expect(failureEventName(const ConflictFailure()), 'conflict');
    expect(
      failureEventName(
        const ConflictFailure(code: 'Email ana@example.com is invalid'),
      ),
      'conflict',
    );
    expect(failureEventName(const UnauthenticatedFailure()), 'unauthenticated');
    expect(failureEventName(const PermissionFailure()), 'permission');
    expect(failureEventName(const NotFoundFailure()), 'not_found');
    expect(failureEventName(const ServerFailure(code: '500')), 'server');
    expect(failureEventName(const UnexpectedFailure()), 'unexpected');
  });

  test('the disabled analytics identifies and resets nobody', () async {
    const analytics = DisabledAnalytics();
    await analytics.identify('account');
    await analytics.reset();
  });
}
