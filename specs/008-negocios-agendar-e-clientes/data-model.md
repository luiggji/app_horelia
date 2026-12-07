# Data model: marcar pelo salão e ficha da cliente

Mudanças no banco da spec 008, por migration. Tudo em `public` com RLS; as escritas só por
funções `security definer` com `search_path = ''` (constitution II; `CLAUDE.md`, 7.3 e 7.5). As
regras e o porquê estão em [research.md](research.md); as funções, em
[contracts/rpc-salao.md](contracts/rpc-salao.md) e [contracts/rpc-cliente.md](contracts/rpc-cliente.md).

## Visão geral

```mermaid
erDiagram
  establishments ||--o{ clients : "tem"
  profiles |o--o{ clients : "com conta (opcional)"
  clients ||--o| client_notes : "observação"
  clients ||--o{ appointments : "agendamentos"
  clients |o--o| clients : "juntada em"
  clients ||--o{ client_merge_requests : "sem conta"
  clients ||--o{ client_merge_requests : "com conta"
  appointments ||--o{ appointment_items : "serviços"
  appointment_items ||--o{ agenda_blocks : "ocupa"
```

## Tipos (M1)

| Tipo | Mudança |
|---|---|
| `appointment_source` | `+ 'establishment'` |
| `notification_kind` | `+ 'appointment_booked_by_establishment'`, `+ 'appointment_rescheduled_by_establishment'`, `+ 'client_merge_request'` |
| `client_merge_status` (novo) | `'pending'`, `'accepted'`, `'declined'`, `'cancelled'` ("vencido" é calculado: `pending` com `expires_at` no passado) |
| `cancel_reason` | sem mudança; o motivo do salão é texto, como na 005; o apagamento usa o texto fixo `client_data_erased` |

## `clients` (M2): a ficha com ou sem conta

Colunas novas e mudadas:

