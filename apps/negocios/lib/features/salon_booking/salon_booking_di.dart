import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/data/services/demo_salon_agenda_service.dart';
import 'package:horelia_negocios/features/agenda/data/services/salon_agenda_service.dart';
import 'package:horelia_negocios/features/clients/data/services/clients_service.dart';
import 'package:horelia_negocios/features/clients/data/services/demo_clients_service.dart';
import 'package:horelia_negocios/features/salon_booking/data/repositories/supabase_salon_booking_repository.dart';
import 'package:horelia_negocios/features/salon_booking/data/services/demo_salon_booking_service.dart';
import 'package:horelia_negocios/features/salon_booking/data/services/salon_booking_service.dart';
import 'package:horelia_negocios/features/salon_booking/domain/repositories/salon_booking_repository.dart';
import 'package:horelia_negocios/features/salon_booking/domain/use_cases/submit_salon_booking.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/client_picker_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_reschedule_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers "Marcar" for a client (spec 008, NGW-20 to NGW-23). [supabase]
/// is null for the demonstration, which books on the agenda of the
/// demonstration. Needs the agenda, the client records and the services.
void registerSalonBookingFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<SalonBookingService>(
      () => supabase == null
          ? DemoSalonBookingService(
              agenda: getIt<SalonAgendaService>() as DemoSalonAgendaService,
              clients: getIt<ClientsService>() as DemoClientsService,
              services: getIt(),
              clock: getIt<Clock>(),
            )
          : SupabaseSalonBookingService(supabase),
    )
    ..registerLazySingleton<SalonBookingRepository>(
      () => SupabaseSalonBookingRepository(
        service: getIt(),
        services: getIt(),
        establishments: getIt(),
      ),
    )
    ..registerFactory<SubmitSalonBooking>(() => SubmitSalonBooking(getIt()))
    ..registerFactoryParam<SalonBookingViewModel, String, void>(
      (establishmentId, _) => SalonBookingViewModel(
        getIt(),
        getIt(),
        getIt(),
        establishmentId: establishmentId,
        analytics: getIt(),
        clock: getIt<Clock>(),
      ),
    )
    ..registerFactoryParam<SalonRescheduleViewModel, String, String>(
      (establishmentId, appointmentId) => SalonRescheduleViewModel(
        getIt(),
        getIt(),
        establishmentId: establishmentId,
        appointmentId: appointmentId,
        analytics: getIt(),
        clock: getIt<Clock>(),
      ),
    )
    ..registerFactoryParam<ClientPickerViewModel, String, void>(
      (establishmentId, _) => ClientPickerViewModel(
        getIt(),
        getIt(),
        establishmentId: establishmentId,
      ),
    );
}
