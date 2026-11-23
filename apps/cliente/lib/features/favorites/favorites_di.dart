import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_view_model.dart';

/// Registers the favorites feature: the demonstration repository until the
/// favorites spec brings the real one, and the ViewModel of the tab. It
/// reads the session, registered before it.
void registerFavoritesFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<FavoritesRepository>(
      () => DemoFavoritesRepository(getIt<DemoController>()),
      dispose: (repository) {
        if (repository is DemoFavoritesRepository) {
          unawaited(repository.dispose());
        }
      },
    )
    ..registerFactory<FavoritesViewModel>(
      () => FavoritesViewModel(getIt(), getIt()),
    );
}
