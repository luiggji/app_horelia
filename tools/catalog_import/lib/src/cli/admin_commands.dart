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

/// The legal documents with versions (spec 003 and spec 010, R13).
const List<String> legalDocumentKinds = [
  'terms',
  'privacy',
  'establishment_terms',
];

class _SalonCreateCommand extends _Base {
  _SalonCreateCommand(super.runner_) {
    argParser
      ..addOption('name', mandatory: true, help: 'o nome do salão')
      ..addOption(
        'kind',
        mandatory: true,
        allowed: {...establishmentKinds.values},
        help: 'o tipo do estabelecimento',
      )
      ..addOption(
        'owner-email',
        mandatory: true,
        help: 'o e-mail da dona, que recebe o convite',
      );
  }

  @override
  String get name => 'create';

  @override
  String get description =>
      'Cria o rascunho do salão, sem dona, e manda o convite de dona por '
      'e-mail (admin_create_establishment_draft; US-100). O resto a dona '
      'preenche no Horélia Negócios.';

  @override
  Future<int> run() {
    final salonName = option('name').trim();
    final email = option('owner-email').trim().toLowerCase();
    if (salonName.isEmpty) throw const MissingOption('name');
    return withAdmin((gateway) async {
      final answer = await gateway.rpc('admin_create_establishment_draft', {
        'p_name': salonName,
        'p_kind': option('kind'),
        'p_owner_email': email,
      });
      final row = answer is List && answer.length == 1 ? answer.single : answer;
      final id = row is Map ? row['establishment_id'] : null;
      if (id is! String) {
        throw const RemoteError(
          'unexpected_answer',
          detail: 'admin_create_establishment_draft não devolveu o salão',
        );
      }
      final rows = await gateway.select(
        'establishments',
        'slug',
        equals: {'id': id},
      );
      final slug = rows.isEmpty ? null : rows.single['slug'];
      out.say(
        'Rascunho "$salonName" criado'
        '${slug == null ? '' : ' com o endereço $slug'}; convite de dona '
        'enviado a $email.',
      );
      return 0;
    });
  }
}

class _SalonInviteOwnerCommand extends _Base {
  _SalonInviteOwnerCommand(super.runner_) : super(adminEmail: false) {
    argParser
      ..addOption('slug', mandatory: true, help: 'o endereço do salão')
      ..addOption('email', mandatory: true, help: 'o e-mail da dona');
  }

  @override
  String get name => 'invite-owner';

  @override
  String get description =>
      'Convida a dona de um rascunho criado pela importação '
      '(admin_invite_owner).';

  @override
  Future<int> run() {
    final email = option('email').trim().toLowerCase();
    return withAdmin((gateway) async {
      final salon = await salonBySlug(gateway, option('slug'));
      await gateway.rpc('admin_invite_owner', {
        'p_establishment_id': salon['id'],
        'p_email': email,
      });
      out.say('${salon['slug']}: convite de dona enviado a $email.');
      return 0;
    });
  }
}

class _SalonSetLocationCommand extends _Base {
  _SalonSetLocationCommand(super.runner_) {
    argParser
      ..addOption('slug', mandatory: true, help: 'o endereço do salão')
      ..addOption('lat', mandatory: true, help: 'a latitude, como -23.1234')
      ..addOption('lng', mandatory: true, help: 'a longitude, como -49.9876')
      ..addOption(
        'reason',
        mandatory: true,
        help: 'de onde veio o ponto (fica no histórico)',
      );
  }

  @override
  String get name => 'set-location';

  @override
  String get description =>
      'Põe o ponto do salão no mapa enquanto o mapa do Negócios está '
      'desligado (escolha P1-A; admin_set_establishment_location).';

