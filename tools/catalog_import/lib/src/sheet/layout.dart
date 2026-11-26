/// The sheets of the template `catalogo-horelia.xlsx` and their columns
/// (contracts/import.md, "A planilha"). The reader and the template use the
/// same list, so a column the template offers is a column the reader reads.
library;

import 'package:horelia_catalog_import/src/sheet/text_fold.dart';
import 'package:horelia_catalog_import/src/sheet/vocabulary.dart';

/// A column of a sheet.
class ColumnSpec {
  /// The column [key] (the header, folded), what it asks ([help]), whether
  /// it is [required] in every row and the [choices] of its list, if any.
  const ColumnSpec(
    this.key,
    this.help, {
    this.required = false,
    this.choices,
    this.choicesSheet,
  });

  /// The header of the column, as the reader matches it.
  final String key;

  /// What goes in it, for the "Como preencher" sheet.
  final String help;

  /// Whether every row needs it.
  final bool required;

  /// The values of its dropdown list, when short and fixed.
  final List<String>? choices;

  /// The column of the "Listas" sheet that holds its dropdown, when long.
  final String? choicesSheet;
}

/// A sheet of the template.
class SheetSpec {
  /// The sheet [name], its [columns], the column that marks its header row
  /// ([marker]) and whether the authorization statement goes on top.
  const SheetSpec(
    this.name,
    this.columns, {
    required this.marker,
    this.statement = false,
    this.purpose = '',
  });

  /// The name of the sheet.
  final String name;

  /// What the sheet holds, for the "Como preencher" sheet.
  final String purpose;

  /// The columns, in the order of the template.
  final List<ColumnSpec> columns;

  /// The column whose header marks the header row.
  final String marker;

  /// Whether the authorization statement goes above the header (Q8a): every
  /// sheet that cites a photo (owner's decision of 26/11/2026).
  final bool statement;

  /// The column with [key].
  ColumnSpec column(String key) => columns.firstWhere((c) => c.key == key);
}

const _salonColumn = ColumnSpec(
  'salao',
  'endereço web do salão desta linha; só quando a planilha traz mais de um '
      'salão',
);

const _yesNo = ['sim', 'não'];

/// The "Salão" sheet: one row per salon (usually one).
const salonSheet = SheetSpec(
  'Salão',
  purpose: 'os dados do salão, uma linha por salão',
  marker: 'endereco_web',
  statement: true,
  [
    ColumnSpec(
      'endereco_web',
      'o endereço do salão na Horélia (letras, números e hífens); identifica '
          'o salão nas próximas importações',
      required: true,
    ),
    ColumnSpec(
      'email_da_dona',
      'o e-mail da conta da dona na Horélia (ela entra no app antes)',
      required: true,
    ),
    ColumnSpec('nome', 'o nome do salão', required: true),
    ColumnSpec(
      'tipo',
      'salão, studio, clínica, autônoma ou atende em casa',
      required: true,
      choices: ['salão', 'studio', 'clínica', 'autônoma', 'atende em casa'],
    ),
    ColumnSpec(
      'plano',
      'botão, flor, buquê ou jardim (vazio: o limite do Botão)',
      choices: ['botão', 'flor', 'buquê', 'jardim'],
    ),
    ColumnSpec('documento_tipo', 'cpf ou cnpj', choices: ['cpf', 'cnpj']),
    ColumnSpec('documento_numero', 'o número do documento, só dígitos'),
    ColumnSpec('email_contato', 'o e-mail de contato do salão'),
    ColumnSpec('telefone_contato', 'o telefone de contato, com DDD'),
    ColumnSpec('whatsapp', 'o WhatsApp do salão, com DDD'),
    ColumnSpec('cep', 'o CEP'),
    ColumnSpec('rua', 'a rua'),
    ColumnSpec('numero', 'o número'),
    ColumnSpec('complemento', 'o complemento'),
    ColumnSpec('bairro', 'o bairro'),
    ColumnSpec('cidade', 'a cidade'),
    ColumnSpec('uf', 'a sigla do estado'),
    ColumnSpec(
      'latitude',
      'do Google Maps (botão direito no lugar), como -23,2958',
    ),
    ColumnSpec('longitude', 'do Google Maps, como -50,0778'),
    ColumnSpec('fuso', 'vazio para America/Sao_Paulo'),
    ColumnSpec('cor', 'a cor do salão, como #B63B64'),
    ColumnSpec('frase', 'a frase do salão, até 80 letras'),
    ColumnSpec('iniciais', 'de 1 a 3 letras; vazio, sugeridas pelo nome'),
    ColumnSpec('descricao', 'a apresentação do salão, até 300 letras'),
    ColumnSpec('instagram', 'o @ do Instagram'),
    ColumnSpec(
      'comodidades',
      'wi-fi, café, estacionamento, acessível, espaço para crianças, sala '
          'reservada, separados por vírgula',
    ),
    ColumnSpec('pagamentos', 'pix, cartão, dinheiro, separados por vírgula'),
    ColumnSpec(
      'vai_ate_a_cliente',
      'sim se atende na casa da cliente',
      choices: _yesNo,
    ),
    ColumnSpec('logo', 'o nome do arquivo do logo na pasta de fotos'),
    ColumnSpec(
      'autorizacao_logo',
      'sim: a declaração acima vale para o logo',
      choices: _yesNo,
    ),
    ColumnSpec('capa', 'o nome do arquivo da capa na pasta de fotos'),
    ColumnSpec('descricao_capa', 'o que a capa mostra, para leitor de tela'),
    ColumnSpec(
      'autorizacao_capa',
      'sim: a declaração acima vale para a capa',
      choices: _yesNo,
    ),
    ColumnSpec(
      'ordem_categorias',
      'os nomes das categorias na ordem do salão, separados por vírgula',
    ),
  ],
);

