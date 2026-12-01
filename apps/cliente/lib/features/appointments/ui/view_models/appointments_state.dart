import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_core/horelia_core.dart';

part 'appointments_state.freezed.dart';

/// The two lists of Agendamentos (CLI-40).
enum AppointmentsTab {
  /// "Próximos".
  upcoming,

  /// "Anteriores".
  past,
}

/// Every state carries the chosen [tab], so the switch on top never moves.
@freezed
sealed class AppointmentsState with _$AppointmentsState {
  /// Before the first load.
  const factory AppointmentsState.initial({
    @Default(AppointmentsTab.upcoming) AppointmentsTab tab,
  }) = AppointmentsInitial;

  /// Loading the list of [tab].
  const factory AppointmentsState.loading({required AppointmentsTab tab}) =
      AppointmentsLoading;

  /// The list of [tab].
  const factory AppointmentsState.success({
    required AppointmentsTab tab,
    @Default(UpcomingAppointments()) UpcomingAppointments upcoming,
    @Default(<Appointment>[]) List<Appointment> past,

    /// The appointment whose presence is being confirmed.
    String? confirmingId,

    /// The waitlist entry she is leaving; the list holds until it answers.
    String? leavingId,

    /// Why the last action on the list did not work.
    AppFailure? actionFailure,
  }) = AppointmentsSuccess;

  /// Nothing in the list of [tab] (CLI-45).
  const factory AppointmentsState.empty({required AppointmentsTab tab}) =
      AppointmentsEmpty;

  /// A guest: appointments need an account.
  const factory AppointmentsState.guest({required AppointmentsTab tab}) =
      AppointmentsGuest;

  /// The list of [tab] could not load.
  const factory AppointmentsState.failure({
    required AppointmentsTab tab,
    required AppFailure failure,
  }) = AppointmentsFailure;
}
