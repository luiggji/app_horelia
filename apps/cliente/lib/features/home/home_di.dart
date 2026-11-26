import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/establishment/establishment_di.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_cliente/features/home/data/repositories/catalog_home_repository.dart';
import 'package:horelia_cliente/features/home/data/repositories/demo_home_repository.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_cliente/features/home/domain/use_cases/get_home_feed.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_view_model.dart';

/// Registers Início. It reads the session, the favorites, the unread
/// notifications and the appointments, registered with their features.
void registerHomeFeature(GetIt getIt) {
  final real = usesRealCatalog(getIt);
  getIt
    // With the real catalog, the niches and "Perto de você" are real; the
    // rest stays in the demonstration (spec 004, contracts/app.md).
    ..registerLazySingleton<HomeRepository>(
      () => real
          ? CatalogHomeRepository(
              demo: DemoHomeRepository(getIt<DemoController>()),
              catalog: getIt(),
              mapper: getIt(),
              location: getIt(),
              isSaved: (placeId) =>
                  isDemoSaved(getIt<DemoController>(), placeId),
            )
          : DemoHomeRepository(getIt<DemoController>()),
    )
    ..registerFactory<HomeViewModel>(
      () => HomeViewModel(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        // With the real agenda the next appointment and "Agendar de novo"
        // are hers (spec 005); otherwise the demonstration of the feed.
        feed: GetHomeFeed(
          getIt(),
          appointments: usesRealAgenda(getIt) ? getIt() : null,
        ),
      ),
    );
}
