import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/access/approval_seen.dart';
import 'package:horelia_negocios/app/access/draft_store.dart';
import 'package:horelia_negocios/app/access/install_prompt.dart';
import 'package:horelia_negocios/app/access/panel_watch.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/app/observability/analytics_identity_binder.dart';
import 'package:horelia_negocios/app/observability/panel_events.dart';
import 'package:horelia_negocios/app/salon/salon_shell_view_model.dart';
import 'package:horelia_negocios/app/session/account_view_model.dart';
import 'package:horelia_negocios/app/session/cross_tab_sign_out.dart';
import 'package:horelia_negocios/app/session/ended_session_notice.dart';
import 'package:horelia_negocios/app/session/other_tab_storage.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/app/web/install.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/features/access/access_di.dart';
import 'package:horelia_negocios/features/agenda/agenda_di.dart';
import 'package:horelia_negocios/features/booking_rules/booking_rules_di.dart';
import 'package:horelia_negocios/features/clients/clients_di.dart';
import 'package:horelia_negocios/features/identity/identity_di.dart';
import 'package:horelia_negocios/features/onboarding/domain/entities/onboarding.dart';
import 'package:horelia_negocios/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:horelia_negocios/features/onboarding/onboarding_di.dart';
import 'package:horelia_negocios/features/registration/registration_di.dart';
import 'package:horelia_negocios/features/reviews/reviews_di.dart';
import 'package:horelia_negocios/features/salon_booking/salon_booking_di.dart';
import 'package:horelia_negocios/features/salon_changes/salon_changes_di.dart';
import 'package:horelia_negocios/features/schedule/schedule_di.dart';
import 'package:horelia_negocios/features/security/security_di.dart';
import 'package:horelia_negocios/features/services/services_di.dart';
import 'package:horelia_negocios/features/summary/domain/repositories/summary_repository.dart';
import 'package:horelia_negocios/features/summary/summary_di.dart';
import 'package:horelia_negocios/features/summary/ui/view_models/trial_feed.dart';
import 'package:horelia_negocios/features/team/team_di.dart';
import 'package:horelia_negocios/features/team_access/team_access_di.dart';
import 'package:horelia_negocios/features/web_notifications/domain/repositories/web_push_repository.dart';
import 'package:horelia_negocios/features/web_notifications/web_notifications_di.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The app's service locator. Views read their ViewModel from it; everything
/// else receives its dependencies through the constructor.
final GetIt getIt = GetIt.instance;

/// Registers the account (real ones on Supabase in the app, fakes in tests).
typedef AccountRegistrar = void Function(GetIt getIt);

/// The account of spec 003 on Supabase (`horelia_auth`).
AccountRegistrar supabaseAccount({
  required SupabaseClient supabase,
  required DeviceEntryStore device,
}) => (getIt) {
  getIt
    ..registerSingleton<DeviceEntryStore>(device)
    ..registerLazySingleton<SupabaseAuthService>(
      () => SupabaseAuthService(supabase.auth),
    )
    ..registerLazySingleton<ProfileService>(() => ProfileService(supabase))
    ..registerLazySingleton<SupabaseAuthRepository>(
      // Every guarded call refused with account_deleted ends the session
      // here, from any screen (spec 003, FR-024).
      () => SupabaseAuthRepository(
        auth: getIt(),
        profiles: getIt(),
        device: getIt(),
      )..handleAccountRefusals(),
      dispose: (repository) => repository.dispose(),
    )
    ..registerLazySingleton<AuthRepository>(getIt.call<SupabaseAuthRepository>);
};

