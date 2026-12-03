import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/salon_merge/data/repositories/demo_merge_request_repository.dart';
import 'package:horelia_cliente/features/salon_merge/data/repositories/supabase_merge_request_repository.dart';
import 'package:horelia_cliente/features/salon_merge/data/services/merge_request_service.dart';
import 'package:horelia_cliente/features/salon_merge/domain/repositories/merge_request_repository.dart';
import 'package:horelia_cliente/features/salon_merge/ui/view_models/merge_request_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the salon_merge feature (spec 008, CLI-47): the real
/// repository on the database or the demonstration one, by
/// `usesRealAgenda`, and a new ViewModel for each request opened.
void registerSalonMergeFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<MergeRequestRepository>(
      () => usesRealAgenda(getIt)
          ? SupabaseMergeRequestRepository(
              MergeRequestService.supabase(getIt<SupabaseClient>()),
            )
          : DemoMergeRequestRepository(getIt<DemoController>()),
    )
    ..registerFactoryParam<MergeRequestViewModel, String, void>(
      (requestId, _) => MergeRequestViewModel(
        getIt(),
        requestId,
        auth: getIt(),
        analytics: getIt(),
      ),
    );
}
