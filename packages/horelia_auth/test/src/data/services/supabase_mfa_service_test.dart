import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/src/data/services/supabase_mfa_service.dart';
import 'package:horelia_auth/src/domain/entities/mfa_factor.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/fake_supabase.dart';

Map<String, Object?> _factor(String id, String type, String status) => {
  'id': id,
  'friendly_name': 'Celular',
  'factor_type': type,
  'status': status,
  'created_at': '2026-12-07T12:00:00Z',
  'updated_at': '2026-12-07T12:00:00Z',
};

void main() {
  late FakeSupabase server;
  late SupabaseMfaService service;

  setUp(() async {
    server = FakeSupabase();
    service = SupabaseMfaService(server.client.auth);
    server.respond = (_) async => json200(sessionJson());
    await server.client.auth.verifyOTP(
      email: fakeEmail,
      token: '123456',
      type: OtpType.email,
    );
  });

  test('enrolls an authenticator app with its QR and key', () async {
    server.respond = (_) async => json200({
      'id': 'factor-1',
      'type': 'totp',
      'totp': {
        'qr_code': '<svg/>',
        'secret': 'JBSWY3DPEHPK3PXP',
        'uri': 'otpauth://totp/Horelia',
      },
    });

    final result = await service.enroll(friendlyName: 'Celular');

    expect(server.last.url.path, '/auth/v1/factors');
    expect(server.lastBody['factor_type'], 'totp');
    expect(server.lastBody['friendly_name'], 'Celular');
    expect(
      result,
      const Success(
        MfaEnrollment(
          factorId: 'factor-1',
          qrCode: 'data:image/svg+xml;utf-8,<svg/>',
          secret: 'JBSWY3DPEHPK3PXP',
          uri: 'otpauth://totp/Horelia',
        ),
      ),
    );
  });

  test('an enrollment that is not an app factor is unexpected', () async {
    server.respond = (_) async => json200({'id': 'factor-1', 'type': 'totp'});

    expect((await service.enroll()).failureOrNull, isA<UnexpectedFailure>());
  });

  test('opens a challenge, with its end in UTC', () async {
    server.respond = (_) async =>
        json200({'id': 'challenge-1', 'expires_at': 4102444800});

    final result = await service.challenge('factor-1');

    expect(server.last.url.path, '/auth/v1/factors/factor-1/challenge');
    expect(
      result,
      Success(MfaChallenge(id: 'challenge-1', expiresAt: DateTime.utc(2100))),
    );
    expect(result.valueOrNull!.expiresAt.isUtc, isTrue);
  });

  test('answers the challenge and keeps the new session', () async {
    server.respond = (_) async => json200(sessionJson());

    final result = await service.verify(
      factorId: 'factor-1',
      challengeId: 'challenge-1',
      code: '654321',
    );

    expect(result, const Success<void>(null));
    expect(server.last.url.path, '/auth/v1/factors/factor-1/verify');
    expect(server.lastBody, {'challenge_id': 'challenge-1', 'code': '654321'});
  });

  test('a wrong code of the app is a validation of the code', () async {
    server.respond = (_) async => authError(422, 'mfa_verification_failed');

    expect(
      await service.verify(
        factorId: 'factor-1',
        challengeId: 'challenge-1',
        code: '000000',
      ),
      const Failure<void>(
        ValidationFailure(field: 'code', reason: ValidationReason.invalidCode),
      ),
    );
  });

  test('lists only the app factors, confirmed or not', () async {
    server.respond = (_) async => json200(
      sessionJson(
        user: {
          ...userJson(),
          'factors': [
            _factor('factor-1', 'totp', 'verified'),
            _factor('factor-2', 'totp', 'unverified'),
            _factor('factor-3', 'phone', 'verified'),
          ],
        },
      ),
    );

    final result = await service.factors();

    expect(server.last.url.path, '/auth/v1/token');
    expect(result.valueOrNull, [
      MfaFactor(
        id: 'factor-1',
        status: MfaFactorStatus.verified,
        createdAt: DateTime.utc(2026, 12, 7, 12),
        friendlyName: 'Celular',
      ),
      MfaFactor(
        id: 'factor-2',
        status: MfaFactorStatus.unverified,
        createdAt: DateTime.utc(2026, 12, 7, 12),
        friendlyName: 'Celular',
      ),
    ]);
  });

  test('removes a factor', () async {
    server.respond = (_) async => json200({'id': 'factor-2'});

    expect(await service.unenroll('factor-2'), const Success<void>(null));
    expect(server.last.method, 'DELETE');
    expect(server.last.url.path, '/auth/v1/factors/factor-2');
  });

  test('no connection comes as a network failure', () async {
    server.respond = (_) async => throw http.ClientException('offline');

    expect(
      (await service.challenge('factor-1')).failureOrNull,
      isA<NetworkFailure>(),
    );
  });
}
