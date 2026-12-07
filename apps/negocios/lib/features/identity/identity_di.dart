import 'package:get_it/get_it.dart';
import 'package:horelia_negocios/features/identity/data/mappers/identity_mapper.dart';
import 'package:horelia_negocios/features/identity/data/repositories/catalog_photo_files_repository.dart';
import 'package:horelia_negocios/features/identity/data/repositories/supabase_catalog_photos_repository.dart';
import 'package:horelia_negocios/features/identity/data/repositories/supabase_salon_identity_repository.dart';
import 'package:horelia_negocios/features/identity/data/services/catalog_photo_uploader.dart';
import 'package:horelia_negocios/features/identity/data/services/demo_salon_identity_service.dart';
import 'package:horelia_negocios/features/identity/data/services/photo_reducer.dart';
import 'package:horelia_negocios/features/identity/data/services/salon_identity_service.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/catalog_photos_repository.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/salon_identity_repository.dart';
import 'package:horelia_negocios/features/identity/domain/use_cases/upload_catalog_photo.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/identity_view_model.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photo_upload_view_model.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photos_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The demonstration keeps the files it is sent in memory.
class _MemoryStorage implements CatalogMediaStorage {
  final Set<String> files = {};

  @override
  Future<void> upload(String path, _) async => files.add(path);

  @override
  Future<void> remove(List<String> paths) async => files.removeAll(paths);
}

/// Registers the identity and the photos of the salon (NGW-14, NGW-15).
/// [supabase] is null for the demonstration, which answers as the same
/// functions and keeps the files in memory.
void registerIdentityFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<SalonIdentityService>(
      () => supabase == null
          ? DemoSalonIdentityService()
          : SupabaseSalonIdentityService(supabase),
    )
    ..registerLazySingleton<IdentityMapper>(
      () => IdentityMapper(
        supabase == null
            ? (_) => null
            : supabase.storage.from(catalogMediaBucket).getPublicUrl,
      ),
    )
    ..registerLazySingleton<SalonIdentityRepository>(
      () => SupabaseSalonIdentityRepository(getIt(), getIt()),
    )
    ..registerLazySingleton<CatalogPhotosRepository>(
      () => SupabaseCatalogPhotosRepository(getIt(), getIt()),
    )
    ..registerLazySingleton<CatalogPhotoUploader>(
      () => CatalogPhotoUploader(
        choose: chooseWithImagePicker,
        reduce: reducePhoto,
        storage: supabase == null
            ? _MemoryStorage()
            : SupabaseCatalogMediaStorage(supabase),
      ),
    )
    ..registerLazySingleton<CatalogPhotoFiles>(
      () => CatalogPhotoFilesRepository(getIt()),
    )
    ..registerFactory<UploadCatalogPhoto>(
      () => UploadCatalogPhoto(getIt(), getIt()),
    )
    ..registerFactoryParam<IdentityViewModel, String, void>(
      (establishmentId, _) =>
          IdentityViewModel(getIt(), getIt(), establishmentId: establishmentId),
    )
    ..registerFactoryParam<PhotosViewModel, PhotosArgs, void>(
      (args, _) => PhotosViewModel(
        getIt(),
        getIt(),
        establishmentId: args.establishmentId,
        section: args.section,
        staffMemberId: args.staffMemberId,
        serviceId: args.serviceId,
      ),
    )
    ..registerFactoryParam<PhotoUploadViewModel, PhotoUploadArgs, void>(
      (args, _) => PhotoUploadViewModel(
        getIt(),
        getIt(),
        getIt(),
        establishmentId: args.establishmentId,
        target: args.target,
      ),
    );
}
