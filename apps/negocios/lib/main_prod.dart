import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';

/// `flutter build web -t lib/main_prod.dart --dart-define-from-file=config/prod.json`
Future<void> main() => bootstrap(AppFlavor.prod);
