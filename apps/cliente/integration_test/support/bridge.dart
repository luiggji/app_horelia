import 'dart:convert';

import 'package:http/http.dart' as http;

/// The address of the end-to-end bridge (`tools/e2e/bridge.dart`) as the
/// emulator sees the computer. `config/e2e.json` may point elsewhere.
const String _bridgeUrl = String.fromEnvironment(
  'E2E_BRIDGE_URL',
  defaultValue: 'http://10.0.2.2:54399',
);

/// What the tests ask of the computer that runs the local stack: SQL as
/// postgres, the access codes that land in Mailpit, the signals of the
/// paired tests (E24, E25 and E44), the past visits of the reviews (spec
/// 007) and the example sheet of the catalog (spec 004, E26 and E27). Only
/// ever the local stack: the bridge refuses anything else.
abstract final class Bridge {
  static final Uri _base = Uri.parse(_bridgeUrl);

  /// Runs [sql] in one transaction and returns what psql prints (`-t -A`).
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

  /// The single value of a select of one column and one row.
  static Future<Object?> value(String select) async {
    final found = await rows(select);
    if (found.isEmpty) return null;
    return found.single.values.single;
  }

  /// How many e-mails Mailpit holds for [email].
  static Future<int> mailCount(String email) async {
    final response = await http.get(
      _base.replace(path: '/mail/count', queryParameters: {'to': email}),
    );
    return _decode(response)['count']! as int;
  }

  /// The code of the newest e-mail to [email], waiting until there are at
  /// least [count] of them.
  static Future<String> code(String email, {required int count}) async {
    final response = await http.get(
      _base.replace(
        path: '/mail/code',
        queryParameters: {'to': email, 'count': '$count', 'timeout': '60'},
      ),
    );
    return _decode(response)['code']! as String;
  }

  /// A visit of the account with [email] [daysAgo] days before today in the
  /// salon, already closed with [status] (`completed`, `no_show`, or
  /// `confirmed` when the salon has not closed it yet); Studio Bela Flor,
  /// Marina and "Corte feminino" unless [salon], [staff] and [service] say
  /// otherwise. Returns the id of the appointment. See POST /visit in
  /// `tools/e2e/bridge.dart`.
  static Future<String> visit(
    String email, {
    required int daysAgo,
    String status = 'completed',
    String? salon,
    String? staff,
    String? service,
  }) async {
    final response = await http.post(
      _base.replace(path: '/visit'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'days_ago': daysAgo,
        'status': status,
        'salon': ?salon,
        'staff': ?staff,
        'service': ?service,
      }),
    );
    return _decode(response)['id']! as String;
  }

  /// The example sheet of spec 004 in the stack, approved and in the search
  /// (E26 and E27). The first call of a run imports it with the import
  /// tool, so it may take a few minutes. See POST /catalog/sample in
  /// `tools/e2e/bridge.dart`.
  static Future<void> catalogSample() async {
    final response = await http
        .post(_base.replace(path: '/catalog/sample'))
        .timeout(const Duration(minutes: 7));
    _decode(response);
  }

  /// What the emulator has on top (the app or the dialog of the system)
  /// and the location grants of the app, for the failure messages.
  static Future<String> androidScreen() async {
    final response = await http.get(_base.replace(path: '/android/screen'));
    final body = _decode(response);
    return 'on top of the phone: ${body['top']}; grants: ${body['location']}';
  }

  /// The last lines of the logcat about the location and the permissions
  /// (the plugin, the request, the activity of the dialog).
  static Future<String> locationLog() async {
    final response = await http.get(_base.replace(path: '/android/logcat'));
    return (_decode(response)['lines']! as List).join('\n');
  }

  /// Grants or revokes the location of the app on the emulator, as the
  /// settings of the phone would (`pm grant`/`pm revoke`).
  static Future<void> setLocationGrant({required bool granted}) async {
    final response = await http.post(
      _base.replace(path: '/android/location'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'grant': granted}),
    );
    _decode(response);
  }

  /// Puts the emulator at that position for every provider of location
  /// (`adb emu geo fix`).
  static Future<void> geoFix(double latitude, double longitude) async {
    final response = await http.post(
      _base.replace(path: '/android/geo'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'latitude': latitude, 'longitude': longitude}),
    );
    _decode(response);
  }

  /// Tells the other side of a paired test that [name] happened.
  static Future<void> signal(String name, [Object? payload]) async {
    final response = await http.post(
      _base.replace(path: '/signal/$name'),
      headers: {'content-type': 'text/plain; charset=utf-8'},
      body: payload == null ? '' : jsonEncode(payload),
    );
    _decode(response);
  }

  /// Waits for the other side of a paired test to send [name].
  static Future<Object?> waitSignal(
    String name, {
    Duration timeout = const Duration(minutes: 10),
  }) async {
    final response = await http
        .get(
          _base.replace(
            path: '/signal/$name',
            queryParameters: {'timeout': '${timeout.inSeconds}'},
          ),
        )
        .timeout(timeout + const Duration(seconds: 30));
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

/// Quotes [value] as an SQL literal.
String sqlText(String value) => "'${value.replaceAll("'", "''")}'";
