import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/features/splash/domain/usecases/get_start_destination.dart';
import 'package:horelia_cliente/features/splash/presentation/cubit/splash_cubit.dart';

/// Registers the splash feature.
void registerSplashFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<GetStartDestination>(GetStartDestination.new)
    ..registerFactory<SplashCubit>(
      () => SplashCubit(getStartDestination: getIt()),
    );
}