/// The "Horários" sheet.
const hoursSheet = SheetSpec(
  'Horários',
  purpose:
      'o horário do salão e as jornadas; várias linhas no mesmo dia são '
      'várias faixas, e dia sem linha fica fechado',
  marker: 'quem',
  [
    _salonColumn,
    ColumnSpec(
      'quem',
      'salão, ou o código da profissional (sem linhas, a jornada dela é o '
          'horário do salão)',
      required: true,
    ),
    ColumnSpec(
      'dia',
      'segunda a domingo',
      required: true,
      choices: weekdayNames,
    ),
    ColumnSpec('abre', 'a hora em que abre, como 9:00', required: true),
    ColumnSpec('fecha', 'a hora em que fecha, como 18:00', required: true),
  ],
);

/// The "Fechamentos e feriados" sheet.
const closuresSheet = SheetSpec(
  'Fechamentos e feriados',
  purpose:
      'dias em que o salão fecha (de, ate, motivo) e feriados nacionais em '
      'que abre (feriado, abre)',
  marker: 'de',
  [
    _salonColumn,
    ColumnSpec('de', 'o primeiro dia fechado, como 24/12/2026'),
    ColumnSpec('ate', 'o último dia fechado'),
    ColumnSpec('motivo', 'interno, só a equipe vê'),
    ColumnSpec('feriado', 'a data de um feriado nacional'),
    ColumnSpec('abre', 'sim se o salão abre nesse feriado', choices: _yesNo),
  ],
);

/// The "Serviços" sheet.
const servicesSheet = SheetSpec(
  'Serviços',
  purpose: 'os serviços; a ordem das linhas é a ordem dentro de cada categoria',
  marker: 'codigo',
  statement: true,
  [
    _salonColumn,
    ColumnSpec(
      'codigo',
      'um código que a dona inventa e não muda (S01, S02...)',
      required: true,
    ),
    ColumnSpec(
      'categoria',
      'a categoria da Horélia',
      required: true,
      choicesSheet: 'categoria',
    ),
    ColumnSpec(
      'tipo',
      'o tipo de serviço da Horélia, ou Outro',
      required: true,
      choicesSheet: 'tipo',
    ),
    ColumnSpec('nome', 'o nome do serviço no salão', required: true),
    ColumnSpec('descricao', 'até 300 letras'),
    ColumnSpec(
      'modo_preco',
      'fixo, a partir de ou sob avaliação',
      required: true,
      choices: ['fixo', 'a partir de', 'sob avaliação'],
    ),
    ColumnSpec('preco', 'em reais, como 120,00 (vazio sob avaliação)'),
    ColumnSpec('duracao', 'como 1h30 ou 90', required: true),
    ColumnSpec('antes_de_vir', 'o aviso para a cliente, até 200 letras'),
    ColumnSpec('limpeza_min', 'minutos de intervalo depois, de 0 a 120'),
    ColumnSpec('manutencao_dias', 'em quantos dias voltar, de 1 a 365'),
    ColumnSpec(
      'pergunta_opcoes',
      'a pergunta das opções, como Escolha o comprimento',
    ),
    ColumnSpec('foto', 'o nome do arquivo da foto do serviço'),
    ColumnSpec('descricao_foto', 'o que a foto mostra, para leitor de tela'),
    ColumnSpec(
      'autorizacao_foto',
      'sim: a declaração acima vale para a foto do serviço',
      choices: _yesNo,
    ),
    ColumnSpec(
      'situacao',
      'ativo ou pausado (vazio: ativo)',
      choices: ['ativo', 'pausado'],
    ),
  ],
);

