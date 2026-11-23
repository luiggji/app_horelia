import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../helpers/pump_app.dart';

void main() {
  final zone = EstablishmentTimeZone.saoPaulo;
  // Friday, 10:00 in São Paulo.
  final now = DateTime.utc(2026, 11, 20, 13);
  ZonedDateTime at(int day, int hour, [int minute = 0]) =>
      ZonedDateTime.local(zone, 2026, 11, day, hour, minute);

  test('writes distances in meters, then in kilometers', () {
    expect(formatDistance(l10n, 450), '450 m');
    expect(formatDistance(l10n, 999), '999 m');
    expect(formatDistance(l10n, 1000), '1 km');
    expect(formatDistance(l10n, 1200), '1,2 km');
    expect(formatDistance(l10n, 2149), '2,1 km');
  });

  test('writes ratings and times the Brazilian way', () {
    expect(formatRating(4.9), '4,9');
    expect(formatRating(5), '5,0');
    expect(formatTime(at(20, 9)), '09:00');
    expect(formatTime(at(20, 16, 5)), '16:05');
  });

  test('names the day relative to today in the zone of the place', () {
    expect(formatRelativeDay(l10n, at(20, 23, 59), now), 'hoje');
    expect(formatRelativeDay(l10n, at(21, 0), now), 'amanhã');
    expect(formatRelativeDay(l10n, at(22, 9), now), 'domingo');
    expect(formatRelativeDay(l10n, at(23, 9), now), 'segunda');
    expect(formatRelativeDay(l10n, at(26, 9), now), 'quinta');
    expect(formatRelativeDay(l10n, at(27, 9), now), '27/11');
    expect(formatRelativeDay(l10n, at(19, 9), now), '19/11');
  });

  test('"today" follows the place, not UTC', () {
    // 22:00 in São Paulo is already the next day in UTC.
    final lateEvening = DateTime.utc(2026, 11, 21, 1);
    expect(formatRelativeDay(l10n, at(20, 23), lateEvening), 'hoje');
    expect(formatRelativeDay(l10n, at(21, 8), lateEvening), 'amanhã');
  });

  test('writes the next free time and the time of an appointment', () {
    expect(formatSlot(l10n, at(20, 16, 30), now), 'hoje às 16:30');
    expect(formatSlot(l10n, at(21, 9), now), 'amanhã às 09:00');
    expect(formatDayTime(l10n, at(20, 16), now), 'Hoje, às 16:00');
    expect(formatDayTime(l10n, at(24, 14, 30), now), 'Terça, às 14:30');
  });

  test('capitalizes without breaking on empty text', () {
    expect(capitalize('hoje'), 'Hoje');
    expect(capitalize(''), '');
  });
}
