// End-to-end bridge for the local Supabase stack (specs 003 to 005 and 007 to
// 009: the Patrol and `flutter drive` tests; workflow e2e.yml). The scenarios
// of spec 008 (E60 to E63) need only /sql and the signals.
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
//   POST /visit          (body: JSON)    -> a past visit of an account, closed
//        by the salon (spec 007, the reviews): {"id": "<appointment id>"}
//   POST /catalog/sample                 -> the example sheet of spec 004 in
//        the stack, approved and in the search: {"slugs": [...], "state":
//        "imported" | "already"}
//   POST /browser/push  (body: {"origin": "http://localhost:<port>",
//        "data": {...}}) -> hands the data to the service worker of the
//        page, as its push service would (spec 010, E74; Linux, the Chrome
//        of chromedriver): {"ok": true}
//   POST /browser/grant (body: {"origin": "http://localhost:<port>"})
//        -> allows the notifications of the page, as the answer
//        "Permitir", through the session of the local chromedriver on it
//        (E2E_CHROMEDRIVER_URL, port 4444 by default; E74): {"ok": true}
//   GET  /android/screen                 -> what the emulator has on top
//        and the location grants of the app: {"top": "...", "location": "..."}
//   GET  /android/logcat                 -> the last lines of the logcat about
//        the location and the permissions: {"lines": [...]}
//   POST /android/location (body: {"grant": true | false})
//        grants or revokes the location of the app (`pm grant`/`pm revoke`):
//        E26 grants it instead of answering the dialog, which Android opens
//        on the emulator (GrantPermissionsActivity of
//        com.google.android.permissioncontroller) but Patrol never finds (it
//        looks for the ids of com.android.permissioncontroller)
//   POST /android/geo    (body: {"latitude": .., "longitude": ..})
//        puts the emulator there (`adb emu geo fix`), for every provider
//
// The body of /visit: {"email": "<account>", "days_ago": 2, "status":
// "completed" | "no_show" | "confirmed", "salon", "staff", "service"} (the
// last three are ids; Studio Bela Flor, Marina and "Corte feminino" of the
// seed when missing). The visit is written on the day `days_ago` days before
// today in the time zone of the salon (40 is out of the 30 days to review),
// at the first whole hour from 8h to 19h where the professional has nothing
// on her agenda, already closed by the salon: "concluído" (completed),
// "faltou" (no_show, which frees the agenda) or still open (confirmed, "a
// confirmar pelo salão"). A closed one is written already closed, as the seed
// writes its past visits, so no notice of a booking is born for the past.
//
// POST /catalog/sample (spec 004, T078: E26 and E27) imports the example
// sheet of the three salons (tools/catalog_import/test/fixtures/
// demonstracao.xlsx, photos in apps/cliente/assets/demo) with the import
// tool itself, as the admin of the seed (admin.local@horelia.test, made the
// platform admin when there is none), answering its prompt with the code
// that lands in Mailpit; then approves the three and puts them in the
// search through the same functions the tool calls (approve_establishment,
// admin_set_listed), as that admin, in one transaction, so it signs in once
// (one e-mail a minute to the same address). Once per bridge, and nothing
// when the three are already in the search. The tool reads the local
// address and publishable key of apps/negocios/config/e2e.json (as e2e.yml
// writes it), or E2E_SUPABASE_URL and E2E_SUPABASE_PUBLISHABLE_KEY.
//
// The /android commands (spec 004, E26 and E27) talk to the one emulator of
// the run with the adb of the PATH, or of ANDROID_HOME (ANDROID_SDK_ROOT),
// and only with fixed commands. No uiautomator: it cannot run while the
// instrumentation of Patrol holds the screen (second run, 03/12/2026). An
// adb that fails answers its command, exit code and output.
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

bool _isLocalOrigin(String origin) {
  final uri = Uri.tryParse(origin);
  return uri != null &&
      uri.scheme == 'http' &&
      const {'127.0.0.1', 'localhost'}.contains(uri.host);
}

bool _isLocalDatabase(String url) =>
    url.contains('@127.0.0.1:54322/') || url.contains('@localhost:54322/');

class _Bridge {
  _Bridge({required this.dbUrl, required this.mailpit});

