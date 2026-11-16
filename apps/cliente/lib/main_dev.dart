import 'package:horelia_cliente/app/bootstrap.dart';
import 'package:horelia_cliente/app/flavor.dart';

/// `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json`
Future<void> main() => bootstrap(AppFlavor.dev);
