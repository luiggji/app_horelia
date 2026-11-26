# Contrato: funções do banco para o app da cliente

Funções em `public` que o app da cliente chama. São a única forma de calcular horários,
marcar, remarcar, cancelar, confirmar presença, entrar e sair da lista de espera e ler os
próprios agendamentos e avisos (princípio II; `CLAUDE.md`, seção 7, regra 3).

## Regras comuns

- `SECURITY DEFINER`, `SET search_path = ''`, nomes qualificados (`public.tabela`).
- `GRANT EXECUTE` para `authenticated`; as três de horários livres também para `anon`
  (convidada, FR-010). Nenhuma para `service_role`, menos as duas de envio
  ([avisos-e-tarefas.md](avisos-e-tarefas.md)).
- Ordem dentro de cada função, como na spec 001: logada (senão `42501`), o registro existe
  e é dela (senão `P0002`, sem dizer se existe de outra pessoa, FR-062), a regra (senão
  `P0001` com o código), a mudança com `private.set_audit_context('client', motivo)`.
- O cálculo fica em `private.*` com `p_now`; a função pública passa `now()` (research R4).
- Datas de calendário (`date`) são do fuso do salão; instantes (`timestamptz`) em UTC.
- O `guard_request` da spec 003 recusa `account_deleted` antes de qualquer uma.
- Leituras devolvem `jsonb` no formato da tela; o app mapeia por DTO `freezed`.

## Formato dos serviços (`p_lines`)

```json
[
  { "service_id": "uuid", "variant_id": "uuid ou null", "addon_ids": ["uuid"], "staff_member_id": "uuid ou null" }
]
```

- De 1 a 5 linhas, na ordem em que acontecem; `staff_member_id` nulo = "sem preferência".
- É o `BookingDraft.lines` da spec 002: `ServiceChoice.service.id`, `optionId`, `addOnIds`
  e `BookingLine.professional?.id`.

## Códigos de recusa (`P0001`)

| Código | Quando | O que a tela mostra |
|---|---|---|
| `slot_unavailable` | o horário não está mais livre, ficou perto demais ou passou do horizonte (FR-021, FR-068); também o `23P01` da exclusão | CLI-37 com os mais próximos |
| `establishment_unavailable` | salão não aprovado (rascunho, análise, suspenso, encerrado) | aviso DS-06 com saída para o Início |
| `profile_incomplete` | conta sem cadastro completo (spec 003, FR-019; alinhar o nome com a 003) | leva ao cadastro e volta |
| `booking_limit_reached` | já tem o limite de horários futuros no salão; `detail` traz o limite | aviso DS-06 |
| `client_overlap` | outro horário dela ao mesmo tempo, em qualquer salão | aviso DS-06 com o link para o outro horário |
| `note_too_long` | recado com mais de 300 caracteres | campo com o erro, texto mantido |
| `service_unavailable` | um serviço saiu do ar enquanto ela escolhia | volta ao passo do serviço (regra 14) |
| `professional_unavailable` | a profissional escolhida não está mais ativa ou não faz mais o serviço | volta ao passo "Com quem?" |
| `invalid_service_choice` | opção faltando ou de outro serviço, adicional de outro serviço, mais de 5 serviços | erro do servidor (não acontece pelo app) |
| `no_preference_disabled` | "sem preferência" num salão que desligou | volta ao passo "Com quem?" |
| `cancel_notice_passed` | cancelar fora do prazo sem `p_accept_late` | CLI-42 fora do prazo |
| `reschedule_notice_passed` | remarcar fora do prazo sem `p_accept_late` | o aviso "Faltam menos de 24 h..." |
| `late_reschedule_used` | já remarcou uma vez fora do prazo e o horário novo também está no prazo | "Remarcar" some; só cancelar |
| `invalid_appointment_status` | a situação não permite (começou, cancelado, fechado; link antigo, regra 15) | estado claro no detalhe |
| `attendance_not_open` | presença pedida antes das 24 h | não acontece pelo app (o botão só aparece com o pedido aberto) |
| `waitlist_date_invalid` | dia passado, além do horizonte ou com o salão fechado | aviso DS-06 |
| `waitlist_periods_required` | nenhum período | erro no passo (já existe no app como `ValidationFailure`) |
| `reviews_unavailable` | `review()` antes da spec de avaliações | "Em breve" (o app nem chama) |

