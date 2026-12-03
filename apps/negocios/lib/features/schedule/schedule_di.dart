import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/schedule/data/repositories/supabase_salon_schedule_repository.dart';
import 'package:horelia_negocios/features/schedule/data/services/demo_salon_schedule_service.dart';
import 'package:horelia_negocios/features/schedule/data/services/salon_schedule_service.dart';
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/business_hours_view_model.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/time_off_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// What NGW-12 needs: the salon and the professional of the link
/// (`?staff=`).
typedef TimeOffArgs = ({String establishmentId, String? staff});

/// Registers the hours and time off of the salon (NGW-11, NGW-12; the
/// work schedule of NGW-10 uses the same repository). [supabase] is null
/// for the demonstration, which answers as the same functions.
void registerScheduleFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<SalonScheduleService>(
      () => supabase == null
          ? DemoSalonScheduleService(clock: getIt<Clock>())
          : SupabaseSalonScheduleService(supabase),
    )
    ..registerLazySingleton<SalonScheduleRepository>(
      () => SupabaseSalonScheduleRepository(getIt()),
    )
    ..registerFactoryParam<BusinessHoursViewModel, String, void>(
      (establishmentId, _) => BusinessHoursViewModel(
        getIt(),
        establishmentId: establishmentId,
        analytics: getIt<Analytics>(),
      ),
    )
    ..registerFactoryParam<TimeOffViewModel, TimeOffArgs, void>(
      (args, _) => TimeOffViewModel(
        getIt(),
        establishmentId: args.establishmentId,
        initialStaff: args.staff,
        analytics: getIt<Analytics>(),
      ),
    );
}
