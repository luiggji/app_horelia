import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/features.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/establishment/data/mappers/public_catalog_mapper.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/catalog_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/demo_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/supabase_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/establishment/data/services/supabase_private_media_access.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/private_media_access.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_view_model.dart';
import 'package:horelia_cliente/features/favorites/favorites_di.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
    // The reviews come from the reviews feature (spec 007), registered
    // before; their photos open with the key and the session.
    ..registerLazySingleton<PrivateMediaAccess>(
      () => getIt.isRegistered<SupabaseClient>()
          ? SupabasePrivateMediaAccess.client(
              getIt<SupabaseClient>(),
              publishableKey: const String.fromEnvironment(
                SupabaseConfig.publishableKeyKey,
              ),
            )
          : PrivateMediaAccess.none,
    )
    ..registerFactoryParam<ReviewsViewModel, String, void>(
      (placeId, _) => ReviewsViewModel(
        getIt<ReviewsRepository>(),
        placeId: placeId,
        media: getIt<PrivateMediaAccess>(),
      ),
    )
    // One service, with how it is in the booking when it is there.
    ..registerFactoryParam<ServiceDetailViewModel, String, ServiceChoice?>(
      (serviceId, chosen) =>
          ServiceDetailViewModel(getIt(), serviceId: serviceId, chosen: chosen),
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
