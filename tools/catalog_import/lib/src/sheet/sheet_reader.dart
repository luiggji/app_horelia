import 'package:horelia_catalog_import/src/sheet/catalog_sheet.dart';
import 'package:horelia_catalog_import/src/sheet/layout.dart';
import 'package:horelia_catalog_import/src/sheet/taxonomy.dart';
import 'package:horelia_catalog_import/src/sheet/text_fold.dart';
import 'package:horelia_catalog_import/src/sheet/values.dart';
import 'package:horelia_catalog_import/src/sheet/vocabulary.dart';
import 'package:horelia_catalog_import/src/sheet/workbook.dart';

/// Reads the sheet of the owner into [SalonSheet]s, with every problem it
/// can tell without the database (`check`): missing columns and values,
/// formats, repeated codes, references between sheets, the taxonomy and
/// the photo rules that do not need the database. The database still
/// judges everything again on import (FR-057).
class SheetReader {
  final List<SheetIssue> _issues = [];
  final Map<String, SalonSheet> _salons = {};

  /// Reads [workbook].
  CatalogRead read(Workbook workbook) {
    _issues.clear();
    _salons.clear();
    final salonTable = workbook.table(salonSheet.name);
    if (salonTable == null) {
      _issues.add(SheetIssue(salonSheet.name, null, null, 'sheet_missing'));
      return CatalogRead(const [], List.of(_issues));
    }
    for (final spec in dataSheets) {
      final table = workbook.table(spec.name);
      if (table == null || table.rows.isEmpty) continue;
      for (final column in spec.columns.where((c) => c.required)) {
        if (!table.has(column.key)) {
          _issues.add(
            SheetIssue(spec.name, null, column.key, 'column_missing'),
          );
        }
      }
    }
    if (_issues.isNotEmpty) return CatalogRead(const [], List.of(_issues));

    _readSalons(salonTable);
    if (_salons.isEmpty) {
      _issues.add(SheetIssue(salonSheet.name, null, null, 'salon_missing'));
    }
    final services = _rows(workbook, servicesSheet);
    final staff = _rows(workbook, staffSheet);
    services.forEach(_readService);
    for (final row in _rows(workbook, variantsSheet)) {
      _readItem(row, variantsSheet, variants: true);
    }
    for (final row in _rows(workbook, addonsSheet)) {
      _readItem(row, addonsSheet, variants: false);
    }
    _checkPrices();
    staff.forEach(_readStaff);
    _rows(workbook, hoursSheet).forEach(_readHours);
    _rows(workbook, closuresSheet).forEach(_readClosure);
    _rows(workbook, photosSheet).forEach(_readPhoto);
    return CatalogRead(
      _salons.values.toList(),
      SheetIssue.sorted(_issues, [for (final s in dataSheets) s.name]),
    );
  }

  List<(SalonSheet, SheetRow)> _rows(Workbook workbook, SheetSpec spec) {
    final table = workbook.table(spec.name);
    if (table == null) return const [];
    final rows = <(SalonSheet, SheetRow)>[];
    for (final row in table.rows) {
      final salon = _salonOf(spec, row);
      if (salon != null) rows.add((salon, row));
    }
    return rows;
  }

  SalonSheet? _salonOf(SheetSpec spec, SheetRow row) {
    final slug = readText(row['salao'])?.toLowerCase();
    if (slug == null) {
      if (_salons.length == 1) return _salons.values.single;
      if (_salons.isNotEmpty) _issue(spec, row, 'salao', 'salon_required');
      return null;
    }
    final salon = _salons[slug];
    if (salon == null) _issue(spec, row, 'salao', 'unknown_salon');
    return salon;
  }

  void _issue(SheetSpec spec, SheetRow row, String? column, String code) =>
      _issues.add(SheetIssue(spec.name, row.number, column, code));

  /// The cell of [column] read by [parse]; a refusal becomes an issue and
  /// `null`; an empty [required] cell is `required`.
  T? _cell<T>(
    SheetSpec spec,
    SheetRow row,
    String column,
    T? Function(Object?) parse, {
    bool required = false,
  }) {
    try {
      final value = parse(row[column]);
      if (value == null && required) _issue(spec, row, column, 'required');
      return value;
    } on CellError catch (e) {
      _issue(spec, row, column, e.code);
      return null;
    }
  }

