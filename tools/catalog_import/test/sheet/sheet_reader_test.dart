import 'dart:io';

import 'package:excel_community/excel_community.dart' as xl;
import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

CatalogRead readFixture(String name) => SheetReader().read(
  Workbook.decode(
    File('test/fixtures/$name').readAsBytesSync(),
    headerMarkers: headerMarkers,
  ),
);

/// A workbook written cell by cell, for layouts the template never makes.
List<int> rawWorkbook(Map<String, List<List<Object?>>> sheets) {
  final excel = xl.Excel.createExcel();
  final first = excel.getDefaultSheet();
  for (final entry in sheets.entries) {
    final sheet = excel[entry.key];
    for (final row in entry.value) {
      sheet.appendRow([
        for (final cell in row)
          switch (cell) {
            null => null,
            final int i => xl.IntCellValue(i),
            final double d => xl.DoubleCellValue(d),
            _ => xl.TextCellValue('$cell'),
          },
      ]);
    }
  }
  if (first != null && !sheets.containsKey(first)) excel.delete(first);
  return excel.encode()!;
}

const _authorization = 'photo_authorization_required';

void main() {
  group('the example sheet of the three salons', () {
    final read = readFixture('demonstracao.xlsx');

    test('reads every salon without a problem', () {
      expect(read.issues, isEmpty);
      expect(read.salons.map((s) => s.slug), [
        'exemplo-bela-flor',
        'exemplo-dalia',
        'exemplo-iris',
      ]);
    });

    test('translates the salon to the values of the database', () {
      final bela = read.salons.first.establishment;
      expect(bela['kind'], 'studio');
      expect(bela['plan_code'], 'flor');
      expect(bela['document_number'], '11222333000181');
      expect(bela['whatsapp_e164'], '+5543900000011');
      expect(bela['postal_code'], '86430000');
      expect(bela['latitude'], -23.2930);
      expect(bela['amenities'], ['wifi', 'coffee', 'accessible']);
      expect(bela['payment_methods'], ['pix', 'card', 'cash']);
      expect(read.salons.first.nicheOrder, ['cabelo', 'unhas', 'sobrancelhas']);
      final dalia = read.salons[1].establishment;
      expect(dalia['kind'], 'home_service');
      expect(dalia['goes_to_client'], isTrue);
      expect(dalia['state'], 'PR');
      expect(dalia['latitude'], -23.2905);
      expect(read.salons[2].establishment['plan_code'], 'botao');
    });

    test('reads services with prices, durations, options and add-ons', () {
      final services = read.salons.first.services;
      expect(services.map((s) => s.key), [
        'S01', 'S02', 'S03', 'S04', 'S05', 'S06', 'S07', //
      ]);
      final progressiva = services[1];
      expect(progressiva.nicheCode, 'cabelo');
      expect(progressiva.typeName, 'Progressiva e alisamento');
      expect(progressiva.fields['price_mode'], 'from');
      expect(progressiva.fields['duration_minutes'], 150);
      expect(progressiva.fields['maintenance_cycle_days'], 90);
      expect(
        progressiva.variants.map(
          (v) => (v.name, v.durationMinutes, v.priceCents),
        ),
        [('Curto', 120, 18000), ('Médio', 150, 22000), ('Longo', 180, 28000)],
      );
      expect(progressiva.addons.single.priceCents, 4000);
      expect(services[3].fields['price_cents'], 8500);
      expect(services[3].fields['duration_minutes'], 75);
      final avaliacao = read.salons[1].services.last;
      expect(avaliacao.fields['price_mode'], 'on_evaluation');
      expect(avaliacao.fields['price_cents'], isNull);
    });

    test('reads the team, who does what, her week and the invitations', () {
      final team = read.salons.first.staff;
      expect(team.map((m) => m.key), ['P01', 'P02', 'P03']);
      expect(team[0].isOwner, isTrue);
      expect(team[0].photo?.authorized, isTrue);
      expect(team[1].email, 'bianca.exemplo@example.com');
      expect(team[1].role, 'professional');
      expect(team[1].serviceKeys, ['S04', 'S05', 'S06']);
      expect(team[2].schedule.map((h) => (h.weekday, h.startsAt)), [
        (3, '13:00'),
        (4, '13:00'),
        (5, '13:00'),
      ]);
      expect(read.salons[1].staff[1].serviceKeys, ['S01', 'S02']);
    });

    test('reads hours, closures, holidays and photos', () {
      final bela = read.salons.first;
      expect(bela.businessHours, hasLength(11));
      expect(bela.businessHours.first.startsAt, '09:00');
      expect(bela.closures.single.startsOn, '2026-12-24');
      expect(bela.closures.single.endsOn, '2026-12-26');
      expect(bela.holidayOpenings.single.date, '2026-11-20');
      expect(read.salons[1].businessHours.first.startsAt, '08:00');
      expect(bela.photos.map((p) => p.kind), [
        'gallery',
        'gallery',
        'gallery',
        'portfolio',
        'portfolio',
        'portfolio', //
      ]);
      expect(bela.photos[5].tag, 'Antes e depois');
      expect(bela.cover?.description, 'A recepção do Studio Bela Flor');
      expect(bela.photoFiles, contains('pro-ana-paula.jpg'));
    });
  });

  test('the sheet with errors names sheet, row and column', () {
    final read = readFixture('demonstracao-com-erros.xlsx');
    expect(read.issues.map((i) => i.describe()), [
      'Horários, linha 24, coluna fecha: invalid_time_range',
      'Serviços, linha 5, coluna preco: price_required',
    ]);
  });

  group('a sheet filled by hand', () {
    test('reads the columns by name, in any order, with empty cells', () {
      final read = SheetReader().read(
        Workbook.decode(
          rawWorkbook({
            'SALÃO': [
              ['Tipo', 'Nome', 'E-mail da dona', 'Endereço web', 'cor'],
              [
                'clínica',
                'Clínica Lírio',
                'Dona@Lirio.test',
                'clinica-lirio',
                null,
              ],
            ],
            'serviços': [
              [
                'duracao',
                'nome',
                'preco',
                'tipo',
                'categoria',
                'codigo',
                'modo_preco',
              ],
              [
                '1h30',
                'Drenagem',
                '150,5',
                'drenagem linfática',
                'estética corporal',
                'S1',
                'fixo',
              ],
              ['   '],
              [
                '45',
                'Peeling',
                99,
                'Peeling',
                'Estetica facial',
                'S2',
                'a partir de',
              ],
            ],
          }),
          headerMarkers: headerMarkers,
        ),
      );
      expect(read.issues, isEmpty);
      final salon = read.salons.single;
      expect(salon.establishment['kind'], 'clinic');
      expect(salon.establishment['owner_email'], 'dona@lirio.test');
      expect(salon.services.map((s) => (s.key, s.source.row)), [
        ('S1', 2),
        ('S2', 4),
      ]);
      expect(salon.services.first.fields['price_cents'], 15050);
      expect(salon.services.first.typeName, 'Drenagem linfática');
      expect(salon.services.last.fields['price_cents'], 9900);
    });

    test('reports missing columns, values, codes and references', () {
      final read = SheetReader().read(
        Workbook.decode(
          rawWorkbook({
            'Salão': [
              ['endereco_web', 'email_da_dona', 'nome', 'tipo'],
              ['dois-salao', 'a@b.test', 'Dois', 'salão'],
              ['outro-salao', 'c@d.test', 'Outro', 'salão'],
              ['tres-salao', 'e@f.test', 'Três', 'bar'],
            ],
            'Serviços': [
              [
                'salao',
                'codigo',
                'categoria',
                'tipo',
                'nome',
                'modo_preco',
                'preco',
                'duracao',
              ],
              [
                'dois-salao',
                'S1',
                'Cabelo',
                'Corte',
                'Corte',
                'fixo',
                '50',
                'uma hora',
              ],
              [
                'dois-salao',
                'S1',
                'Cabelo',
                'Corte',
                'Corte 2',
                'fixo',
                '50',
                '30',
              ],
              [
                'dois-salao',
                'S2',
                'Harmonização',
                'X',
                'Y',
                'fixo',
                '50',
                '30',
              ],
              [
                'dois-salao',
                'S3',
                'Unhas',
                'Corte',
                'Z',
                'sob avaliação',
                '50',
                '30',
              ],
              [null, 'S4', 'Unhas', 'Manicure', 'Mão', 'fixo', '20', '30'],
            ],
            'Equipe': [
              ['salao', 'codigo', 'nome', 'servicos', 'foto', 'email'],
              ['dois-salao', 'P1', 'Lia', 'S1, S9', 'lia.jpg', 'lia@'],
            ],
            'Fotos': [
              ['salao', 'codigo', 'tipo', 'arquivo', 'profissional', 'servico'],
              ['dois-salao', 'F1', 'portfólio', 'f.jpg', 'P1', 'S1'],
              ['nao-existe', 'F2', 'galeria', 'g.jpg'],
            ],
          }),
          headerMarkers: headerMarkers,
        ),
      );
      expect(read.issues.map((i) => i.describe()), [
        'Salão, linha 4, coluna tipo: invalid_kind',
        'Serviços, linha 2, coluna duracao: invalid_duration',
        'Serviços, linha 3, coluna codigo: duplicate_code',
        'Serviços, linha 4, coluna categoria: unknown_category',
        'Serviços, linha 5, coluna tipo: service_type_not_found',
        'Serviços, linha 6, coluna salao: salon_required',
        'Equipe, linha 2, coluna servicos: unknown_service',
        'Equipe, linha 2, coluna email: invalid_email',
        'Equipe, linha 2, coluna autorizacao_foto: $_authorization',
        'Fotos, linha 2, coluna titulo: title_required',
        'Fotos, linha 2, coluna autorizacao: photo_authorization_required',
        'Fotos, linha 3, coluna salao: unknown_salon',
      ]);
    });

    test('reads the amenities added by the owner on 26/11/2026', () {
      final read = SheetReader().read(
        Workbook.decode(
          rawWorkbook({
            'Salão': [
              ['endereco_web', 'email_da_dona', 'nome', 'tipo', 'comodidades'],
              [
                'um-salao',
                'a@b.test',
                'Um',
                'salão',
                'Espaço para crianças, sala reservada, wi-fi',
              ],
            ],
          }),
          headerMarkers: headerMarkers,
        ),
      );
      expect(read.issues, isEmpty);
      expect(read.salons.single.establishment['amenities'], [
        'kids_area',
        'private_room',
        'wifi',
      ]);
    });

    test('every photo needs the declaration (owner, 26/11/2026)', () {
      final read = SheetReader().read(
        Workbook.decode(
          rawWorkbook({
            'Salão': [
              ['endereco_web', 'email_da_dona', 'nome', 'tipo', 'logo', 'capa'],
              ['um-salao', 'a@b.test', 'Um', 'salão', 'logo.jpg', 'capa.jpg'],
            ],
            'Serviços': [
              [
                'codigo',
                'categoria',
                'tipo',
                'nome',
                'modo_preco',
                'preco',
                'duracao',
                'foto',
                'autorizacao_foto',
              ],
              ['S1', 'Cabelo', 'Corte', 'Corte', 'fixo', '50', '30', 's.jpg'],
              [
                'S2',
                'Cabelo',
                'Corte',
                'Corte 2',
                'fixo',
                '50',
                '30',
                't.jpg',
                'sim',
              ],
            ],
            'Fotos': [
              ['codigo', 'tipo', 'arquivo', 'autorizacao'],
              ['F1', 'galeria', 'g.jpg'],
              ['F2', 'galeria', 'h.jpg', 'sim'],
            ],
          }),
          headerMarkers: headerMarkers,
        ),
      );
      expect(read.issues.map((i) => i.describe()), [
        'Salão, linha 2, coluna autorizacao_logo: $_authorization',
        'Salão, linha 2, coluna autorizacao_capa: $_authorization',
        'Serviços, linha 2, coluna autorizacao_foto: $_authorization',
        'Fotos, linha 2, coluna autorizacao: $_authorization',
      ]);
    });

    test('a sheet without the required column says which one', () {
      final read = SheetReader().read(
        Workbook.decode(
          rawWorkbook({
            'Salão': [
              ['endereco_web', 'nome', 'tipo'],
              ['sem-email', 'Sem e-mail', 'salão'],
            ],
          }),
          headerMarkers: headerMarkers,
        ),
      );
      expect(
        read.issues.single.describe(),
        'Salão, coluna email_da_dona: column_missing',
      );
      expect(
        SheetReader()
            .read(
              Workbook.decode(
                rawWorkbook({
                  'Outra': [
                    ['a', 'b'],
                  ],
                }),
              ),
            )
            .issues
            .single
            .code,
        'sheet_missing',
      );
    });
  });
}
