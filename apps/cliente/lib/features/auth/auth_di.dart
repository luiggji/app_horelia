import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/config/turnstile_config.dart';
import 'package:horelia_cliente/features/auth/data/services/turnstile_page.dart';
import 'package:horelia_cliente/features/auth/data/services/turnstile_service.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/entry_check_host.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Registers the auth feature: a new ViewModel for each screen. The
/// repositories of the account come before it, from the account registrar
/// (`app/di/account_backend.dart`): the real ones on Supabase in every build
/// (spec 003, Q1).
///
/// The entry check of the code request (Turnstile, spec 010, ADR-0039) is
/// on only with the keys of [TurnstileConfig]; the web view of its page is
/// made the first time an entry screen asks for it. An [EntryCheck]
/// registered before (tests) is kept.
void registerAuthFeature(GetIt getIt) {
  if (!getIt.isRegistered<EntryCheck>()) _registerEntryCheck(getIt);
  getIt
    ..registerFactory<SignInViewModel>(
      () => SignInViewModel(getIt(), analytics: getIt(), check: getIt()),
    )
    ..registerFactoryParam<CodeViewModel, EmailAddress, void>(
      (email, _) => CodeViewModel(
        getIt(),
        email: email,
        analytics: getIt(),
        check: getIt(),
      ),
    )
    ..registerFactory<SignUpViewModel>(
      () => SignUpViewModel(getIt(), getIt(), analytics: getIt()),
    );
}

void _registerEntryCheck(GetIt getIt) {
  final page = getIt.isRegistered<TurnstileConfig>()
      ? getIt<TurnstileConfig>().page
      : null;
  if (page == null) {
    getIt.registerSingleton<EntryCheck>(const NoEntryCheck());
    return;
  }
  getIt
    ..registerLazySingleton<WebViewTurnstilePage>(WebViewTurnstilePage.new)
    ..registerLazySingleton<EntryCheck>(
      () => TurnstileService(page: page, view: getIt<WebViewTurnstilePage>()),
      dispose: (check) async {
        if (check is TurnstileService) await check.dispose();
      },
    )
    ..registerSingleton<EntryCheckFrameBuilder>(
      (_) =>
          WebViewWidget(controller: getIt<WebViewTurnstilePage>().controller),
    );
}
