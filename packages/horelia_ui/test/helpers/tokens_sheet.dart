import 'package:flutter/material.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// A Flutter copy of the DS-00 sheet, drawn only with `horelia_ui` tokens.
///
/// It is the reference image of the tokens: the golden test renders it at
/// 1280 wide, the width of `V2-DS-00-Fundamentos.dc.html`, so both can be put
/// side by side. Token names use Montserrat instead of a monospace font,
/// because tests have no system fonts. The logo is left out: it is an image
/// that enters with the app (block 7).
class TokensSheet extends StatelessWidget {
  /// Creates the sheet.
  const TokensSheet({super.key});

  /// Width of the DS-00 sheet.
  static const double width = 1280;

  @override
  Widget build(BuildContext context) {
    final c = HoreliaColors.of(context);
    return DefaultTextStyle(
      style: HoreliaTextStyles.body.copyWith(color: c.ink),
      child: Container(
        width: width,
        color: c.offWhite,
        padding: const EdgeInsets.all(56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 44,
          children: [
            _Header(colors: c),
            _ColorSection(colors: c),
            _TextSection(colors: c),
            _SpaceSection(colors: c),
            _ShapeSection(colors: c),
            _ShadowSection(colors: c),
            _IconSection(colors: c),
            _MotionSection(colors: c),
          ],
        ),
      ),
    );
  }
}

TextStyle _small(HoreliaColors c) =>
    HoreliaTextStyles.caption.copyWith(color: c.muted);

TextStyle _code(HoreliaColors c) => HoreliaTextStyles.caption.copyWith(
  color: c.ink,
  fontWeight: FontWeight.w500,
);

TextStyle _strong(HoreliaColors c) =>
    HoreliaTextStyles.body.copyWith(color: c.plum, fontWeight: FontWeight.w600);

class _Header extends StatelessWidget {
  const _Header({required this.colors});

  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'HORÉLIA · APP DA CLIENTE · V2',
          style: HoreliaTextStyles.overline.copyWith(
            color: c.muted,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'DS-00 Fundamentos',
          style: HoreliaTextStyles.displayLg.copyWith(color: c.plum),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Text(
            'Os valores que todas as telas da v2 usam: cor, texto, espaço, '
            'forma, sombra e ícone. Saíram de uma conferência das 60 telas '
            'desenhadas. No código, cada valor vira um token do pacote '
            'horelia_ui, e nenhuma tela escreve cor ou tamanho na mão.',
            style: HoreliaTextStyles.bodyLg.copyWith(color: c.ink),
          ),
        ),
      ],
    );
  }
}

/// A section: Playfair title, supporting text and the content, 20 apart.
class _Section extends StatelessWidget {
  const _Section({
    required this.colors,
    required this.title,
    required this.children,
    this.subtitle,
  });

  final HoreliaColors colors;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Text(
                  subtitle!,
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
              ),
            ],
          ],
        ),
        ...children,
      ],
    );
  }
}

/// Six equal columns, 20 apart. [spans] gives the columns of each child.
class _Grid6 extends StatelessWidget {
  const _Grid6({required this.children, this.spans});

  final List<Widget> children;
  final List<int>? spans;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 20,
      children: [
        for (var i = 0; i < children.length; i++)
          Expanded(flex: spans?[i] ?? 1, child: children[i]),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {required this.colors});

  final String text;
  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: HoreliaTextStyles.overline.copyWith(color: colors.muted),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.colors, required this.child});

  final HoreliaColors colors;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
    decoration: BoxDecoration(
      color: colors.surface,
      borderRadius: HoreliaRadii.cardLgRadius,
      border: Border.all(color: colors.line),
    ),
    child: child,
  );
}

/// Rows split by a divider, as `.ds-t + .ds-t` and `.ds-m + .ds-m`. A
/// `Container` keeps the border inside its size, as CSS does here.
class _Rows extends StatelessWidget {
  const _Rows({required this.colors, required this.children});

