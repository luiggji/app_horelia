import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/access/data/services/demo_establishments_service.dart';
import 'package:horelia_negocios/features/access/data/services/establishments_service.dart';
import 'package:horelia_negocios/features/onboarding/data/repositories/supabase_onboarding_repository.dart';
import 'package:horelia_negocios/features/onboarding/data/repositories/supabase_terms_repository.dart';
import 'package:horelia_negocios/features/onboarding/data/services/onboarding_service.dart';
import 'package:horelia_negocios/features/onboarding/data/services/terms_service.dart';
import 'package:horelia_negocios/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:horelia_negocios/features/onboarding/domain/repositories/terms_repository.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/onboarding_view_model.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/terms_view_model.dart';
import 'package:horelia_negocios/features/registration/domain/repositories/registration_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the terms and the first steps of a salon (spec 010, NGW-32
/// and NGW-33). [supabase] is null for the demonstration.
void registerOnboardingFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<TermsService>(
      () => supabase == null
          ? DemoTermsService(
              onAccepted: () {
                final salons = getIt<EstablishmentsService>();
                if (salons is DemoEstablishmentsService) salons.acceptTerms();
              },
            )
          : SupabaseTermsService(supabase),
    )
    ..registerLazySingleton<TermsRepository>(
      () => SupabaseTermsRepository(getIt()),
    )
    // The first steps (NGW-33).
    ..registerLazySingleton<OnboardingService>(
      () => supabase == null
          ? DemoOnboardingService(clock: getIt<Clock>())
          : SupabaseOnboardingService(supabase),
    )
    ..registerLazySingleton<OnboardingRepository>(
      () => SupabaseOnboardingRepository(getIt()),
    )
    ..registerFactoryParam<OnboardingViewModel, String, void>(
      (establishmentId, _) => OnboardingViewModel(
        getIt(),
        establishmentId: establishmentId,
        registration: getIt.isRegistered<RegistrationRepository>()
            ? getIt<RegistrationRepository>()
            : null,
        analytics: getIt.isRegistered<Analytics>()
            ? getIt<Analytics>()
            : const DisabledAnalytics(),
      ),
    )
    ..registerFactoryParam<TermsViewModel, String, void>(
      (establishmentId, _) => TermsViewModel(
        getIt<AccessGate>(),
        getIt(),
        getIt(),
        establishmentId: establishmentId,
      ),
    );
}
