import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late FakeTerminal terminal;
  late FakeGateway gateway;
  late CatalogCommandRunner runner;
  final emails = <String?>[];

  setUp(() {
    terminal = FakeTerminal();
    gateway = FakeGateway()
      ..tables['establishments'] = [
        {'id': 'e1', 'slug': 'exemplo-iris', 'name': 'Ateliê Íris'},
      ];
    emails.clear();
    runner = CatalogCommandRunner(
      terminal: terminal,
      connect: (env, terminal, {email, enrolling = false}) async {
        expect((env, enrolling), ('local', false));
        emails.add(email);
        return gateway;
      },
    );
  });

  Map<String, Object?> only(String function) =>
      gateway.calls.singleWhere((c) => c.$1 == function).$2;

  test(
    'salon create: the draft without owner and the invitation (US-100)',
    () async {
      gateway.functions['admin_create_establishment_draft'] = (_) => [
        {'establishment_id': 'e2', 'invitation_id': 'i1', 'token': 'segredo'},
      ];
      gateway.tables['establishments']!.add({
        'id': 'e2',
        'slug': 'studio-bela',
      });
      final code = await runner.run([
        'salon',
        'create',
        '--env',
        'local',
        '--name',
        ' Studio Bela Flor ',
        '--kind',
        'studio',
        '--owner-email',
        'Marta@Salao.com',
      ]);
      expect(code, 0);
      expect(only('admin_create_establishment_draft'), {
        'p_name': 'Studio Bela Flor',
        'p_kind': 'studio',
        'p_owner_email': 'marta@salao.com',
      });
      expect(
        terminal.lines.single,
        'Rascunho "Studio Bela Flor" criado com o endereço studio-bela; '
        'convite de dona enviado a marta@salao.com.',
      );
      // The link token of the invitation never reaches the screen.
      expect(terminal.lines.single, isNot(contains('segredo')));
    },
  );

  test(
    'salon create refuses a kind outside spec 001 before signing in',
    () async {
      final code = await runner.run([
        'salon',
        'create',
        '--env',
        'local',
        '--name',
        'X',
        '--kind',
        'barbearia',
        '--owner-email',
        'a@b.com',
      ]);
      expect(code, 64);
      expect(emails, isEmpty);
    },
  );

  test(
    'salon invite-owner: --email is the owner, the admin is asked',
    () async {
      final code = await runner.run([
        'salon',
        'invite-owner',
        '--env',
        'local',
        '--slug',
        'exemplo-iris',
        '--email',
        'dona@iris.com',
      ]);
      expect(code, 0);
      expect(emails, [null]);
      expect(only('admin_invite_owner'), {
        'p_establishment_id': 'e1',
        'p_email': 'dona@iris.com',
      });
    },
  );

  test('salon set-location: the point and the reason (P1-A)', () async {
    final code = await runner.run([
      'salon',
      'set-location',
      '--env',
      'local',
      '--slug',
      'exemplo-iris',
      '--lat',
      '-23,1786',
      '--lng',
      '-50.0791',
      '--reason',
      'ponto conferido com a dona por WhatsApp',
    ]);
    expect(code, 0);
    expect(only('admin_set_establishment_location'), {
      'p_establishment_id': 'e1',
      'p_lat': -23.1786,
      'p_lng': -50.0791,
      'p_reason': 'ponto conferido com a dona por WhatsApp',
    });
  });

  test('salon set-location refuses a point off the map', () async {
    for (final (lat, lng) in [('91', '0'), ('0', '-181'), ('abc', '0')]) {
      final code = await runner.run([
        'salon',
        'set-location',
        '--env',
        'local',
        '--slug',
        'exemplo-iris',
        '--lat',
        lat,
        '--lng',
        lng,
        '--reason',
        'motivo',
      ]);
      expect(code, 64);
    }
    expect(emails, isEmpty);
  });

  test('plan activate and trial extend (R12)', () async {
    expect(
      await runner.run([
        'plan',
        'activate',
        '--env',
        'local',
        '--slug',
        'exemplo-iris',
        '--plan',
        'buque',
      ]),
      0,
    );
    expect(
      await runner.run([
        'trial',
        'extend',
        '--env',
        'local',
        '--slug',
        'exemplo-iris',
        '--days',
        '15',
        '--reason',
        'salão abriu depois da reforma',
      ]),
      0,
    );
    expect(only('admin_activate_plan'), {
      'p_establishment_id': 'e1',
      'p_plan_code': 'buque',
    });
    expect(only('admin_extend_trial'), {
      'p_establishment_id': 'e1',
      'p_days': 15,
      'p_reason': 'salão abriu depois da reforma',
    });
    expect(
      await runner.run([
        'trial',
        'extend',
        '--env',
        'local',
        '--slug',
        'exemplo-iris',
        '--days',
        '0',
        '--reason',
        'x',
      ]),
      64,
    );
  });

  test('terms publish: the three kinds (R13)', () async {
    final code = await runner.run([
      'terms',
      'publish',
      '--env',
      'local',
      '--kind',
      'establishment_terms',
      '--version',
      '2027-01',
      '--summary',
      'Primeira versão dos termos do estabelecimento.',
    ]);
    expect(code, 0);
    expect(only('admin_publish_legal_version'), {
      'p_kind': 'establishment_terms',
      'p_version': '2027-01',
      'p_change_summary': 'Primeira versão dos termos do estabelecimento.',
    });
    expect(
      await runner.run([
        'terms',
        'publish',
        '--env',
        'local',
        '--kind',
        'cookies',
        '--version',
        '1',
        '--summary',
        'x',
      ]),
      64,
    );
  });

  test('a refusal of the database shows its code', () async {
    gateway.functions['admin_extend_trial'] = (_) =>
        const RemoteError('second_step_required', sqlState: 'P0001');
    final code = await runner.run([
      'trial',
      'extend',
      '--env',
      'local',
      '--slug',
      'exemplo-iris',
      '--days',
      '7',
      '--reason',
      'motivo',
    ]);
    expect(code, 1);
    expect(terminal.warnings.single, contains('second_step_required'));
  });

  test('approve and list warn when the same document is in another salon '
      '(FR-057)', () async {
    gateway.functions['get_establishment_review'] = (_) => [
      {
        'owner_names': ['Marta Souza'],
        'same_document_count': 1,
      },
    ];
    expect(
      await runner.run(['approve', '--env', 'local', '--slug', 'exemplo-iris']),
      0,
    );
    expect(terminal.lines.first, '  dona: Marta Souza');
    expect(terminal.warnings.single, contains('mais 1 salão(ões)'));

    gateway.functions['get_establishment_review'] = (_) => [
      {'owner_names': null, 'same_document_count': 0},
    ];
    terminal.lines.clear();
    terminal.warnings.clear();
    expect(
      await runner.run(['approve', '--env', 'local', '--slug', 'exemplo-iris']),
      0,
    );
    expect(terminal.lines.first, '  dona: ainda sem dona');
    expect(terminal.warnings, isEmpty);
  });
}
