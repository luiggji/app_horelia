import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/app/app.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/app/observability/observability_config.dart';
import 'package:horelia_negocios/app/observability/sentry_setup.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts Horélia Negócios for a [flavor]: error reporting first, so a
/// failure while starting is caught, then the device marks, Supabase (a
/// missing or unsafe config stops here, ADR-0019), analytics, the
/// dependencies, the session kept in the browser, and the first screen.
///
/// Sentry and PostHog stay off without their keys (ADR-0023). PostHog also
/// stays off on the web, which is all of the beta (ADR-0013): it needs its
/// script in `web/index.html` and the CSP of ADR-0031 to allow it.
///
/// A published flavor built on the demonstration stops before anything else
/// ([NegociosConfig.ensureFitFor]).
Future<void> bootstrap(AppFlavor flavor) async {
  final config = NegociosConfig.fromEnvironment()..ensureFitFor(flavor);
  final observability = ObservabilityConfig.fromEnvironment();
  if (kDebugMode) {
    // Shows in the terminal whether the keys of config/<flavor>.json were read.
    final sentry = observability.sentryEnabled ? 'on' : 'off';
    final posthog = !observability.posthogEnabled
        ? 'off'
        : (kIsWeb ? 'off on web' : 'on');
    final test = observability.sendSentryTestEvent ? ', test event' : '';
    debugPrint(
      'Horélia Negócios ${flavor.name}: Sentry $sentry, '
      'PostHog $posthog$test',
    );
  }

  Future<void> start() async {
    WidgetsFlutterBinding.ensureInitialized();
    final preferences = await SharedPreferences.getInstance();
    final device = DeviceEntryStore(
      preferences: preferences,
      secure: SecureValueStore(),
    );
    await device.prepareFirstOpening();
    // Spec 010: the session in the browser, or in the tab on the salon
    // computer (FR-028); every call carries the build of the panel
    // (x-horelia-build, FR-040).
    final panelStorage = PanelSessionStorage();
    final supabase = await HoreliaSupabase.initialize(
      SupabaseConfig.fromEnvironment(),
      sessionStorage: panelStorage,
      build: config.build,
    );
    final analytics = await startAnalytics(observability);
    configureDependencies(
      flavor: flavor,
      registerAccount: supabaseAccount(supabase: supabase, device: device),
      preferences: preferences,
      config: config,
      supabase: supabase,
      analytics: analytics,
      panelStorage: panelStorage,
    );
    await getIt<SessionListenable>().start();
    runApp(HoreliaNegociosApp(flavor: flavor));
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
