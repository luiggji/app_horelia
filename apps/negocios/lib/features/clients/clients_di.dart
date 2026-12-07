import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/data/repositories/supabase_clients_repository.dart';
import 'package:horelia_negocios/features/clients/data/services/clients_service.dart';
import 'package:horelia_negocios/features/clients/data/services/demo_clients_service.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/create_or_find_client.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/save_client_note.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the client records of the salon (spec 008, NGW-24 and 25).
/// [supabase] is null for the demonstration, which answers as the same
/// functions.
void registerClientsFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<ClientsService>(
      () => supabase == null
          ? DemoClientsService(clock: getIt<Clock>())
          : SupabaseClientsService(supabase),
    )
    ..registerLazySingleton<ClientsRepository>(
      () => SupabaseClientsRepository(getIt()),
    )
    ..registerFactory<CreateOrFindClient>(() => CreateOrFindClient(getIt()))
    ..registerFactory<SaveClientNote>(() => SaveClientNote(getIt()));
}
