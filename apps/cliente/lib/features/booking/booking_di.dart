import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/demo_availability_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/demo_booking_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/routed_agenda_repositories.dart';
import 'package:horelia_cliente/features/booking/data/repositories/supabase_availability_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/supabase_booking_repository.dart';
import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_view_model.dart';
import 'package:horelia_cliente/features/establishment/establishment_di.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/get_active_channels.dart';

/// What a booking link carries: the place, the services and who she already
/// chose.
typedef BookingArgs = ({
  String slug,
  List<String> serviceCodes,
  String? professionalId,
  DateTime? dayUtc,
});

/// What a waitlist link carries.
typedef WaitlistArgs = ({
  String slug,
  List<String> serviceCodes,
  DateTime dayUtc,
  String? professionalId,
});

/// Registers booking and a new ViewModel for each screen. With the real
/// data, each draft goes to the agenda of its salon (spec 005): a salon of
/// the real catalog to the agenda of the database, and the demonstration
/// salons to the demonstration; a real salon never reaches the
/// demonstration agenda, and without the client of the database it is
/// refused as a salon that does not take bookings. Without the real data,
/// all demonstration, as in spec 002. It reads the place, the
/// appointments, the notifications and the clock, registered before it
/// (and the [AgendaService] of the appointments, with the real agenda).
void registerBookingFeature(GetIt getIt) {
  final realAgenda = usesRealAgenda(getIt);
  if (realAgenda || usesRealCatalog(getIt)) {
    getIt
      ..registerLazySingleton<AvailabilityRepository>(
        () => RoutedAvailabilityRepository(
          real: realAgenda
              ? SupabaseAvailabilityRepository(getIt<AgendaService>())
              : const ClosedAgendaRepository(),
          demo: _demoAvailability(getIt),
        ),
      )
      ..registerLazySingleton<BookingRepository>(
        () => RoutedBookingRepository(
          real: realAgenda
              ? SupabaseBookingRepository(getIt<AgendaService>())
              : const ClosedAgendaRepository(),
          demo: _demoBooking(getIt),
        ),
      );
  } else {
    getIt
      ..registerLazySingleton<AvailabilityRepository>(
        () => _demoAvailability(getIt),
      )
      ..registerLazySingleton<BookingRepository>(() => _demoBooking(getIt));
  }
  getIt
    ..registerFactoryParam<BookingViewModel, BookingArgs, void>(
      (args, _) => BookingViewModel(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        slug: args.slug,
        serviceCodes: args.serviceCodes,
        professionalId: args.professionalId,
        dayUtc: args.dayUtc,
      ),
    )
    ..registerFactoryParam<WaitlistViewModel, WaitlistArgs, void>(
      (args, _) => WaitlistViewModel(
        getIt(),
        getIt(),
        getIt(),
        slug: args.slug,
        serviceCodes: args.serviceCodes,
        dayUtc: args.dayUtc,
        professionalId: args.professionalId,
        // The channels she really gets her notices by (spec 006, FR-037).
        activeChannels: getIt<GetActiveChannels>().call,
      ),
    );
}

/// The free times of the demonstration of spec 002, in the same memory as
/// Agendamentos.
AvailabilityRepository _demoAvailability(GetIt getIt) =>
    DemoAvailabilityRepository(
      getIt<DemoController>(),
      getIt<DemoAppointmentsRepository>(),
    );

/// The booking of the demonstration of spec 002.
BookingRepository _demoBooking(GetIt getIt) => DemoBookingRepository(
  getIt<DemoController>(),
  getIt<DemoAppointmentsRepository>(),
  getIt(),
);