Os códigos novos entram em `ConflictCodes` (`horelia_core`) ou em `AppointmentConflicts`
(feature), conforme quem usa ([app.md](app.md)).

## Horários livres (convidada e cliente)

### `get_availability_month(p_establishment_id uuid, p_lines jsonb, p_year int, p_month int) returns jsonb`

- **Faz**: a situação de cada dia do mês (FR-006, research R4).
- **Retorno**:
  ```json
  { "year": 2026, "month": 11, "today": "2026-11-23", "has_previous": false, "has_next": true,
    "days": [ { "date": "2026-11-23", "level": "few" } ] }
  ```
  `level`: `available`, `few`, `full`, `closed`.
- **Erros**: `establishment_unavailable`, códigos de linha.
- **App**: `AvailabilityRepository.daysWithSlots`.

### `get_available_slots(p_establishment_id uuid, p_lines jsonb, p_date date) returns jsonb`

- **Retorno**: `{ "date": "2026-11-27", "slots": ["2026-11-27T12:00:00Z", ...] }`, em
  ordem; vazio no dia lotado ou fechado. Nada sobre quem marcou ou por que está ocupado.
- **App**: `slots(draft, day)`; os períodos (manhã, tarde, noite) o app agrupa pela hora
  local, como já faz.

### `get_nearest_slots(p_establishment_id uuid, p_lines jsonb, p_around timestamptz, p_limit int default 3) returns jsonb`

- **Retorno**: `{ "slots": [...] }`, até `p_limit` (no máximo 3), em ordem de hora; nunca
  `p_around`.
- **App**: `nearestSlots(draft, around)` (CLI-32, CLI-37).

## Marcar

### `book_appointment(p_establishment_id uuid, p_lines jsonb, p_starts_at timestamptz, p_request_id uuid, p_note text default null, p_waitlist_entry_id uuid default null) returns jsonb`

- **Quem**: cliente logada com cadastro completo (FR-012).
- **Faz** (research R6): trava pela conta; pedido repetido devolve o mesmo agendamento;
  confere salão, linhas, horário, limite, sobreposição e recado; "sem preferência" pela
  regra do R5, tentando a próxima se a escolhida perder o horário; cria a ficha no
  primeiro agendamento; grava agendamento, serviços e blocos; congela as regras; marca como
  atendida a entrada da lista de espera daquele salão e dia; a antecedência do lembrete
  vem da preferência da conta.
- **Retorno**: o agendamento no formato de `get_my_appointment`.
- **Histórico**: `appointment.created` (condição `client`).
- **Depois, por trigger**: aviso "Horário confirmado", lembrete agendado, aviso ao salão,
  sinal ao vivo para a cliente e para a agenda do salão.
- **App**: `BookingRepository.book(draft)`, com `p_request_id` guardado no repositório
  até a resposta.

## Agendamentos da cliente

### `list_my_appointments(p_scope text) returns jsonb`

- `p_scope`: `upcoming` (o que não terminou e está `confirmed` ou
  `attendance_confirmed`, mais a lista de espera ativa) ou `past` (o resto, do mais novo
  ao mais antigo, com `awaiting_close` para o que terminou sem fechar), FR-055.
- **Retorno** (`upcoming`): `{ "appointments": [Appointment], "waitlist": [WaitlistItem] }`;
  (`past`): `{ "appointments": [Appointment] }`.

### `get_my_appointment(p_appointment_id uuid) returns jsonb`

`Appointment`:

```json
{
  "id": "uuid",
  "display_status": "confirmed | attendance_confirmed | awaiting_close | completed | no_show | cancelled_by_client | cancelled_by_establishment",
  "starts_at": "...Z", "ends_at": "...Z", "timezone": "America/Sao_Paulo",
  "place": { "id": "uuid", "slug": "studio-bela-flor", "name": "...", "initials": "BF",
             "accent_color": "#B63B64", "logo_path": "...", "address_line": "rua, número · bairro",
             "whatsapp_e164": "+55...", "accepts_bookings": true },
  "services": [ { "name": "Escova", "variant_name": null, "addon_names": [], "starts_at": "...Z",
                  "duration_minutes": 45, "price_cents": 8000, "price_mode": "fixed",
                  "professional_id": "uuid", "professional_name": "Ana Paula", "image_path": "..." } ],
  "total_cents": 8000,
  "free_cancel_until": "...Z", "cancel_notice_hours": 24,
  "reminder_lead": "hours_24",
  "attendance_requested": true,
  "late_reschedule_available": true,
  "note": "texto ou null",
  "rating": null
}
```

