import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/l10n/schedule_formatters.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../helpers/flow_e_fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  test('writes the time with two digits', () {
    expect(formatClock(november(13, 9, 5)), '09:05');
    expect(formatClock(november(13, 15)), '15:00');
  });

  test('writes the day as each screen needs it', () {
    final friday = november(13, 15);

    expect(formatLongDate(l10n, friday), '13 de novembro');
    expect(formatShortDate(l10n, november(2)), '2 de nov.');
    expect(
      formatShortDate(l10n, ZonedDateTime.local(zone, 2026, 5, 2)),
      '2 de maio',
    );
    expect(formatWeekdayDate(l10n, friday), 'sex, 13 nov');
    expect(formatDeadlineDay(l10n, november(12)), 'quinta, 12 nov');
    expect(formatLongWeekdayDate(l10n, friday), 'sexta, 13 de novembro');
    expect(
      formatLongWeekdayDate(l10n, november(15)),
      'domingo, 15 de novembro',
    );
    expect(formatMonthYear(l10n, 2026, 11), 'Novembro de 2026');
    expect(formatMonthYear(l10n, 2027, 1), 'Janeiro de 2027');
    expect(formatMonthYear(l10n, 2026, 12), 'Dezembro de 2026');
  });

  test('writes how long something takes', () {
    expect(formatDuration(l10n, 40), '40 min');
    expect(formatDuration(l10n, 120), '2h');
    expect(formatDuration(l10n, 75), '1h15');
    expect(formatDuration(l10n, 65), '1h05');
  });

  test('joins names and choices in a sentence', () {
    expect(formatList(const [], l10n.listAnd), '');
    expect(formatList(const ['Bianca'], l10n.listAnd), 'Bianca');
    expect(
      formatList(const ['Ana Paula', 'Bianca'], l10n.listAnd),
      'Ana Paula e Bianca',
    );
    expect(
      formatList(const ['manhã', 'tarde', 'noite'], l10n.listOr),
      'manhã, tarde ou noite',
    );
  });
}
