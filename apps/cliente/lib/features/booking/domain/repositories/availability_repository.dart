import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_core/horelia_core.dart';

/// When a booking in the making can happen (spec 002,
/// contracts/repositories.md). The real version asks the agenda of the
/// place, which knows the services, who does them and how long they take.
/// A guest can see it too.
abstract interface class AvailabilityRepository {
  /// How free each day of [month] of [year] is for [draft].
  Future<Result<MonthAvailability>> daysWithSlots(
    BookingDraft draft, {
    required int year,
    required int month,
  });

  /// The free times of [day] for [draft], in order. Empty when the day is
  /// full.
  Future<Result<List<ZonedDateTime>>> slots(
    BookingDraft draft,
    ZonedDateTime day,
  );

  /// The free times closest to [around], in order and at most [limit]: what
  /// to offer when a day is full or a time was just taken. [around] itself
  /// is never among them.
  Future<Result<List<ZonedDateTime>>> nearestSlots(
    BookingDraft draft,
    ZonedDateTime around, {
    int limit = 3,
  });
}
