import 'dart:io';
import 'dart:math';

import 'package:args/command_runner.dart';
import 'package:horelia_catalog_import/src/cli/connect.dart';
import 'package:horelia_catalog_import/src/cli/sheet_check.dart';
import 'package:horelia_catalog_import/src/cli/terminal.dart';
import 'package:horelia_catalog_import/src/document/import_document.dart';
import 'package:horelia_catalog_import/src/importing/importer.dart';
import 'package:horelia_catalog_import/src/photos/photo_prep.dart';
import 'package:horelia_catalog_import/src/photos/random_name.dart';
import 'package:horelia_catalog_import/src/reconcile/reconciler.dart';
import 'package:horelia_catalog_import/src/remote/admin_auth.dart';
import 'package:horelia_catalog_import/src/remote/gateway.dart';
import 'package:horelia_catalog_import/src/remote/project_config.dart';
import 'package:horelia_catalog_import/src/reviews/review_moderation.dart';
import 'package:horelia_catalog_import/src/sheet/vocabulary.dart';
import 'package:horelia_catalog_import/src/sheet/workbook_writer.dart';
import 'package:path/path.dart' as p;

part 'admin_commands.dart';

/// The commands of `bin/catalog.dart` (contracts/import.md, "Comandos").
class CatalogCommandRunner extends CommandRunner<int> {
  /// The commands, talking through [terminal] and opening sessions with
  /// [connect].
  CatalogCommandRunner({
    Terminal terminal = const StdTerminal(),
    this.connect = connectAsAdmin,
  }) : terminal = PrintableTerminal(terminal),
       super(
         'catalog',
         'Importa o catálogo de um salão a partir da planilha da dona '
             '(spec 004, US-025) e decide os pedidos de análise de avaliações '
             '(spec 007, US-076).',
       ) {
    addCommand(_LoginCommand(this));
    addCommand(
      _Group('mfa', 'O segundo fator do admin e o de quem o perdeu.', [
        _MfaEnrollCommand(this),
        _MfaResetCommand(this),
      ]),
    );
    addCommand(_TemplateCommand(this));
    addCommand(_CheckCommand(this));
    addCommand(_ImportCommand(this));
    addCommand(_ListCommand(this));
    addCommand(
      _Group('salon', 'O rascunho, a dona e o ponto no mapa de um salão.', [
        _SalonCreateCommand(this),
        _SalonInviteOwnerCommand(this),
        _SalonSetLocationCommand(this),
      ]),
    );
    addCommand(
      _Group('plan', 'O plano do salão.', [
        _PlanCommand(this),
        _PlanActivateCommand(this),
      ]),
    );
    addCommand(
      _Group('trial', 'O teste de 30 dias do salão.', [
        _TrialExtendCommand(this),
      ]),
    );
    addCommand(
      _Group('terms', 'As versões dos termos e da privacidade.', [
        _TermsPublishCommand(this),
      ]),
    );
    addCommand(_ApproveCommand(this));
    addCommand(_PublishCommand(this));
    addCommand(_ModerationCommand(this, takeDown: true));
    addCommand(_ModerationCommand(this, takeDown: false));
    addCommand(_ReviewsCommand(this));
    addCommand(_DismissCommand(this));
    addCommand(_ReconcileCommand(this));
    addCommand(_NicheImagesCommand(this));
  }

  /// Where the tool talks: every line, of every command, goes through
  /// [printable] first.
  final Terminal terminal;

  /// How it signs in as the admin.
  final Connect connect;

  @override
  Future<int> run(Iterable<String> args) async {
    try {
      return await super.run(args) ?? 0;
    } on UsageException catch (e) {
      terminal.warn('${e.message}\n\n${e.usage}');
      return 64;
    } on MissingOption catch (e) {
      terminal.warn('falta --${e.name}');
      return 64;
    } on ReasonError catch (e) {
      terminal.warn(
        'Erro: o motivo precisa ter de 10 a 300 caracteres (${e.code}).',
      );
      return 64;
    } on ConfigError catch (e) {
      terminal.warn('Erro: ${e.message}');
      return 78;
    } on RemoteError catch (e) {
      final known = reviewRefusals[e.code];
      terminal.warn(
        known == null
            ? 'Erro do banco: $e'
            : 'Erro do banco: $known (${e.code}).',
      );
      return 1;
    }
  }
}

