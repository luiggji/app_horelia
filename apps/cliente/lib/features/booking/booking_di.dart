import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/demo_availability_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/demo_booking_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/supabase_availability_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/supabase_booking_repository.dart';
import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_view_model.dart';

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

/// Registers booking: the real repositories on the agenda of the database or
/// the demonstration ones, by [usesRealAgenda], and a new ViewModel for each
/// screen. It reads the place, the appointments, the notifications and the
/// clock, registered before it (and the [AgendaService] of the
/// appointments, with the real agenda).
void registerBookingFeature(GetIt getIt) {
  if (usesRealAgenda(getIt)) {
    getIt
      ..registerLazySingleton<AvailabilityRepository>(
        () => SupabaseAvailabilityRepository(getIt<AgendaService>()),
      )
      ..registerLazySingleton<BookingRepository>(
        () => SupabaseBookingRepository(getIt<AgendaService>()),
      );
  } else {
    _registerDemo(getIt);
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
        // The channels are asked only of the real agenda: the
        // demonstration keeps the words of spec 002.
        notifications: usesRealAgenda(getIt) ? getIt() : null,
      ),
    );
}

/// The demonstration of spec 002: the free times and the booking in the
/// same memory as Agendamentos.
void _registerDemo(GetIt getIt) {
  getIt
    ..registerLazySingleton<AvailabilityRepository>(
      () => DemoAvailabilityRepository(
        getIt<DemoController>(),
        getIt<DemoAppointmentsRepository>(),
      ),
    )
    ..registerLazySingleton<BookingRepository>(
      () => DemoBookingRepository(
        getIt<DemoController>(),
        getIt<DemoAppointmentsRepository>(),
        getIt(),
      ),
    );
}
