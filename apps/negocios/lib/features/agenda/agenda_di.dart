import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/agenda/data/repositories/salon_agenda_repository_impl.dart';
import 'package:horelia_negocios/features/agenda/data/repositories/shared_preferences_agenda_preferences.dart';
import 'package:horelia_negocios/features/agenda/data/services/agenda_signals.dart';
import 'package:horelia_negocios/features/agenda/data/services/demo_salon_agenda_service.dart';
import 'package:horelia_negocios/features/agenda/data/services/salon_agenda_service.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/agenda_preferences_repository.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/block_time_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/cancel_by_salon_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/legend_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/release_block_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/salon_appointment_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the salon agenda (NGW-03, NGW-04). [supabase] is null for the
/// demonstration, which answers as the same functions and signals.
void registerAgendaFeature(
  GetIt getIt, {
  required SharedPreferences preferences,
  SupabaseClient? supabase,
}) {
  if (supabase == null) {
    final demo = DemoSalonAgendaService(clock: getIt<Clock>());
    getIt
      ..registerSingleton<SalonAgendaService>(demo)
      ..registerSingleton<AgendaSignals>(demo);
  } else {
    getIt
      ..registerLazySingleton<SalonAgendaService>(
        () => SupabaseSalonAgendaService(supabase),
      )
      ..registerLazySingleton<AgendaSignals>(
        () => RealtimeAgendaSignals(HoreliaRealtime.supabase(supabase)),
      );
  }
  getIt
    ..registerLazySingleton<SalonAgendaRepository>(
      () => SalonAgendaRepositoryImpl(service: getIt(), signals: getIt()),
    )
    ..registerLazySingleton<AgendaPreferencesRepository>(
      () => SharedPreferencesAgendaPreferences(preferences),
    )
    ..registerFactoryParam<AgendaViewModel, String, void>(
      (establishmentId, _) => AgendaViewModel(
        getIt(),
        establishmentId: establishmentId,
        clock: getIt<Clock>(),
        // Spec 010 (T067): the check of access every five minutes moved to
        // the top of the app (AccessWatch), for every screen of the salon.
        recheckEvery: null,
      ),
    )
    ..registerFactoryParam<SalonAppointmentViewModel, String, String>(
      (establishmentId, appointmentId) => SalonAppointmentViewModel(
        getIt(),
        establishmentId: establishmentId,
        appointmentId: appointmentId,
        analytics: getIt(),
      ),
    )
    ..registerFactory<LegendViewModel>(() => LegendViewModel(getIt()))
    ..registerFactoryParam<CancelBySalonViewModel, String, void>(
      (appointmentId, _) => CancelBySalonViewModel(
        getIt(),
        appointmentId: appointmentId,
        analytics: getIt(),
      ),
    )
    ..registerFactoryParam<BlockTimeViewModel, BlockTimeArgs, void>(
      (args, _) => BlockTimeViewModel(
        getIt(),
        establishmentId: args.establishmentId,
        zone: args.zone,
        initial: args.initial,
        analytics: getIt(),
      ),
    )
    ..registerFactoryParam<ReleaseBlockViewModel, String, void>(
      (blockId, _) =>
          ReleaseBlockViewModel(getIt(), blockId: blockId, analytics: getIt()),
    );
}
