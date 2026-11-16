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

Os componentes (botões, campos, chips, cartões, barras) entram no bloco 5 do Sprint 0.

## Fontes e ícones

Montserrat e Playfair Display (licença OFL) e os ícones Phosphor (MIT) vão dentro do
pacote, em `assets/`. O app chama `HoreliaFonts.registerLicenses()` na inicialização. Para
adicionar um ícone, veja o ADR-0017.

## Testes

```bash
flutter test                    # testes de unidade e de imagem
flutter test --update-goldens   # gera de novo as imagens, depois de uma mudança visual de propósito
```

As imagens ficam em `test/goldens/`: `ci/` (texto em blocos, roda em qualquer máquina) e
`linux/` (fontes reais, para comparar com as folhas V2). A página de tokens
(`test/helpers/tokens_sheet.dart`) é uma cópia da DS-00 feita só com os tokens.
