# Chaves e segredos: o que vai onde

Regra geral (`CLAUDE.md`, seção 13): segredo nunca entra no git, no app nem no chat. Cada
chave tem um único lugar. Os valores são digitados direto no painel de cada serviço.

## Agora (Sprint 0)

### 1. Configuração do app na sua máquina

Arquivo `apps/cliente/config/dev.json` (copie de `dev.example.json`; o git ignora o
real). Faça o mesmo com `stg.json`, se for rodar o flavor `stg`.

| Campo | Onde achar no Supabase | É segredo? |
|---|---|---|
| `SUPABASE_URL` | Project Settings → Data API → Project URL (`https://<id>.supabase.co`) | não |
| `SUPABASE_PUBLISHABLE_KEY` | Project Settings → API Keys → Publishable key (`sb_publishable_...`) | não, vai dentro do app |

A **secret key** (`sb_secret_...`) e a antiga `service_role` nunca entram aqui: o app
recusa e para (ADR-0019).

No mesmo arquivo ficam as chaves do Sentry e do PostHog (ADR-0023). Vazias, os serviços
ficam desligados e o app roda normalmente.

| Campo | Onde achar | É segredo? |
|---|---|---|
| `SENTRY_DSN` | sentry.io → Settings → Projects → (projeto) → Client Keys (DSN) | não, vai dentro do app |
| `POSTHOG_KEY` | PostHog → Settings → Project → Project API key (`phc_...`) | não, vai dentro do app |
| `POSTHOG_HOST` | `https://us.i.posthog.com` (nuvem dos EUA) ou `https://eu.i.posthog.com` (Europa), conforme a região escolhida ao criar a conta | não |
| `SENTRY_TEST_EVENT` | `true` só para conferir o Sentry; depois volte para `false` | não |

**Horélia Negócios** (`apps/negocios/config/dev.json`, copiado de `dev.example.json`) usa
os mesmos campos: `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SENTRY_DSN`, `POSTHOG_KEY`,
`POSTHOG_HOST` e `SENTRY_TEST_EVENT`, mais `TERMS_URL`, `PRIVACY_URL` e
`HORELIA_REAL_DATA` (`false` roda com os dados de demonstração; `true` fala com o banco).
Na web, o PostHog fica desligado mesmo com a chave, e o Sentry só funciona depois que o
endereço de envio dele entrar na regra de segurança da página (`apps/negocios/web/_headers`,
ADR-0031).

### 2. GitHub: Environment `staging`

No repositório: Settings → Environments → `staging` (o primeiro push com o CI já cria;
se não aparecer, crie com esse nome). Os valores são usados pelo `main.yml` (ADR-0022).

**Environment secrets** (ficam escondidos):

| Nome | De onde vem |
|---|---|
| `SUPABASE_ACCESS_TOKEN` | supabase.com → avatar → Account preferences → Access Tokens → Generate new token (nome sugerido: `github-actions-horelia`). Se a tela pedir permissões, o token precisa das do banco e de **Edge Functions: Read-write**: sem ela, o CI aplica as migrations, mas a publicação das funções falha com 403 (`edge_functions_write`) |
| `SUPABASE_DB_PASSWORD` | a senha do banco definida ao criar o projeto; se não tiver guardado, Project Settings → Database → Reset database password |

**Environment variables** (não são segredo):

| Nome | Valor |
|---|---|
| `SUPABASE_PROJECT_REF` | o `<id>` do endereço do projeto (`https://<id>.supabase.co`) |
| `SUPABASE_URL` | o endereço do projeto |
| `SUPABASE_PUBLISHABLE_KEY` | a chave publicável |
| `SENTRY_DSN`, `POSTHOG_KEY`, `POSTHOG_HOST` | opcionais: os mesmos do `dev.json`, se quiser erros e eventos no APK de teste |
| `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID` | a partir da spec 006, opcionais: os quatro valores do app `stg` no Firebase (seção "Spec 006", abaixo); vazios, o APK sai sem push |

Sem esses valores o CI continua verde: as migrations não são aplicadas e o APK é gerado
com a configuração de exemplo, com um aviso no log.

## Spec 003: conta e acesso

