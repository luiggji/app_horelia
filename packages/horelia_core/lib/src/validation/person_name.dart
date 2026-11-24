import 'package:horelia_core/src/failures/app_failure.dart';
import 'package:horelia_core/src/result/result.dart';
import 'package:meta/meta.dart';

/// A person's full name, as asked in the sign-up screen ("Nome completo").
///
/// Extra spaces are removed. At least two words are required, each with a
/// letter; accents, apostrophes, hyphens and dots are accepted.
@immutable
final class PersonName {
  const PersonName._(this.value);

  /// The field name used in [ValidationFailure].
  static const String field = 'name';

  /// The longest name accepted, the same limit as the database (FR-018).
  static const int maxLength = 120;

  static final RegExp _allowed = RegExp(
    r"^[\p{L}\p{M}'’.\- ]+$",
    unicode: true,
  );
  static final RegExp _letter = RegExp(r'\p{L}', unicode: true);
  static final RegExp _spaces = RegExp(r'\s+');

  /// Validates [input] and returns the cleaned name.
  static Result<PersonName> parse(String input) {
    final value = input.trim().replaceAll(_spaces, ' ');
    if (value.isEmpty) return _reject(ValidationReason.required);
    if (value.length > maxLength) return _reject(ValidationReason.tooLong);

    final words = value.split(' ');
    final allowed = _allowed.hasMatch(value) && words.every(_letter.hasMatch);
    if (!allowed) return _reject(ValidationReason.invalidCharacters);
    if (words.length < 2) return _reject(ValidationReason.fullNameRequired);

    return Success(PersonName._(value));
  }

  static Result<PersonName> _reject(ValidationReason reason) =>
      Failure(ValidationFailure(field: field, reason: reason));

  /// The cleaned full name.
  final String value;

  /// The first word, used in greetings.
  String get firstName => value.substring(0, value.indexOf(' '));

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PersonName && other.value == value;

  @override
  int get hashCode => value.hashCode;

  /// Hides the name, so it never reaches a log.
  @override
  String toString() => 'PersonName(***)';
}
