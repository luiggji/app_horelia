import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/features/push/data/repositories/disabled_push_repository.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/get_active_channels.dart';

/// Registers the push feature (spec 006). Until the push service is wired
/// in the bootstrap (T044), every build has no push: the app runs as before
/// (FR-011).
void registerPushFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<PushRepository>(DisabledPushRepository.new)
    ..registerLazySingleton<GetActiveChannels>(
      () => GetActiveChannels(getIt(), getIt()),
    );
}
