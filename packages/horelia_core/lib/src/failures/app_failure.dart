import 'package:meta/meta.dart';

/// Why a value was rejected by a validator.
///
/// The interface maps each reason to a message through `AppLocalizations`,
/// so no user-facing text lives here.
enum ValidationReason {
  /// Nothing was typed.
  required,

  /// Shorter than the minimum length.
  tooShort,

  /// Longer than the maximum length.
  tooLong,

  /// A full name was expected, but only one word was given.
  fullNameRequired,

  /// Contains characters that are not allowed.
  invalidCharacters,

  /// Does not have the expected shape.
  invalidFormat,

  /// Has the wrong number of digits.
  invalidLength,

  /// The phone area code (DDD) does not exist in Brazil.
  unknownAreaCode,

  /// A landline was given where a mobile number is required.
  notMobile,

  /// The check digits of a CPF or CNPJ do not match.
  invalidCheckDigits,

  /// The IANA time zone name is unknown.
  unknownTimeZone,

  /// The sign-in code is wrong or has expired.
  invalidCode,
}

/// Known values of [ConflictFailure.code].
///
/// Business rules refused by a database function (RPC) arrive with their own
/// code, written in the function (ADR-0019), such as `outside_booking_window`.
abstract final class ConflictCodes {
  /// The time slot was taken a moment before (agenda exclusion, ADR-0006).
  static const String slotUnavailable = 'slot_unavailable';

  /// The record already exists (unique constraint).
  static const String alreadyExists = 'already_exists';

  /// A record this one points to does not exist anymore (foreign key).
  static const String missingReference = 'missing_reference';

  /// Too many attempts in a short time, such as asking for the sign-in code.
  static const String rateLimited = 'rate_limited';
}

/// A typed failure returned inside a `Result` instead of throwing.
///
/// Repositories translate exceptions (network, Supabase, parsing) into one of
/// these subtypes. [cause] and [stackTrace] keep the original error for
/// logging and are not part of equality. `toString` never includes user data.
@immutable
sealed class AppFailure {
  /// Creates a failure, optionally keeping the original error.
  const AppFailure({this.cause, this.stackTrace});

  /// The original error, for logging only.
  final Object? cause;

  /// Where the original error was thrown, for logging only.
  final StackTrace? stackTrace;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other.runtimeType == runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => switch (this) {
    NetworkFailure() => 'NetworkFailure',
    UnauthenticatedFailure() => 'UnauthenticatedFailure',
    PermissionFailure() => 'PermissionFailure',
    NotFoundFailure() => 'NotFoundFailure',
    ConflictFailure(:final code) => 'ConflictFailure($code)',
    ValidationFailure(:final field, :final reason) =>
      'ValidationFailure($field: ${reason.name})',
    ServerFailure(:final code) => 'ServerFailure($code)',
    UnexpectedFailure() => 'UnexpectedFailure',
  };
}

/// No connection, or the request timed out.
final class NetworkFailure extends AppFailure {
  /// Creates a network failure.
  const NetworkFailure({super.cause, super.stackTrace});
}

/// There is no session, or it expired: the person needs to sign in.
final class UnauthenticatedFailure extends AppFailure {
  /// Creates an unauthenticated failure.
  const UnauthenticatedFailure({super.cause, super.stackTrace});
}

/// Signed in, but not allowed to do this (for example, blocked by RLS).
final class PermissionFailure extends AppFailure {
  /// Creates a permission failure.
  const PermissionFailure({super.cause, super.stackTrace});
}

/// The requested record does not exist or is not visible.
final class NotFoundFailure extends AppFailure {
  /// Creates a not found failure.
  const NotFoundFailure({super.cause, super.stackTrace});
}

/// The action conflicts with the current state, such as a time slot that was
/// just taken.
final class ConflictFailure extends AppFailure {
  /// Creates a conflict failure. [code] names the specific conflict, for
  /// example `slot_unavailable`.
  const ConflictFailure({this.code, super.cause, super.stackTrace});

  /// Machine-readable name of the conflict, when known.
  final String? code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ConflictFailure && other.code == code;

  @override
  int get hashCode => Object.hash(runtimeType, code);
}

/// A value typed by the person was rejected.
final class ValidationFailure extends AppFailure {
  /// Creates a validation failure for [field].
  const ValidationFailure({
    required this.field,
    required this.reason,
    super.cause,
    super.stackTrace,
  });

  /// Name of the rejected field, such as `phone` or `email`.
  final String field;

  /// Why the value was rejected.
  final ValidationReason reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ValidationFailure &&
          other.field == field &&
          other.reason == reason;

  @override
  int get hashCode => Object.hash(runtimeType, field, reason);
}

/// The server answered with an error that has no more specific type.
final class ServerFailure extends AppFailure {
  /// Creates a server failure. [code] keeps the HTTP status or the Postgres
  /// error code, when known.
  const ServerFailure({this.code, super.cause, super.stackTrace});

  /// HTTP status or Postgres error code, when known.
  final String? code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ServerFailure && other.code == code;

  @override
  int get hashCode => Object.hash(runtimeType, code);
}

/// Anything that was not expected: usually a bug.
final class UnexpectedFailure extends AppFailure {
  /// Creates an unexpected failure.
  const UnexpectedFailure({super.cause, super.stackTrace});
}