  String? _text(SheetSpec spec, SheetRow row, String column) => _cell(
    spec,
    row,
    column,
    readText,
    required: spec.column(column).required,
  );

  // -------------------------------------------------------------------------
  // Salão
  // -------------------------------------------------------------------------

  void _readSalons(SheetTable table) {
    const spec = salonSheet;
    for (final row in table.rows) {
      final slug = _text(spec, row, 'endereco_web')?.toLowerCase();
      final email = _text(spec, row, 'email_da_dona')?.toLowerCase();
      final name = _text(spec, row, 'nome');
      final kind = _cell(
        spec,
        row,
        'tipo',
        (c) => readChoice(c, establishmentKinds, 'invalid_kind'),
        required: true,
      );
      if (slug == null || email == null || name == null || kind == null) {
        continue;
      }
      if (!RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(slug) ||
          slug.length < 3 ||
          slug.length > 60) {
        _issue(spec, row, 'endereco_web', 'invalid_slug');
        continue;
      }
      if (_salons.containsKey(slug)) {
        _issue(spec, row, 'endereco_web', 'duplicate_code');
        continue;
      }
      final establishment = <String, Object?>{
        'slug': slug,
        'owner_email': email,
        'name': name,
        'kind': kind,
        'plan_code': _cell(
          spec,
          row,
          'plano',
          (c) => readChoice(c, plans, 'plan_not_found'),
        ),
        'document_type': _cell(
          spec,
          row,
          'documento_tipo',
          (c) => readChoice(c, documentTypes, 'invalid_document_type'),
        ),
        'document_number': readText(row['documento_numero'])
            ?.replaceAll(RegExp(r'[.\-/\s]'), ''),
        'contact_email': readText(row['email_contato'])?.toLowerCase(),
        'contact_phone_e164': readPhone(row['telefone_contato']),
        'whatsapp_e164': readPhone(row['whatsapp']),
        'postal_code': readText(row['cep'])?.replaceAll(RegExp(r'\D'), ''),
        'street': readText(row['rua']),
        'street_number': readText(row['numero']),
        'address_complement': readText(row['complemento']),
        'district': readText(row['bairro']),
        'city': readText(row['cidade']),
        'state': readText(row['uf'])?.toUpperCase(),
        'latitude': _cell(spec, row, 'latitude', readDecimal),
        'longitude': _cell(spec, row, 'longitude', readDecimal),
        'timezone': readText(row['fuso']),
        'accent_color': readText(row['cor'])?.toUpperCase(),
        'tagline': readText(row['frase']),
        'initials': readText(row['iniciais']),
        'description': readText(row['descricao']),
        'instagram_handle': readText(row['instagram']),
        'amenities': _cellList(spec, row, 'comodidades', amenities),
        'payment_methods': _cellList(spec, row, 'pagamentos', paymentMethods),
        'goes_to_client':
            _cell(spec, row, 'vai_ate_a_cliente', readYesNo) ?? false,
      };
      final color = establishment['accent_color'] as String?;
      if (color != null) {
        final suggestion = readableAccent(color);
        if (suggestion == null) {
          _issue(spec, row, 'cor', 'invalid_accent_color');
        } else if (suggestion != color) {
          _issues.add(
            SheetIssue(
              spec.name,
              row.number,
              'cor',
              'invalid_accent_color',
              'sem leitura sobre o fundo; o tom que passa é $suggestion',
            ),
          );
        }
      }
      final order = <String>[];
      for (final item in readList(row['ordem_categorias'])) {
        final code = _nicheCode(item);
        if (code == null) {
          _issue(spec, row, 'ordem_categorias', 'unknown_category');
        } else {
          order.add(code);
        }
      }
      final logo = readText(row['logo']);
      final cover = readText(row['capa']);
      final logoAuthorized = _authorized(spec, row, 'autorizacao_logo', logo);
      final coverAuthorized = _authorized(spec, row, 'autorizacao_capa', cover);
      _salons[slug] = SalonSheet(
        Source(spec.name, row.number),
        establishment: establishment,
        nicheOrder: order,
        logo: logo == null ? null : PhotoRef(logo, authorized: logoAuthorized),
        cover: cover == null
            ? null
            : PhotoRef(
                cover,
                description: readText(row['descricao_capa']),
                authorized: coverAuthorized,
              ),
      );
    }
  }