| Coluna | Tipo | Regra |
|---|---|---|
| `profile_id` | `uuid` | **passa a aceitar nulo**: nulo = ficha sem conta ("sem app") |
| `full_name` | `text` | só sem conta; de 1 a 80 caracteres, sem espaços nas pontas |
| `phone_e164` | `text` | só sem conta; `private.is_valid_client_phone` ([R18](research.md#r18-nenhuma-dependência-nova)) |
| `created_by` | `uuid` | quem criou pelo salão; nulo na ficha que nasce pelo app |
| `erased_at`, `erased_by` | `timestamptz`, `uuid` | apagada pela dona (US-087) |
| `merged_into_client_id` | `uuid` | juntada na ficha da conta (US-086); FK composta `(establishment_id, merged_into_client_id)` para `clients (establishment_id, id)` |

Restrições:

- `clients_kind`: com conta, `full_name`, `phone_e164`, `erased_at` e `merged_into_client_id`
  nulos; sem conta e viva (`erased_at` e `merged_into_client_id` nulos), `full_name` e
  `phone_e164` preenchidos; sem conta apagada ou juntada, `full_name` e `phone_e164` nulos.
- `clients_not_merged_and_erased`: no máximo uma das duas marcas.
- `clients_unlinked_phone_key`: único `(establishment_id, phone_e164) where profile_id is null
  and phone_e164 is not null` (escolha 2).
- `clients_establishment_profile_key` (005) continua: uma ficha por conta por salão.
- Índice novo: `clients_establishment_created_idx (establishment_id, created_at)`.

Gatilhos: `clients_guard_open` e `clients_set_updated_at` (005) continuam; novo
`clients_guard_change` (só funções mudam; `profile_id` nunca muda depois de criado: a junção
move os agendamentos, não liga a ficha); novo `clients_audit` (criar, corrigir, juntar, apagar;
só os nomes dos campos mudados).

`first_booked_at` (005) passa a significar "desde quando é cliente": `now()` na criação pelo
salão, como já é no primeiro agendamento pelo app.

## `appointments` (M2): origem, quem marcou, encaixe e recado

| Coluna | Tipo | Regra |
|---|---|---|
| `client_profile_id` | `uuid` | **passa a aceitar nulo**; sempre igual a `clients.profile_id` da ficha (gatilho `appointments_match_client`) |
| `booked_by` | `uuid` | a conta de quem marcou pelo salão; sem FK |
| `fit_in` | `boolean not null default false` | marcado ou remarcado fora das regras públicas |
| `staff_note` | `text` | recado interno da equipe, até 300 caracteres; nunca em aviso, sinal, log ou cópia dos dados |

Restrições e índices:

- `appointments_source_shape`: `source = 'app'` exige `client_profile_id` e `booked_by` nulo.
  `source = 'establishment'` nasce com `booked_by` (o gatilho `appointments_match_client`
  recusa a inserção sem ele, `invalid_request`), que vai a nulo só com a exclusão daquela conta
  (regra 7.12: ponteiro para pessoa entra na exclusão).
- `appointments_staff_note_length`: até 300.
- `appointments_salon_request_key`: único `(establishment_id, booked_by, request_id) where
  source = 'establishment'` (FR-005). `appointments_request_key (client_profile_id,
  request_id)` da 005 continua para o app.
- `appointments_client_starts_idx (establishment_id, client_id, starts_at desc)`: ficha e lista.
- GRANT por colunas: o `select` de `appointments` para `authenticated` passa a listar as colunas,
  sem `staff_note`, `booked_by` e `fit_in`, porque a política `appointments_select_own` da 005 deixaria a
  cliente ler o recado interno pela Data API ([policies.md](contracts/policies.md)). Nenhum
  app lê a tabela direto (conferido em 02/12/2026: só funções).

Gatilhos:

- `appointments_match_client` (novo, `before insert or update of client_id,
  client_profile_id`): a ficha é do mesmo salão, está viva no insert (nem apagada nem
  juntada), e `client_profile_id` é igual ao `profile_id` dela.
- `appointments_guard_change` (recriado): igual ao da 005, com `is distinct from` em todas as
  colunas congeladas (`<>` deixava passar uma coluna nula); `client_id` e
  `client_profile_id` mudam só sob `horelia.client_merge = 'on'`; `cancel_notice_hours` e
  `fit_in` mudam só sob `horelia.salon_action = 'reschedule'` (resposta P2); `source` e
  `request_id` nunca mudam; `booked_by` só vai a nulo, sob `horelia.erasure`; `staff_note` só
  vai a nulo (apagamentos). A tabela de situações não muda (FR-014 já está nela:
  `attendance_confirmed > confirmed`).
- `appointment_items_guard_change` (recriado): além de `starts_at` e `ends_at`,
  `staff_member_id` e `assigned_by_system` mudam só sob `horelia.salon_action = 'reschedule'`.
- `appointments_audit` (recriado, M5 e M6): `appointment.created` passa a levar `source` e
  `fit_in`; sob `horelia.salon_action = 'reschedule'` não grava `appointment.rescheduled`
  (a função grava `appointment.rescheduled_by_establishment` com as profissionais). O texto do
  recado interno nunca vai para o histórico, só `staff_note_changed: true`.

## `client_notes` (M4): a observação do salão

| Coluna | Tipo | Regra |
|---|---|---|
| `client_id` | `uuid` PK | FK composta `(establishment_id, client_id)` para `clients` |
| `establishment_id` | `uuid not null` | |
| `body` | `text not null` | de 1 a 500 caracteres; vazio apaga a linha |
| `updated_by` | `uuid` | quem mudou por último |
| `created_at`, `updated_at` | `timestamptz` | |

RLS ligada, sem política e sem GRANT para `anon` e `authenticated`: só as funções leem e
escrevem. Gatilho `client_notes_audit`: `client.note_changed` sem o texto. Junção: a da conta
recebe a da ficha sem conta no fim, separada por uma linha em branco (o limite vale para a
edição, não para a junção).

## `client_merge_requests` (M4): o pedido de junção

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid not null` | |
| `unlinked_client_id` | `uuid not null` | a ficha sem conta; FK composta |
| `linked_client_id` | `uuid not null` | a ficha com conta; FK composta |
| `profile_id` | `uuid not null` | a conta que responde (cópia de `linked_client_id`) |
| `status` | `client_merge_status not null default 'pending'` | |
| `requested_by` | `uuid` | quem pediu; nulo depois da exclusão daquela conta |
| `requested_at`, `expires_at` | `timestamptz not null` | `expires_at = requested_at + 7 dias` |
| `responded_at` | `timestamptz` | aceite ou recusa |
| `created_at`, `updated_at` | `timestamptz` | |

Restrições: `client_merge_requests_one_open`: único `(unlinked_client_id) where status =
'pending'`; `client_merge_requests_pair` check: as duas fichas diferentes. RLS ligada, sem
política e sem GRANT. Histórico: `client.merge_requested`, `client.merge_accepted`,
`client.merge_declined`, `client.merge_cancelled`.

Estado mostrado (`private.merge_request_state(row, now)`): `pending` (antes de `expires_at`),
`expired` (`pending` depois), `accepted`, `declined`, `cancelled`. O próximo pedido do mesmo par
pode sair em `greatest(responded_at, expires_at) + 30 dias` depois de `declined` ou `expired`.

Sinal ao vivo (FR-030): o aceite manda, para cada agendamento movido, o sinal da agenda do salão
e o da conta (`private.signal_appointment`, recriada na M3), para o horário aparecer em
Próximos e sair da ficha antiga em até 5 s.

## Contextos de transação

Como o `horelia.erasure` da spec 003, valores locais à transação, ligados e desligados só
pelas funções desta spec:

| Contexto | Quem liga | O que libera |
|---|---|---|
| `horelia.salon_action = 'reschedule'` | `reschedule_appointment_by_establishment` | trocar a profissional dos serviços e `cancel_notice_hours`; cala o histórico e o aviso ao salão do gatilho da 005 |
| `horelia.client_merge = 'on'` | `answer_merge_request` (aceite) | mudar `client_id` e `client_profile_id` dos agendamentos |

## Ajudantes privados novos

| Função | Para quê |
|---|---|
| `private.is_valid_client_phone(text)` | celular brasileiro ou de outro país em E.164 |
| `private.client_contact(client_id)` | nome, WhatsApp, `has_app`, `account_deleted` para as leituras do salão ([R4](research.md#r4-um-só-ponto-de-contato-da-ficha-privateclient_contact)) |
| `private.client_record_access(client_id)` | papel de quem chama e se vê a ficha ([R16](research.md#r16-papéis-e-acesso-decididos-no-banco)) |
| `private.lock_client_record(client_id)` | a trava da cliente: a da conta, ou a da ficha ([R8](research.md#r8-pedido-repetido-e-corrida-de-quem-marca)) |
| `private.client_overlap_in_salon(...)` | outro horário dela no mesmo salão ([R9](research.md#r9-a-cliente-com-outro-horário-no-mesmo-salão)) |
| `private.salon_local_start(establishment, date, time)` | dia e hora locais para instante, recusando a hora que não existe |
| `private.outside_hours(lines, starts_at)` | as profissionais fora da jornada ou o dia fechado |
| `private.salon_book_at(...)`, `private.salon_reschedule_at(...)` | os núcleos, com `p_now` para o relógio de teste |
| `private.salon_cancel_notice_hours(rule, starts_at, now)` | o prazo de cancelamento do que o salão marca (resposta P2A): a regra quando ainda faltam as horas dela; senão 0 (a cliente cancela no prazo até o início) |
| `private.merge_request_state(row, now)` | estado do pedido |
| `private.export_salon_records(profile_id)` | as fichas na cópia dos dados |

## O que a exclusão da conta faz (M9)

Gatilho `profiles_erase_client_records` (`after update of deleted_at on profiles`, quando
`old.deleted_at is null and new.deleted_at is not null`), sob o `horelia.erasure` da 003:

| Dado | O que acontece |
|---|---|
| fichas ligadas à conta | ficam (os números do salão), sem nome e sem contato porque `profiles` foi anonimizado; saem da lista e da busca |
| `client_notes` dessas fichas | apagadas |
| `appointments.staff_note` dos agendamentos da conta | apagado (os futuros já foram cancelados pelo gatilho da 005) |
| `client_merge_requests` da conta | apagados |
| fichas sem conta | não são tocadas |
| ponteiros para a pessoa como membro de uma equipe (`clients.created_by`, `clients.erased_by`, `appointments.booked_by`, `client_notes.updated_by`, `client_merge_requests.requested_by`) | vão a nulo |

Resumo da exclusão: sem mudança (a contagem de futuros já inclui os marcados pelo salão).
Cópia dos dados: `export_agenda_data` ganha `source` por agendamento; `account_data_export`
ganha `salon_records` ([contracts/rpc-cliente.md](contracts/rpc-cliente.md#cópia-dos-dados)).

## Apagar dados da cliente (M9)

`erase_salon_client` (dona, ficha sem conta): cancela os
futuros pelo salão com o motivo `client_data_erased` (libera os blocos; sem aviso, porque não
há conta), apaga `staff_note` dos agendamentos da ficha, apaga `client_notes`, cancela o pedido
de junção aberto, e marca `erased_at`, `erased_by` com `full_name` e `phone_e164` nulos. Cada
futuro cancelado manda o sinal da agenda do salão (FR-030), como qualquer cancelamento.

## Volume e desempenho

Meta de 6 meses com folga de 10 vezes: 250 salões, 15.000 agendamentos por mês; 5.000 fichas
num salão (SC-003). A lista filtra por `establishment_id` primeiro e ordena pela última visita
com `appointments_client_starts_idx`; a busca compara `search_fold` em memória dentro do salão.
`supabase/tests/bench/` ganha a medição de `list_salon_clients` e `get_salon_client` com 5.000
fichas e 200 agendamentos numa ficha.