/// A mandatory option left out.
class MissingOption implements Exception {
  /// The option [name] is missing.
  const MissingOption(this.name);

  /// The name of the option.
  final String name;
}

abstract class _Base extends Command<int> {
  _Base(
    this.runner_, {
    bool env = true,
    bool envMandatory = true,
    this.adminEmail = true,
  }) {
    if (env) {
      argParser.addOption(
        'env',
        help: envMandatory
            ? 'local (pilha da CLI) ou stg (o projeto da nuvem)'
            : 'local ou stg: com ele, também pergunta ao banco se o salão '
                  'já edita pelo Negócios',
        mandatory: envMandatory,
      );
      if (adminEmail) {
        argParser.addOption(
          'email',
          help: 'o e-mail do admin (senão, é perguntado)',
        );
      }
    }
  }

  final CatalogCommandRunner runner_;

  /// Whether `--email` is the admin's own (otherwise the command uses it
  /// for someone else, and the admin's is asked in the sign-in).
  final bool adminEmail;

  Terminal get out => runner_.terminal;

  /// The value of option [name]; a mandatory one left out is a usage
  /// error, not a crash.
  String option(String name) {
    final value =
        argResults!.wasParsed(name) || argParser.defaultFor(name) != null
        ? argResults!.option(name)
        : null;
    if (value == null) throw MissingOption(name);
    return value;
  }

  /// Runs [body] with a session as the admin, closed at the end. With
  /// [enrolling], the session may lack the second factor (`mfa enroll`).
  Future<int> withAdmin(
    Future<int> Function(AdminSession gateway) body, {
    bool enrolling = false,
  }) async {
    final gateway = await runner_.connect(
      option('env'),
      out,
      email: adminEmail ? argResults!.option('email') : null,
      enrolling: enrolling,
    );
    try {
      return await body(gateway);
    } finally {
      await gateway.close();
    }
  }

  /// What the analysis of spec 001 shows of the salon
  /// (`get_establishment_review`): the owners and, when the same document
  /// is in another salon, a warning (spec 010, FR-057).
  Future<void> showReview(
    CatalogGateway gateway,
    Map<String, dynamic> salon,
  ) async {
    final answer = await gateway.rpc('get_establishment_review', {
      'p_establishment_id': salon['id'],
    });
    final row = answer is List && answer.isNotEmpty ? answer.first : answer;
    if (row is! Map) return;
    final owners = [
      for (final name in (row['owner_names'] as List? ?? const []))
        if (name is String && name.isNotEmpty) name,
    ];
    out.say('  dona: ${owners.isEmpty ? 'ainda sem dona' : owners.join(', ')}');
    final same = row['same_document_count'];
    if (same is int && same > 0) {
      out.warn(
        '  ${salon['slug']}: o mesmo documento (CPF ou CNPJ) está em mais '
        '$same salão(ões). Confira com a dona antes de aprovar.',
      );
    }
  }

  /// The salon with [slug], as the admin's policy reads it.
  Future<Map<String, dynamic>> salonBySlug(
    CatalogGateway gateway,
    String slug,
  ) async {
    final rows = await gateway.select(
      'establishments',
      'id, slug, name, status, listed, city, kind, accent_color, tagline, '
          'description, cover_path, logo_path',
      equals: {'slug': slug.toLowerCase()},
    );
    if (rows.isEmpty) throw ConfigError('nenhum salão com o endereço $slug');
    return rows.single;
  }
}

class _TemplateCommand extends _Base {
  _TemplateCommand(super.runner_) : super(env: false) {
    argParser.addOption(
      'out',
      defaultsTo: 'catalogo-horelia.xlsx',
      help: 'onde gravar o modelo',
    );
  }

  @override
  String get name => 'template';

  @override
  String get description =>
      'Gera o modelo catalogo-horelia.xlsx, com as listas de escolha e a aba '
      '"Como preencher".';

  @override
  Future<int> run() async {
    final file = File(option('out'))..writeAsBytesSync(writeCatalogWorkbook());
    out.say('Modelo gravado em ${file.path}.');
    return 0;
  }
}