  final String dbUrl;
  final Uri mailpit;
  final HttpClient _http = HttpClient();
  final Map<String, Object?> _signals = {};
  Future<List<String>>? _sample;

  /// How the last POST /catalog/sample found the sheet.
  String _sampleState = 'imported';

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
        case ('POST', ['visit']):
          final body = jsonDecode(await utf8.decodeStream(request));
          _json(response, {
            'id': await _runSql(_visitSql(body as Map<String, Object?>)),
          });
        case ('POST', ['catalog', 'sample']):
          final slugs = await (_sample ??= _importSample());
          _json(response, {'slugs': slugs, 'state': _sampleState});
        case ('GET', ['android', 'screen']):
          _json(response, await _androidScreen());
        case ('GET', ['android', 'logcat']):
          _json(response, {'lines': await _androidLogcat()});
        case ('POST', ['android', 'location']):
          final body = jsonDecode(await utf8.decodeStream(request));
          final grant = (body as Map<String, Object?>)['grant'];
          if (grant is! bool) throw const FormatException('invalid grant');
          for (final permission in _locationPermissions) {
            await _adb([
              'shell',
              'pm',
              if (grant) 'grant' else 'revoke',
              _appPackage,
              permission,
            ]);
          }
          _json(response, {'ok': true});
        case ('POST', ['android', 'geo']):
          final body = jsonDecode(await utf8.decodeStream(request));
          final latitude = (body as Map<String, Object?>)['latitude'];
          final longitude = body['longitude'];
          if (latitude is! num || longitude is! num) {
            throw const FormatException('invalid position');
          }
          await _adb(['emu', 'geo', 'fix', '$longitude', '$latitude']);
          _json(response, {'ok': true});
        case ('POST', ['browser', 'push']):
          final body = jsonDecode(await utf8.decodeStream(request));
          final origin = (body as Map<String, Object?>)['origin'];
          final data = body['data'];
          if (origin is! String || !_isLocalOrigin(origin) || data is! Map) {
            throw const FormatException('invalid push');
          }
          _json(response, await _browserPush(origin, jsonEncode(data)));
        case ('POST', ['browser', 'grant']):
          final body = jsonDecode(await utf8.decodeStream(request));
          final origin = (body as Map<String, Object?>)['origin'];
          if (origin is! String || !_isLocalOrigin(origin)) {
            throw const FormatException('invalid origin');
          }
          _json(response, await _browserGrant(origin));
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

  /// POST /browser/push: hands [data] to the service worker of [origin] in
  /// the Chrome that chromedriver started, as its push service would
  /// (`ServiceWorker.deliverPushMessage` of the DevTools protocol, the
  /// "Push" button of DevTools). The web build only ever subscribes to a
  /// push service of Google, Mozilla, Apple or Microsoft, which a test
  /// cannot reach; this is the fake one of spec 010 (E74).
  Future<Map<String, Object?>> _browserPush(String origin, String data) async {
    final port = await _devToolsPort();
    final targets =
        await _get(Uri.parse('http://127.0.0.1:$port/json/list'))
            as List<Object?>? ??
        const [];
    final page = targets.cast<Map<String, Object?>>().firstWhere(
      (target) =>
          target['type'] == 'page' &&
          '${target['url']}'.startsWith(origin) &&
          !'${target['url']}'.contains('e72tab='),
      orElse: () => throw StateError('no page of $origin in Chrome'),
    );
    final socket = await WebSocket.connect(
      page['webSocketDebuggerUrl']! as String,
    );
    final answers = <int, Completer<Map<String, Object?>>>{};
    final registration = Completer<String>();
    final scope = origin.endsWith('/') ? origin : '$origin/';
    final listening = socket.listen((message) {
      final event = jsonDecode(message as String) as Map<String, Object?>;
      final id = event['id'];
      if (id is int) {
        answers.remove(id)?.complete(event);
        return;
      }
      if (event['method'] != 'ServiceWorker.workerRegistrationUpdated') {
        return;
      }
      final params = event['params']! as Map<String, Object?>;
      for (final item in (params['registrations']! as List<Object?>)) {
        final found = item! as Map<String, Object?>;
        if (found['scopeURL'] == scope &&
            found['isDeleted'] != true &&
            !registration.isCompleted) {
          registration.complete(found['registrationId']! as String);
        }
      }
    });
    var next = 0;
    Future<Map<String, Object?>> send(
      String method, [
      Map<String, Object?> params = const {},
    ]) {
      final id = ++next;
      final answer = answers[id] = Completer<Map<String, Object?>>();
      socket.add(jsonEncode({'id': id, 'method': method, 'params': params}));
      return answer.future.timeout(const Duration(seconds: 20));
    }

    try {
      await send('ServiceWorker.enable');
      final id = await registration.future.timeout(
        const Duration(seconds: 20),
        onTimeout: () => throw StateError('no service worker for $scope'),
      );
      final answer = await send('ServiceWorker.deliverPushMessage', {
        'origin': scope.substring(0, scope.length - 1),
        'registrationId': id,
        'data': data,
      });
      if (answer['error'] != null) throw StateError('${answer['error']}');
      stdout.writeln('bridge: push delivered to $scope');
      return {'ok': true, 'registration_id': id};
    } finally {
      await listening.cancel();
      await socket.close();
    }
  }

