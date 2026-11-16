import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

void main() {
  group('Money', () {
    test('is created from cents or from whole reais', () {
      expect(const Money.fromCents(14500).cents, 14500);
      expect(const Money.fromReais(145), const Money.fromCents(14500));
      expect(Money.zero.cents, 0);
    });

    test('adds, subtracts, multiplies and negates', () {
      const price = Money.fromCents(8500);
      const discount = Money.fromCents(1000);

      expect(price + discount, const Money.fromCents(9500));
      expect(price - discount, const Money.fromCents(7500));
      expect(price * 3, const Money.fromCents(25500));
      expect(-discount, const Money.fromCents(-1000));
    });

    test('sums a list, and an empty list is zero', () {
      expect(
        Money.sum(const [Money.fromCents(6000), Money.fromCents(8500)]),
        const Money.fromCents(14500),
      );
      expect(Money.sum(const []), Money.zero);
    });

    test('tells the sign', () {
      expect(Money.zero.isZero, isTrue);
      expect(Money.zero.isPositive, isFalse);
      expect(Money.zero.isNegative, isFalse);
      expect(const Money.fromCents(1).isPositive, isTrue);
      expect(const Money.fromCents(-1).isNegative, isTrue);
      expect(const Money.fromCents(-1).isZero, isFalse);
    });

    test('compares amounts', () {
      const low = Money.fromCents(4000);
      const high = Money.fromCents(14500);

      expect(low < high, isTrue);
      expect(low <= low, isTrue);
      expect(high > low, isTrue);
      expect(high >= high, isTrue);
      expect(high < low, isFalse);
      expect(low.compareTo(high), lessThan(0));
      expect([high, low]..sort(), [low, high]);
    });

    test('formats in reais with cents, as in the screens', () {
      const nbsp = ' ';

      expect(Money.zero.format(), 'R\$${nbsp}0,00');
      expect(const Money.fromCents(5).format(), 'R\$${nbsp}0,05');
      expect(const Money.fromCents(14500).format(), 'R\$${nbsp}145,00');
      expect(const Money.fromCents(123456).format(), 'R\$${nbsp}1.234,56');
      expect(
        const Money.fromCents(100000000).format(),
        'R\$${nbsp}1.000.000,00',
      );
      expect(const Money.fromCents(-12345).format(), '-R\$${nbsp}123,45');
    });

    test('equality, hash code and toString', () {
      expect(const Money.fromCents(10), const Money.fromCents(10));
      expect(
        const Money.fromCents(10).hashCode,
        const Money.fromCents(10).hashCode,
      );
      expect(const Money.fromCents(10), isNot(const Money.fromCents(11)));
      expect(const Money.fromCents(10).toString(), 'Money(10 cents)');
    });
  });
}
