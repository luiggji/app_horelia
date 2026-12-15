import 'package:get_it/get_it.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/config/account_config.dart';
import 'package:horelia_cliente/app/config/maps_config.dart';
import 'package:horelia_cliente/app/config/turnstile_config.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/demo/demo_session_bridge.dart';
import 'package:horelia_cliente/app/di/account_backend.dart';
import 'package:horelia_cliente/app/features.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/app/observability/analytics_identity_binder.dart';
import 'package:horelia_cliente/app/shell/session_notice_view_model.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/auth/auth_di.dart';
import 'package:horelia_cliente/features/booking/booking_di.dart';
import 'package:horelia_cliente/features/discover/discover_di.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/establishment/establishment_di.dart';
import 'package:horelia_cliente/features/favorites/favorites_di.dart';
import 'package:horelia_cliente/features/home/home_di.dart';
import 'package:horelia_cliente/features/notifications/notifications_di.dart';
import 'package:horelia_cliente/features/permissions/permissions_di.dart';
import 'package:horelia_cliente/features/profile/profile_di.dart';
import 'package:horelia_cliente/features/push/push_di.dart';
import 'package:horelia_cliente/features/reviews/reviews_di.dart';
import 'package:horelia_cliente/features/salon_merge/salon_merge_di.dart';
import 'package:horelia_cliente/features/splash/splash_di.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The app's service locator. Views read their ViewModel from it; everything
/// else receives its dependencies through the constructor.
final GetIt getIt = GetIt.instance;

/// Registers what the app needs, feature by feature. Each feature has its own
/// `<feature>_di.dart`, added here when the feature is created.
///
/// [registerAccount] registers the repositories of the account: the real
/// ones on Supabase in the app (`supabaseAccount`), fakes in tests.
///
/// [catalog] is where the real catalog is read (spec 004). With
/// [AppFeatures.realData] on and a [catalog], the features of the catalog
/// register the real repositories; otherwise the demonstration.
///
/// [maps] says whether this build has the key of the real map; without it,
/// Descobrir with the real catalog shows only the list (Q11).
///
/// [turnstile] has the keys of the entry check (spec 010, ADR-0039); empty,
/// the code is asked for without it.
void configureDependencies({
  required AppFlavor flavor,
  required AccountRegistrar registerAccount,
  Analytics analytics = const DisabledAnalytics(),
  Clock clock = const SystemClock(),
  AccountConfig accountConfig = const AccountConfig(),
  AppFeatures features = const AppFeatures(),
  MapsConfig maps = const MapsConfig(),
  TurnstileConfig turnstile = const TurnstileConfig(),
  CatalogSource? catalog,
  SupabaseClient? supabase,
  GetIt? container,
}) {
  final locator = (container ?? getIt)
    ..registerSingleton<AppFlavor>(flavor)
    ..registerSingleton<Analytics>(analytics)
    ..registerSingleton<AccountConfig>(accountConfig)
    // "Now" for relative days (hoje, amanhã); tests fix it.
    ..registerSingleton<Clock>(clock)
    // Real data or the demonstration (spec 004, Q12); off by default, so
    // the tests stay on the demonstration.
    ..registerSingleton<AppFeatures>(features)
    // Whether the real map of Descobrir has its key here (US-030, Q11).
    ..registerSingleton<MapsConfig>(maps)
    // The entry check of the code request; off without its keys (spec 010,
    // ADR-0039).
    ..registerSingleton<TurnstileConfig>(turnstile)
    // Demonstration data of spec 002 until each epic brings the real data.
    ..registerSingleton<DemoController>(
      DemoController(clock: clock),
      dispose: (controller) => controller.dispose(),
    );
  if (catalog != null && features.realData) {
    registerCatalogSource(locator, catalog);
  }
  // The client of the real data (spec 005): the features read it only with
  // the real data on; tests leave it out and stay on the demonstration.
  if (supabase != null) locator.registerSingleton<SupabaseClient>(supabase);
  registerAccount(locator);
  // The demonstration data follows the real session (spec 003, R17), before
  // any screen listens to it. The fakes of the tests drive the
  // DemoController themselves, so there is nothing to copy.
  if (locator.isRegistered<SupabaseAuthRepository>()) {
    final account = locator<SupabaseAuthRepository>();
    locator.registerSingleton<DemoSessionBridge>(
      DemoSessionBridge(
        auth: account,
        demo: locator<DemoController>(),
        profiles: account.watchProfile(),
      )..start(),
      dispose: (bridge) => bridge.dispose(),
    );
  }
  // PostHog knows the account by its id only, and forgets it when the
  // session ends (spec 003, R19).
  locator.registerSingleton<AnalyticsIdentityBinder>(
    AnalyticsIdentityBinder(
      auth: locator<AuthRepository>(),
      analytics: locator<Analytics>(),
    )..start(),
    dispose: (binder) => binder.dispose(),
  );
  locator.registerFactory<SessionNoticeViewModel>(
    () => SessionNoticeViewModel(locator<AuthRepository>()),
  );
  registerAuthFeature(locator);
  registerFavoritesFeature(locator);
  registerNotificationsFeature(locator);
  registerProfileFeature(locator);
  registerHomeFeature(locator);
  registerAppointmentsFeature(locator);
  registerReviewsFeature(locator);
  registerDiscoverFeature(locator);
  registerEstablishmentFeature(locator);
  registerBookingFeature(locator);
  registerPermissionsFeature(locator);
  registerSplashFeature(locator);
  // Spec 006: the notifications of the phone.
  registerPushFeature(locator);
  // Spec 008: the request of a salon to join her history (CLI-47).
  registerSalonMergeFeature(locator);
}
