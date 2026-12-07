import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/team/data/repositories/supabase_salon_team_repository.dart';
import 'package:horelia_negocios/features/team/data/services/demo_salon_team_service.dart';
import 'package:horelia_negocios/features/team/data/services/salon_team_service.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/deactivate_staff_member.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/erase_staff_member_data.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_view_model.dart';
import 'package:horelia_negocios/features/team/ui/view_models/team_view_model.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// What NGW-10 needs: the salon and the professional (null for a new one).
typedef StaffMemberArgs = ({String establishmentId, String? staffMemberId});

/// Sends to Sentry that a step failed, by its code and the kind of failure
/// only: never a path, a name nor a text (FR-049).
void reportToSentry(String code, AppFailure failure) => unawaited(
  Sentry.captureMessage(
    '$code: ${failureEventName(failure)}',
    level: SentryLevel.warning,
  ),
);

/// Registers the team of the salon (NGW-09, NGW-10); the work schedule is
/// of the feature `schedule` (`SalonScheduleRepository`). [supabase] is
/// null for the demonstration, which answers as the same functions.
/// [currentName] reads the name of the account signed in, for "Eu também
/// atendo".
void registerTeamFeature(
  GetIt getIt, {
  SupabaseClient? supabase,
  String? Function()? currentName,
}) {
  getIt
    ..registerLazySingleton<SalonTeamService>(
      () => supabase == null
          ? DemoSalonTeamService()
          : SupabaseSalonTeamService(supabase),
    )
    ..registerLazySingleton<SalonTeamRepository>(
      () => SupabaseSalonTeamRepository(
        getIt(),
        mediaUrl: supabase?.storage.from(catalogMediaBucket).getPublicUrl,
      ),
    )
    ..registerFactory<DeactivateStaffMember>(
      () => DeactivateStaffMember(getIt(), getIt(), getIt()),
    )
    ..registerFactory<EraseStaffMemberData>(
      () => EraseStaffMemberData(getIt(), report: reportToSentry),
    )
    ..registerFactoryParam<TeamViewModel, String, void>(
      (establishmentId, _) => TeamViewModel(
        getIt(),
        getIt(),
        getIt(),
        establishmentId: establishmentId,
        currentName: currentName,
        analytics: getIt<Analytics>(),
      ),
    )
    ..registerFactoryParam<StaffMemberViewModel, StaffMemberArgs, void>(
      (args, _) => StaffMemberViewModel(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        establishmentId: args.establishmentId,
        staffMemberId: args.staffMemberId,
        analytics: getIt<Analytics>(),
      ),
    );
}
