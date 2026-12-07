import 'package:get_it/get_it.dart';
import 'package:horelia_negocios/features/onboarding/data/services/onboarding_service.dart';
import 'package:horelia_negocios/features/registration/data/repositories/supabase_registration_repository.dart';
import 'package:horelia_negocios/features/registration/data/services/registration_service.dart';
import 'package:horelia_negocios/features/registration/domain/repositories/registration_repository.dart';
import 'package:horelia_negocios/features/registration/ui/view_models/registration_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/data/services/request_ids.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the registration data of the salon (spec 010, NGW-34).
/// [supabase] is null for the demonstration.
void registerRegistrationFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<RegistrationService>(
      () => supabase == null
          ? DemoRegistrationService(
              onSaved: () {
                final steps = getIt<OnboardingService>();
                if (steps is DemoOnboardingService) steps.fillRegistration();
              },
            )
          : SupabaseRegistrationService(supabase),
    )
    ..registerLazySingleton<RegistrationRepository>(
      () => SupabaseRegistrationRepository(getIt()),
    )
    ..registerFactoryParam<RegistrationViewModel, String, void>(
      (establishmentId, _) => RegistrationViewModel(
        getIt(),
        establishmentId: establishmentId,
        newRequestId: randomRequestId,
      ),
    );
}
