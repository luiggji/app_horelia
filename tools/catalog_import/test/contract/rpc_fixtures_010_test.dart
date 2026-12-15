import 'dart:convert';
import 'dart:io';

import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:supabase/supabase.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';
import '../support/review_answers.dart';

/// The tool against the contract of spec 010 (T097): the example answers of
/// `supabase/tests/fixtures/rpc/` (T046) go through the real client and
/// gateway, as PostgREST hands them over, and the commands read them.
///
/// The generator writes `true` where the database answered a random id
/// (`establishment_id is not null`), so the examples stay the same from one
/// run to the next; the test puts a fixed id back in its place.
const String _salon = '5eed0010-0000-4000-8000-0000000000f1';
const String _invitation = '5eed0010-0000-4000-8000-0000000000f2';
const String _request = '5eed0010-0000-4000-8000-0000000000f3';

/// A Supabase project on a local HTTP server, answering each path with the
/// raw body of an example answer.
class _Project {
  late final HttpServer server;
  final List<(String method, String path, String body)> requests = [];
  final Map<String, (int, String)> answers = {};

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decodeStream(request);
      requests.add((request.method, request.uri.path, body));
      final (status, json) =
          answers[request.uri.path] ?? (500, '{"code":"unexpected_path"}');
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(json);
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

  /// The body the tool sent to [path].
  Object? sent(String path) =>
      jsonDecode(requests.singleWhere((r) => r.$2 == path).$3);
}

/// The raw text of the example answer [name], as PostgREST sends it.
String _raw(String name) =>
    File('../../supabase/tests/fixtures/rpc/$name.json').readAsStringSync();

/// A refusal example (`{code, message, detail}`) as PostgREST sends it.
(int, String) _refusal(String name) => (400, _raw(name));

