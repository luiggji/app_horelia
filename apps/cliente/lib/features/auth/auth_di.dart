import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_view_model.dart';
import 'package:horelia_core/horelia_core.dart';

/// Registers the auth feature: a new ViewModel for each screen. The
/// repositories of the account come before it, from the account registrar
/// (`app/di/account_backend.dart`): the real ones on Supabase in every build
/// (spec 003, Q1).
void registerAuthFeature(GetIt getIt) {
  getIt
    ..registerFactory<SignInViewModel>(
      () => SignInViewModel(getIt(), analytics: getIt()),
    )
    ..registerFactoryParam<CodeViewModel, EmailAddress, void>(
      (email, _) => CodeViewModel(getIt(), email: email, analytics: getIt()),
    )
    ..registerFactory<SignUpViewModel>(
      () => SignUpViewModel(getIt(), getIt(), analytics: getIt()),
    );
}
