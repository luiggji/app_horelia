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

### 2. GitHub: Environment `staging`

No repositório: Settings → Environments → `staging` (o primeiro push com o CI já cria;
se não aparecer, crie com esse nome). Os valores são usados pelo `main.yml` (ADR-0022).

**Environment secrets** (ficam escondidos):

| Nome | De onde vem |
|---|---|
| `SUPABASE_ACCESS_TOKEN` | supabase.com → avatar → Account preferences → Access Tokens → Generate new token (nome sugerido: `github-actions-horelia`) |
| `SUPABASE_DB_PASSWORD` | a senha do banco definida ao criar o projeto; se não tiver guardado, Project Settings → Database → Reset database password |

**Environment variables** (não são segredo):

| Nome | Valor |
|---|---|
| `SUPABASE_PROJECT_REF` | o `<id>` do endereço do projeto (`https://<id>.supabase.co`) |
| `SUPABASE_URL` | o endereço do projeto |
| `SUPABASE_PUBLISHABLE_KEY` | a chave publicável |
| `SENTRY_DSN`, `POSTHOG_KEY`, `POSTHOG_HOST` | opcionais: os mesmos do `dev.json`, se quiser erros e eventos no APK de teste |

Sem esses valores o CI continua verde: as migrations não são aplicadas e o APK é gerado
com a configuração de exemplo, com um aviso no log.

## Depois (cada um no seu bloco ou spec)

| Chave | Quando | Onde guardar |
|---|---|---|
| Token de upload de símbolos do Sentry | primeiro release (`prod` ofuscado) | segredo do Environment `production` |
| Firebase (`google-services.json`, `GoogleService-Info.plist`), só para push | spec de notificações (ADR-0023) | arquivos por flavor, fora do git; no CI, como segredo do Environment |
| Google Maps API key | spec do Descobrir | `config/<env>.json` e manifesto, com restrição por app no Google Cloud |
| Login com Google e Apple (client IDs e segredos) | spec de login | painel do Supabase → Authentication → Providers |
| Resend API key (código de login por e-mail) | spec de login | painel do Supabase → Authentication → SMTP |
| Stripe (assinatura do salão) | spec de assinatura | Supabase Secrets (Edge Functions) |
| WhatsApp Cloud API | spec de notificações | Supabase Secrets (Edge Functions) |
| Keystore Android de upload e certificados iOS | primeira publicação nas lojas | Environment `production` do GitHub |
