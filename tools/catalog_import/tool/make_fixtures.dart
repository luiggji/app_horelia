// Writes the example sheets of test/fixtures from the data below: the three
// salons of the demonstration (spec 002), with the photos of
// apps/cliente/assets/demo. Run from tools/catalog_import:
//
//   dart run tool/make_fixtures.dart
//
// demonstracao.xlsx is the complete sheet; demonstracao-corrigida.xlsx has
// one service less, one price changed and one professional less;
// demonstracao-com-erros.xlsx has an empty fixed price, an inverted range
// and a missing photo (quickstart.md, section 3).
import 'dart:io';

import 'package:horelia_catalog_import/horelia_catalog_import.dart';

typedef Rows = Map<String, List<Map<String, Object?>>>;

void main() {
  File('test/fixtures/demonstracao.xlsx')
    ..createSync(recursive: true)
    ..writeAsBytesSync(writeCatalogWorkbook(rows: demonstration()));
  File('test/fixtures/demonstracao-corrigida.xlsx')
      .writeAsBytesSync(writeCatalogWorkbook(rows: corrected()));
  File('test/fixtures/demonstracao-com-erros.xlsx')
      .writeAsBytesSync(writeCatalogWorkbook(rows: withErrors()));
  stdout.writeln('test/fixtures: 3 planilhas.');
}

const _bela = 'exemplo-bela-flor';
const _dalia = 'exemplo-dalia';
const _iris = 'exemplo-iris';

