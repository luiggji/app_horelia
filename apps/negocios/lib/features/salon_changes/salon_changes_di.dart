import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/salon_changes/data/repositories/supabase_change_preview_repository.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/change_preview_service.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/demo_change_preview_service.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/change_preview_repository.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/change_preview_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the common preview "O que muda" (NGW-16). [supabase] is null
/// for the demonstration, which answers as the same function.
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
    );
}
