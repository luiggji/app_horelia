import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/features/splash/domain/use_cases/get_start_destination.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';

/// Registers the splash feature.
void registerSplashFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<GetStartDestination>(
      () => GetStartDestination(getIt(), getIt()),
    )
    ..registerFactory<SplashViewModel>(
      () => SplashViewModel(getStartDestination: getIt()),
    );
}
