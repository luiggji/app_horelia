# Contrato: funções do banco para a agenda do salão (Horélia Negócios)

Funções em `public` que a agenda do salão na web chama (Q1). As regras comuns são as de
[rpc-cliente.md](rpc-cliente.md#regras-comuns), com uma diferença: o papel é sempre
conferido **no salão do registro**, nunca "em algum salão" (spec 001), e a condição gravada
no histórico é o papel de quem age (`owner`, `manager`, `professional`).

A ordem entre `not_found` e `forbidden` segue a da spec 001 até a decisão pendente da F8
dela (tasks da 001, T063); os ids são `uuid` aleatórios, então a diferença não deixa
adivinhar registros de outro salão.

"Profissional do horário" = a pessoa ligada (spec 004) a uma profissional que atende pelo
menos um dos serviços do agendamento (pergunta P10). "Profissional dela" = o registro de
`staff_members` ligado à conta de quem chama, naquele salão, com vínculo ativo.

## Códigos de recusa (`P0001`), além dos da cliente

| Código | Quando |
|---|---|
| `reason_required` | cancelar sem motivo (já existe na spec 001) |
| `reason_too_long` | motivo ou recado com mais de 300 caracteres |
| `agenda_conflict` | bloqueio, folga ou ligação de conta por cima de compromisso ativo; `detail` traz a lista `[{ "starts_at", "ends_at", "kind" }]`, sem nome de cliente quando o compromisso é de outro salão |
| `block_in_past` | bloqueio que começa antes de agora |
| `staff_inactive` | bloqueio ou folga num cadastro desativado (FR-058); reativado, volta a aceitar |
| `invalid_period` | fim antes do início, ou bloqueio com mais de 24 h |
| `appointment_not_started` | concluir antes do início |
| `no_show_too_early` | faltou antes do início mais a tolerância |
| `correction_window_passed` | corrigir mais de 7 dias depois do início |
| `invalid_status_transition` | par fora da tabela (trigger) |
| `invalid_appointment_status` | cancelar o que já começou, fechar o cancelado |

## Entrar e escolher o salão (NEG-01, NEG-02)

### `list_my_establishments() returns jsonb`

- **Quem**: qualquer conta logada.
- **Faz**: os salões em que ela tem vínculo ativo, com nome, situação, papel e se ela é
  profissional ali; os encerrados aparecem como somente leitura. Mais os convites pendentes
  para o e-mail confirmado dela (pergunta P7), com o nome do salão e o papel.
- **Retorno**: `{ "establishments": [{ "id", "name", "status", "role", "staff_member_id" }],
  "invitations": [{ "id", "establishment_name", "role", "expires_at" }] }`.
- Aceitar o convite usa `accept_invitation` da spec 001, sem mudança.

## Agenda (NEG-03)

### `get_salon_agenda(p_establishment_id uuid, p_from date, p_days int default 1, p_staff_member_id uuid default null) returns jsonb`

- **Quem**: dona e gerência (todas as profissionais, ou a escolhida); profissional (só a
  dela, PER-07; `p_staff_member_id` de outra é `forbidden`).
- **Faz**: `p_days` de 1 (dia) ou 7 (semana), a partir de `p_from`, no fuso do salão.
- **Retorno**:
  ```json
  {
    "establishment": { "id", "name", "timezone", "status" },
    "viewer": { "role": "owner | manager | professional", "staff_member_id": "uuid ou null" },
    "staff": [ { "id", "display_name", "active", "sort_order", "photo_path" } ],
    "days": [ { "date": "2026-11-27", "open": true,
                "work": [ { "staff_member_id", "starts_at", "ends_at" } ] } ],
    "entries": [
      { "type": "appointment", "appointment_id", "item_id", "staff_member_id",
        "starts_at", "ends_at", "service_name", "variant_name", "addon_names",
        "client": { "name": "Maria Souza", "whatsapp_e164": "+55..." },
        "status": "confirmed", "attendance": "confirmed | no_answer | not_requested",
        "note": "texto ou null",
        "flags": ["late_cancel", "late_reschedule", "outside_schedule", "staff_inactive",
                  "service_unavailable", "auto_closed", "unclosed", "account_deleted"] },
      { "type": "buffer", "appointment_id", "staff_member_id", "starts_at", "ends_at" },
      { "type": "block", "block_id", "staff_member_id", "starts_at", "ends_at", "note" },
      { "type": "time_off", "staff_member_id", "starts_at", "ends_at", "label": "Folga" },
      { "type": "busy_elsewhere", "staff_member_id", "starts_at", "ends_at" }
    ],
    "unclosed": [ { "appointment_id", "starts_at", "staff_member_ids": [] } ]
  }
  ```
- **O que cada um vê** (FR-023, FR-028, Q7, CHK005):
  - dona e gerência: tudo do salão; a profissional: só as entradas dela e o cabeçalho dos
    agendamentos em que ela atende, nunca os serviços das colegas;
  - da cliente: só o nome e o WhatsApp atuais da conta (nulos e `account_deleted` quando a
    conta foi excluída), os serviços, o recado e a situação; nunca e-mail, outros salões,
    favoritos ou avaliações;
  - de outro salão da mesma profissional: só `busy_elsewhere`, sem serviço, cliente,
    recado nem nome do outro salão;
  - cancelados do período aparecem com a marca (`late_cancel` quando fora do prazo).
- `outside_schedule`, `staff_inactive` e `service_unavailable` são calculados na hora
  (Q5): o horário marcado vale, e o salão decide.
- A spec 009 soma `staff_service_removed`: horário confirmado de uma profissional que não faz mais o serviço daquele item.

### `get_salon_appointment(p_appointment_id uuid) returns jsonb` (NEG-04)

- **Quem**: dona, gerência, profissional do horário.
- **Retorno**: o cabeçalho (cliente, situação, presença, recado, motivo da cliente, marcas,
  regras congeladas), os serviços (a profissional vê só os dela), o **histórico** deste
  agendamento lido do `audit_log` (quando, quem, em que papel, de qual situação para qual,
  motivo) e as ações permitidas agora, calculadas no servidor (regra 17):
  `{ "can_cancel", "can_complete", "can_mark_no_show", "can_correct" }`.

## Ações

### `block_agenda_time(p_establishment_id uuid, p_staff_member_id uuid, p_starts_at timestamptz, p_ends_at timestamptz, p_note text default null) returns uuid`

- **Quem**: dona e gerência para qualquer profissional; a profissional só para a dela
  (FR-024).
- **Faz**: bloco `block` com o recado. Some dos horários livres na hora.
- **Histórico**: `agenda_block.created`.
- **Erros**: `agenda_conflict`, `block_in_past`, `invalid_period`, `reason_too_long`,
  `staff_inactive`, `forbidden`.

### `release_agenda_block(p_block_id uuid) returns void`

- **Quem**: os mesmos do bloqueio, para o bloco daquela profissional.
- **Faz**: `active = false`, `released_at`; a vaga vai para a fila da lista de espera
  (US-043, cenário 3). Liberar de novo não é erro.
- **Histórico**: `agenda_block.released`.

### `cancel_appointment_by_establishment(p_appointment_id uuid, p_reason text) returns jsonb`

- **Quem**: dona, gerência, profissional do horário (FR-025).
- **Faz**: antes do início, `cancelled_by_establishment`, motivo obrigatório guardado só no
  histórico; libera os blocos; o mesmo pedido de novo devolve o estado.
- **Depois, por trigger**: aviso neutro à cliente, lembrete cancelado, vaga para a fila,
  sinais.
- **Erros**: `reason_required`, `reason_too_long`, `invalid_appointment_status`.

### `close_appointment(p_appointment_id uuid, p_outcome public.close_outcome) returns jsonb`

- **Quem e quando**: tabela do [research.md](../research.md#r8-cancelar-presença-e-fechamento-quem-pode-e-quando)
  e da [máquina de situações](../data-model.md#máquina-de-situações).
- **Faz**: concluído ou faltou; sobre um fechado, a correção (dona e gerência, 7 dias).
  Faltou libera os blocos.
- **Erros**: `appointment_not_started`, `no_show_too_early`, `correction_window_passed`,
  `invalid_status_transition`, `forbidden`.

### `update_booking_rules(p_establishment_id uuid, p_rules jsonb) returns jsonb`

- **Quem**: a dona; o admin no beta, enquanto não há tela (pergunta P3), com a condição
  `platform_admin` no histórico.
- **Faz**: muda as chaves enviadas (`min_advance_minutes`, `horizon_days`,
  `slot_step_minutes`, `free_cancel_hours`, `late_tolerance_minutes`,
  `max_future_bookings_per_client`, `no_preference_enabled`), dentro dos limites do
  [data-model.md](../data-model.md#establishment_booking_rules-regras-da-agenda-est-06).
- **Histórico**: `booking_rules.updated` (antes e depois).
- **Erros**: `invalid_booking_rule` (com a chave no `detail`).

### `get_attendance_metrics(p_establishment_id uuid, p_year int, p_month int) returns jsonb`

- **Quem**: a dona e o admin (SC-011).
- **Retorno**: `{ "booked", "completed", "no_show", "cancelled_by_client",
  "cancelled_late", "cancelled_by_establishment", "no_show_rate", "late_cancel_rate" }`.

## Sem tela nesta spec

Ficam para a spec do Negócios (Q1): encaixar uma cliente com ficha, remarcar pelo salão,
passar o horário para outra profissional, editar regras, jornadas e catálogo, comanda e
caixa, lista de espera vista pelo salão.

## Notas da implementação do banco (frente 37, 26/11/2026)

Formas finais, alinhadas com a frente 39 (Negócios web). Chaves acrescentadas às do
contrato acima; nada foi tirado.

- `list_my_establishments`: cada salão `{ id, name, status, accent_color, logo_path, city,
  role, read_only, staff_member_id }`; convites `{ id, establishment_name, role, expires_at }`.
- `get_salon_agenda`: `establishment` ganha `accent_color`, `logo_path` e `city`; cada item de
  `unclosed` ganha `client_name` e `service_name` (os serviços juntos com " e "; a
  profissional vê só os dela). `p_days` fora de 1 e 7: `invalid_period`; `p_staff_member_id`
  de outro salão: `not_found`.
- `get_salon_appointment` (e a resposta de `cancel_appointment_by_establishment` e de
  `close_appointment`):
  ```json
  { "appointment": { "id", "establishment_id", "timezone", "starts_at", "ends_at", "status",
                     "attendance", "note", "client_reason", "flags": [],
                     "client": { "name", "whatsapp_e164" } },
    "items": [ { "id", "service_name", "variant_name", "addon_names", "staff_member_id",
                 "staff_display_name", "starts_at", "ends_at", "buffer_minutes" } ],
    "history": [ { "at", "actor_role", "actor_name", "action", "from_status", "to_status",
                   "late", "reason" } ],
    "actions": { "can_cancel", "can_complete", "can_mark_no_show", "can_correct" } }
  ```
  `client_reason` é o motivo que a cliente escolheu ao cancelar. `action` usa os nomes que o
  Horélia Negócios mapeia: `appointment.booked`, `appointment.rescheduled`,
  `appointment.attendance_confirmed`, `appointment.cancelled_by_client`,
  `appointment.cancelled_by_establishment`, `appointment.completed`, `appointment.no_show`,
  `appointment.corrected` (troca entre `completed` e `no_show`) e
  `appointment.reminder_changed` (o app mostra como "outro"). `actor_name` só para dona,
  gerência e profissional. A profissional vê em `items` só os serviços dela.
- `get_salon_agenda`, entradas: `appointment` (com `appointment_id`, `item_id`,
  `service_name`, `variant_name`, `addon_names`, `client`, `status`, `attendance`, `note`,
  `flags`), `buffer` (`appointment_id`), `block` (`block_id`, `note`), `time_off` (`kind`:
  `day_off`, `vacation`, `block` ou outro; e `label`) e `busy_elsewhere` (só o horário). Todas
  com `staff_member_id`, `starts_at` e `ends_at`.
- `agenda_conflict`: cada item do `detail` é `{ starts_at, ends_at, kind }` e, só para um
  atendimento do mesmo salão e para quem pode vê-lo (dona, gerência ou a profissional do
  horário), `client_name`. De outro salão, nunca.
- `close_appointment` num agendamento cancelado: `invalid_appointment_status`; repetir o
  mesmo resultado devolve o estado. `cancel_appointment_by_establishment` repetido devolve
  o estado, sem exigir o motivo de novo.
- `block_agenda_time` com fim antes do início: `invalid_period`.
- Tempo real: `agenda:<salão>` e `agenda:<salão>:<profissional>`, evento `agenda_changed`
  `{ dates, staff_member_ids }`.
- Fixtures do contrato: `supabase/tests/fixtures/rpc/<função>.json`, a resposta real no seed,
  lidas pelos mappers do app em `apps/negocios/test/contract/` (como gerar:
  `supabase/README.md`).

## Tabela das funções do salão

Todas só para `authenticated` (sem sessão: `42501`). "Equipe" = dona, gerência e
profissional com vínculo ativo no salão; a profissional vê e mexe só no que é dela. Não
existe ou é de outro salão: `P0002` `not_found`.

| Assinatura | Quem chama | Devolve (chaves) |
|---|---|---|
| `list_my_establishments() returns jsonb` | qualquer conta | `{ establishments: [{ id, name, status, role, read_only, staff_member_id, accent_color, logo_path, city }], invitations: [{ id, establishment_name, role, expires_at }] }` |
| `get_salon_agenda(p_establishment_id uuid, p_from date, p_days int default 1, p_staff_member_id uuid default null) returns jsonb` | equipe | `{ establishment: { id, name, timezone, status, accent_color, logo_path, city }, viewer: { role, staff_member_id }, staff: [{ id, display_name, photo_path, sort_order, active }], days: [{ date, open, work }], entries: [entrada], unclosed: [{ appointment_id, starts_at, staff_member_ids, client_name, service_name }] }` |
| `get_salon_appointment(p_appointment_id uuid) returns jsonb` | equipe | `{ appointment: { id, establishment_id, timezone, starts_at, ends_at, status, attendance, note, client_reason, flags, client: { name, whatsapp_e164 } }, items: [{ id, service_name, variant_name, addon_names, staff_member_id, staff_display_name, starts_at, ends_at, buffer_minutes }], history: [{ at, actor_role, actor_name, action, from_status, to_status, late, reason }], actions: { can_cancel, can_complete, can_mark_no_show, can_correct } }` |
| `cancel_appointment_by_establishment(p_appointment_id uuid, p_reason text) returns jsonb` | equipe | o mesmo de `get_salon_appointment` |
| `close_appointment(p_appointment_id uuid, p_outcome public.close_outcome) returns jsonb` | equipe | o mesmo de `get_salon_appointment` |
| `block_agenda_time(p_establishment_id uuid, p_staff_member_id uuid, p_starts_at timestamptz, p_ends_at timestamptz, p_note text default null) returns uuid` | equipe | o id do bloqueio; conflito: `agenda_conflict` com `detail` `[{ starts_at, ends_at, kind, client_name? }]` |
| `release_agenda_block(p_block_id uuid) returns void` | equipe | nada |
| `update_booking_rules(p_establishment_id uuid, p_rules jsonb) returns jsonb` | dona; admin da plataforma no beta | `{ slot_step_minutes, min_advance_minutes, horizon_days, free_cancel_hours, late_tolerance_minutes, max_future_bookings_per_client, no_preference_enabled }` |
| `get_attendance_metrics(p_establishment_id uuid, p_year int, p_month int) returns jsonb` | dona; admin da plataforma | `{ booked, completed, no_show, cancelled_by_client, cancelled_by_establishment, cancelled_late, no_show_rate, late_cancel_rate }` |

## Nota da spec 008 (marcar, encaixar, remarcar e fichas, 03/12/2026)

A spec 008 recria `get_salon_agenda` e `get_salon_appointment` com as mesmas assinaturas e o
mesmo formato deste contrato, e acrescenta chaves. O detalhe está em
[Leituras da 005 que mudam](../../008-negocios-agendar-e-clientes/contracts/rpc-salao.md#leituras-da-005-que-mudam-m3-m6).

- **Agenda:** cada entrada de agendamento ganha `client_id`, `source` (`app` ou
  `establishment`) e `fit_in`; `client` passa a ser `{ name, whatsapp_e164, has_app }`, com
  nome e WhatsApp vindos da ficha, com ou sem conta. `unclosed[]` ganha `client_id`. A marca
  `outside_schedule` passa a valer também em dia fechado.
- **Detalhe:** `appointment` ganha `client_id`, `source`, `fit_in`, `booked_by_name` e
  `staff_note` (o recado interno); `actions` ganha `can_reschedule` e `can_open_record`.
  `history[]` ganha as ações de marcar, encaixar e remarcar pelo salão.
- As funções novas do salão (fichas, marcar, encaixar e remarcar) estão no
  [contrato da 008](../../008-negocios-agendar-e-clientes/contracts/rpc-salao.md) e seguem as
  regras comuns deste.
