import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/summary/data/repositories/supabase_summary_repository.dart';
import 'package:horelia_negocios/features/summary/data/services/summary_service.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';
import 'package:horelia_negocios/features/summary/domain/repositories/summary_repository.dart';
import 'package:horelia_negocios/features/summary/ui/view_models/summary_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// This month in [zone], from [clock].
SummaryMonth currentSummaryMonth(Clock clock, {EstablishmentTimeZone? zone}) {
  final today = SalonDate.of(
    clock.nowUtc(),
    zone ?? EstablishmentTimeZone.saoPaulo,
  );
  return SummaryMonth(today.year, today.month);
}

/// Registers the summary of the owner (spec 010, NGW-36). [supabase] is
/// null for the demonstration.
void registerSummaryFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<SummaryService>(
      () => supabase == null
          ? DemoSummaryService(clock: getIt<Clock>())
          : SupabaseSummaryService(supabase),
    )
    ..registerLazySingleton<SummaryRepository>(
      () => SupabaseSummaryRepository(getIt()),
    )
    ..registerFactoryParam<SummaryViewModel, String, void>(
      (establishmentId, _) => SummaryViewModel(
        getIt(),
        establishmentId: establishmentId,
        currentMonth: currentSummaryMonth(getIt<Clock>()),
      ),
    );
}
