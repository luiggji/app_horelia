import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

/// Looks up a zone that must exist.
EstablishmentTimeZone zoneNamed(String name) =>
    EstablishmentTimeZone.parse(name).valueOrNull!;

void main() {
  final saoPaulo = EstablishmentTimeZone.saoPaulo;
  // Zones with a clock change in 2026, to prove the gap and overlap rules.
  final newYork = zoneNamed('America/New_York');
  final santiago = zoneNamed('America/Santiago');

  group('EstablishmentTimeZone', () {
    test('São Paulo is ready to use', () {
      expect(saoPaulo.name, 'America/Sao_Paulo');
      expect(saoPaulo.toString(), 'America/Sao_Paulo');
    });

    test('parses an IANA name, ignoring spaces around it', () {
      final result = EstablishmentTimeZone.parse(' America/Sao_Paulo ');

      expect(result.valueOrNull, saoPaulo);
      expect(result.valueOrNull.hashCode, saoPaulo.hashCode);
    });

    test('rejects an unknown name', () {
      expect(
        EstablishmentTimeZone.parse('Mars/Olympus'),
        const Failure<EstablishmentTimeZone>(
          ValidationFailure(
            field: 'timeZone',
            reason: ValidationReason.unknownTimeZone,
          ),
        ),
      );
    });

    test('zones with different names are different', () {
      expect(saoPaulo, isNot(newYork));
    });
  });

  group('ZonedDateTime', () {
    test('reads a UTC instant in the establishment zone', () {
      final time = ZonedDateTime.fromUtc(
        DateTime.utc(2026, 11, 16, 12),
        saoPaulo,
      );

      expect(time.year, 2026);
      expect(time.month, 11);
      expect(time.day, 16);
      expect(time.hour, 9);
      expect(time.minute, 0);
      expect(time.weekday, DateTime.monday);
      expect(time.offset, const Duration(hours: -3));
      expect(time.utc, DateTime.utc(2026, 11, 16, 12));
      expect(time.utc.isUtc, isTrue);
      expect(time.zone, saoPaulo);
    });

    test('converts a local DateTime to UTC before reading it', () {
      final instant = DateTime.utc(2026, 11, 16, 12);

      expect(
        ZonedDateTime.fromUtc(instant.toLocal(), saoPaulo),
        ZonedDateTime.fromUtc(instant, saoPaulo),
      );
    });

    test('builds a wall time in the establishment zone', () {
      final time = ZonedDateTime.local(saoPaulo, 2026, 11, 16, 9, 30);

      expect(time.utc, DateTime.utc(2026, 11, 16, 12, 30));
      expect(time.hour, 9);
      expect(time.minute, 30);
    });

    test('rolls over out-of-range values', () {
      final time = ZonedDateTime.local(saoPaulo, 2026, 1, 32);

      expect([time.month, time.day], [2, 1]);
    });

    test('moves a missing wall time forward by the size of the jump', () {
      // New York skips from 02:00 to 03:00 on 2026-03-08.
      final time = ZonedDateTime.local(newYork, 2026, 3, 8, 2, 30);

      expect([time.hour, time.minute], [3, 30]);
      expect(time.offset, const Duration(hours: -4));
      expect(time.utc, DateTime.utc(2026, 3, 8, 7, 30));
    });

    test('uses the first of a repeated wall time', () {
      // New York goes back from 02:00 to 01:00 on 2026-11-01.
      final time = ZonedDateTime.local(newYork, 2026, 11, 1, 1, 30);

      expect(time.offset, const Duration(hours: -4));
      expect(time.utc, DateTime.utc(2026, 11, 1, 5, 30));
    });

    test('a day starts at the first valid time when midnight is skipped', () {
      // Santiago skips from 00:00 to 01:00 on 2026-09-06, as Brazil did
      // when it had daylight saving time.
      final afternoon = ZonedDateTime.local(santiago, 2026, 9, 6, 15);
      final start = afternoon.startOfDay();

      expect([start.day, start.hour, start.minute], [6, 1, 0]);
      expect(start.offset, const Duration(hours: -3));
    });

    test('a regular day starts at midnight', () {
      final start = ZonedDateTime.local(
        saoPaulo,
        2026,
        11,
        16,
        18,
      ).startOfDay();

      expect([start.day, start.hour, start.minute], [16, 0, 0]);
    });

    test('plusDays keeps the wall time even when the offset changes', () {
      final saturday = ZonedDateTime.local(newYork, 2026, 3, 7, 9);
      final sunday = saturday.plusDays(1);

      expect([sunday.day, sunday.hour], [8, 9]);
      expect(sunday.utc.difference(saturday.utc), const Duration(hours: 23));
    });

    test('add moves the instant, so the wall time can change', () {
      final saturday = ZonedDateTime.local(newYork, 2026, 3, 7, 9);
      final later = saturday.add(const Duration(hours: 24));

      expect([later.day, later.hour], [8, 10]);
    });

    test('compares instants', () {
      final early = ZonedDateTime.local(saoPaulo, 2026, 11, 16, 9);
      final late = early.add(const Duration(minutes: 30));

      expect(early.isBefore(late), isTrue);
      expect(late.isAfter(early), isTrue);
      expect(early.isAfter(late), isFalse);
      expect(early.compareTo(late), lessThan(0));
      expect([late, early]..sort(), [early, late]);
    });

    test('is equal only for the same instant in the same zone', () {
      final instant = DateTime.utc(2026, 11, 16, 12);
      final inSaoPaulo = ZonedDateTime.fromUtc(instant, saoPaulo);

      expect(inSaoPaulo, ZonedDateTime.fromUtc(instant, saoPaulo));
      expect(
        inSaoPaulo.hashCode,
        ZonedDateTime.fromUtc(instant, saoPaulo).hashCode,
      );
      expect(inSaoPaulo, isNot(ZonedDateTime.fromUtc(instant, newYork)));
    });

    test('prints ISO 8601 with the offset and the zone', () {
      expect(
        ZonedDateTime.local(saoPaulo, 2026, 11, 16, 9, 5).toString(),
        '2026-11-16T09:05:00-03:00[America/Sao_Paulo]',
      );
      expect(
        ZonedDateTime.fromUtc(
          DateTime.utc(2026, 11, 16, 12),
          zoneNamed('Asia/Kolkata'),
        ).toString(),
        '2026-11-16T17:30:00+05:30[Asia/Kolkata]',
      );
    });
  });
}
