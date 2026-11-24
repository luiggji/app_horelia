# Contrato: Edge Functions

As duas primeiras Edge Functions do projeto (Deno 2, TypeScript), em `supabase/functions/`.
Regras que valem para as duas (`CLAUDE.md`, seção 7, regra 10; research R7, R8 e R24):

- **Entrada validada com `zod`**: corpo fora do formato devolve 400 com
  `{ "code": "invalid_request" }`, sem ecoar o que chegou.
- **Idempotentes**: repetir a mesma chamada não repete o efeito. O estado fica no banco
  (`private.account_deletions`, `private.apple_credentials`), não na memória da function.
- **Nenhum dado pessoal no log**: registram só o id do registro de exclusão, o passo e um
  código curto de falha. Nunca o corpo, e-mail, token, código de autorização, `sub` da
  Apple ou IP. O `deno test` espiona o console e falha se aparecer um e-mail ou um token.
- **Segredos só nos segredos das Edge Functions** do projeto (painel → Edge Functions →
  Secrets), lidos de `Deno.env`; nunca no repositório, no app ou no log.
- **Versões fixadas** no `supabase/functions/deno.json`: `npm:zod` e
  `jsr:@supabase/supabase-js`. Assinatura ES256 e AES-GCM pela Web Crypto, sem pacote.
- **Código comum** em `supabase/functions/_shared/`:
  - resposta de erro;
  - log sem dado pessoal;
  - comparação de segredo em tempo constante;
  - cliente do banco com a `service_role`.
- **Configuração** em `supabase/config.toml`: `[functions.<nome>]` com `verify_jwt = false`
  nas duas. Cada uma confere quem chama do seu jeito, porque o `verify_jwt` embutido é o
  modo antigo com as chaves novas do Supabase.
- **Publicação**: pelo `main.yml`, quando `supabase/functions/` muda, com as credenciais do
  Environment `staging`. O Claude não publica.

## `account-cleanup`

Os passos da exclusão que ficam fora da Horélia (FR-029 e FR-030).

- **Quem chama**: só o trabalho `account-cleanup` do `pg_cron`, por `pg_net`.
- **Autenticação**: cabeçalho `x-horelia-cleanup-secret` igual ao segredo
  `ACCOUNT_CLEANUP_SECRET`, comparado em tempo constante. Sem ou errado: 401 com
  `{ "code": "unauthorized" }`.
- **Corpo**: `{ "limit"?: inteiro de 1 a 50 }`, padrão 10.
- **Faz**, para cada linha de `public.claim_account_cleanups(limit)`:
  1. **PostHog**, se pendente:
     - sem `POSTHOG_PERSONAL_API_KEY`: `not_configured`, que o banco guarda como falha
       `posthog_not_configured` e tenta de novo, para as exclusões feitas antes dos
       segredos serem limpas depois;
     - com a chave: busca a pessoa pelo `distinct_id` = `profile_id`
       (`GET /api/projects/<projeto>/persons/?distinct_id=…`) e apaga cada uma achada com
       os eventos (`DELETE /api/projects/<projeto>/persons/<id>/?delete_events=true`),
       com a chave no `Authorization: Bearer`. Conferir no painel do PostHog, antes de
       ligar os segredos, que a chave pessoal tem a permissão de apagar pessoas;
     - busca vazia, ou 404 no apagamento: `done`; 404 na busca é endereço, projeto ou
       caminho errado: `failed` com `posthog_404`; outra resposta: `failed` com
       `posthog_<status>`.
  2. **Apple**, se pendente (fase Apple):
     - sem token guardado: `no_token` (antes da fase Apple, todo caso cai aqui);
     - com token antes da fase Apple: `failed` com `apple_revoke_unavailable`;
     - com token: decifra com `APPLE_TOKEN_KEY`, gera o segredo do cliente (JWT ES256 com
       `APPLE_TEAM_ID`, `APPLE_KEY_ID` e `APPLE_PRIVATE_KEY`, validade de 5 minutos) e chama
       a revogação da Apple com `token_type_hint=refresh_token`;
     - 200: `done`; outra resposta: `failed` com `apple_<status>`.
  3. Grava cada resultado com `public.finish_account_cleanup`.
- **Devolve**: 200 com `{ "processed": n, "failed": m }`. Uma falha num passo não derruba os
  outros nem as outras linhas.
