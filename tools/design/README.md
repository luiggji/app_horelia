# Ferramentas de design

Scripts de apoio para as telas V2 do app da cliente. Só rodam na máquina de quem
desenvolve: nada daqui entra nos apps (ADR-0012).

| Script | O que faz |
|---|---|
| `render_v2.cjs` | Renderiza cada prancha V2 (`docs/design/fontes/claude-design-v2/*.dc.html`) em PNG, no tamanho real, para conferir a tela e comparar com o Flutter. Avisa se a prancha não tem o tamanho declarado no `canvas.json` ou se uma folha do design system tem conteúdo cortado. |
| `export_svg.cjs` | Converte cada prancha em SVG editável (texto de verdade, vetores e fotos) para importar no Figma, mais um `meta.json` com a fonte de cada texto e as sombras que o SVG não carrega. |

As pranchas apontam para as fotos do canvas (`/_blob/<id>`); `assets.json`, ao lado das
fontes, liga cada id a um arquivo de `docs/design/kit/`. Foto nova no canvas precisa de
uma linha nova ali.

## Como usar

Precisa de Node 20 ou mais novo e do ImageMagick (`convert` e `identify`). As fontes
vêm do Google Fonts, então a primeira execução precisa de internet. Com o Montserrat e o
Playfair Display instalados no sistema, a conferência fica mais fiel.

```bash
cd tools/design && npm install && npx playwright install chromium
```

```bash
npm run render
```

```bash
npm run render -- V2-CLI-3
```

```bash
npm run render:figma && npm run export:figma
```

Saída em `build/design/` (fora do git): `v2/` com os PNGs e `figma/` com os SVGs.

## Importar no Figma

O arquivo atual é "Horélia · App da cliente (V2)"
(https://www.figma.com/design/6UWXXucDwVZwoYSscSCEEW), com duas páginas: "Design
system" (folhas DS-00 a DS-06) e "Telas · V2" (60 telas, uma linha por fluxo). O plano
Starter do Figma permite só 3 páginas por arquivo, por isso os fluxos estão em linhas e
não em páginas.

Para refazer depois de mudar as telas, peça ao Claude numa sessão com o conector do
Figma. O caminho é:

1. `npm run render:figma && npm run export:figma`.
2. Envio de cada SVG com a ferramenta `upload_assets` do conector (o SVG vira camadas
   editáveis). O endereço `mcp.figma.com` precisa estar liberado na rede do ambiente.
3. Um script `use_figma` por página, a partir do `meta.json`: nomeia e posiciona os
   frames, troca cada texto para a fonte do produto (Montserrat ou Playfair Display)
   mantendo a linha de base, e recria sombras e anéis.

Diferenças conhecidas no Figma: os números em Playfair saem no estilo antigo (com altura
variável); para igualar ao app, ligue "Lining numbers" nos detalhes de tipo do texto.
Itens que ficavam fora da tela no protótipo (o sexto nicho do Início, por exemplo) não
são importados.
