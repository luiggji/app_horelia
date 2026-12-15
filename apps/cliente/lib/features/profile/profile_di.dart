import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/sign_out_everywhere_view_model.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/sign_out_and_forget_device.dart';

/// Registers the profile feature: a new ViewModel for each screen. The
/// account, the session and the notification preferences are registered
/// before it.
void registerProfileFeature(GetIt getIt) {
  getIt
    ..registerFactory<ProfileViewModel>(
      () => ProfileViewModel(
        getIt(),
        getIt(),
        signOut: getIt<SignOutAndForgetDevice>().call,
        analytics: getIt(),
      ),
    )
    ..registerFactory<AccountViewModel>(() => AccountViewModel(getIt()))
    ..registerFactory<PrivacyViewModel>(
      () => PrivacyViewModel(getIt(), getIt()),
    )
    ..registerFactory<DeleteAccountViewModel>(
      () => DeleteAccountViewModel(getIt()),
    )
    ..registerFactory<DeleteConfirmationViewModel>(
      () =>
          DeleteConfirmationViewModel(getIt(), push: getIt(), offers: getIt()),
    )
    // "Sair de todos os lugares" (spec 010, FR-029), with the notifications
    // of this phone, as "Sair da conta".
    ..registerFactory<SignOutEverywhereViewModel>(
      () => SignOutEverywhereViewModel(
        getIt(),
        signOut: () => getIt<SignOutAndForgetDevice>().call(everywhere: true),
        analytics: getIt(),
      ),
    );
}
