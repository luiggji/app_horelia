import 'package:get_it/get_it.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/services/data/repositories/supabase_salon_services_repository.dart';
import 'package:horelia_negocios/features/services/data/services/demo_salon_services_service.dart';
import 'package:horelia_negocios/features/services/data/services/salon_services_service.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_negocios/features/services/domain/use_cases/save_service_with_staff.dart';
import 'package:horelia_negocios/features/services/ui/view_models/service_form_view_model.dart';
import 'package:horelia_negocios/features/services/ui/view_models/services_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// What the form needs: the salon and the service (null for a new one).
typedef ServiceFormArgs = ({String establishmentId, String? serviceId});

/// Registers the services of the salon (NGW-07, NGW-08). [supabase] is
/// null for the demonstration, which answers as the same functions.
void registerServicesFeature(GetIt getIt, {SupabaseClient? supabase}) {
  Analytics analytics() => getIt.isRegistered<Analytics>()
      ? getIt<Analytics>()
      : const DisabledAnalytics();
  getIt
    ..registerLazySingleton<SalonServicesService>(
      () => supabase == null
          ? DemoSalonServicesService()
          : SupabaseSalonServicesService(supabase),
    )
    ..registerLazySingleton<SalonServicesRepository>(
      () => SupabaseSalonServicesRepository(getIt()),
    )
    ..registerFactory<SaveServiceWithStaff>(() => SaveServiceWithStaff(getIt()))
    ..registerFactoryParam<ServicesViewModel, String, void>(
      (establishmentId, _) => ServicesViewModel(
        getIt(),
        establishmentId: establishmentId,
        analytics: analytics(),
      ),
    )
    ..registerFactoryParam<ServiceFormViewModel, ServiceFormArgs, void>(
      (args, _) => ServiceFormViewModel(
        getIt(),
        getIt(),
        establishmentId: args.establishmentId,
        serviceId: args.serviceId,
        analytics: analytics(),
      ),
    );
}
