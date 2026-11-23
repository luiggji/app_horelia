import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/home/data/repositories/demo_home_repository.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_view_model.dart';

/// Registers Início. It reads the session, the favorites, the unread
/// notifications and the appointments, registered with their features.
void registerHomeFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<HomeRepository>(
      () => DemoHomeRepository(getIt<DemoController>()),
    )
    ..registerFactory<HomeViewModel>(
      () => HomeViewModel(getIt(), getIt(), getIt(), getIt(), getIt()),
    );
}
