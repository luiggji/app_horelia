import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/establishment/establishment_di.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/catalog_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_view_model.dart';

/// Registers the favorites feature: the demonstration repository until the
/// favorites spec brings the real one (with the real places saved in
/// memory too when the real catalog is on), and the ViewModel of the tab.
/// It reads the session, registered before it.
void registerFavoritesFeature(GetIt getIt) {
  final real = usesRealCatalog(getIt);
  getIt
    ..registerLazySingleton<DemoFavoritesRepository>(
      () => DemoFavoritesRepository(getIt<DemoController>()),
      dispose: (repository) => unawaited(repository.dispose()),
    )
    // With the real catalog the tab shows the real places saved too (P3).
    ..registerLazySingleton<FavoritesRepository>(
      () => real
          ? CatalogFavoritesRepository(
              demo: getIt<DemoFavoritesRepository>(),
              catalog: getIt(),
              mapper: getIt(),
              savedIds: () =>
                  getIt<DemoController>().memory(DemoFavorites.new).placeIds,
            )
          : getIt<DemoFavoritesRepository>(),
    )
    ..registerFactory<FavoritesViewModel>(
      () => FavoritesViewModel(getIt(), getIt()),
    );
}
