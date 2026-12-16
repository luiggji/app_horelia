import 'package:get_it/get_it.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/app/access/draft_store.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/app/session/ended_session_notice.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/agenda_preferences_repository.dart';
import 'package:horelia_negocios/features/security/data/repositories/panel_session_repository.dart';
import 'package:horelia_negocios/features/security/data/repositories/supabase_second_factor_repository.dart';
import 'package:horelia_negocios/features/security/data/services/demo_second_step.dart';
import 'package:horelia_negocios/features/security/data/services/second_step_service.dart';
import 'package:horelia_negocios/features/security/domain/repositories/second_factor_repository.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';
import 'package:horelia_negocios/features/security/ui/view_models/account_security_view_model.dart';
import 'package:horelia_negocios/features/security/ui/view_models/enroll_view_model.dart';
import 'package:horelia_negocios/features/security/ui/view_models/verify_view_model.dart';
import 'package:horelia_negocios/features/web_notifications/domain/repositories/web_push_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the second step and the session of the panel (spec 010,
/// NGW-31 and NGW-39). [supabase] is null for the demonstration: the
/// authenticator app and the function answer in memory.
void registerSecurityFeature(GetIt getIt, {SupabaseClient? supabase}) {
  if (supabase == null) {
    final mfa = DemoMfaService(clock: getIt<Clock>());
    getIt
      ..registerSingleton<MfaService>(mfa)
      ..registerSingleton<SecondStepService>(
        DemoSecondStepService(mfa, clock: getIt<Clock>()),
      );
  } else {
    getIt
      ..registerLazySingleton<MfaService>(
        () => SupabaseMfaService(supabase.auth, functions: supabase.functions),
      )
      ..registerLazySingleton<SecondStepService>(
        () => SupabaseSecondStepService(supabase),
      );
  }
  getIt
    ..registerLazySingleton<SecondFactorRepository>(
      () => SupabaseSecondFactorRepository(mfa: getIt(), service: getIt()),
    )
    ..registerFactory<EnrollViewModel>(
      () => EnrollViewModel(
        getIt(),
        analytics: getIt.isRegistered<Analytics>()
            ? getIt<Analytics>()
            : const DisabledAnalytics(),
      ),
    )
    ..registerFactory<AccountSecurityViewModel>(
      () => AccountSecurityViewModel(getIt(), getIt()),
    )
    ..registerFactory<VerifyViewModel>(
      () => VerifyViewModel(
        getIt(),
        // The same end as the gate's: the notice, then out (FR-023).
        endSession: () async {
          if (getIt.isRegistered<EndedSessionNotice>()) {
            getIt<EndedSessionNotice>().markEnded();
          }
          await getIt<AuthRepository>().signOut();
        },
      ),
    )
    ..registerLazySingleton<SessionRepository>(
      () => PanelSessionRepository(
        auth: getIt<AuthRepository>(),
        // This browser stops receiving before the account leaves (FR-046).
        beforeSignOut: () async {
          if (getIt.isRegistered<WebPushRepository>()) {
            await getIt<WebPushRepository>().beforeSignOut();
          }
        },
        storage: getIt<PanelSessionStorage>(),
        drafts: getIt<DraftStore>(),
        browser: getIt.isRegistered<Browser>() ? getIt<Browser>() : null,
        forgetPreferences: getIt.isRegistered<AgendaPreferencesRepository>()
            ? () =>
                  getIt<AgendaPreferencesRepository>().setLegendOpen(open: true)
            : null,
      ),
    );
}
