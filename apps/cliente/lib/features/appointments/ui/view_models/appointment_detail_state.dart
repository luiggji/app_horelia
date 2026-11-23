import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_core/horelia_core.dart';

part 'appointment_detail_state.freezed.dart';

@freezed
sealed class AppointmentDetailState with _$AppointmentDetailState {
  /// Before the first load.
  const factory AppointmentDetailState.initial() = AppointmentDetailInitial;

  /// Loading the appointment.
  const factory AppointmentDetailState.loading() = AppointmentDetailLoading;

  /// The appointment (CLI-41).
  const factory AppointmentDetailState.success({
    required Appointment appointment,

    /// Telling the place she is coming.
    @Default(false) bool confirming,

    /// Why confirming her presence did not work.
    AppFailure? actionFailure,
  }) = AppointmentDetailSuccess;

  /// The appointment could not load, or is not hers.
  const factory AppointmentDetailState.failure(AppFailure failure) =
      AppointmentDetailFailure;
}
