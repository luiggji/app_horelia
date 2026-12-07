import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  final page = Uri.parse(
    'https://negocios.pages.dev/turnstile.html?sitekey=1x00000000000000000000AA',
  );
  late FakeGateway gateway;
  late List<Uri> opened;

  setUp(() {
    gateway = FakeGateway()
      ..factors.add(const TotpFactor('factor-1', verified: true));
    opened = [];
  });

  Future<SecondStep> signIn(
    FakeTerminal terminal, {
    Uri? turnstile,
    bool enrolling = false,
  }) => signInAsAdmin(
    gateway,
    terminal,
    turnstilePage: turnstile,
    enrolling: enrolling,
    openUrl: (url) async => opened.add(url),
  );

  test('login: the pasted Turnstile token, the e-mail code and the code of '
      'the app, through second-step /verify (FR-027, FR-030)', () async {
    final terminal = FakeTerminal([
      'Admin@Horelia.com.br',
      'token-da-pagina',
      '123456',
      '654321',
    ]);
    final step = await signIn(terminal, turnstile: page);
    expect(step, SecondStep.verified);
    expect(opened, [page]);
    expect(terminal.lines.first, contains(page.toString()));
    expect(gateway.auth, [
      'send:admin@horelia.com.br:token-da-pagina',
      'verify:123456',
      'second:factor-1:654321',
    ]);
    // The admin role is checked after the second step, with its token.
    expect(gateway.calls.single.$1, 'admin_get_import_state');
  });

  test('without the Turnstile page, the code goes without a token', () async {
    await signIn(FakeTerminal(['admin@horelia.com.br', '123456', '654321']));
    expect(opened, isEmpty);
    expect(gateway.auth.first, 'send:admin@horelia.com.br:null');
  });

  test('an empty token stops before the code is sent', () async {
    final terminal = FakeTerminal(['admin@horelia.com.br', '']);
    await expectLater(
      signIn(terminal, turnstile: page),
      throwsA(isA<ConfigError>()),
    );
    expect(gateway.auth, isEmpty);
  });

  test('a wrong code of the app is asked again, up to three times', () async {
    gateway.secondStep = (code) => code == '222222'
        ? null
        : const RemoteError(secondStepInvalid, sqlState: '409');
    final terminal = FakeTerminal([
      'admin@horelia.com.br',
      '123456',
      '111111',
      '222222',
    ]);
    expect(await signIn(terminal), SecondStep.verified);
    expect(terminal.warnings, ['O código não confere.']);

    gateway.auth.clear();
    gateway.secondStep = (_) =>
        const RemoteError(secondStepInvalid, sqlState: '409');
    await expectLater(
      signIn(FakeTerminal(['a@b.com', '123456', '111111', '111111', '111111'])),
      throwsA(
        isA<ConfigError>().having(
          (e) => e.message,
          'message',
          contains('second_step_invalid'),
        ),
      ),
    );
    expect(gateway.auth.where((s) => s.startsWith('second:')), hasLength(3));
  });

  test('the lock stops at once and shows its end in UTC', () async {
    gateway.secondStep = (_) => const RemoteError(
      secondStepLocked,
      detail: '2026-12-07T18:45:00Z',
      sqlState: '409',
    );
    await expectLater(
      signIn(FakeTerminal(['a@b.com', '123456', '111111'])),
      throwsA(
        isA<ConfigError>().having(
          (e) => e.message,
          'message',
          contains('18:45 UTC de 07/12/2026'),
        ),
      ),
    );
    expect(gateway.auth.where((s) => s.startsWith('second:')), hasLength(1));
  });

  test('a recovery code removes the factor and asks for mfa enroll', () async {
    gateway.recovery = (_) => null;
    final terminal = FakeTerminal(['a@b.com', '123456', 'ABCD-EFGH-JK']);
    expect(await signIn(terminal), SecondStep.recovered);
    expect(gateway.auth.last, 'recover:ABCD-EFGH-JK');
    expect(gateway.factors, isEmpty);
    expect(terminal.warnings.first, contains('mfa enroll'));
  });

  test(
    'an account without the factor is warned; the database decides',
    () async {
      gateway.factors.clear();
      final terminal = FakeTerminal(['a@b.com', '123456']);
      expect(await signIn(terminal), SecondStep.none);
      expect(terminal.warnings.single, contains('mfa enroll'));
      expect(gateway.calls.single.$1, 'admin_get_import_state');
    },
  );

  test('a refusal of the admin role names the second factor too', () async {
    gateway.functions['admin_get_import_state'] = (_) =>
        const RemoteError('forbidden', sqlState: '42501');
    await expectLater(
      signIn(FakeTerminal(['a@b.com', '123456', '654321'])),
      throwsA(
        isA<ConfigError>().having(
          (e) => e.message,
          'message',
          allOf(contains('admin'), contains('mfa enroll')),
        ),
      ),
    );
  });

  test('enrolling: no factor is fine and the role is not checked', () async {
    gateway.factors.clear();
    final terminal = FakeTerminal(['a@b.com', '123456']);
    expect(await signIn(terminal, enrolling: true), SecondStep.none);
    expect(terminal.warnings, isEmpty);
    expect(gateway.calls, isEmpty);
  });

  test('the login command signs in and closes the session', () async {
    final terminal = FakeTerminal();
    final runner = CatalogCommandRunner(
      terminal: terminal,
      connect: (env, terminal, {email, enrolling = false}) async {
        expect((env, email, enrolling), ('local', 'a@b.com', false));
        return gateway;
      },
    );
    expect(
      await runner.run(['login', '--env', 'local', '--email', 'a@b.com']),
      0,
    );
    expect(terminal.lines, ['Entrada conferida.']);
    expect(gateway.closed, isTrue);
  });
}
