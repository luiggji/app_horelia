import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/auth/data/repositories/demo_auth_repository.dart';
import 'package:horelia_cliente/features/auth/data/repositories/demo_profile_repository.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/profile_repository.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_view_model.dart';
import 'package:horelia_core/horelia_core.dart';

/// Registers the auth feature: the demonstration repositories until the spec
/// of EP-01 brings Supabase Auth, and a new ViewModel for each screen.
void registerAuthFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<AuthRepository>(
      () => DemoAuthRepository(getIt<DemoController>()),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => DemoProfileRepository(getIt<DemoController>()),
    )
    ..registerFactory<SignInViewModel>(() => SignInViewModel(getIt()))
    ..registerFactoryParam<CodeViewModel, EmailAddress, void>(
      (email, _) => CodeViewModel(getIt(), email: email),
    )
    ..registerFactory<SignUpViewModel>(() => SignUpViewModel(getIt()));
}
