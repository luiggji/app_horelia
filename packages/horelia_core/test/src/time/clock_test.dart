import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

void main() {
  group('SystemClock', () {
    test('returns the current instant in UTC', () {
      final before = DateTime.now().toUtc();
      final now = const SystemClock().nowUtc();
      final after = DateTime.now().toUtc();

      expect(now.isUtc, isTrue);
      expect(now.isBefore(before), isFalse);
      expect(now.isAfter(after), isFalse);
    });
  });

  group('FixedClock', () {
    test('always returns the same instant, converted to UTC', () {
      final local = DateTime(2026, 11, 16, 9);
      final clock = FixedClock(local);

      expect(clock.nowUtc(), local.toUtc());
      expect(clock.nowUtc().isUtc, isTrue);
      expect(clock.nowUtc(), clock.nowUtc());
    });
  });
}
