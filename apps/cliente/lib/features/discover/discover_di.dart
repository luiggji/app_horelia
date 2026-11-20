import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/discover/data/repositories/demo_search_repository.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/search_view_model.dart';

/// Registers Descobrir. It reads the session and the favorites, registered
/// before it.
void registerDiscoverFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<SearchRepository>(
      () => DemoSearchRepository(getIt<DemoController>()),
    )
    ..registerFactory<DiscoverViewModel>(
      () => DiscoverViewModel(getIt(), getIt(), getIt()),
    )
    ..registerFactory<SearchViewModel>(() => SearchViewModel(getIt()))
    ..registerFactoryParam<FiltersViewModel, String, SearchFilters>(
      (query, filters) =>
          FiltersViewModel(getIt(), query: query, filters: filters),
    );
}
