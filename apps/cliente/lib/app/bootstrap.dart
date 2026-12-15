import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/config/account_config.dart';
import 'package:horelia_cliente/app/config/maps_config.dart';
import 'package:horelia_cliente/app/config/turnstile_config.dart';
import 'package:horelia_cliente/app/di/account_backend.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/features.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/app/observability/observability_config.dart';
import 'package:horelia_cliente/app/observability/sentry_setup.dart';
import 'package:horelia_cliente/features/auth/data/services/google_sign_in_service.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts the app for a [flavor]: error reporting first, so a failure while
/// starting is caught, then the system bars (edge to edge), the device marks
/// (a first opening after installing erases secure storage before Supabase
/// restores a session from it), Supabase, analytics, the dependencies and the
/// first screen.
///
/// A missing or unsafe Supabase config stops the app here, with the reason in
/// the error (ADR-0019). Sentry and PostHog stay off without their keys
/// (ADR-0023).
Future<void> bootstrap(AppFlavor flavor) async {
  final observability = ObservabilityConfig.fromEnvironment();
  if (kDebugMode) {
    // Shows in the terminal whether the keys of config/<flavor>.json were read.
    final sentry = observability.sentryEnabled ? 'on' : 'off';
    final posthog = !observability.posthogEnabled
        ? 'off'
        : (kIsWeb ? 'off on web' : 'on');
    final test = observability.sendSentryTestEvent ? ', test event' : '';
    debugPrint('Horélia ${flavor.name}: Sentry $sentry, PostHog $posthog$test');
  }

  Future<void> start() async {
    WidgetsFlutterBinding.ensureInitialized();
    // Behind the system bars, with no band of another color under the app.
    await HoreliaSystemUi.drawEdgeToEdge();
    final device = clientDeviceStore(
      preferences: await SharedPreferences.getInstance(),
      secure: SecureValueStore(),
    );
    await device.prepareFirstOpening();
    final supabase = await HoreliaSupabase.initialize(
      SupabaseConfig.fromEnvironment(),
    );
    final analytics = await startAnalytics(observability);
    final account = AccountConfig.fromEnvironment();
    configureDependencies(
      flavor: flavor,
      registerAccount: supabaseAccount(
        supabase: supabase,
        device: device,
        google: googleSignIn(account, platform: defaultTargetPlatform),
      ),
      analytics: analytics,
      accountConfig: account,
      features: AppFeatures.fromEnvironment(flavor),
      maps: MapsConfig.fromEnvironment(),
      turnstile: TurnstileConfig.fromEnvironment(),
      // The public reads of the catalog, always by POST (FR-046).
      catalog: CatalogSource(
        rpc: (function, params) =>
            supabase.rpc<Object?>(function, params: params),
        mediaUrl: supabase.storage.from('catalog-media').getPublicUrl,
      ),
      supabase: supabase,
    );
    runApp(HoreliaClienteApp(flavor: flavor));
    if (observability.sentryEnabled && observability.sendSentryTestEvent) {
      await Sentry.captureMessage(sentryTestMessage(flavor));
    }
  }

  if (!observability.sentryEnabled) {
    await start();
    return;
  }
  await SentryFlutter.init(
    (options) =>
        configureSentry(options, config: observability, flavor: flavor),
    appRunner: start,
  );
}
