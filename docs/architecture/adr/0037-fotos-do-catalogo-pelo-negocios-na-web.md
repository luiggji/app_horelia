# ADR-0037: Fotos do catálogo pelo Negócios na web

- Status: aceito
- Data: 03/12/2026
- Origem: plano da spec 009 (Horélia Negócios: catálogo e equipe pelo salão), aprovado pelo
  dono em 03/12/2026; research R11; prova curta T006 e T007
- Estende: ADR-0028 (fotos do catálogo) e ADR-0035 (pacotes de foto no app da cliente)
- Pacotes no `apps/negocios`: `image_picker` 1.2.4 (com `image_picker_for_web` 3.1.1) e
  `web` 1.1.2, que já está no lockfile do workspace como dependência de outros pacotes. O
  `image` **não** entra no Negócios

## Contexto

Com a spec 009, a dona envia pelo Negócios o logo, a capa, a galeria, a foto de cada serviço
e de cada profissional e o portfólio (US-095). O caminho das fotos é o da spec 004
(ADR-0028): duas versões, até 2048 px e 800 px, em JPEG, com nome sorteado no `catalog-media`,
e depois `add_photo` com a declaração de autorização. O plano gratuito do Supabase não
transforma imagem no servidor, então as duas versões saem de quem envia.

No beta o Negócios roda só no navegador (ADR-0013, ADR-0031). O research R11 propôs o mesmo
caminho do app da cliente: o `image_picker` reduz a versão grande pelo `maxWidth` e o pacote
`image` faz a de 800 px. Na web não há isolate, então o `image` rodaria na linha principal,
com a tela parada enquanto trabalha. A prova curta da fase 0 (T006) mediu se isso cabe em
2 s num notebook de entrada.

## A prova (T006, 03/12/2026)

Uma tela de prova no `apps/negocios`, numa branch local descartável que não foi para o
remoto, compilada com `flutter build web --release` (Flutter 3.47.9, compilação para
JavaScript, a mesma da publicação). Chromium 158 sem tela, numa máquina da nuvem (Xeon
2,3 GHz, 4 núcleos, sem GPU), com o processador sem desaceleração (1x) e desacelerado 4x pelo
DevTools, para imitar um notebook de entrada. Foto de 4000 × 3000 (12 MP) em JPEG (3,6 MB),
PNG (23 MB) e WebP (3,1 MB). Três rodadas por caso, cada uma numa aba nova. Mediana em
milissegundos.

**Caminho do R11** (`image_picker` com 2048 e qualidade 82, depois o `image` para 800 px na
linha principal):

| Origem | Seletor (1x / 4x) | Versão pequena (1x / 4x) | Grande para JPEG (1x / 4x) | Saída do seletor |
|---|---|---|---|---|
| JPEG | 185 / 766 | 383 / 1.634 | não precisa | JPEG, 479 KB |
| PNG | 341 / 1.647 | 560 / 3.265 | 350 / 1.989 | **PNG, 7,5 MB** |
| WebP | 583 / 1.977 | 851 / 4.115 | 343 / 1.538 | **WebP, 368 KB** |

**Caminho pelo `canvas` do navegador** (o `image_picker` só escolhe o arquivo, sem reduzir; o
app desenha a foto em dois `canvas`, 2048 e 800, e pede `image/jpeg` com qualidade 0,82):

| Origem | Total das duas versões (1x / 4x) | Só a pequena (4x) | Saída |
|---|---|---|---|
| JPEG | 295 / 1.105 | 164 | JPEG, 2048 px 479 KB e 800 px 86 KB |
| PNG | 393 / 1.256 | 151 | JPEG, 2048 px 475 KB e 800 px 86 KB |
| WebP | 656 / 1.841 | 149 | JPEG, 2048 px 471 KB e 800 px 86 KB |

O que a prova mostrou:

1. **O `image_picker_for_web` não converte para JPEG.** Ele reduz pelo `canvas`, mas devolve
   o arquivo no formato de origem (lido no código do pacote e confirmado na medida). PNG
   continua PNG e WebP continua WebP. Um PNG de 12 MP reduzido a 2048 px saiu com 7,5 MB,
   acima do limite de 5 MB do bucket. O ADR-0035 diz que o `image_picker` devolve JPEG: no
   Android pode ser verdade (é a prova da spec 007), na web não é.
2. **Com o `image`, só o JPEG cabe na meta.** A versão pequena de um JPEG levou 1,6 s com 4x,
   perto do limite. PNG e WebP passaram de 3 s, e ainda falta converter a grande para JPEG
   (mais 1,5 a 2 s). Somando o seletor, a dona ficaria de 7 a 8 s com a tela parada.
3. **Pelo `canvas`, as duas versões ficam prontas em menos de 2 s nos três formatos**, já em
   JPEG e abaixo de 500 KB a grande.

## Decisão

**Saída do R11: as duas versões pelo `canvas` do navegador, e o `image` fica fora do
Negócios.** O R11 previa "a pequena também pelo `image_picker_for_web`", mas o pacote não
expõe a redução nem converte o formato, então o Negócios tem um redutor próprio, pequeno e só
para a web:

