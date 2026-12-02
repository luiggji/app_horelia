import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/features.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/supabase_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/system_calendar_repository.dart';
import 'package:horelia_cliente/features/appointments/data/services/device_calendar_service.dart';
import 'package:horelia_cliente/features/appointments/data/services/foreground_signals.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointment_changes.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/device_calendar_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_view_model.dart';
import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:horelia_cliente/features/booking/data/services/request_ids.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/get_active_channels.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Whether the agenda is the real one (spec 005): the switch of the real
/// data on (`AppFeatures`, Q12 of spec 004) and a Supabase client to call.
/// Off, booking, Agendamentos and the notifications are the demonstration
/// of spec 002.
bool usesRealAgenda(GetIt getIt) =>
    getIt<AppFeatures>().realData && getIt.isRegistered<SupabaseClient>();

/// Registers, once, what the features of the real agenda share: the
/// [AgendaService] and the live signals ([HoreliaRealtime]).
void registerAgendaBackend(GetIt getIt) {
  if (!getIt.isRegistered<AgendaService>()) {
    getIt.registerLazySingleton<AgendaService>(
      () => AgendaService.supabase(getIt<SupabaseClient>()),
    );
  }
  if (!getIt.isRegistered<HoreliaRealtime>()) {
    getIt.registerLazySingleton<HoreliaRealtime>(
      () => HoreliaRealtime.supabase(getIt<SupabaseClient>()),
    );
  }
}

/// Registers Agendamentos: the real repository on the agenda of the database
/// or the demonstration one, by [usesRealAgenda], and a new ViewModel for
/// each screen. With the real agenda it also registers the
/// [AgendaService] and the live signals ([HoreliaRealtime]) that booking
/// and the notifications use. It reads the session and the clock,
/// registered before it.
///
/// The screens that open from another one take the appointment that screen
/// already has as the second parameter, so they do not load it again.
void registerAppointmentsFeature(GetIt getIt) {
  // Under its own type too: the demonstration booking (flow D) adds what it
  // books to the same memory, and the demonstration places read it.
  getIt.registerLazySingleton<DemoAppointmentsRepository>(
    () => DemoAppointmentsRepository(getIt<DemoController>()),
    dispose: (repository) => repository.dispose(),
  );
  if (usesRealAgenda(getIt)) {
    registerAgendaBackend(getIt);
    getIt
      ..registerLazySingleton<SupabaseAppointmentsRepository>(
        () => SupabaseAppointmentsRepository(
          getIt<AgendaService>(),
          signals: getIt<HoreliaRealtime>().watch,
          resumes: appResumes,
          accountChanges: () => getIt<SupabaseClient>().auth.onAuthStateChange,
        ),
        dispose: (repository) => repository.dispose(),
      )
      ..registerLazySingleton<AppointmentsRepository>(
        () => getIt<SupabaseAppointmentsRepository>(),
      )
      // A review sent or deleted tells the same repository (spec 007).
      ..registerLazySingleton<AppointmentChanges>(
        () => getIt<SupabaseAppointmentsRepository>(),
      );
  } else {
    getIt.registerLazySingleton<AppointmentsRepository>(
      () => getIt<DemoAppointmentsRepository>(),
    );
  }
  getIt
    ..registerFactoryParam<AppointmentsViewModel, AppointmentsTab, void>(
      (tab, _) => AppointmentsViewModel(getIt(), getIt(), tab: tab),
    )
    // The calendar of the phone, in every build: it only opens the screen
    // of the system (FR-071, ADR-0032).
    ..registerLazySingleton<DeviceCalendarRepository>(
      () => SystemCalendarRepository(const Add2CalendarService()),
    )
    ..registerFactoryParam<AppointmentDetailViewModel, String, void>(
      (id, _) =>
          AppointmentDetailViewModel(getIt(), getIt(), id, calendar: getIt()),
    )
    ..registerFactoryParam<CancelViewModel, String, Appointment?>(
      (id, appointment) =>
          CancelViewModel(getIt(), getIt(), id, appointment: appointment),
    )
    ..registerFactoryParam<ReminderViewModel, String, Appointment?>(
      (id, appointment) => ReminderViewModel(
        getIt(),
        id,
        appointment: appointment,
        // The channels she really gets her notices by (spec 006, FR-037).
        activeChannels: getIt<GetActiveChannels>().call,
      ),
    )
    ..registerFactoryParam<RescheduleViewModel, String, void>(
      (id, _) => RescheduleViewModel(getIt(), getIt(), id),
    )
    // The second parameter says where she came from, for the measure.
    ..registerFactoryParam<ReviewViewModel, String, ReviewOrigin?>(
      (id, origin) => ReviewViewModel(
        getIt(),
        getIt(),
        id,
        newRequestId: randomRequestId,
        auth: getIt(),
        analytics: getIt(),
        origin: origin ?? ReviewOrigin.link,
      ),
    );
}