- **Repetição**: a próxima chamada do `pg_cron` pega de novo o que falhou, com a espera de
  `claim_account_cleanups`. Nada repete o que já está `done`.
- **Segredos**:

  | Segredo | Para quê | Quando |
  |---|---|---|
  | `ACCOUNT_CLEANUP_SECRET` | o mesmo valor guardado no Vault (`account_cleanup_secret`) | agora |
  | `POSTHOG_PERSONAL_API_KEY` | chave pessoal com permissão de apagar pessoas | quando o PostHog estiver ligado |
  | `POSTHOG_PROJECT_ID` | o projeto | idem |
  | `POSTHOG_API_HOST` | o endereço da API privada (EUA ou Europa, não o de ingestão) | idem |
  | `APPLE_TEAM_ID`, `APPLE_KEY_ID`, `APPLE_PRIVATE_KEY` | chave "Sign in with Apple" (`.p8`) | fase Apple |
  | `APPLE_CLIENT_ID` | o bundle ID que pediu o token | fase Apple |
  | `APPLE_TOKEN_KEY` | 32 bytes aleatórios em base64, para o AES-GCM | fase Apple |

- **Testes (`deno test`)**:
  - segredo ausente ou errado: 401 e nada processado;
  - corpo inválido: 400;
  - PostHog sem chave: `not_configured`;
  - PostHog 200, busca vazia, 404 no apagamento, 404 na busca e 500: `done`, `done`,
    `done`, `failed` e `failed`;
  - Apple 200 e 400: `done` e `failed`;
  - Apple sem token: `no_token`;
  - uma falha não impede a linha seguinte;
  - a mesma linha não é processada duas vezes na mesma chamada;
  - nenhum e-mail, token ou chave aparece no console.

  O `fetch` e o cliente do banco são trocados por falsos.

## `apple-link` (fase Apple)

Guarda o token da Apple de quem acabou de entrar com Apple, para a revogação na exclusão
(research R8).

- **Quem chama**: o app, logo depois de `signInWithIdToken(provider: apple)` dar certo, com
  o token de acesso da sessão nova no `Authorization`.
- **Autenticação**: a function confere o token com `auth.getUser(token)`. Isso também prova
  que a conta ainda existe. Sem token ou inválido: 401.
- **Corpo**: `{ "authorizationCode": texto de 1 a 1024 caracteres }`.
- **Faz**:
  1. troca o código na Apple (`grant_type=authorization_code`, com o segredo do cliente
     gerado como na `account-cleanup`) e pega o `refresh_token`;
  2. confere que o `sub` do `id_token` da Apple é o mesmo da forma de entrar Apple daquela
     conta no Auth. Se não for, 403 com `{ "code": "identity_mismatch" }`, sem gravar;
  3. cifra o token com AES-GCM (`APPLE_TOKEN_KEY`, vetor aleatório) e grava com
     `public.save_apple_credential`.
- **Devolve**: 204. Código já usado ou vencido na Apple: 409 com
  `{ "code": "apple_code_rejected" }`. O app ignora: a próxima entrada com Apple tenta de
  novo.
- **Idempotência**: gravar de novo troca o token pelo mais novo (`upsert`). O código da
  Apple é de uso único, então um reenvio do mesmo código falha na Apple sem mudar o que já
  está guardado.
- **No app**: a chamada não segura a entrada. Falha ou sem internet: ela entra do mesmo
  jeito, e o passo fica para a próxima entrada com Apple.
- **Testes (`deno test`)**:
  - sem `Authorization`: 401;
  - corpo inválido: 400;
  - Apple 200: grava o token cifrado, e o texto guardado não contém o token;
  - Apple 400: 409 e nada gravado;
  - `sub` diferente: 403 e nada gravado;
  - nenhum token, código ou `sub` no console.

## CI

| Onde | O que roda | Quando |
|---|---|---|
| `checks.yml`, job novo `functions` | `deno fmt --check`, `deno lint` e `deno test` em `supabase/functions` | quando `supabase/functions/**` muda |
| `main.yml`, job novo `functions-deploy` | `npx supabase functions deploy` no projeto da nuvem | depois dos testes, quando `supabase/functions/**` muda; sem credenciais, só avisa |

O Deno é instalado por uma ação fixada pelo hash do commit (ADR-0022), na versão do
`edge_runtime` do `config.toml` (Deno 2).
