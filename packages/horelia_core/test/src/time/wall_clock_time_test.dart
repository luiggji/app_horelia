import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

WallClockTime _t(String value) => WallClockTime.parse(value).valueOrNull!;

void main() {
  group('WallClockTime.parse', () {
    test('reads HH:MM from 00:00 to 23:59', () {
      expect(_t('00:00'), const WallClockTime(0, 0));
      expect(_t('08:30'), const WallClockTime(8, 30));
      expect(_t(' 23:59 '), const WallClockTime(23, 59));
    });

    test('reads the HH:MM:SS of Postgres with zero seconds', () {
      expect(_t('18:00:00'), const WallClockTime(18, 0));
      expect(WallClockTime.parse('18:00:30').isFailure, isTrue);
    });

    test('refuses 24:00, minutes past 59 and other shapes', () {
      for (final value in ['24:00', '12:60', '8:00', '0800', '', 'ab:cd']) {
        expect(
          WallClockTime.parse(value).failureOrNull,
          const ValidationFailure(
            field: 'time',
            reason: ValidationReason.invalidFormat,
          ),
          reason: value,
        );
      }
    });
  });

  group('WallClockTime.parseEnd', () {
    test('reads 24:00 as the end of the day, and what parse reads', () {
      expect(
        WallClockTime.parseEnd('24:00').valueOrNull,
        WallClockTime.endOfDay,
      );
      expect(
        WallClockTime.parseEnd(' 24:00:00 ').valueOrNull,
        WallClockTime.endOfDay,
      );
      expect(WallClockTime.parseEnd('18:30').valueOrNull, _t('18:30'));
      expect(WallClockTime.endOfDay.value, '24:00');
      expect(WallClockTime.endOfDay.isEndOfDay, isTrue);
      expect(_t('23:59').isEndOfDay, isFalse);
      expect(WallClockTime.endOfDay.minutesOfDay, 24 * 60);
      expect(WallClockTime.endOfDay.isAfter(_t('23:59')), isTrue);
    });

    test('refuses any other hour 24', () {
      for (final value in ['24:01', '24:30', '25:00', '24:00:01']) {
        expect(
          WallClockTime.parseEnd(value).failureOrNull,
          isA<ValidationFailure>(),
          reason: value,
        );
      }
      // parse keeps 24:00 out: it is never a time alone.
      expect(WallClockTime.parse('24:00').isFailure, isTrue);
    });
  });

  test('compares by the minute of the day', () {
    expect(_t('08:00').isBefore(_t('08:01')), isTrue);
    expect(_t('18:00').isAfter(_t('09:00')), isTrue);
    expect(_t('09:00').compareTo(_t('09:00')), 0);
    expect(_t('09:00').hashCode, const WallClockTime(9, 0).hashCode);
    expect(_t('14:05').minutesOfDay, 845);
  });

  test('writes HH:MM with leading zeros', () {
    expect(const WallClockTime(8, 5).value, '08:05');
    expect(const WallClockTime(8, 5).toString(), '08:05');
  });

  group('WallClockRange', () {
    test('takes a range that ends after it starts', () {
      final range = WallClockRange.of(_t('08:00'), _t('12:30')).valueOrNull!;
      expect(range.duration, const Duration(hours: 4, minutes: 30));
      expect(range.toString(), '08:00–12:30');
      expect(range, WallClockRange.of(_t('08:00'), _t('12:30')).valueOrNull);
      expect(
        range.hashCode,
        WallClockRange.of(_t('08:00'), _t('12:30')).valueOrNull!.hashCode,
      );
    });

    test('refuses an inverted, an empty and a past-midnight range', () {
      // 22:00 to 02:00 would cross midnight: the end is before the start.
      for (final (start, end) in [
        ('12:00', '08:00'),
        ('09:00', '09:00'),
        ('22:00', '02:00'),
      ]) {
        expect(
          WallClockRange.of(_t(start), _t(end)).failureOrNull,
          isA<ValidationFailure>(),
        );
      }
    });

    test('ends at midnight with 24:00, never starts there', () {
      final range = WallClockRange.of(
        _t('18:00'),
        WallClockTime.endOfDay,
      ).valueOrNull!;
      expect(range.duration, const Duration(hours: 6));
      expect(range.toString(), '18:00–24:00');
      expect(
        range.contains(
          WallClockRange.of(_t('20:00'), WallClockTime.endOfDay).valueOrNull!,
        ),
        isTrue,
      );
      expect(
        WallClockRange.of(
          WallClockTime.endOfDay,
          WallClockTime.endOfDay,
        ).isFailure,
        isTrue,
      );
    });

    test('knows overlap and containment', () {
      WallClockRange r(String a, String b) =>
          WallClockRange.of(_t(a), _t(b)).valueOrNull!;
      expect(r('08:00', '12:00').overlaps(r('11:00', '14:00')), isTrue);
      expect(r('08:00', '12:00').overlaps(r('12:00', '14:00')), isFalse);
      expect(r('08:00', '18:00').contains(r('09:00', '18:00')), isTrue);
      expect(r('08:00', '14:00').contains(r('09:00', '18:00')), isFalse);
    });
  });
}