A ordem de cada passo e o que ele bloqueia estão no plano da spec 003 ("O que o dono
configura fora do código"); os valores do Auth, em `specs/003-conta-e-acesso/contracts/auth-config.md`.

| Chave | Onde | É segredo? |
|---|---|---|
| `GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID` (o do iPhone só na fase Apple) | `config/<flavor>.json` e variáveis do Environment `staging` | não, vão no app |
| `TERMS_URL`, `PRIVACY_URL` | `config/<flavor>.json` e variáveis do Environment `staging` | não |
| segredo do cliente web do Google | só no painel do Supabase (Authentication → Providers → Google), se ele pedir | sim |
| chave de envio do Resend | só no SMTP do Supabase Auth (Authentication → Emails → SMTP Settings) | sim |
| `ANDROID_STG_KEYSTORE_BASE64`, `ANDROID_STG_KEYSTORE_PASSWORD`, `ANDROID_STG_KEY_ALIAS`, `ANDROID_STG_KEY_PASSWORD` | segredos do Environment `staging` | sim |
| `ACCOUNT_CLEANUP_SECRET` | segredos das Edge Functions e, com o mesmo valor, no Vault como `account_cleanup_secret` | sim |
| `account_cleanup_url` | Vault (comando no `supabase/README.md`) | não, mas fica junto |
| `POSTHOG_PERSONAL_API_KEY`, `POSTHOG_PROJECT_ID`, `POSTHOG_API_HOST` | segredos das Edge Functions | a chave sim |
| `APPLE_TEAM_ID`, `APPLE_KEY_ID`, `APPLE_PRIVATE_KEY`, `APPLE_CLIENT_ID`, `APPLE_TOKEN_KEY` (fase Apple) | segredos das Edge Functions | a chave e o `APPLE_TOKEN_KEY` sim |

## Spec 005: agenda e agendamento

A ordem de cada passo está no plano da spec 005 ("O que o dono faz fora do código") e no
`supabase/README.md` ("Agenda e agendamento"). Nada disso é preciso para a agenda
funcionar: sem as chaves dos avisos, só a lista do app recebe; sem as do Cloudflare, o
Negócios roda só na máquina.

### Avisos por e-mail (Edge Function `dispatch-notifications`)

Só depois do domínio confirmado no Resend (o mesmo pedido da spec 003).

| Chave | Onde | É segredo? |
|---|---|---|
| `RESEND_API_KEY` | segredos das Edge Functions (Edge Functions → Secrets). Resend → API Keys → Create API Key, com permissão "Sending access" e restrita ao domínio confirmado. Recomendado: uma chave só para os avisos, separada da do SMTP do Auth, para trocar uma sem derrubar a outra | sim |
| `NOTIFICATIONS_FROM` | segredos das Edge Functions. O remetente, num endereço do domínio confirmado, no formato `Horélia <avisos@seu-dominio>` | não, mas fica junto |
| `NOTIFICATIONS_DISPATCH_SECRET` | segredos das Edge Functions e, com o mesmo valor, no Vault como `notifications_dispatch_secret`. Valor aleatório de pelo menos 32 caracteres (`openssl rand -base64 32`); mais curto, a função recusa toda chamada com `server_misconfigured` | sim |
| `notifications_dispatch_url` | Vault: `https://<id-do-projeto>.supabase.co/functions/v1/dispatch-notifications` (comando no `supabase/README.md`) | não, mas fica junto |
| `NEGOCIOS_WEB_URL` | segredos das Edge Functions. O endereço da agenda do salão na web (o `*.pages.dev` do Cloudflare e, depois, o domínio). Sem ele, os e-mails ao salão saem sem o link "Ver na agenda" | não |

- Sem `RESEND_API_KEY` ou sem `NOTIFICATIONS_FROM`, cada envio termina como `skipped`
  (`not_configured`); sem os dois valores do Vault, o banco nem chama a função. Nos dois
  casos a lista do app funciona e nada falha.
- `SUPABASE_URL` e `SUPABASE_SERVICE_ROLE_KEY`, que a função também lê, o próprio Supabase
  entrega a toda Edge Function: não cadastre.
- Depois das chaves, o e-mail ainda fica desligado até o dono ligar o canal no SQL Editor
  (`supabase/README.md`).

### Horélia Negócios na web (Cloudflare Pages, ADR-0031)

Para o job `negocios-web` do `main.yml` (entrou com a spec 010, T101). Sem a conta e o token,
o job só confere o `_headers` e o `push-sw.js` e avisa; nada falha.

| Nome | Onde | É segredo? |
|---|---|---|
| `CLOUDFLARE_API_TOKEN` | segredo do Environment `staging`. Cloudflare → My Profile → API Tokens → Create Token → Custom token, com a permissão Account → Cloudflare Pages → Edit, só na conta da Horélia | sim |
| `CLOUDFLARE_ACCOUNT_ID` | variável do Environment `staging`. O Account ID aparece no painel da conta (Workers & Pages, na lateral) | não |
| `CLOUDFLARE_PAGES_PROJECT` | variável do Environment `staging`, **opcional**. O nome do projeto do Cloudflare Pages; vazia, o job usa `horelia-negocios` | não |

- **Uma vez, antes da primeira publicação:** no Cloudflare, Workers & Pages → Create →
  Pages → "Direct Upload", com o nome `horelia-negocios` (ou o que estiver em
  `CLOUDFLARE_PAGES_PROJECT`) e a branch de produção `main`. O job publica nesse projeto e
  não cria outro.
- O build usa o `config/stg.json` montado com as variáveis que o Environment `staging` já
  tem (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` e, se quiser, `SENTRY_DSN`, `TERMS_URL`,
  `PRIVACY_URL`) e as da spec 010 abaixo; nenhum segredo vai para a web. Sem
  `SUPABASE_URL` ou `SUPABASE_PUBLISHABLE_KEY`, com o Cloudflare configurado, o job falha (o
  painel não teria para onde apontar).
- Os marcadores de `apps/negocios/web/_headers` (`<projeto>` e o host do Sentry) são
  trocados na publicação pelos mesmos valores (`tools/ci/negocios_headers.sh`): não são
  segredo. Sem o `SENTRY_DSN`, a origem do Sentry sai da CSP.
- Depois de pôr as chaves, a primeira publicação acontece no próximo push que mexer no
  painel, ou rodando o `main.yml` à mão (Actions → main → Run workflow).
- O endereço publicado é o que vai em `NEGOCIOS_WEB_URL`, acima, e o que forma o
  `TURNSTILE_PAGE_URL` da spec 010.

## Spec 010: acesso, primeiros passos e publicação do Negócios

A ordem de cada passo está no `specs/010-negocios-acesso-e-publicacao/quickstart.md` e no
`supabase/README.md` ("Acesso e publicação do Negócios"). Nada disso é preciso para o painel
funcionar como hoje: cada chave vazia desliga só a sua parte.

### Verificação de entrada (Turnstile, ADR-0039)

As chaves do Turnstile **esperam a publicação no Cloudflare**: o widget só roda num domínio
que a chave do site conhece, e a página `turnstile.html` sai com o Negócios.

| Nome | Onde | É segredo? |
|---|---|---|
| `TURNSTILE_SITE_KEY` | `config/<flavor>.json` do Negócios e do app da cliente; variável do Environment `staging`. Cloudflare → Turnstile → Add widget, modo "Managed", com o domínio do Negócios (o `*.pages.dev` e, depois, o domínio próprio) | não |
| `TURNSTILE_PAGE_URL` | `config/<flavor>.json` do app da cliente e o `.env` da ferramenta do admin: `<endereço do Negócios>/turnstile.html` | não |
| Chave secreta do Turnstile | só no painel do Supabase: Authentication → Attack Protection → CAPTCHA, provedor Turnstile | sim |

- Vazia, a chave do site desliga o widget e o pedido do código segue como hoje.
- **Ligar o CAPTCHA no painel do Supabase é o último passo**, depois de o app da cliente com o
  widget chegar a quem testa: ligado antes, quem estiver com o app antigo não consegue entrar
  (ADR-0039).
- Na máquina e no CI, só as chaves de teste públicas do Turnstile (as que sempre passam, da
  página "Testing" da documentação do Turnstile), e só na configuração local, fora do git.

### Avisos no navegador (Web Push, ADR-0040)

| Nome | Onde | É segredo? |
|---|---|---|
| `WEB_PUSH_VAPID_PUBLIC_KEY` | `config/<flavor>.json` do Negócios; variável do Environment `staging` | não |
| `WEB_PUSH_VAPID_PRIVATE_KEY` | segredos das Edge Functions | sim |
| `WEB_PUSH_SUBJECT` | segredos das Edge Functions: um `mailto:` da Horélia | não, mas fica junto |

- O par é gerado pelo dono, sem rede, com `deno run tools/web_push/generate_vapid_keys.ts`
  (entra com a frente das functions da spec 010). A parte privada vai direto para os
  segredos, nunca para o chat nem para arquivo no repositório.
- Sem a pública, "Ligar avisos" fica escondido; sem a privada ou o `WEB_PUSH_SUBJECT`, o canal
  `web_push` termina `skipped`. Depois das chaves, o canal ainda fica desligado até o dono
  ligar no SQL Editor (`supabase/README.md`).

### Termos e caixa da Horélia

| Nome | Onde | É segredo? |
|---|---|---|
| `ESTABLISHMENT_TERMS_URL` | `config/<flavor>.json` do Negócios; variável do Environment `staging`. A página dos termos do estabelecimento, ao lado de `TERMS_URL` e `PRIVACY_URL` | não |
| `HORELIA_CONTACT_WHATSAPP` e `HORELIA_CONTACT_EMAIL` | `config/<flavor>.json` do Negócios; variáveis do Environment `staging`. O "Falar com a Horélia": o WhatsApp com o código do país (só números, ex.: `55` + DDD + número) e o e-mail. Vazios, o link fica escondido | não |
| `HORELIA_OPS_EMAIL` | segredos das Edge Functions: a caixa da Horélia que recebe os avisos da audiência `platform` (salão enviado para análise, fim do teste) | não, mas fica junto |
| `NEGOCIOS_ALLOWED_ORIGINS` | segredos das Edge Functions: as origens exatas do Negócios que podem chamar a `second-step` pelo navegador, separadas por vírgula, só `https://` (ex.: o endereço `*.pages.dev` do projeto e, depois, o domínio). Vazia, o segundo passo no navegador não funciona na nuvem | não, mas fica junto |

- Sem `ESTABLISHMENT_TERMS_URL`, o link fica escondido; sem versão publicada dos termos, nada
  é pedido à dona.
- Sem `HORELIA_OPS_EMAIL`, os avisos à Horélia terminam `skipped`.

### Variável da spec 009 que o job também lê

`SALON_SETTINGS_ENABLED` (variável do Environment `staging`, `true` ou vazia): o menu de
configurações do salão no Negócios publicado. Nasce desligada.

## Spec 006: push no Android e preferências

A ordem de cada passo está no `specs/006-push-e-preferencias/quickstart.md`, seção 7 (o
passo a passo do dono), e no `supabase/README.md` ("Push no Android"). Nada disso é preciso
para o app funcionar: sem os valores do Firebase, o build roda sem push; sem a chave de
envio, cada envio por push termina `skipped` com `not_configured`; sem o DSN, as funções não
mandam nada ao Sentry (ADR-0033, ADR-0034).

### Firebase no app (ADR-0033)

Um projeto do Firebase agora, com dois apps Android: `br.com.horelia.cliente.dev` e
`br.com.horelia.cliente.stg`. A produção ganha um projeto próprio depois, junto com o
projeto de produção do Supabase.

| Chave | Onde | É segredo? |
|---|---|---|
| `FIREBASE_API_KEY` | `config/<flavor>.json` e variável do Environment `staging`. No `google-services.json` do app: `client.api_key.current_key` | não, vai dentro do app |
| `FIREBASE_APP_ID` | idem. `client.client_info.mobilesdk_app_id` | não |
| `FIREBASE_PROJECT_ID` | idem. `project_info.project_id` | não |
| `FIREBASE_MESSAGING_SENDER_ID` | idem. `project_info.project_number` | não |

- O `google-services.json` de cada app só serve de fonte dos quatro valores: fica fora do
  git (o `.gitignore` já ignora), guardado no gerenciador de senhas do dono. O plugin
  `google-services` do Gradle não entra no build.
- Valor vazio desliga o push: o app esconde a oferta e a chave das notificações. No CI, as
  quatro variáveis do Environment `staging` entram no `config/stg.json`; sem elas, o APK sai
  sem push e o CI continua verde.
- **Só se a prova da fase 0 (T003) escolher a saída** (o plugin do Gradle aplicado quando o
  arquivo existe): o conteúdo do `google-services.json` do `stg` vira o segredo
  `FIREBASE_STG_GOOGLE_SERVICES_JSON` do Environment `staging`, e o CI monta o arquivo a
  partir dele (T069). Sem o segredo, o build segue sem push. Enquanto o ADR-0033 não
  registrar a saída, este segredo não existe.

### Envio e erros nas Edge Functions

| Chave | Onde | É segredo? |
|---|---|---|
| `FCM_SERVICE_ACCOUNT` | segredos das Edge Functions (Edge Functions → Secrets). No Firebase: Configurações do projeto → Contas de serviço → Gerar nova chave privada; cole o conteúdo inteiro do arquivo e apague o arquivo baixado | sim |
| `SENTRY_DSN` | segredos das Edge Functions. O DSN do projeto "horelia-functions" (sentry.io → Settings → Projects → horelia-functions → Client Keys), separado do DSN do app | não, mas fica junto |
| `SENTRY_ENVIRONMENT` | segredos das Edge Functions. `staging` até haver produção | não |

- A chave de envio dá acesso de envio ao projeto inteiro do Firebase: nunca no app, no
  Environment do GitHub nem no chat.
- Para rodar a `dispatch-notifications` na máquina, os mesmos nomes vão no
  `supabase/functions/.env.local`, fora do git (`supabase/README.md`).
- Para as funções chegarem à nuvem, o `SUPABASE_ACCESS_TOKEN` do Environment `staging`
  precisa da permissão **Edge Functions: Read-write** (seção 2, acima). Sem ela, o CI aplica
  as migrations, mas a publicação das funções falha, e nenhum push sai da nuvem.
- Depois das chaves, o push ainda fica desligado até o dono ligar o canal no SQL Editor
  (`supabase/README.md`).

## Spec 007: favoritos e avaliações

**Nenhuma chave nova.** As fotos das avaliações usam o Storage do projeto que já existe, e a
limpeza dos arquivos roda na `account-cleanup` com os segredos da spec 003 (ADR-0035,
`supabase/README.md`, "Favoritos e avaliações").

A partir da spec 007, o app da cliente ganha uma chave de configuração, que **não é
segredo**:

| Campo | Onde | É segredo? |
|---|---|---|
| `STORE_REVIEW_ENABLED` | `apps/cliente/config/<flavor>.json` (`true` ou `false`). No CI, o `main.yml` escreve `true` no `config/stg.json` | não |

- Ligada, o app pode pedir o quadro de avaliação da loja depois de uma avaliação com nota 4
  ou 5, só no Android e no máximo uma vez a cada 3 meses por conta (quem decide é o banco).
  Desligada ou ausente, o app nunca chama o quadro.
- Fica **ligada só no `stg`** até o app estar publicado: é o build que vai para o teste
  interno do Google Play, o único lugar onde o quadro aparece. No `dev` fica `false` (o app
  instalado por fora não mostra o quadro). No `prod`, liga quando o app estiver na loja.
- O Horélia Negócios não usa esta chave.

A partir da spec 007, a Edge Function `dispatch-notifications` ganha uma variável
**opcional**, que **não é segredo**, só configuração:

| Chave | Onde | É segredo? |
|---|---|---|
| `CLIENTE_APP_URL` | segredos das Edge Functions do projeto da nuvem (staging; Edge Functions → Secrets). Um endereço `https://` do app da cliente | não |

- Com ela, o e-mail do convite "Como foi?" leva o botão "Avaliar", que abre a avaliação do
  atendimento nesse endereço.
- Sem ela, o e-mail sai sem link e diz para a cliente tocar em "Avaliar" em Agendamentos,
  Anteriores (sem domínio, nenhum link para o app, research R17 da spec 005). Nada falha.

## Depois (cada um no seu bloco ou spec)

| Chave | Quando | Onde guardar |
|---|---|---|
| Token de upload de símbolos do Sentry | primeiro release (`prod` ofuscado) | segredo do Environment `production` |
| Firebase do iPhone (`GoogleService-Info.plist`) e chave do APNs | spec do push no iPhone (o Android entrou na spec 006, ADR-0033) | a definir com o ADR dessa spec |
| Projeto do Firebase de produção | junto com o projeto de produção do Supabase (ADR-0021) | os mesmos nomes da spec 006, no Environment `production` e nos segredos das functions de produção |
| Google Maps: três chaves, uma por plataforma (`GOOGLE_MAPS_ANDROID_KEY`, `GOOGLE_MAPS_IOS_KEY`, `GOOGLE_MAPS_WEB_KEY`; ADR-0028) | mapa de verdade do Descobrir (spec 004, US-030); o mapa ainda não está no app e espera as chaves | `config/<env>.json` de cada build, nunca no git. Cada chave restrita no Google Cloud: a do Android pelo pacote e pela impressão da chave de assinatura de cada flavor, a do iPhone pelo bundle, a da web pelo endereço. O Android lê dos `dart-defines` no Gradle, o iPhone de um `xcconfig` gerado na compilação, e a web põe o script do Maps antes de subir o app. Sem a chave da plataforma, a troca Lista e Mapa some com o catálogo real |
| Stripe (assinatura do salão) | spec de assinatura | Supabase Secrets (Edge Functions) |
| WhatsApp Cloud API | spec de notificações | Supabase Secrets (Edge Functions) |
| Keystore Android de upload e certificados iOS | primeira publicação nas lojas | Environment `production` do GitHub |
