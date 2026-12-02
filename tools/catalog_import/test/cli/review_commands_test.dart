import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

const _path = '0b9f6a7e-3c1d-4e2f-9a8b-7c6d5e4f3a2b.jpg';
const _small = '0b9f6a7e-3c1d-4e2f-9a8b-7c6d5e4f3a2b.sm.jpg';
const _body = 'Texto da cliente que não pode sair do terminal do admin';
const _openLine =
    '- pedido r1 · 01/12/2026 13:05 UTC · Studio Bela Flor '
    '(studio-bela-flor) · motivo: ofensa';
const _dismissedLine =
    '- pedido r2 · 01/12/2026 10:00 UTC · Studio Bela Flor (e1) · '
    'motivo: outro';

void main() {
  late FakeTerminal terminal;
  late FakeGateway gateway;
  late CatalogCommandRunner runner;
  var connections = 0;

  setUp(() {
    terminal = FakeTerminal();
    gateway = FakeGateway();
    connections = 0;
    runner = CatalogCommandRunner(
      terminal: terminal,
      connect: (env, terminal, {email}) async {
        expect(env, 'local');
        connections++;
        return gateway;
      },
    );
  });

  Iterable<String> everything() => [...terminal.lines, ...terminal.warnings];

  group('reviews', () {
    final report = {
      'id': 'r1',
      'status': 'open',
      'reason': 'offensive',
      'note': null,
      'created_at': '2026-12-01T13:05:00Z',
      'establishment': {
        'id': 'e1',
        'slug': 'studio-bela-flor',
        'name': 'Studio Bela Flor',
      },
      'review': {
        'id': 'v1',
        'status': 'published',
        'rating': 1,
        'published_at': '2026-11-30T20:00:00Z',
        'body': _body,
        'photos': [
          {'id': 'p1', 'url': 'https://x/$_path', 'taken_down': false},
          {'id': 'p2', 'taken_down': true},
        ],
      },
    };

    test(
      'lists the open requests by default, with reason and photos',
      () async {
        gateway.functions['admin_list_review_reports'] = (_) => [report];
        expect(await runner.run(['reviews', '--env', 'local']), 0);
        expect(gateway.calls.single.$2, {'p_status': 'open'});
        expect(terminal.lines, [
          'Pedidos abertos (1):',
          _openLine,
          '  avaliação v1 · published · nota 1 · 30/11/2026 20:00 UTC',
          '  texto: "$_body"',
          '  foto p1 · https://x/$_path',
          '  foto p2 (tirada do ar)',
        ]);
        expect(gateway.closed, isTrue);
      },
    );

    test('shows the decision and a review the author deleted', () async {
      gateway.functions['admin_list_review_reports'] = (_) => {
        'reports': [
          {
            'id': 'r2',
            'reason': 'other',
            'note': 'Não é cliente nossa',
            'created_at': '2026-12-01T10:00:00Z',
            'establishment': {'id': 'e1', 'name': 'Studio Bela Flor'},
            'review': null,
            'decided_at': '2026-12-02T09:30:00Z',
            'decision_reason': 'A autora apagou a avaliação',
          },
        ],
      };
      expect(
        await runner.run([
          'reviews',
          '--env',
          'local',
          '--status',
          'dismissed',
        ]),
        0,
      );
      expect(gateway.calls.single.$2, {'p_status': 'dismissed'});
      expect(terminal.lines, [
        'Pedidos recusados (1):',
        _dismissedLine,
        '  recado do salão: "Não é cliente nossa"',
        '  a autora apagou a avaliação.',
        '  decisão em 02/12/2026 09:30 UTC: "A autora apagou a avaliação"',
      ]);
    });

    test('no request says so', () async {
      gateway.functions['admin_list_review_reports'] = (_) => <Object?>[];
      expect(await runner.run(['reviews', '--env', 'local']), 0);
      expect(terminal.lines, ['Pedidos abertos (0):', '  nenhum.']);
    });

    test('an unknown status is a usage error', () async {
      expect(
        await runner.run(['reviews', '--env', 'local', '--status', 'all']),
        64,
      );
      expect(connections, 0);
    });
  });

  group('takedown and restore of a review', () {
    test('takedown calls the function with the reason', () async {
      expect(
        await runner.run([
          'takedown',
          '--env',
          'local',
          '--review',
          'v1',
          '--reason',
          'Ofensa à profissional pelo nome',
        ]),
        0,
      );
      expectCall(gateway.calls.single, 'admin_take_down_review', {
        'p_review_id': 'v1',
        'p_reason': 'Ofensa à profissional pelo nome',
      });
      expect(terminal.lines.last, 'avaliação v1: tirada do ar.');
    });

    test('restore says when it came back as replaced', () async {
      gateway.functions['admin_restore_review'] = (_) => {'status': 'replaced'};
      expect(
        await runner.run(['restore', '--env', 'local', '--review', 'v1']),
        0,
      );
      expectCall(gateway.calls.single, 'admin_restore_review', {
        'p_review_id': 'v1',
      });
      expect(terminal.lines.last, contains('substituída'));
      gateway.functions['admin_restore_review'] = (_) => {
        'status': 'published',
      };
      expect(
        await runner.run(['restore', '--env', 'local', '--review', 'v1']),
        0,
      );
      expect(terminal.lines.last, 'avaliação v1: devolvida.');
    });

    test('a short reason is refused before signing in', () async {
      expect(
        await runner.run([
          'takedown',
          '--env',
          'local',
          '--review',
          'v1',
          '--reason',
          'ofensa',
        ]),
        64,
      );
      expect(connections, 0);
      expect(gateway.calls, isEmpty);
      expect(terminal.warnings.single, contains('reason_too_short'));
    });

    test('two targets at once are a usage error', () async {
      expect(
        await runner.run([
          'takedown',
          '--env',
          'local',
          '--review',
          'v1',
          '--photo',
          'f1',
          '--reason',
          'Ofensa à profissional',
        ]),
        64,
      );
      expect(connections, 0);
    });
  });

  group('takedown and restore of a review photo', () {
    setUp(() {
      gateway.functions['admin_take_down_review_photo'] = (_) => {
        'path': _path,
      };
      gateway.functions['admin_restore_review_photo'] = (_) => {'path': _path};
      gateway.files[reviewMediaBucket]!.addAll({
        _path: fakePhoto('1').large,
        _small: fakePhoto('1').small,
      });
    });

    test('moves both versions to review-held and back', () async {
      expect(
        await runner.run([
          'takedown',
          '--env',
          'local',
          '--review-photo',
          'p1',
          '--reason',
          'Foto com o rosto de outra cliente',
        ]),
        0,
      );
      expect(gateway.calls.single.$1, 'admin_take_down_review_photo');
      expect(gateway.files[reviewMediaBucket], isEmpty);
      expect(gateway.files[reviewHeldBucket]!.keys, hasLength(2));
      expect(gateway.files[mediaBucket], isEmpty);
      expect(gateway.files[heldBucket], isEmpty);

      expect(
        await runner.run(['restore', '--env', 'local', '--review-photo', 'p1']),
        0,
      );
      expect(gateway.calls.last.$1, 'admin_restore_review_photo');
      expect(gateway.files[reviewHeldBucket], isEmpty);
      expect(gateway.files[reviewMediaBucket]!.keys, hasLength(2));
    });

    test('a photo already moved still succeeds', () async {
      final args = [
        'takedown',
        '--env',
        'local',
        '--review-photo',
        'p1',
        '--reason',
        'Foto com o rosto de outra cliente',
      ];
      expect(await runner.run(args), 0);
      expect(await runner.run(args), 0);
      expect(gateway.files[reviewHeldBucket]!.keys, hasLength(2));
    });

    test('a refusal of the database moves nothing', () async {
      gateway.functions['admin_take_down_review_photo'] = (_) =>
          const RemoteError('not_found', sqlState: 'P0001');
      expect(
        await runner.run([
          'takedown',
          '--env',
          'local',
          '--review-photo',
          'p9',
          '--reason',
          'Foto com o rosto de outra cliente',
        ]),
        1,
      );
      expect(gateway.files[reviewMediaBucket]!.keys, hasLength(2));
      expect(terminal.warnings.single, 'Erro do banco: not_found');
    });
  });

  group('dismiss', () {
    test('refuses the request with the reason', () async {
      expect(
        await runner.run([
          'dismiss',
          '--env',
          'local',
          '--report',
          'r1',
          '--reason',
          'Crítica dura, mas sem ofensa',
        ]),
        0,
      );
      expectCall(gateway.calls.single, 'admin_dismiss_review_report', {
        'p_report_id': 'r1',
        'p_reason': 'Crítica dura, mas sem ofensa',
      });
      expect(terminal.lines.last, contains('continua no ar'));
    });

    test('without --report or with a short reason, nothing is sent', () async {
      expect(
        await runner.run(['dismiss', '--env', 'local', '--reason', 'x' * 20]),
        64,
      );
      expect(
        await runner.run([
          'dismiss',
          '--env',
          'local',
          '--report',
          'r1',
          '--reason',
          'curto',
        ]),
        64,
      );
      expect(connections, 0);
    });
  });

  group('not an admin', () {
    test('the sign-in refuses an account without the role', () async {
      runner = CatalogCommandRunner(
        terminal: terminal,
        connect: (env, terminal, {email}) async =>
            throw const ConfigError('esta conta não tem o papel de admin'),
      );
      expect(await runner.run(['reviews', '--env', 'local']), 78);
      expect(
        terminal.warnings.single,
        'Erro: esta conta não tem o papel de admin',
      );
    });

    test('a function that refuses with forbidden fails the command', () async {
      gateway.functions['admin_dismiss_review_report'] = (_) =>
          const RemoteError('forbidden', sqlState: '42501');
      expect(
        await runner.run([
          'dismiss',
          '--env',
          'local',
          '--report',
          'r1',
          '--reason',
          'Crítica dura, mas sem ofensa',
        ]),
        1,
      );
      expect(terminal.warnings.single, 'Erro do banco: forbidden');
      expect(gateway.closed, isTrue);
    });
  });

  test('no review text outside the reviews listing', () async {
    gateway.functions['admin_take_down_review'] = (_) => {'body': _body};
    gateway.functions['admin_restore_review'] = (_) => {
      'status': 'published',
      'body': _body,
    };
    await runner.run([
      'takedown',
      '--env',
      'local',
      '--review',
      'v1',
      '--reason',
      'Ofensa à profissional',
    ]);
    await runner.run(['restore', '--env', 'local', '--review', 'v1']);
    expect(everything().where((l) => l.contains(_body)), isEmpty);
  });
}

/// [call] is the function [name] with [params] (records compare maps by
/// identity, so each part is checked on its own).
void expectCall(
  (String, Map<String, Object?>) call,
  String name,
  Map<String, Object?> params,
) {
  expect(call.$1, name);
  expect(call.$2, params);
}