  /// POST /browser/grant: the notifications of [origin] allowed in the
  /// Chrome of chromedriver, as she would answer "Permitir"; the headless
  /// browser never shows the question. Through chromedriver itself (its
  /// session on that page and the "Set Permission" command of WebDriver):
  /// `Browser.grantPermissions` of DevTools leaves the page on "default"
  /// in this Chrome.
  Future<Map<String, Object?>> _browserGrant(String origin) async {
    final driver = Uri.parse(
      Platform.environment['E2E_CHROMEDRIVER_URL'] ?? 'http://127.0.0.1:4444',
    );
    if (!const {'127.0.0.1', 'localhost'}.contains(driver.host)) {
      throw StateError('only the local chromedriver');
    }
    final sessions =
        ((await _get(driver.replace(path: '/sessions')))!
                as Map<String, Object?>)['value']!
            as List<Object?>;
    var granted = 0;
    for (final session in sessions.cast<Map<String, Object?>>()) {
      final id = session['id'] ?? session['sessionId'];
      // A session whose browser is gone answers an error: not this one.
      final String? at;
      try {
        at =
            ((await _get(driver.replace(path: '/session/$id/url')))!
                    as Map<String, Object?>)['value']
                as String?;
        // _get throws a StateError on an answer that is not 200.
        // ignore: avoid_catching_errors
      } on StateError {
        continue;
      }
      if (at == null || !at.startsWith(origin)) continue;
      final request = await _http.postUrl(
        driver.replace(path: '/session/$id/permissions'),
      );
      // chromedriver closes a chunked request: the length goes first.
      final body = utf8.encode(
        jsonEncode({
          'descriptor': {'name': 'notifications'},
          'state': 'granted',
        }),
      );
      request.headers.contentType = ContentType.json;
      request
        ..contentLength = body.length
        ..add(body);
      final response = await request.close();
      final answer = await utf8.decodeStream(response);
      if (response.statusCode != HttpStatus.ok) {
        throw StateError('chromedriver ${response.statusCode}: $answer');
      }
      granted++;
    }
    if (granted == 0) throw StateError('no Chrome page on $origin');
    stdout.writeln('bridge: notifications allowed for $origin');
    return {'ok': true};
  }

