import 'package:flutter/widgets.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_data/horelia_data.dart';

/// Starts the app for a [flavor]: reads the build config, connects to
/// Supabase, registers the dependencies and shows the first screen.
///
/// A missing or unsafe config stops the app here, with the reason in the
/// error (ADR-0019).
Future<void> bootstrap(AppFlavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  await HoreliaSupabase.initialize(SupabaseConfig.fromEnvironment());
  configureDependencies(flavor: flavor);
  runApp(HoreliaClienteApp(flavor: flavor));
}
