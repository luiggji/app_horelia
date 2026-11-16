# horelia_ui

O design system da Horélia em Flutter. A especificação é
[`docs/design/design-system.md`](../../docs/design/design-system.md), e as folhas
desenhadas são a DS-00 a DS-06 no canvas V2. Nenhuma tela escreve cor, tamanho ou raio
na mão: tudo sai daqui.

## Tokens

| Peça | Uso |
|---|---|
| `HoreliaColors.of(context)` | as 18 cores do design system (mais escurecimento e esqueleto), como extensão do tema |
| `HoreliaTextStyles` | os 11 estilos de texto (`displayLg` a `overline`) e o `button`; sem cor |
| `HoreliaSpacing` | escala 4 a 32, meios-passos 6, 10 e 14, margens de lista e de leitura |
| `HoreliaRadii` | `pill`, `thumb`, `field`, `card`, `cardLg`, `sheet` |
| `HoreliaSizes` | alturas de botão, campo, chip, barras e linhas; traços; ícones; tela de referência |
| `HoreliaShadows` | as seis sombras e o halo de foco, convertidas do CSS das telas |
| `HoreliaMotion.of(context, …)` | 120, 200 e 280 ms; vira zero com "reduzir movimento" |
| `HoreliaIcons` | os 24 ícones da DS-00, da Phosphor |
| `HoreliaTheme.light()` | o tema do app, montado só com os tokens |

```dart
MaterialApp(theme: HoreliaTheme.light(), home: ...);

final colors = HoreliaColors.of(context);
Text('Perto de você', style: HoreliaTextStyles.headline.copyWith(color: colors.plum));
```

## Componentes

| Componente | Folha | Estados e variações |
|---|---|---|
| `HButton` (`.primary`, `.outline`, `.text`) | DS-03 | repouso, tocado, desligado, carregando; `danger` para apagar e cancelar; `compact` (44) |
| `HIconButton` | DS-05 | ícone de 24 numa área de 44, com nome para o leitor de tela |
| `HTextField` | DS-03 | vazio, em foco, preenchido, com erro, travado, com prefixo, com ajuda, texto longo |
| `HChip` | DS-03 | filtro (40) e horário (44), repouso e escolhido |
| `HTag` | DS-03, DS-06 | destaque, sucesso, alerta e neutra, com ícone opcional |
| `HCard` | DS-04 | cartão e cartão de destaque, tocável ou não |
| `HBottomNavBar` | DS-05 | cinco abas, uma ativa |
| `HActionBar` | DS-05 | com resumo, com duas ações, com um botão |
| `HTopBar` (`.inner`, `.tab`) | DS-05 | tela interna com voltar, situação ou ações; título de aba |
| `HBottomSheet` (`.show`) | DS-05 | alça, título, texto e ações; fundo escurecido |
| `HStateView` | DS-06 | vazio, sem resultado, sem internet, erro |
| `HBrandLoader`, `HRing`, `HSkeleton` | DS-01 | flor com o ponteiro, anel e esqueleto; parados com "reduzir movimento" |
| `HLoadingView`, `HSlowLoadingView` | DS-01 | tela cheia e "quando demora" |

Nenhum componente escreve texto da interface: tudo chega por parâmetro, vindo do ARB do
app. O que as folhas não desenhavam e foi definido aqui está na seção 5 do
`design-system.md`. A flor do carregador é a imagem do kit sem ponteiros
(`assets/brand/`, em 72, 144 e 216 px); os ponteiros são desenhados por cima, como na
DS-01.

## Fontes e ícones

Montserrat e Playfair Display (licença OFL) e os ícones Phosphor (MIT) vão dentro do
pacote, em `assets/`. O app chama `HoreliaFonts.registerLicenses()` na inicialização. Para
adicionar um ícone, veja o ADR-0017.

## Testes

```bash
flutter test                    # testes de unidade e de imagem
flutter test --update-goldens   # gera de novo as imagens, depois de uma mudança visual de propósito
```

As imagens ficam em `test/goldens/` e `test/components/goldens/`: `ci/` (texto em blocos,
roda em qualquer máquina) e `linux/` (fontes reais, para comparar com as folhas V2). Cada
componente tem uma imagem em fonte normal e outra em fonte 2× (`*_large.png`). A página de tokens
(`test/helpers/tokens_sheet.dart`) é uma cópia da DS-00 feita só com os tokens.