  /// The DevTools port of the Chrome chromedriver started (Linux): from its
  /// command line, or its DevToolsActivePort when the port is 0.
  Future<int> _devToolsPort() async {
    for (final entry in Directory('/proc').listSync().reversed) {
      final file = File('${entry.path}/cmdline');
      if (!file.existsSync()) continue;
      final String line;
      try {
        line = file.readAsStringSync();
      } on FileSystemException {
        continue;
      }
      final args = line.split('\u0000');
      if (!args.contains('--enable-automation')) continue;
      String? value(String name) {
        for (final arg in args) {
          if (arg.startsWith('$name=')) return arg.substring(name.length + 1);
        }
        return null;
      }

      final port = int.tryParse(value('--remote-debugging-port') ?? '');
      if (port == null) continue;
      if (port != 0) return port;
      final dir = value('--user-data-dir');
      final active = File('$dir/DevToolsActivePort');
      if (dir != null && active.existsSync()) {
        return int.parse(active.readAsLinesSync().first.trim());
      }
    }
    throw StateError('no Chrome with DevTools started by chromedriver');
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

  /// POST /catalog/sample: the example sheet imported, approved and in the
  /// search. A failure is not kept, so a second call tries again.
  Future<List<String>> _importSample() async {
    try {
      final listed = await _runSql(
        'select count(*) from public.establishments '
        "where slug in ($_sampleSlugList) and status = 'approved' and listed",
      );
      if (listed == '${_sampleSlugs.length}') {
        _sampleState = 'already';
        return _sampleSlugs;
      }
      _sampleState = 'imported';
      await _runSql(_sampleAdminSql);
      await _runImport();
      await _runSql(_samplePublishSql);
      stdout.writeln('bridge: example sheet imported and in the search');
      return _sampleSlugs;
    } on Object {
      _sample = null;
      rethrow;
    }
  }

  /// `catalog.dart import` of the example sheet, as the admin: its
  /// question for the code is answered with the one Mailpit gets.
  Future<void> _runImport() async {
    final (url, key) = _sampleProject();
    final before = (await _messages(_sampleAdmin)).length;
    final process = await Process.start(
      Platform.resolvedExecutable,
      [
        'run',
        'bin/catalog.dart',
        'import',
        '--env',
        'local',
        '--email',
        _sampleAdmin,
        '--sheet',
        'test/fixtures/demonstracao.xlsx',
        '--photos',
        '../../apps/cliente/assets/demo',
      ],
      workingDirectory: 'tools/catalog_import',
      environment: {
        'HORELIA_SUPABASE_URL': url,
        'HORELIA_SUPABASE_PUBLISHABLE_KEY': key,
      },
    );
    final output = StringBuffer();
    final read = [
      process.stdout.transform(utf8.decoder).forEach(output.write),
      process.stderr.transform(utf8.decoder).forEach(output.write),
    ];
    final exited = process.exitCode;
    // The tool sends the code and then asks for it: once it is in Mailpit,
    // it goes in, whenever the question shows. An early exit sends nothing.
    final sent = await Future.any([
      _waitCode(_sampleAdmin, before + 1, const Duration(seconds: 90)),
      exited.then((_) => ''),
    ]);
    if (sent.isNotEmpty) {
      process.stdin.writeln(sent);
      await process.stdin.flush();
    }
    final code = await exited.timeout(const Duration(minutes: 5));
    await Future.wait(read);
    stdout.writeln(output);
    if (code != 0) throw StateError('catalog import exited with $code');
  }

  /// The local address and publishable key the import tool uses.
  (String, String) _sampleProject() {
    var url = Platform.environment['E2E_SUPABASE_URL'];
    var key = Platform.environment['E2E_SUPABASE_PUBLISHABLE_KEY'];
    final file = File('apps/negocios/config/e2e.json');
    if ((url == null || key == null) && file.existsSync()) {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      url ??= json['SUPABASE_URL'] as String?;
      key ??= json['SUPABASE_PUBLISHABLE_KEY'] as String?;
    }
    if (url == null || key == null) {
      throw StateError('no local address and key for the import tool');
    }
    final host = Uri.parse(url).host;
    if (!const {'127.0.0.1', 'localhost'}.contains(host)) {
      throw StateError('the import tool runs on the local stack only');
    }
    return (url, key);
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

// The example sheet of spec 004 and the admin account of the seed.
const List<String> _sampleSlugs = [
  'exemplo-bela-flor',
  'exemplo-dalia',
  'exemplo-iris',
];
final String _sampleSlugList = _sampleSlugs.map((s) => "'$s'").join(', ');
const String _sampleAdmin = 'admin.local@horelia.test';

/// The admin of the seed made the platform admin, when there is none yet
/// (bootstrap_platform_admin refuses a second one).
const String _sampleAdminSql =
    '''
select private.bootstrap_platform_admin('$_sampleAdmin')
where not exists (
  select 1 from public.platform_roles r
  where r.role = 'admin' and r.revoked_at is null
);
select 1 / count(*) from public.platform_roles r
join auth.users u on u.id = r.profile_id
where u.email = '$_sampleAdmin' and r.role = 'admin' and r.revoked_at is null;
''';

/// As the admin, what `approve` and `publish` of the tool call, for the
/// three salons of the sheet.
final String _samplePublishSql =
    '''
-- Since spec 010 the tool imports drafts, and only the owner sends a salon
-- to the review and puts it in the search, from Horélia Negócios. The
-- example salons have no owner, so on the local stack the bridge does both
-- as postgres; the approval stays with the admin.
update public.establishments set status = 'pending_review'
where slug in ($_sampleSlugList) and status = 'draft';
select set_config(
  'request.jwt.claims',
  json_build_object('sub', u.id, 'role', 'authenticated')::text,
  true
) from auth.users u where u.email = '$_sampleAdmin';
set local role authenticated;
select public.approve_establishment(e.id) from public.establishments e
where e.slug in ($_sampleSlugList) and e.status = 'pending_review';
-- And only the owner puts it in the search (spec 010): here as postgres.
reset role;
update public.establishments set listed = true
where slug in ($_sampleSlugList) and status = 'approved' and not listed;
''';

// The seed (supabase/seed.sql): Studio Bela Flor, Marina, "Corte feminino".
const String _seedSalon = '5eed0000-0000-4000-8000-0000000000e1';
const String _seedStaff = '5eed0004-0000-4000-8000-00000000f101';
const String _seedService = '5eed0004-0000-4000-8000-000000000101';

final RegExp _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
);
final RegExp _email = RegExp(r'^[a-z0-9._+-]+@[a-z0-9.-]+$');
const Set<String> _visitStatuses = {'completed', 'no_show', 'confirmed'};

String _checked(Object? value, RegExp pattern, String name) {
  final text = '$value';
  if (!pattern.hasMatch(text)) throw FormatException('invalid $name');
  return text;
}

/// The SQL of POST /visit: one transaction that writes the visit, its
/// service and its agenda blocks as a booking would, already closed, and
/// prints its id. Every value is checked before it goes into the text.
String _visitSql(Map<String, Object?> body) {
  final email = _checked(body['email'], _email, 'email');
  final salon = _checked(body['salon'] ?? _seedSalon, _uuid, 'salon');
  final staff = _checked(body['staff'] ?? _seedStaff, _uuid, 'staff');
  final service = _checked(body['service'] ?? _seedService, _uuid, 'service');
  final daysAgo = body['days_ago'];
  if (daysAgo is! int || daysAgo < 1 || daysAgo > 365) {
    throw const FormatException('invalid days_ago');
  }
  final status = '${body['status'] ?? 'completed'}';
  if (!_visitStatuses.contains(status)) {
    throw const FormatException('invalid status');
  }
  return '''
do \$\$
declare
  v_profile uuid := (select u.id from auth.users u where u.email = '$email');
  v_salon public.establishments;
  v_service public.services;
  v_day date;
  v_starts timestamptz;
  v_ends timestamptz;
  v_client uuid;
  v_id uuid := gen_random_uuid();
begin
  if v_profile is null then
    raise exception 'no account with the e-mail';
  end if;
  select * into v_salon from public.establishments e where e.id = '$salon';
  select * into v_service from public.services s where s.id = '$service';
  v_day := private.local_date(now(), v_salon.timezone) - $daysAgo;
  for h in 8..19 loop
    v_starts := private.local_instant(v_day, make_time(h, 0, 0), v_salon.timezone);
    v_ends := v_starts + make_interval(mins => v_service.duration_minutes);
    exit when not exists (
      select 1 from public.agenda_blocks b
      where b.staff_member_id = '$staff' and b.active
        and b.period && tstzrange(
          v_starts,
          v_ends + make_interval(mins => v_service.buffer_after_minutes),
          '[)'
        )
    );
    v_starts := null;
  end loop;
  if v_starts is null then
    raise exception 'no free hour on the day';
  end if;

  insert into public.clients (establishment_id, profile_id) values (v_salon.id, v_profile)
  on conflict (establishment_id, profile_id) do nothing;
  select c.id into v_client from public.clients c
  where c.establishment_id = v_salon.id and c.profile_id = v_profile;
  insert into public.appointments (id, establishment_id, client_id, client_profile_id, status,
    starts_at, ends_at, total_cents, cancel_notice_hours, late_tolerance_minutes, request_id,
    closed_at, closed_automatically)
  values (v_id, v_salon.id, v_client, v_profile, '$status'::public.appointment_status,
    v_starts, v_ends, coalesce(v_service.price_cents, 0), 24, 15, gen_random_uuid(),
    case when '$status' = 'confirmed' then null else v_ends end, false);
  insert into public.appointment_items (establishment_id, appointment_id, position, service_id,
    service_name, price_mode, price_cents, duration_minutes, buffer_after_minutes,
    staff_member_id, starts_at, ends_at)
  values (v_salon.id, v_id, 1, v_service.id, v_service.name, v_service.price_mode,
    v_service.price_cents, v_service.duration_minutes, v_service.buffer_after_minutes,
    '$staff', v_starts, v_ends);
  perform private.write_appointment_blocks(v_id);

  -- As close_appointment: a no show frees the agenda.
  if '$status' = 'no_show' then
    perform private.release_appointment_blocks(v_id, v_ends);
  end if;
  perform set_config('e2e.visit', v_id::text, true);
end;
\$\$;
select current_setting('e2e.visit');
''';
}

// ---------------------------------------------------------------------------
// The emulator (E26 and E27)
// ---------------------------------------------------------------------------

/// The package of the app of the client in the e2e build (flavor dev).
const String _appPackage = 'br.com.horelia.cliente.dev';

/// The location the app declares (AndroidManifest.xml).
const List<String> _locationPermissions = [
  'android.permission.ACCESS_FINE_LOCATION',
  'android.permission.ACCESS_COARSE_LOCATION',
];

/// The lines of the logcat that say whether the app asked for the location
/// and whether Android showed the dialog: the plugin, the request and the
/// activity of the dialog. Nothing of the person is in them.
final RegExp _locationLog = RegExp(
  'geolocator|Geolocator|REQUEST_PERMISSIONS|GrantPermissions|'
  'permissioncontroller|requestPermissions|$_appPackage',
);

/// adb from the PATH, or from the SDK of ANDROID_HOME.
String get _adbPath {
  for (final name in ['ANDROID_HOME', 'ANDROID_SDK_ROOT']) {
    final home = Platform.environment[name];
    if (home != null && File('$home/platform-tools/adb').existsSync()) {
      return '$home/platform-tools/adb';
    }
  }
  return 'adb';
}

Future<String> _adb(List<String> args) async {
  final ProcessResult result;
  try {
    result = await Process.run(_adbPath, args);
  } on ProcessException catch (error) {
    throw StateError('adb ${args.join(' ')}: ${error.message}');
  }
  if (result.exitCode != 0) {
    throw StateError(
      'adb ${args.join(' ')} exited with ${result.exitCode}; '
      'stdout: ${'${result.stdout}'.trim()}; '
      'stderr: ${'${result.stderr}'.trim()}',
    );
  }
  return '${result.stdout}';
}

Future<Map<String, Object?>> _androidScreen() async {
  final activities = await _adb(['shell', 'dumpsys', 'activity', 'activities']);
  final grants = await _adb(['shell', 'dumpsys', 'package', _appPackage]);
  return {
    'top': [
      for (final line in const LineSplitter().convert(activities))
        if (line.contains('ResumedActivity')) line.trim(),
    ].join('; '),
    'location': {
      for (final line in const LineSplitter().convert(grants))
        if (line.contains('LOCATION')) line.trim(),
    }.join('; '),
  };
}

/// The last 60 lines of the logcat about the location.
Future<List<String>> _androidLogcat() async {
  final log = await _adb(['logcat', '-d', '-v', 'time', '-t', '5000']);
  final lines = [
    for (final line in const LineSplitter().convert(log))
      if (_locationLog.hasMatch(line)) line.trim(),
  ];
  return lines.length > 60 ? lines.sublist(lines.length - 60) : lines;
}
