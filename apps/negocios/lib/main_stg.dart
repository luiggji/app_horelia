import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';

/// `flutter build web -t lib/main_stg.dart --dart-define-from-file=config/stg.json`
Future<void> main() => bootstrap(AppFlavor.stg);
