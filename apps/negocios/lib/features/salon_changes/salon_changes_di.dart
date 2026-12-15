import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/agenda/data/services/demo_salon_agenda_service.dart';
import 'package:horelia_negocios/features/agenda/data/services/salon_agenda_service.dart';
import 'package:horelia_negocios/features/salon_changes/data/repositories/supabase_change_preview_repository.dart';
import 'package:horelia_negocios/features/salon_changes/data/repositories/supabase_to_decide_repository.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/change_preview_service.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/demo_change_preview_service.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/demo_to_decide_service.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/to_decide_service.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/change_preview_repository.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/to_decide_repository.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/change_preview_view_model.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/to_decide_count_view_model.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/to_decide_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the common preview "O que muda" (NGW-16) and "Para decidir"
/// (NGW-17, P1-B). [supabase] is null for the demonstration, which answers
/// as the same functions (after the agenda, whose demonstration it uses).
void registerSalonChangesFeature(GetIt getIt, {SupabaseClient? supabase}) {
  Analytics analytics() => getIt.isRegistered<Analytics>()
      ? getIt<Analytics>()
      : const DisabledAnalytics();
  getIt
    ..registerLazySingleton<ChangePreviewService>(
      () => supabase == null
          ? DemoChangePreviewService(clock: getIt<Clock>())
          : SupabaseChangePreviewService(supabase),
    )
    ..registerLazySingleton<ChangePreviewRepository>(
      () => SupabaseChangePreviewRepository(getIt()),
    )
    ..registerFactoryParam<ChangePreviewViewModel, ChangePreviewArgs, void>(
      (args, _) => ChangePreviewViewModel(
        getIt(),
        establishmentId: args.establishmentId,
        change: args.change,
        commit: args.commit,
        analytics: analytics(),
      ),
    )
    ..registerLazySingleton<ToDecideService>(
      () => supabase == null
          ? DemoToDecideService(
              getIt<SalonAgendaService>() as DemoSalonAgendaService,
            )
          : SupabaseToDecideService(supabase),
    )
    ..registerLazySingleton<ToDecideRepository>(
      () => SupabaseToDecideRepository(getIt()),
    )
    ..registerFactoryParam<ToDecideViewModel, String, void>(
      (establishmentId, _) => ToDecideViewModel(
        getIt(),
        getIt(),
        establishmentId: establishmentId,
        analytics: analytics(),
      ),
    )
    ..registerFactoryParam<ToDecideCountViewModel, String, void>(
      (establishmentId, _) =>
          ToDecideCountViewModel(getIt(), establishmentId: establishmentId),
    );
}
