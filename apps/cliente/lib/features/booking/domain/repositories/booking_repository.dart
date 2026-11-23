import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_core/horelia_core.dart';

/// Booking a time and joining the waitlist (spec 002,
/// contracts/repositories.md). The real version calls the RPC of the agenda,
/// where every rule lives: the time still free, the minimum advance and
/// whether the place confirms by hand.
///
/// Without an account both methods fail with `UnauthenticatedFailure`.
abstract interface class BookingRepository {
  /// Books [draft] at its start. With the agenda free the appointment is
  /// confirmed at once; a place that confirms by hand answers
  /// [BookingOutcomeKind.pendingApproval]. `ConflictFailure(slot_unavailable)`
  /// when someone took the time first, `ValidationFailure` for a draft with
  /// no time or no service.
  Future<Result<BookingOutcome>> book(BookingDraft draft);

  /// Puts the client on the waitlist of the days of [request].
  /// `ValidationFailure` when no day or no part of the day was chosen.
  Future<Result<void>> joinWaitlist(WaitlistRequest request);
}
