import 'package:flutter/widgets.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/app/app.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts Horélia Negócios for a [flavor]: the device marks, Supabase (a
/// missing or unsafe config stops here, ADR-0019), the dependencies, the
/// session kept in the browser, and the first screen.
Future<void> bootstrap(AppFlavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final device = DeviceEntryStore(
    preferences: preferences,
    secure: SecureValueStore(),
  );
  await device.prepareFirstOpening();
  final supabase = await HoreliaSupabase.initialize(
    SupabaseConfig.fromEnvironment(),
  );
  configureDependencies(
    flavor: flavor,
    registerAccount: supabaseAccount(supabase: supabase, device: device),
    preferences: preferences,
    config: NegociosConfig.fromEnvironment(),
    supabase: supabase,
  );
  await getIt<SessionListenable>().start();
  runApp(HoreliaNegociosApp(flavor: flavor));
}
