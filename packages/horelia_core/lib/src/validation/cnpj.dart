import 'package:horelia_core/src/failures/app_failure.dart';
import 'package:horelia_core/src/result/result.dart';
import 'package:meta/meta.dart';

/// A CNPJ, the company taxpayer number, used when an establishment signs up.
///
/// Since July 2026 the Receita Federal also issues alphanumeric CNPJs: the
/// first 12 characters can be letters or digits, and the last two are always
/// check digits. Both kinds are accepted, with or without dots, slash and
/// dash, in any letter case.
@immutable
final class Cnpj {
  const Cnpj._(this.value);

  /// The field name used in [ValidationFailure].
  static const String field = 'cnpj';

  static const List<int> _firstWeights = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  static const List<int> _secondWeights = [
    6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2, //
  ];

  static final RegExp _separators = RegExp(r'[\s./\-]');
  static final RegExp _characters = RegExp(r'^[0-9A-Z]+$');
  static final RegExp _shape = RegExp(r'^[0-9A-Z]{12}[0-9]{2}$');

  /// Validates [input] and returns the 14 characters, in upper case.
  static Result<Cnpj> parse(String input) {
    final value = input.toUpperCase().replaceAll(_separators, '');
    if (value.isEmpty) return _reject(ValidationReason.required);
    if (!_characters.hasMatch(value)) {
      return _reject(ValidationReason.invalidCharacters);
    }
    if (value.length != 14) return _reject(ValidationReason.invalidLength);
    if (!_shape.hasMatch(value)) return _reject(ValidationReason.invalidFormat);

    // Each character counts as its ASCII code minus 48: digits keep their
    // value and letters go from A = 17 to Z = 42 (Receita Federal rule).
    final values = value.codeUnits.map((unit) => unit - 48).toList();
    final repeated = values.every((v) => v == values.first);
    if (repeated ||
        _checkDigit(values, _firstWeights) != values[12] ||
        _checkDigit(values, _secondWeights) != values[13]) {
      return _reject(ValidationReason.invalidCheckDigits);
    }

    return Success(Cnpj._(value));
  }

  static int _checkDigit(List<int> values, List<int> weights) {
    var sum = 0;
    for (var i = 0; i < weights.length; i++) {
      sum += values[i] * weights[i];
    }
    final remainder = sum % 11;
    return remainder < 2 ? 0 : 11 - remainder;
  }

  static Result<Cnpj> _reject(ValidationReason reason) =>
      Failure(ValidationFailure(field: field, reason: reason));

  /// The 14 characters, without formatting.
  final String value;

  /// Whether the CNPJ has letters (issued from July 2026).
  bool get isAlphanumeric => value.codeUnits.any((unit) => unit > 57);

  /// Display format: `12.ABC.345/01DE-35`.
  String get formatted =>
      '${value.substring(0, 2)}.${value.substring(2, 5)}.'
      '${value.substring(5, 8)}/${value.substring(8, 12)}-'
      '${value.substring(12)}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Cnpj && other.value == value;

  @override
  int get hashCode => value.hashCode;

  /// Hides the number, so it never reaches a log.
  @override
  String toString() => 'Cnpj(***)';
}