abstract class _SheetCommand extends _Base {
  _SheetCommand(super.runner_, {super.envMandatory}) {
    argParser
      ..addOption('sheet', mandatory: true, help: 'a planilha (.xlsx)')
      ..addOption('photos', mandatory: true, help: 'a pasta das fotos');
  }

  Future<SheetCheck?> checked() async {
    out.say(
      'Conferindo ${option('sheet')} e as fotos de ${option('photos')}...',
    );
    final check = await checkSheet(option('sheet'), option('photos'));
    if (check.ok) {
      final services = check.salons.fold(0, (n, s) => n + s.services.length);
      final staff = check.salons.fold(0, (n, s) => n + s.staff.length);
      out.say(
        'Nenhum erro: ${check.salons.length} salão(ões), $services '
        'serviço(s), $staff profissional(is), ${check.photos.length} '
        'foto(s).',
      );
      return check;
    }
    out.warn('${check.issues.length} erro(s); nada foi enviado:');
    for (final issue in check.issues) {
      out.warn('  - ${issue.describe()}');
    }
    return null;
  }
}

class _CheckCommand extends _SheetCommand {
  _CheckCommand(super.runner_) : super(envMandatory: false);

  @override
  String get name => 'check';

  @override
  String get description =>
      'Confere a planilha e as fotos; sem --env, não entra no banco. Com '
      '--env, avisa o salão que já edita pelo Negócios (spec 009).';

  @override
  Future<int> run() async {
    final check = await checked();
    if (check == null) return 1;
    if (argResults!.option('env') == null) return 0;
    return await withAdmin((gateway) async {
      var failed = 0;
      for (final salon in check.salons) {
        try {
          final state = ImportState.fromJson(
            await gateway.rpc('admin_get_import_state', {'p_slug': salon.slug}),
          );
          if (state.salonEditedAt != null) {
            out.warn(
              '${salon.slug}: ${salonEditsNotice(state.salonEditedAt)} A '
              'importação só grava com --replace-salon-edits.',
            );
          }
        } on RemoteError catch (e) {
          failed++;
          out.warn('${salon.slug}: a importação vai recusar (${e.code}).');
        }
      }
      return failed == 0 ? 0 : 1;
    });
  }
}

class _ImportCommand extends _SheetCommand {
  _ImportCommand(super.runner_) {
    argParser
      ..addFlag(
        'submit',
        negatable: false,
        hide: true,
        help: 'saiu na spec 010: o envio para análise é da dona',
      )
      ..addFlag(
        'replace-salon-edits',
        negatable: false,
        help:
            'substitui o que o salão mudou pelo Negócios desde a última '
            'importação (fica no histórico)',
      );
  }

  @override
  String get name => 'import';

  @override
  String get description =>
      'Confere, envia as fotos novas e importa cada salão da planilha, tudo '
      'ou nada. Salão que já edita pelo Negócios só com '
      '--replace-salon-edits.';

  @override
  Future<int> run() async {
    if (argResults!.flag('submit')) {
      // Spec 010 (FR-003): the end of the exception of spec 004, FR-059.
      out.warn(
        'O --submit saiu: quem envia o salão para análise é a dona, pelo '
        'Horélia Negócios (spec 010). Rode de novo sem ele.',
      );
      return 64;
    }
    option('env'); // Asked before the photos are prepared.
    final check = await checked();
    if (check == null) return 1;
    return await withAdmin((gateway) async {
      final results = await Importer(gateway).run(
        check.salons,
        photos: check.photos,
        fileName: check.fileName,
        documentHash: check.documentHash,
        replaceSalonEdits: argResults!.flag('replace-salon-edits'),
      );
      var failed = 0;
      for (final r in results) {
        if (r.ok) {
          final summary = r.summary.entries
              .where((e) => !_replacementKeys.contains(e.key))
              .where((e) => e.value != 0)
              .map((e) => '${e.key} ${e.value}')
              .join(', ');
          out.say(
            '${r.slug}: ${r.created ? 'criado' : 'atualizado'}'
            '${summary.isEmpty ? ', nada mudou' : ': $summary'}; '
            '${r.uploadedPhotos} foto(s) enviada(s), ${r.deletedFiles} '
            'arquivo(s) substituído(s) apagado(s).',
          );
          if (r.replacedSalonEdits) {
            final since = r.salonEditedAt == null
                ? 'a última importação'
                : salonEditDay(r.salonEditedAt!);
            out.say(
              '  substituiu o que o salão mudou pelo Negócios desde $since '
              '(fica no histórico).',
            );
          }
        } else if (r.stoppedBySalonEdits) {
          failed++;
          out.warn(
            '${r.slug}: nada foi gravado. ${salonEditsNotice(r.salonEditedAt)} '
            'Para substituir, rode de novo com --replace-salon-edits.',
          );
        } else {
          failed++;
          out.warn('${r.slug}: nada foi gravado (${r.errors.length} erro(s)):');
          for (final e in r.errors) {
            out.warn('  - ${e.describe()}');
          }
        }
      }
      return failed == 0 ? 0 : 1;
    });
  }

