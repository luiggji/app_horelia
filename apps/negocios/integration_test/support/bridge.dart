import 'dart:convert';

import 'package:http/http.dart' as http;

/// The end-to-end bridge (`tools/e2e/bridge.dart`) on the same computer as
/// Chrome. It answers with the CORS headers the browser asks for.
const String _bridgeUrl = String.fromEnvironment(
  'E2E_BRIDGE_URL',
  defaultValue: 'http://127.0.0.1:54399',
);

/// SQL as postgres on the local stack, the access codes in Mailpit, the
/// signals of the paired tests with the Android app and the past visits of
/// the reviews. Only ever the local
/// stack: the bridge refuses anything else.
abstract final class Bridge {
  static final Uri _base = Uri.parse(_bridgeUrl);

  static Future<String> sql(String sql) async {
    final response = await http.post(
      _base.replace(path: '/sql'),
      headers: {'content-type': 'text/plain; charset=utf-8'},
      body: sql,
    );
    return _decode(response)['output']! as String;
  }

  /// The rows of a select, as JSON objects (jsonb prints on one line).
  static Future<List<Map<String, Object?>>> rows(String select) async {
    final output = await sql(
      "select coalesce(jsonb_agg(to_jsonb(q)), '[]'::jsonb) from ($select) q",
    );
    return (jsonDecode(output) as List).cast<Map<String, Object?>>();
  }

  static Future<Object?> value(String select) async {
    final found = await rows(select);
    if (found.isEmpty) return null;
    return found.single.values.single;
  }

  static Future<int> mailCount(String email) async {
    final response = await http.get(
      _base.replace(path: '/mail/count', queryParameters: {'to': email}),
    );
    return _decode(response)['count']! as int;
  }

  static Future<String> code(String email, {required int count}) async {
    final response = await http.get(
      _base.replace(
        path: '/mail/code',
        queryParameters: {'to': email, 'count': '$count', 'timeout': '60'},
      ),
    );
    return _decode(response)['code']! as String;
  }

  /// A past visit of the account with [email], already closed with
  /// [status], at Studio Bela Flor with Marina unless said otherwise; its
  /// id. See POST /visit in `tools/e2e/bridge.dart` (spec 007).
  static Future<String> visit(
    String email, {
    required int daysAgo,
    String status = 'completed',
  }) async {
    final response = await http.post(
      _base.replace(path: '/visit'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'email': email, 'days_ago': daysAgo, 'status': status}),
    );
    return _decode(response)['id']! as String;
  }

  /// Allows the notifications of [origin] in the Chrome of the test, as
  /// the answer "Permitir" (spec 010, E74).
  static Future<void> grantNotifications(String origin) async {
    final response = await http.post(
      _base.replace(path: '/browser/grant'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'origin': origin}),
    );
    _decode(response);
  }

  /// Hands [data] to the service worker of [origin], as its push service
  /// would: the fake push service of spec 010 (E74).
  static Future<void> push(String origin, Map<String, Object?> data) async {
    final response = await http.post(
      _base.replace(path: '/browser/push'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'origin': origin, 'data': data}),
    );
    _decode(response);
  }

  static Future<void> signal(String name, [Object? payload]) async {
    final response = await http.post(
      _base.replace(path: '/signal/$name'),
      headers: {'content-type': 'text/plain; charset=utf-8'},
      body: payload == null ? '' : jsonEncode(payload),
    );
    _decode(response);
  }

  static Future<Object?> waitSignal(
    String name, {
    Duration timeout = const Duration(minutes: 10),
  }) async {
    final response = await http.get(
      _base.replace(
        path: '/signal/$name',
        queryParameters: {'timeout': '${timeout.inSeconds}'},
      ),
    );
    return _decode(response)['payload'];
  }

  static Map<String, Object?> _decode(http.Response response) {
    final body = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode != 200) {
      throw StateError('bridge ${response.statusCode}: $body');
    }
    return body as Map<String, Object?>;
  }
}
