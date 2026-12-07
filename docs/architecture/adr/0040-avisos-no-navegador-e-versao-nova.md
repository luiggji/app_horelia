# ADR-0040: Avisos no navegador e versão nova do painel

- Status: aceito
- Data: 07/12/2026
- Origem: plano da spec 010 (Horélia Negócios: acesso, primeiros passos e publicação),
  aprovado pelo dono em 03/12/2026; research R9, R10 e R11; prova curta T006, item (e)
- Completa: ADR-0033 (push só no Android, pelo Firebase) e ADR-0031 (publicação no
  Cloudflare Pages)
- Nenhum pacote novo: o Web Push é do navegador (Push API e chave VAPID), o envio usa a
  WebCrypto do Deno, e o service worker é JavaScript simples no site

## Contexto

A dona, a gerência e a profissional precisam saber de um novo agendamento e de um
cancelamento feitos pela cliente com o painel fechado (US-107, FR-042 a FR-046). O Negócios
roda no navegador durante o beta (ADR-0013). A spec 010 também pede que uma versão nova chegue
aos salões sem perder o que estava sendo digitado (FR-040) e um aviso de sem internet em vez
de uma agenda velha (FR-041).

O push do app da cliente é pelo Firebase (ADR-0033), mas o Firebase na web pede o SDK dele no
service worker (de `gstatic.com`, fora da CSP) e a conta da spec 006, que ainda espera o dono.

## Decisão

**Web Push padrão, com a chave VAPID**, sem o Firebase. O mesmo caminho serve ao Chrome e ao
Edge (pelos serviços deles) e ao iPhone com o painel na tela de início (iOS 16.4 ou mais novo,
pelo serviço da Apple).

- **Envio:** a `dispatch-notifications` cifra a mensagem (RFC 8291, `aes128gcm`) e assina o
  JWT ES256 da VAPID com a WebCrypto do Deno, num `_shared/web_push.ts` provado com os vetores
  da RFC. Canal `web_push`, nascido desligado; liga o dono depois da chave e da primeira prova
  num celular.
- **Mensagem:** só `v`, `kind`, `establishment_id`, `appointment_id`, `starts_at`,
  `time_zone` e `service_name` (`contracts/web-e-avisos.md`). Nada da cliente (FR-044).
- **Chaves:** o dono gera o par com `deno run tools/web_push/generate_vapid_keys.ts`, sem
  rede; a parte privada vai direto para os segredos das functions
  (`WEB_PUSH_VAPID_PRIVATE_KEY`, `WEB_PUSH_SUBJECT`), a pública para o `config`
  (`WEB_PUSH_VAPID_PUBLIC_KEY`, vazia esconde "Ligar avisos").

**O service worker é próprio: `web/push-sw.js`, na raiz do site.**

- `push`: monta "Novo horário" ou "Horário cancelado pela cliente" com o dia e a hora no fuso
  do salão (`Intl.DateTimeFormat('pt-BR', {timeZone})`, "quinta 10/12, 14:30"), o serviço no
  novo agendamento, e `tag = appointment_id` (o cancelamento toma o lugar do aviso do mesmo
  horário). Mensagem fora do formato não mostra nada.
- **Página aberta:** o service worker não enxerga a rota (abaixo), então pergunta a cada
  janela visível do painel, por um `MessageChannel`, se ela mostra aquele salão:
  `{type: 'horelia.isShowingSalon', establishmentId}`, resposta `{showing: true}`. Com o
  "sim", não mostra (a agenda já atualiza ao vivo); sem resposta em 500 ms, mostra. O painel
  passa a responder com a tela de avisos (T087); até lá, todo aviso aparece. No iPhone, que
  exige uma notificação para cada mensagem, mostra sempre.
- `notificationclick`: foca a janela aberta do painel e leva ao detalhe
  (`/#/e/<salão>/appointments/<horário>`), ou abre uma janela nova.
- `fetch`: só navegações. Com internet, a rede; sem, `offline.html` ("Você está sem internet",
  "Tentar de novo", sem script). É a única coisa guardada (FR-041).
- Os dois textos ficam no próprio `push-sw.js` (o service worker não roda Dart); um teste vai
  conferir que são iguais às chaves do ARB do Negócios quando elas existirem (T064).

**O painel registra o `push-sw.js` no próprio `web/flutter_bootstrap.js`**, e não registra
mais o `flutter_service_worker.js` do Flutter (abaixo). O registro vale também sem os avisos
ligados, porque é ele que serve a página sem internet; a inscrição no push só acontece depois
do "Ligar" (FR-042).

**Versão nova:** o build leva `NEGOCIOS_BUILD` (o número da execução do CI); o `_headers` põe
`Cache-Control: no-cache` em `/`, `/index.html`, `/version.json`, `/flutter_bootstrap.js`,
`/main.dart.js`, `/push-sw.js`, `/offline.html`, `/turnstile.html` e `/turnstile.js`. O
painel confere o `version.json` a cada 5 minutos e ao voltar para a aba e mostra
"Nova versão do Horélia Negócios · Atualizar", sem recarregar sozinho com algo em andamento.
Versão que não funciona mais com o servidor: `client_outdated` pela porta do salão, com o
rascunho guardado no `sessionStorage` antes de recarregar (ADR-0038).

