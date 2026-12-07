import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/security/domain/entities/second_step.dart';

/// Reads the answers of `second-step` and `create_recovery_codes`.
abstract final class SecondStepMapper {
  /// The session inside `200 {session}`.
  static Object sessionOf(Object? json) {
    if (json is Map && json['session'] is Map) return json['session'] as Map;
    throw const FormatException('second-step verify');
  }

  /// The 10 codes.
  static RecoveryCodes codesOf(Object? json) {
    if (json is! List || json.isEmpty) {
      throw const FormatException('create_recovery_codes');
    }
    return RecoveryCodes([for (final code in json) '$code']);
  }

  /// The `409 {code, locked_until}` of the function as a conflict with the
  /// end of the lock in [ConflictFailure.detail].
  static AppFailure refusalOf(AppFailure failure, Object? details) {
    if (failure is! ConflictFailure || details is! Map) return failure;
    final code = details['code'];
    final until = details['locked_until'];
    return ConflictFailure(
      code: code is String ? code : failure.code,
      detail: until is String ? until : null,
      cause: failure.cause,
      stackTrace: failure.stackTrace,
    );
  }

  /// When the lock ends (UTC), from a refusal; null when not locked.
  static DateTime? lockedUntil(AppFailure failure) => switch (failure) {
    ConflictFailure(
      code: ConflictCodes.secondStepLocked,
      :final String detail,
    ) =>
      DateTime.tryParse(detail)?.toUtc(),
    _ => null,
  };
}
