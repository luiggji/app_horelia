import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/ui/place_formatters.dart';
import 'package:horelia_cliente/features/establishment/ui/place_tab.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../helpers/flow_c_fixtures.dart';
import '../../../helpers/pump_app.dart';

/// [value] reais as the app writes them, with the space that never breaks.
String _reais(int value) => Money.fromReais(value).format();

void main() {
  final zone = EstablishmentTimeZone.saoPaulo;
  final now = placeClock.nowUtc();

  test('durations: minutes, whole hours and hours with minutes', () {
    expect(formatDuration(l10n, 45), '45 min');
    expect(formatDuration(l10n, 60), '1h');
    expect(formatDuration(l10n, 75), '1h15');
    expect(formatDuration(l10n, 125), '2h05');
    expect(formatDuration(l10n, 150), '2h30');
  });

  test('clock times keep two digits', () {
    expect(formatMinutesOfDay(9 * 60), '09:00');
    expect(formatMinutesOfDay(19 * 60 + 5), '19:05');
    expect(formatTime(ZonedDateTime.local(zone, 2026, 11, 20, 9)), '09:00');
  });

  test('a free time is told by the day and the time', () {
    final today = ZonedDateTime.local(zone, 2026, 11, 20, 15);

    expect(formatSlot(l10n, today, now), 'hoje às 15:00');
    expect(formatSlot(l10n, today.plusDays(1), now), 'amanhã às 15:00');
    expect(isToday(today, now), isTrue);
    expect(isToday(today.plusDays(1), now), isFalse);
  });

  test('a short date reads the day in the zone of the place', () {
    expect(
      formatShortDate(
        l10n,
        ZonedDateTime.fromUtc(DateTime.utc(2026, 11, 2, 15), zone),
      ),
      '2 de nov.',
    );
    // 01:00 UTC of the 20th is still the 19th in São Paulo.
    expect(
      formatShortDate(
        l10n,
        ZonedDateTime.fromUtc(DateTime.utc(2026, 10, 20, 1), zone),
      ),
      '19 de out.',
    );
    expect(
      formatShortDate(
        l10n,
        ZonedDateTime.fromUtc(DateTime.utc(2026, 5, 9, 15), zone),
      ),
      '9 de maio',
    );
    expect(
      formatShortDate(
        l10n,
        ZonedDateTime.fromUtc(DateTime.utc(2026, 12, 24, 15), zone),
      ),
      '24 de dez.',
    );
  });

  test('the price of a service says when it varies or is set later', () {
    expect(formatServicePrice(l10n, escova), _reais(60));
    expect(servicePricePrefix(l10n, escova), isNull);
    expect(servicePricePrefix(l10n, progressiva), 'a partir de');
    final onRequest = escova.copyWith(priceMode: PriceMode.onRequest);
    expect(formatServicePrice(l10n, onRequest), 'Sob avaliação');
    expect(servicePricePrefix(l10n, onRequest), isNull);
  });

  test('the hours of a day, or that it is closed', () {
    expect(formatDayHours(l10n, belaFlor.hoursOn(1)), '09:00 às 19:00');
    expect(formatDayHours(l10n, belaFlor.hoursOn(7)), 'Fechado');
    expect(formatDayHours(l10n, null), 'Fechado');
  });

  test('what comes after "Aberto" or "Fechado"', () {
    final closes = ZonedDateTime.local(zone, 2026, 11, 20, 19);
    final opens = ZonedDateTime.local(zone, 2026, 11, 21, 9);

    expect(
      formatStatusChange(
        l10n,
        OpenStatus(isOpen: true, changesAt: closes),
        now,
      ),
      'fecha às 19:00',
    );
    expect(
      formatStatusChange(
        l10n,
        OpenStatus(isOpen: false, changesAt: opens),
        now,
      ),
      'abre amanhã às 09:00',
    );
    expect(
      formatStatusChange(l10n, const OpenStatus(isOpen: false), now),
      isNull,
    );
  });

  test('a written list joins the last item with "e"', () {
    expect(formatList([], l10n.listAnd), '');
    expect(formatList(['Pix'], l10n.listAnd), 'Pix');
    expect(formatList(['Pix', 'cartão'], l10n.listAnd), 'Pix e cartão');
    expect(
      formatList(['Pix', 'cartão', 'dinheiro'], l10n.listAnd),
      'Pix, cartão e dinheiro',
    );
  });

  test('each tab of the profile has its name', () {
    expect(
      [for (final tab in PlaceTab.values) tab.label(l10n)],
      ['Serviços', 'Equipe', 'Avaliações', 'Sobre'],
    );
  });
}