void main() {
  late _Project project;
  late FakeTerminal terminal;

  setUp(() async {
    project = _Project();
    await project.start();
  });
  tearDown(() => project.server.close(force: true));

  /// The command line with the real gateway of the local project.
  CatalogCommandRunner runner([List<String> answers = const []]) {
    terminal = FakeTerminal(answers);
    return CatalogCommandRunner(
      terminal: terminal,
      connect: (env, terminal, {email, enrolling = false}) async =>
          project.gateway(),
    );
  }

  group('salon create (admin_create_establishment_draft)', () {
    final example = rpcFixture('admin_create_establishment_draft')! as List;

    test('the example is one row with the salon, the invitation and the '
        'token', () {
      final row = (example.single as Map).cast<String, Object?>();
      expect(row.keys.toSet(), {'establishment_id', 'invitation_id', 'token'});
      expect(row['establishment_id'], isTrue);
      expect(row['invitation_id'], isTrue);
      // A platform invitation goes by e-mail only: no link token.
      expect(row['token'], isNull);
    });

    test('the command reads the salon of the row and shows its '
        'address', () async {
      final row = copyOf(example.single)
        ..['establishment_id'] = _salon
        ..['invitation_id'] = _invitation;
      project.answers
        ..['/rest/v1/rpc/admin_create_establishment_draft'] = (
          200,
          jsonEncode([row]),
        )
        ..['/rest/v1/establishments'] = (
          200,
          jsonEncode([
            {'slug': 'studio-fixture'},
          ]),
        );
      final code = await runner().run([
        'salon',
        'create',
        '--env',
        'local',
        '--name',
        'Studio Fixture',
        '--kind',
        'studio',
        '--owner-email',
        'Fixture.Dona@horelia.test',
      ]);
      expect(code, 0, reason: terminal.warnings.join('\n'));
      expect(project.sent('/rest/v1/rpc/admin_create_establishment_draft'), {
        'p_name': 'Studio Fixture',
        'p_kind': 'studio',
        'p_owner_email': 'fixture.dona@horelia.test',
      });
      expect(
        terminal.lines.single,
        'Rascunho "Studio Fixture" criado com o endereço studio-fixture; '
        'convite de dona enviado a fixture.dona@horelia.test.',
      );
    });

    test('the masked example as it is (ids as true) is not taken for a '
        'salon', () async {
      project.answers['/rest/v1/rpc/admin_create_establishment_draft'] = (
        200,
        _raw('admin_create_establishment_draft'),
      );
      final code = await runner().run([
        'salon',
        'create',
        '--env',
        'local',
        '--name',
        'Studio Fixture',
        '--kind',
        'studio',
        '--owner-email',
        'fixture.dona@horelia.test',
      ]);
      expect(code, isNot(0));
      expect(terminal.warnings.join('\n'), contains('unexpected_answer'));
    });
  });

  test('salon invite-owner: the refusal already_invited keeps its '
      'code', () async {
    final refusal =
        rpcFixture('admin_invite_owner.refusal.already_invited')!
            as Map<String, dynamic>;
    expect(refusal['message'], 'already_invited');
    project.answers
      ..['/rest/v1/establishments'] = (
        200,
        jsonEncode([
          {'id': _salon, 'slug': 'studio-fixture', 'name': 'Studio Fixture'},
        ]),
      )
      ..['/rest/v1/rpc/admin_invite_owner'] = _refusal(
        'admin_invite_owner.refusal.already_invited',
      );
    final code = await runner().run([
      'salon',
      'invite-owner',
      '--env',
      'local',
      '--slug',
      'studio-fixture',
      '--email',
      'fixture.dona@horelia.test',
    ]);
    expect(code, 1);
    expect(project.sent('/rest/v1/rpc/admin_invite_owner'), {
      'p_establishment_id': _salon,
      'p_email': 'fixture.dona@horelia.test',
    });
    expect(terminal.warnings.single, contains('already_invited'));
  });

  group('mfa reset (admin_reset_second_factor)', () {
    test('the example is the id of the request, a bare value', () {
      // The function returns a uuid; the generator writes whether it came.
      expect(rpcFixture('admin_reset_second_factor'), isTrue);
    });

    test('the bare id goes to second-step/admin-reset', () async {
      project.answers
        ..['/rest/v1/rpc/admin_reset_second_factor'] = (
          200,
          jsonEncode(_request),
        )
        ..['/functions/v1/second-step/admin-reset'] = (200, '{}');
      final code = await runner().run([
        'mfa',
        'reset',
        '--env',
        'local',
        '--email',
        'julia.acesso@horelia.test',
        '--reason',
        'Conferido pelo WhatsApp',
      ]);
      expect(code, 0, reason: terminal.warnings.join('\n'));
      expect(project.sent('/rest/v1/rpc/admin_reset_second_factor'), {
        'p_email': 'julia.acesso@horelia.test',
        'p_reason': 'Conferido pelo WhatsApp',
      });
      expect(project.sent('/functions/v1/second-step/admin-reset'), {
        'request_id': _request,
      });
    });
  });

  test('mfa enroll: the 10 codes of create_recovery_codes are shown '
      'once', () async {
    final codes = (rpcFixture('create_recovery_codes')! as List).cast<String>();
    expect(codes, hasLength(10));
    final gateway = FakeGateway()
      ..functions['create_recovery_codes'] = (_) =>
          rpcFixture('create_recovery_codes');
    terminal = FakeTerminal(['111111']);
    final code = await CatalogCommandRunner(
      terminal: terminal,
      connect: (env, terminal, {email, enrolling = false}) async => gateway,
    ).run(['mfa', 'enroll', '--env', 'local']);
    expect(code, 0, reason: terminal.warnings.join('\n'));
    expect(terminal.lines, containsAll([for (final c in codes) '  $c']));
  });

  test('the refusal submit_is_owner_only reaches the import with its '
      'code', () async {
    project.answers['/rest/v1/rpc/admin_import_salon_catalog'] = _refusal(
      'admin_import_salon_catalog.refusal.submit_is_owner_only',
    );
    final gateway = project.gateway();
    addTearDown(gateway.close);
    await expectLater(
      gateway.rpc('admin_import_salon_catalog', {'p_submit': true}),
      throwsA(
        isA<RemoteError>()
            .having((e) => e.code, 'code', 'submit_is_owner_only')
            .having((e) => e.sqlState, 'sqlState', 'P0001'),
      ),
    );
  });
}
