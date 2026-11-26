import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../helpers/flow_c_fixtures.dart';

/// The same table of cases as `supabase/tests/database/109_open_now.test.sql`
/// (spec 004, FR-028, US-023 scenarios 1, 2, 5 and 6), so the app and the
/// database say the same "Aberto agora".
///
/// Salon S (America/Sao_Paulo): Monday to Saturday 09:00 to 19:00, except
/// Wednesday 09:00 to 12:00 and 13:00 to 18:00; Sunday closed; recess from
/// 24/12/2026 to 02/01/2027; the national holidays of 15 and 20 November
/// closed; it opens on Finados (02/11/2026), so that day is not closed.
/// Salon N (America/New_York, daylight saving from 14/03/2027): Saturday and
/// Sunday 10:00 to 20:00.
void main() {
  const nine = 9 * 60;
  final salonS = belaFlor.copyWith(
    timeZone: EstablishmentTimeZone.saoPaulo,
    weekHours: [
      for (final day in [1, 2, 4, 5, 6])
        DayHours.single(weekday: day, opensAt: nine, closesAt: 19 * 60),
      const DayHours(
        weekday: 3,
        ranges: [
          OpenRange(start: nine, end: 12 * 60),
          OpenRange(start: 13 * 60, end: 18 * 60),
        ],
      ),
      const DayHours(weekday: 7),
    ],
    closedDays: [
      DateTime.utc(2026, 11, 15),
      DateTime.utc(2026, 11, 20),
      for (var day = 0; day < 10; day++) DateTime.utc(2026, 12, 24 + day),
    ],
  );
  final newYork = EstablishmentTimeZone.parse('America/New_York').valueOrNull!;
  final salonN = belaFlor.copyWith(
    timeZone: newYork,
    weekHours: [
      for (final day in [6, 7])
        DayHours.single(weekday: day, opensAt: 10 * 60, closesAt: 20 * 60),
    ],
    closedDays: const [],
  );

  final cases = <(String, Place, String, bool)>[
    (
      'Wednesday 10:00 local: open (scenario 1)',
      salonS,
      '2026-12-02T13:00Z',
      true,
    ),
    (
      'Wednesday 12:30 local: closed for lunch (scenario 2)',
      salonS,
      '2026-12-02T15:30Z',
      false,
    ),
    (
      'Wednesday 13:00 local: open again, the start counts',
      salonS,
      '2026-12-02T16:00Z',
      true,
    ),
    (
      'Wednesday 18:00 local: closed, the end does not count',
      salonS,
      '2026-12-02T21:00Z',
      false,
    ),
    ('Tuesday 18:59 local: open', salonS, '2026-12-01T21:59Z', true),
    ('Tuesday 19:00 local: closed', salonS, '2026-12-01T22:00Z', false),
    (
      'Monday 22:00 local, already Tuesday in UTC: closed',
      salonS,
      '2026-12-01T01:00Z',
      false,
    ),
    ('Tuesday 09:30 local: open', salonS, '2026-12-01T12:30Z', true),
    ('Sunday: closed', salonS, '2026-12-06T15:00Z', false),
    (
      'a national holiday: closed (scenario 5)',
      salonS,
      '2026-11-20T13:00Z',
      false,
    ),
    (
      'a holiday the salon chose to open on: open',
      salonS,
      '2026-11-02T13:00Z',
      true,
    ),
    (
      'inside the recess: closed (scenario 6)',
      salonS,
      '2026-12-28T13:00Z',
      false,
    ),
    ('after the recess: open', salonS, '2027-01-04T13:00Z', true),
    (
      'New York, Saturday 09:30 EST: closed',
      salonN,
      '2027-03-13T14:30Z',
      false,
    ),
    ('New York, Saturday 10:30 EST: open', salonN, '2027-03-13T15:30Z', true),
    (
      'New York, Sunday 10:30 EDT, the day the clocks go forward: open',
      salonN,
      '2027-03-14T14:30Z',
      true,
    ),
  ];

  group('Place.openStatus, the table of 109_open_now', () {
    for (final (name, place, at, open) in cases) {
      test(name, () {
        expect(place.openStatus(DateTime.parse(at)).isOpen, open);
      });
    }
  });

  group('when it changes', () {
    test('closed for lunch, it opens again at 13:00 the same day', () {
      final status = salonS.openStatus(DateTime.parse('2026-12-02T15:30Z'));
      expect(status.changesAt?.utc, DateTime.parse('2026-12-02T16:00Z'));
    });

    test('in the morning of a lunch day, it closes at 12:00', () {
      final status = salonS.openStatus(DateTime.parse('2026-12-02T13:00Z'));
      expect(status.changesAt?.utc, DateTime.parse('2026-12-02T15:00Z'));
    });

    test('in the recess, it opens again on the first day after it', () {
      final status = salonS.openStatus(DateTime.parse('2026-12-28T13:00Z'));
      // Saturday 02/01 is the last day of the recess, Sunday is closed:
      // Monday 04/01/2027 at 09:00 in São Paulo.
      expect(status.changesAt?.utc, DateTime.parse('2027-01-04T12:00Z'));
    });

    test('the day before a holiday, the next opening skips it', () {
      // Thursday 19/11 after closing; Friday 20/11 is a holiday.
      final status = salonS.openStatus(DateTime.parse('2026-11-19T23:00Z'));
      expect(status.changesAt?.utc, DateTime.parse('2026-11-21T12:00Z'));
    });

    test('isClosedOn reads the local day of the place', () {
      final day = ZonedDateTime.fromUtc(
        DateTime.parse('2026-11-20T13:00Z'),
        EstablishmentTimeZone.saoPaulo,
      );
      expect(salonS.isClosedOn(day), isTrue);
      expect(salonS.isClosedOn(day.plusDays(1)), isFalse);
    });
  });
}
