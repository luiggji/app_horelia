import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/data/repositories/supabase_clients_repository.dart';
import 'package:horelia_negocios/features/clients/data/services/clients_service.dart';
import 'package:horelia_negocios/features/clients/data/services/demo_clients_service.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/create_or_find_client.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/load_clients_page.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/save_client_note.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/client_note_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/client_record_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/clients_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/edit_client_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/erase_client_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/merge_view_model.dart';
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
    ..registerFactory<SaveClientNote>(() => SaveClientNote(getIt()))
    ..registerFactory<LoadClientsPage>(
      () => LoadClientsPage(
        clients: getIt(),
        agenda: getIt(),
        clock: getIt<Clock>(),
      ),
    )
    ..registerFactoryParam<ClientsViewModel, String, void>(
      (establishmentId, _) =>
          ClientsViewModel(getIt(), establishmentId: establishmentId),
    )
    ..registerFactoryParam<ClientRecordViewModel, String, void>(
      (clientId, _) => ClientRecordViewModel(
        getIt(),
        clientId: clientId,
        analytics: getIt(),
      ),
    )
    ..registerFactoryParam<ClientNoteViewModel, String, ClientNote?>(
      (clientId, initial) => ClientNoteViewModel(
        getIt(),
        clientId: clientId,
        analytics: getIt(),
        initial: initial,
      ),
    )
    ..registerFactoryParam<EditClientViewModel, ClientContact, void>(
      (contact, _) => EditClientViewModel(
        getIt(),
        clientId: contact.id,
        name: contact.name ?? '',
        phoneE164: contact.whatsappE164,
      ),
    )
    ..registerFactory<MergeViewModel>(
      () => MergeViewModel(getIt(), analytics: getIt()),
    )
    ..registerFactoryParam<EraseClientViewModel, String, void>(
      (clientId, _) => EraseClientViewModel(getIt(), clientId: clientId),
    );
}
