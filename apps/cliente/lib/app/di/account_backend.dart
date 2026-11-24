import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:horelia_cliente/features/auth/data/repositories/supabase_profile_repository.dart';
import 'package:horelia_cliente/features/auth/data/services/device_entry_store.dart';
import 'package:horelia_cliente/features/auth/data/services/profile_service.dart';
import 'package:horelia_cliente/features/auth/data/services/supabase_auth_service.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/profile_repository.dart';
import 'package:horelia_cliente/features/profile/data/repositories/supabase_account_repository.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the repositories of the account: [AuthRepository],
/// [ProfileRepository] and [AccountRepository]. The app registers the real
/// ones on Supabase ([supabaseAccount]); tests register fakes.
typedef AccountRegistrar = void Function(GetIt getIt);

/// The account on Supabase, in every build (spec 003, Q1 and research R17):
/// the services, the device marks and the three repositories.
AccountRegistrar supabaseAccount({
  required SupabaseClient supabase,
  required DeviceEntryStore device,
}) => (getIt) {
  getIt
    ..registerSingleton<DeviceEntryStore>(device)
    ..registerLazySingleton<SupabaseAuthService>(
      () => SupabaseAuthService(supabase.auth),
    )
    ..registerLazySingleton<ProfileService>(() => ProfileService(supabase))
    ..registerLazySingleton<SupabaseAuthRepository>(
      () => SupabaseAuthRepository(
        auth: getIt(),
        profiles: getIt(),
        device: getIt(),
      ),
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
