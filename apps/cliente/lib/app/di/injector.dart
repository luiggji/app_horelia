import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/auth/auth_di.dart';
import 'package:horelia_cliente/features/booking/booking_di.dart';
import 'package:horelia_cliente/features/discover/discover_di.dart';
import 'package:horelia_cliente/features/establishment/establishment_di.dart';
import 'package:horelia_cliente/features/favorites/favorites_di.dart';
import 'package:horelia_cliente/features/home/home_di.dart';
import 'package:horelia_cliente/features/notifications/notifications_di.dart';
import 'package:horelia_cliente/features/onboarding/onboarding_di.dart';
import 'package:horelia_cliente/features/permissions/permissions_di.dart';
import 'package:horelia_cliente/features/profile/profile_di.dart';
import 'package:horelia_cliente/features/splash/splash_di.dart';
import 'package:horelia_core/horelia_core.dart';

/// The app's service locator. Views read their ViewModel from it; everything
/// else receives its dependencies through the constructor.
final GetIt getIt = GetIt.instance;

/// Registers what the app needs, feature by feature. Each feature has its own
/// `<feature>_di.dart`, added here when the feature is created.
void configureDependencies({
  required AppFlavor flavor,
  Analytics analytics = const DisabledAnalytics(),
  Clock clock = const SystemClock(),
  GetIt? container,
}) {
  final locator = (container ?? getIt)
    ..registerSingleton<AppFlavor>(flavor)
    ..registerSingleton<Analytics>(analytics)
    // "Now" for relative days (hoje, amanhã); tests fix it.
    ..registerSingleton<Clock>(clock)
    // Demonstration data of spec 002 until each epic brings the real data.
    ..registerSingleton<DemoController>(
      DemoController(clock: clock),
      dispose: (controller) => controller.dispose(),
    );
  registerAuthFeature(locator);
  registerOnboardingFeature(locator);
  registerFavoritesFeature(locator);
  registerNotificationsFeature(locator);
  registerProfileFeature(locator);
  registerHomeFeature(locator);
  registerAppointmentsFeature(locator);
  registerDiscoverFeature(locator);
  registerEstablishmentFeature(locator);
  registerBookingFeature(locator);
  registerPermissionsFeature(locator);
  registerSplashFeature(locator);
}
