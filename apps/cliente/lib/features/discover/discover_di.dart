import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/config/maps_config.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/discover/data/repositories/demo_search_repository.dart';
import 'package:horelia_cliente/features/discover/data/repositories/supabase_search_repository.dart';
import 'package:horelia_cliente/features/discover/data/services/recent_searches_store.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/search_view_model.dart';
import 'package:horelia_cliente/features/establishment/establishment_di.dart';
import 'package:horelia_cliente/features/favorites/favorites_di.dart';

/// Registers Descobrir: with the real catalog (spec 004), only real places,
/// the recent searches on the phone, no free times (P2) and the real map
/// only with its key on this platform (US-030, Q11); without the real
/// catalog, the demonstration with the illustrated map. It reads the
/// session and the favorites, registered before it.
void registerDiscoverFeature(GetIt getIt) {
  final real = usesRealCatalog(getIt);
  // "Horário hoje" and "Quando" search by the free times of the agenda:
  // with the real catalog only once the agenda is real too (spec 005).
  final options = DiscoverOptions(
    freeTime: !real || usesRealAgenda(getIt),
    map: !real || _hasMapKey(getIt),
    realMap: real && _hasMapKey(getIt),
  );
  getIt
    ..registerLazySingleton<SearchRepository>(
      () => real
          ? SupabaseSearchRepository(
              catalog: getIt(),
              mapper: getIt(),
              recent: RecentSearchesStore(),
              location: getIt(),
              isSaved: localFavoriteChoice(getIt),
            )
          : DemoSearchRepository(getIt<DemoController>()),
    )
    ..registerFactory<DiscoverViewModel>(
      () => DiscoverViewModel(
        getIt(),
        getIt(),
        getIt(),
        options: options,
        hearts: favoriteHeartsOf(getIt),
      ),
    )
    ..registerFactory<SearchViewModel>(() => SearchViewModel(getIt()))
    ..registerFactoryParam<FiltersViewModel, String, SearchFilters>(
      (query, filters) => FiltersViewModel(
        getIt(),
        query: query,
        filters: filters,
        freeTime: options.freeTime,
      ),
    );
}

bool _hasMapKey(GetIt getIt) =>
    getIt.isRegistered<MapsConfig>() && getIt<MapsConfig>().available;