  final HoreliaColors colors;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < children.length; i++)
        if (i == 0)
          children[i]
        else
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.line)),
            ),
            child: children[i],
          ),
    ],
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.colors,
    required this.fill,
    required this.name,
    required this.code,
    required this.use,
    this.sample,
    this.sampleColor,
    this.verdict,
    this.verdictOk,
  });

  final HoreliaColors colors;
  final Color fill;
  final String name;
  final String code;
  final String use;
  final String? sample;
  final Color? sampleColor;
  final String? verdict;
  final bool? verdictOk;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final verdictColor = switch (verdictOk) {
      true => c.success,
      false => c.error,
      null => c.ink,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: HoreliaRadii.cardRadius,
            border: Border.all(color: const Color.fromRGBO(107, 59, 82, 0.10)),
          ),
          child: sample == null
              ? null
              : Text(
                  sample!,
                  style: HoreliaTextStyles.bodyLg.copyWith(
                    color: sampleColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
        const SizedBox(height: 10),
        Text(name, style: _strong(c)),
        Text(code, style: _code(c)),
        const SizedBox(height: 4),
        Text(use, style: _small(c)),
        const SizedBox(height: 6),
        Text(
          verdict ?? '',
          style: _small(c)
              .copyWith(color: verdictColor, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _ColorSection extends StatelessWidget {
  const _ColorSection({required this.colors});

  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    String ratio(Color fg, Color bg) => HoreliaColors.contrastRatio(
      fg,
      bg,
    ).toStringAsFixed(1).replaceAll('.', ',');
    return _Section(
      colors: c,
      title: 'Cor',
      subtitle:
          'Framboesa é a cor de agir. Ameixa é a cor de ler títulos. O fundo '
          'é sempre claro e quente, e o rosa bebê aparece em áreas pequenas, '
          'para a tela não ficar rosa sobre rosa.',
      children: [
        _Label('Marca', colors: c),
        _Grid6(
          children: [
            _Swatch(
              colors: c,
              fill: c.raspberry,
              sample: 'Aa',
              sampleColor: c.white,
              name: 'Framboesa',
              code: 'raspberry · #B63B64',
              use: 'Botão principal, link, seleção e o que está ativo.',
              verdict: 'Texto: sim · ${ratio(c.raspberry, c.offWhite)}:1',
              verdictOk: true,
            ),
            _Swatch(
              colors: c,
              fill: c.plum,
              sample: 'Aa',
              sampleColor: c.white,
              name: 'Ameixa',
              code: 'plum · #6B3B52',
              use: 'Títulos, ícones e nomes.',
              verdict: 'Texto: sim · ${ratio(c.plum, c.offWhite)}:1',
              verdictOk: true,
            ),
            _Swatch(
              colors: c,
              fill: c.babyPink,
              sample: 'Aa',
              sampleColor: c.plum,
              name: 'Rosa bebê',
              code: 'babyPink · #FAD8E2',
              use: 'Etiquetas, avisos e fundos pequenos de destaque.',
              verdict: 'Ameixa por cima · ${ratio(c.plum, c.babyPink)}:1',
              verdictOk: true,
            ),
            _Swatch(
              colors: c,
              fill: c.lilac,
              name: 'Lilás',
              code: 'lilac · #C9A1D9',
              use: 'Só enfeite: bolinhas das ilustrações.',
              verdict: 'Texto: nunca · ${ratio(c.lilac, c.offWhite)}:1',
              verdictOk: false,
            ),
            _Swatch(
              colors: c,
              fill: c.taupe,
              name: 'Taupe',
              code: 'taupe · #C9A7A3',
              use: 'Borda de campo, alça da folha, opção vazia.',
              verdict: 'Texto: nunca · ${ratio(c.taupe, c.offWhite)}:1',
              verdictOk: false,
            ),
            _Swatch(
              colors: c,
              fill: c.offWhite,
              name: 'Off-white',
              code: 'offWhite · #F8F5F2',
              use: 'Fundo de todas as telas.',
            ),
          ],
        ),
        _Label('Neutros', colors: c),
        _Grid6(
          children: [
            _Swatch(
              colors: c,
              fill: c.ink,
              sample: 'Aa',
              sampleColor: c.white,
              name: 'Tinta',
              code: 'ink · #45243A',
              use: 'Texto de leitura.',
              verdict: 'Texto: sim · ${ratio(c.ink, c.offWhite)}:1',
              verdictOk: true,
            ),
            _Swatch(
              colors: c,
              fill: c.muted,
              sample: 'Aa',
              sampleColor: c.white,
              name: 'Apoio',
              code: 'muted · #7A5A67',
              use: 'Texto de apoio, legenda e ícone secundário.',
              verdict: 'Texto: sim · ${ratio(c.muted, c.offWhite)}:1',
              verdictOk: true,
            ),
            _Swatch(
              colors: c,
              fill: c.surface,
              name: 'Superfície',
              code: 'surface · #FFFDFB',
              use: 'Cartões, campos, barras e folhas.',
            ),
            _Swatch(
              colors: c,
              fill: c.line,
              name: 'Linha',
              code: 'line · #EBDDDC',
              use: 'Divisores, borda de chip, trilho e botão desligado.',
            ),
            _Swatch(
              colors: c,
              fill: c.white,
              name: 'Branco',
              code: 'white · #FFFFFF',
              use: 'Texto sobre framboesa e sobre foto.',
            ),
            _Swatch(
              colors: c,
              fill: c.raspberryPressed,
              sample: 'Aa',
              sampleColor: c.white,
              name: 'Framboesa escura',
              code: 'raspberryPressed · #A03458',
              use:
                  'Botão principal enquanto é tocado. Novo nesta '
                  'folha.',
              verdict:
                  'Branco por cima · '
                  '${ratio(c.white, c.raspberryPressed)}:1',
              verdictOk: true,
            ),
          ],
        ),
        _Label('Estado', colors: c),
        _Grid6(
          spans: const [2, 2, 2],
          children: [
            _Swatch(
              colors: c,
              fill: c.successBg,
              sample: 'Confirmado',
              sampleColor: c.success,
              name: 'Sucesso',
              code: 'success · #2F6B4F   successBg · #E4F0E8',
              use: 'Deu certo, tem vaga, está aberto.',
              verdict: '${ratio(c.success, c.successBg)}:1',
              verdictOk: true,
            ),
            _Swatch(
              colors: c,
              fill: c.warningBg,
              sample: 'Aguardando o salão',
              sampleColor: c.warning,
              name: 'Alerta',
              code: 'warning · #8A5A0B   warningBg · #FBF0DC',
              use:
                  'Pede atenção, mas nada deu errado: poucas vagas, fora '
                  'do prazo.',
              verdict: '${ratio(c.warning, c.warningBg)}:1',
              verdictOk: true,
            ),
            _Swatch(
              colors: c,
              fill: c.errorBg,
              sample: 'Código incorreto',
              sampleColor: c.error,
              name: 'Erro',
              code: 'error · #A3262E   errorBg · #FBE9E7',
              use: 'Erro de campo e ações que apagam ou cancelam.',
              verdict: '${ratio(c.error, c.errorBg)}:1',
              verdictOk: true,
            ),
          ],
        ),
      ],
    );
  }
}

class _TextSection extends StatelessWidget {
  const _TextSection({required this.colors});

  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final rows = <(String, TextStyle, String, String)>[
      (
        '4,9',
        HoreliaTextStyles.displayLg,
        'displayLg',
        'Playfair Display 600 · 32/40 · número em destaque e título de folha '
            'do design system',
      ),
      (
        'Seu tempo também é beleza.',
        HoreliaTextStyles.displayMd,
        'displayMd',
        'Playfair Display 600 · 30/36 · frases das boas-vindas',
      ),
      (
        'Agendamentos',
        HoreliaTextStyles.titleLg,
        'titleLg',
        'Playfair Display 600 · 28/36 · título de tela e nome do salão sobre '
            'a capa',
      ),
      (
        'Cancelar este horário?',
        HoreliaTextStyles.titleMd,
        'titleMd',
        'Playfair Display 600 · 22/28 · título de folha, de estado vazio e a '
            'data no cartão do horário',
      ),
      (
        'Studio Bela Flor',
        HoreliaTextStyles.titleSm,
        'titleSm',
        'Playfair Display 600 · 18/24 · nome do salão no cartão do '
            'agendamento',
      ),
      (
        'Perto de você',
        HoreliaTextStyles.headline,
        'headline',
        'Montserrat 600 · 18/24 · título de seção e o total em reais',
      ),
      (
        'Escova modelada',
        HoreliaTextStyles.label,
        'label',
        'Montserrat 600 · 16/22 · título de cartão e de linha',
      ),
      (
        'Entre em segundos. A conta é criada na hora.',
        HoreliaTextStyles.bodyLg.copyWith(color: c.ink),
        'bodyLg',
        'Montserrat 400 · 16/24 · texto de leitura e campo. Em 600 é o texto '
            'dos botões',
      ),
      (
        'Cabelo · Unhas · Sobrancelhas · 450 m',
        HoreliaTextStyles.body.copyWith(color: c.ink),
        'body',
        'Montserrat 400, 500 ou 600 · 14/20 · o tamanho padrão do app',
      ),
      (
        'Rua das Flores, 120 · Centro',
        HoreliaTextStyles.caption.copyWith(color: c.muted),
        'caption',
        'Montserrat 400, 500 ou 600 · 12/16 · legenda, etiqueta e rótulo da '
            'barra de baixo',
      ),
      (
        'SEXTA',
        HoreliaTextStyles.overline.copyWith(color: c.muted),
        'overline',
        'Montserrat 600 · 12/16 · caixa alta, espaço entre letras 0,6 · '
            'rótulo curto acima de um valor',
      ),
    ];
    return _Section(
      colors: c,
      title: 'Texto',
      subtitle:
          'Duas fontes. Playfair Display só na marca e nos títulos de '
          'destaque; Montserrat em todo o resto. Nada abaixo de 12. Peso 400 '
          'para ler, 500 para rótulo e 600 para o que é título ou ação.',
      children: [
        _Panel(
          colors: c,
          child: _Rows(
            colors: c,
            children: [
              for (final (sample, style, token, use) in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    spacing: 24,
                    children: [
                      Expanded(
                        child: Text(
                          sample,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style.color == null
                              ? style.copyWith(color: c.plum)
                              : style,
                        ),
                      ),
                      SizedBox(
                        width: 470,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              token,
                              style: _code(c)
                                  .copyWith(fontWeight: FontWeight.w600),
                            ),
                            Text(use, style: _small(c)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A row of the measures and motion panels: name, value and explanation.
class _MeasureRow extends StatelessWidget {
  const _MeasureRow({
    required this.colors,
    required this.name,
    required this.value,
    required this.note,
  });

  final HoreliaColors colors;
  final String name;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 12,
      children: [
        SizedBox(width: 150, child: Text(name, style: _strong(colors))),
        SizedBox(width: 170, child: Text(value, style: _code(colors))),
        Expanded(child: Text(note)),
      ],
    ),
  );
}

class _SpaceSection extends StatelessWidget {
  const _SpaceSection({required this.colors});

  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    Widget bar(double size, Color color) => Column(
      spacing: 8,
      children: [
        Container(
          width: size,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.all(Radius.circular(3)),
          ),
        ),
        Text(size.toInt().toString(), style: _code(c)),
      ],
    );
    final left = [
      ('Tela de referência', '390 × 844', 'iPhone de tamanho comum.'),
      ('Margem lateral', '20 ou 24', '20 em listas, 24 em telas de leitura.'),
      ('Entre cartões', '12 a 16', '8 quando são linhas da mesma lista.'),
      ('Área de toque', '44 × 44 no mínimo', 'Mesmo quando o desenho é menor.'),
      ('Botão e campo', '52 de altura', 'Botão compacto: 44.'),
    ];
    final right = [
      ('Chip', '40 de altura', 'Horário: 44. Etiqueta: 24.'),
      ('Barra de topo', '56', 'Abaixo da área do relógio (47).'),
      ('Barra de baixo', '64 + 34', '34 é a área do gesto de início.'),
      (
        'Barra de ação',
        '12 · 20 · 34',
        'Respiro em cima, dos lados e embaixo.',
      ),
      ('Linha de lista', '52 ou 56', '56 quando tem segunda linha.'),
    ];
    Widget column(List<(String, String, String)> rows) => _Rows(
      colors: c,
      children: [
        for (final (name, value, note) in rows)
          _MeasureRow(colors: c, name: name, value: value, note: note),
      ],
    );
    return _Section(
      colors: c,
      title: 'Espaço e medidas',
      subtitle:
          'A escala anda de 4 em 4. Os meios-passos (6, 10 e 14) só valem '
          'dentro de um componente, nunca entre blocos da tela.',
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 28,
          children: [
            for (final size in HoreliaSpacing.scale) bar(size, c.raspberry),
            Container(width: 1, height: 56, color: c.line),
            for (final size in HoreliaSpacing.halfSteps) bar(size, c.taupe),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  'Framboesa: entre blocos e dentro de componentes. Taupe: só '
                  'dentro de componentes.',
                  style: _small(c),
                ),
              ),
            ),
          ],
        ),
        _Panel(
          colors: c,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 48,
            children: [
              Expanded(child: column(left)),
              Expanded(child: column(right)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShapeSection extends StatelessWidget {
  const _ShapeSection({required this.colors});

  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final side = BorderSide(color: c.plum, width: HoreliaSizes.strokeEmphasis);
    Widget box(
      BorderRadius radius,
      String name,
      String code,
      String use, {
      bool openBottom = false,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Container(
          height: 72,
          decoration: BoxDecoration(
            color: c.babyPink,
            borderRadius: radius,
            border: openBottom
                ? Border(top: side, left: side, right: side)
                : Border.fromBorderSide(side),
          ),
        ),
        Text(name, style: _strong(c)),
        Text(code, style: _code(c)),
        Text(use, style: _small(c)),
      ],
    );
    Widget stroke(double width, String value, String use) => Row(
      spacing: 10,
      children: [
        Container(width: 56, height: width, color: c.plum),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: value,
                style: TextStyle(color: c.plum, fontWeight: FontWeight.w600),
              ),
              TextSpan(text: ' · $use'),
            ],
          ),
          style: _small(c),
        ),
      ],
    );
    return _Section(
      colors: c,
      title: 'Forma',
      subtitle:
          'Cantos bem arredondados e botões em pílula. Seis raios dão conta '
          'de tudo.',
      children: [
        _Grid6(
          children: [
            box(
              HoreliaRadii.pillRadius,
              'Pílula',
              'radiusPill · metade da altura',
              'Botão, chip, etiqueta, busca.',
            ),
            box(
              HoreliaRadii.thumbRadius,
              'Miniatura',
              'radiusThumb · 12',
              'Foto pequena de serviço e de portfólio.',
            ),
            box(
              HoreliaRadii.fieldRadius,
              'Campo',
              'radiusField · 14',
              'Campo de texto, casa do código, bloco da data.',
            ),
            box(
              HoreliaRadii.cardRadius,
              'Cartão',
              'radiusCard · 16',
              'Cartões, avisos e grupos de linhas.',
            ),
            box(
              HoreliaRadii.cardLgRadius,
              'Cartão de destaque',
              'radiusCardLg · 20',
              'Cartão do horário, da profissional e o calendário.',
            ),
            box(
              HoreliaRadii.sheetRadius,
              'Folha',
              'radiusSheet · 28',
              'Só nos cantos de cima da folha inferior.',
              openBottom: true,
            ),
          ],
        ),
        Row(
          spacing: 40,
          children: [
            stroke(
              HoreliaSizes.strokeHairline,
              '1',
              'divisor e borda em repouso',
            ),
            stroke(
              HoreliaSizes.strokeEmphasis,
              '1,5',
              'contorno de botão, item escolhido, campo em foco',
            ),
            stroke(3, '2 a 3', 'anel de foto e de logo, aba ativa'),
          ],
        ),
      ],
    );
  }
}

class _ShadowSection extends StatelessWidget {
  const _ShadowSection({required this.colors});

  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    Widget sample(
      List<BoxShadow> shadow,
      String name,
      String code,
      String use, {
      BorderRadius radius = HoreliaRadii.cardRadius,
      Color? fill,
      Border? border,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Container(
          height: 72,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: fill ?? c.surface,
            borderRadius: radius,
            border: border,
            boxShadow: shadow,
          ),
        ),
        Text(name, style: _strong(c)),
        Text(code, style: _code(c)),
        Text(use, style: _small(c)),
      ],
    );
    return _Section(
      colors: c,
      title: 'Sombra',
      subtitle:
          'Sombras suaves e arroxeadas, nunca cinza. As telas tinham 37 '
          'variações; elas viram estas seis.',
      children: [
        _Grid6(
          children: [
            sample(
              HoreliaShadows.card,
              'Cartão',
              'shadowCard',
              '0 8 24 · ameixa 8%',
            ),
            sample(
              HoreliaShadows.raised,
              'Cartão de destaque',
              'shadowRaised',
              '0 12 28 · ameixa 12%',
            ),
            sample(
              HoreliaShadows.float,
              'Sobre foto ou mapa',
              'shadowFloat',
              '0 4 12 · tinta 20%',
            ),
            sample(
              HoreliaShadows.bar,
              'Barra de baixo',
              'shadowBar',
              '0 −8 24 · ameixa 6% · para cima',
              radius: BorderRadius.zero,
              border: Border(top: BorderSide(color: c.line)),
            ),
            sample(
              HoreliaShadows.sheet,
              'Folha',
              'shadowSheet',
              '0 −12 40 · tinta 20% · para cima',
              radius: HoreliaRadii.sheetRadius,
            ),
            sample(
              HoreliaShadows.action,
              'Botão principal',
              'shadowAction',
              '0 8 20 · framboesa 24%',
              radius: HoreliaRadii.pillRadius,
              fill: c.raspberry,
            ),
          ],
        ),
      ],
    );
  }
}

class _IconSection extends StatelessWidget {
  const _IconSection({required this.colors});

  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final entries = HoreliaIcons.all.entries.toList();
    Widget cell(MapEntry<String, IconData> entry) => Column(
      spacing: 6,
      children: [
        Icon(
          entry.value,
          size: HoreliaSizes.iconLg,
          color: entry.value == HoreliaIcons.rating ? c.raspberry : c.plum,
        ),
        Text(entry.key, textAlign: TextAlign.center, style: _small(c)),
      ],
    );
    return _Section(
      colors: c,
      title: 'Ícones',
      subtitle:
          'Traço fino de 1,5, pontas e cantos redondos, sem preenchimento. A '
          'estrela da nota é a única cheia. 24 na barra de baixo e no topo, '
          '20 a 22 em linhas e campos, 16 a 18 ao lado de texto. No app, a '
          'família é a Phosphor; o ícone herda a cor do texto ao lado. Ícone '
          'sem texto sempre tem nome para o leitor de tela.',
      children: [
        Column(
          spacing: 20,
          children: [
            for (var row = 0; row < entries.length; row += 12)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final entry in entries.skip(row).take(12))
                    Expanded(child: cell(entry)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _MotionSection extends StatelessWidget {
  const _MotionSection({required this.colors});

  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    String ms(Duration d) => '${d.inMilliseconds} ms';
    final rows = [
      (
        'Toque',
        ms(HoreliaMotion.tap),
        'O botão escurece e volta. Sem pulo nem mola.',
      ),
      (
        'Troca de estado',
        ms(HoreliaMotion.stateChange),
        'Chip, aba, chave e item escolhido.',
      ),
      (
        'Folha e tela',
        ms(HoreliaMotion.sheet),
        'A folha sobe de baixo; a tela nova entra pela direita.',
      ),
      (
        'Carregador',
        '2,4 s por volta',
        'O ponteiro da flor gira. Regras na folha DS-01.',
      ),
      (
        'Reduzir movimento',
        'ligado no aparelho',
        'Tudo troca sem animação, e o carregador fica parado.',
      ),
    ];
    return _Section(
      colors: c,
      title: 'Movimento',
      children: [
        _Panel(
          colors: c,
          child: _Rows(
            colors: c,
            children: [
              for (final (name, value, note) in rows)
                _MeasureRow(colors: c, name: name, value: value, note: note),
            ],
          ),
        ),
      ],
    );
  }
}
