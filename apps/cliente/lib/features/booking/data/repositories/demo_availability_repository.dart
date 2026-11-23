import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [AvailabilityRepository] of the demonstration: the same free times flow E
/// uses to reschedule ([DemoAvailability]), whatever the services and the
/// professionals. It plays the part of the agenda, so what is "closest" is
/// decided here and not in the screens.
class DemoAvailabilityRepository implements AvailabilityRepository {
  DemoAvailabilityRepository(this._demo);

  final DemoController _demo;

  /// How many days back a full day looks for a free time.
  static const int _daysBack = 3;

  DateTime get _now => _demo.clock.nowUtc();

  @override
  Future<Result<MonthAvailability>> daysWithSlots(
    BookingDraft draft, {
    required int year,
    required int month,
  }) => _demo.respond(
    () => DemoAvailability.month(
      draft.place.timeZone,
      _now,
      year: year,
      month: month,
    ),
  );

  @override
  Future<Result<List<ZonedDateTime>>> slots(
    BookingDraft draft,
    ZonedDateTime day,
  ) => _demo.respond(() => DemoAvailability.slots(day.startOfDay(), _now));

  @override
  Future<Result<List<ZonedDateTime>>> nearestSlots(
    BookingDraft draft,
    ZonedDateTime around, {
    int limit = 3,
  }) => _demo.respond(() => _nearest(around, limit));

  List<ZonedDateTime> _nearest(ZonedDateTime around, int limit) {
    final day = around.startOfDay();
    final found = <ZonedDateTime>[];
    // The same day first: the two times closest to the one she wanted.
    final sameDay = [
      for (final slot in DemoAvailability.slots(day, _now))
        if (slot != around) slot,
    ]..sort((a, b) => _distance(a, around).compareTo(_distance(b, around)));
    found.addAll(sameDay.take(limit - 1));
    // A full day also offers the closest day before it.
    if (found.isEmpty) {
      for (var back = 1; back <= _daysBack; back++) {
        final slots = DemoAvailability.slots(day.plusDays(-back), _now);
        if (slots.isNotEmpty) {
          found.add(_sameClock(slots, around) ?? slots.first);
          break;
        }
      }
    }
    // Then one time for each of the next days: the same hour when it is free.
    for (
      var ahead = 1;
      found.length < limit && ahead <= DemoAvailability.horizonDays;
      ahead++
    ) {
      final slots = DemoAvailability.slots(day.plusDays(ahead), _now);
      if (slots.isEmpty) continue;
      found.add(_sameClock(slots, around) ?? slots.first);
    }
    return found..sort((a, b) => a.compareTo(b));
  }

  static Duration _distance(ZonedDateTime a, ZonedDateTime b) =>
      a.utc.difference(b.utc).abs();

  /// The one of [slots] at the hour and minute of [around], if any.
  static ZonedDateTime? _sameClock(
    List<ZonedDateTime> slots,
    ZonedDateTime around,
  ) {
    for (final slot in slots) {
      if (slot.hour == around.hour && slot.minute == around.minute) {
        return slot;
      }
    }
    return null;
  }
}
