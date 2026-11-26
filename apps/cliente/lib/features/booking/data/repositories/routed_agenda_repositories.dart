import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/supabase_place_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// Whether a booking is of a salon of the real catalog: its id is the UUID
/// of the database, as `CatalogPlaceRepository` decides (spec 004).
bool isRealPlace(BookingDraft draft) => isCatalogId(draft.place.id);

/// [AvailabilityRepository] that sends each draft to the agenda of its
/// salon (spec 005, contracts/app.md): a salon of the real catalog to the
/// real agenda, one of the demonstration to the demonstration. A real
/// salon never reaches the demonstration agenda, and the other way around.
class RoutedAvailabilityRepository implements AvailabilityRepository {
  RoutedAvailabilityRepository({required this._real, required this._demo});

  final AvailabilityRepository _real;
  final AvailabilityRepository _demo;

  AvailabilityRepository _of(BookingDraft draft) =>
      isRealPlace(draft) ? _real : _demo;

  @override
  Future<Result<MonthAvailability>> daysWithSlots(
    BookingDraft draft, {
    required int year,
    required int month,
  }) => _of(draft).daysWithSlots(draft, year: year, month: month);

  @override
  Future<Result<List<ZonedDateTime>>> slots(
    BookingDraft draft,
    ZonedDateTime day,
  ) => _of(draft).slots(draft, day);

  @override
  Future<Result<List<ZonedDateTime>>> nearestSlots(
    BookingDraft draft,
    ZonedDateTime around, {
    int limit = 3,
  }) => _of(draft).nearestSlots(draft, around, limit: limit);
}

/// [BookingRepository] that books each draft on the agenda of its salon,
/// as [RoutedAvailabilityRepository].
class RoutedBookingRepository implements BookingRepository {
  RoutedBookingRepository({required this._real, required this._demo});

  final BookingRepository _real;
  final BookingRepository _demo;

  @override
  Future<Result<BookingOutcome>> book(BookingDraft draft) =>
      (isRealPlace(draft) ? _real : _demo).book(draft);

  @override
  Future<Result<void>> joinWaitlist(WaitlistRequest request) =>
      (isRealPlace(request.draft) ? _real : _demo).joinWaitlist(request);
}

/// The agenda of a real salon when the build has no real agenda to call
/// (the real catalog without the client of the database): it refuses as a
/// salon that does not take bookings, never falling back to the
/// demonstration.
class ClosedAgendaRepository
    implements AvailabilityRepository, BookingRepository {
  const ClosedAgendaRepository();

  static const Failure<Never> _closed = Failure(
    ConflictFailure(code: ConflictCodes.establishmentUnavailable),
  );

  @override
  Future<Result<MonthAvailability>> daysWithSlots(
    BookingDraft draft, {
    required int year,
    required int month,
  }) async => _closed;

  @override
  Future<Result<List<ZonedDateTime>>> slots(
    BookingDraft draft,
    ZonedDateTime day,
  ) async => _closed;

  @override
  Future<Result<List<ZonedDateTime>>> nearestSlots(
    BookingDraft draft,
    ZonedDateTime around, {
    int limit = 3,
  }) async => _closed;

  @override
  Future<Result<BookingOutcome>> book(BookingDraft draft) async => _closed;

  @override
  Future<Result<void>> joinWaitlist(WaitlistRequest request) async => _closed;
}
