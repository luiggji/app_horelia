import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

void main() {
  group('readMoneyCents', () {
    test(r'reads reais with a comma, a dot, R$ and thousands', () {
      expect(readMoneyCents('120,00'), 12000);
      expect(readMoneyCents(r'R$ 1.200,50'), 120050);
      expect(readMoneyCents('89.9'), 8990);
      expect(readMoneyCents('1.200'), 120000);
      expect(readMoneyCents(45), 4500);
      expect(readMoneyCents(59.9), 5990);
      expect(readMoneyCents(null), isNull);
      expect(readMoneyCents('  '), isNull);
    });

    test('refuses what is not a price', () {
      expect(
        () => readMoneyCents('cem'),
        throwsA(
          isA<CellError>().having((e) => e.code, 'code', 'invalid_price'),
        ),
      );
      expect(() => readMoneyCents(-1), throwsA(isA<CellError>()));
    });
  });

  group('readDurationMinutes', () {
    test('reads minutes, 1h30, 1h, 1:30 and a time cell', () {
      expect(readDurationMinutes('90'), 90);
      expect(readDurationMinutes('90 min'), 90);
      expect(readDurationMinutes('1h30'), 90);
      expect(readDurationMinutes('1h'), 60);
      expect(readDurationMinutes('2h 15min'), 135);
      expect(readDurationMinutes('1:30'), 90);
      expect(readDurationMinutes(45), 45);
      expect(readDurationMinutes(const Duration(hours: 1, minutes: 15)), 75);
    });

    test('refuses a broken duration', () {
      for (final value in ['1h75', 'uma hora', 1.5]) {
        expect(
          () => readDurationMinutes(value),
          throwsA(
            isA<CellError>().having((e) => e.code, 'code', 'invalid_duration'),
          ),
        );
      }
    });
  });

  group('readTime', () {
    test('reads 9:00 and 09:00 the same, 9h, 24:00 and time cells', () {
      expect(readTime('9:00'), '09:00');
      expect(readTime('09:00'), '09:00');
      expect(readTime('9h'), '09:00');
      expect(readTime('9h30'), '09:30');
      expect(readTime('24:00'), '24:00');
      expect(readTime(const Duration(hours: 13, minutes: 5)), '13:05');
      expect(readTime(0.375), '09:00');
    });

    test('refuses an hour that does not exist', () {
      for (final value in ['25:00', '9:60', '24:30', 'meio-dia']) {
        expect(() => readTime(value), throwsA(isA<CellError>()));
      }
    });
  });

  test('readDate reads Brazilian, ISO and date cells, and refuses 31/02', () {
    expect(readDate('25/12/2026'), const SheetDate(2026, 12, 25));
    expect(readDate('4/1/27'), const SheetDate(2027, 1, 4));
    expect(readDate('2027-01-04')?.iso, '2027-01-04');
    expect(readDate(const SheetDate(2026, 11, 20))?.iso, '2026-11-20');
    expect(readDate(46000)?.iso, '2025-12-09');
    expect(() => readDate('31/02/2026'), throwsA(isA<CellError>()));
  });

  test('readYesNo, readList, readChoice and readPhone', () {
    expect(readYesNo('Sim'), isTrue);
    expect(readYesNo('não'), isFalse);
    expect(readYesNo(null), isNull);
    expect(() => readYesNo('talvez'), throwsA(isA<CellError>()));
    expect(readList('S01, S02;S03 ,'), ['S01', 'S02', 'S03']);
    expect(readChoice('Sob Avaliação', priceModes, 'x'), 'on_evaluation');
    expect(
      () => readChoice('grátis', priceModes, 'x'),
      throwsA(isA<CellError>()),
    );
    expect(readPhone('(43) 90000-0011'), '+5543900000011');
    expect(readPhone('+55 43 90000-0013'), '+5543900000013');
    expect(readPhone('123'), '123');
  });

  test('readText, readInt, readDecimal and fold', () {
    expect(readText(12), '12');
    expect(readText(12.0), '12');
    expect(readInt('10'), 10);
    expect(() => readInt('dez'), throwsA(isA<CellError>()));
    expect(readDecimal('-23,2958'), -23.2958);
    expect(fold('  Depilação   (CERA) '), 'depilacao (cera)');
    expect(columnKey('Endereço web'), 'endereco_web');
  });

  test(
    'readableAccent keeps a color that reads and darkens one that does not',
    () {
      expect(readableAccent('#B63B64'), '#B63B64');
      expect(readableAccent('#6b3b52'), '#6B3B52');
      final darker = readableAccent('#C9A1D9')!;
      expect(darker, isNot('#C9A1D9'));
      expect(darker, matches(RegExp(r'^#[0-9A-F]{6}$')));
      expect(readableAccent('rosa'), isNull);
    },
  );
}
