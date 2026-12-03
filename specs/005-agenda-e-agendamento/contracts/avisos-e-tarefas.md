# Contrato: avisos, tarefas agendadas, fila e tempo real

Como os avisos nascem, saem e ficam registrados, quais tarefas o `pg_cron` roda, o que vai
para a fila `pgmq` e quais sinais o Realtime manda. Decisões em
[research.md](../research.md) (R13 a R18); tabelas em
[data-model.md](../data-model.md#avisos-tipo-quem-recebe-e-quando).

## Ordem dos canais (Q2)

| Ordem | Canal | Quando liga | O que precisa |
|---|---|---|---|
| 1 | lista do app (CLI-51) | sempre, desde a primeira migration | nada |
| 2 | e-mail | quando o dono liga, depois do domínio confirmado no Resend | domínio, chave de envio nos segredos das functions, segredo no Vault |
| 3 | WhatsApp | antes de abrir o beta para muitos salões | conta da Meta, modelos aprovados, franquia (Q14); spec de notificações |
| 4 | push | spec de notificações (EP-07); no Android, a spec 006 (nota abaixo) | Firebase; no iPhone, a conta da Apple |

Os canais 3 e 4 já existem no tipo `delivery_channel` e em `private.notification_channels`,
desligados: entrar com eles não muda a agenda.

## Ciclo de um aviso

```mermaid
sequenceDiagram
  autonumber
  participant RPC as Função (book, cancel...)
  participant DB as Triggers e tabelas
  participant Cron as pg_cron (a cada minuto)
  participant EF as Edge Function dispatch-notifications
  participant R as Resend
  participant App as App da cliente
  RPC->>DB: muda o agendamento
  DB->>DB: notifications (scheduled, deliver_at) e cancela o que não vale mais
  Cron->>DB: deliver_due_notifications()
  DB->>DB: delivered, título e texto em pt-BR, sinal client:<id>
  DB-->>App: sinal (Realtime) e o app busca a lista
  DB->>DB: notification_deliveries (email, queued), se o canal está ligado
  Cron->>EF: pg_net, só se há envio pendente (endereço e segredo no Vault)
  EF->>DB: claim_notification_deliveries(limit)
  EF->>R: POST /emails com Idempotency-Key = id do envio
  EF->>DB: finish_notification_delivery(id, sent ou failed, código)
```

## Funções internas (`private`, sem acesso pela API)

| Função | Faz |
|---|---|
| `notify(p_kind, p_establishment_id, p_recipient_profile_id, p_appointment_id, p_waitlist_entry_id, p_deliver_at, p_payload, p_dedupe_key)` | grava um aviso; `dedupe_key` repetida não grava de novo; com `deliver_at` já vencido (o "Horário confirmado", por exemplo), entrega na lista do app na mesma transação, e a tarefa do minuto cuida só dos canais de fora |
| `schedule_reminder(p_appointment_id, p_now)` | cancela o lembrete agendado e grava o novo pela regra da Q8 (research R15) |
| `quiet_hours_adjust(p_establishment_id, p_target, p_event_local_date, p_now)` | aplica o silêncio das 21h às 8h no fuso do salão, com a exceção do mesmo dia |
| `notification_text(p_kind, p_payload, p_timezone)` | título e texto em pt-BR para a lista do app |
| `deliver_due_notifications(p_now)` | a tarefa do minuto (abaixo) |
| `kick_notification_dispatch()` | chama a Edge Function por `pg_net` com o endereço e o segredo do Vault; sem segredo, não faz nada |
| `process_agenda_openings(p_now)` | a rodada da lista de espera (research R16) |
| `offer_waitlist_entry(p_entry_id, p_now)` | confere uma entrada e grava o aviso se houver vaga nova |
| `auto_close_appointments(p_now)` | fechamento automático (Q4) e o aviso das 21h ao salão |
| `purge_notification_deliveries(p_now)` | apaga envios com mais de 90 dias |
| `purge_old_notifications(p_now)` | apaga avisos lidos (pelo `read_at`), avisos do salão (pelo `delivered_at`, porque não há leitura deles na API) e cancelados (pelo `updated_at`) há mais de 90 dias, com os envios deles; os não lidos da cliente e os agendados ficam. **Prazo provisório**: a spec não dá um; 90 dias, o mesmo dos envios |
| `purge_stale_waitlist_entries(p_now)` | apaga entradas da lista de espera 90 dias depois do dia delas (o "vencida" é calculado pelo dia, a situação segue `active`); o aviso que apontava para uma lê como `expired` |
| `reap_stuck_deliveries(p_now)` | envio em `sending` há mais de 15 minutos (a function caiu entre pegar e terminar) volta para `queued` como uma tentativa, com `stuck_sending`; na sexta, `failed`. A chave de idempotência do Resend é o id do envio, então reenviar não duplica |

## Funções da `service_role` (para a Edge Function)

### `public.claim_notification_deliveries(p_limit int default 20) returns jsonb`

- `GRANT EXECUTE` só para `service_role`.
- Pega até `p_limit` envios `queued` com `next_attempt_at` vencido, em ordem sorteada
  (ninguém da mesma rodada é favorecida), com `for update skip locked`, e marca como
  `sending`.
- Confere o teto diário do canal: passou, marca `skipped` com `daily_cap` e não devolve.
- Devolve, para cada um: `delivery_id`, `channel`, `kind`, o endereço (e-mail confirmado da
  conta em `auth.users`, ou o `contact_email` do salão em `establishments_private`), o
  `payload` e o fuso do salão. Sem endereço: `skipped` com `no_address`.

### `public.finish_notification_delivery(p_delivery_id uuid, p_status text, p_provider_message_id text default null, p_error_code text default null) returns void`

- `sent`: grava `sent_at` e o id do Resend.
- `failed`: soma a tentativa; volta para `queued` com a espera seguinte (1, 2, 4, 8, 16
  min); na sexta, fica `failed`.
- O `p_error_code` é curto e sem dado pessoal (`resend_auth`, `resend_conflict`,
  `resend_429`, `resend_5xx`, `resend_network`, `resend_4xx`).

## Edge Function `dispatch-notifications`

Segue as regras comuns do [contrato da spec 003](../../003-conta-e-acesso/contracts/edge-functions.md)
(`zod`, `supabase-js` com a `service_role`, sem dado pessoal no log, segredos nos segredos
das functions, `verify_jwt = false` com segredo próprio, `deno test` espionando o console).

- **Quem chama**: só a tarefa do minuto, por `pg_net`.
- **Autenticação**: cabeçalho `x-horelia-dispatch-secret` igual a
  `NOTIFICATIONS_DISPATCH_SECRET`, comparado em tempo constante; sem ou errado: 401.
- **Corpo**: `{ "limit"?: 1 a 50 }`, padrão 20.
- **Sem `RESEND_API_KEY` ou `NOTIFICATIONS_FROM`**: responde 503 `email_not_configured`
  sem pegar nenhum envio, e o log de cada execução diz por quê. Os envios ficam `queued`,
  sem gastar tentativa, até as chaves entrarem (revisão T136, achado 3).
- **Faz**, pegando um envio por vez de `claim_notification_deliveries` (até o `limit`):
  - `email`: monta o modelo do `kind` (pt-BR, hora no fuso do salão) e chama
    `POST https://api.resend.com/emails` com `Idempotency-Key` igual ao `delivery_id`; 2xx
    vira `sent`; os outros viram `failed` com um código que o banco tenta de novo:
    401 e 403 (chave errada, revogada ou trocada; domínio não confirmado) viram
    `resend_auth`, 409 (choque da chave de idempotência) vira `resend_conflict`, 429 vira
    `resend_429`, 5xx vira `resend_5xx` e falha de rede vira `resend_network`. Só a recusa
    do próprio e-mail (400, 422 e os demais 4xx) vira `failed` final (`resend_4xx`)
    (revisão T136, achado 2);
  - erro do provedor inteiro (`resend_auth`, `resend_429`, `resend_5xx`,
    `resend_network`): a execução para ali e não pega o próximo envio, para uma chave
    errada gastar uma tentativa de um envio só, e não de todos os da fila;
  - `whatsapp` e `push`: não são criados enquanto o canal estiver desligado; se chegarem,
    `skipped` com `not_configured`. **Nota (spec 006, 01/12/2026):** o push no Android vira
    canal de verdade; o comportamento acima vale só para o WhatsApp (e para o push enquanto
    o canal ou a chave `FCM_SERVICE_ACCOUNT` faltarem). Ver a nota no fim deste contrato.
- **Devolve**: `{ "sent": n, "failed": m, "skipped": k }` e, quando parou por erro do
  provedor, `"stopped": "<código>"`. A recusa de um e-mail não derruba os outros.
- **Segredos**:

  | Segredo | Para quê | Quando |
  |---|---|---|
  | `NOTIFICATIONS_DISPATCH_SECRET` | o mesmo valor guardado no Vault (`notifications_dispatch_secret`) | quando ligar o e-mail |
  | `RESEND_API_KEY` | chave de envio do Resend, restrita ao domínio | quando ligar o e-mail |
  | `NOTIFICATIONS_FROM` | remetente ("Horélia <avisos@...>") | quando ligar o e-mail |
  | `NEGOCIOS_WEB_URL` | o endereço da agenda na web, para o e-mail ao salão | quando a web estiver publicada |

- **Modelos**: `supabase/functions/dispatch-notifications/templates/<kind>.ts`, um por tipo
  do [data-model.md](../data-model.md#avisos-tipo-quem-recebe-e-quando). Sem recado, sem
  dado de outra cliente, sem motivo interno, sem link para o app (research R17).

## Tarefas do `pg_cron`

| Nome | Agenda (UTC) | Chama |
|---|---|---|
| `agenda-deliver-notifications` | `* * * * *` | `private.reap_stuck_deliveries()`, `private.deliver_due_notifications()` e, se há envio, `private.kick_notification_dispatch()` |
| `agenda-waitlist-openings` | `* * * * *` | `private.process_agenda_openings()` |
| `agenda-auto-close` | `7 * * * *` | `private.auto_close_appointments()` |
| `agenda-purge-deliveries` | `23 4 * * *` | `private.purge_notification_deliveries()` |

- Cada uma pega um `pg_try_advisory_lock` próprio e sai se outra execução ainda está
  rodando.
- O `kick` usa os segredos do Vault `notifications_dispatch_url` e
  `notifications_dispatch_secret`. Sem eles, só a lista do app funciona, e nada falha.
- Nos testes, as funções são chamadas direto, com `p_now` fixo.

## Fila `pgmq` `agenda_openings`

| Quem escreve | Mensagem |
|---|---|
| trigger em `agenda_blocks` (bloco ativo que deixa de valer) | `{ establishment_id, local_date (de cada dia que o bloco tocava), reason: "block_released" }` |
| triggers nas tabelas da 004 (jornada, horário do salão, fechamento, feriado, profissional ou serviço reativado, quem faz o quê) | `{ establishment_id, local_date ou null (todos os dias do horizonte), reason }` |

- Lida por `process_agenda_openings`: até 100 mensagens por rodada, com 60 s de
  invisibilidade (se a tarefa cair no meio, a mensagem volta); arquivada depois da rodada.
- Mensagem de salão que não está `approved`: arquivada sem rodada.

## Sinais do tempo real

Mandados por `realtime.send(payload, event, topic, private => true)` nos triggers, depois
de cada mudança. Payload só com tipos, ids e dias locais (research R13).

| Tópico | Evento | Payload | Quando |
|---|---|---|---|
| `client:<profile_id>` | `appointments_changed` | `{ "appointment_id" }` | criar, remarcar, cancelar (por qualquer lado), presença, fechar |
| `client:<profile_id>` | `waitlist_changed` | `{ "entry_id" }` | entrar, sair, atendida, tirada |
| `client:<profile_id>` | `notifications_changed` | `{}` | aviso entregue, lido |
| `agenda:<establishment_id>` | `agenda_changed` | `{ "dates": ["2026-11-27"], "staff_member_ids": [...] }` | qualquer mudança em agendamento ou bloco do salão, e bloco da mesma profissional em outro salão |
| `agenda:<establishment_id>:<staff_member_id>` | `agenda_changed` | o mesmo | a mudança toca a agenda daquela profissional |

O app, ao receber, busca de novo só o que está na tela (com espera de 300 ms para juntar
sinais seguidos). Ao reconectar o canal ou voltar ao primeiro plano, busca de novo mesmo
sem sinal (FR-033).

## Notas da implementação do banco (frente 37, 26/11/2026)

- `finish_notification_delivery(..., 'failed', ..., 'resend_4xx')` é final na hora (sem nova
  tentativa); os outros códigos seguem a espera de 1, 2, 4, 8 e 16 min.
- `claim_notification_deliveries` devolve também `audience` e `title`.
- Os avisos de "agendamento criado" nascem de um trigger por comando em
  `appointment_items` (o texto já conhece os serviços); os outros, de `appointments`.
- O payload dos avisos ganhou `establishment_whatsapp` (dado público do salão), para o link
  discreto do e-mail de cancelamento pelo salão.
- A chave de deduplicação do lembrete é `reminder:<agendamento>:<início>:<hora de saída>`; a
  da vaga leva a hora da rodada.

## Nota da spec 006 (push no Android, 01/12/2026)

A spec 006 liga o canal 4 no Android, sem mudar quando um aviso nasce nem quando sai.
Contratos completos em `specs/006-push-e-preferencias/contracts/` (`rpc-push.md` e
`envio-push-e-sentry.md`) e no ADR-0033.

- **Quais avisos vão por push:** lembrete, cancelamento pelo salão e vaga da lista de espera
  (`private.push_kinds()`); um envio por aviso, para todos os aparelhos da conta. Sem
  aparelho, o envio nasce `skipped` com `no_device`.
- **`claim_notification_deliveries`** (mesma assinatura) devolve também `attempts`, os
  aparelhos (`devices`) e os dados curtos do push (`push`, sem serviço, profissional,
  endereço nem recado) e confere, antes de devolver, canal, conta excluída, preferência,
  situação do horário ou da vaga e prazo (`not_configured`, `account_deleted`,
  `preference_off`, `stale`, `expired`, `no_device`). O e-mail ganha só as conferências de
  preferência e de conta excluída.
- **Códigos novos em `finish_notification_delivery`:** `fcm_unregistered` e `fcm_invalid`
  são finais; `fcm_auth`, `fcm_429`, `fcm_5xx` e `timeout` tentam de novo com a espera
  crescente deste contrato.
- **Segredos novos da `dispatch-notifications`:** `FCM_SERVICE_ACCOUNT` e, para o Sentry das
  functions (ADR-0034), `SENTRY_DSN` e `SENTRY_ENVIRONMENT`
  (`docs/engineering/chaves-e-segredos.md`, "Spec 006").
- O teto de 80 por dia continua só do e-mail; o push não tem teto.

## Nota da spec 008 (o salão marca e remarca, 03/12/2026)

A spec 008 usa a mesma fila, os mesmos canais e o mesmo ciclo deste contrato. Muda só quem
recebe o quê quando quem age é o salão, e entram três tipos. Contrato completo em
[avisos.md da 008](../../008-negocios-agendar-e-clientes/contracts/avisos.md).

- **Quem faz não recebe.** A pessoa que fez a ação nunca é avisada dela. Quando a equipe marca
  ou remarca, o salão não recebe "Novo horário marcado" nem "Horário remarcado": ele já vê na
  agenda ao vivo. A cliente que aceita juntar o histórico também não recebe aviso, porque vê no
  app. A origem do agendamento decide a marcação, e o contexto da ação decide a remarcação.
- **Três tipos novos**, todos para a cliente com conta, no grupo "Confirmações e lembretes" da
  CLI-62 e com push no Android:
  `appointment_booked_by_establishment` ("Horário marcado pelo salão"),
  `appointment_rescheduled_by_establishment` ("Seu horário mudou", com o lembrete refeito pela
  hora nova) e `client_merge_request` ("Juntar o seu histórico").
- **Cliente sem conta** não recebe aviso nenhum: a ficha criada pelo salão não tem para onde
  mandar.
- `private.push_kinds()` passa a incluir os três tipos novos; os dados curtos do push e as
  chaves de deduplicação estão no contrato da 008.
