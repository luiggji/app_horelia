import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';

part 'salon_appointment_state.freezed.dart';

/// NGW-04, the detail of an appointment.
@freezed
sealed class SalonAppointmentState with _$SalonAppointmentState {
  const factory SalonAppointmentState.loading() = SalonAppointmentLoading;

  /// An appointment of another salon, or out of her reach.
  const factory SalonAppointmentState.notFound() = SalonAppointmentNotFound;

  const factory SalonAppointmentState.failure(AppFailure failure) =
      SalonAppointmentFailure;

  /// The detail. [closing] is the outcome being sent (the panel is locked
  /// meanwhile, rule 13); [closeFailure] is why the last one failed.
  const factory SalonAppointmentState.success({
    required SalonAppointment appointment,
    CloseOutcome? closing,
    AppFailure? closeFailure,
  }) = SalonAppointmentSuccess;
}
