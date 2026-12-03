// End-to-end bridge for the local Supabase stack (specs 003, 005 and 007,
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
        case ('POST', ['visit']):
          final body = jsonDecode(await utf8.decodeStream(request));
          _json(response, {
            'id': await _runSql(_visitSql(body as Map<String, Object?>)),
          });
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