  /// Keys of the summary shown on their own line, not as counts.
  static const Set<String> _replacementKeys = {
    'replaced_salon_edits',
    'salon_edited_at',
  };
}

class _ListCommand extends _Base {
  _ListCommand(super.runner_) {
    argParser.addOption('slug', mandatory: true, help: 'o endereço do salão');
  }

  @override
  String get name => 'list';

  @override
  String get description =>
      'Mostra o salão como a dona confere: dados, serviços, equipe, '
      'horários e fotos.';

  @override
  Future<int> run() => withAdmin((gateway) async {
    final salon = await salonBySlug(gateway, option('slug'));
    final id = salon['id'] as String;
    out
      ..say(
        '${salon['name']} (${salon['slug']}) · ${salon['status']}'
        '${salon['listed'] == true ? '' : ' · fora da busca'}',
      )
      ..say(
        '  ${salon['city'] ?? 'sem cidade'}'
        ' · cor ${salon['accent_color'] ?? '-'}'
        ' · capa ${salon['cover_path'] == null ? 'não' : 'sim'}'
        ' · logo ${salon['logo_path'] == null ? 'não' : 'sim'}',
      );
    if (salon['tagline'] != null) out.say('  "${salon['tagline']}"');
    await showReview(gateway, salon);

    final services = await gateway.select(
      'services',
      'name, price_mode, price_cents, duration_minutes, status, taken_down_at, '
          'position, service_variants(name, price_cents, duration_minutes, '
          'deleted_at), service_addons(name, price_cents, duration_minutes, '
          'deleted_at)',
      equals: {'establishment_id': id},
      orderBy: 'niche_id, position',
    );
    out.say('Serviços (${services.length}):');
    for (final s in services.where((s) => s['status'] != 'deleted')) {
      final variants = [
        for (final v in (s['service_variants'] as List? ?? const []))
          if (v is Map && v['deleted_at'] == null) v,
      ];
      final cheapest = variants.isEmpty
          ? null
          : variants.map((v) => v['price_cents'] as int).reduce(min);
      final cents = (s['price_cents'] as int?) ?? cheapest;
      final from = s['price_mode'] == 'from' || variants.isNotEmpty;
      final price = s['price_mode'] == 'on_evaluation' || cents == null
          ? 'sob avaliação'
          : '${from ? 'a partir de ' : ''}${_money(cents)}';
      final duration = s['duration_minutes'] == null
          ? ''
          : ', ${s['duration_minutes']} min';
      final flags = [
        if (s['status'] == 'paused') 'pausado',
        if (s['taken_down_at'] != null) 'tirado do ar',
      ];
      out.say(
        '  - ${s['name']}: $price$duration'
        '${flags.isEmpty ? '' : ' (${flags.join(', ')})'}',
      );
      for (final v in variants) {
        out.say(
          '      opção ${v['name']}: ${_money(v['price_cents'] as int)}, '
          '${v['duration_minutes']} min',
        );
      }
      for (final a in (s['service_addons'] as List? ?? const [])) {
        if (a is Map && a['deleted_at'] == null) {
          out.say(
            '      + ${a['name']}: ${_money(a['price_cents'] as int)}, '
            '+${a['duration_minutes']} min',
          );
        }
      }
    }
    final staff = await gateway.select(
      'staff_members',
      'display_name, role_short, active, profile_id',
      equals: {'establishment_id': id},
      orderBy: 'position',
    );
    out.say('Equipe (${staff.length}):');
    for (final m in staff) {
      out.say(
        '  - ${m['display_name']}'
        '${m['role_short'] == null ? '' : ' · ${m['role_short']}'}'
        '${m['active'] == true ? '' : ' (desativada)'}'
        '${m['profile_id'] == null ? '' : ' · com login'}',
      );
    }
    final hours = await gateway.select(
      'business_hours',
      'weekday, starts_at, ends_at',
      equals: {'establishment_id': id},
      orderBy: 'weekday, starts_at',
    );
    String hhmm(Object? time) => '$time'.substring(0, 5);
    final week = [
      for (final h in hours)
        '${h['weekday']} ${hhmm(h['starts_at'])}-${hhmm(h['ends_at'])}',
    ];
    out.say('Horário: ${week.isEmpty ? 'nenhum' : week.join(', ')}');
    final photos = await gateway.select(
      'catalog_photos',
      'kind, deleted_at, taken_down_at',
      equals: {'establishment_id': id},
    );
    final live = photos.where((x) => x['deleted_at'] == null).toList();
    final byKind = <String, int>{};
    for (final x in live) {
      byKind['${x['kind']}'] = (byKind['${x['kind']}'] ?? 0) + 1;
    }
    final down = live.any((x) => x['taken_down_at'] != null);
    final kinds = byKind.entries.map((e) => '${e.key} ${e.value}').join(', ');
    out.say('Fotos: $kinds${down ? ' (com fotos tiradas do ar)' : ''}');
    final public = await gateway.rpc('get_public_place', {
      'p_slug': option('slug'),
    });
    out.say(
      public == null
          ? 'No app da cliente: ainda não aparece (precisa estar aprovado).'
          : 'No app da cliente: aparece pelo endereço.',
    );
    return 0;
  });

