import 'package:get_it/get_it.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/app/session/ended_session_notice.dart';
import 'package:horelia_negocios/features/access/data/repositories/establishments_repository_impl.dart';
import 'package:horelia_negocios/features/access/data/repositories/invitations_repository_impl.dart';
import 'package:horelia_negocios/features/access/data/services/demo_establishments_service.dart';
import 'package:horelia_negocios/features/access/data/services/demo_invitations_service.dart';
import 'package:horelia_negocios/features/access/data/services/establishments_service.dart';
import 'package:horelia_negocios/features/access/data/services/invitations_service.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/access/domain/repositories/invitations_repository.dart';
import 'package:horelia_negocios/features/access/ui/view_models/code_view_model.dart';
import 'package:horelia_negocios/features/access/ui/view_models/establishments_view_model.dart';
import 'package:horelia_negocios/features/access/ui/view_models/human_check_view_model.dart';
import 'package:horelia_negocios/features/access/ui/view_models/invitation_view_model.dart';
import 'package:horelia_negocios/features/access/ui/view_models/shared_device_notice.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the entry and the choice of the salon (NGW-01, NGW-02).
/// [supabase] is null for the demonstration of the salons.
void registerAccessFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<EstablishmentsService>(
      () => supabase == null
          ? DemoEstablishmentsService(clock: getIt<Clock>())
          : SupabaseEstablishmentsService(supabase),
    )
    ..registerLazySingleton<EstablishmentsRepository>(
      () => EstablishmentsRepositoryImpl(getIt()),
    )
    // Spec 010: the invitations opened by e-mail or by link (NGW-30).
    ..registerLazySingleton<InvitationsService>(
      () => supabase == null
          ? DemoInvitationsService(
              getIt<EstablishmentsService>() as DemoEstablishmentsService,
              clock: getIt<Clock>(),
            )
          : SupabaseInvitationsService(supabase),
    )
    ..registerLazySingleton<InvitationsRepository>(
      () => InvitationsRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<SharedDeviceNotice>(SharedDeviceNotice.new)
    ..registerFactory<SignInViewModel>(
      () => SignInViewModel(
        getIt<AuthRepository>(),
        analytics: getIt(),
        deviceNotice: getIt<SharedDeviceNotice>(),
        notice: getIt.isRegistered<EndedSessionNotice>()
            ? getIt<EndedSessionNotice>()
            : null,
        session: getIt.isRegistered<SessionRepository>()
            ? getIt<SessionRepository>()
            : null,
      ),
    )
    ..registerFactoryParam<CodeViewModel, EmailAddress, void>(
      (email, _) => CodeViewModel(
        getIt<AuthRepository>(),
        email: email,
        analytics: getIt(),
        afterSignIn: forgetCodeVerifier,
        // Spec 010 (FR-028): the session of the salon computer ends in 8
        // hours, counted by the database from here.
        session: getIt.isRegistered<SessionRepository>()
            ? getIt<SessionRepository>()
            : null,
        salons: getIt<EstablishmentsRepository>(),
        deviceNotice: getIt<SharedDeviceNotice>(),
      ),
    )
    ..registerFactoryParam<InvitationViewModel, String?, String?>(
      (invitationId, token) => InvitationViewModel(
        getIt(),
        invitationId: invitationId,
        token: token,
        salons: getIt<EstablishmentsRepository>(),
        analytics: getIt.isRegistered<Analytics>()
            ? getIt<Analytics>()
            : const DisabledAnalytics(),
      ),
    )
    ..registerFactory<HumanCheckViewModel>(
      () => HumanCheckViewModel(
        enabled: getIt<NegociosConfig>().turnstileSiteKey != null,
      ),
    )
    ..registerFactory<EstablishmentsViewModel>(
      () => EstablishmentsViewModel(getIt(), analytics: getIt()),
    );
}

/// The PKCE verifier gotrue keeps in `localStorage` when the code is asked
/// by e-mail. The panel enters with the six digits, never by the link, so
/// once in it is useless and leaves the browser (FR-028, B4).
Future<void> forgetCodeVerifier() async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.remove(codeVerifierKey);
}

/// Where gotrue keeps it (`${Constants.defaultStorageKey}-code-verifier`).
const String codeVerifierKey = 'supabase.auth.token-code-verifier';
