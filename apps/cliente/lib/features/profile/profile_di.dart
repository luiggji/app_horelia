import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/profile/data/repositories/demo_account_repository.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_view_model.dart';

/// Registers the profile feature: the demonstration account until the
/// account spec (EP-01) brings the real one, and a new ViewModel for each
/// screen. It reads the session and the notification preferences,
/// registered before it.
void registerProfileFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<AccountRepository>(
      () => DemoAccountRepository(getIt<DemoController>()),
    )
    ..registerFactory<ProfileViewModel>(
      () => ProfileViewModel(getIt(), getIt()),
    )
    ..registerFactory<AccountViewModel>(() => AccountViewModel(getIt()))
    ..registerFactory<PrivacyViewModel>(() => PrivacyViewModel(getIt()))
    ..registerFactory<DeleteAccountViewModel>(
      () => DeleteAccountViewModel(getIt()),
    )
    ..registerFactory<DeleteConfirmationViewModel>(
      () => DeleteConfirmationViewModel(getIt()),
    );
}
