# Data Model: Agenda e agendamento de verdade

Tabelas, tipos e regras da spec 005. Nomes em inglês e `snake_case`, tabelas no plural,
chave `uuid` com `gen_random_uuid()`, tempo em `timestamptz`, dinheiro em `bigint`
`*_cents` (`CLAUDE.md`, seção 7). Toda tabela tem `created_at` e `updated_at` (mantido por
`private.set_updated_at()`). Nada aqui é apagado pela API: o que deixa de valer muda de
situação (`active = false`, `status`), como na spec 001.

Políticas e `GRANT` de cada tabela em [contracts/policies.md](contracts/policies.md); as
funções em [contracts/rpc-cliente.md](contracts/rpc-cliente.md) e
[contracts/rpc-salao.md](contracts/rpc-salao.md); o que vem da spec 004 em
[contracts/entradas-da-004.md](contracts/entradas-da-004.md).

## Visão geral

```mermaid
erDiagram
  establishments ||--|| establishment_booking_rules : "regras (EST-06)"
  establishments ||--o{ clients : "fichas"
  profiles ||--o{ clients : "conta da cliente"
  clients ||--o{ appointments : "agenda"
  establishments ||--o{ appointments : "recebe"
  appointments ||--|{ appointment_items : "serviços em sequência"
  staff_members ||--o{ appointment_items : "atende (004)"
  services ||--o{ appointment_items : "serviço (004)"
  appointment_items ||--o{ agenda_blocks : "atendimento e limpeza"
  staff_members ||--o{ agenda_blocks : "agenda"
  staff_time_off ||--o| agenda_blocks : "folga e ausência (004)"
  establishments ||--o{ waitlist_entries : "lista de espera"
  profiles ||--o{ waitlist_entries : "cliente"
  profiles ||--o| profile_notification_preferences : "antecedência padrão"
  establishments ||--o{ notifications : "avisos"
  notifications ||--o{ notification_deliveries : "envios por canal"
  appointments ||--o{ audit_log : "histórico (spec 001)"
```

`staff_members`, `services` e `staff_time_off` são da spec 004 (nomes a confirmar).

## Tipos enumerados

