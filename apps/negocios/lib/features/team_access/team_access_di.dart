import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/team_access/data/repositories/supabase_team_access_repository.dart';
import 'package:horelia_negocios/features/team_access/data/services/demo_team_access_service.dart';
import 'package:horelia_negocios/features/team_access/data/services/team_access_service.dart';
import 'package:horelia_negocios/features/team_access/domain/repositories/team_access_repository.dart';
import 'package:horelia_negocios/features/team_access/domain/use_cases/invite_new_professional.dart';
import 'package:horelia_negocios/features/team_access/ui/view_models/leave_salon_view_model.dart';
import 'package:horelia_negocios/features/team_access/ui/view_models/team_access_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the team access of the salon (spec 010, NGW-35 and the block
/// in the record of spec 009). [supabase] is null for the demonstration.
void registerTeamAccessFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<TeamAccessService>(
      () => supabase == null
          ? DemoTeamAccessService(clock: getIt<Clock>())
          : SupabaseTeamAccessService(supabase),
    )
    ..registerLazySingleton<TeamAccessRepository>(
      () => SupabaseTeamAccessRepository(getIt()),
    )
    ..registerFactory<InviteNewProfessional>(
      () => InviteNewProfessional(getIt(), getIt()),
    )
    ..registerFactoryParam<LeaveSalonViewModel, String, void>(
      (establishmentId, _) =>
          LeaveSalonViewModel(getIt(), establishmentId: establishmentId),
    )
    ..registerFactoryParam<TeamAccessViewModel, String, void>(
      (establishmentId, _) => TeamAccessViewModel(
        getIt(),
        getIt(),
        establishmentId: establishmentId,
      ),
    );
}
