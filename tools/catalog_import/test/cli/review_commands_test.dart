import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';
import '../support/review_answers.dart';

const _body = 'Texto da cliente que não pode sair do terminal do admin';
const _reason = 'Ofensa à profissional pelo nome';
const _deletedLine =
    '- pedido r2 · origem: salão · 01/12/2026 13:05 UTC · '
    'Studio Bela Flor (5eed0001-0000-4000-8000-000000000001) · '
    'motivo: outro';
const _photoReason = 'Foto com o rosto de outra cliente';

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
      connect: (env, terminal, {email, enrolling = false}) async {
        expect(env, 'local');
        connections++;
        return gateway;
      },
    );
  });

  Iterable<String> everything() => [...terminal.lines, ...terminal.warnings];

  group('reviews', () {
    test('lists the open requests by default, with the source', () async {
      gateway.functions['admin_list_review_reports'] = (_) =>
          adminFixture('admin_list_review_reports');
      expect(await runner.run(['reviews', '--env', 'local']), 0);
      expect(gateway.calls.single.$2, {'p_status': 'open'});
      expect(
        terminal.lines.join('\n'),
        'Pedidos abertos (2):\n'
        '- pedido db0edcd9-0bae-4e4b-bf80-81c716761c61 · origem: salão · '
        '01/12/2026 13:05 UTC · Studio Bela Flor (studio-bela-flor) · '
        'motivo: ofensa\n'
        '  avaliação 8579e717-b73e-4adb-826e-d1f29fc6e503 · published · '
        'nota 1 · 30/11/2026 20:00 UTC\n'
        '  texto: "$_body"\n'
        '  foto 10caf076-45e9-4d61-b44e-0bb1b6eb8097 · '
        '5eed0007-0000-4000-8000-0000000000a1.jpg\n'
        '  foto 199c08f8-4de3-4257-a2d8-5c185468b138 · '
        '5eed0007-0000-4000-8000-0000000000a2.jpg (tirada do ar)\n'
        '- pedido 7a1c2b3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d · origem: sistema · '
        '01/12/2026 15:00 UTC · Studio Bela Flor (studio-bela-flor) · '
        'motivo: faltou depois da avaliação (entrada do sistema)\n'
        '  aberta pelo sistema: o salão marcou "faltou" depois da avaliação '
        'publicada; fecha sozinha se o salão corrigir.\n'
        '  avaliação 3f560073-cd9a-405c-bc25-b497932f96c0 · published · '
        'nota 5 · 29/11/2026 18:00 UTC',
      );
      expect(gateway.closed, isTrue);
    });

    test('shows the decision and a review the author deleted', () async {
      final report =
          copyOf((adminFixture('admin_list_review_reports')! as List).first)
            ..['id'] = 'r2'
            ..['reason'] = 'other'
            ..['status'] = 'dismissed'
            ..['note'] = 'Não é cliente nossa'
            ..['review'] = null
            ..['decided_at'] = '2026-12-02T09:30:00Z'
            ..['decision_reason'] = 'A autora apagou a avaliação';
      (report['establishment'] as Map)['slug'] = null;
      gateway.functions['admin_list_review_reports'] = (_) => [report];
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
        _deletedLine,
        '  recado do salão: "Não é cliente nossa"',
        '  a autora apagou a avaliação.',
        '  decisão em 02/12/2026 09:30 UTC: "A autora apagou a avaliação"',
      ]);
    });

    test('text from the database reaches the terminal without controls '
        '(finding 2.1)', () async {
      final report =
          copyOf((adminFixture('admin_list_review_reports')! as List).first)
            ..['note'] = 'Recado\x1b[2J com\nquebra'
            ..['decided_at'] = '2026-12-02T09:30:00Z'
            ..['decision_reason'] = 'Motivo \u009b31mforjado';
      (report['establishment'] as Map)['name'] = 'Salão\x1b]8;;https://x\x07';
      (report['review'] as Map)['body'] =
          '\x1b[1A\x1b[2KÓtima, voltarei \u202eotsog\u202c';
      gateway.functions['admin_list_review_reports'] = (_) => [report];
      expect(await runner.run(['reviews', '--env', 'local']), 0);
      final shown = everything().join('\n');
      expect(shown, isNot(matches(RegExp('[\x00-\x08\x0b-\x1f\x7f-\x9f]'))));
      expect(shown, isNot(contains('\u202e')));
      expect(shown, contains('Salão]8;;https://x ('));
      expect(shown, contains('  recado do salão: "Recado[2J com\nquebra"'));
      expect(shown, contains('  texto: "[1A[2KÓtima, voltarei otsog"'));
      expect(shown, contains(': "Motivo 31mforjado"'));
    });

    test(
      'a refusal message of the database is shown without controls',
      () async {
        gateway.functions['admin_list_review_reports'] = (_) =>
            const RemoteError('falhou\x1b[2J', sqlState: 'XX000');
        expect(await runner.run(['reviews', '--env', 'local']), 1);
        expect(terminal.warnings.single, isNot(contains('\x1b')));
      },
    );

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
    test('takedown calls the function and shows the upheld request', () async {
      final answer = takenDownReview(_reason);
      final reportId = (answer['report'] as Map)['id'];
      gateway.functions['admin_take_down_review'] = (_) => answer;
      expect(
        await runner.run([
          'takedown',
          '--env',
          'local',
          '--review',
          'v1',
          '--reason',
          _reason,
        ]),
        0,
      );
      expectCall(gateway.calls.single, 'admin_take_down_review', {
        'p_review_id': 'v1',
        'p_reason': _reason,
      });
      expect(terminal.lines, [
        'avaliação v1: tirada do ar.',
        '  pedido do salão $reportId: upheld.',
      ]);
    });

    test('restore says when it came back as replaced', () async {
      gateway.functions['admin_restore_review'] = (_) =>
          restoredReview('replaced');
      expect(
        await runner.run(['restore', '--env', 'local', '--review', 'v1']),
        0,
      );
      expectCall(gateway.calls.single, 'admin_restore_review', {
        'p_review_id': 'v1',
      });
      expect(terminal.lines.last, contains('substituída'));
      gateway.functions['admin_restore_review'] = (_) =>
          restoredReview('published');
      expect(
        await runner.run(['restore', '--env', 'local', '--review', 'v1']),
        0,
      );
      expect(terminal.lines.last, 'avaliação v1: devolvida (published).');
    });

    test('a reply that is not public is shown', () async {
      gateway.functions['admin_restore_review'] = (_) =>
          restoredReview('published')
            ..['reply'] = {
              'body': 'Obrigada!',
              'updated_at': '2026-12-02T10:00:00+00:00',
              'edited': false,
              'public': false,
              'not_public_reason': 'author_account_deleted',
            };
      expect(
        await runner.run(['restore', '--env', 'local', '--review', 'v1']),
        0,
      );
      expect(
        terminal.lines.last,
        '  a resposta do salão não é pública (author_account_deleted).',
      );
    });

    test('a refusal of the database is explained', () async {
      gateway.functions['admin_restore_review'] = (_) =>
          const RemoteError('review_not_taken_down', sqlState: 'P0001');
      expect(
        await runner.run(['restore', '--env', 'local', '--review', 'v1']),
        1,
      );
      expect(
        terminal.warnings.single,
        'Erro do banco: a avaliação não está tirada do ar '
        '(review_not_taken_down).',
      );
    });

    test('a reason the database finds too long is explained', () async {
      gateway.functions['admin_take_down_review'] = (_) =>
          const RemoteError('reason_too_long', sqlState: 'P0001');
      expect(
        await runner.run([
          'takedown',
          '--env',
          'local',
          '--review',
          'v1',
          '--reason',
          _reason,
        ]),
        1,
      );
      expect(
        terminal.warnings.single,
        'Erro do banco: o motivo pode ter no máximo 300 caracteres '
        '(reason_too_long).',
      );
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
          _reason,
        ]),
        64,
      );
      expect(connections, 0);
    });
  });

  group('takedown and restore of a review photo', () {
    setUp(() {
      gateway.functions['admin_take_down_review_photo'] = (_) =>
          adminFixture('admin_take_down_review_photo');
      gateway.functions['admin_restore_review_photo'] = (_) =>
          adminFixture('admin_restore_review_photo');
    });

    test('closes and opens the reading, moving no file', () async {
      expect(
        await runner.run([
          'takedown',
          '--env',
          'local',
          '--review-photo',
          'p1',
          '--reason',
          _photoReason,
        ]),
        0,
      );
      expectCall(gateway.calls.single, 'admin_take_down_review_photo', {
        'p_photo_id': 'p1',
        'p_reason': _photoReason,
      });
      expect(terminal.lines.last, contains('deixam de ser lidas'));
      expect(terminal.lines.last, contains('a1.sm.jpg'));

      expect(
        await runner.run(['restore', '--env', 'local', '--review-photo', 'p1']),
        0,
      );
      expectCall(gateway.calls.last, 'admin_restore_review_photo', {
        'p_photo_id': 'p1',
      });
      expect(terminal.lines.last, contains('voltam a ser lidas'));
      expect(gateway.uploads, isEmpty);
      expect(gateway.removed, isEmpty);
    });

    test('a photo already taken down still succeeds', () async {
      final args = [
        'takedown',
        '--env',
        'local',
        '--review-photo',
        'p1',
        '--reason',
        _photoReason,
      ];
      expect(await runner.run(args), 0);
      expect(await runner.run(args), 0);
      expect(gateway.calls, hasLength(2));
    });

    test('a refusal of the database is explained', () async {
      gateway.functions['admin_take_down_review_photo'] = (_) =>
          const RemoteError('not_found', sqlState: 'P0002');
      expect(
        await runner.run([
          'takedown',
          '--env',
          'local',
          '--review-photo',
          'p9',
          '--reason',
          _photoReason,
        ]),
        1,
      );
      expect(
        terminal.warnings.single,
        'Erro do banco: o id não existe (not_found).',
      );
    });
  });

  group('dismiss', () {
    test('refuses the request of the salon with the reason', () async {
      gateway.functions['admin_dismiss_review_report'] = (_) =>
          adminFixture('admin_dismiss_review_report');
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
      expect(terminal.lines.last, contains('não pede de novo'));
    });

    test('closes the system entry', () async {
      final answer = copyOf(adminFixture('admin_dismiss_review_report'));
      (answer['report'] as Map)['reason'] = systemReportReason;
      gateway.functions['admin_dismiss_review_report'] = (_) => answer;
      expect(
        await runner.run([
          'dismiss',
          '--env',
          'local',
          '--report',
          'r2',
          '--reason',
          'O salão vai corrigir a falta',
        ]),
        0,
      );
      expect(terminal.lines.last, startsWith('entrada do sistema'));
    });

    test('a request already decided is explained', () async {
      gateway.functions['admin_dismiss_review_report'] = (_) =>
          const RemoteError('report_not_open', sqlState: 'P0001');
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
      expect(terminal.warnings.single, contains('já foi decidido'));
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
        connect: (env, terminal, {email, enrolling = false}) async =>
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
      expect(
        terminal.warnings.single,
        'Erro do banco: esta conta não é admin da Horélia (forbidden).',
      );
      expect(gateway.closed, isTrue);
    });
  });

  test('no review text outside the reviews listing', () async {
    gateway.functions['admin_take_down_review'] = (_) =>
        takenDownReview(_reason)..['body'] = _body;
    gateway.functions['admin_restore_review'] = (_) =>
        restoredReview('published')..['body'] = _body;
    await runner.run([
      'takedown',
      '--env',
      'local',
      '--review',
      'v1',
      '--reason',
      _reason,
    ]);
    await runner.run(['restore', '--env', 'local', '--review', 'v1']);
    expect(gateway.calls, hasLength(2));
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
