import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/install_prompt.dart';
import 'package:horelia_negocios/app/access/panel_watch.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/app/observability/panel_events.dart';
import 'package:horelia_negocios/app/web/install.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/invitation.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/invitations_repository.dart';
import 'package:horelia_negocios/features/access/ui/view_models/invitation_view_model.dart';
import 'package:horelia_negocios/features/onboarding/data/repositories/supabase_onboarding_repository.dart';
import 'package:horelia_negocios/features/onboarding/data/services/onboarding_service.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/onboarding_view_model.dart';
import 'package:horelia_negocios/features/security/domain/entities/second_step.dart';
import 'package:horelia_negocios/features/security/domain/repositories/second_factor_repository.dart';
import 'package:horelia_negocios/features/security/ui/view_models/enroll_view_model.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_bridge.dart';
import 'package:horelia_negocios/features/web_notifications/ui/view_models/web_notifications_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/recording_analytics.dart';
import '../../helpers/test_app.dart';

class _MockInvitations extends Mock implements InvitationsRepository;

class _MockSecondFactor extends Mock implements SecondFactorRepository;

const MfaEnrollment _enrollment = MfaEnrollment(
  factorId: 'f1',
  qrCode: 'data:image/svg+xml;utf8,<svg/>',
  secret: 'JBSWY3DPEHPK3PXP',
  uri: 'otpauth://totp/x',
);

/// Nothing that could be personal: only short codes.
final RegExp _code = RegExp(r'^[a-z_]{1,32}$');

void _onlyCodes(RecordingAnalytics analytics) {
  for (final (name, properties) in analytics.events) {
    expect(name, matches(_code));
    for (final MapEntry(:key, :value) in (properties ?? {}).entries) {
      expect(key, matches(_code));
      expect('$value', matches(_code), reason: '$name.$key');
    }
  }
}

// Spec 010, T089: the six events of the panel and their properties, with
// no personal data (contracts/app.md).
void main() {
  setUpAll(() => registerFallbackValue(_enrollment));

  late RecordingAnalytics analytics;
  setUp(() => analytics = RecordingAnalytics());

  test('invitation_accepted carries the role and nothing else', () async {
    final invitations = _MockInvitations();
    when(() => invitations.get('i1')).thenAnswer(
      (_) async => Success(
        InvitationView(
          state: InvitationStatus.pending,
          establishmentName: 'Studio Bela Flor',
          role: MembershipRole.manager,
          expiresOnLocal: DateTime.utc(2026, 12, 10),
          invitedByName: 'Marina Alves',
          emailMasked: 'ma•••@email.com',
        ),
      ),
    );
    when(() => invitations.accept('i1')).thenAnswer(
      (_) async => const Success(JoinedEstablishment(DemoIds.belaFlor)),
    );
    final viewModel = InvitationViewModel(
      invitations,
      invitationId: 'i1',
      analytics: analytics,
    );
    await viewModel.load();
    await viewModel.accept();
    expect(analytics.described, ['invitation_accepted {role: manager}']);
    _onlyCodes(analytics);
    await viewModel.close();
  });

  test('onboarding_submitted, only when the database takes it', () async {
    final service = DemoOnboardingService(
      clock: FixedClock(DateTime.utc(2026, 12, 7)),
    );
    final viewModel = OnboardingViewModel(
      SupabaseOnboardingRepository(service),
      establishmentId: DemoIds.lirio,
      analytics: analytics,
    );
    await viewModel.load();
    await viewModel.submit();
    expect(analytics.names, isEmpty, reason: 'still incomplete');
    service.fillRegistration();
    await viewModel.load();
    await viewModel.submit();
    expect(analytics.described, ['onboarding_submitted {}']);
    await viewModel.close();
  });

  test('second_factor_enrolled after the right code', () async {
    final repository = _MockSecondFactor();
    when(repository.enroll).thenAnswer((_) async => const Success(_enrollment));
    when(() => repository.confirm(any(), any()))
        .thenAnswer((_) async => const Success(null));
    when(repository.createRecoveryCodes)
        .thenAnswer((_) async => const Success(RecoveryCodes(['aaaa-bbbb'])));
    final viewModel = EnrollViewModel(repository, analytics: analytics);
    await viewModel.start();
    await viewModel.confirm('123456');
    expect(analytics.described, ['second_factor_enrolled {}']);
    await viewModel.close();
  });

  group('wired by the app', () {
    late FakeInstallBridge install;
    late FakeWebPushBridge push;

    setUp(() async {
      await GetIt.instance.reset();
      SharedPreferences.setMockInitialValues({});
      install = FakeInstallBridge();
      push = FakeWebPushBridge();
      getIt
        ..registerSingleton<InstallBridge>(install)
        ..registerSingleton<WebPushBridge>(push);
      configureDependencies(
        flavor: AppFlavor.dev,
        registerAccount: (getIt) =>
            getIt.registerSingleton<AuthRepository>(signedInAuth()),
        preferences: await SharedPreferences.getInstance(),
        clock: FixedClock(boardNow),
        analytics: analytics,
        config: const NegociosConfig(
          webPushVapidPublicKey: 'BKeyForTests',
          build: 3,
        ),
      );
    });

    test('web_push_enabled with the platform', () async {
      final viewModel = getIt<WebNotificationsViewModel>();
      await viewModel.load();
      await viewModel.enable();
      push
        ..apple = true
        ..standalone = true;
      await viewModel.disable();
      await viewModel.enable();
      expect(analytics.described, [
        'web_push_enabled {platform: desktop}',
        'web_push_enabled {platform: ios}',
      ]);
      _onlyCodes(analytics);
      await viewModel.close();
    });

    test('pwa_installed and new_version_reloaded', () async {
      getIt<InstallPrompt>().start();
      install.install();
      getIt<VersionWatch>().update('/e/x/agenda');
      expect(analytics.described, [
        'pwa_installed {}',
        'new_version_reloaded {}',
      ]);
      expect(PanelEvents.pwaInstalled, 'pwa_installed');
    });
  });
}