  static String _money(int cents) =>
      'R\$ ${cents ~/ 100},${(cents % 100).toString().padLeft(2, '0')}';
}

class _PlanCommand extends _Base {
  _PlanCommand(super.runner_) {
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
  String get name => 'set';

  @override
  String get description =>
      'Muda o plano do salão, sem mexer no teste (Q4; '
      'admin_set_establishment_plan).';

  @override
  Future<int> run() => withAdmin((gateway) async {
    final salon = await salonBySlug(gateway, option('slug'));
    await gateway.rpc('admin_set_establishment_plan', {
      'p_establishment_id': salon['id'],
      'p_plan_code': option('plan'),
    });
    out.say('${salon['slug']}: plano ${option('plan')}.');
    return 0;
  });
}

class _ApproveCommand extends _Base {
  _ApproveCommand(super.runner_) {
    argParser.addOption('slug', mandatory: true, help: 'o endereço do salão');
  }

  @override
  String get name => 'approve';

  @override
  String get description =>
      'Aprova o salão em análise (approve_establishment da spec 001).';

  @override
  Future<int> run() => withAdmin((gateway) async {
    final salon = await salonBySlug(gateway, option('slug'));
    await showReview(gateway, salon);
    await gateway.rpc('approve_establishment', {
      'p_establishment_id': salon['id'],
    });
    out.say('${salon['slug']}: aprovado.');
    return 0;
  });
}

class _PublishCommand extends _Base {
  _PublishCommand(super.runner_) {
    argParser
      ..addOption('slug', mandatory: true, help: 'o endereço do salão')
      ..addOption(
        'reason',
        mandatory: true,
        help: 'por que o salão sai da busca (fica no histórico)',
      )
      ..addFlag(
        'off',
        negatable: false,
        help: 'tira o salão da busca (obrigatório: ligar é da dona)',
      );
  }

  @override
  String get name => 'publish';

  @override
  String get description =>
      'Tira o salão da busca, por moderação e com motivo (admin_set_listed). '
      'Ligar "aparecer na busca" é da dona, pelo Horélia Negócios (spec 010).';

