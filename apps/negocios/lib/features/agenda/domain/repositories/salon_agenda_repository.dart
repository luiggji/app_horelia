import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';

/// The salon agenda (NGW-03 and NGW-04; rpc-salao.md). The server decides
/// free time, conflicts, deadlines and changes of situation (rule 17).
abstract interface class SalonAgendaRepository {
  /// [view] days from [from], in the salon's time zone; [staffMemberId]
  /// narrows to one professional.
  Future<Result<SalonAgenda>> agenda({
    required String establishmentId,
    required SalonDate from,
    required AgendaView view,
    String? staffMemberId,
  });

  /// The detail of an appointment, with the history and the actions allowed
  /// now.
  Future<Result<SalonAppointment>> appointment(String appointmentId);

  /// A signal each time something changed in the agenda of the salon (or of
  /// [staffMemberId]), and once after the link came back. The screen fetches
  /// again; the signal carries no data (ADR-0029).
  Stream<void> watchChanges(String establishmentId, {String? staffMemberId});

  /// Blocks [startsAt] to [endsAt] for [staffMemberId], with [note] for the
  /// team.
  Future<Result<BlockOutcome>> blockTime({
    required String establishmentId,
    required String staffMemberId,
    required DateTime startsAt,
    required DateTime endsAt,
    String? note,
  });

  /// Releases a block; releasing again is no error.
  Future<Result<void>> releaseBlock(String blockId);

  /// Cancels by the salon, before the start, with the [reason] kept only in
  /// the history.
  Future<Result<void>> cancelBySalon(String appointmentId, String reason);

  /// Completed or no-show; over a closed one, the correction.
  Future<Result<void>> close(String appointmentId, CloseOutcome outcome);
}

/// The codes the salon's functions refuse with (rpc-salao.md), besides the
/// ones of `ConflictCodes`.
abstract final class SalonConflictCodes {
  static const String reasonRequired = 'reason_required';
  static const String reasonTooLong = 'reason_too_long';
  static const String blockInPast = 'block_in_past';
  static const String invalidPeriod = 'invalid_period';
  static const String appointmentNotStarted = 'appointment_not_started';
  static const String noShowTooEarly = 'no_show_too_early';
  static const String correctionWindowPassed = 'correction_window_passed';
  static const String invalidStatusTransition = 'invalid_status_transition';
  static const String invalidAppointmentStatus = 'invalid_appointment_status';

  /// The longest reason or note the salon can write.
  static const int maxTextLength = 300;
}
