import 'dart:io';
import 'dart:math';

import 'package:args/command_runner.dart';
import 'package:horelia_catalog_import/src/cli/connect.dart';
import 'package:horelia_catalog_import/src/cli/sheet_check.dart';
import 'package:horelia_catalog_import/src/cli/terminal.dart';
import 'package:horelia_catalog_import/src/importing/importer.dart';
import 'package:horelia_catalog_import/src/photos/photo_prep.dart';
import 'package:horelia_catalog_import/src/photos/random_name.dart';
import 'package:horelia_catalog_import/src/reconcile/reconciler.dart';
import 'package:horelia_catalog_import/src/remote/gateway.dart';
import 'package:horelia_catalog_import/src/remote/project_config.dart';
import 'package:horelia_catalog_import/src/reviews/review_moderation.dart';
import 'package:horelia_catalog_import/src/sheet/workbook_writer.dart';
import 'package:path/path.dart' as p;

/// The commands of `bin/catalog.dart` (contracts/import.md, "Comandos").
class CatalogCommandRunner extends CommandRunner<int> {
  /// The commands, talking through [terminal] and opening sessions with
  /// [connect].
  CatalogCommandRunner({
    this.terminal = const StdTerminal(),
    this.connect = connectAsAdmin,
  }) : super(
         'catalog',
         'Importa o catálogo de um salão a partir da planilha da dona '
             '(spec 004, US-025) e decide os pedidos de análise de avaliações '
             '(spec 007, US-076).',
       ) {
    addCommand(_TemplateCommand(this));
    addCommand(_CheckCommand(this));
    addCommand(_ImportCommand(this));
    addCommand(_ListCommand(this));
    addCommand(_PlanCommand(this));
    addCommand(_ApproveCommand(this));
    addCommand(_PublishCommand(this));
    addCommand(_ModerationCommand(this, takeDown: true));
    addCommand(_ModerationCommand(this, takeDown: false));
    addCommand(_ReviewsCommand(this));
    addCommand(_DismissCommand(this));
    addCommand(_ReconcileCommand(this));
    addCommand(_NicheImagesCommand(this));
  }

  /// Where the tool talks.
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
      terminal.warn('Erro do banco: $e');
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
  _Base(this.runner_, {bool env = true}) {
    if (env) {
      argParser
        ..addOption(
          'env',
          help: 'local (pilha da CLI) ou stg (o projeto da nuvem)',
          mandatory: true,
        )
        ..addOption('email', help: 'o e-mail do admin (senão, é perguntado)');
    }
  }

  final CatalogCommandRunner runner_;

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