- **`image_picker` 1.2.4 só para escolher o arquivo**, sem `maxWidth`, `maxHeight` nem
  `imageQuality` (assim ele devolve a origem intacta e não gasta uma redução à toa). Ele abre
  o seletor de arquivos do navegador pelo `image_picker_for_web` 3.1.1.
- **`CatalogPhotoUploader`** (em `features/identity/data/services/`, T075) carrega a origem
  num `HTMLImageElement`, desenha num `canvas` do tamanho de cada versão
  (`imageSmoothingQuality` alto) e pede `toBlob('image/jpeg', 0.82)`. O acesso ao navegador
  é pelo pacote `web` (o mesmo que o `image_picker_for_web` e o Flutter já usam), atrás de uma
  interface: os testes usam um redutor falso, e o código do navegador fica num arquivo só.
- **Antes de reduzir**, a origem acima de 15 MB ou fora de JPEG, PNG e WebP é recusada, como no
  ADR-0028. Se o navegador não conseguir abrir o arquivo (um HEIC no Chrome, por exemplo), a
  tela diz que o formato não é aceito. Nada sobe sem as duas versões.
- **Sem isolate e sem `compute`:** a decodificação e a gravação do JPEG são do navegador. O
  botão mostra o carregamento do DS-01 enquanto prepara e envia.
- O resto não muda: nomes `<salão>/<área>/<uuid>.jpg` e `.sm.jpg` no `catalog-media`,
  `add_photo` com a declaração, limites e recusas da spec 004, e falha em qualquer passo
  apaga o que já subiu (T073).

## Regra das versões

A regra do ADR-0035: versão exata no `pubspec.yaml`, publicada no pub.dev há pelo menos 14
dias no dia em que entra. Conferido em 03/12/2026:

| Pacote | Versão | Publicada em | Dias em 03/12/2026 | Mantenedor |
|---|---|---|---|---|
| `image_picker` | 1.2.4 | 06/10/2026 | 58 | equipe do Flutter (conferido no ADR-0035) |
| `image_picker_for_web` (transitivo) | 3.1.1 | 18/11/2025 | mais de 1 ano | equipe do Flutter |
| `web` | 1.1.2 | 23/10/2026 | 41 | equipe do Dart |

O `image_picker` puxa as implementações das outras plataformas para o lockfile, que é um só
para o workspace. A tabela delas e a ressalva do `image_picker_ios` estão no ADR-0035; quem
soma o pacote (T072) confere as datas de novo no dia e anota no commit.

## Alternativas consideradas

- **O R11 como estava (`image` na linha principal):** passou de 2 s em PNG e WebP com 4x, e
  ainda precisaria converter a grande para JPEG com o mesmo pacote. Rejeitada pela prova.
- **O `image` num Web Worker:** tiraria a espera da tela, mas pede um segundo programa
  compilado à parte, com seu próprio carregamento e teste, para fazer o que o navegador já faz
  mais rápido. Rejeitada.
- **`image_picker` com `maxWidth` 2048 e o `canvas` só para a pequena e para converter:** a
  grande passaria por duas reduções e perderia qualidade, e PNG e WebP ainda precisariam do
  `canvas`. Rejeitada.
- **`<input type="file">` próprio por `dart:js_interop`, sem o `image_picker`:** tiraria um
  pacote, mas o `image_picker` já está aprovado no workspace e trata o cancelamento e o tipo
  do arquivo. Rejeitada.
- **Redimensionar numa Edge Function:** como no ADR-0035, mais um caminho de erro e sem
  biblioteca de imagem estável no Deno. Rejeitada.

## Consequências

- A frente do Negócios soma `image_picker: 1.2.4` e `web: 1.1.2` em
  `apps/negocios/pubspec.yaml` (T072), sem o `image`. O `pubspec.lock` não ganha versão nova
  do `web`.
- O `CatalogPhotoUploader` (T075) faz as duas versões pelo `canvas`. A tela da NGW-15 (T077)
  não muda.
- O JPEG do `canvas` não leva os metadados da origem (EXIF, inclusive o lugar da foto): bom
  para a privacidade. O Chrome aplica a orientação do EXIF ao abrir a imagem, então a foto
  tirada de pé não deita.
- O app da cliente continua com o ADR-0035 (o `image` num isolate, no Android). Se um dia o
  app da cliente rodar a foto na web, vale este ADR para a web.
- Atualizar o `image_picker` ou o `web` segue a regra das versões.

## Limites da prova

- **Não foi um notebook de verdade.** Foi uma máquina da nuvem com o processador desacelerado
  4x pelo DevTools. A desaceleração vale para a linha principal da página. A decodificação e a
  gravação do JPEG pelo navegador podem rodar em outras linhas, menos desaceleradas, então os
  números do `canvas` tendem a ser otimistas. A folga é grande (1,1 a 1,8 s para as duas
  versões, contra 2 s só para a pequena), mas a confirmação vem com as donas do beta (T102),
  no computador delas, enviando uma foto de 12 MP do celular.
- A foto foi gerada por programa, com textura e ruído parecidos com os de uma câmera, sem
  EXIF. Não foram medidos: foto de celular de verdade, orientação pelo EXIF, HEIC, Safari e
  Firefox, uso de memória e o tempo de envio ao Storage.
- O Chromium rodou sem GPU. Num notebook com GPU, o `canvas` costuma ser mais rápido.
