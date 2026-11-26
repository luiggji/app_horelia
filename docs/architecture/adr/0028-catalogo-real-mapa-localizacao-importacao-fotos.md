# ADR-0028: Catálogo real: mapa, localização da cliente, importação e fotos

- Status: aceito
- Data: 24/11/2026
- Origem: plano da spec 004 (catálogo, equipe e identidade do salão), decisões R6, R11,
  R13 e R16 e pergunta P5, aprovados pelo dono em 24/11/2026 com a recomendação de cada
  pergunta

## Contexto

A spec 004 liga o catálogo real no app da cliente e faz os primeiros salões entrarem por
planilha (Q1), enquanto o app Negócios ainda não tem a configuração do salão. Isso pede o
mapa real do Descobrir (Q11, US-030), a posição da cliente para a distância e a cidade do
título (FR-045, Q10a), uma ferramenta de importação que o dono roda na máquina dele e as
regras das fotos (Q8): onde ficam, em que tamanhos, com que limites, como saem do ar e
com que autorização.

O número 0028 é o reservado para esta spec (os 0029 a 0031 são do plano da spec 005), e as
quatro decisões nascem juntas: por isso um ADR só, com quatro partes.

A constitution (princípio VII) põe "fotos de rosto" em tabelas restritas com registro de
acesso. O portfólio e a foto da profissional, que mostram pessoas, são públicos por
decisão do dono (Q8a). A parte 4 registra essa leitura, que a constitution 0.1.4 passou a
citar.

## Decisão

### Parte 1: mapa do Descobrir

- `google_maps_flutter`, o pacote oficial do time do Flutter, com o suporte web dele,
  numa versão fixada.
- Uma chave por plataforma no `config/<env>.json` (`GOOGLE_MAPS_ANDROID_KEY`,
  `GOOGLE_MAPS_IOS_KEY`, `GOOGLE_MAPS_WEB_KEY`), cada uma restrita no Google Cloud
  (Android pelo pacote e pela impressão da chave de assinatura de cada flavor; iPhone pelo
  bundle; web pelo endereço). Nenhuma no git: o Android lê dos `dart-defines` no Gradle, o
  iPhone por um `xcconfig` gerado na compilação, e a web injeta o script do Maps antes de
  subir o app.
- Estilo do mapa e pinos no `horelia_ui`, a partir dos tokens.
- Sem a chave da plataforma, a troca Lista e Mapa some com o catálogo real.

### Parte 2: localização da cliente

- `geolocator`, numa versão fixada, para a permissão e a posição atual, sem acompanhar em
  segundo plano. Android pede a aproximada e a precisa e aceita a aproximada; iPhone,
  "durante o uso". Tempo máximo de 5 s.
- A posição é arredondada a três casas (cerca de 110 m) antes de qualquer uso, vai às
  funções do banco por `POST`, que arredondam de novo, e nunca é guardada no aparelho nem
  no servidor nem vai para logs, Sentry ou PostHog (FR-046, SC-011).
- Os textos da permissão do sistema ficam nos arquivos de plataforma, em português.
- Sem localização (negada, desligada ou demorada), tudo funciona a partir do centro da
  cidade padrão da tabela `cities`.

### Parte 3: ferramenta de importação

- Um pacote Dart do workspace, `tools/catalog_import`, que nunca vai para uma loja, com
  `supabase` (Dart), `image`, `excel` e `args`, em versões fixadas. Atualização de
  24/11/2026 (frente 36, na construção da ferramenta): no lugar do `excel` entra o
  `excel_community` 2.6.2, o fork mantido do mesmo pacote (licença MIT, editor verificado
  no pub.dev). O `excel` 4.0.6, a última versão, prende o `archive` 3, e o `image` 4 do
  workspace pede o `archive` 4: os dois não resolvem juntos. O fork também escreve as
  listas de escolha da planilha (validação de dados), que o `excel` não escreve.
- Entra com a conta de admin do dono pelo código de 6 dígitos por e-mail (ADR-0011) e a
  chave publicável; não aceita chave secreta nem token por parâmetro. Como o código chega
  só ao e-mail do dono, nenhuma sessão do Claude importa na nuvem.
