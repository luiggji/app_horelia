# ADR-0012: Ferramentas de design em Node, fora dos apps

- Status: aceito
- Data: 16/11/2026

## Contexto

As telas V2 são arquivos HTML do Claude Design (`docs/design/fontes/claude-design-v2/`).
Para conferir cada tela no tamanho real, comparar com o Flutter depois e levar as telas
ao Figma como camadas editáveis, precisamos renderizar esse HTML num navegador e
convertê-lo em SVG. Até aqui isso era feito com scripts soltos numa sessão, que se
perdem quando ela termina.

## Decisão

Os scripts ficam em `tools/design/`, com um `package.json` próprio e três dependências
de desenvolvimento, nas versões fixas usadas nesta rodada:

- `playwright` 1.63.0: abre cada prancha num Chromium sem janela e tira a foto.
- `dom-to-svg` 0.12.2: transforma a página em SVG com texto de verdade.
- `esbuild` 0.28.2: empacota o `dom-to-svg` para rodar dentro da página.

Nada disso entra no workspace Dart, nos apps nem no CI de build dos apps. O resultado
vai para `build/design/`, que o git ignora.

## Consequências

- A conferência visual das telas e a importação no Figma podem ser refeitas por qualquer
  pessoa do time, com `npm run render` e `npm run export:figma` (passos no
  `tools/design/README.md`).
- Um segundo ecossistema de pacotes (npm) passa a existir no repositório, mas isolado
  numa pasta e só para desenvolvimento.
- Quando os golden tests do `horelia_ui` existirem, o `render_v2.cjs` serve de referência
  para a comparação lado a lado entre a tela V2 e a tela em Flutter.

## Alternativas

- **Exportar à mão pelo Claude Design ou pelo Stitch:** não gera camadas editáveis com
  as fontes do produto e não se repete do mesmo jeito.
- **Captura de imagem da tela inteira no Figma:** rápida, mas vira uma foto: não dá para
  editar texto nem medir espaços, e perde o valor para o desenvolvimento.
