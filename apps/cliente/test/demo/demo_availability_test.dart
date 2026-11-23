import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/demo/demo_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_core/horelia_core.dart';

import '../helpers/flow_e_fixtures.dart';

void main() {
  final now = wednesday.nowUtc();

  test('counts whole days from today', () {
    expect(DemoAvailability.daysAhead(november(11, 23), now), 0);
    expect(DemoAvailability.daysAhead(november(12), now), 1);
    expect(DemoAvailability.daysAhead(november(10, 9), now), -1);
  });

  test('a day is as free as the times it still has', () {
    AvailabilityLevel level(int day) =>
        DemoAvailability.level(november(day), now);

    expect(level(10), AvailabilityLevel.closed, reason: 'gone');
    expect(level(11), AvailabilityLevel.few, reason: 'today');
    expect(level(12), AvailabilityLevel.available);
    expect(level(14), AvailabilityLevel.full, reason: 'three days ahead');
    expect(level(15), AvailabilityLevel.closed, reason: 'Sunday');
    expect(level(19), AvailabilityLevel.few, reason: 'every eighth day');
  });

  test('today only offers times she can still get to', () {
    final morning = DemoAvailability.slots(november(11), now);
    expect(morning, [november(11, 11), november(11, 16, 30)]);

    // At 10:45 the time of 11:00 is too close.
    final later = DemoAvailability.slots(
      november(11),
      DateTime.utc(2026, 11, 11, 13, 45),
    );
    expect(later, [november(11, 16, 30)]);

    // In the evening nothing is left: the day counts as full.
    final evening = DateTime.utc(2026, 11, 11, 21);
    expect(DemoAvailability.slots(november(11), evening), isEmpty);
    expect(
      DemoAvailability.level(november(11), evening),
      AvailabilityLevel.full,
    );
  });

  test('nothing beyond the booking horizon', () {
    final far = november(11).plusDays(DemoAvailability.horizonDays + 1);

    expect(DemoAvailability.isOpen(far, now), isFalse);
    expect(DemoAvailability.slots(far, now), isEmpty);
  });

  test('the calendar goes from this month to the end of the horizon', () {
    final zone = EstablishmentTimeZone.saoPaulo;
    final first = DemoAvailability.month(zone, now, year: 2026, month: 11);
    final second = DemoAvailability.month(zone, now, year: 2026, month: 12);
    final last = DemoAvailability.month(zone, now, year: 2027, month: 1);

    expect(first.days, hasLength(30));
    expect((first.hasPrevious, first.hasNext), (false, true));
    expect(second.days, hasLength(31));
    expect((second.hasPrevious, second.hasNext), (true, true));
    // 60 days from 11/11 is 10/01.
    expect((last.hasPrevious, last.hasNext), (true, false));
    expect(
      last.levelOf(ZonedDateTime.local(zone, 2027, 1, 9)),
      isNot(AvailabilityLevel.closed),
    );
    expect(
      last.levelOf(ZonedDateTime.local(zone, 2027, 1, 12)),
      AvailabilityLevel.closed,
    );
  });
}
