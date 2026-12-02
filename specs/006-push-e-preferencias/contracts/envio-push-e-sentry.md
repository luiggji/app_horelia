# Contrato: envio por push e erros das funções no Sentry

O push entra como canal novo da `dispatch-notifications` da spec 005 (ADR-0030), sem
função nova e sem mudar quem a acorda. As regras comuns das functions continuam: `zod`,
`supabase-js` com a `service_role`, segredos nos segredos das functions, `verify_jwt = false`
com o segredo próprio, nenhum dado pessoal no log ([contrato da spec 003](../../003-conta-e-acesso/contracts/edge-functions.md)).

## Ciclo do push

```mermaid
sequenceDiagram
  autonumber
  participant Cron as pg_cron (a cada minuto)
  participant DB as Banco
  participant EF as dispatch-notifications
  participant G as Google (token e FCM)
  participant Cel as Celular Android
  Cron->>DB: deliver_due_notifications(): aviso entregue, envio push queued
  Cron->>EF: pg_net (só se há envio pendente)
  EF->>DB: claim_notification_deliveries(20)
  DB-->>EF: item push: aparelhos e dados curtos (já conferidos)
  EF->>G: token de acesso (JWT assinado, guardado 55 min)
  loop cada aparelho
    EF->>G: POST messages:send (só dados, prioridade alta, ttl até expires_at)
    G-->>EF: 200, 404 UNREGISTERED, 429, 5xx
  end
  EF->>DB: forget_push_device(id) para cada código que não existe mais
  EF->>DB: finish_notification_delivery(sent ou failed, código)
  G-->>Cel: mensagem de dados
  Cel->>Cel: confere a conta e o prazo, monta o texto curto, mostra
```

## Envio pelo Firebase Cloud Messaging (API HTTP v1, sem SDK)

- **Endereço:** `POST https://fcm.googleapis.com/v1/projects/<project_id>/messages:send`.
- **Autenticação:** token OAuth 2.0 da conta de serviço do Firebase, pedido a
  `https://oauth2.googleapis.com/token` com um JWT assinado em RS256 pela WebCrypto do Deno
  (escopo `https://www.googleapis.com/auth/firebase.messaging`). O token fica em memória por
  até 55 minutos (vale 60). Nenhum pacote novo (research R7).
- **Mensagem** (uma por aparelho; a API v1 não tem envio em lote):

  ```json
  {
    "message": {
      "token": "<código do aparelho>",
      "data": {
        "v": "1",
        "notification_id": "…", "kind": "appointment_reminder", "device_id": "…",
        "establishment_name": "Studio Bela Flor", "timezone": "America/Sao_Paulo",
        "starts_at": "2026-12-05T12:00:00Z", "appointment_id": "…",
        "ask_attendance": "1", "expires_at": "2026-12-05T12:00:00Z"
      },
      "android": { "priority": "HIGH", "ttl": "<segundos até expires_at>s", "collapse_key": "<notification_id>" }
    }
  }
  ```

  - **Só dados, sem o bloco `notification`:** o próprio app monta e mostra a notificação.
    Assim o celular confere a conta antes de mostrar (FR-021), escreve o dia certo na hora
    em que aparece (FR-003) e usa as categorias do Android (FR-009) (research R2).
  - Os valores de `data` são texto (regra da API). Campos vazios não vão.
  - `ttl` = segundos até `expires_at`, no mínimo 0 e no máximo 28 dias (FR-004). Com `ttl`
    0 a função nem manda: marca `skipped` com `expired`.
  - `priority: HIGH` nos três tipos (FR-008): a vaga também pede ação rápida.
- **Resultado por aparelho:**

  | Resposta | Código | O que acontece |
  |---|---|---|
  | 200 | — | recebido; guarda o `name` do primeiro como id do provedor |
  | 404 `UNREGISTERED`, 400 com `INVALID_ARGUMENT` no campo `token`, 403 `SENDER_ID_MISMATCH` | `fcm_unregistered` | `forget_push_device(device_id)` |
  | 400 de outro campo | `fcm_invalid` | final; vai ao Sentry |
  | 401 ou falha ao pedir o token de acesso | `fcm_auth` | repete; vai ao Sentry |
  | 429 | `fcm_429` | repete |
  | 5xx | `fcm_5xx` | repete |
  | sem resposta em 10 s | `timeout` | repete |

- **Resultado do envio** (uma linha de `notification_deliveries` por aviso, com vários
  aparelhos):
  - pelo menos um aparelho recebeu: `sent`;
  - nenhum recebeu e algum tem código que repete: `failed` com o código que repete (o
    banco agenda a próxima tentativa; na repetição, manda de novo para todos);
  - nenhum recebeu e todos os códigos são finais: `failed` com o primeiro código final.
