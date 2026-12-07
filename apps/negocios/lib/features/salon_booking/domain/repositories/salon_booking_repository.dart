import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';

/// Booking for a client by the salon (spec 008, contracts/rpc-salao.md,
/// "Marcar e encaixar"). The free slots are the ones the client sees in the
/// app (spec 005); the database decides conflict, deadline, role and
/// situation (rule 17), and the repository never throws.
///
/// `client_overlap` keeps the start of her other appointment in
/// [ConflictFailure.detail] as an ISO instant.
abstract interface class SalonBookingRepository {
  /// The services on the air and who is booking.
  Future<Result<BookingCatalog>> catalog(String establishmentId);

  /// The days of a month for [lines].
  Future<Result<MonthAvailability>> month(
    String establishmentId,
    List<BookingLine> lines, {
    required int year,
    required int month,
  });

  /// The free starts of [date] for [lines], in order.
  Future<Result<List<DateTime>>> slots(
    String establishmentId,
    List<BookingLine> lines,
    SalonDate date,
  );

  /// Up to three free starts near [around] (after `slot_unavailable`).
  Future<Result<List<DateTime>>> nearest(
    String establishmentId,
    List<BookingLine> lines,
    DateTime around,
  );

  /// Books a free slot or a fit-in.
  Future<Result<BookingOutcome>> submit(BookingSubmission submission);
}