  @override
  Future<int> run() async {
    if (!argResults!.flag('off')) {
      // Spec 010 (FR-003): the end of the exception of spec 004, FR-059.
      out.warn(
        'Ligar "aparecer na busca" é da dona, pelo Horélia Negócios (spec '
        '010). A ferramenta só tira da busca: use --off com --reason.',
      );
      return 64;
    }
    final reason = option('reason').trim();
    if (reason.isEmpty) throw const MissingOption('reason');
    return await withAdmin((gateway) async {
      final salon = await salonBySlug(gateway, option('slug'));
      await gateway.rpc('admin_set_listed', {
        'p_establishment_id': salon['id'],
        'p_listed': false,
        'p_reason': reason,
      });
      out.say('${salon['slug']}: fora da busca.');
      return 0;
    });
  }
}

class _ModerationCommand extends _Base {
  _ModerationCommand(super.runner_, {required this.takeDown}) {
    argParser
      ..addOption('photo', help: 'o id da foto do catálogo')
      ..addOption('service', help: 'o id do serviço')
      ..addOption('review', help: 'o id da avaliação (spec 007)')
      ..addOption('review-photo', help: 'o id da foto de uma avaliação');
    if (takeDown) {
      argParser.addOption(
        'reason',
        mandatory: true,
        help:
            'o motivo, que a dona ou a autora da avaliação lê (10 a 300 '
            'caracteres)',
      );
    }
  }

  final bool takeDown;

  @override
  String get name => takeDown ? 'takedown' : 'restore';

  @override
  String get description => takeDown
      ? 'Tira do ar uma foto ou um serviço do catálogo (os arquivos vão para '
            'catalog-held), uma avaliação ou a foto de uma avaliação (a foto '
            'fica no bucket privado review-media e deixa de ser lida na hora).'
      : 'Devolve uma foto ou um serviço do catálogo, uma avaliação ou a foto '
            'de uma avaliação tirada do ar.';

  @override
  Future<int> run() {
    final photo = argResults!.option('photo');
    final service = argResults!.option('service');
    final review = argResults!.option('review');
    final reviewPhoto = argResults!.option('review-photo');
    final targets = [photo, service, review, reviewPhoto].nonNulls;
    if (targets.length != 1) {
      throw UsageException(
        'use uma de --photo, --service, --review ou --review-photo',
        usage,
      );
    }
    if (review != null || reviewPhoto != null) {
      return _reviewTarget(review: review, reviewPhoto: reviewPhoto);
    }
    return withAdmin((gateway) async {
      final what = photo != null ? 'photo' : 'service';
      final id = photo ?? service!;
      await gateway.rpc(
        takeDown ? 'admin_take_down_$what' : 'admin_restore_$what',
        {'p_${what}_id': id, if (takeDown) 'p_reason': option('reason')},
      );
      if (photo != null) {
        final rows = await gateway.select(
          'catalog_photos',
          'path, deleted_at',
          equals: {'id': photo},
        );
        final path = rows.single['path'] as String;
        if (takeDown) {
          await movePhoto(gateway, path, from: mediaBucket, to: heldBucket);
        } else if (rows.single['deleted_at'] == null) {
          await movePhoto(gateway, path, from: heldBucket, to: mediaBucket);
        } else {
          // Replaced while it was down: it comes back retired.
          await gateway.remove(heldBucket, [path, smallPathOf(path)]);
          out.say('A dona publicou outra no lugar: a foto volta excluída.');
        }
      }
      out.say('$what $id: ${takeDown ? 'tirado do ar' : 'devolvido'}.');
      return 0;
    });
  }

