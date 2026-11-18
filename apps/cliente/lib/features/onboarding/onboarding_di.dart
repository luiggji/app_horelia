import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/features/onboarding/ui/view_models/welcome_view_model.dart';

/// Registers the onboarding feature. It reads the session from the auth
/// feature, registered before it.
void registerOnboardingFeature(GetIt getIt) {
  getIt.registerFactory<WelcomeViewModel>(() => WelcomeViewModel(getIt()));
}