  /// Runs [body] with a session as the admin, closed at the end.
  Future<int> withAdmin(
    Future<int> Function(CatalogGateway gateway) body,
  ) async {
    final gateway = await runner_.connect(
      option('env'),
      out,
      email: argResults!.option('email'),
    );
    try {
      return await body(gateway);
    } finally {
      await gateway.close();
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
  _SheetCommand(super.runner_, {super.env}) {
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
  _CheckCommand(super.runner_) : super(env: false);

  @override
  String get name => 'check';

  @override
  String get description =>
      'Só confere a planilha e as fotos, sem entrar no banco.';

  @override
  Future<int> run() async => await checked() == null ? 1 : 0;
}

class _ImportCommand extends _SheetCommand {
  _ImportCommand(super.runner_) {
    argParser.addFlag(
      'submit',
      negatable: false,
      help: 'envia o salão para análise na mesma transação',
    );
  }

  @override
  String get name => 'import';

  @override
  String get description =>
      'Confere, envia as fotos novas e importa cada salão da planilha, tudo '
      'ou nada.';

  @override
  Future<int> run() async {
    option('env'); // Asked before the photos are prepared.
    final check = await checked();
    if (check == null) return 1;
    return await withAdmin((gateway) async {
      final results = await Importer(gateway).run(
        check.salons,
        photos: check.photos,
        fileName: check.fileName,
        documentHash: check.documentHash,
        submit: argResults!.flag('submit'),
      );
      var failed = 0;
      for (final r in results) {
        if (r.ok) {
          final summary = r.summary.entries
              .where((e) => e.value != 0)
              .map((e) => '${e.key} ${e.value}')
              .join(', ');
          out.say(
            '${r.slug}: ${r.created ? 'criado' : 'atualizado'}'
            '${summary.isEmpty ? ', nada mudou' : ': $summary'}; '
            '${r.uploadedPhotos} foto(s) enviada(s), ${r.deletedFiles} '
            'arquivo(s) substituído(s) apagado(s).',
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
        allowed: ['botao', 'flor', 'buque', 'jardim'],
        help: 'o código do plano',
      );
  }

  @override
  String get name => 'plan';

  @override
  String get description => 'Define o plano do salão (Q4).';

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
        help: 'como a dona confirmou ("confirmado pela dona por WhatsApp")',
      )
      ..addFlag('off', negatable: false, help: 'tira o salão da busca');
  }

  @override
  String get name => 'publish';

  @override
  String get description =>
      'Liga "aparecer na busca" em nome da dona, depois que ela confirmou.';

  @override
  Future<int> run() => withAdmin((gateway) async {
    final salon = await salonBySlug(gateway, option('slug'));
    final listed = !argResults!.flag('off');
    await gateway.rpc('admin_set_listed', {
      'p_establishment_id': salon['id'],
      'p_listed': listed,
      'p_reason': option('reason'),
    });
    out.say('${salon['slug']}: ${listed ? 'na busca' : 'fora da busca'}.');
    return 0;
  });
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
            'catalog-held), uma avaliação ou a foto de uma avaliação (os '
            'arquivos vão para review-held).'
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
  /// before signing in, and no review text goes to the terminal.
  Future<int> _reviewTarget({String? review, String? reviewPhoto}) {
    final reason = takeDown ? checkDecisionReason(option('reason')) : null;
    return withAdmin((gateway) async {
      final moderation = ReviewModeration(gateway);
      if (review != null) {
        if (takeDown) {
          await moderation.takeDownReview(review, reason!);
          out.say('avaliação $review: tirada do ar.');
        } else {
          final status = await moderation.restoreReview(review);
          out.say(
            status == 'replaced'
                ? 'avaliação $review: devolvida como substituída (ela já '
                      'tem outra no ar neste salão).'
                : 'avaliação $review: devolvida.',
          );
        }
      } else if (takeDown) {
        await moderation.takeDownPhoto(reviewPhoto!, reason!);
        out.say(
          'foto da avaliação $reviewPhoto: tirada do ar e guardada em '
          '$reviewHeldBucket.',
        );
      } else {
        await moderation.restorePhoto(reviewPhoto!);
        out.say(
          'foto da avaliação $reviewPhoto: devolvida a $reviewMediaBucket.',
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
      'Lista os pedidos de análise de avaliações (spec 007, US-076), com o '
      'salão, o motivo, a avaliação e as fotos, para decidir com takedown, '
      'restore ou dismiss.';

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
  void _show(Map<String, dynamic> r) {
    final salon = _map(r['establishment']);
    final reason = '${r['reason']}';
    out.say(
      '- pedido ${r['id']} · ${_day(r['created_at'])} · '
      '${salon['name'] ?? '?'} (${salon['slug'] ?? salon['id'] ?? '?'}) · '
      'motivo: ${reportReasonLabels[reason] ?? reason}',
    );
    if (r['note'] != null) out.say('  recado do salão: "${r['note']}"');
    final review = r['review'] is Map ? _map(r['review']) : null;
    if (review == null) {
      out.say('  a autora apagou a avaliação.');
    } else {
      out.say(
        '  avaliação ${review['id']} · ${review['status']} · '
        'nota ${review['rating']} · ${_day(review['published_at'])}',
      );
      final body = review['body'];
      if (body is String && body.isNotEmpty) out.say('  texto: "$body"');
      for (final photo in (review['photos'] as List? ?? const [])) {
        if (photo is! Map) continue;
        final down = photo['taken_down'] == true;
        final url = photo['url'] ?? photo['small_url'];
        out.say(
          '  foto ${photo['id']}'
          '${down
              ? ' (tirada do ar)'
              : url == null
              ? ''
              : ' · $url'}',
        );
      }
    }
    if (r['decided_at'] != null) {
      out.say(
        '  decisão em ${_day(r['decided_at'])}: "${r['decision_reason']}"',
      );
    }
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : const {};

  static String _day(Object? timestamp) {
    final parsed = timestamp is String ? DateTime.tryParse(timestamp) : null;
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
        help: 'por que a avaliação fica no ar (10 a 300 caracteres)',
      );
  }

  @override
  String get name => 'dismiss';

  @override
  String get description =>
      'Recusa um pedido de análise: a avaliação continua no ar e o salão vê '
      'a decisão (spec 007, US-076).';

  @override
  Future<int> run() {
    final report = option('report');
    final reason = checkDecisionReason(option('reason'));
    return withAdmin((gateway) async {
      await ReviewModeration(gateway).dismiss(report, reason);
      out.say('pedido $report: recusado; a avaliação continua no ar.');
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