const List<ColumnSpec> _itemColumns = [
  _salonColumn,
  ColumnSpec('servico', 'o código do serviço', required: true),
  ColumnSpec('codigo', 'um código que não muda (S01-O1...)', required: true),
  ColumnSpec('nome', 'até 40 letras', required: true),
  ColumnSpec('duracao', 'como 1h30 ou 90', required: true),
  ColumnSpec('preco', 'em reais, como 40,00', required: true),
];

/// The "Opções" sheet: the cliente chooses exactly one.
const variantsSheet = SheetSpec(
  'Opções',
  purpose:
      'as opções de um serviço, das quais a cliente escolhe uma (pelo '
      'menos duas)',
  marker: 'servico',
  _itemColumns,
);

/// The "Adicionais" sheet: duration and price added to the choice.
const addonsSheet = SheetSpec(
  'Adicionais',
  purpose: 'os adicionais; a duração e o preço são o que eles acrescentam',
  marker: 'servico',
  _itemColumns,
);

/// The "Equipe" sheet.
const staffSheet = SheetSpec(
  'Equipe',
  purpose: 'quem atende; a ordem das linhas é a ordem da equipe',
  marker: 'codigo',
  statement: true,
  [
    _salonColumn,
    ColumnSpec('codigo', 'um código que não muda (P01...)', required: true),
    ColumnSpec('nome', 'o nome de exibição, até 40 letras', required: true),
    ColumnSpec('especialidade', 'até 40 letras'),
    ColumnSpec('especialidade_longa', 'até 80 letras'),
    ColumnSpec('apresentacao', 'até 300 letras'),
    ColumnSpec('foto', 'o nome do arquivo da foto dela'),
    ColumnSpec('descricao_foto', 'o que a foto mostra'),
    ColumnSpec(
      'autorizacao_foto',
      'sim: a declaração acima vale para a foto dela',
      choices: _yesNo,
    ),
    ColumnSpec('servicos', 'os códigos dos serviços que ela faz, por vírgula'),
    ColumnSpec(
      'situacao',
      'ativa ou desativada (vazio: ativa)',
      choices: ['ativa', 'desativada'],
    ),
    ColumnSpec(
      'e_a_dona',
      'sim se é a própria dona (liga à conta dela)',
      choices: _yesNo,
    ),
    ColumnSpec('email', 'o e-mail para o convite de acesso à agenda'),
    ColumnSpec(
      'papel',
      'profissional, ou gerência e recepção',
      choices: ['profissional', 'gerência e recepção'],
    ),
  ],
);

/// The "Fotos" sheet: gallery and portfolio.
const photosSheet = SheetSpec(
  'Fotos',
  purpose:
      'a galeria do salão e os portfólios; a ordem das linhas é a ordem da '
      'galeria e de cada portfólio',
  marker: 'codigo',
  statement: true,
  [
    _salonColumn,
    ColumnSpec('codigo', 'um código que não muda (F01...)', required: true),
    ColumnSpec(
      'tipo',
      'galeria ou portfólio',
      required: true,
      choices: ['galeria', 'portfólio'],
    ),
    ColumnSpec(
      'arquivo',
      'o nome do arquivo na pasta de fotos',
      required: true,
    ),
    ColumnSpec('descricao', 'o que a foto mostra, até 150 letras'),
    ColumnSpec('profissional', 'no portfólio, o código da profissional'),
    ColumnSpec('servico', 'no portfólio, o código do serviço'),
    ColumnSpec('titulo', 'no portfólio, até 40 letras'),
    ColumnSpec('rotulo', 'no portfólio, até 16 letras (Antes e depois)'),
    ColumnSpec(
      'autorizacao',
      'sim: a declaração acima vale para a foto (galeria e portfólio)',
      choices: _yesNo,
    ),
  ],
);

/// Every data sheet, in the order of the template.
const List<SheetSpec> dataSheets = [
  salonSheet,
  hoursSheet,
  closuresSheet,
  servicesSheet,
  variantsSheet,
  addonsSheet,
  staffSheet,
  photosSheet,
];

/// The marker of each sheet by folded name, for `Workbook.decode`.
Map<String, String> get headerMarkers => {
  for (final sheet in dataSheets) fold(sheet.name): sheet.marker,
};
