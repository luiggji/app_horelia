import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/flagged_appointment.dart';

/// The list "Para decidir" (NGW-17, P1-B): the future booked times a change
/// of the salon left with a mark. Cancelling is the cancellation by the
/// salon of the agenda (`SalonAgendaRepository.cancelBySalon`).
abstract interface class ToDecideRepository {
  /// The times to decide in [establishmentId] (owner and management).
  /// Refusals: `PermissionFailure` for any other role or salon.
  Future<Result<FlaggedAppointments>> listFlagged(String establishmentId);

  /// "Manter": the time leaves the list until a new mark shows on it.
  /// Refusals: `ConflictFailure` (`invalid_appointment_status` when it was
  /// cancelled, closed or is past; `establishment_closed`),
  /// `PermissionFailure`.
  Future<Result<void>> keep(String appointmentId);
}