  @override
  Future<int> run() {
    final lat = double.tryParse(option('lat').replaceAll(',', '.'));
    final lng = double.tryParse(option('lng').replaceAll(',', '.'));
    if (lat == null || lat.abs() > 90 || lng == null || lng.abs() > 180) {
      throw UsageException(
        '--lat de -90 a 90 e --lng de -180 a 180, com ponto decimal',
        usage,
      );
    }
    final reason = option('reason').trim();
    if (reason.isEmpty) throw const MissingOption('reason');
    return withAdmin((gateway) async {
      final salon = await salonBySlug(gateway, option('slug'));
      await gateway.rpc('admin_set_establishment_location', {
        'p_establishment_id': salon['id'],
        'p_lat': lat,
        'p_lng': lng,
        'p_reason': reason,
      });
      out.say('${salon['slug']}: ponto no mapa em $lat, $lng.');
      return 0;
    });
  }
}

class _PlanActivateCommand extends _Base {
  _PlanActivateCommand(super.runner_) {
    argParser
      ..addOption('slug', mandatory: true, help: 'o endereço do salão')
      ..addOption(
        'plan',
        mandatory: true,
        allowed: {...plans.values},
        help: 'o código do plano',
      );
  }

  @override
  String get name => 'activate';

  @override
  String get description =>
      'Ativa o plano do salão: o teste de 30 dias termina '
      '(admin_activate_plan; R12).';

  @override
  Future<int> run() => withAdmin((gateway) async {
    final salon = await salonBySlug(gateway, option('slug'));
    await gateway.rpc('admin_activate_plan', {
      'p_establishment_id': salon['id'],
      'p_plan_code': option('plan'),
    });
    out.say('${salon['slug']}: plano ${option('plan')} ativado.');
    return 0;
  });
}

class _TrialExtendCommand extends _Base {
  _TrialExtendCommand(super.runner_) {
    argParser
      ..addOption('slug', mandatory: true, help: 'o endereço do salão')
      ..addOption('days', mandatory: true, help: 'quantos dias a mais')
      ..addOption(
        'reason',
        mandatory: true,
        help: 'por que o teste foi estendido (fica no histórico)',
      );
  }

  @override
  String get name => 'extend';

  @override
  String get description =>
      'Estende o teste de 30 dias do salão (admin_extend_trial; R12).';

  @override
  Future<int> run() {
    final days = int.tryParse(option('days'));
    if (days == null || days < 1) {
      throw UsageException('--days é um número inteiro de dias', usage);
    }
    final reason = option('reason').trim();
    if (reason.isEmpty) throw const MissingOption('reason');
    return withAdmin((gateway) async {
      final salon = await salonBySlug(gateway, option('slug'));
      await gateway.rpc('admin_extend_trial', {
        'p_establishment_id': salon['id'],
        'p_days': days,
        'p_reason': reason,
      });
      out.say('${salon['slug']}: teste estendido em $days dia(s).');
      return 0;
    });
  }
}

class _TermsPublishCommand extends _Base {
  _TermsPublishCommand(super.runner_) {
    argParser
      ..addOption(
        'kind',
        mandatory: true,
        allowed: legalDocumentKinds,
        help: 'termos da conta, privacidade ou termos do estabelecimento',
      )
      ..addOption('version', mandatory: true, help: 'a versão, como 2027-01')
      ..addOption(
        'summary',
        mandatory: true,
        help: 'o resumo do que mudou, que a pessoa lê antes de aceitar',
      );
  }

  @override
  String get name => 'publish';

  @override
  String get description =>
      'Publica uma versão nova dos termos (admin_publish_legal_version; '
      'R13). Com a página do texto já no ar: a partir daí, o aceite é '
      'pedido.';

  @override
  Future<int> run() {
    final version = option('version').trim();
    final summary = option('summary').trim();
    if (version.isEmpty) throw const MissingOption('version');
    if (summary.isEmpty) throw const MissingOption('summary');
    return withAdmin((gateway) async {
      await gateway.rpc('admin_publish_legal_version', {
        'p_kind': option('kind'),
        'p_version': version,
        'p_change_summary': summary,
      });
      out.say('${option('kind')}: versão $version publicada.');
      return 0;
    });
  }
}
