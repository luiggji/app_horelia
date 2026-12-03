import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/features.dart';
import 'package:horelia_cliente/app/widgets/external_links.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/establishment/data/mappers/public_catalog_mapper.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/catalog_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/demo_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/supabase_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_view_model.dart';
import 'package:horelia_cliente/features/favorites/favorites_di.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';

/// Registers the reads of the real catalog (spec 004): the service of the
/// eight public functions and the mapper of their answers, with the texts
/// of the pt-BR ARB. Only with the real data on (`AppFeatures`).
void registerCatalogSource(GetIt getIt, CatalogSource source) {
  getIt
    ..registerSingleton<PublicCatalogService>(PublicCatalogService(source.rpc))
    ..registerLazySingleton<PublicCatalogMapper>(
      () => PublicCatalogMapper(
        mediaUrl: source.mediaUrl,
        l10n: lookupAppLocalizations(const Locale('pt')),
      ),
    );
}

/// Whether the features of the catalog read the real one: the switch of
/// the build on (`HORELIA_REAL_DATA`) and the source registered.
bool usesRealCatalog(GetIt getIt) =>
    getIt<AppFeatures>().realData && getIt.isRegistered<PublicCatalogService>();

/// Registers the profile of a place: with the real catalog, the three
/// demonstration places stay in the demonstration and the rest is read
/// from the database (contracts/app.md); without it, all demonstration. It
/// reads the session and the favorites, registered before it.
void registerEstablishmentFeature(GetIt getIt) {
  PlaceRepository demo() => DemoPlaceRepository(
    getIt<DemoController>(),
    booked: () => getIt<DemoAppointmentsRepository>().booked,
  );
  getIt
    // The WhatsApp, Instagram and way there of a real place open outside
    // the app; the demonstration places keep the notice.
    ..registerLazySingleton<ExternalLinks>(
      () => ExternalLinks(
        realData: getIt<AppFeatures>().realData,
        demoSlugs: {for (final place in DemoPlaces.all) place.slug},
      ),
    )
    ..registerLazySingleton<PlaceRepository>(
      () => usesRealCatalog(getIt)
          ? CatalogPlaceRepository(
              demo: demo(),
              real: SupabasePlaceRepository(
                catalog: getIt(),
                mapper: getIt(),
                location: getIt(),
                isSaved: localFavoriteChoice(getIt),
              ),
              demoSlugs: {for (final place in DemoPlaces.all) place.slug},
            )
          : demo(),
    )
    // The place at `/places/<slug>`.
    ..registerFactoryParam<PlaceViewModel, String, void>(
      (slug, _) => PlaceViewModel(
        getIt(),
        getIt(),
        getIt(),
        slug: slug,
        hearts: favoriteHeartsOf(getIt),
      ),
    )
    // The tabs, by the id of the place.
    ..registerFactoryParam<ServicesViewModel, String, void>(
      (placeId, _) => ServicesViewModel(getIt(), placeId: placeId),
    )
    ..registerFactoryParam<TeamViewModel, String, void>(
      (placeId, _) => TeamViewModel(getIt(), placeId: placeId),
    )
    // The reviews and their photos come from the reviews feature (spec
    // 007), registered before.
    ..registerFactoryParam<ReviewsViewModel, String, void>(
      (placeId, _) =>
          ReviewsViewModel(getIt<ReviewsRepository>(), placeId: placeId),
    )
    // One service of the place of the address, with how it is in the
    // booking when it is there.
    ..registerFactoryParam<
      ServiceDetailViewModel,
      ServiceDetailKey,
      ServiceChoice?
    >(
      (key, chosen) => ServiceDetailViewModel(
        getIt(),
        serviceId: key.serviceId,
        slug: key.slug,
        chosen: chosen,
      ),
    )
    // A professional, by the slug of the place and her id.
    ..registerFactoryParam<ProfessionalViewModel, String, String>(
      (slug, professionalId) => ProfessionalViewModel(
        getIt(),
        slug: slug,
        professionalId: professionalId,
      ),
    );
}
