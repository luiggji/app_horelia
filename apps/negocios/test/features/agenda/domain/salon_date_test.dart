import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';

void main() {
  final zone = EstablishmentTimeZone.saoPaulo;

  test('reads YYYY-MM-DD and refuses anything else', () {
    expect(SalonDate.tryParse('2026-11-27'), const SalonDate(2026, 11, 27));
    expect(SalonDate.tryParse('2026-02-30'), isNull);
    expect(SalonDate.tryParse('27/11/2026'), isNull);
    expect(SalonDate.tryParse('2026-11-27T10:00'), isNull);
    expect(SalonDate.tryParse(null), isNull);
  });

  test('the day of an instant is the salon day, not the UTC one', () {
    // 01:30 UTC on the 28th is still the 27th in São Paulo.
    expect(
      SalonDate.of(DateTime.utc(2026, 11, 28, 1, 30), zone),
      const SalonDate(2026, 11, 27),
    );
  });

  test('moves by days and finds the Sunday of the week', () {
    const friday = SalonDate(2026, 11, 27);
    expect(friday.weekday, DateTime.friday);
    expect(friday.plusDays(5), const SalonDate(2026, 12, 2));
    expect(friday.startOfWeek, const SalonDate(2026, 11, 22));
    expect(
      const SalonDate(2026, 11, 22).startOfWeek,
      const SalonDate(2026, 11, 22),
    );
    expect(friday.isBefore(friday.plusDays(1)), isTrue);
    expect(friday.compareTo(friday), 0);
  });

  test('starts in the salon zone and writes ISO', () {
    expect(
      const SalonDate(2026, 11, 27).startIn(zone),
      DateTime.utc(2026, 11, 27, 3),
    );
    expect(const SalonDate(2026, 1, 5).toIso(), '2026-01-05');
    expect(const SalonDate(2026, 1, 5).toString(), '2026-01-05');
    expect(
      const SalonDate(2026, 1, 5).hashCode,
      const SalonDate(2026, 1, 5).hashCode,
    );
  });
}
