import 'package:horelia_cliente/app/bootstrap.dart';
import 'package:horelia_cliente/app/flavor.dart';

/// `flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=config/prod.json`
Future<void> main() => bootstrap(AppFlavor.prod);
