// End-to-end bridge for the local Supabase stack (specs 003 to 005 and 007,
// the Patrol and `flutter drive` tests; workflow e2e.yml).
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
//   GET  /android/screen                 -> what the emulator shows outside
//        the app (adb, uiautomator): {"nodes": ["<id> | <text>", ...],
//        "location": "<the location grants of the app>"}
//   POST /android/permission (body: {"answer": "allow" | "deny"})
//        taps that button of the permission dialog on screen through adb:
//        {"tapped": "<id or text>" | null}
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
// and only with fixed commands: a dump of the screen, a tap on a button of
// the permission dialog, the position. They show what the app cannot see
// (the dialog of the system), and answer it when Patrol does not find it.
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
        case ('POST', ['android', 'permission']):
          final body = jsonDecode(await utf8.decodeStream(request));
          final answer = (body as Map<String, Object?>)['answer'];
          if (answer != 'allow' && answer != 'deny') {
            throw const FormatException('invalid answer');
          }
          _json(response, {
            'tapped': await _answerPermission(allow: answer == 'allow'),
          });
        case ('POST', ['android', 'geo']):
          final body = jsonDecode(await utf8.decodeStream(request));
          final latitude = (body as Map<String, Object?>)['latitude'];
          final longitude = body['longitude'];
          if (latitude is! num || longitude is! num) {
            throw const FormatException('invalid position');
          }
          await _adb(['emu', 'geo', 'fix', '$longitude', '$latitude']);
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

  /// `catalog.dart import --submit` of the example sheet, as the admin: its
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
        '--submit',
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
select set_config(
  'request.jwt.claims',
  json_build_object('sub', u.id, 'role', 'authenticated')::text,
  true
) from auth.users u where u.email = '$_sampleAdmin';
set local role authenticated;
select public.approve_establishment(e.id) from public.establishments e
where e.slug in ($_sampleSlugList) and e.status = 'pending_review';
select public.admin_set_listed(e.id, true, 'Confirmado pela dona (E2E)')
from public.establishments e
where e.slug in ($_sampleSlugList) and not e.listed;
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

/// The buttons of the permission dialog of Android, by id, for each answer.
const List<String> _allowIds = [
  'com.android.permissioncontroller:id/permission_allow_foreground_only_button',
  'com.android.permissioncontroller:id/permission_allow_button',
  'com.android.packageinstaller:id/permission_allow_button',
];
const List<String> _denyIds = [
  'com.android.permissioncontroller:id/permission_deny_button',
  'com.android.permissioncontroller:id/permission_deny_and_dont_ask_again_button',
  'com.android.packageinstaller:id/permission_deny_button',
];

/// The same buttons by their words, in English and Portuguese, when the ids
/// change with the version of Android.
final RegExp _allowText = RegExp(
  '^(While using the app|Only this time|Allow|Durante o uso do app|'
  r'Permitir durante o uso do app|Apenas esta vez|Permitir)$',
  caseSensitive: false,
);
final RegExp _denyText = RegExp(
  r'^(Don.t allow|Deny|Não permitir|Negar)$',
  caseSensitive: false,
);

final RegExp _node = RegExp('<node [^>]*>');

String _attribute(String node, String name) =>
    RegExp('$name="([^"]*)"').firstMatch(node)?.group(1) ?? '';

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
  final result = await Process.run(_adbPath, args);
  if (result.exitCode != 0) {
    throw StateError('adb ${args.first}: ${result.stderr}'.trim());
  }
  return '${result.stdout}';
}

/// The nodes on screen now, from uiautomator.
Future<List<String>> _screenNodes() async {
  await _adb(['shell', 'uiautomator', 'dump', '/sdcard/e2e_screen.xml']);
  final xml = await _adb(['exec-out', 'cat', '/sdcard/e2e_screen.xml']);
  return [for (final match in _node.allMatches(xml)) match.group(0)!];
}

Future<Map<String, Object?>> _androidScreen() async {
  final nodes = await _screenNodes();
  final grants = await _adb(['shell', 'dumpsys', 'package', _appPackage]);
  return {
    'nodes': [
      for (final node in nodes)
        if (_attribute(node, 'resource-id').isNotEmpty ||
            _attribute(node, 'text').isNotEmpty)
          '${_attribute(node, 'resource-id')} | ${_attribute(node, 'text')}',
    ],
    'location': {
      for (final line in const LineSplitter().convert(grants))
        if (line.contains('LOCATION')) line.trim(),
    }.join('; '),
  };
}

/// Taps the allow ("while using the app") or deny button of the permission
/// dialog on screen; the id or words of the button, or null without one.
Future<String?> _answerPermission({required bool allow}) async {
  final nodes = await _screenNodes();
  final ids = allow ? _allowIds : _denyIds;
  final words = allow ? _allowText : _denyText;
  String? found;
  for (final id in ids) {
    for (final node in nodes) {
      if (_attribute(node, 'resource-id') == id) {
        found = node;
        break;
      }
    }
    if (found != null) break;
  }
  // By the words, only in the dialog of the system, never in the app.
  found ??= nodes
      .where(
        (node) =>
            RegExp('permissioncontroller|packageinstaller')
                .hasMatch(_attribute(node, 'package')) &&
            words.hasMatch(_attribute(node, 'text').trim()),
      )
      .firstOrNull;
  if (found == null) return null;
  final bounds = RegExp(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]')
      .firstMatch(_attribute(found, 'bounds'));
  if (bounds == null) return null;
  int at(int group) => int.parse(bounds.group(group)!);
  await _adb([
    'shell',
    'input',
    'tap',
    '${(at(1) + at(3)) ~/ 2}',
    '${(at(2) + at(4)) ~/ 2}',
  ]);
  final id = _attribute(found, 'resource-id');
  return id.isNotEmpty ? id : _attribute(found, 'text');
}
