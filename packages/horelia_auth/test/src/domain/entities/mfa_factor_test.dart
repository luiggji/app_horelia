import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/src/domain/entities/mfa_factor.dart';

void main() {
  final created = DateTime.utc(2026, 12, 7);

  test('a factor compares by value and never prints its id', () {
    final factor = MfaFactor(
      id: 'factor-1',
      status: MfaFactorStatus.verified,
      createdAt: created,
    );

    expect(
      factor,
      MfaFactor(
        id: 'factor-1',
        status: MfaFactorStatus.verified,
        createdAt: created,
      ),
    );
    expect(factor.hashCode, isA<int>());
    expect(factor.isVerified, isTrue);
    expect(factor.toString(), isNot(contains('factor-1')));
    expect(
      MfaFactor(
        id: 'factor-1',
        status: MfaFactorStatus.unverified,
        createdAt: created,
      ).isVerified,
      isFalse,
    );
  });

  test('an enrollment never prints the key nor the QR', () {
    const enrollment = MfaEnrollment(
      factorId: 'factor-1',
      qrCode: 'data:image/svg+xml;utf-8,<svg/>',
      secret: 'JBSWY3DPEHPK3PXP',
      uri: 'otpauth://totp/Horelia',
    );

    expect(
      enrollment,
      const MfaEnrollment(
        factorId: 'factor-1',
        qrCode: 'data:image/svg+xml;utf-8,<svg/>',
        secret: 'JBSWY3DPEHPK3PXP',
        uri: 'otpauth://totp/Horelia',
      ),
    );
    expect(enrollment.hashCode, isA<int>());
    expect(enrollment.toString(), isNot(contains('JBSWY3DPEHPK3PXP')));
  });

  test('a challenge compares by value and never prints its id', () {
    final challenge = MfaChallenge(id: 'challenge-1', expiresAt: created);

    expect(challenge, MfaChallenge(id: 'challenge-1', expiresAt: created));
    expect(challenge.hashCode, isA<int>());
    expect(challenge.toString(), isNot(contains('challenge-1')));
  });
}