  /// The declaration of [column] for [photo] (FR-035): every photo the
  /// sheet cites needs the yes (owner's decision of 26/11/2026).
  bool _authorized(SheetSpec spec, SheetRow row, String column, String? photo) {
    final authorized = _cell(spec, row, column, readYesNo) ?? false;
    if (photo != null && !authorized) {
      _issue(spec, row, column, 'photo_authorization_required');
    }
    return authorized;
  }

  List<String> _cellList(
    SheetSpec spec,
    SheetRow row,
    String column,
    Map<String, String> choices,
  ) {
    final values = <String>{};
    for (final item in readList(row[column])) {
      final value = choices[fold(item)];
      if (value == null) {
        _issue(spec, row, column, 'invalid_choice');
      } else {
        values.add(value);
      }
    }
    return values.toList();
  }

  static String? _nicheCode(String value) {
    final folded = fold(value);
    for (final niche in niches) {
      if (niche.code == folded || fold(niche.name) == folded) return niche.code;
    }
    return null;
  }

  // -------------------------------------------------------------------------
  // Serviços, opções e adicionais
  // -------------------------------------------------------------------------

  void _readService((SalonSheet, SheetRow) entry) {
    final (salon, row) = entry;
    const spec = servicesSheet;
    final key = _text(spec, row, 'codigo');
    final niche = _text(spec, row, 'categoria');
    final type = _text(spec, row, 'tipo');
    final name = _text(spec, row, 'nome');
    final mode = _cell(
      spec,
      row,
      'modo_preco',
      (c) => readChoice(c, priceModes, 'invalid_price_mode'),
      required: true,
    );
    final price = _cell(spec, row, 'preco', readMoneyCents);
    final duration = _cell(
      spec,
      row,
      'duracao',
      readDurationMinutes,
      required: true,
    );
    final status = _cell(
      spec,
      row,
      'situacao',
      (c) => readChoice(c, serviceStatuses, 'invalid_status'),
    );
    final photo = readText(row['foto']);
    final photoAuthorized = _authorized(spec, row, 'autorizacao_foto', photo);
    if (key == null || niche == null || type == null || name == null) return;
    if (salon.services.any((s) => s.key == key)) {
      _issue(spec, row, 'codigo', 'duplicate_code');
      return;
    }
    final nicheCode = _nicheCode(niche);
    if (nicheCode == null) {
      _issue(spec, row, 'categoria', 'unknown_category');
      return;
    }
    final typeName = serviceTypes[nicheCode]!.firstWhere(
      (t) => fold(t) == fold(type),
      orElse: () => '',
    );
    if (typeName.isEmpty) {
      _issue(spec, row, 'tipo', 'service_type_not_found');
      return;
    }
    if (mode == 'on_evaluation' && price != null) {
      _issue(spec, row, 'preco', 'price_not_allowed');
    }
    salon.services.add(
      ServiceSheet(
        Source(spec.name, row.number),
        key,
        nicheCode: nicheCode,
        typeName: typeName,
        fields: {
          'name': name,
          'description': readText(row['descricao']),
          'price_mode': mode,
          'price_cents': price,
          'duration_minutes': duration,
          'preparation_note': readText(row['antes_de_vir']),
          'buffer_after_minutes': _cell(spec, row, 'limpeza_min', readInt),
          'maintenance_cycle_days': _cell(
            spec,
            row,
            'manutencao_dias',
            readInt,
          ),
          'options_title': readText(row['pergunta_opcoes']),
          'status': status ?? 'active',
        },
        photo: photo == null
            ? null
            : PhotoRef(
                photo,
                description: readText(row['descricao_foto']),
                authorized: photoAuthorized,
              ),
      ),
    );
  }