- Lê a planilha da dona, prepara e envia as fotos ao Storage e chama uma função do banco
  só do admin (`admin_import_catalog`), que aplica as mesmas regras das funções da dona e
  grava tudo ou nada, devolvendo todos os erros com aba e linha. Cria também os convites da
  equipe que tem e-mail na planilha e liga o registro da própria dona (P8).
- A ferramenta e as funções de importação saem (ou ficam só para o suporte) quando o app
  Negócios tiver a configuração do salão (Fase 4).

### Parte 4: fotos do catálogo, moderação e autorização

- Bucket público `catalog-media` para as versões publicadas, com nomes aleatórios
  (`<salão>/<área>/<uuid>.jpg` e `.sm.jpg`) e sem listagem para o público; bucket privado
  `catalog-held` para o que o admin tirou do ar. Só JPEG, PNG e WebP, até 15 MB, cache de
  1 hora. Nenhum arquivo é sobrescrito (sem política de `update`).
- Duas versões de cada foto: até 2.048 px (JPEG 82) e até 800 px (JPEG 80), preparadas por
  quem envia.
- Limites iguais em todos os planos: 12 na galeria, 30 por portfólio, uma por serviço, uma
  por profissional, um logo e uma capa.
- Moderação marcada no banco (`taken_down_at`, motivo e histórico): a foto ou o serviço
  some das leituras na hora, e a ferramenta do admin move o arquivo para `catalog-held`
  (devolver é o inverso). A conferência (`reconcile`) corrige o que ficar no lugar errado.
- Declaração de autorização sempre na foto da profissional e na do portfólio, sem
  perguntar se aparece alguém (decisão do dono em 26/11/2026: em toda foto publicada,
  da galeria, da capa, do logo e do serviço também), guardada à parte (`photo_authorizations`) com quem declarou,
  quem gravou e a versão do texto. Nunca pública.
- **Foto com pessoa, publicada com a autorização declarada, é pública por finalidade.**
  Foto de rosto sem essa autorização (antes e depois da ficha, documento) segue a regra
  restrita da constitution (VII): tabela restrita, bucket privado, leitura registrada, e
  não entra neste ADR. É a frase que a constitution 0.1.4 acrescentou ao princípio VII.
- O termo que a cliente assina para o salão não é guardado pela Horélia no MVP: o salão
  guarda o dele, a Horélia guarda a declaração.

## Alternativas

- **Mapa**: `flutter_map` com OpenStreetMap (sem chave, mas os blocos gratuitos do OSM não
  servem para app em produção, e o `CLAUDE.md` pede o Google Maps); Mapbox (outra conta e
  outro faturamento).
- **Localização**: `location`; `permission_handler` com a leitura à parte (dois pacotes
  para o mesmo); mandar a posição em `GET` (iria no endereço, que entra nos logs da API).
- **Importação**: script Node (o `package.json` da raiz é só dos hooks, ADR-0014); CSV por
  aba (dez arquivos para baixar e mandar); SQL Editor como `postgres` (sem o envio das
  fotos e sem saber quem importou); chave secreta numa variável de ambiente (pularia a RLS
  e o histórico de quem importou).
- **Fotos**: bucket privado com endereço assinado em cada leitura (uma chamada a mais por
  tela, sem cache, e um helper que o `anon` precisaria executar); Edge Function de
  moderação com a chave secreta (deploy de functions e um segredo para um passo raro no
  beta; fica como evolução quando o Negócios moderar pela tela); transformação de imagem
  do Supabase (só nos planos pagos); limites por plano (contradiz o `planos.md` e a Q8d);
  toda foto de rosto restrita (esvazia o portfólio e a equipe do perfil).

## Consequências

- Uma conta de faturamento no Google Cloud, com alerta de orçamento (o crédito mensal
  gratuito deve cobrir o beta; conferir no painel). O build web precisa da chave web. Um
  golden dos pinos. O mapa ilustrado sai junto com a demonstração.
- Textos de permissão de localização revisados para as lojas.
- A ferramenta entra no `melos analyze` e nos testes do CI; só o dono roda contra a nuvem.
- A seção 11 da arquitetura muda (limites iguais, dois buckets do catálogo; o
  `private-media` continua para as specs de ficha). Volume: cerca de 45 MB por salão
  típico com as duas versões; 25 salões ficam perto de 1 GB, o limite do plano gratuito.
- O texto da declaração de autorização e a leitura da parte 4 são validados com o
  advogado antes do primeiro salão real (não bloqueia os salões de teste).
