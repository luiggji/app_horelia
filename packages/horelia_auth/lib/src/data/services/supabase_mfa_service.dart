import 'package:horelia_auth/src/data/mappers/mfa_mapper.dart';
import 'package:horelia_auth/src/domain/entities/mfa_factor.dart';
import 'package:horelia_auth/src/domain/services/mfa_service.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [MfaService] on the MFA of Supabase Auth (ADR-0038). Every call goes
/// through `guardSupabase`; no rule here.
///
/// The code is checked by the `second-step` function, never by Auth
/// directly: the function keeps the lock of five wrong codes (FR-025) and
/// marks the session in the database, without which the salon refuses an
/// `aal2` session (finding M1 of the security review of spec 010).
class SupabaseMfaService implements MfaService {
  /// Creates the service over Supabase Auth and, for the code check, the
  /// [functions] of the same client (by default, those of
  /// `Supabase.instance`).
  SupabaseMfaService(this._auth, {FunctionsClient? functions})
    : _functionsOverride = functions;

  final GoTrueClient _auth;
  final FunctionsClient? _functionsOverride;

  FunctionsClient get _functions =>
      _functionsOverride ?? Supabase.instance.client.functions;

  /// The route of the `second-step` function that checks an app code.
  static const String verifyFunction = 'second-step/verify';

  @override
  Future<Result<MfaEnrollment>> enroll({String? friendlyName}) =>
      guardSupabase(() async {
        final response = await _auth.mfa.enroll(friendlyName: friendlyName);
        final enrollment = MfaMapper.toEnrollment(response);
        if (enrollment == null) {
          throw const FormatException('not an authenticator app factor');
        }
        return enrollment;
      });

  @override
  Future<Result<MfaChallenge>> challenge(String factorId) => guardSupabase(
    () async =>
        MfaMapper.toChallenge(await _auth.mfa.challenge(factorId: factorId)),
  );

  /// The function opens its own challenge, so [challengeId] is not sent:
  /// a challenge from [challenge] simply expires.
  @override
  Future<Result<void>> verify({
    required String factorId,
    required String challengeId,
    required String code,
  }) => guardSupabase(() async {
    final response = await _functions.invoke(
      verifyFunction,
      body: {'factor_id': factorId, 'code': code},
    );
    final refreshToken = MfaMapper.refreshTokenOf(response.data);
    if (refreshToken == null) {
      throw const FormatException('no session in the second-step answer');
    }
    // The answer is the same session at aal2: the app takes it, so its
    // token carries the second level from the next call on.
    await _auth.setSession(refreshToken);
  }).then(_wrongCodeAsValidation);

  /// A wrong code (`second_step_invalid` of the function) is the validation
  /// of the code, as the interface says.
  static Result<void> _wrongCodeAsValidation(
    Result<void> result,
  ) => switch (result) {
    Failure(failure: ConflictFailure(code: ConflictCodes.secondStepInvalid)) =>
      const Failure(
        ValidationFailure(field: 'code', reason: ValidationReason.invalidCode),
      ),
    _ => result,
  };

  @override
  Future<Result<List<MfaFactor>>> factors() => guardSupabase(
    () async => MfaMapper.toFactors((await _auth.mfa.listFactors()).all),
  );

  @override
  Future<Result<void>> unenroll(String factorId) => guardSupabase(() async {
    await _auth.mfa.unenroll(factorId);
  });
}