- `address_line`: endereço completo, também de quem atende em casa, porque ela agendou
  (FR-047 da 004).
- `accepts_bookings` falso no salão suspenso ou encerrado: o app esconde "Remarcar" (R20).
- `attendance_requested`: situação `confirmed` e agora ≥ início − 24 h (Q3).
- `rating`: nulo até a spec de avaliações.
- **Erros**: `not_found` (não existe ou é de outra pessoa).

`WaitlistItem`: `{ "id", "place_name", "service_name" (os nomes juntos com " e "),
"local_date", "periods": ["morning"], "professional_name" (ou null) }`.

### `cancel_appointment(p_appointment_id uuid, p_reason public.cancel_reason default null, p_accept_late boolean default false) returns jsonb`

- **Faz**: antes do início; fora do prazo só com `p_accept_late` e marca `cancelled_late`
  (FR-035, sem punição); libera os blocos; o mesmo pedido de novo devolve o estado.
- **Histórico**: `appointment.status_changed`, com o motivo dela.
- **Depois, por trigger**: lembrete cancelado, salão avisado, vaga para a fila, sinais.
- **Erros**: `cancel_notice_passed`, `invalid_appointment_status`.

### `get_reschedule_month(p_appointment_id uuid, p_year int, p_month int) returns jsonb` e `get_reschedule_slots(p_appointment_id uuid, p_date date) returns jsonb`

- Os mesmos formatos das funções de horários livres, com os serviços e as profissionais do
  agendamento e sem os blocos dele (R7).
- **Erros**: `invalid_appointment_status`, `late_reschedule_used`,
  `establishment_unavailable`.

### `reschedule_appointment(p_appointment_id uuid, p_starts_at timestamptz, p_accept_late boolean default false) returns jsonb`

- **Faz** (R7): troca os blocos na mesma transação; fora do prazo uma vez, com
  `p_accept_late`; volta a `confirmed`; prazo do horário novo; idempotente para o mesmo
  início.
- **Histórico**: `appointment.rescheduled`.
- **Erros**: `slot_unavailable` (continua no horário antigo), `client_overlap`,
  `reschedule_notice_passed`, `late_reschedule_used`, `invalid_appointment_status`,
  `establishment_unavailable`.

### `confirm_attendance(p_appointment_id uuid) returns jsonb`

- **Faz**: `confirmed` → `attendance_confirmed` com o pedido aberto e antes do início; já
  confirmada devolve o estado sem erro (US-049).
- **Erros**: `attendance_not_open`, `invalid_appointment_status`.

### `set_appointment_reminder(p_appointment_id uuid, p_lead public.reminder_lead) returns jsonb`

- **Faz**: troca a antecedência de um agendamento ainda por vir; o lembrete é refeito
  (FR-045).
- **Histórico**: `appointment.reminder_changed`.

## Lista de espera

### `join_waitlist(p_establishment_id uuid, p_lines jsonb, p_dates date[], p_periods public.day_period[]) returns jsonb`

- **Quem**: cliente logada com cadastro completo; salão `approved` (FR-059).
- **Faz** (R16): uma entrada por dia; o mesmo dia de novo atualiza; confere vaga na hora.
- **Retorno**: `{ "entries": [WaitlistItem] }`.
- **Erros**: `establishment_unavailable`, `waitlist_date_invalid`,
  `waitlist_periods_required`, códigos de linha.

### `leave_waitlist(p_entry_id uuid) returns void`

- **Faz**: `active` → `left`. Sair de uma entrada que já saiu ou venceu não é erro.
- **Erros**: `not_found`.

### `get_waitlist_offer(p_notification_id uuid) returns jsonb`

