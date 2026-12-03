# Ferramentas de design

Scripts de apoio para as telas V2 do app da cliente. Só rodam na máquina de quem
desenvolve: nada daqui entra nos apps (ADR-0012).

| Script | O que faz |
|---|---|
| `render_v2.cjs` | Renderiza cada prancha V2 (`docs/design/fontes/claude-design-v2/*.dc.html`) em PNG, no tamanho real, para conferir a tela e comparar com o Flutter. Avisa se a prancha não tem o tamanho declarado no `canvas.json` ou se uma folha do design system tem conteúdo cortado. |
| `build_brand.cjs` | Gera todas as imagens da marca a partir de `docs/references/logo/horelia-simbolo.svg` e `horelia-logo.svg`: o kit de design, o símbolo e a flor do carregador no `horelia_ui`, e o ícone e o favicon do app da cliente. A splash do sistema é só o fundo: o script gera para ela uma imagem transparente (`branding/splash_blank.png`). É o que se roda quando o símbolo muda. |
| `ngw/main.py` | Gera as pranchas do Horélia Negócios da spec 009 (NGW-06 a NGW-17) e as registra no `canvas.json`. Serve de ponto de partida para pranchas novas do Negócios no mesmo padrão. |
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

## Gerar pranchas do Horélia Negócios

`ngw/` é o gerador das pranchas NGW-06 a NGW-17 (spec 009), em Python 3, sem pacote
nenhum: `common.py` tem as peças (casca do salão com topo e lista lateral, topo do celular,
botões, campos, avisos, estados, folhas e diálogos, linhas de horário) e o CSS de
`base.css`, tirado das NGW-01 a 05. Cada `sNN_NN.py` desenha uma ou mais telas. Para gerar
de novo, a partir da raiz do repositório:

```bash
python3 tools/design/ngw/main.py && node tools/design/render_v2.cjs V2-NGW-06
```

A fonte da verdade continua sendo os `.dc.html`. O gerador só ajuda a criar pranchas novas
no mesmo padrão: para uma spec nova, crie um módulo `sNN.py` com funções `ngwNN()`, ponha o
nome dele em `MODULES`, o título do grupo em `GROUP_TITLES` e os códigos novos em `is_ours` e `ORDER` (`main.py`). Rodar de novo
regrava só as pranchas NGW-06 a 17 e as linhas delas no `canvas.json`. Se você mudar uma
prancha da 009 à mão, não rode o gerador sem levar a mudança para ele.

## Trocar o símbolo da marca

1. Substitua `docs/references/logo/horelia-simbolo.svg` (caixa de 1024, com os dois
   ponteiros num `path` de pontas redondas e o miolo num `circle`, como na v3a).
2. Gere as imagens:

```bash
node tools/design/build_brand.cjs
```

3. Em `apps/cliente`, rode os dois geradores do ícone e da splash do sistema (comandos no
   `README.md` do app) e depois restaure o favicon, que o gerador de ícones sobrescreve:

```bash
node tools/design/build_brand.cjs --favicon-only
```

4. Regere os testes de imagem (`flutter test --update-goldens` no `horelia_ui` e no app).

O ícone do app é o símbolo sobre o fundo escolhido em `ICON_BACKGROUND`: `roseForte`, o
rosé forte que o dono escolheu, ou `roseMedio`, `rose`, `roseClaro`, `creme`, `ameixa` e
`framboesa` para comparar. O tamanho do símbolo é `ICON_SYMBOL_SHARE`. Para trocar o fundo,
mude a constante e repita os passos 2 e 3.

O script confere se o desenho continua centralizado no quadro de exportação. Se o símbolo
novo mudar de lugar ou de tamanho dentro da caixa, ele para e pede para ajustar o quadro
(`FRAME`) e, junto, a posição do relógio no `HBrandLoader` (`loaders.dart`) e nas
pranchas `V2-CLI-01` e `V2-DS-01`. O logo completo (`horelia-logo.svg` e a versão de
fundo escuro) embute o símbolo; ao trocar o símbolo, troque também o trecho dele ali.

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
