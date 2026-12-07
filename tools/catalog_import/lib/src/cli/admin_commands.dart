part of 'commands.dart';

// The commands of spec 010 (contracts/app.md, "Ferramenta do admin").

class _LoginCommand extends _Base {
  _LoginCommand(super.runner_);

  @override
  String get name => 'login';

  @override
  String get description =>
      'Confere a entrada do admin: o token da verificação (quando o projeto '
      'pede), o código do e-mail e o código do app autenticador. A sessão '
      'não fica guardada: todo comando entra do mesmo jeito.';

  @override
  Future<int> run() => withAdmin((gateway) async {
    out.say('Entrada conferida.');
    return 0;
  });
}

/// A command that only groups others (`mfa`, `salon`...).
class _Group extends Command<int> {
  _Group(this.name, this.description, List<Command<int>> commands) {
    commands.forEach(addSubcommand);
  }

  @override
  final String name;

  @override
  final String description;
}

class _MfaEnrollCommand extends _Base {
  _MfaEnrollCommand(super.runner_);

  @override
  String get name => 'enroll';

  @override
  String get description =>
      'Cria o segundo fator do admin: mostra a chave e o endereço otpauth:// '
      'para o app autenticador, confirma com um código do app e mostra os 10 '
      'códigos de recuperação uma vez (ADR-0038).';

  @override
  Future<int> run() => withAdmin(enrolling: true, (gateway) async {
    final factors = await gateway.totpFactors();
    if (factors.any((f) => f.verified)) {
      out.warn(
        'Esta conta já tem o segundo fator. Para trocar de celular, use um '
        'código de recuperação no login (ele apaga o fator) e rode '
        '`mfa enroll` de novo.',
      );
      return 1;
    }
    // A factor left unconfirmed by an enrollment that stopped halfway.
    for (final leftover in factors) {
      await gateway.removeFactor(leftover.id);
    }
    final enrollment = await gateway.enrollTotp();
    out
      ..say('No app autenticador, adicione uma conta com este endereço:')
      ..say('  ${enrollment.uri}')
      ..say('ou digite a chave: ${enrollment.secret}')
      ..say('A chave e o endereço não ficam guardados em lugar nenhum.');
    for (var ask = 1; ask <= secondStepAsks; ask++) {
      final code = await out.ask('Código de 6 dígitos do app:');
      if (!RegExp(r'^\d{6}$').hasMatch(code)) {
        out.warn('O código do app tem 6 dígitos.');
        continue;
      }
      try {
        await gateway.verifySecondStep(enrollment.id, code);
        return await _recoveryCodes(gateway);
      } on RemoteError catch (e) {
        if (e.code == secondStepLocked) {
          out.warn('Muitos códigos errados: tente de novo mais tarde.');
          return 1;
        }
        if (e.code != secondStepInvalid) rethrow;
        out.warn('O código não confere.');
      }
    }
    out.warn('O fator não foi confirmado; rode `mfa enroll` de novo.');
    return 1;
  });

  Future<int> _recoveryCodes(AdminSession gateway) async {
    final answer = await gateway.rpc('create_recovery_codes');
    final codes = [
      if (answer is List)
        for (final code in answer)
          if (code is String) code,
    ];
    if (codes.isEmpty) {
      throw const RemoteError(
        'unexpected_answer',
        detail: 'create_recovery_codes não devolveu os códigos',
      );
    }
    out
      ..say('Segundo fator criado e conferido.')
      ..say('Códigos de recuperação (cada um vale uma vez):');
    for (final code in codes) {
      out.say('  $code');
    }
    out
      ..say(
        'Guarde os códigos fora deste computador (papel ou cofre de senhas): '
        'eles não aparecem de novo.',
      )
      ..say(
        'Com o fator criado, a trava do segundo passo do admin já pode ser '
        'ligada no SQL Editor.',
      );
    return 0;
  }
}

class _MfaResetCommand extends _Base {
  _MfaResetCommand(super.runner_) : super(adminEmail: false) {
    argParser
      ..addOption(
        'email',
        mandatory: true,
        help: 'o e-mail da pessoa que perdeu o segundo fator',
      )
      ..addOption(
        'reason',
        mandatory: true,
        help: 'como a identidade foi conferida fora do app (fica no histórico)',
      );
  }

  @override
  String get name => 'reset';

  @override
  String get description =>
      'Zera o segundo fator de uma pessoa, depois de conferir quem ela é '
      'fora do app: o banco registra o pedido, a função second-step apaga '
      'os fatores e a pessoa recebe um aviso por e-mail (FR-026).';

  @override
  Future<int> run() {
    final email = option('email').trim().toLowerCase();
    final reason = option('reason').trim();
    if (reason.isEmpty) throw const MissingOption('reason');
    return withAdmin((gateway) async {
      final answer = await gateway.rpc('admin_reset_second_factor', {
        'p_email': email,
        'p_reason': reason,
      });
      final request = _requestId(answer);
      try {
        await gateway.invoke('second-step/admin-reset', {
          'request_id': request,
        });
      } on RemoteError catch (e) {
        out.warn(
          'O pedido $request ficou registrado, mas os fatores não foram '
          'apagados (${e.code}). Rode o comando de novo.',
        );
        return 1;
      }
      out.say(
        'Segundo fator de $email zerado. A pessoa recebe o aviso por e-mail '
        'e cria outro no próximo acesso.',
      );
      return 0;
    });
  }

  /// The id of the request: the bare uuid, or `request_id` (or `id`) of a
  /// row.
  static String _requestId(Object? answer) {
    final row = answer is List && answer.length == 1 ? answer.single : answer;
    final id = row is Map ? row['request_id'] ?? row['id'] : row;
    if (id is String && id.isNotEmpty) return id;
    throw const RemoteError(
      'unexpected_answer',
      detail: 'admin_reset_second_factor não devolveu o pedido',
    );
  }
}
