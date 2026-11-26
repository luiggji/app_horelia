import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';

/// `flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=config/dev.json`
Future<void> main() => bootstrap(AppFlavor.dev);