**Instalar na tela inicial:** o `manifest.json` ganha `id: "/"`,
`start_url: "/#/establishments"` e `scope: "/"`.

## Resultado da prova curta (T006, 07/12/2026)

Chromium do Playwright (o build completo, em modo sem tela; o modo "headless shell" não
mostra notificações), um app Flutter web de rascunho e o build de verdade do Negócios, servidos
num servidor local.

**O conflito com o service worker do Flutter: provado.** O `flutter_bootstrap.js` padrão do
Flutter 3.47.9 ainda registra o `flutter_service_worker.js` no escopo `/`, e esse arquivo, ao
ativar, cancela o próprio registro e recarrega as janelas. Com o bootstrap padrão: o
`push-sw.js` registrado pelo app ficou ativo; ao recarregar a página, o bootstrap trocou o
script do registro pelo do Flutter, que se cancelou, e **não sobrou registro nenhum** (com ele
iria a inscrição do push). Com o `web/flutter_bootstrap.js` próprio (sem o service worker do
Flutter e registrando o `push-sw.js`): o `push-sw.js` ficou ativo e no controle da página
depois de duas recargas. O mesmo no build do Negócios, servido com o `_headers` preenchido:
registro do `push-sw.js`, nenhuma recusa da CSP no console, e `"useLocalCanvasKit":true`
continua no `flutter_bootstrap.js`.

**Notificações: provado com a entrega simulada.** A mensagem foi entregue ao service worker
pela ferramenta de desenvolvedor do Chromium (`ServiceWorker.deliverPushMessage`), no lugar
do serviço de push:

- novo agendamento com a página em outra tela: "Novo horário" · "quinta 10/12, 14:30 ·
  Escova", `tag` igual ao id do horário, e o caminho do detalhe nos dados;
- cancelamento do mesmo horário: o aviso anterior foi trocado por "Horário cancelado pela
  cliente" · "quinta 10/12, 14:30" (uma notificação só);
- campos a mais na mensagem (nome e telefone): ignorados; mensagem de outro formato: nada;
- janela visível respondendo "mostro este salão": nenhuma notificação; janela de outro salão,
  ou janela que não responde: notificação.
- **Achado:** `Client.url` no service worker guarda o endereço com que a janela abriu e não
  acompanha a troca do `#` (conferido no Chromium); por isso a pergunta pelo
  `MessageChannel` em vez de ler a rota.
- O toque na notificação não tem como ser acionado no Chromium sem tela; está coberto pelo
  teste em Node com o service worker num ambiente falso (`tools/quality/push_sw_test.mjs`).

**Sem internet: provado.** Com a rede cortada no Chromium, abrir o painel, um endereço com
`#` ou outro caminho devolveu `offline.html`; de volta à rede, "Tentar de novo" abriu o painel.
O único item guardado foi `offline.html`. **Achado:** sem `no-cache` na raiz, o Chromium
serviu o `index.html` velho do cache do navegador em vez da página sem internet; por isso `/`
entrou no `_headers` ao lado de `/index.html`. Com `no-cache` (servidor de teste que manda o
cabeçalho), os três casos deram `offline.html`.

**Não provado:**

- **A inscrição de verdade** (`pushManager.subscribe`): o Chromium sem tela recusou com
  `AbortError: Registration failed - permission denied`, mesmo com a permissão de notificação
  dada, e o serviço de push do Chrome (Firebase do Google) não é alcançável desta sessão.
  Nada aqui prova o caminho servidor de push → navegador.
- O envio cifrado pela function (é da frente B, com os vetores da RFC).
- iPhone com o painel na tela de início, Edge, e Android com a página fechada: ficam para o
  roteiro do celular do dono e o cenário E75.

## Alternativas

- **Firebase Cloud Messaging na web:** SDK de fora no service worker, conta pendente.
- **Biblioteca de Web Push no Deno:** dependência para o que a WebCrypto já faz.
- **Registrar o `push-sw.js` noutro escopo** (`/push/`), convivendo com o do Flutter: o push
  funcionaria, mas a página sem internet precisa controlar a navegação da raiz.
- **Manter o service worker do Flutter:** ele não guarda mais o app (só se cancela) e, no
  mesmo escopo, derruba o `push-sw.js`.
- **Aviso sem conteúdo, com o service worker buscando os dados:** o service worker não tem a
  sessão, que fica na página.

## Consequências

- Uma chave a mais (o par VAPID) e um canal a mais na fila, desligado até a prova.
- O `web/flutter_bootstrap.js` do Negócios passa a ser nosso: a cada Flutter novo, conferir se
  os marcadores `{{flutter_js}}` e `{{flutter_build_config}}` continuam os mesmos (o job
  `negocios-web` falha se o build perder o `"useLocalCanvasKit":true` ou o registro do
  `push-sw.js`).
- O painel precisa responder à pergunta `horelia.isShowingSalon` para não duplicar o aviso
  com a agenda aberta (T087).
- Não abrir o painel com `target=_blank` a partir de uma janela do computador do salão
  (ADR-0038).