/// Registers what the app needs, feature by feature.
///
/// [supabase] reaches the database functions of spec 005 when
/// [NegociosConfig.realData] is on; otherwise the salons and the agenda come
/// from the demonstration.
void configureDependencies({
  required AppFlavor flavor,
  required AccountRegistrar registerAccount,
  required SharedPreferences preferences,
  NegociosConfig config = const NegociosConfig(),
  SupabaseClient? supabase,
  Analytics analytics = const DisabledAnalytics(),
  Clock clock = const SystemClock(),
  GetIt? container,
  PanelSessionStorage? panelStorage,
}) {
  final locator = (container ?? getIt)
    // Spec 010: where the session lives (the browser or the tab of the
    // salon computer, FR-028).
    ..registerSingleton<PanelSessionStorage>(
      panelStorage ?? PanelSessionStorage(tab: BrowserSessionStorage()),
    )
    ..registerSingleton<AppFlavor>(flavor)
    ..registerSingleton<NegociosConfig>(config)
    ..registerSingleton<Analytics>(analytics)
    ..registerSingleton<Clock>(clock);
  registerAccount(locator);
  locator
    ..registerSingleton<SessionListenable>(
      SessionListenable(locator<AuthRepository>()),
      dispose: (session) => session.dispose(),
    )
    // The sign-in tells once a session the server ended (spec 003, FR-024).
    ..registerSingleton<EndedSessionNotice>(
      EndedSessionNotice(locator<AuthRepository>()),
      dispose: (notice) => notice.dispose(),
    )
    // PostHog knows the account by its id only, and forgets it when the
    // session ends (spec 003, R19).
    ..registerSingleton<AnalyticsIdentityBinder>(
      AnalyticsIdentityBinder(
        auth: locator<AuthRepository>(),
        analytics: locator<Analytics>(),
      )..start(),
      dispose: (binder) => binder.dispose(),
    )
    // Signing out in another tab of the browser signs out this one too
    // (T136, finding 5). Off the web, no other tab ever speaks.
    ..registerSingleton<CrossTabSignOut>(
      CrossTabSignOut(
        auth: locator<AuthRepository>(),
        storageChanges: otherTabStorageChanges(),
        sessionStored: SecureSessionStorage().hasAccessToken,
      )..start(),
      dispose: (signOut) => signOut.dispose(),
    )
    ..registerFactory<AccountViewModel>(
      () => AccountViewModel(
        locator<AuthRepository>(),
        // This browser stops receiving before the account leaves (FR-046).
        beforeSignOut: () async {
          if (locator.isRegistered<WebPushRepository>()) {
            await locator<WebPushRepository>().beforeSignOut();
          }
        },
        currentName: locator.isRegistered<SupabaseAuthRepository>()
            ? () => locator<SupabaseAuthRepository>().profile?.name.value
            : null,
      ),
    );
  final data = config.realData ? supabase : null;
  registerAccessFeature(locator, supabase: data);
  registerAgendaFeature(locator, preferences: preferences, supabase: data);
  registerReviewsFeature(locator, supabase: data);
  // Spec 009: the shell of the group "Salão" and its features.
  registerSalonChangesFeature(locator, supabase: data);
  registerServicesFeature(locator, supabase: data);
  registerTeamFeature(
    locator,
    supabase: data,
    currentName: locator.isRegistered<SupabaseAuthRepository>()
        ? () => locator<SupabaseAuthRepository>().profile?.name.value
        : null,
  );
  // Spec 009, US3 and US4: the hours of the salon and time off.
  registerScheduleFeature(locator, supabase: data);
  // Spec 009, US5 and US6 (F79): rules, identity and photos.
  registerBookingRulesFeature(locator, supabase: data);
  registerIdentityFeature(locator, supabase: data);
  // Spec 008: booking for the client and the client records.
  registerClientsFeature(locator, supabase: data);
  registerSalonBookingFeature(locator, supabase: data);
  locator.registerFactoryParam<SalonShellViewModel, String, void>(
    (establishmentId, _) =>
        SalonShellViewModel(locator(), establishmentId: establishmentId),
  );
  // Spec 010: the gate of the routes of a salon (get_my_access), the
  // second step and the session of the panel.
  registerAccessGate(locator);
  registerSecurityFeature(locator, supabase: data);
  registerOnboardingFeature(locator, supabase: data);
  registerRegistrationFeature(locator, supabase: data);
  registerTeamAccessFeature(locator, supabase: data);
  registerSummaryFeature(locator, supabase: data);
  registerWebNotificationsFeature(
    locator,
    supabase: data,
    analytics: locator<Analytics>(),
  );
}

/// The gate of spec 010: when the database says the session ended, it ends
/// here too and the sign-in says so once.
void registerAccessGate(GetIt locator) {
  final browser = locator.isRegistered<Browser>()
      ? locator<Browser>()
      : currentBrowser();
  final approvals = ApprovalSeenStore(browser);
  final gate = AccessGate(
    locator(),
    clock: locator(),
    approvalSeen: approvals.seen,
    onSessionEnded: () async {
      if (locator.isRegistered<EndedSessionNotice>()) {
        locator<EndedSessionNotice>().markEnded();
      }
      await locator<AuthRepository>().signOut();
    },
  );
  // Another person, another answer: nothing read before stays.
  locator<SessionListenable>().addListener(gate.forget);
  final drafts = DraftStore(browser);
  if (!locator.isRegistered<Browser>()) locator.registerSingleton(browser);
  locator
    ..registerSingleton<ApprovalSeenStore>(approvals)
    // The owner's trial for the banner (T085, FR-033).
    ..registerLazySingleton<TrialFeed>(() {
      final trials = TrialFeed(
        locator<SummaryRepository>(),
        browser: browser,
        clock: locator<Clock>(),
      );
      locator<SessionListenable>().addListener(trials.forget);
      return trials;
    }, dispose: (feed) => feed.dispose())
    ..registerSingleton<AccessGate>(gate, dispose: (gate) => gate.dispose())
    ..registerSingleton<DraftStore>(drafts)
    // The build against the one published, and the connection (T067,
    // T069). They start with the app ([HoreliaNegociosApp]).
    ..registerSingleton<VersionWatch>(
      VersionWatch(
        build: locator<NegociosConfig>().build,
        browser: browser,
        keepDrafts: () => UnsavedChangesGuard.keepDrafts(drafts),
        onReload: () => unawaited(
          locator<Analytics>().track(PanelEvents.newVersionReloaded),
        ),
      ),
      dispose: (watch) => unawaited(watch.close()),
    )
    ..registerSingleton<ConnectivityWatch>(
      ConnectivityWatch(browser),
      dispose: (watch) => unawaited(watch.close()),
    )
    // The suggestion to install, once (T086, FR-039); the bridge listens
    // from here, before the browser offers it.
    ..registerSingleton<InstallPrompt>(
      InstallPrompt(
        bridge: locator.isRegistered<InstallBridge>()
            ? locator<InstallBridge>()
            : currentInstallBridge(),
        browser: browser,
        onInstalled: () =>
            unawaited(locator<Analytics>().track(PanelEvents.pwaInstalled)),
        mark: (establishmentId) async {
          await locator<OnboardingRepository>().skip(
            establishmentId,
            RecommendedItem.install,
          );
        },
      ),
      dispose: (prompt) => unawaited(prompt.close()),
    );
}
