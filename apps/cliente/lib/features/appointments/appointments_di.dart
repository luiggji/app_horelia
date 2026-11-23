import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_view_model.dart';

/// Registers Agendamentos: the demonstration repository until the spec of
/// the agenda brings the real one, and a new ViewModel for each screen. It
/// reads the session and the clock, registered before it.
///
/// The screens that open from another one take the appointment that screen
/// already has as the second parameter, so they do not load it again.
void registerAppointmentsFeature(GetIt getIt) {
  getIt
    // Under its own type too: the demonstration booking (flow D) adds what
    // it books to the same memory.
    ..registerLazySingleton<DemoAppointmentsRepository>(
      () => DemoAppointmentsRepository(getIt<DemoController>()),
      dispose: (repository) => repository.dispose(),
    )
    ..registerLazySingleton<AppointmentsRepository>(
      () => getIt<DemoAppointmentsRepository>(),
    )
    ..registerFactoryParam<AppointmentsViewModel, AppointmentsTab, void>(
      (tab, _) => AppointmentsViewModel(getIt(), getIt(), tab: tab),
    )
    ..registerFactoryParam<AppointmentDetailViewModel, String, void>(
      (id, _) => AppointmentDetailViewModel(getIt(), getIt(), id),
    )
    ..registerFactoryParam<CancelViewModel, String, Appointment?>(
      (id, appointment) =>
          CancelViewModel(getIt(), getIt(), id, appointment: appointment),
    )
    ..registerFactoryParam<ReminderViewModel, String, Appointment?>(
      (id, appointment) =>
          ReminderViewModel(getIt(), id, appointment: appointment),
    )
    ..registerFactoryParam<RescheduleViewModel, String, void>(
      (id, _) => RescheduleViewModel(getIt(), getIt(), id),
    )
    ..registerFactoryParam<ReviewViewModel, String, Appointment?>(
      (id, appointment) =>
          ReviewViewModel(getIt(), id, appointment: appointment),
    );
}
