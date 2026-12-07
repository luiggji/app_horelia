import 'dart:io';

import 'package:horelia_catalog_import/src/cli/terminal.dart';
import 'package:horelia_catalog_import/src/remote/admin_auth.dart';
import 'package:horelia_catalog_import/src/remote/gateway.dart';
import 'package:horelia_catalog_import/src/remote/project_config.dart';

/// Opens a session as the admin on [env]. With [enrolling], the account may
/// still lack the second factor and is not checked for the admin role
/// (`mfa enroll` creates the factor first).
typedef Connect = Future<AdminSession> Function(
  String env,
  Terminal terminal, {
  String? email,
  bool enrolling,
});

/// Opens [url] in the browser of the computer; a failure is fine, the
/// address is on the screen.
typedef OpenUrl = Future<void> Function(Uri url);

/// How the second step of the sign-in ended.
enum SecondStep {
  /// The code of the app matched: the session is `aal2`.
  verified,

  /// The account has no confirmed factor yet: the session stays `aal1`.
  none,

  /// A recovery code was spent: the factors left Auth and the session
  /// stays `aal1` until `mfa enroll`.
  recovered,
}

/// The admin signs in with the 6-digit code that goes to her e-mail
/// (ADR-0011), with the publishable key of `apps/cliente/config/<env>.json`,
/// the Turnstile token pasted from `turnstile.html` (ADR-0039) and the code
/// of the authenticator app (ADR-0038). No secret key and no token are
/// taken by parameter: in the cloud, only whoever reads the admin's e-mail
/// and holds her phone can act as the admin.
Future<AdminSession> connectAsAdmin(
  String env,
  Terminal terminal, {
  String? email,
  bool enrolling = false,
}) async {
  final config = ProjectConfig.load(
    env,
    repositoryRoot: findRepositoryRoot(Directory.current.path),
    environment: Platform.environment,
  );
  final gateway = SupabaseGateway.connect(config);
  try {
    await signInAsAdmin(
      gateway,
      terminal,
      turnstilePage: config.turnstilePage,
      email: email,
      enrolling: enrolling,
    );
  } on Object {
    await gateway.close();
    rethrow;
  }
  terminal.say('Conectado a ${config.url} como admin.');
  return gateway;
}

/// How many times the code of the app is asked before giving up (the
/// database locks after 5 wrong ones in a row).
const int secondStepAsks = 3;

/// The sign-in of the admin on [session]: the Turnstile token (when
/// [turnstilePage] is set), the code of the e-mail and the second step.
/// Without [enrolling], an account that is not an admin (or lacks the second
/// step the database asks) is refused with a [ConfigError].
Future<SecondStep> signInAsAdmin(
  AdminSession session,
  Terminal terminal, {
  Uri? turnstilePage,
  String? email,
  bool enrolling = false,
  OpenUrl openUrl = openInBrowser,
}) async {
  try {
    final address = (email ?? await terminal.ask('E-mail do admin:'))
        .toLowerCase();
    String? captcha;
    if (turnstilePage != null) {
      terminal.say(
        'Abra $turnstilePage no navegador, espere a verificação e copie o '
        'token (vale 5 minutos e uma vez).',
      );
      await openUrl(turnstilePage);
      captcha = await terminal.ask('Token da verificação:');
      if (captcha.isEmpty) {
        throw const ConfigError('sem o token da verificação, o código não sai');
      }
    }
    await session.sendCode(address, captchaToken: captcha);
    final code = await terminal.ask('Código de 6 dígitos enviado a $address:');
    await session.verifyCode(address, code);
    final step = await _secondStep(session, terminal);
    if (step != SecondStep.verified && !enrolling) {
      terminal.warn(
        'Esta conta não tem o segundo fator: rode `mfa enroll`. Sem ele, as '
        'ações de admin são recusadas quando a trava do segundo passo do '
        'admin estiver ligada.',
      );
    }
    if (!enrolling) {
      // Any function of the admin refuses whoever is not one (42501), and
      // with the lock on, whoever is not at aal2 (FR-027).
      await session.rpc('admin_get_import_state', {'p_slug': ''});
    }
    return step;
  } on RemoteError catch (e) {
    if (e.forbidden) {
      throw const ConfigError(
        'esta conta não tem o papel de admin (ou o banco pede o segundo '
        'fator: rode `mfa enroll`)',
      );
    }
    throw ConfigError('não foi possível entrar: ${e.code}');
  }
}

/// The code of the app for the first confirmed factor, asked up to
/// [secondStepAsks] times; an answer that is not 6 digits is taken as a
/// recovery code.
Future<SecondStep> _secondStep(AdminSession session, Terminal terminal) async {
  final factor = (await session.totpFactors())
      .where((f) => f.verified)
      .firstOrNull;
  if (factor == null) return SecondStep.none;
  for (var ask = 1; ask <= secondStepAsks; ask++) {
    final answer = await terminal.ask(
      'Código do app autenticador (ou um código de recuperação):',
    );
    try {
      if (RegExp(r'^\d{6}$').hasMatch(answer)) {
        await session.verifySecondStep(factor.id, answer);
        terminal.say('Segundo fator conferido.');
        return SecondStep.verified;
      }
      await session.recover(answer);
      terminal.warn(
        'Código de recuperação aceito: o segundo fator desta conta foi '
        'apagado. Crie outro agora com `mfa enroll`.',
      );
      return SecondStep.recovered;
    } on RemoteError catch (e) {
      if (e.code == secondStepLocked) {
        throw ConfigError(
          'muitos códigos errados: tente de novo depois de '
          '${_utc(e.detail)} (second_step_locked)',
        );
      }
      if (e.code != secondStepInvalid) rethrow;
      terminal.warn('O código não confere.');
    }
  }
  throw const ConfigError('o código do app não conferiu (second_step_invalid)');
}

String _utc(String? timestamp) {
  final parsed = timestamp == null ? null : DateTime.tryParse(timestamp);
  if (parsed == null) return 'alguns minutos';
  final utc = parsed.toUtc();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(utc.hour)}:${two(utc.minute)} UTC de '
      '${two(utc.day)}/${two(utc.month)}/${utc.year}';
}

/// Opens [url] with the browser of the system; any failure is ignored (the
/// address is on the screen). Nothing goes through a shell: an address with
/// `&` or `|` (from `TURNSTILE_PAGE_URL`) is never run as a command (B7 of
/// the security review of spec 010).
Future<void> openInBrowser(Uri url) async {
  final command = browserCommand(url, os: Platform.operatingSystem);
  if (command == null) return;
  try {
    await Process.run(command.$1, command.$2);
  } on ProcessException {
    // The address is on the screen.
  }
}

/// The program and arguments that open [url] on [os] (the values of
/// `Platform.operatingSystem`), run without a shell; `null` for an address
/// that is not `https` (or `http` on this computer, for the local stack).
/// On Windows, `rundll32 url.dll,FileProtocolHandler` hands the address to
/// the default browser without `cmd`.
(String, List<String>)? browserCommand(Uri url, {required String os}) {
  final local =
      url.isScheme('http') &&
      const {'localhost', '127.0.0.1', '::1', '[::1]'}.contains(url.host);
  if (!(url.isScheme('https') || local) ||
      url.host.isEmpty ||
      url.userInfo.isNotEmpty) {
    return null;
  }
  final address = url.toString();
  return switch (os) {
    'macos' => ('open', [address]),
    'windows' => ('rundll32', ['url.dll,FileProtocolHandler', address]),
    _ => ('xdg-open', [address]),
  };
}
