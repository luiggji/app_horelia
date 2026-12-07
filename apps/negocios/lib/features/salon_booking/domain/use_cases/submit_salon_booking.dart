import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/repositories/salon_booking_repository.dart';

/// "Marcar" (US-080, US-082): a free slot or a fit-in.
///
/// A fit-in outside the working hours or on a closed day comes back as
/// [BookingNeedsConfirmation]; [confirm] sends it again with the
/// confirmation and the **same** request id, so a retry never books twice.
class SubmitSalonBooking {
  const SubmitSalonBooking(this._repository);

  final SalonBookingRepository _repository;

  Future<Result<BookingOutcome>> call(BookingSubmission submission) =>
      _repository.submit(submission);

  /// The same fit-in, confirmed ("Marcar mesmo assim").
  Future<Result<BookingOutcome>> confirm(BookingSubmission submission) {
    final fitIn = submission.fitIn;
    if (fitIn == null) return _repository.submit(submission);
    return _repository.submit(
      BookingSubmission(
        establishmentId: submission.establishmentId,
        clientId: submission.clientId,
        lines: submission.lines,
        requestId: submission.requestId,
        staffNote: submission.staffNote,
        fitIn: FitInRequest(
          date: fitIn.date,
          time: fitIn.time,
          confirmOutsideHours: true,
        ),
      ),
    );
  }
}
