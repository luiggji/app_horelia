import 'package:meta/meta.dart';

/// An amount in Brazilian reais, stored as whole cents.
///
/// Money is never a `double` (CLAUDE.md, section 6). The database keeps the
/// same value in `bigint` `*_cents` columns.
@immutable
final class Money implements Comparable<Money> {
  /// Creates an amount of [cents]. Negative values are allowed for discounts
  /// and refunds.
  const Money.fromCents(this.cents);

  /// Creates an amount of whole [reais].
  const Money.fromReais(int reais) : cents = reais * 100;

  /// Zero reais.
  static const Money zero = Money.fromCents(0);

  /// Adds up [amounts]; an empty list is [zero].
  static Money sum(Iterable<Money> amounts) =>
      amounts.fold(zero, (total, amount) => total + amount);

  /// The amount in cents.
  final int cents;

  /// Whether the amount is zero.
  bool get isZero => cents == 0;

  /// Whether the amount is below zero.
  bool get isNegative => cents < 0;

  /// Whether the amount is above zero.
  bool get isPositive => cents > 0;

  /// The sum of both amounts.
  Money operator +(Money other) => Money.fromCents(cents + other.cents);

  /// The difference between both amounts.
  Money operator -(Money other) => Money.fromCents(cents - other.cents);

  /// The amount multiplied by a whole [quantity].
  Money operator *(int quantity) => Money.fromCents(cents * quantity);

  /// The amount with the opposite sign.
  Money operator -() => Money.fromCents(-cents);

  /// Whether this amount is smaller than [other].
  bool operator <(Money other) => cents < other.cents;

  /// Whether this amount is smaller than or equal to [other].
  bool operator <=(Money other) => cents <= other.cents;

  /// Whether this amount is greater than [other].
  bool operator >(Money other) => cents > other.cents;

  /// Whether this amount is greater than or equal to [other].
  bool operator >=(Money other) => cents >= other.cents;

  @override
  int compareTo(Money other) => cents.compareTo(other.cents);

  /// Brazilian format with the cents, as in the screens: `R$ 1.234,56`.
  ///
  /// A no-break space separates the symbol from the number, as the `intl`
  /// package does, so the value never breaks across lines.
  String format() {
    final absolute = cents.abs();
    final reais = (absolute ~/ 100).toString();
    final centavos = (absolute % 100).toString().padLeft(2, '0');

    final grouped = StringBuffer();
    for (var i = 0; i < reais.length; i++) {
      if (i > 0 && (reais.length - i) % 3 == 0) grouped.write('.');
      grouped.write(reais[i]);
    }

    final sign = isNegative ? '-' : '';
    return '${sign}R\$ $grouped,$centavos';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Money && other.cents == cents;

  @override
  int get hashCode => cents.hashCode;

  @override
  String toString() => 'Money($cents cents)';
}
