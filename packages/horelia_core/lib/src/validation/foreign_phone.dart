import 'package:horelia_core/src/failures/app_failure.dart';
import 'package:horelia_core/src/result/result.dart';
import 'package:horelia_core/src/validation/brazilian_mobile_phone.dart';
import 'package:meta/meta.dart';

/// A phone number of another country, the "outro país" entry next to
/// [BrazilianMobilePhone] (spec 008, R18).
///
/// Only the E.164 shape is checked (`^\+[1-9][0-9]{7,14}$`): a plus sign, the
/// country code and up to 15 digits. Spaces, dots, hyphens and parentheses
/// typed between the digits are ignored. A Brazilian number (`+55`) is
/// refused here, because it goes through [BrazilianMobilePhone].
@immutable
final class ForeignPhone {
  const ForeignPhone._(this.e164);

  /// The field name used in [ValidationFailure], the same as the Brazilian
  /// entry.
  static const String field = 'phone';

  static final RegExp _formatting = RegExp(r'[\s.()\-]');
  static final RegExp _e164 = RegExp(r'^\+[1-9][0-9]{7,14}$');

  /// Validates [input] and returns the number in the E.164 format.
  static Result<ForeignPhone> parse(String input) {
    final value = input.replaceAll(_formatting, '');
    if (value.isEmpty) return _reject(ValidationReason.required);
    if (!_e164.hasMatch(value) || value.startsWith('+55')) {
      return _reject(ValidationReason.invalidFormat);
    }
    return Success(ForeignPhone._(value));
  }

  static Result<ForeignPhone> _reject(ValidationReason reason) =>
      Failure(ValidationFailure(field: field, reason: reason));

  /// International format, as stored and sent to WhatsApp: `+351912345678`.
  final String e164;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ForeignPhone && other.e164 == e164;

  @override
  int get hashCode => e164.hashCode;

  /// Hides the number, so it never reaches a log.
  @override
  String toString() => 'ForeignPhone(***)';
}
