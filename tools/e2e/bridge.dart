// End-to-end bridge for the local Supabase stack (specs 003 and 005, the
// Patrol and `flutter drive` tests; workflow e2e.yml).
//
// The tests run inside the app (on the Android emulator or in Chrome), so
// they cannot open a database connection nor read Mailpit across origins.
// This small server on the computer does it for them, on the local stack
// only, and keeps the secret key of the project out of every app build:
//
//   GET  /health                         -> 200 "ok"
//   POST /sql            (body: SQL)     -> {"output": "<psql -t -A output>"}
//   GET  /mail/count?to=<address>        -> {"count": <messages to the address>}
//   GET  /mail/code?to=<address>&count=<n>[&timeout=<s>]
//        waits until at least n messages reached the address and answers
//        {"code": "<the six digits of the newest>"}
//   POST /signal/<name>  (body: JSON)    -> stores a signal of the paired tests
//   GET  /signal/<name>[?timeout=<s>]    -> waits for it: {"payload": ...}
//
// It listens on 127.0.0.1 only (the emulator reaches it as 10.0.2.2) and
// refuses any database but the local one. Run from the repository root,
// with `psql` on the PATH and the stack up (`npx supabase start`):
//
//   dart run tools/e2e/bridge.dart            # port 54399
//
// E2E_DB_URL and E2E_MAILPIT_URL change the defaults below.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

const int _defaultPort = 54399;
const String _defaultDbUrl =
    'postgresql://postgres:postgres@127.0.0.1:54322/postgres';
const String _defaultMailpitUrl = 'http://127.0.0.1:54324';

/// The six digits of an access code, alone in the e-mail.
final RegExp _code = RegExp(r'(?<!\d)(\d{6})(?!\d)');

Future<void> main(List<String> args) async {
  final dbUrl = Platform.environment['E2E_DB_URL'] ?? _defaultDbUrl;
  final mailpit = Uri.parse(
    Platform.environment['E2E_MAILPIT_URL'] ?? _defaultMailpitUrl,
  );
  if (!_isLocalDatabase(dbUrl)) {
    stderr.writeln('bridge: only the local stack (127.0.0.1:54322) is allowed');
    exitCode = 64;
    return;
  }
  if (!const {'127.0.0.1', 'localhost'}.contains(mailpit.host)) {
    stderr.writeln('bridge: only the local Mailpit is allowed');
    exitCode = 64;
    return;
  }
  final portIndex = args.indexOf('--port');
  final port = portIndex >= 0 && portIndex + 1 < args.length
      ? int.parse(args[portIndex + 1])
      : _defaultPort;

  final bridge = _Bridge(dbUrl: dbUrl, mailpit: mailpit);
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('bridge: listening on http://127.0.0.1:$port');
  await for (final request in server) {
    unawaited(bridge.handle(request));
  }
}

bool _isLocalDatabase(String url) =>
    url.contains('@127.0.0.1:54322/') || url.contains('@localhost:54322/');

class _Bridge {
  _Bridge({required this.dbUrl, required this.mailpit});

  final String dbUrl;
  final Uri mailpit;
  final HttpClient _http = HttpClient();
  final Map<String, Object?> _signals = {};

  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    // The Chrome test of Negócios calls from another origin.
    response.headers
      ..set('Access-Control-Allow-Origin', '*')
      ..set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
      ..set('Access-Control-Allow-Headers', 'content-type');
    try {
      if (request.method == 'OPTIONS') {
        response.statusCode = HttpStatus.noContent;
        return;
      }
      final segments = request.uri.pathSegments;
      final query = request.uri.queryParameters;
      final timeout = Duration(
        seconds: int.tryParse(query['timeout'] ?? '') ?? 60,
      );
      switch ((request.method, segments)) {
        case ('GET', ['health']):
          response.write('ok');
        case ('POST', ['sql']):
          final sql = await utf8.decodeStream(request);
          _json(response, {'output': await _runSql(sql)});
        case ('GET', ['mail', 'count']):
          _json(response, {'count': (await _messages(query['to']!)).length});
        case ('GET', ['mail', 'code']):
          final code = await _waitCode(
            query['to']!,
            int.parse(query['count'] ?? '1'),
            timeout,
          );
          _json(response, {'code': code});
        case ('POST', ['signal', final name]):
          final body = await utf8.decodeStream(request);
          _signals[name] = body.isEmpty ? null : jsonDecode(body);
          stdout.writeln('bridge: signal $name');
          _json(response, {'ok': true});
        case ('GET', ['signal', final name]):
          final deadline = DateTime.now().add(timeout);
          while (!_signals.containsKey(name)) {
            if (DateTime.now().isAfter(deadline)) {
              throw TimeoutException('signal $name did not arrive');
            }
            await Future<void>.delayed(const Duration(milliseconds: 250));
          }
          _json(response, {'payload': _signals[name]});
        default:
          response.statusCode = HttpStatus.notFound;
      }
    } on Object catch (error) {
      stderr.writeln('bridge: ${request.method} ${request.uri.path}: $error');
      response.statusCode = error is TimeoutException
          ? HttpStatus.gatewayTimeout
          : HttpStatus.badRequest;
      _json(response, {'error': '$error'});
    } finally {
      await response.close();
    }
  }

  void _json(HttpResponse response, Object body) {
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(body));
  }

  /// Runs [sql] as postgres on the local database, in one transaction, and
  /// returns the rows as psql prints them unaligned, without headers.
  Future<String> _runSql(String sql) async {
    final result = await Process.run('psql', [
      dbUrl,
      '-X',
      '-q',
      '-t',
      '-A',
      '-v',
      'ON_ERROR_STOP=1',
      '-c',
      sql,
    ]);
    if (result.exitCode != 0) {
      throw StateError('psql: ${result.stderr}'.trim());
    }
    return '${result.stdout}'.trim();
  }

  /// The messages Mailpit holds for [address], newest first.
  Future<List<Map<String, Object?>>> _messages(String address) async {
    final body = await _get(
      mailpit.replace(
        path: '/api/v1/search',
        queryParameters: {'query': 'to:"$address"', 'limit': '500'},
      ),
    );
    final messages = (body! as Map<String, Object?>)['messages'] as List? ?? [];
    return messages.cast<Map<String, Object?>>();
  }

  Future<String> _waitCode(String address, int count, Duration timeout) async {
    final deadline = DateTime.now().add(timeout);
    while (true) {
      final messages = await _messages(address);
      if (messages.length >= count) {
        final id = messages.first['ID']! as String;
        final message =
            (await _get(mailpit.replace(path: '/api/v1/message/$id')))!
                as Map<String, Object?>;
        final text = '${message['Text'] ?? ''}';
        final html = '${message['HTML'] ?? ''}'.replaceAll(
          RegExp('<[^>]*>'),
          ' ',
        );
        final match = _code.firstMatch(text) ?? _code.firstMatch(html);
        if (match == null) throw StateError('no code in message $id');
        return match.group(1)!;
      }
      if (DateTime.now().isAfter(deadline)) {
        throw TimeoutException('message $count for the address did not arrive');
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
  }

  Future<Object?> _get(Uri uri) async {
    final request = await _http.getUrl(uri);
    final response = await request.close();
    final body = await utf8.decodeStream(response);
    if (response.statusCode != HttpStatus.ok) {
      throw StateError('mailpit ${response.statusCode}: $body');
    }
    return jsonDecode(body);
  }
}
