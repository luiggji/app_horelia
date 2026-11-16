import 'package:horelia_cliente/app/bootstrap.dart';
import 'package:horelia_cliente/app/flavor.dart';

/// `flutter run --flavor stg -t lib/main_stg.dart --dart-define-from-file=config/stg.json`
Future<void> main() => bootstrap(AppFlavor.stg);
