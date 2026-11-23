import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/demo_place_repository.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_view_model.dart';

/// Registers the profile of a place: the demonstration repository until the
/// establishment spec brings the real one. It reads the session and the
/// favorites, registered before it.
void registerEstablishmentFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<PlaceRepository>(
      () => DemoPlaceRepository(
        getIt<DemoController>(),
        booked: () => getIt<DemoAppointmentsRepository>().booked,
      ),
    )
    // The place at `/places/<slug>`.
    ..registerFactoryParam<PlaceViewModel, String, void>(
      (slug, _) => PlaceViewModel(getIt(), getIt(), getIt(), slug: slug),
    )
    // The tabs, by the id of the place.
    ..registerFactoryParam<ServicesViewModel, String, void>(
      (placeId, _) => ServicesViewModel(getIt(), placeId: placeId),
    )
    ..registerFactoryParam<TeamViewModel, String, void>(
      (placeId, _) => TeamViewModel(getIt(), placeId: placeId),
    )
    ..registerFactoryParam<ReviewsViewModel, String, void>(
      (placeId, _) => ReviewsViewModel(getIt(), placeId: placeId),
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
