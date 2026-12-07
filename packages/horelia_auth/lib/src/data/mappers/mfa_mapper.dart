import 'package:horelia_auth/src/domain/entities/mfa_factor.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Turns the MFA answers of Supabase Auth into the domain (ADR-0038).
abstract final class MfaMapper {
  /// The authenticator app factors among [factors]; any other kind (SMS,
  /// WebAuthn) is left out, since the beta only has the app. A status the
  /// Auth adds later counts as unconfirmed.
  static List<MfaFactor> toFactors(Iterable<Factor> factors) => [
    for (final factor in factors)
      if (factor.factorType == FactorType.totp)
        MfaFactor(
          id: factor.id,
          status: factor.status == FactorStatus.verified
              ? MfaFactorStatus.verified
              : MfaFactorStatus.unverified,
          createdAt: factor.createdAt.toUtc(),
          friendlyName: factor.friendlyName,
        ),
  ];

  /// The QR and key of a new authenticator app factor; null when the answer
  /// is not one.
  static MfaEnrollment? toEnrollment(AuthMFAEnrollResponse response) {
    final totp = response.totp;
    if (response.type != FactorType.totp || totp == null) return null;
    return MfaEnrollment(
      factorId: response.id,
      qrCode: totp.qrCode,
      secret: totp.secret,
      uri: totp.uri,
    );
  }

  /// The challenge, with its end in UTC.
  static MfaChallenge toChallenge(AuthMFAChallengeResponse response) =>
      MfaChallenge(id: response.id, expiresAt: response.expiresAt.toUtc());

  /// The refresh token of the session the `second-step` function answers
  /// (`{"session": {..., "refresh_token": ...}}`), or null when the answer
  /// has none.
  static String? refreshTokenOf(Object? data) {
    if (data is! Map) return null;
    final session = data['session'];
    if (session is! Map) return null;
    final token = session['refresh_token'];
    return token is String && token.isNotEmpty ? token : null;
  }
}
