import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/establishment/establishment_di.dart';
import 'package:horelia_cliente/features/permissions/data/repositories/demo_permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/data/repositories/device_location_repository.dart';
import 'package:horelia_cliente/features/permissions/data/repositories/device_permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/data/services/device_location_service.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/location_repository.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';

/// Registers the permissions feature.
void registerPermissionsFeature(GetIt getIt) {
  final real = usesRealCatalog(getIt);
  getIt
    // With the real catalog, the location is the phone's (ADR-0028); the
    // notifications stay in the demonstration.
    ..registerLazySingleton<PermissionsRepository>(
      () => real
          ? DevicePermissionsRepository(
              others: DemoPermissionsRepository(getIt<DemoController>()),
              location: getIt(),
              positions: getIt(),
            )
          : DemoPermissionsRepository(getIt<DemoController>()),
    )
    ..registerLazySingleton<DeviceLocationService>(DeviceLocationService.new)
    ..registerLazySingleton<DeviceLocationRepository>(
      () => DeviceLocationRepository(getIt(), clock: getIt()),
    )
    // Where the client is: unknown in the demonstration; with the real
    // catalog, from the phone, or the default city without it (Q10a).
    ..registerLazySingleton<LocationRepository>(
      () => real
          ? getIt<DeviceLocationRepository>()
          : const UnknownLocationRepository(),
    )
    ..registerFactoryParam<PermissionViewModel, PermissionKind, OfferMoment?>(
      (kind, moment) => PermissionViewModel(
        getIt(),
        kind: kind,
        moment: moment ?? OfferMoment.signUp,
        shouldOffer: getIt(),
        answer: getIt(),
        analytics: getIt(),
      ),
    );
}