  /// A review or a review photo (spec 007, FR-034). The reason is checked
  /// before signing in, and no review text goes to the terminal. Nothing is
  /// moved: the photos sit in the private bucket and the read policy
  /// follows the database.
  Future<int> _reviewTarget({String? review, String? reviewPhoto}) {
    final reason = takeDown ? checkDecisionReason(option('reason')) : null;
    return withAdmin((gateway) async {
      final moderation = ReviewModeration(gateway);
      if (review != null) {
        final decision = takeDown
            ? await moderation.takeDownReview(review, reason!)
            : await moderation.restoreReview(review);
        out.say(switch (decision.status) {
          'taken_down' => 'avaliação $review: tirada do ar.',
          'replaced' =>
            'avaliação $review: devolvida como substituída (ela já tem '
                'outra no ar neste salão).',
          _ => 'avaliação $review: devolvida (${decision.status}).',
        });
        if (decision.reportId != null) {
          out.say(
            '  pedido do salão ${decision.reportId}: ${decision.reportStatus}.',
          );
        }
        if (decision.replyPublic == false) {
          out.say(
            '  a resposta do salão não é pública '
            '(${decision.replyNotPublicReason}).',
          );
        }
      } else {
        final photo = takeDown
            ? await moderation.takeDownPhoto(reviewPhoto!, reason!)
            : await moderation.restorePhoto(reviewPhoto!);
        out.say(
          photo.takenDown
              ? 'foto da avaliação ${photo.id}: tirada do ar; as duas versões '
                    '(${photo.path}, ${photo.smallPath}) deixam de ser lidas '
                    'em $reviewMediaBucket na hora.'
              : 'foto da avaliação ${photo.id}: devolvida; as duas versões '
                    'voltam a ser lidas em $reviewMediaBucket.',
        );
      }
      return 0;
    });
  }
}

class _ReviewsCommand extends _Base {
  _ReviewsCommand(super.runner_) {
    argParser.addOption(
      'status',
      defaultsTo: 'open',
      allowed: reportStatuses,
      help: 'os pedidos abertos (padrão), mantidos ou recusados',
    );
  }

  @override
  String get name => 'reviews';

  @override
  String get description =>
      'Lista os pedidos de análise de avaliações (spec 007, US-076) e as '
      'entradas do sistema, com o salão, o motivo, a avaliação e as fotos, '
      'para decidir com takedown, restore ou dismiss.';

  static const Map<String, String> _statusLabels = {
    'open': 'abertos',
    'upheld': 'mantidos (avaliação ou foto tirada do ar)',
    'dismissed': 'recusados',
  };

  @override
  Future<int> run() => withAdmin((gateway) async {
    final status = option('status');
    final reports = await ReviewModeration(gateway).reports(status);
    out.say('Pedidos ${_statusLabels[status]} (${reports.length}):');
    reports.forEach(_show);
    if (reports.isEmpty) out.say('  nenhum.');
    return 0;
  });

  /// One request, as the admin reads it to decide. The review text shows
  /// only on her screen; the tool writes no file and no log.
  void _show(ReviewReport r) {
    final from = r.bySystem ? 'sistema' : 'salão';
    out.say(
      '- pedido ${r.id} · origem: $from · ${_day(r.createdAt)} · '
      '${r.establishmentName ?? '?'} '
      '(${r.establishmentSlug ?? r.establishmentId}) · '
      'motivo: ${reportReasonLabel(r.reason)}',
    );
    if (r.bySystem) {
      out.say(
        '  aberta pelo sistema: o salão marcou "faltou" depois da avaliação '
        'publicada; fecha sozinha se o salão corrigir.',
      );
    }
    if (r.note != null) out.say('  recado do salão: "${r.note}"');
    final review = r.review;
    if (review == null) {
      out.say('  a autora apagou a avaliação.');
    } else {
      out.say(
        '  avaliação ${review.id} · ${review.status} · '
        'nota ${review.rating ?? '?'} · ${_day(review.publishedAt)}',
      );
      final body = review.body;
      if (body != null && body.isNotEmpty) out.say('  texto: "$body"');
      for (final photo in review.photos) {
        out.say(
          '  foto ${photo.id} · ${photo.path}'
          '${photo.takenDown ? ' (tirada do ar)' : ''}',
        );
      }
    }
    if (r.decidedAt != null) {
      out.say('  decisão em ${_day(r.decidedAt)}: "${r.decisionReason}"');
    }
  }

  static String _day(String? timestamp) {
    final parsed = timestamp == null ? null : DateTime.tryParse(timestamp);
    if (parsed == null) return '?';
    final utc = parsed.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(utc.day)}/${two(utc.month)}/${utc.year} '
        '${two(utc.hour)}:${two(utc.minute)} UTC';
  }
}

class _DismissCommand extends _Base {
  _DismissCommand(super.runner_) {
    argParser
      ..addOption('report', mandatory: true, help: 'o id do pedido de análise')
      ..addOption(
        'reason',
        mandatory: true,
        help: 'por que a avaliação fica como está (10 a 300 caracteres)',
      );
  }

  @override
  String get name => 'dismiss';

