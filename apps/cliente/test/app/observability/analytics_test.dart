import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/app/observability/observability_config.dart';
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
}