  /// The price rules that need the options: a fixed or "from" price
  /// without options needs a price, and options come at least in two.
  void _checkPrices() {
    for (final salon in _salons.values) {
      for (final service in salon.services) {
        final row = service.source.row;
        final fixed = service.fields['price_mode'] != 'on_evaluation';
        if (fixed &&
            service.variants.isEmpty &&
            service.fields['price_cents'] == null) {
          _issues.add(
            SheetIssue(servicesSheet.name, row, 'preco', 'price_required'),
          );
        }
        if (service.variants.length == 1) {
          _issues.add(
            SheetIssue(
              variantsSheet.name,
              service.variants.single.source.row,
              'servico',
              'variants_too_few',
            ),
          );
        }
      }
    }
  }

  void _readItem(
    (SalonSheet, SheetRow) entry,
    SheetSpec spec, {
    required bool variants,
  }) {
    final (salon, row) = entry;
    final serviceKey = _text(spec, row, 'servico');
    final key = _text(spec, row, 'codigo');
    final name = _text(spec, row, 'nome');
    final duration = _cell(
      spec,
      row,
      'duracao',
      readDurationMinutes,
      required: true,
    );
    final price = _cell(spec, row, 'preco', readMoneyCents, required: true);
    if (serviceKey == null || key == null || name == null) return;
    final service = salon.services.where((s) => s.key == serviceKey);
    if (service.isEmpty) {
      _issue(spec, row, 'servico', 'unknown_service');
      return;
    }
    final items = variants ? service.single.variants : service.single.addons;
    if (items.any((i) => i.key == key)) {
      _issue(spec, row, 'codigo', 'duplicate_code');
      return;
    }
    items.add(
      ItemRow(Source(spec.name, row.number), key, name, duration, price),
    );
  }

  // -------------------------------------------------------------------------
  // Equipe, horários e fechamentos
  // -------------------------------------------------------------------------

  void _readStaff((SalonSheet, SheetRow) entry) {
    final (salon, row) = entry;
    const spec = staffSheet;
    final key = _text(spec, row, 'codigo');
    final name = _text(spec, row, 'nome');
    final active = _cell(
      spec,
      row,
      'situacao',
      (c) => readChoice(c, staffStatuses, 'invalid_status'),
    );
    final isOwner = _cell(spec, row, 'e_a_dona', readYesNo) ?? false;
    final authorized = _cell(spec, row, 'autorizacao_foto', readYesNo) ?? false;
    final role = _cell(
      spec,
      row,
      'papel',
      (c) => readChoice(c, staffRoles, 'invalid_role'),
    );
    final email = readText(row['email'])?.toLowerCase();
    if (key == null || name == null) return;
    if (salon.staff.any((s) => s.key == key)) {
      _issue(spec, row, 'codigo', 'duplicate_code');
      return;
    }
    final serviceKeys = readList(row['servicos']);
    for (final serviceKey in serviceKeys) {
      if (!salon.services.any((s) => s.key == serviceKey)) {
        _issue(spec, row, 'servicos', 'unknown_service');
      }
    }
    if (email != null &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _issue(spec, row, 'email', 'invalid_email');
    }
    if (isOwner && email != null) _issue(spec, row, 'email', 'owner_has_email');
    final photo = readText(row['foto']);
    if (photo != null && !authorized) {
      _issue(spec, row, 'autorizacao_foto', 'photo_authorization_required');
    }
    salon.staff.add(
      StaffSheet(
        Source(spec.name, row.number),
        key,
        fields: {
          'display_name': name,
          'role_short': readText(row['especialidade']),
          'role_long': readText(row['especialidade_longa']),
          'bio': readText(row['apresentacao']),
          'active': active ?? true,
        },
        serviceKeys: serviceKeys,
        photo: photo == null
            ? null
            : PhotoRef(
                photo,
                description: readText(row['descricao_foto']),
                authorized: authorized,
              ),
        isOwner: isOwner,
        email: email,
        role: email == null ? null : role ?? 'professional',
      ),
    );
  }

