import 'dart:convert';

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
    service = SupabaseMfaService(
      server.client.auth,
      functions: server.client.functions,
    );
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

  test('checks the code through the second-step function, never Auth directly, '
      'and takes the aal2 session it answers', () async {
    final aal2 = _aal2Session();
    server.respond = (request) async => switch (request.url.path) {
      '/functions/v1/second-step/verify' => json200({
        'session': {...aal2, 'refresh_token': 'refresh-aal2'},
      }),
      '/auth/v1/token' => json200(aal2),
      _ => authError(500, 'unexpected_path'),
    };

    final result = await service.verify(
      factorId: 'factor-1',
      challengeId: 'challenge-1',
      code: '654321',
    );

    expect(result, const Success<void>(null));
    final paths = server.requests.map((r) => r.url.path).toList();
    expect(paths, isNot(contains('/auth/v1/factors/factor-1/verify')));
    final call = server.requests.firstWhere(
      (r) => r.url.path == '/functions/v1/second-step/verify',
    );
    expect(call.method, 'POST');
    expect(jsonDecode(call.body), {'factor_id': 'factor-1', 'code': '654321'});
    expect(
      call.headers['Authorization'],
      startsWith('Bearer '),
      reason: 'the function goes with the token of the person',
    );
    // The app takes the session the function answered.
    expect(server.last.url.path, '/auth/v1/token');
    expect(server.last.url.queryParameters['grant_type'], 'refresh_token');
    expect(server.lastBody['refresh_token'], 'refresh-aal2');
    expect(
      server.client.auth.currentSession?.accessToken,
      aal2['access_token'],
    );
  });

  test(
    'the first check of a new factor goes through the function too',
    () async {
      server.respond = (_) async => json200({
        'id': 'factor-new',
        'type': 'totp',
        'totp': {'qr_code': '<svg/>', 'secret': 'S', 'uri': 'otpauth://x'},
      });
      final enrolled = await service.enroll();
      final aal2 = _aal2Session();
      server.respond = (request) async => switch (request.url.path) {
        '/functions/v1/second-step/verify' => json200({'session': aal2}),
        _ => json200(aal2),
      };

      final result = await service.verify(
        factorId: enrolled.valueOrNull!.factorId,
        challengeId: 'unused',
        code: '111111',
      );

      expect(result, const Success<void>(null));
      expect(
        server.requests.map((r) => r.url.path),
        contains('/functions/v1/second-step/verify'),
      );
      expect(
        server.requests.map((r) => r.url.path),
        isNot(contains('/auth/v1/factors/factor-new/verify')),
      );
    },
  );

  test('a wrong code of the app is a validation of the code', () async {
    server.respond = (_) async => _functionError(409, {
      'code': 'second_step_invalid',
      'locked_until': null,
    });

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

  test('the fifth wrong code in a row is the lock, with its code', () async {
    server.respond = (_) async => _functionError(409, {
      'code': 'second_step_locked',
      'locked_until': '2026-12-07T12:15:00Z',
    });

    final failure = (await service.verify(
      factorId: 'factor-1',
      challengeId: 'challenge-1',
      code: '000000',
    )).failureOrNull;

    expect(failure, isA<ConflictFailure>());
    expect((failure! as ConflictFailure).code, ConflictCodes.secondStepLocked);
  });

  test(
    'an answer with no session is unexpected and keeps the session',
    () async {
      final before = server.client.auth.currentSession?.accessToken;
      server.respond = (_) async => json200(<String, Object?>{});

      final result = await service.verify(
        factorId: 'factor-1',
        challengeId: 'challenge-1',
        code: '654321',
      );

      expect(result.failureOrNull, isA<UnexpectedFailure>());
      expect(server.client.auth.currentSession?.accessToken, before);
    },
  );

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

/// A session at the second level, as Auth answers it after the check.
Map<String, Object?> _aal2Session() {
  String part(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  final token = [
    part({'alg': 'HS256', 'typ': 'JWT'}),
    part({
      'sub': fakeAccountId,
      'role': 'authenticated',
      'exp': 4102444800,
      'aal': 'aal2',
      'amr': [
        {'method': 'totp', 'timestamp': 1796000000},
      ],
    }),
    'signature',
  ].join('.');
  return {...sessionJson(), 'access_token': token, 'refresh_token': 'r-aal2'};
}

/// A refusal of an Edge Function, with its JSON body.
http.Response _functionError(int status, Map<String, Object?> body) =>
    http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );
