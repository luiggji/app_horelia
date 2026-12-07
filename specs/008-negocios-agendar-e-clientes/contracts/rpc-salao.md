# Contrato: funções do banco para o Horélia Negócios (spec 008)

Funções em `public` que o Negócios chama para marcar, encaixar, remarcar e cuidar das fichas.
As regras comuns são as da spec 005 ([rpc-salao.md da 005](../../005-agenda-e-agendamento/contracts/rpc-salao.md)):
o papel é conferido **no salão do registro**; id desconhecido e id de outro salão respondem
`not_found` (`P0002`), igual; sem papel, `forbidden` (`42501`); recusa de regra, `P0001` com o
código em `snake_case` e, quando há, `detail` em JSON. Toda função grava o papel de quem age no
histórico (`owner`, `manager`, `professional`). Cada função tem uma resposta de exemplo por
caso em `supabase/tests/fixtures/rpc/` (`<função>.json` e `<função>.refusal.<código>.json`),
lida pelos testes dos mappers.

Papéis: "dona" = `owner`; "gerência" = `manager` (gerência e recepção, um papel só, spec 010);
"profissional" = `professional` com cadastro ativo ligado à conta naquele salão.

## Códigos de recusa novos (`P0001`)

| Código | Quando | `detail` |
|---|---|---|
| `outside_hours` | encaixe ou remarcação fora da jornada ou em dia fechado, sem `p_confirm_outside_hours` | `[{ "staff_member_id", "display_name", "reason": "outside_schedule" \| "closed_day" }]` |
| `start_in_past` | início antes de agora (1 minuto de folga) | |
| `invalid_local_time` | hora que não existe no fuso do salão (horário de verão) | |
| `professional_required` | encaixe com um serviço sem profissional | `{ "position": 1 }` (a posição do serviço em `p_lines`, contando de 1) |
| `client_overlap` | a cliente tem outro horário **neste salão** no intervalo | `{ "appointment_id", "starts_at" }` |
| `client_unavailable` | ficha apagada, juntada ou de conta excluída | |
| `phone_in_use` | corrigir o celular para um que já está em outra ficha do salão | `{ "client_id", "name" }` |
| `invalid_client_name` | nome vazio ou com mais de 80 caracteres | |
| `invalid_phone` | celular fora do formato | |
| `note_too_long` | observação com mais de 500, recado interno com mais de 300 | o limite, em texto (`"500"` ou `"300"`) |
| `note_changed` | a observação mudou depois que a tela leu | `{ "body", "updated_at", "updated_by_name" }` |
| `client_has_account` | corrigir nome ou celular, ou apagar dados, de uma ficha com conta | |
| `merge_not_suggested` | pedir junção de um par que não é o sugerido (mesmo salão, uma sem conta, uma com conta, mesmo celular) | |
| `merge_request_open` | já há um pedido aberto para a ficha sem conta | `{ "expires_at" }` |
| `merge_request_too_soon` | recusado ou vencido há menos de 30 dias | `{ "next_request_at" }` |

Já existentes e usados aqui: `slot_unavailable`, `agenda_conflict`, `invalid_period`,
`establishment_unavailable`, `service_unavailable`, `invalid_service_choice`,
`professional_unavailable`, `invalid_appointment_status`, `invalid_request`, `reason_too_long`.

## Fichas

### `list_salon_clients(p_establishment_id uuid, p_query text default null, p_cursor jsonb default null, p_limit int default 30) returns jsonb`

- **Quem**: dona e gerência (todas as fichas vivas); profissional (só as das clientes dela,
  [R16](../research.md#r16-papéis-e-acesso-decididos-no-banco)).
- **Faz**: fichas vivas (sem as apagadas, juntadas e de conta excluída), da última visita mais
  recente para a mais antiga (sem visita no fim, por nome). Com `p_query` de 2 caracteres ou
  mais: pedaço do nome sem acento e sem maiúscula, ou os dígitos dentro do celular.
  `p_limit` de 1 a 50.
- **Retorno**:
  ```json
  { "items": [ { "client_id", "name", "whatsapp_e164", "has_app": true,
                 "last_visit_at": "2026-11-20T17:00:00Z", "possible_duplicate": false } ],
    "next_cursor": { "last_visit_at", "client_id", "name" } }
  ```
  O cursor é opaco: a tela devolve o objeto como recebeu. `name` (o nome sem acento e sem
  maiúscula) só pesa nas fichas sem visita, ordenadas por nome.
  `possible_duplicate` só para dona e gerência (escolha 3): a ficha tem o par sugerido.

### `get_salon_client(p_client_id uuid, p_before timestamptz default null) returns jsonb`

- **Quem**: como a lista. Ficha juntada responde `{ "merged_into_client_id" }` e a tela abre a
  ficha nova (regra 15); apagada responde `client_unavailable`.
- **Retorno**:
  ```json
  { "client": { "id", "establishment_id", "timezone", "name", "whatsapp_e164", "has_app",
                "account_deleted": false, "since": "2026-11-26T12:00:00Z" },
    "stats": { "completed", "no_show", "cancelled_by_client", "cancelled_by_establishment",
               "last_visit_at" },
    "note": { "body", "updated_at", "updated_by_name" },
    "appointments": [ { "appointment_id", "starts_at", "status", "display_status",
                        "services": ["Manicure"], "staff_display_names": ["Juliana"],
                        "source": "app | establishment", "fit_in": false } ],
    "next_before": "2026-08-01T12:00:00Z",
    "merge": { "state": "suggested | pending | expired | declined | accepted | none",
               "other_client_id", "other_name", "expires_at", "next_request_at" },
    "actions": { "can_book", "can_edit_contact", "can_edit_note", "can_request_merge",
                 "can_erase", "upcoming_count" } }
  ```
  A profissional recebe `stats` e `appointments` só dos atendimentos com serviço dela, `merge`
  nulo e `can_request_merge`, `can_edit_contact` e `can_erase` falsos. `note` nulo sem
  observação. Página de 50 agendamentos (`p_before`).

### `create_salon_client(p_establishment_id uuid, p_full_name text, p_phone_e164 text) returns jsonb`

- **Quem**: dona, gerência e profissional (P3 do plano: a profissional que digita um celular
  de ficha que ela não vê é levada a essa ficha, só com o nome).
- **Faz**: confere nome e celular; se o celular já está numa ficha viva do salão (sem conta, ou
  com conta pelo celular atual da conta), devolve essa ficha e não grava nada; senão, cria a
  ficha sem conta. Nunca procura contas da Horélia (escolha 5). O mesmo pedido de novo cai na
  ficha criada (celular único), então não precisa de `request_id`.
- **Retorno**: `{ "client": { "id", "name", "whatsapp_e164", "has_app" }, "existing": true }`.
  Para a profissional que não vê a ficha existente (P3A), `client` traz só `{ "id", "name" }`.
- **Recusas**: `invalid_client_name`, `invalid_phone`, `forbidden`, `not_found`.

### `update_salon_client(p_client_id uuid, p_full_name text, p_phone_e164 text) returns jsonb`

- **Quem**: dona e gerência, ficha sem conta.
- **Recusas**: `client_has_account`, `phone_in_use`, `invalid_client_name`, `invalid_phone`,
  `client_unavailable`.
- **Retorno**: a ficha, como em `get_salon_client` (`client`).

### `save_client_note(p_client_id uuid, p_body text, p_expected_updated_at timestamptz) returns jsonb`

- **Quem**: dona e gerência; profissional nas fichas dela (escolha 4).
- **Faz**: grava (vazio apaga) se `p_expected_updated_at` é o `updated_at` atual (nulo quando
  não havia observação); senão, `note_changed` com a versão atual.
- **Retorno**: `{ "note": { "body", "updated_at", "updated_by_name" } }` (`note` nulo quando apagou).

### `erase_salon_client(p_client_id uuid) returns jsonb`

- **Quem**: dona, ficha sem conta (US-087).
- **Faz**: [data-model.md](../data-model.md#apagar-dados-da-cliente-m9).
- **Retorno**: `{ "cancelled_appointments": 2 }`.
- **Recusas**: `client_has_account`, `client_unavailable`, `forbidden`.

### `request_client_merge(p_unlinked_client_id uuid, p_linked_client_id uuid) returns jsonb`

- **Quem**: dona e gerência.
- **Faz**: confere o par ([R13](../research.md#r13-junção-pedido-aceite-e-o-que-muda-de-lugar)),
  cria o pedido e o aviso `client_merge_request` para a conta.
- **Retorno**: `{ "merge": { "state": "pending", "expires_at" } }`.
- **Recusas**: `merge_not_suggested`, `merge_request_open`, `merge_request_too_soon`,
  `client_unavailable`.

## Marcar e encaixar

O formato de `p_lines` é o da spec 005 (`[{ "service_id", "variant_id", "addon_ids",
"staff_member_id" }]`, até 5 serviços). Os horários livres vêm das funções públicas da 005,
sem mudança (`get_availability_month`, `get_available_slots`, `get_nearest_slots`).

### `book_appointment_by_establishment(p_establishment_id uuid, p_client_id uuid, p_lines jsonb, p_starts_at timestamptz, p_request_id uuid, p_staff_note text default null) returns jsonb`

- **Quem**: dona e gerência, qualquer profissional ativa; profissional, só a própria
  (`staff_member_id` dela em todas as linhas; outra é `forbidden`).
- **Faz**: confere o horário com `compute_slots` (como o app), sem o limite por cliente; grava
  com origem `establishment`, `booked_by`, o prazo de cancelamento de
  `private.salon_cancel_notice_hours` (resposta P2), a antecedência de lembrete da conta
  (ou a padrão) e o recado interno.
- **Retorno**: o detalhe do horário, no formato de `get_salon_appointment` (005, ampliado
  abaixo).
- **Recusas**: `slot_unavailable` (a tela chama `get_nearest_slots`), `client_overlap`,
  `client_unavailable`, `establishment_unavailable`, `service_unavailable`,
  `invalid_service_choice`, `professional_unavailable`, `note_too_long`, `invalid_request`,
  `forbidden` (outro salão; profissional com linha de outra pessoa ou sem profissional) e
  `not_found` (ficha de outro salão ou inexistente).
- **Prazo de cancelamento (P2A)**: o da regra do salão quando ainda faltam as horas da
  regra; marcado dentro da regra, `cancel_notice_hours = 0` (a cliente cancela no prazo até o
  início, o exemplo aprovado pelo dono: marcado às 14h para as 15h, cancela às 14h20 sem ser
  "fora do prazo").

### `fit_in_appointment(p_establishment_id uuid, p_client_id uuid, p_lines jsonb, p_local_date date, p_local_time time, p_confirm_outside_hours boolean, p_request_id uuid, p_staff_note text default null) returns jsonb`

- **Quem**: como acima.
- **Faz**: as regras do encaixe ([R6](../research.md#r6-o-que-o-encaixe-pula-e-o-que-nunca-pula)),
  `fit_in = true`.
- **Retorno**: como acima.
- **Recusas**: `outside_hours`, `start_in_past`, `invalid_local_time`, `invalid_period`,
  `professional_required`, `agenda_conflict` (com o que atrapalha), `client_overlap`, e as
  de cima. O `detail` de `agenda_conflict` é a lista de `private.agenda_conflicts` (005):
  `[{ "kind", "starts_at", "ends_at", "client_name"? }]`, com o nome só para quem o vê; um
  horário da profissional em outro salão vem como `{ "kind": "busy_elsewhere", "starts_at",
  "ends_at" }`, sem nome e sem o tipo. Duas gravações simultâneas do mesmo instante que se
  travam na exclusão (`deadlock`) tentam de novo, até cinco vezes, antes de recusar.

## Remarcar

### `get_salon_reschedule_month(p_appointment_id uuid, p_year int, p_month int, p_moves jsonb default null) returns jsonb`

### `get_salon_reschedule_slots(p_appointment_id uuid, p_date date, p_moves jsonb default null) returns jsonb`

- **Quem**: dona e gerência; profissional nos horários dela, só para a própria agenda.
- **Faz**: os livres pelas regras públicas, com as profissionais de `p_moves`
  (`[{ "item_id", "staff_member_id" }]`; sem ele, as de hoje), ignorando o próprio agendamento.
  Mesmo formato das funções da cliente (`get_reschedule_month`, `get_reschedule_slots`).

### `reschedule_appointment_by_establishment(p_appointment_id uuid, p_moves jsonb, p_starts_at timestamptz default null, p_local_date date default null, p_local_time time default null, p_confirm_outside_hours boolean default false) returns jsonb`

- **Quem**: dona e gerência, qualquer horário confirmado do salão que ainda não começou;
  profissional, só se todos os serviços são dela e todos continuam com ela.
- **Faz**: `p_starts_at` (um livre) **ou** `p_local_date` + `p_local_time` (encaixe), nunca os
  dois. Tudo de [R10](../research.md#r10-remarcar-pelo-salão-num-só-lugar). O mesmo destino de
  novo (mesmo início e mesmas profissionais) não muda nada.
- **Retorno**: o detalhe do horário.
- **Recusas**: `invalid_appointment_status` (já começou, fechado ou cancelado; `detail` com a
  situação atual em texto, por exemplo `"cancelled_by_client"`), `slot_unavailable`,
  `invalid_request` (os dois inícios, nenhum, ou `p_moves` fora do formato ou com serviço de
  outro horário), `professional_unavailable` (profissional inativa ou que não faz o serviço),
  `forbidden` (profissional com serviço de outra pessoa ou movendo para outra), as do encaixe.
  `fit_in` passa a dizer se a última marcação ou remarcação foi fora das regras públicas.

## Leituras da 005 que mudam (M3, M6)

### `get_salon_agenda` (formato da 005, chaves novas)

Cada `entries[]` do tipo `appointment` ganha `client_id`, `source`, `fit_in`, e `client` passa
a vir de `private.client_contact`: `{ "name", "whatsapp_e164", "has_app" }`. `unclosed[]`
ganha `client_id`. A marca `outside_schedule` passa a valer também em dia fechado.

### `get_salon_appointment` (formato da 005, chaves novas)

```json
{ "appointment": { "...": "como na 005",
    "client_id": "uuid",
    "client": { "name", "whatsapp_e164", "has_app" },
    "source": "app | establishment", "fit_in": false,
    "booked_by_name": "Carla", "staff_note": "prefere esmalte claro" },
  "actions": { "...": "como na 005",
    "can_reschedule": true, "can_open_record": true },
  "items": [ { "...": "como na 005", "service_id": "uuid" } ] }
```

Cada `items[]` ganha `service_id`, o serviço do salão daquele item, para o Remarcar do
Horélia Negócios listar só as profissionais que fazem cada serviço. Nada mais muda nos itens.

`history[]` ganha as ações `appointment.booked_by_establishment`, `appointment.fit_in` e
`appointment.rescheduled_by_establishment`. Só nesta última, cada item traz também
`from_staff` e `to_staff`: uma lista, na ordem dos serviços, de
`{ "position": 1, "display_name": "Juliana" }` (só nomes de exibição das profissionais). `can_reschedule`: aberto, antes do início, salão aprovado, e o
papel permite. `can_open_record`: a ficha está viva e quem chama a vê.