- **Faz**: devolve o pedido da vaga avisada (`slug`, linhas e dia) para o app abrir o
  agendamento já no dia (CLI-51, "Quero a vaga"); se a entrada venceu ou saiu, devolve
  `{ "status": "expired" }` e o app mostra o estado claro (regra 15).

## Avisos e preferência

| Função | Faz |
|---|---|
| `list_my_notifications(p_limit int default 50, p_before timestamptz default null) returns jsonb` | os avisos entregues, do mais novo ao mais antigo: `id`, `kind`, `title`, `body`, `delivered_at`, `timezone`, `read`, `place_slug`, `appointment_id`, `has_offer` |
| `count_my_unread_notifications() returns int` | o ponto no sino |
| `mark_notification_read(p_notification_id uuid) returns void` | idempotente |
| `mark_all_notifications_read() returns void` | idempotente |
| `get_notification_preferences() returns jsonb` | `{ "reminder_lead": "hours_24" }` (padrão quando não há linha) |
| `save_notification_preferences(p_reminder_lead public.reminder_lead) returns jsonb` | grava a antecedência padrão (CLI-62) |
| `get_notification_channels() returns jsonb` | `{ "in_app": true, "email": false, "whatsapp": false, "push": false }` (research R18) |

## Fora da API (só para o dono, no SQL Editor)

| Função | Faz |
|---|---|
| `private.set_notification_channel(p_channel text, p_enabled boolean, p_daily_cap int default null)` | liga ou desliga um canal |
| `private.attendance_metrics_all(p_year int, p_month int)` | as métricas do SC-011 de todos os salões |
| `private.agenda_consistency_report(p_week_start date)` | as diferenças do SC-012 (o esperado é nenhuma) |

## Notas da implementação do banco (frente 37, 26/11/2026)

Mudanças **aditivas**: nenhuma assinatura nem chave existente mudou.

- `book_appointment`: a ordem é `(p_establishment_id, p_lines, p_starts_at, p_request_id,
  p_note, p_waitlist_entry_id)`, como acima; chamar por nome. Sem `p_request_id`, recusa com
  `invalid_request`.
- Instantes saem no formato do Postgres (`2026-11-27T12:00:00+00:00`), sempre em UTC.
- `get_waitlist_offer`: com a entrada viva, devolve `{ "status": "open", "entry_id",
  "establishment_id", "slug", "timezone", "lines", "date", "local_date", "periods" }`
  (`date` = `local_date`, o dia no fuso do salão; `lines` no formato de `p_lines`); vencida ou
  fora, `{ "status": "expired" }`.
- `timezone` (fuso IANA do salão) também em `get_availability_month`, `get_available_slots`,
  `get_nearest_slots`, `get_reschedule_month`, `get_reschedule_slots` e em cada
  `WaitlistItem`. O app nunca supõe São Paulo.
- `client_overlap`: o `detail` é o id do outro agendamento **dela** (nunca de outra
  pessoa). `booking_limit_reached`: o `detail` é o limite, um inteiro (`"3"`).
- `confirm_attendance`, `cancel_appointment`, `reschedule_appointment` e
  `set_appointment_reminder` devolvem o agendamento mudado no formato de
  `get_my_appointment`.
- Sem sessão: `42501` (`forbidden`). Agendamento, entrada ou aviso que não existe ou é de
  outra pessoa: código `P0002` com a mensagem `not_found`, igual nos dois casos (como o
  contrato manda, "Regras comuns"); o app reconhece pela mensagem.
- `join_waitlist` guarda o pedido já conferido, só com as quatro chaves de `p_lines`.
- `list_my_appointments` com `p_scope` fora de `upcoming` e `past`: `invalid_scope`.
- `set_appointment_reminder` e `save_notification_preferences` sem antecedência:
  `invalid_reminder_lead`.
- `get_availability_month` com ano ou mês inválido: `invalid_period`. Dias passados e além do
  horizonte vêm como `closed`.
- Leituras públicas da 004 (M13): `get_public_place` ganha `accepts_no_preference`;
  `suggest_public_search` ganha `places_with_slot_today` (até 3 salões perto com horário
  livre ainda hoje, mesmo formato de `places`). `p_when` (`today`, `tomorrow`) filtra antes
  da contagem e das páginas.
