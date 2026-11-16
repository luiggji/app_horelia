import 'package:horelia_core/src/failures/app_failure.dart';
import 'package:horelia_core/src/result/result.dart';
import 'package:meta/meta.dart';

/// A CPF, the individual taxpayer number, used when an establishment signs up
/// without a CNPJ.
///
/// Accepts the number with or without dots and dash, and checks both check
/// digits. Numbers made of a single repeated digit are rejected.
@immutable
final class Cpf {
  const Cpf._(this.value);

  /// The field name used in [ValidationFailure].
  static const String field = 'cpf';

  static final RegExp _separators = RegExp(r'[\s.\-]');
  static final RegExp _digits = RegExp(r'^\d+$');

  /// Validates [input] and returns the 11 digits.
  static Result<Cpf> parse(String input) {
    final value = input.replaceAll(_separators, '');
    if (value.isEmpty) return _reject(ValidationReason.required);
    if (!_digits.hasMatch(value)) {
      return _reject(ValidationReason.invalidCharacters);
    }
    if (value.length != 11) return _reject(ValidationReason.invalidLength);

    final digits = value.split('').map(int.parse).toList();
    final repeated = digits.every((digit) => digit == digits.first);
    if (repeated ||
        _checkDigit(digits, 9) != digits[9] ||
        _checkDigit(digits, 10) != digits[10]) {
      return _reject(ValidationReason.invalidCheckDigits);
    }

    return Success(Cpf._(value));
  }

  /// The check digit for the first [length] digits.
  static int _checkDigit(List<int> digits, int length) {
    var sum = 0;
    for (var i = 0; i < length; i++) {
      sum += digits[i] * (length + 1 - i);
    }
    final remainder = sum * 10 % 11;
    return remainder == 10 ? 0 : remainder;
  }

  static Result<Cpf> _reject(ValidationReason reason) =>
      Failure(ValidationFailure(field: field, reason: reason));

  /// The 11 digits, without formatting.
  final String value;

  /// Display format: `529.982.247-25`.
  String get formatted =>
      '${value.substring(0, 3)}.${value.substring(3, 6)}.'
      '${value.substring(6, 9)}-${value.substring(9)}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Cpf && other.value == value;

  @override
  int get hashCode => value.hashCode;

  /// Hides the number, so it never reaches a log.
  @override
  String toString() => 'Cpf(***)';
}
