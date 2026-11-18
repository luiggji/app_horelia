import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/auth/auth_di.dart';
import 'package:horelia_cliente/features/onboarding/onboarding_di.dart';
import 'package:horelia_cliente/features/permissions/permissions_di.dart';
import 'package:horelia_cliente/features/splash/splash_di.dart';

/// The app's service locator. Views read their ViewModel from it; everything
/// else receives its dependencies through the constructor.
final GetIt getIt = GetIt.instance;

/// Registers what the app needs, feature by feature. Each feature has its own
/// `<feature>_di.dart`, added here when the feature is created.
void configureDependencies({
  required AppFlavor flavor,
  Analytics analytics = const DisabledAnalytics(),
  GetIt? container,
}) {
  final locator = (container ?? getIt)
    ..registerSingleton<AppFlavor>(flavor)
    ..registerSingleton<Analytics>(analytics)
    // Demonstration data of spec 002 until each epic brings the real data.
    ..registerSingleton<DemoController>(
      DemoController(),
      dispose: (controller) => controller.dispose(),
    );
  registerAuthFeature(locator);
  registerOnboardingFeature(locator);
  registerPermissionsFeature(locator);
  registerSplashFeature(locator);
}
