import 'package:horelia_core/src/failures/app_failure.dart';
import 'package:horelia_core/src/result/result.dart';
import 'package:meta/meta.dart';

/// An e-mail address, used for the sign-in code.
///
/// The check is practical, not the full RFC: one `@`, a local part with the
/// usual characters and a domain with a top-level name of two or more letters.
/// The address is trimmed and lowercased, as Supabase Auth stores it.
@immutable
final class EmailAddress {
  const EmailAddress._(this.value);

  /// The field name used in [ValidationFailure].
  static const String field = 'email';

  /// The longest address accepted.
  static const int maxLength = 254;

  /// The longest part before the `@`.
  static const int maxLocalLength = 64;

  static final RegExp _pattern = RegExp(
    r"^[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*"
    r'@(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$',
  );

  /// Validates [input] and returns the normalized address.
  static Result<EmailAddress> parse(String input) {
    final value = input.trim().toLowerCase();
    if (value.isEmpty) return _reject(ValidationReason.required);

    final at = value.indexOf('@');
    if (value.length > maxLength || at > maxLocalLength) {
      return _reject(ValidationReason.tooLong);
    }
    if (!_pattern.hasMatch(value)) {
      return _reject(ValidationReason.invalidFormat);
    }

    return Success(EmailAddress._(value));
  }

  static Result<EmailAddress> _reject(ValidationReason reason) =>
      Failure(ValidationFailure(field: field, reason: reason));

  /// The normalized address.
  final String value;

  /// The part after the `@`.
  String get domain => value.substring(value.indexOf('@') + 1);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is EmailAddress && other.value == value;

  @override
  int get hashCode => value.hashCode;

  /// Hides the address, so it never reaches a log.
  @override
  String toString() => 'EmailAddress(***)';
}