/// The complete sheet of the three salons.
Rows demonstration() => {
  'Salão': [
    {
      'endereco_web': _bela,
      'email_da_dona': 'dona.belaflor@example.com',
      'nome': 'Studio Bela Flor',
      'tipo': 'studio',
      'plano': 'flor',
      'documento_tipo': 'cnpj',
      'documento_numero': '11.222.333/0001-81',
      'email_contato': 'contato.belaflor@example.com',
      'telefone_contato': '(43) 90000-0011',
      'whatsapp': '(43) 90000-0011',
      'cep': '86430-000',
      'rua': 'Rua das Flores',
      'numero': 120,
      'bairro': 'Centro',
      'cidade': 'Santo Antônio da Platina',
      'uf': 'PR',
      'latitude': '-23,2930',
      'longitude': -50.0795,
      'cor': '#B63B64',
      'frase': 'Cor, cachos e cuidado',
      'descricao': 'Um studio de cabelo, unhas e sobrancelhas no centro.',
      'instagram': '@belaflor.sap',
      'comodidades': 'wi-fi, café, acessível',
      'pagamentos': 'pix, cartão, dinheiro',
      'capa': 'capa-studio-bela-flor.jpg',
      'autorizacao_capa': 'sim',
      'descricao_capa': 'A recepção do Studio Bela Flor',
      'ordem_categorias': 'Cabelo, Unhas, Sobrancelhas',
    },
    {
      'endereco_web': _dalia,
      'email_da_dona': 'dona.dalia@example.com',
      'nome': 'Espaço Dália',
      'tipo': 'atende em casa',
      'plano': 'Flor',
      'documento_tipo': 'cpf',
      'documento_numero': '529.982.247-25',
      'email_contato': 'contato.dalia@example.com',
      'whatsapp': '43900000012',
      'cep': '86430000',
      'rua': 'Rua das Dálias',
      'numero': '45',
      'bairro': 'Vila Claro',
      'cidade': 'Santo Antônio da Platina',
      'uf': 'pr',
      'latitude': '-23,2905',
      'longitude': '-50,0690',
      'cor': '#6b3b52',
      'iniciais': 'ED',
      'pagamentos': 'pix; dinheiro',
      'vai_ate_a_cliente': 'sim',
      'capa': 'lugar-espaco-dalia.jpg',
      'autorizacao_capa': 'sim',
      'descricao_capa': 'Maca e toalhas do Espaço Dália',
    },
    {
      'endereco_web': _iris,
      'email_da_dona': 'dona.iris@example.com',
      'nome': 'Ateliê Íris',
      'tipo': 'Studio',
      'plano': 'botão',
      'documento_tipo': 'cnpj',
      'documento_numero': '12ABC34501DE35',
      'email_contato': 'contato.iris@example.com',
      'whatsapp': '+55 43 90000-0013',
      'cep': '86430000',
      'rua': 'Avenida Oliveira Motta',
      'numero': '300',
      'bairro': 'Centro',
      'cidade': 'Santo Antônio da Platina',
      'uf': 'PR',
      'latitude': -23.2915,
      'longitude': -50.0930,
      'cor': '#8E4A9E',
      'frase': 'Olhar de quem se cuida',
      'capa': 'lugar-atelie-iris.jpg',
      'autorizacao_capa': 'sim',
    },
  ],
  'Horários': [
    for (final day in ['segunda', 'terça', 'quarta', 'quinta', 'sexta']) ...[
      {
        'salao': _bela,
        'quem': 'salão',
        'dia': day,
        'abre': '9:00',
        'fecha': '12:00',
      },
      {
        'salao': _bela,
        'quem': 'salão',
        'dia': day,
        'abre': '13:00',
        'fecha': '19:00',
      },
    ],
    {
      'salao': _bela,
      'quem': 'salão',
      'dia': 'sábado',
      'abre': '09:00',
      'fecha': '14:00',
    },
    for (final day in ['quarta', 'quinta', 'sexta'])
      {
        'salao': _bela,
        'quem': 'P03',
        'dia': day,
        'abre': '13:00',
        'fecha': '19:00',
      },
    for (final day in ['terça', 'quarta', 'quinta', 'sexta', 'sábado'])
      {
        'salao': _dalia,
        'quem': 'Salão',
        'dia': day,
        'abre': '8h',
        'fecha': '18h',
      },
    for (final day in ['segunda', 'quarta', 'sexta'])
      {
        'salao': _iris,
        'quem': 'salão',
        'dia': day,
        'abre': '10:00',
        'fecha': '20:00',
      },
  ],
  'Fechamentos e feriados': [
    {
      'salao': _bela,
      'de': '24/12/2026',
      'ate': '26/12/2026',
      'motivo': 'Recesso de Natal',
    },
    {'salao': _bela, 'feriado': const SheetDate(2026, 11, 20), 'abre': 'sim'},
    {
      'salao': _dalia,
      'de': '2027-01-04',
      'ate': '2027-01-15',
      'motivo': 'Férias',
    },
  ],
  'Serviços': [
    {
      'salao': _bela,
      'codigo': 'S01',
      'categoria': 'Cabelo',
      'tipo': 'Escova',
      'nome': 'Escova modelada',
      'modo_preco': 'fixo',
      'preco': '60,00',
      'duracao': '45',
      'foto': 'servico-escova-modelada.jpg',
      'autorizacao_foto': 'sim',
      'descricao_foto': 'Cabelo com escova modelada',
    },
    {
      'salao': _bela,
      'codigo': 'S02',
      'categoria': 'cabelo',
      'tipo': 'Progressiva e alisamento',
      'nome': 'Progressiva',
      'descricao': 'Alisamento com acabamento natural.',
      'modo_preco': 'a partir de',
      'duracao': '2h30',
      'pergunta_opcoes': 'Escolha o comprimento',
      'antes_de_vir': 'Venha com o cabelo lavado há dois dias.',
      'manutencao_dias': 90,
      'foto': 'servico-progressiva.jpg',
      'autorizacao_foto': 'sim',
    },
    {
      'salao': _bela,
      'codigo': 'S03',
      'categoria': 'Cabelo',
      'tipo': 'Corte',
      'nome': 'Corte',
      'modo_preco': 'fixo',
      'preco': 70,
      'duracao': '1h',
      'limpeza_min': 10,
    },
    {
      'salao': _bela,
      'codigo': 'S04',
      'categoria': 'Unhas',
      'tipo': 'Esmaltação em gel',
      'nome': 'Manicure em gel',
      'modo_preco': 'fixo',
      'preco': r'R$ 85,00',
      'duracao': '1h15',
      'foto': 'servico-manicure.jpg',
      'autorizacao_foto': 'sim',
    },
    {
      'salao': _bela,
      'codigo': 'S05',
      'categoria': 'Unhas',
      'tipo': 'Alongamento',
      'nome': 'Alongamento em gel',
      'modo_preco': 'fixo',
      'preco': '160',
      'duracao': '2h',
      'foto': 'servico-alongamento.jpg',
      'autorizacao_foto': 'sim',
    },
    {
      'salao': _bela,
      'codigo': 'S06',
      'categoria': 'Unhas',
      'tipo': 'Pedicure',
      'nome': 'Pedicure',
      'modo_preco': 'fixo',
      'preco': '50,00',
      'duracao': '50 min',
    },
    {
      'salao': _bela,
      'codigo': 'S07',
      'categoria': 'Sobrancelhas',
      'tipo': 'Design',
      'nome': 'Design de sobrancelhas',
      'modo_preco': 'fixo',
      'preco': '45,00',
      'duracao': '30',
    },
    {
      'salao': _dalia,
      'codigo': 'S01',
      'categoria': 'Unhas',
      'tipo': 'Esmaltação em gel',
      'nome': 'Manicure em gel',
      'modo_preco': 'fixo',
      'preco': '80,00',
      'duracao': '1h10',
    },
    {
      'salao': _dalia,
      'codigo': 'S02',
      'categoria': 'Unhas',
      'tipo': 'Pedicure',
      'nome': 'Pedicure',
      'modo_preco': 'fixo',
      'preco': '60,00',
      'duracao': '50',
    },
    {
      'salao': _dalia,
      'codigo': 'S03',
      'categoria': 'Estética facial',
      'tipo': 'Limpeza de pele',
      'nome': 'Limpeza de pele profunda',
      'modo_preco': 'fixo',
      'preco': '120,00',
      'duracao': '1h30',
    },
    {
      'salao': _dalia,
      'codigo': 'S04',
      'categoria': 'Massagem e spa',
      'tipo': 'Massagem relaxante',
      'nome': 'Massagem relaxante',
      'modo_preco': 'fixo',
      'preco': '150,00',
      'duracao': '1h',
    },
    {
      'salao': _dalia,
      'codigo': 'S05',
      'categoria': 'Estética facial',
      'tipo': 'Outro',
      'nome': 'Avaliação de pele',
      'modo_preco': 'sob avaliação',
      'duracao': '30',
    },
    {
      'salao': _iris,
      'codigo': 'S01',
      'categoria': 'Cílios',
      'tipo': 'Extensão fio a fio',
      'nome': 'Extensão de cílios',
      'modo_preco': 'fixo',
      'preco': '180,00',
      'duracao': '2h',
    },
    {
      'salao': _iris,
      'codigo': 'S02',
      'categoria': 'Sobrancelhas',
      'tipo': 'Design com henna',
      'nome': 'Design de sobrancelhas com henna',
      'modo_preco': 'fixo',
      'preco': '50,00',
      'duracao': '40',
    },
    {
      'salao': _iris,
      'codigo': 'S03',
      'categoria': 'Maquiagem',
      'tipo': 'Maquiagem social',
      'nome': 'Maquiagem social',
      'modo_preco': 'fixo',
      'preco': '150,00',
      'duracao': '1h',
    },
  ],
  'Opções': [
    {
      'salao': _bela,
      'servico': 'S02',
      'codigo': 'S02-O1',
      'nome': 'Curto',
      'duracao': '2h',
      'preco': '180,00',
    },
    {
      'salao': _bela,
      'servico': 'S02',
      'codigo': 'S02-O2',
      'nome': 'Médio',
      'duracao': '2h30',
      'preco': '220,00',
    },
    {
      'salao': _bela,
      'servico': 'S02',
      'codigo': 'S02-O3',
      'nome': 'Longo',
      'duracao': '3h',
      'preco': '280,00',
    },
  ],
  'Adicionais': [
    {
      'salao': _bela,
      'servico': 'S02',
      'codigo': 'S02-A1',
      'nome': 'Hidratação',
      'duracao': '20',
      'preco': '40,00',
    },
    {
      'salao': _dalia,
      'servico': 'S01',
      'codigo': 'S01-A1',
      'nome': 'Decoração',
      'duracao': 10,
      'preco': 0,
    },
  ],
  'Equipe': [
    {
      'salao': _bela,
      'codigo': 'P01',
      'nome': 'Ana Paula',
      'especialidade': 'Cabeleireira · cor e cachos',
      'apresentacao': 'Cabeleireira há 12 anos, apaixonada por cachos.',
      'foto': 'pro-ana-paula.jpg',
      'autorizacao_foto': 'sim',
      'servicos': 'S01, S02, S03',
      'e_a_dona': 'sim',
    },
    {
      'salao': _bela,
      'codigo': 'P02',
      'nome': 'Bianca',
      'especialidade': 'Manicure · unhas em gel',
      'foto': 'pro-bianca.jpg',
      'autorizacao_foto': 'sim',
      'servicos': 'S04,S05,S06',
      'email': 'bianca.exemplo@example.com',
      'papel': 'profissional',
    },
    {
      'salao': _bela,
      'codigo': 'P03',
      'nome': 'Carol',
      'especialidade': 'Designer de sobrancelhas',
      'foto': 'pro-carol.jpg',
      'autorizacao_foto': 'sim',
      'servicos': 'S07',
    },
    {
      'salao': _dalia,
      'codigo': 'P01',
      'nome': 'Juliana',
      'especialidade': 'Esteticista',
      'foto': 'pro-juliana.jpg',
      'autorizacao_foto': 'sim',
      'servicos': 'S03, S04, S05',
      'e_a_dona': 'sim',
    },
    {
      'salao': _dalia,
      'codigo': 'P02',
      'nome': 'Carla',
      'especialidade': 'Manicure',
      'foto': 'pro-carla.jpg',
      'autorizacao_foto': 'sim',
      'servicos': 'S01; S02',
    },
    {
      'salao': _iris,
      'codigo': 'P01',
      'nome': 'Íris',
      'especialidade': 'Lash designer',
      'servicos': 'S01, S02, S03',
      'e_a_dona': 'sim',
    },
  ],
  'Fotos': [
    {
      'salao': _bela,
      'codigo': 'F01',
      'tipo': 'galeria',
      'arquivo': 'espaco-bela-flor-1.jpg',
      'autorizacao': 'sim',
      'descricao': 'As cadeiras do salão',
    },
    {
      'salao': _bela,
      'codigo': 'F02',
      'tipo': 'galeria',
      'arquivo': 'espaco-bela-flor-2.jpg',
      'autorizacao': 'sim',
    },
    {
      'salao': _bela,
      'codigo': 'F03',
      'tipo': 'galeria',
      'arquivo': 'espaco-bela-flor-3.jpg',
      'autorizacao': 'sim',
    },
    {
      'salao': _bela,
      'codigo': 'F04',
      'tipo': 'portfólio',
      'arquivo': 'portfolio-ana-1.jpg',
      'profissional': 'P01',
      'servico': 'S01',
      'titulo': 'Escova com ondas',
      'autorizacao': 'sim',
    },
    {
      'salao': _bela,
      'codigo': 'F05',
      'tipo': 'portfolio',
      'arquivo': 'portfolio-ana-2.jpg',
      'profissional': 'P01',
      'servico': 'S03',
      'titulo': 'Corte bob',
      'autorizacao': 'sim',
    },
    {
      'salao': _bela,
      'codigo': 'F06',
      'tipo': 'portfólio',
      'arquivo': 'portfolio-ana-3-grande.jpg',
      'profissional': 'P01',
      'servico': 'S02',
      'titulo': 'Progressiva',
      'rotulo': 'Antes e depois',
      'autorizacao': 'sim',
    },
    {
      'salao': _dalia,
      'codigo': 'F01',
      'tipo': 'galeria',
      'arquivo': 'nicho-estetica.jpg',
      'autorizacao': 'sim',
    },
    {
      'salao': _dalia,
      'codigo': 'F02',
      'tipo': 'galeria',
      'arquivo': 'nicho-massagem.jpg',
      'autorizacao': 'sim',
    },
  ],
};

