import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/supabase_place_repository.dart';
import 'package:horelia_cliente/features/establishment/establishment_di.dart';
import 'package:horelia_cliente/features/favorites/data/mappers/favorites_mapper.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/routed_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/supabase_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/data/services/favorites_service.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Whether the favorites are kept in the account (spec 007): the real
/// catalog on and a Supabase client to call. Off, they are the
/// demonstration of spec 002, in memory.
bool usesRealFavorites(GetIt getIt) =>
    usesRealCatalog(getIt) && getIt.isRegistered<SupabaseClient>();

/// What the reads of the real catalog show on the hearts while a choice is
/// still on its way to the account (research R1): nothing to add without
/// the real favorites.
IsSavedPlace localFavoriteChoice(GetIt getIt) =>
    (placeId) => getIt.isRegistered<SupabaseFavoritesRepository>()
    ? getIt<SupabaseFavoritesRepository>().localChoice(placeId)
    : null;

/// Registers the favorites feature: with the real favorites, the places of
/// the real catalog in the account and the demonstration places in memory
/// (T090); without them, all demonstration. And the ViewModel of the tab.
/// It reads the session, registered before it, and the position, registered
/// after it (read only when the list loads).
void registerFavoritesFeature(GetIt getIt) {
  getIt.registerLazySingleton<DemoFavoritesRepository>(
    () => DemoFavoritesRepository(getIt<DemoController>()),
    dispose: (repository) => unawaited(repository.dispose()),
  );
  if (usesRealFavorites(getIt)) {
    getIt
      ..registerLazySingleton<SupabaseFavoritesRepository>(
        () => SupabaseFavoritesRepository(
          service: FavoritesService.supabase(getIt<SupabaseClient>()),
          mapper: FavoritesMapper(getIt()),
          location: getIt(),
        ),
        dispose: (repository) => unawaited(repository.dispose()),
      )
      ..registerLazySingleton<FavoritesRepository>(
        () => RoutedFavoritesRepository(
          real: getIt<SupabaseFavoritesRepository>(),
          demo: getIt<DemoFavoritesRepository>(),
        ),
      );
  } else {
    getIt.registerLazySingleton<FavoritesRepository>(
      () => getIt<DemoFavoritesRepository>(),
    );
  }
  getIt.registerFactory<FavoritesViewModel>(
    () => FavoritesViewModel(getIt(), getIt(), analytics: getIt()),
  );
}

/// The hearts of a screen, telling `favorite_set` to the analytics
/// (FR-042). Each screen has its own, with the place a guest wanted.
FavoriteHearts favoriteHeartsOf(GetIt getIt) =>
    FavoriteHearts(getIt(), getIt(), analytics: getIt());
