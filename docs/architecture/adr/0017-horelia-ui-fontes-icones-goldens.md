# ADR-0017: `horelia_ui`: fontes, ícones e testes de imagem

- Status: aceito
- Data: 16/11/2026

## Contexto

O bloco 4 do Sprint 0 leva o design system para o código. Três escolhas tinham
dependência ou arquivo de terceiros: as fontes da marca, os ícones Phosphor e a
ferramenta dos testes de imagem (golden), já citada no `CLAUDE.md` (alchemist).

## Decisão

**Fontes.** Montserrat 400, 500 e 600 e Playfair Display 600, os pesos que as telas V2
usam, ficam em `packages/horelia_ui/assets/fonts/` como arquivos estáticos (TTF do
Google Fonts, Montserrat 9.000 e Playfair Display 1.203), com a licença SIL Open Font
License ao lado. Os estilos de texto passam `package: horelia_ui`, então os apps recebem
as fontes sem declarar nada. A Playfair usa algarismos alinhados (`lnum`), como pede o
design system. `HoreliaFonts.registerLicenses()` põe as licenças na tela de licenças do
app.

**Ícones.** O pacote `phosphor_flutter` (2.1.0, de 2024) não compila no Flutter 3.47:
ele estende `IconData`, que virou classe final. No lugar dele, as fontes oficiais da
Phosphor (pacote npm `@phosphor-icons/web` 2.1.2, licença MIT), nos pesos regular e
fill, ficam em `assets/icons/`, e `HoreliaIcons` declara cada ícone como `IconData`
constante, com o nome da Phosphor em comentário. O build de release mantém só os
desenhos usados. Os ícones próprios dos nichos vão seguir o mesmo caminho.

**Testes de imagem.** `alchemist` 0.14.1, como dependência de desenvolvimento do
`horelia_ui`. Cada teste gera duas imagens:

- `goldens/ci/`: texto desenhado como blocos; igual em qualquer máquina, roda sempre;
- `goldens/linux/`: com as fontes reais, para comparar com as folhas V2; só roda no
  Linux, que também é o sistema do CI, porque o desenho do texto muda entre sistemas.

A primeira imagem é a página de tokens, uma cópia em Flutter da folha DS-00 desenhada
só com os tokens (`test/helpers/tokens_sheet.dart`).

## Alternativas

- **`phosphoricons_flutter` (comunitário, atualizado em 2026):** resolveria hoje, mas
  depende de um mantenedor só, e o pacote oficial já parou uma vez.
- **SVG por ícone com `flutter_svg`:** mais uma dependência e mais trabalho para mudar
  cor e tamanho, sem ganho sobre a fonte.
- **Fontes variáveis (um arquivo por família):** menos arquivos, mas o Flutter não
  escolhe o peso pelo `FontWeight` em fonte variável sem configuração extra.
- **Golden do próprio Flutter, sem alchemist:** as imagens mudariam de sistema para
  sistema, e o CI falharia por diferença de texto.

## Consequências

- Os quatro arquivos de fonte somam cerca de 660 KB e as duas fontes de ícones cerca de
  940 KB no repositório; no app, os ícones ficam só com os desenhos usados.
- Para adicionar um ícone: achar o código dele no `src/regular/style.css` do
  `@phosphor-icons/web` 2.1.2 e criar a constante em `HoreliaIcons`.
- Na comparação com a DS-00, as tabelas batem pixel a pixel. A única diferença vem dos
  nomes de token: na folha estão em fonte monoespaçada, que o teste não tem, e dois deles
  quebram linha lá e não aqui (16 px a menos em dois pontos da página).
- Mudança visual em qualquer componente do `horelia_ui` passa a quebrar um teste de
  imagem, que precisa ser gerado de novo de propósito (`flutter test --update-goldens`)
  e conferido antes do commit.