  void _readHours((SalonSheet, SheetRow) entry) {
    final (salon, row) = entry;
    const spec = hoursSheet;
    final who = _text(spec, row, 'quem');
    final weekday = _cell(
      spec,
      row,
      'dia',
      (c) => readChoice(c, weekdays, 'invalid_weekday'),
      required: true,
    );
    final opens = _cell(spec, row, 'abre', readTime, required: true);
    final closes = _cell(spec, row, 'fecha', readTime, required: true);
    if (who == null || weekday == null || opens == null || closes == null) {
      return;
    }
    if (closes.compareTo(opens) <= 0) {
      _issue(spec, row, 'fecha', 'invalid_time_range');
      return;
    }
    final hours = HoursRow(
      Source(spec.name, row.number),
      weekday,
      opens,
      closes,
    );
    if (const {'salao', 'o salao'}.contains(fold(who))) {
      salon.businessHours.add(hours);
      return;
    }
    final member = salon.staff.where((s) => s.key == who);
    if (member.isEmpty) {
      _issue(spec, row, 'quem', 'unknown_staff');
    } else {
      member.single.schedule.add(hours);
    }
  }

  void _readClosure((SalonSheet, SheetRow) entry) {
    final (salon, row) = entry;
    const spec = closuresSheet;
    final from = _cell(spec, row, 'de', readDate);
    final until = _cell(spec, row, 'ate', readDate);
    final holiday = _cell(spec, row, 'feriado', readDate);
    final opens = _cell(spec, row, 'abre', readYesNo);
    final source = Source(spec.name, row.number);
    if (from != null) {
      final end = until ?? from;
      if (end.iso.compareTo(from.iso) < 0) {
        _issue(spec, row, 'ate', 'invalid_closure_range');
      } else {
        salon.closures.add(
          ClosureRow(source, from.iso, end.iso, readText(row['motivo'])),
        );
      }
    }
    if (holiday != null && opens != false) {
      salon.holidayOpenings.add(HolidayRow(source, holiday.iso));
    }
    if (from == null && holiday == null && until != null) {
      _issue(spec, row, 'de', 'required');
    }
  }

  // -------------------------------------------------------------------------
  // Fotos
  // -------------------------------------------------------------------------

  void _readPhoto((SalonSheet, SheetRow) entry) {
    final (salon, row) = entry;
    const spec = photosSheet;
    final key = _text(spec, row, 'codigo');
    final kind = _cell(
      spec,
      row,
      'tipo',
      (c) => readChoice(c, photoKinds, 'invalid_photo_kind'),
      required: true,
    );
    final file = _text(spec, row, 'arquivo');
    final authorized = _cell(spec, row, 'autorizacao', readYesNo) ?? false;
    if (key == null || kind == null || file == null) return;
    if (salon.photos.any((p) => p.key == key)) {
      _issue(spec, row, 'codigo', 'duplicate_code');
      return;
    }
    final staffKey = readText(row['profissional']);
    final serviceKey = readText(row['servico']);
    final title = readText(row['titulo']);
    if (kind == 'portfolio') {
      final member = salon.staff.where((s) => s.key == staffKey);
      if (staffKey == null) {
        _issue(spec, row, 'profissional', 'required');
      } else if (member.isEmpty) {
        _issue(spec, row, 'profissional', 'unknown_staff');
      }
      if (serviceKey == null) {
        _issue(spec, row, 'servico', 'portfolio_service_required');
      } else if (!salon.services.any((s) => s.key == serviceKey)) {
        _issue(spec, row, 'servico', 'unknown_service');
      } else if (member.isNotEmpty &&
          !member.single.serviceKeys.contains(serviceKey)) {
        _issue(spec, row, 'servico', 'portfolio_service_not_done');
      }
      if (title == null) _issue(spec, row, 'titulo', 'title_required');
    }
    // Gallery and portfolio alike (owner's decision of 26/11/2026).
    if (!authorized) {
      _issue(spec, row, 'autorizacao', 'photo_authorization_required');
    }
    salon.photos.add(
      PhotoSheet(
        Source(spec.name, row.number),
        key,
        kind: kind,
        photo: PhotoRef(
          file,
          description: readText(row['descricao']),
          authorized: authorized,
        ),
        staffKey: kind == 'portfolio' ? staffKey : null,
        serviceKey: kind == 'portfolio' ? serviceKey : null,
        title: kind == 'portfolio' ? title : null,
        tag: kind == 'portfolio' ? readText(row['rotulo']) : null,
      ),
    );
  }
}
