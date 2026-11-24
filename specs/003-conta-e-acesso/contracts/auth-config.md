# Contrato: configuração do Supabase Auth, do Resend e dos provedores

O que precisa estar ligado e com qual valor. A **pilha local** lê o `supabase/config.toml`
(muda na implementação, com commit). O **projeto da nuvem** é ajustado pelo dono no painel,
seguindo a lista do [plan.md](../plan.md#o-que-o-dono-configura-fora-do-código), porque o
CI aplica migrations e functions, não a configuração do Auth. Nenhuma chave aparece aqui:
só o nome de cada uma e onde ela fica.

## Auth: e-mail e código

| Ajuste | Painel (Authentication) | `config.toml` local | Valor |
|---|---|---|---|
| Provedor de e-mail | Sign In / Providers → Email | `[auth.email] enabled` | ligado |
| Confirmar e-mail | Email → Confirm email | `enable_confirmations` | ligado (já está; FR-005) |
| Tamanho do código | Email → Email OTP Length | `otp_length` | 6 |
| Validade do código | Email → Email OTP Expiration | `otp_expiry` | 600 |
| Intervalo mínimo por e-mail | Email → Minimum interval between emails | `max_frequency` | `60s` (a contagem do app usa a mesma constante) |
| Troca de e-mail com confirmação dupla | Email → Secure email change | `double_confirm_changes` | ligado (sem uso no app; a exclusão pressupõe, veja abaixo) |
| Novas contas | Sign In → Allow new users to sign up | `[auth] enable_signup` | ligado |
| Conta anônima | Sign In → Allow anonymous sign-ins | `enable_anonymous_sign_ins` | desligado |
| Ligação manual de contas | Sign In → Allow manual linking | `enable_manual_linking` | desligado |
| Telefone (SMS) | Providers → Phone | `[auth.sms] enabled` | desligado (a exclusão pressupõe, veja abaixo) |
| Validade do token de acesso | Sessions (JWT expiry) | `jwt_expiry` | 3600 |
| Rotação do token de renovação | Sessions | `enable_refresh_token_rotation` e `refresh_token_reuse_interval` | ligada, 10 s |

### Dois ajustes que a exclusão pressupõe (revisão de segurança, 24/11/2026)

A função do banco que libera a exclusão (`private.has_recent_email_code`, chamada por
`delete_my_account`) aceita um token cujo `amr` tenha os métodos `otp`, `magiclink` ou
`email/signup` de até 10 minutos. Por isso:

- **Telefone (SMS) fica desligado.** O código por SMS também grava `otp` no token: com o
  telefone ligado, um código recebido por SMS (num número que não é conferido, ADR-0011)
  passaria a liberar a exclusão. Ligar o telefone um dia exige mudar antes essa função para
  conferir o canal.
- **"Secure email change" fica ligado.** Com ele, trocar o e-mail da conta exige confirmar
  nos dois endereços; sem ele, quem tem a sessão aberta poderia trocar o e-mail para um
  endereço dele e receber ali o código da exclusão.

Os dois valores estão na tabela acima; o dono confere os dois no painel antes do beta.

## Auth: limites

| Ajuste | Painel (Authentication → Rate Limits) | `config.toml` local (`[auth.rate_limit]`) | Valor |
|---|---|---|---|
| E-mails por hora (projeto inteiro) | Rate limit for sending emails | `email_sent` | 20 |
| Conferências de código por IP | Rate limit for token verifications | `token_verifications` | 30 a cada 5 min |
| Entradas e cadastros por IP | Rate limit for sign-ups and sign-ins | `sign_in_sign_ups` | 30 a cada 5 min |
| Renovações de sessão por IP | Rate limit for token refreshes | `token_refresh` | 150 a cada 5 min |

A conta do SC-008 e o gatilho do CAPTCHA estão no research (R10).

## Modelos de e-mail

| Modelo do Auth | Quando | Assunto | Conteúdo |
|---|---|---|---|
| Confirm signup | primeiro código de um e-mail sem conta | "Seu código de acesso à Horélia" | `supabase/templates/access-code.html` |
| Magic Link | código para conta que já existe, também a reautenticação da exclusão | igual | igual |

- No `config.toml`: `[auth.email.template.confirmation]` e `[auth.email.template.magic_link]`,
  com `subject` e `content_path`.
- No painel: Authentication → Email Templates. O dono cola o mesmo HTML nos dois.
- O modelo usa só `{{ .Token }}`: sem `{{ .ConfirmationURL }}`, sem link e sem imagem de
  fora (R12).
- Os outros modelos (Invite, Change Email, Reset Password, Reauthentication) não são usados
  pelo app e ficam como estão.

## SMTP (Resend)

| Ajuste | Painel (Authentication → Emails → SMTP Settings) | Antes do domínio | Depois do domínio |
|---|---|---|---|
| Ligado | Enable custom SMTP | sim | sim |
| Servidor e porta | Host, Port | `smtp.resend.com`, 465 | igual |
| Usuário | Username | `resend` | igual |
| Senha | Password | chave de envio do Resend (só no painel) | chave de envio **restrita ao domínio** |
| Remetente | Sender email | o endereço de teste do Resend | um endereço de envio do domínio |
| Nome | Sender name | Horélia | Horélia |

- **Antes do domínio**, o Resend só entrega para o e-mail do dono da conta Resend. Dá para o
  dono testar o código, o cadastro e a exclusão com o e-mail dele. Para uma segunda conta
  de teste, entra com Google.
- Outra pessoa que pedir o código recebe erro do envio. A tela diz que não enviou e sugere o
  Google (FR-014), como num limite.
- **Depois do domínio**:
  - SPF, DKIM e DMARC no DNS, com os registros que o Resend mostra;
  - remetente do domínio;
  - a "Site URL" do Auth (URL Configuration) passa a ser o endereço do domínio;
  - teste de entrega do SC-002 (quickstart).
- **Local**: não há SMTP de verdade. O Auth entrega no Mailpit (`[local_smtp]`, porta 54324),
  e os testes leem o código ali.

## Endereços (URL Configuration)

- **Site URL**: o do domínio, quando existir. Até lá, fica como está: nenhum modelo usa
  link.
- **Redirect URLs**: nenhuma. Esta spec não tem link de entrada nem volta ao app
  (research R23).

## Google

| Onde | O quê |
|---|---|
| Google Cloud → Google Auth Platform → Branding | nome "Horélia", e-mail de suporte; depois do domínio: domínio autorizado e endereços da Política e dos Termos |
| Google Auth Platform → Audience | uso externo. Em **teste** (até 100 contas de teste cadastradas) durante os testes do dono; **publicado** antes do beta com pessoas de fora. Com só nome, e-mail e foto, não há revisão do Google além da marca |
| Clients → Web application | o identificador dele é o `GOOGLE_WEB_CLIENT_ID` do app e o Client ID do Supabase. O segredo só serve para login pelo navegador, que não é usado; se o painel do Supabase pedir, fica só lá |
| Clients → Android | um por flavor e por chave de assinatura: `br.com.horelia.cliente.dev` com o SHA-1 da chave de debug da máquina do dono; `br.com.horelia.cliente.stg` com o SHA-1 da chave fixa do `stg`; `br.com.horelia.cliente` com o SHA-1 da chave de upload e, quando houver Google Play, o da assinatura do Play |
| Clients → iOS (fase Apple) | um por bundle ID; o identificador vai para `GOOGLE_IOS_CLIENT_ID` e o invertido para o `Info.plist` |
| Supabase → Providers → Google | ligado; Client IDs: o web e, na fase Apple, o(s) do iPhone, separados por vírgula; Skip nonce check: desligado |
| `config.toml` local | `[auth.external.google]` desligado: o E2E não usa Google |

## Apple (fase Apple)

| Onde | O quê |
|---|---|
| Apple Developer → Identifiers | "Sign in with Apple" ligado em cada bundle ID do app (por flavor) |
| Apple Developer → Keys | uma chave com "Sign in with Apple". O arquivo `.p8`, o Key ID e o Team ID vão para os segredos das Edge Functions (`APPLE_PRIVATE_KEY`, `APPLE_KEY_ID`, `APPLE_TEAM_ID`) |
| Apple Developer → Services → Sign in with Apple for Email Communication | registrar o domínio e o endereço de envio do Resend, com SPF e DKIM. Sem isso, o e-mail escondido da Apple não recebe o código |
| Supabase → Providers → Apple | ligado; Client IDs: os bundle IDs. O segredo do login pelo navegador não é usado |
| `config.toml` local | `[auth.external.apple]` desligado |

## Vault e segredos do servidor

| Nome | Onde | Para quê | Quando |
|---|---|---|---|
| `account_cleanup_url` | Vault (SQL Editor: `vault.create_secret`) | endereço da function `account-cleanup` do projeto | depois da primeira publicação da function |
| `account_cleanup_secret` | Vault | segredo que o `pg_cron` manda no cabeçalho | idem |
| `ACCOUNT_CLEANUP_SECRET` | segredos das Edge Functions | o mesmo valor do Vault | idem |
| `POSTHOG_PERSONAL_API_KEY`, `POSTHOG_PROJECT_ID`, `POSTHOG_API_HOST` | segredos das Edge Functions | apagar a pessoa no PostHog | quando o PostHog estiver ligado |
| `APPLE_*` | segredos das Edge Functions | revogação da Apple (contracts/edge-functions.md) | fase Apple |

Sem os dois do Vault, o trabalho do `pg_cron` não chama nada, e a exclusão continua
funcionando: só os passos externos ficam pendentes até o dono cadastrar.

## O que o app recebe por configuração (`config/<flavor>.json`, não é segredo)

| Chave | Para quê | Vazia |
|---|---|---|
| `GOOGLE_WEB_CLIENT_ID` | `serverClientId` do Google | botão do Google mostra "não disponível" e sugere o código |
| `GOOGLE_IOS_CLIENT_ID` | cliente do iPhone (fase Apple) | idem no iPhone |
| `TERMS_URL`, `PRIVACY_URL` | links do Entrar e de Privacidade | abre a tela "Em breve" de hoje |

No CI, as mesmas chaves entram como **variáveis** do Environment `staging`, como as do
Supabase (ADR-0022). A chave fixa de assinatura do `stg` entra como **segredos**
(`ANDROID_STG_KEYSTORE_BASE64`, `ANDROID_STG_KEYSTORE_PASSWORD`, `ANDROID_STG_KEY_ALIAS`,
`ANDROID_STG_KEY_PASSWORD`). Sem eles, o build cai na chave de debug e avisa no log.

## Painéis de análise e erros

| Serviço | Ajuste | Por quê |
|---|---|---|
| PostHog → Project settings | descartar o IP do cliente | FR-040, CHK033 |
| Sentry → Project → Security & Privacy | não guardar IP; filtro de dados do servidor ligado | FR-040 |
