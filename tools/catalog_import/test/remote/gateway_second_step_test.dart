import 'dart:convert';
import 'dart:io';

import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:supabase/supabase.dart';
import 'package:test/test.dart';

String _jwt(Map<String, Object> payload) =>
    'eyJhbGciOiJIUzI1NiJ9.'
    '${base64Url.encode(utf8.encode(jsonEncode(payload))).replaceAll('=', '')}'
    '.assinatura';

/// A Supabase project on a local HTTP server: the real client and gateway,
/// so the test sees the requests the tool really sends (spec 010, M1: the
/// code of the app is checked only by the `second-step` function, which
/// marks the session; never by Auth directly).
class _FakeProject {
  late final HttpServer server;
  final List<(String method, String path, String body)> requests = [];
  (int, Object?) Function(String path) answer = (_) => (200, {});

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decodeStream(request);
      requests.add((request.method, request.uri.path, body));
      final (status, json) = answer(request.uri.path);
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(json));
      await request.response.close();
    });
  }

  SupabaseGateway gateway() => SupabaseGateway(
    SupabaseClient(
      'http://127.0.0.1:${server.port}',
      'sb_publishable_test',
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    ),
  );
}

Map<String, Object?> _session(String token) => {
  'access_token': token,
  'token_type': 'bearer',
  'expires_in': 3600,
  'expires_at': 4102444800,
  'refresh_token': 'refresh-aal2',
  'user': {
    'id': 'd0000000-0000-4000-8000-00000000000d',
    'aud': 'authenticated',
    'role': 'authenticated',
    'email': 'admin@horelia.test',
    'app_metadata': {'provider': 'email'},
    'user_metadata': <String, Object?>{},
    'created_at': '2026-12-01T12:00:00Z',
  },
};

void main() {
  late _FakeProject project;
  late SupabaseGateway gateway;

  setUp(() async {
    project = _FakeProject();
    await project.start();
    gateway = project.gateway();
  });
  tearDown(() async {
    await gateway.close();
    await project.server.close(force: true);
  });

  test('the code of the app goes to second-step/verify, never to Auth, and '
      'the aal2 session it answers is taken', () async {
    final aal2 = _jwt({
      'sub': 'd0000000-0000-4000-8000-00000000000d',
      'aal': 'aal2',
      'exp': 4102444800,
    });
    project.answer = (path) => path == '/functions/v1/second-step/verify'
        ? (200, {'session': _session(aal2)})
        : (500, {'code': 'unexpected_path'});

    await gateway.verifySecondStep('factor-1', '123456');

    expect(project.requests.map((r) => r.$2), [
      '/functions/v1/second-step/verify',
    ]);
    expect(project.requests.single.$1, 'POST');
    expect(jsonDecode(project.requests.single.$3), {
      'factor_id': 'factor-1',
      'code': '123456',
    });
    expect(gateway.client.auth.currentSession?.accessToken, aal2);
  });

  test('a new factor is confirmed the same way (mfa enroll)', () async {
    final aal2 = _jwt({'sub': 'admin', 'aal': 'aal2', 'exp': 4102444800});
    project.answer = (path) => (200, {'session': _session(aal2)});

    await gateway.verifySecondStep('factor-new', '654321');

    expect(
      project.requests.map((r) => r.$2),
      isNot(contains('/auth/v1/factors/factor-new/verify')),
    );
    expect(gateway.client.auth.currentSession?.accessToken, aal2);
  });

  test(
    'a refusal of the function keeps its code and the end of the lock',
    () async {
      project.answer = (_) => (
        409,
        {'code': secondStepLocked, 'locked_until': '2026-12-07T12:15:00Z'},
      );

      await expectLater(
        gateway.verifySecondStep('factor-1', '000000'),
        throwsA(
          isA<RemoteError>()
              .having((e) => e.code, 'code', secondStepLocked)
              .having((e) => e.detail, 'detail', '2026-12-07T12:15:00Z'),
        ),
      );
      expect(gateway.client.auth.currentSession, isNull);
    },
  );

  test('an answer with no session is unexpected', () async {
    project.answer = (_) => (200, <String, Object?>{});

    await expectLater(
      gateway.verifySecondStep('factor-1', '123456'),
      throwsA(
        isA<RemoteError>().having((e) => e.code, 'code', 'unexpected_answer'),
      ),
    );
  });
}