| Tipo | Valores | Na spec |
|---|---|---|
| `appointment_status` | `confirmed`, `attendance_confirmed`, `completed`, `no_show`, `cancelled_by_client`, `cancelled_by_establishment` | confirmado, presença confirmada, concluído, faltou, cancelado pela cliente, cancelado pelo salão |
| `appointment_source` | `app` | onde nasceu; `establishment` entra com o encaixe da Fase 4 |
| `agenda_block_kind` | `appointment`, `buffer`, `time_off`, `block` | atendimento, intervalo de limpeza, folga ou ausência, bloqueio do salão |
| `reminder_lead` | `minutes_30`, `hours_2`, `hours_6`, `hours_24` | antecedência do lembrete (CLI-46) |
| `day_period` | `morning`, `afternoon`, `evening` | manhã (antes do meio-dia), tarde (12h às 18h), noite (18h em diante), FR-007 |
| `cancel_reason` | `unforeseen`, `changed_mind`, `found_other_time`, `other` | motivos da cliente (CLI-42) |
| `waitlist_status` | `active`, `booked`, `left`, `removed` | ativa, atendida, saiu, tirada (salão encerrado ou conta excluída); "vencida" é calculada |
| `close_outcome` | `completed`, `no_show` | parâmetro de `close_appointment` |
| `notification_audience` | `client`, `establishment` | para quem |
| `notification_kind` | ver [Avisos](#avisos-tipo-quem-recebe-e-quando) | |
| `notification_status` | `scheduled`, `delivered`, `cancelled` | |
| `delivery_channel` | `email`, `whatsapp`, `push` | canais de fora; a lista do app é a própria `notifications` |
| `delivery_status` | `queued`, `sending`, `sent`, `failed`, `skipped` | |

A `check` de `audit_log.actor_capacity` (spec 001) ganha o valor `client` (research R12).

## Tabelas

### `establishment_booking_rules` (regras da agenda, EST-06)

| Coluna | Tipo | Regra |
|---|---|---|
| `establishment_id` | `uuid` PK | → `establishments`; uma por salão |
| `min_advance_minutes` | `int` | padrão 30; de 0 a 1.440 |
| `horizon_days` | `int` | padrão 60; de 1 a 365 |
| `slot_step_minutes` | `int` | padrão 30; de 5 a 120 |
| `free_cancel_hours` | `int` | padrão 24; de 0 a 168 |
| `late_tolerance_minutes` | `int` | padrão 15; de 0 a 120 |
| `max_future_bookings_per_client` | `int` | padrão 3; de 1 a 20 |
| `no_preference_enabled` | `boolean` | padrão `true` |

- Nasce por trigger `after insert` em `establishments`; a migration cria a linha dos salões
  que já existem (FR-001).
- Muda só por `update_booking_rules` (FR-002), com histórico `booking_rules.updated` (antes
  e depois). Vale para agendamentos novos: os marcados guardam as regras do momento.
- Fixos da plataforma, não do salão: "poucas vagas" = 1 ou 2 livres no dia; recado até 300
  caracteres; até 5 serviços por agendamento; silêncio das 21h às 8h.

### `agenda_blocks` (compromissos na agenda, ADR-0006)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | → `establishments` |
| `staff_member_id` | `uuid` | → `staff_members` (004), do mesmo salão |
| `agenda_owner_id` | `uuid` | `coalesce(profile_id, id)` da profissional; preenchido e re-chaveado por trigger (research R1); a API nunca escreve |
| `period` | `tstzrange` | `[início, fim)`; início antes do fim; no máximo 24 h no tipo `block` |
| `kind` | `agenda_block_kind` | |
| `active` | `boolean` | padrão `true` |
| `appointment_id` | `uuid` nulo | → `appointments`; obrigatório em `appointment` e `buffer` |
| `appointment_item_id` | `uuid` nulo | → `appointment_items`; obrigatório em `appointment`; o último serviço da profissional em `buffer` |
| `time_off_id` | `uuid` nulo | → ausência da 004; obrigatório em `time_off`, único entre os ativos |
| `note` | `text` nulo | só em `block`: o recado ("Maria, escova, pelo WhatsApp"), até 300 caracteres; nunca sai para cliente, visitante, log ou aviso |
| `created_by` | `uuid` nulo | quem criou (sem FK, como o `actor_id` do histórico) |
| `released_at`, `released_by` | `timestamptz`, `uuid` nulos | quando e quem liberou (`block`), ou quando deixou de valer |

> **Nota (03/12/2026, achado F3):** `appointments` e `appointment_items` só nascem na
> migration 3. Por isso a migration 2 cria `appointment_id` e `appointment_item_id` sem
> chave estrangeira, e as duas chaves entram na migration 3 (`add_appointments_and_clients`).
> Do mesmo jeito, `appointments.waitlist_entry_id` nasce sem chave na migration 3 e ganha a
> chave na migration 4 (`add_waitlist_and_notification_tables`), onde nasce
> `waitlist_entries`.

Regras:

- **Sem conflito por construção** (FR-022):
  `exclude using gist (agenda_owner_id with =, period with &&) where (active)`. O `[)`
  deixa um compromisso começar exatamente no fim do outro.
- Guarda de salão encerrado (`private.guard_establishment_open`, spec 001).
- Bloqueio (`block`) começa agora ou depois (`block_in_past`); por cima de compromisso
  ativo: `agenda_conflict`, com a lista do que atrapalha no `detail` (Q5).
- Trigger nas ausências da 004 mantém o `time_off` igual à ausência (criar, mudar, apagar),
  com a mesma recusa (Q5). A migration copia as ausências que já existem.
- Trigger em `staff_members` (004) re-chaveia os blocos futuros quando `profile_id` muda;
  conflito recusa a ligação (`agenda_conflict`).
- Cadastro desativado (`staff_members.active = false`) não recebe `block` nem `time_off`
  novo: `staff_inactive`, por qualquer caminho (`block_agenda_time`, `create_time_off` e
  escrita direta na ausência, pelo espelho). `appointment` e `buffer` seguem as regras
  deles (Q5). Reativado, volta a receber.
- **Ordem das travas: o salão, depois o agendamento** (FR-060; migration `20261202140100`).
  O encerramento trava o salão (`FOR UPDATE`) e depois os agendamentos. Todo caminho que
  trava um agendamento trava antes o salão com `FOR SHARE`:
  - `book_appointment` e `join_waitlist`: `private.lock_bookable_establishment` (confere que
    o salão está aprovado) logo depois da trava da conta, como o `insert` de `block` e
    `time_off` (salão, depois o cadastro). Encerramento em andamento: esperam e recusam com
    `establishment_unavailable`.
  - `cancel_appointment`, `reschedule_appointment`, `confirm_attendance` e
    `set_appointment_reminder` (pelo `private.my_appointment` com trava): `private.lock_salon_share`,
    sem conferir a situação (cancelar segue valendo em salão suspenso); remarcar confere o
    salão aprovado depois, já com a trava. Encerramento em andamento: esperam e acham o
    agendamento já cancelado (`invalid_appointment_status`).
  - `cancel_appointment_by_establishment` e `close_appointment` (concluído, falta e a
    correção): `private.lock_salon_share` antes do agendamento.
  - a tarefa `auto_close_appointments`: o salão `FOR SHARE SKIP LOCKED` junto de cada
    agendamento (salão sendo encerrado ou editado fica para a próxima rodada).
  - a exclusão da conta (`erase_agenda_of_profile`): os salões dos horários futuros dela,
    em ordem de id, antes dos agendamentos.

  Antes, esses caminhos travavam o agendamento e só depois a chave estrangeira de uma
  escrita (`audit_log`, `agenda_blocks`) pedia `KEY SHARE` no salão: com um encerramento no
  meio, `40P01` (revisão do lote de ajustes, achado 1). Avaliar e apagar a avaliação travam um
  atendimento concluído, que o encerramento não trava: sem inversão. As leituras de horários
  seguem com `private.assert_bookable_establishment`, que não trava nada. Cenário
  `16_book_vs_closing.sh`.
- **Bloqueios e folgas que deixam de valer** (FR-058, FR-060; `private.release_future_agenda`):
  ao encerrar o salão (gatilho `before update of status` em `establishments`, antes de virar
  `closed`) ou ao desativar um cadastro (gatilho `after update of active` em
  `staff_members`), a ausência que não começou ganha `deleted_at` (como `cancel_time_off`) e
  o `block` que não começou vira `active = false`; a ausência e o `block` que já começaram
  terminam agora (`ends_at` ou o fim do `period` = `now()`, e a ausência deixa de ser
  `all_day`), guardando a parte que passou. Os horários da mesma conta voltam em todo
  salão na hora, e a fila `agenda_openings` recebe a vaga. Histórico: um
  `agenda.released` só com as contagens (`{time_off, blocks}`) e o motivo
  (`establishment_closed` ou `staff_member_deactivated`), além do `agenda_block.released`
  de cada `block`. Salão suspenso não muda nada; reativar não traz nada de volta. Os salões
  já encerrados e os cadastros já inativos são acertados uma vez, pela mesma regra (o que
  já começou termina agora), no fim da migration `20261202130100`
  (`private.release_stale_agenda`). A checagem de `staff_inactive` trava o cadastro
  (`for share`): um bloqueio mandado durante a desativação espera e é recusado, e uma
  desativação mandada durante um bloqueio espera e depois o libera. O mesmo com o salão: o `insert`
  de `block` ou `time_off` trava a linha do salão (`for share`); mandado durante um
  encerramento, espera e é recusado (`establishment_closed`), e um encerramento mandado
  durante um bloqueio espera e depois o libera.

### `clients` (ficha da cliente no salão, Q7)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | → `establishments` |
| `profile_id` | `uuid` | → `profiles`; sempre preenchido nesta spec |
| `first_booked_at` | `timestamptz` | o primeiro agendamento |

- Único: (`establishment_id`, `profile_id`).
- Criada só por `book_appointment` (FR-020); nunca ligada pelo celular (spec 003, FR-020).
- Sem nome nem celular: as leituras do salão juntam com `profiles` (research R10). Conta
  excluída: a ficha fica, ligada ao perfil anônimo.
- As colunas de ficha feita à mão (nome, celular, etiquetas) entram com a spec de clientes.

### `appointments` (agendamento)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | → `establishments` |
| `client_id` | `uuid` | → `clients`, do mesmo salão |
| `client_profile_id` | `uuid` | → `profiles`; igual ao da ficha (para RLS e trava por cliente) |
| `status` | `appointment_status` | padrão `confirmed`; só muda pela tabela da [máquina de situações](#máquina-de-situações) |
| `source` | `appointment_source` | `app` |
| `starts_at`, `ends_at` | `timestamptz` | início do primeiro serviço e fim do último (sem limpeza) |
| `total_cents` | `bigint` | soma dos preços conhecidos; serviço "sob avaliação" não soma |
| `note` | `text` nulo | recado da cliente, até 300 caracteres (FR-017); apagado na exclusão da conta |
| `cancel_notice_hours` | `int` | prazo do salão no momento (FR-016) |
| `late_tolerance_minutes` | `int` | tolerância do salão no momento (FR-016) |
| `reminder_lead` | `reminder_lead` | da preferência da conta ao marcar; muda por `set_appointment_reminder` |
| `attendance_confirmed_at` | `timestamptz` nulo | presença (Q3) |
| `late_reschedule_used` | `boolean` | padrão `false`; vira `true` na remarcação fora do prazo |
| `rescheduled_late_at` | `timestamptz` nulo | marca "remarcou fora do prazo" para o salão |
| `cancelled_late` | `boolean` | padrão `false`; "cancelou fora do prazo" |
| `cancellation_reason` | `cancel_reason` nulo | o motivo da cliente, opcional |
| `cancelled_at`, `cancelled_by` | `timestamptz`, `uuid` nulos | |
| `closed_at`, `closed_by` | `timestamptz`, `uuid` nulos | concluído ou faltou |
| `closed_automatically` | `boolean` | padrão `false`; Q4 |
| `request_id` | `uuid` | chave do pedido (FR-018); único com `client_profile_id` |
| `waitlist_entry_id` | `uuid` nulo | → `waitlist_entries`, quando veio de um aviso (métrica) |

Regras:

- `starts_at` < `ends_at`; nenhuma coluna congelada muda depois de criada (trigger).
- O motivo do salão ao cancelar fica só no histórico (`audit_log.reason`), que a cliente
  não lê (research R8).
- Guarda de salão encerrado.
- Sem `deleted_at`: agendamento nunca é apagado (guarda legal dos atendimentos feitos).

### `appointment_items` (serviço do agendamento)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | igual ao do agendamento |
| `appointment_id` | `uuid` | → `appointments` |
| `position` | `smallint` | 1 a 5, a ordem |
| `service_id` | `uuid` | → `services` (004) |
| `variant_id` | `uuid` nulo | → opção do serviço (004) |
| `addon_ids` | `uuid[]` | adicionais escolhidos, na ordem do serviço |
| `service_name`, `variant_name` | `text`, `text` nulo | congelados |
| `addon_names` | `text[]` | congelados |
| `price_mode` | `text` | `fixed`, `from` ou `on_evaluation`, congelado |
| `price_cents` | `bigint` nulo | opção (ou serviço) mais adicionais; nulo em "sob avaliação" |
| `duration_minutes` | `int` | opção (ou serviço) mais adicionais |
| `buffer_after_minutes` | `int` | intervalo de limpeza do serviço, congelado; só ocupa a agenda depois do último serviço da profissional |
| `staff_member_id` | `uuid` | → `staff_members`; quem atende |
| `assigned_by_system` | `boolean` | `true` quando ela marcou "sem preferência" |
| `starts_at`, `ends_at` | `timestamptz` | o serviço *i* começa no fim do *i − 1* |

- Único: (`appointment_id`, `position`).
- Remarcar move todos juntos, com o mesmo deslocamento.

### `waitlist_entries` (lista de espera)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | → `establishments` |
| `client_profile_id` | `uuid` | → `profiles` |
| `local_date` | `date` | o dia, no fuso do salão; de hoje até o horizonte |
| `periods` | `day_period[]` | pelo menos um |
| `lines` | `jsonb` | o pedido, no formato de `p_lines` ([contracts/rpc-cliente.md](contracts/rpc-cliente.md#formato-dos-serviços-p_lines)), conferido por `private.resolve_booking_lines` ao entrar |
| `status` | `waitlist_status` | padrão `active` |
| `last_offered_at` | `timestamptz` nulo | último aviso de vaga |
| `last_offered_slots` | `timestamptz[]` | os inícios livres no último aviso |

- Único entre as ativas: (`client_profile_id`, `establishment_id`, `local_date`). Entrar de
  novo atualiza a entrada.
- **Vencida** é calculada: `active` com `local_date` antes de hoje no fuso do salão. Não
  aparece em Próximos e nunca recebe aviso.
- Guarda de salão encerrado.

### `profile_notification_preferences` (antecedência padrão do lembrete, CLI-62)

| Coluna | Tipo | Regra |
|---|---|---|
| `profile_id` | `uuid` PK | → `profiles` |
| `reminder_lead` | `reminder_lead` | padrão `hours_24` |

- Da conta, não de um salão (como `profiles`): sem `establishment_id`, com RLS da própria
  pessoa. Apagada na exclusão da conta.
- Os outros campos da CLI-62 (canais, "Hora de voltar", novidades) ficam para a spec de
  notificações (EP-07).

### `notifications` (avisos)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | → `establishments`; o salão do aviso |
| `audience` | `notification_audience` | |
| `recipient_profile_id` | `uuid` nulo | a cliente; nulo quando é para o salão |
| `kind` | `notification_kind` | |
| `appointment_id` | `uuid` nulo | → `appointments` |
| `waitlist_entry_id` | `uuid` nulo | → `waitlist_entries` |
| `deliver_at` | `timestamptz` | quando sai (regras da Q8) |
| `status` | `notification_status` | padrão `scheduled` |
| `delivered_at`, `read_at` | `timestamptz` nulos | |
| `title`, `body` | `text` nulos | escritos na entrega, em pt-BR (research R17) |
| `payload` | `jsonb` | dados do texto, sem recado, sem dado de outra cliente: nome do salão, serviços, início, profissional; na vaga, o pedido (serviços, profissional, dia) |
| `dedupe_key` | `text` único | por exemplo `reminder:<agendamento>:<início>:<antecedência>` |

- Sem a guarda de salão encerrado: os avisos do encerramento precisam sair.
- A cliente vê só os dela, já entregues (FR-062).

### `notification_deliveries` (envios por canal de fora)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | é a chave de idempotência mandada ao Resend |
| `notification_id` | `uuid` | → `notifications` |
| `establishment_id` | `uuid` | igual ao do aviso |
| `channel` | `delivery_channel` | |
| `status` | `delivery_status` | padrão `queued` |
| `attempts` | `smallint` | padrão 0; `failed` na sexta |
| `next_attempt_at` | `timestamptz` | espera de 1, 2, 4, 8 e 16 minutos |
| `provider_message_id` | `text` nulo | id do Resend |
| `last_error_code` | `text` nulo | código curto (`resend_429`, `daily_cap`, `no_address`); nunca a resposta inteira |
| `sent_at` | `timestamptz` nulo | |

- Sem endereço, texto nem nome: a função de envio busca o endereço na hora (FR-050,
  CHK036). Apagado 90 dias depois.
- Nenhum papel da API lê; só as funções da `service_role`.

### `private.notification_channels` (canais ligados, Q2)

| Coluna | Tipo | Regra |
|---|---|---|
| `channel` | `text` PK | `in_app`, `email`, `whatsapp`, `push` |
| `enabled` | `boolean` | `in_app` sempre `true`; os outros começam `false` |
| `daily_cap` | `int` nulo | teto por dia; padrão 80 no `email` |
| `enabled_at` | `timestamptz` nulo | |

No schema `private`, fora da API; o dono liga o e-mail por `private.set_notification_channel`.

### Fila `pgmq` `agenda_openings`

Mensagem: `{ "establishment_id", "local_date" (ou nulo = todos os dias do horizonte),
"reason" }`. Escrita por triggers (research R16), lida pela tarefa do minuto, arquivada
depois de processada. Fica no schema `pgmq`, fora da API.

## Índices

| Tabela | Índice | Para |
|---|---|---|
| `agenda_blocks` | o da exclusão (GiST em `agenda_owner_id`, `period`, onde ativo) | conflito e cálculo dos horários livres |
| `agenda_blocks` | (`establishment_id`, `staff_member_id`, `lower(period)`) | agenda do salão |
| `agenda_blocks` | (`appointment_id`); único parcial em `time_off_id` onde ativo | trocar e liberar |
| `appointments` | (`establishment_id`, `starts_at`); (`client_profile_id`, `starts_at`) | agenda do salão; Agendamentos |
| `appointments` | (`status`, `ends_at`) onde aberto | fechamento automático |
| `appointments` | único (`client_profile_id`, `request_id`) | pedido repetido |
| `appointment_items` | (`appointment_id`, `position`) único; (`staff_member_id`, `starts_at`) | detalhe; agenda da profissional |
| `clients` | único (`establishment_id`, `profile_id`) | ficha |
| `waitlist_entries` | único parcial (`client_profile_id`, `establishment_id`, `local_date`) onde ativa; (`establishment_id`, `local_date`) onde ativa | entrar; rodada de vagas |
| `notifications` | (`recipient_profile_id`, `delivered_at` decrescente) onde entregue; (`status`, `deliver_at`) onde agendado; único `dedupe_key` | lista; tarefa do minuto |
| `notification_deliveries` | (`status`, `next_attempt_at`) | `claim_notification_deliveries` |

## Máquina de situações

```mermaid
stateDiagram-v2
  [*] --> confirmed: book_appointment (horário livre, sem aprovação)
  confirmed --> attendance_confirmed: confirm_attendance (de 24 h antes até o início)
  confirmed --> confirmed: reschedule_appointment
  attendance_confirmed --> confirmed: reschedule_appointment
  confirmed --> cancelled_by_client: cliente, ou sistema na exclusão da conta (antes do início)
  attendance_confirmed --> cancelled_by_client
  confirmed --> cancelled_by_establishment: dona, gerência, profissional do horário, ou encerramento (antes do início)
  attendance_confirmed --> cancelled_by_establishment
  confirmed --> completed: equipe a partir do início, ou sistema (Q4)
  attendance_confirmed --> completed
  confirmed --> no_show: equipe depois do início + tolerância
  attendance_confirmed --> no_show
  completed --> no_show: dona ou gerência, até 7 dias depois do início
  no_show --> completed: dona ou gerência, até 7 dias depois do início
```

| De | Para | Quem | Quando | Libera a agenda | Histórico |
|---|---|---|---|---|---|
| (novo) | `confirmed` | cliente | horário livre (FR-013) | | `appointment.created` |
| `confirmed` | `attendance_confirmed` | cliente | de início − 24 h até o início | | `appointment.status_changed` |
| `confirmed`, `attendance_confirmed` | `confirmed` (horário novo) | cliente | antes do início; fora do prazo uma vez | o antigo | `appointment.rescheduled` |
| `confirmed`, `attendance_confirmed` | `cancelled_by_client` | cliente; sistema (`account_deleted`) | antes do início | sim | `appointment.status_changed` |
| `confirmed`, `attendance_confirmed` | `cancelled_by_establishment` | dona, gerência, profissional do horário; dona ao encerrar (`establishment_closed`) | antes do início, com motivo | sim | `appointment.status_changed` |
| `confirmed`, `attendance_confirmed` | `completed` | dona, gerência, profissional do horário; sistema (Q4) | a partir do início | não | `appointment.status_changed` |
| `confirmed`, `attendance_confirmed` | `no_show` | dona, gerência, profissional do horário | depois do início + tolerância congelada | sim | `appointment.status_changed` |
| `completed` | `no_show` | dona, gerência | até 7 dias depois do início | sim | `appointment.status_changed` |
| `no_show` | `completed` | dona, gerência | até 7 dias depois do início | não (os blocos já saíram; a correção não volta a ocupar) | `appointment.status_changed` |

Qualquer outro par: `invalid_status_transition` (trigger). A situação que a cliente vê
(`display_status`) acrescenta `awaiting_close` ("a confirmar pelo salão") quando a
situação é `confirmed` ou `attendance_confirmed` e o fim já passou.

## Cálculo dos horários livres

Detalhado em [research.md](research.md#r4-cálculo-dos-horários-livres). Funções:

| Função (`private`) | Faz |
|---|---|
| `resolve_booking_lines(salão, p_lines)` | confere as linhas e devolve duração, preço, modo, limpeza e elegíveis de cada uma |
| `local_instant(dia, hora, fuso)` | hora local → instante; nulo se não existe; a primeira se repete |
| `open_ranges(salão, dia)` | faixas do horário de funcionamento do dia, se o dia abre (fechamento, feriado) |
| `work_ranges(profissional, dia)` | faixas da jornada do dia, em instantes |
| `compute_slots(salão, linhas, de, até, p_now, sem_agendamento)` | os inícios livres e quem atende cada linha |
| `day_levels(salão, linhas, ano, mês, p_now)` | situação de cada dia do mês |
| `nearest_slots(salão, linhas, perto_de, limite, p_now)` | os mais próximos |
| `assign_staff(...)` | a menos ocupada no dia, empate pela ordem da equipe (research R5) |
| `next_free_slot_for_staff(profissional, p_now)`, `next_free_slot_for_establishment(salão, p_now)`, `has_free_slot_on(salão, dia, p_now)` | próximo horário e filtros (research R19) |

## Avisos: tipo, quem recebe e quando

Hora sempre no fuso do salão; "silêncio" = 21h às 8h; "mesmo dia" = o dia local do horário
é o dia local do envio. A lista do app sempre recebe; e-mail só quando o canal estiver
ligado e houver endereço.

| `notification_kind` | Para | Nasce quando | Sai | Conteúdo mínimo |
|---|---|---|---|---|
| `appointment_confirmed` | cliente | agendamento criado | na hora (resposta à ação dela) | salão, serviços, dia e hora, profissional |
| `appointment_reminder` | cliente | criado, remarcado ou antecedência trocada | regra da Q8 e silêncio (research R15) | salão, serviços, dia e hora, endereço completo, "Você vem?" enquanto a presença não foi confirmada |
| `appointment_cancelled_by_establishment` | cliente | o salão cancelou ou encerrou | na hora se for do mesmo dia; senão, fora do silêncio | "O <salão> cancelou o seu horário de <dia>", link discreto do WhatsApp do salão e o convite para marcar de novo; nunca o motivo interno |
| `waitlist_opening` | cliente | a rodada achou vaga nova para a entrada | na hora se for do mesmo dia; senão, fora do silêncio | "Abriu uma vaga no <salão>, <dia>, <período>. Quem confirmar primeiro fica com ela."; o pedido para abrir o agendamento |
| `establishment_new_appointment` | salão | agendamento criado | na hora | serviços, dia e hora, profissional; sem o nome da cliente (P9) |
| `establishment_appointment_cancelled` | salão | a cliente cancelou ou a conta foi excluída | na hora | o mesmo, com "fora do prazo" quando for o caso |
| `establishment_appointment_rescheduled` | salão | a cliente remarcou | na hora | dia e hora antigos e novos, com "fora do prazo" quando for o caso |
| `establishment_unclosed_summary` | salão | 21h, se ficou algo sem fechar | 21h no fuso do salão | quantos e de quais dias; "serão concluídos sozinhos à meia-noite de <dia>" |

Sem aviso: falta marcada (a cliente vê em Anteriores), presença confirmada (o salão vê na
agenda), salão suspenso (R20). O salão não tem lista de avisos no app: vê a agenda ao vivo
e, quando o canal existir, recebe e-mail no contato do salão (`establishments_private`).

## Triggers

| Tabela | Trigger | Faz |
|---|---|---|
| `establishments` (001) | `after insert` | cria as regras da agenda |
| `staff_members` (004) | `after update of profile_id` | re-chaveia os blocos futuros (R1) |
| `staff_members` (004) | `after update of active` (desativado) | as folgas e os bloqueios que não aconteceram deixam de valer (FR-058) |
| `establishments` (001) | `before update of status` (para `closed`) | as folgas e os bloqueios que não aconteceram deixam de valer (FR-060) |
| ausências (004) | `after insert, update, delete` | mantém o `time_off` e recusa por cima de agendamento (Q5) |
| `agenda_blocks` | `before insert, update` | dono da agenda, guarda de salão encerrado, regras do bloco, cadastro desativado (`staff_inactive`) |
| `agenda_blocks` | `after insert, update` | histórico (`block`), sinal ao vivo (R13), vaga aberta para a fila (R16) |
| `appointments` | `before update` | máquina de situações e colunas congeladas |
| `appointments` | `after insert, update` | histórico, avisos e lembretes (R14, R15), sinal ao vivo |
| `waitlist_entries` | `after insert, update` | conferência de vaga na hora (FR-044), sinal ao vivo |
| `notifications` | `after update of status, read_at` | sinal ao vivo para o ponto no sino |
| `establishment_booking_rules` | `after update` | histórico |
| `profiles` (001, 003) | `after update of deleted_at` | o que a exclusão da conta faz na agenda (R20) |
| tabelas da 004 (jornada, horário, fechamentos, feriados, profissional, serviço, quem faz o quê) | `after insert, update, delete` | vaga possivelmente aberta para a fila (R16) |

## Tarefas agendadas (`pg_cron`)

| Nome | Quando | O que faz |
|---|---|---|
| `agenda-deliver-notifications` | a cada minuto | entrega os avisos vencidos na lista do app, cria os envios dos canais ligados, manda o sinal e, se há envio pendente, acorda a `dispatch-notifications` por `pg_net` |
| `agenda-waitlist-openings` | a cada minuto | lê a fila `agenda_openings` e faz a rodada de vagas (R16) |
| `agenda-auto-close` | de hora em hora, no minuto 7 | fechamento automático (Q4) e, nos salões em que são 21h, o aviso do que ficou sem fechar |
| `agenda-purge-deliveries` | todo dia, 04:23 UTC | apaga envios com mais de 90 dias |

Cada tarefa usa `pg_try_advisory_lock` para nunca rodar duas vezes ao mesmo tempo, e recebe
`p_now` (padrão `now()`) para os testes.

## O que a exclusão da conta e o encerramento fazem

| Dado | Conta excluída (spec 003, FR-064) | Salão encerrado (Q6, NEG-08) |
|---|---|---|
| horário que não começou | `cancelled_by_client`, motivo `account_deleted`, salão avisado | `cancelled_by_establishment`, motivo `establishment_closed`, cliente avisada |
| horário que começou e está aberto | fica para o salão fechar | concluído pela regra da Q4, condição `system` |
| atendimentos feitos | ficam, sem nome e sem contato (a ficha liga ao perfil anônimo) | ficam, somente leitura |
| recado | apagado de todos os agendamentos dela | fica (somente leitura) |
| lista de espera | `removed` | `removed` |
| avisos agendados | os dela são apagados | os do salão agendados são cancelados, menos os de cancelamento, que saem |
| ficha no salão | fica, anônima | fica, somente leitura |
| preferência de lembrete | apagada | não muda |
| folgas e bloqueios do salão | não mudam | os que não começaram deixam de valer; os começados terminam no encerramento (FR-060) |

> **Nota (03/12/2026, achado F7):** os "motivos" `account_deleted` e `establishment_closed`
> desta tabela não são valores de `cancel_reason` (que só guarda os quatro motivos da
> cliente): ficam no `reason` do registro do histórico (`audit_log`), e a coluna
> `cancellation_reason` do agendamento fica vazia nesses casos.
| resumo da CLI-64 | conta os horários futuros (`private.count_upcoming_appointments`) | |
| cópia dos dados | agendamentos, lista de espera e avisos (`private.export_agenda_data`) | |
