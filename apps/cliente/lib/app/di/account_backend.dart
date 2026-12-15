import 'package:get_it/get_it.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/discover/data/services/recent_searches_store.dart';
import 'package:horelia_cliente/features/profile/data/repositories/supabase_account_repository.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The device marks of the client app. Besides the entry marks, the end of a
/// session here (signing out, deleting the account, a session the server
/// ended) erases the recent searches of Descobrir (spec 003, FR-030 and
/// research R16; spec 004, FR-043).
DeviceEntryStore clientDeviceStore({
  required SharedPreferences preferences,
  required SecureValueStore secure,
}) => DeviceEntryStore(
  preferences: preferences,
  secure: secure,
  personalDataKeys: const [RecentSearchesStore.key],
);

/// Registers the repositories of the account: [AuthRepository],
/// [ProfileRepository] and [AccountRepository]. The app registers the real
/// ones on Supabase ([supabaseAccount]); tests register fakes.
typedef AccountRegistrar = void Function(GetIt getIt);

/// The account on Supabase, in every build (spec 003, Q1 and research R17):
/// the services, the device marks and the three repositories. [google] is
/// the Google window; null in a build without its client, where "Continuar
/// com Google" says it is not available (contracts/auth-config.md).
AccountRegistrar supabaseAccount({
  required SupabaseClient supabase,
  required DeviceEntryStore device,
  ProviderSignIn? google,
}) => (getIt) {
  getIt
    ..registerSingleton<DeviceEntryStore>(device)
    ..registerLazySingleton<SupabaseAuthService>(
      () => SupabaseAuthService(supabase.auth),
    )
    ..registerLazySingleton<ProfileService>(() => ProfileService(supabase))
    ..registerLazySingleton<SupabaseAuthRepository>(
      // Every guarded call refused with account_deleted ends the session
      // here, from any screen (spec 003, FR-024).
      () => SupabaseAuthRepository(
        auth: getIt(),
        profiles: getIt(),
        device: getIt(),
        google: google,
      )..handleAccountRefusals(),
      dispose: (repository) => repository.dispose(),
    )
    ..registerLazySingleton<AuthRepository>(getIt.call<SupabaseAuthRepository>)
    ..registerLazySingleton<ProfileRepository>(
      () => SupabaseProfileRepository(
        auth: getIt(),
        session: getIt(),
        profiles: getIt(),
      ),
    )
    ..registerLazySingleton<AccountRepository>(
      () => SupabaseAccountRepository(
        auth: getIt(),
        session: getIt(),
        profiles: getIt(),
      ),
    );
};
