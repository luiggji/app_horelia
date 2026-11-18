import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/permissions/data/repositories/demo_permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';

/// Registers the permissions feature.
void registerPermissionsFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<PermissionsRepository>(
      () => DemoPermissionsRepository(getIt<DemoController>()),
    )
    ..registerFactoryParam<PermissionViewModel, PermissionKind, void>(
      (kind, _) => PermissionViewModel(getIt(), kind: kind),
    );
}
