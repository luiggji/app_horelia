import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The id of the account the fake server signs in.
const String fakeAccountId = '6f1c2f0e-5a4b-4c3d-9e8f-7a6b5c4d3e2f';

/// The e-mail of that account.
const String fakeEmail = 'ana@example.test';

/// A Supabase project on a fake HTTP client: the real `SupabaseClient`, so
/// the services are tested with the requests they really send, and an
/// answer per request chosen by the test.
class FakeSupabase {
  FakeSupabase() {
    client = SupabaseClient(
      'http://127.0.0.1:54321',
      'sb_publishable_test',
      httpClient: MockClient((request) async {
        requests.add(request);
        final answer = await respond(request);
        // PostgREST reads the request back from the answer.
        return http.Response(
          answer.body,
          answer.statusCode,
          headers: answer.headers,
          request: request,
        );
      }),
      authOptions: AuthClientOptions(
        autoRefreshToken: false,
        pkceAsyncStorage: _MemoryAsyncStorage(),
      ),
    );
  }

  late final SupabaseClient client;

  /// Every request sent, in order.
  final List<http.Request> requests = [];

  /// The answer to the next requests; empty JSON object by default.
  Future<http.Response> Function(http.Request request) respond = (_) async =>
      json200(<String, Object?>{});

  /// The last request.
  http.Request get last => requests.last;

  /// The body of the last request as JSON.
  Map<String, dynamic> get lastBody =>
      jsonDecode(last.body) as Map<String, dynamic>;
}

/// A JSON answer with status 200.
http.Response json200(Object? body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json'},
);

/// An error answer of Supabase Auth.
http.Response authError(int status, String code, [String message = 'erro']) =>
    http.Response(
      jsonEncode({'code': status, 'error_code': code, 'msg': message}),
      status,
      headers: {'content-type': 'application/json'},
    );

/// An error answer of PostgREST, such as `P0001` with the rule refused.
http.Response postgrestError(String code, String message, {int status = 400}) =>
    http.Response(
      jsonEncode({
        'code': code,
        'message': message,
        'details': null,
        'hint': null,
      }),
      status,
      headers: {'content-type': 'application/json'},
    );

/// The user of Supabase Auth, with the ways of signing in in [providers].
Map<String, Object?> userJson({
  String id = fakeAccountId,
  String email = fakeEmail,
  List<String> providers = const ['email'],
  Map<String, Object?> metadata = const {},
}) => {
  'id': id,
  'aud': 'authenticated',
  'role': 'authenticated',
  'email': email,
  'app_metadata': {'provider': providers.first, 'providers': providers},
  'user_metadata': metadata,
  'identities': [
    for (final provider in providers)
      {
        'identity_id': '$provider-identity',
        'id': '$provider-$id',
        'user_id': id,
        'identity_data': {'email': email},
        'provider': provider,
        'created_at': '2026-11-24T12:00:00Z',
        'last_sign_in_at': '2026-11-24T12:00:00Z',
        'updated_at': '2026-11-24T12:00:00Z',
      },
  ],
  'created_at': '2026-11-24T12:00:00Z',
};

/// The answer of a sign-in: a session for [user].
Map<String, Object?> sessionJson({Map<String, Object?>? user}) {
  final account = user ?? userJson();
  String part(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  final token = [
    part({'alg': 'HS256', 'typ': 'JWT'}),
    part({'sub': account['id'], 'role': 'authenticated', 'exp': 4102444800}),
    'signature',
  ].join('.');
  return {
    'access_token': token,
    'token_type': 'bearer',
    'expires_in': 3600,
    'expires_at': 4102444800,
    'refresh_token': 'refresh-token',
    'user': account,
  };
}

class _MemoryAsyncStorage extends GotrueAsyncStorage {
  final Map<String, String> _items = {};

  @override
  Future<String?> getItem({required String key}) async => _items[key];

  @override
  Future<void> removeItem({required String key}) async => _items.remove(key);

  @override
  Future<void> setItem({required String key, required String value}) async =>
      _items[key] = value;
}