/// The same sheet with corrections (quickstart.md, step 4): the Pedicure of
/// Bela Flor left, the Corte costs 75,00 and Carol left the team.
Rows corrected() {
  final rows = demonstration();
  rows['Serviços']!.removeWhere(
    (r) => r['salao'] == _bela && r['codigo'] == 'S06',
  );
  for (final r in rows['Serviços']!) {
    if (r['salao'] == _bela && r['codigo'] == 'S03') r['preco'] = '75,00';
  }
  rows['Equipe']!.removeWhere(
    (r) => r['salao'] == _bela && r['codigo'] == 'P03',
  );
  rows['Horários']!.removeWhere((r) => r['quem'] == 'P03');
  for (final r in rows['Equipe']!) {
    if (r['salao'] == _bela && r['codigo'] == 'P02') r['servicos'] = 'S04, S05';
  }
  return rows;
}

/// The sheet with errors (quickstart.md, step 5): an empty price in a
/// fixed service, an inverted range and a photo that is not in the folder.
Rows withErrors() {
  final rows = demonstration();
  for (final r in rows['Serviços']!) {
    if (r['salao'] == _bela && r['codigo'] == 'S03') r.remove('preco');
  }
  rows['Horários']!.add({
    'salao': _iris,
    'quem': 'salão',
    'dia': 'sábado',
    'abre': '19:00',
    'fecha': '9:00',
  });
  rows['Fotos']!.add({
    'salao': _iris,
    'codigo': 'F01',
    'tipo': 'galeria',
    'arquivo': 'nao-existe.jpg',
    'autorizacao': 'sim',
  });
  return rows;
}
