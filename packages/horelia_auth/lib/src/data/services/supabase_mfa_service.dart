import 'package:horelia_auth/src/data/mappers/mfa_mapper.dart';
import 'package:horelia_auth/src/domain/entities/mfa_factor.dart';
import 'package:horelia_auth/src/domain/services/mfa_service.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [MfaService] on the MFA of Supabase Auth (ADR-0038). Every call goes
/// through `guardSupabase`; no rule here.
class SupabaseMfaService implements MfaService {
  /// Creates the service over Supabase Auth.
  SupabaseMfaService(this._auth);

  final GoTrueClient _auth;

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

  @override
  Future<Result<void>> verify({
    required String factorId,
    required String challengeId,
    required String code,
  }) => guardSupabase(() async {
    await _auth.mfa.verify(
      factorId: factorId,
      challengeId: challengeId,
      code: code,
    );
  });

  @override
  Future<Result<List<MfaFactor>>> factors() => guardSupabase(
    () async => MfaMapper.toFactors((await _auth.mfa.listFactors()).all),
  );

  @override
  Future<Result<void>> unenroll(String factorId) => guardSupabase(() async {
    await _auth.mfa.unenroll(factorId);
  });
}