- **Repetição não duplica na tela:** o celular usa o id do aviso como identidade da
  notificação; a mesma mensagem duas vezes troca a primeira, não soma (research R7).
- Sem o segredo `FCM_SERVICE_ACCOUNT`: `skipped` com `not_configured`, como hoje (FR-011).

## Segredos novos das functions

| Segredo | Para quê | Quando |
|---|---|---|
| `FCM_SERVICE_ACCOUNT` | o JSON inteiro da conta de serviço do Firebase (de onde saem `project_id`, `client_email` e `private_key`) | antes de ligar o canal push |
| `SENTRY_DSN` | o endereço do projeto "horelia-functions" no Sentry | quando quiser os erros das functions |
| `SENTRY_ENVIRONMENT` | `staging` (até haver produção) | junto com o `SENTRY_DSN` |

`SUPABASE_URL` e `SUPABASE_SERVICE_ROLE_KEY` já vêm do Supabase.

## Sentry nas functions

Vale para `dispatch-notifications` e `account-cleanup` (FR-041). Um módulo só,
`supabase/functions/_shared/sentry.ts`, com o pacote `@sentry/deno` (ADR-0034, rascunho em
[research.md](../research.md#rascunho-do-adr-0034-sentry-nas-edge-functions)).

- **Liga só com `SENTRY_DSN`.** Sem ele, as funções do módulo não fazem nada (FR-042).
- **Configuração:** `defaultIntegrations: false` (o runtime do Supabase não tem os ganchos
  globais do Deno), `sendDefaultPii: false`, `tracesSampleRate: 0`, `environment` do
  `SENTRY_ENVIRONMENT`; sem `release` no beta (as functions são publicadas a cada push na
`main`, e o horário do evento basta para achar o commit).
- **Duas entradas, e só elas:**

  | Função | Quando | Leva |
  |---|---|---|
  | `reportFailure({ fn, step, code, deliveryId? })` | um passo de fora falhou de vez: envio na última tentativa, código final que não é `fcm_unregistered`, `fcm_auth` em qualquer tentativa, passo da limpeza de contas que ficou `failed` | `fn`, `step`, `code`, o id do envio (não é dado pessoal) |
  | `reportException(error, { fn, step })` | exceção não esperada na função | o tipo e a pilha, com a mensagem limpa |

- **Agrupamento:** `fingerprint = [fn, step, code]` (FR-043): mil envios com o mesmo erro
  viram um problema só, com a contagem.
- **Lista do que pode sair** (`beforeSend` aplica uma lista branca, não uma lista negra):
  `fn`, `step`, `code`, `deliveryId`, `deletionId`, `environment`, o tipo da
  exceção e a pilha; a partir da spec 007, também `purgeId` (o id de uma linha da fila de
  limpeza das fotos das avaliações, nunca o caminho nem o nome do arquivo). Tudo o mais é apagado: `request`, `user`, `extra`, `contexts`,
  `breadcrumbs` e a mensagem da exceção, que passa por um filtro que troca e-mail, números
  longos e textos entre aspas por `[removido]`. Nunca vão nome, e-mail, celular, código do
  aparelho, texto do aviso, IP nem a resposta inteira do provedor (FR-041, FR-045).
- **Antes de responder,** a função chama `Sentry.flush(2000)`: o runtime pode parar logo
  depois da resposta.
- **Cota:** no máximo um evento por `(fn, step, code)` por execução da função; com o volume
  do beta (1.500 agendamentos por mês), cabe no plano gratuito do Sentry (FR-043).
- **Projeto próprio no Sentry** ("horelia-functions"), separado do app: alertas, filtros e
  versões não se misturam com os do Flutter, e a cota é a mesma da organização.

## Testes (`deno test`)

- Mensagem do Firebase: só dados, valores em texto, `ttl` certo, `collapse_key`, nenhum
  campo de serviço, profissional, endereço ou recado (Q7).
- Token de acesso: JWT com os campos certos, assinado com uma chave de teste; guardado e
  renovado depois de 55 minutos; falha vira `fcm_auth`.
- Cada linha da tabela de respostas, com vários aparelhos (um recebe e outro some; todos
  somem; um 5xx); `forget_push_device` chamado só para quem sumiu.
- `ttl` zero não manda; sem `FCM_SERVICE_ACCOUNT`, `not_configured`.
- Sentry: sem `SENTRY_DSN`, nada sai; com ele, um `fetch` falso recebe o evento e o teste
  confere que só os campos da lista branca estão lá, com uma exceção que leva e-mail e
  código de aparelho na mensagem.
- O console espionado nunca recebe código do aparelho, texto ou e-mail (como na spec 005).