  @override
  String get description =>
      'Recusa um pedido de análise (ou fecha uma entrada do sistema): a '
      'avaliação fica como está e o salão vê a decisão (spec 007, US-076).';

  @override
  Future<int> run() {
    final report = option('report');
    final reason = checkDecisionReason(option('reason'));
    return withAdmin((gateway) async {
      final dismissed = await ReviewModeration(gateway).dismiss(report, reason);
      out.say(
        dismissed.bySystem
            ? 'entrada do sistema ${dismissed.id}: fechada; a avaliação fica '
                  'como está.'
            : 'pedido ${dismissed.id}: recusado; a avaliação fica como está '
                  'e o salão não pede de novo sobre ela.',
      );
      return 0;
    });
  }
}

class _ReconcileCommand extends _Base {
  _ReconcileCommand(super.runner_) {
    argParser
      ..addFlag('yes', negatable: false, help: 'faz sem perguntar')
      ..addOption(
        'older-than',
        defaultsTo: '60',
        help: 'minutos de um arquivo sem foto antes de apagar',
      );
  }

  @override
  String get name => 'reconcile';

  @override
  String get description =>
      'Compara o Storage com o banco e corrige: apaga sobras e arquivos de '
      'fotos excluídas e de salões encerrados, guarda em catalog-held o que '
      'foi tirado do ar, devolve o que voltou, e avisa o que falta.';

  @override
  Future<int> run() => withAdmin((gateway) async {
    final reconciler = Reconciler(gateway);
    final minutes = int.tryParse(option('older-than'));
    if (minutes == null || minutes < 0) {
      throw UsageException('--older-than em minutos', usage);
    }
    final plan = await reconciler.plan(olderThan: Duration(minutes: minutes));
    final counts = <String, int>{};
    for (final a in plan) {
      counts['${a.action} (${a.reason})'] =
          (counts['${a.action} (${a.reason})'] ?? 0) + 1;
    }
    if (plan.isEmpty) {
      out.say('Nenhuma sobra: o Storage confere com o banco.');
      return 0;
    }
    out.say('Plano:');
    for (final e in counts.entries) {
      out.say('  ${e.key}: ${e.value}');
    }
    final fixes = plan.where((a) => a.action != 'missing').length;
    if (fixes > 0 && !argResults!.flag('yes')) {
      final answer = await out.ask('Fazer as $fixes correções? (s/N)');
      if (!const {'s', 'sim', 'y', 'yes'}.contains(answer.toLowerCase())) {
        out.say('Nada foi feito.');
        return 0;
      }
    }
    final report = await reconciler.apply(plan);
    out.say(
      'Apagados ${report.deleted}, guardados ${report.held}, devolvidos '
      '${report.released}.',
    );
    for (final name in report.missing) {
      out.warn('  falta o arquivo: $name');
    }
    for (final failure in report.failed) {
      out.warn('  falhou: $failure');
    }
    return report.failed.isEmpty ? 0 : 1;
  });
}

class _NicheImagesCommand extends _Base {
  _NicheImagesCommand(super.runner_) {
    argParser.addOption(
      'folder',
      mandatory: true,
      help: 'a pasta com <código>.jpg de cada nicho',
    );
  }

  @override
  String get name => 'niche-images';

  @override
  String get description =>
      'Envia as imagens dos nichos (<código>.jpg) e grava o caminho em '
      'niches.';

  @override
  Future<int> run() => withAdmin((gateway) async {
    final niches = await gateway.select(
      'niches',
      'id, code, name',
      orderBy: 'position',
    );
    var sent = 0;
    for (final niche in niches) {
      final file = p.join(option('folder'), '${niche['code']}.jpg');
      if (!File(file).existsSync()) continue;
      final photo = await const PhotoPreparer().prepare(file);
      final path = 'niches/${niche['code']}.jpg';
      // No file is overwritten: the old image goes first (admin only).
      await gateway.remove(mediaBucket, [path]);
      await gateway.upload(mediaBucket, path, photo.small);
      await gateway.rpc('admin_save_niche', {
        'p_niche': {
          'id': niche['id'],
          'name': niche['name'],
          'image_path': path,
        },
      });
      sent++;
    }
    out.say('$sent imagem(ns) de nicho enviada(s).');
    return 0;
  });
}
