import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/demo/demo_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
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

  test('other clients took part of today, a different part for each '
      'professional', () {
    ZonedDateTime? next(String professionalId) => DemoAvailability.nextFree(
      zone,
      now,
      placeId: 'place-studio-bela-flor',
      professionalId: professionalId,
      minutes: 40,
      booked: const [],
    );
    List<ZonedDateTime> free(String professionalId, ZonedDateTime day) =>
        DemoAvailability.freeSlots(
          day,
          now,
          placeId: 'place-studio-bela-flor',
          seats: [
            (
              offset: Duration.zero,
              minutes: 40,
              professionalIds: [professionalId],
            ),
          ],
          booked: const [],
        );

    // Today has 11:00 and 16:30: Ana Paula's morning is taken, Carol's
    // whole day.
    expect(next('pro-ana-paula'), november(11, 16, 30));
    expect(next('pro-carol'), november(12, 9));
    expect(free('pro-ana-paula', november(11)), [november(11, 16, 30)]);
    expect(free('pro-carol', november(11)), isEmpty);
    // Only today: tomorrow they are free from the first time.
    expect(free('pro-carol', november(12)).first, november(12, 9));
    // Who has nothing taken keeps every time of today.
    expect(free('pro-nobody', november(11)), [
      november(11, 11),
      november(11, 16, 30),
    ]);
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

  group('the agenda of each professional', () {
    /// The blow-dry and the manicure of [appointmentAt], taking the agendas
    /// of [first] and [second].
    Appointment taking(
      ZonedDateTime start, {
      String? first,
      String? second,
      AppointmentStatus status = AppointmentStatus.confirmed,
    }) {
      final appointment = appointmentAt(start, status: status);
      return appointment.copyWith(
        services: [
          appointment.services.first.copyWith(professionalId: first),
          appointment.services.last.copyWith(professionalId: second),
        ],
      );
    }

    DemoSeat seat(List<String> professionalIds, {int minutes = 45}) => (
      offset: Duration.zero,
      minutes: minutes,
      professionalIds: professionalIds,
    );

    List<ZonedDateTime> free(DemoSeat seat, List<Appointment> booked) =>
        DemoAvailability.freeSlots(
          november(13),
          now,
          placeId: studioPlace.id,
          seats: [seat],
          booked: booked,
        );

    List<String?>? assign(
      ZonedDateTime start,
      DemoSeat seat,
      List<Appointment> booked,
    ) => DemoAvailability.assign(
      start,
      [seat],
      nowUtc: now,
      placeId: studioPlace.id,
      booked: booked,
    );

    // Friday: Ana from 14:00 to 14:45, then Bianca until 16:00.
    final friday = [taking(november(13, 14), first: 'ana', second: 'bianca')];

    test('a booked time leaves the free times of who attends, and only '
        'hers', () {
      expect(free(seat(['ana']), friday), [
        november(13, 9),
        november(13, 10, 30),
        november(13, 11),
        november(13, 15, 30),
        november(13, 16, 30),
      ]);
      expect(free(seat(['juliana']), friday), contains(november(13, 14)));
      // Nor a time that would run into hers.
      expect(free(seat(['bianca'], minutes: 75), friday), [
        november(13, 9),
        november(13, 10, 30),
        november(13, 11),
        november(13, 16, 30),
      ]);
    });

    test('with no preference, the first of the team who is free attends', () {
      final anyone = seat(['ana', 'juliana']);

      expect(assign(november(13, 9), anyone, friday), ['ana']);
      expect(assign(november(13, 14), anyone, friday), ['juliana']);
      expect(free(anyone, friday), contains(november(13, 14)));
      final both = [...friday, taking(november(13, 14), first: 'juliana')];
      expect(assign(november(13, 14), anyone, both), isNull);
      expect(free(anyone, both), isNot(contains(november(13, 14))));
    });

    test('what is cancelled or over takes the time of nobody', () {
      final gone = [
        taking(
          november(13, 14),
          first: 'ana',
          status: AppointmentStatus.cancelledByClient,
        ),
        taking(
          november(13, 9),
          first: 'ana',
          status: AppointmentStatus.completed,
        ),
      ];

      expect(free(seat(['ana']), gone), hasLength(6));
    });

    test('a service nobody is known to do takes the agenda of the '
        'place', () {
      final unknown = [taking(november(13, 14))];

      expect(free(seat([]), unknown), isNot(contains(november(13, 14))));
      expect(assign(november(13, 9), seat([]), unknown), [null]);
      expect(free(seat(['ana']), unknown), hasLength(6));
    });

    test('a day the agenda filled up is full on the calendar', () {
      final month = DemoAvailability.month(
        zone,
        now,
        year: 2026,
        month: 11,
        free: (day) => day.day == 13 ? const [] : [day],
      );

      expect(month.levelOf(november(13)), AvailabilityLevel.full);
      expect(month.levelOf(november(12)), AvailabilityLevel.few);
    });
  });
}
