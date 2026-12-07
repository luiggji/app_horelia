import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late FakeTerminal terminal;
  late FakeGateway gateway;
  final asked = <bool>[];

  CatalogCommandRunner runner(List<String> answers) {
    terminal = FakeTerminal(answers);
    return CatalogCommandRunner(
      terminal: terminal,
      connect: (env, terminal, {email, enrolling = false}) async {
        expect(env, 'local');
        asked.add(enrolling);
        return gateway;
      },
    );
  }

  setUp(() {
    gateway = FakeGateway();
    asked.clear();
  });

  final codes = [for (var i = 0; i < 10; i++) 'CODE-$i'];

  group('mfa enroll', () {
    test('shows the key and the address, confirms with a code of the app '
        'and shows the 10 recovery codes once (T094)', () async {
      gateway.functions['create_recovery_codes'] = (_) => codes;
      final code = await runner(['111111'])
          .run(['mfa', 'enroll', '--env', 'local']);
      expect(code, 0);
      expect(asked, [true]);
      expect(gateway.auth, ['enroll', 'second:factor-new:111111']);
      expect(gateway.factors.single.verified, isTrue);
      expect(
        terminal.lines,
        containsAll([
          '  otpauth://totp/Hor%C3%A9lia:admin?secret=JBSWY3DPEHPK3PXP',
          'ou digite a chave: JBSWY3DPEHPK3PXP',
          for (final c in codes) '  $c',
        ]),
      );
      expect(gateway.calls.single.$1, 'create_recovery_codes');
      expect(gateway.closed, isTrue);
    });

    test('removes a factor left unconfirmed before creating one', () async {
      gateway
        ..factors.add(const TotpFactor('old', verified: false))
        ..functions['create_recovery_codes'] = (_) => codes;
      expect(
        await runner(['111111']).run(['mfa', 'enroll', '--env', 'local']),
        0,
      );
      expect(gateway.auth.take(2), ['remove:old', 'enroll']);
    });

    test('an account with the factor is told how to change it', () async {
      gateway.factors.add(const TotpFactor('f', verified: true));
      expect(await runner([]).run(['mfa', 'enroll', '--env', 'local']), 1);
      expect(gateway.auth, isEmpty);
      expect(terminal.warnings.single, contains('código de recuperação'));
    });

    test(
      'a wrong code is asked again; three wrong ones stop with no codes',
      () async {
        gateway.secondStep = (_) =>
            const RemoteError(secondStepInvalid, sqlState: '409');
        final code = await runner(['12', '111111', '222222'])
            .run(['mfa', 'enroll', '--env', 'local']);
        expect(code, 1);
        expect(terminal.warnings, [
          'O código do app tem 6 dígitos.',
          'O código não confere.',
          'O código não confere.',
          'O fator não foi confirmado; rode `mfa enroll` de novo.',
        ]);
        expect(gateway.calls, isEmpty);
      },
    );

    test('the lock stops at once', () async {
      gateway.secondStep = (_) =>
          const RemoteError(secondStepLocked, sqlState: '409');
      expect(
        await runner(['111111']).run(['mfa', 'enroll', '--env', 'local']),
        1,
      );
      expect(terminal.warnings.single, contains('Muitos códigos errados'));
    });
  });

  group('mfa reset', () {
    test('records the request and has second-step delete the factors '
        '(FR-026)', () async {
      gateway.functions['admin_reset_second_factor'] = (_) => 'req-1';
      final code = await runner([]).run([
        'mfa',
        'reset',
        '--env',
        'local',
        '--email',
        'Marta@Salao.com',
        '--reason',
        'identidade conferida por vídeo',
      ]);
      expect(code, 0);
      expect(asked, [false]);
      expect(gateway.calls.map((c) => c.$1), [
        'admin_reset_second_factor',
        'edge:second-step/admin-reset',
      ]);
      expect(gateway.calls.first.$2, {
        'p_email': 'marta@salao.com',
        'p_reason': 'identidade conferida por vídeo',
      });
      expect(gateway.calls.last.$2, {'request_id': 'req-1'});
      expect(terminal.lines.single, contains('marta@salao.com zerado'));
    });

    test('a row with request_id is read too; a failure of the function '
        'keeps the request and says to run again', () async {
      gateway.functions['admin_reset_second_factor'] = (_) => [
        {'request_id': 'req-2'},
      ];
      gateway.edge['second-step/admin-reset'] = (_) =>
          const RemoteError('reset_failed', sqlState: '503');
      final code = await runner([]).run([
        'mfa',
        'reset',
        '--env',
        'local',
        '--email',
        'marta@salao.com',
        '--reason',
        'identidade conferida por vídeo',
      ]);
      expect(code, 1);
      expect(terminal.warnings.single, contains('req-2'));
      expect(terminal.warnings.single, contains('reset_failed'));
    });

    test('without --reason, nothing is asked of the database', () async {
      final code = await runner(
        [],
      ).run(['mfa', 'reset', '--env', 'local', '--email', 'marta@salao.com']);
      expect(code, 64);
      expect(asked, isEmpty);
    });
  });
}
