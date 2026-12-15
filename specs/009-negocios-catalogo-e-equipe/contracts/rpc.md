# Contrato: funções que o Horélia Negócios e a ferramenta do admin chamam

**Plano**: [../plan.md](../plan.md) · **Modelo de dados**: [../data-model.md](../data-model.md)

Convenções da casa: o app chama por `supabase.rpc(...)` dentro de `guardSupabase`
(`horelia_data`, ADR-0019); recusa de regra chega como `ConflictFailure(code)`; `not_found`
como `NotFoundFailure`; `forbidden` como `PermissionFailure`. Instantes em UTC (ISO 8601),
horas do salão como `"HH:MM"` no fuso do salão, dinheiro em centavos. Cada resposta e cada
recusa nova ganha um arquivo em `supabase/tests/fixtures/rpc/` lido pelos testes dos mappers.

## 1. Funções que já existem e o Negócios passa a chamar

Sem mudança de contrato (specs 004 e 005). Listadas para a tela saber o que trata.

| Função | Tela | Recusas que a tela traduz |
|---|---|---|
| `save_service(p_establishment_id, p_service)` | NGW-08 | `invalid_service_name`, `service_name_taken`, `price_required`, `price_not_allowed`, `invalid_price`, `invalid_duration`, `variants_too_few`, `variants_not_allowed`, `variant_incomplete`, `addons_not_allowed`, `too_many_items`, `text_too_long` (detalhe: campo), `vetoed_term` (detalhe: campo), `service_type_inactive`, `invalid_buffer`, `invalid_maintenance_cycle`, `service_deleted` |
| `set_service_status(p_service_id, p_status)` | NGW-07, NGW-08 | `service_deleted`, `taken_down`, `invalid_status_transition` |
| `reorder_services(p_establishment_id, p_niche_id, p_service_ids)` e `reorder_niches(...)` | NGW-07 | `invalid_order` |
| `save_staff_member(p_establishment_id, p_staff)` | NGW-09, NGW-10 | `invalid_display_name`, `text_too_long`, `vetoed_term`, `staff_limit_reached` (detalhe: código do plano seguinte) |
| `update_staff_profile(p_staff_member_id, p_profile)` | NGW-10 (dona e a própria) | `text_too_long`, `vetoed_term` |
| `set_staff_member_active(p_staff_member_id, p_active)` | NGW-09, NGW-10 | `staff_limit_reached` |
| `set_staff_services(p_staff_member_id, p_service_ids)` | NGW-10 | `staff_service_mismatch` |
| `set_work_schedule(p_staff_member_id, p_week)` | NGW-10, NGW-11 | `invalid_weekday`, `invalid_time_range` (detalhe: dia), `hours_overlap`, `work_schedule_outside_business_hours` (detalhe: lista) |
| `add_establishment_closure(...)`, `remove_establishment_closure(...)` | NGW-11 | `invalid_closure_range`, `text_too_long`, `agenda_conflict` |
| `set_holiday_opening(p_establishment_id, p_holiday_id, p_opens)` | NGW-11 | `agenda_conflict` |
| `create_time_off(...)`, `cancel_time_off(p_time_off_id)` | NGW-12 | `invalid_time_off_range`, `time_off_overlaps`, `agenda_conflict`, `staff_inactive`, `text_too_long` |
| `update_booking_rules(p_establishment_id, p_rules)` | NGW-13 | `invalid_booking_rule` (detalhe: regra) |
| `update` direto em `establishments`, só nas colunas de texto e cor (`accent_color`, `tagline`, `initials`, `description`, `instagram_handle`, `amenities`, `payment_methods`); logo e capa **não** vão por aqui | NGW-14 | `invalid_tagline`, `invalid_description`, `invalid_accent_color`, `invalid_instagram`, `invalid_initials`, `vetoed_term` (detalhe: campo), pela validação por gatilho da 001 e da 004 |
| `add_photo`, `update_photo`, `delete_photo`, `reorder_photos` (também logo e capa, com `kind` `logo` e `cover` e a declaração de autorização; o gatilho da 004 mantém `logo_path` e `cover_path`) | NGW-10, NGW-14, NGW-15 | `photo_authorization_required`, `photo_limit_reached` (detalhe: tipo), `invalid_media_path`, `portfolio_service_required`, `portfolio_service_not_done`, `title_required`, `taken_down`, `invalid_order` |
| `cancel_appointment_by_establishment(...)` | folha de prévia, "Para decidir" | as da 005 |

Comuns a todas: `forbidden`, `not_found`, `establishment_closed`, `account_deleted`.

## 2. Leituras novas

Todas recebem `p_establishment_id uuid`. Sem vínculo, salão inexistente ou de outro:
`not_found`. Suporte com acesso aberto e admin: leem, com `can_edit = false`.

### `get_salon_services(p_establishment_id uuid) → jsonb`

```json
{
  "establishment": { "id": "…", "status": "approved", "timezone": "America/Sao_Paulo" },
  "can_edit": true,
  "categories": [
    {
      "niche": { "id": "…", "name": "Cabelo", "slug": "cabelo" },
      "services": [
        {
          "id": "…", "name": "Escova modelada", "service_type": { "id": "…", "name": "Escova" },
          "status": "active",
          "taken_down": null,
          "price_mode": "fixed", "price_cents": 7000, "price_from_cents": 7000,
          "duration_minutes": 50,
          "photo": { "path": "…", "small_path": "…" },
          "staff": [ { "id": "…", "display_name": "Ana", "active": true } ],
          "warnings": ["no_staff"]
        }
      ]
    }
  ]
}
```

`taken_down` é `null` ou `{ "at": "…", "reason": "…" }`. `warnings` ⊂ `no_staff` (nenhuma
profissional ativa faz), `no_schedule` (quem faz não tem jornada em dia nenhum). Serviços
excluídos não vêm. Para o formulário (NGW-08), a mesma função devolve o serviço completo
quando chamada com `p_service_id` (segundo parâmetro opcional): opções, adicionais,
descrição, "Antes de vir", intervalo de limpeza, ciclo de manutenção.

### `get_salon_team(p_establishment_id uuid, p_staff_member_id uuid default null) → jsonb`

```json
{
  "can_edit": true,
  "can_manage_time_off": true,
  "plan": { "code": "flor", "name": "Flor", "max_active_staff": 3, "active_staff": 3,
            "next": { "code": "buque", "name": "Buquê", "max_active_staff": 5 } },
  "staff": [
    {
      "id": "…", "display_name": "Paula", "role_short": "Manicure", "role_long": "…",
      "bio": "…", "active": true, "position": 3,
      "access": "none",
      "is_me": false,
      "photo": { "path": "…", "small_path": "…" },
      "service_ids": ["…"],
      "portfolio_count": 6,
      "data_erased_at": null
    }
  ]
}
```

`access` ∈ `none` (sem login), `linked` (com conta e vínculo ativo), `no_access` (conta
ligada sem vínculo ativo ou conta excluída). A profissional vê a equipe com o próprio
cadastro completo e o das colegas sem `bio` longa e sem portfólio (o mesmo que a cliente vê).
Com `p_staff_member_id`, vem só aquele cadastro, com as fotos do portfólio.

### `get_salon_schedule(p_establishment_id uuid, p_staff_member_id uuid default null) → jsonb`

```json
{
  "timezone": "America/Sao_Paulo",
  "can_edit": true,
  "can_manage_time_off": true,
  "business_hours": [ { "weekday": 6, "starts_at": "08:00", "ends_at": "18:00" } ],
  "work_schedules": [
    { "staff_member_id": "…", "display_name": "Ana", "active": true,
      "ranges": [ { "weekday": 6, "starts_at": "08:00", "ends_at": "18:00" } ] }
  ],
  "closures": [ { "id": "…", "starts_on": "2026-12-24", "ends_on": "2027-01-02", "note": "Recesso" } ],
  "holidays": [ { "id": "…", "date": "2026-12-25", "name": "Natal", "opens": false } ],
  "time_off": [
    { "id": "…", "staff_member_id": "…", "kind": "vacation", "starts_at": "…", "ends_at": "…",
      "all_day": true, "reason": "viagem", "started": false }
  ]
}
```

Feriados do ano corrente e do próximo. Folgas futuras e em curso; `reason` só para dona,
gerência e a própria profissional (spec 004, FR-052). A profissional recebe só a própria
jornada e as próprias folgas.

### `get_salon_identity(p_establishment_id uuid) → jsonb`

```json
{
  "can_edit": true,
  "name": "Espaço Dália",
  "accent_color": "#B5546F",
  "tagline": "…", "initials": "ED", "suggested_initials": "ED",
  "description": "…", "instagram_handle": "espacodalia",
  "amenities": ["wifi", "coffee"], "payment_methods": ["pix", "card"],
  "logo": { "path": "…" }, "cover": { "path": "…" },
  "photos": {
    "gallery": [ { "id": "…", "path": "…", "small_path": "…", "description": "…", "position": 1,
                   "taken_down": null } ],
    "limits": { "gallery": 12, "portfolio": 30, "service": 1 }
  }
}
```

O banco só guarda cor que dá leitura (`private.is_valid_accent_color`, recusa
`invalid_accent_color`). Os campos de cadastro (endereço, documento, WhatsApp, fuso) são da
spec 010 e não vêm aqui.

### `suggest_accent_color(p_color text) → jsonb`

Leitura pura para a tela de identidade (FR-035): recebe a cor escolhida (`#RRGGBB`) e devolve
`{ "chosen": "#E8A0B4", "valid": false, "suggested": "#B5546F" }`, o tom escurecido que passa
pela mesma regra do banco, para a prévia e o botão "Usar este tom". Assim a regra do contraste
fica num lugar só, sem cópia no app. Qualquer pessoa logada; recusa `invalid_accent_color` para
texto fora do formato.

### `get_booking_rules(p_establishment_id uuid) → jsonb`

```json
{
  "can_edit": true,
  "rules": { "min_advance_minutes": 30, "horizon_days": 60, "slot_step_minutes": 30,
             "free_cancel_hours": 24, "late_tolerance_minutes": 15,
             "max_future_bookings_per_client": 3, "no_preference_enabled": true },
  "defaults": { "…": "os mesmos campos, com o padrão da Horélia" },
  "limits": { "min_advance_minutes": [0, 1440], "horizon_days": [1, 365],
              "slot_step_minutes": [5, 120], "free_cancel_hours": [0, 168],
              "late_tolerance_minutes": [0, 120], "max_future_bookings_per_client": [1, 20] }
}
```

Os padrões e os limites saem das constantes e das checagens da tabela, num lugar só.

## 3. A prévia

### `preview_salon_change(p_establishment_id uuid, p_change jsonb) → jsonb`

Entrada por `kind`:

| `kind` | Campos | Quem pode |
|---|---|---|
| `service_update` | `service_id`, e o que muda: `price_cents`, `duration_minutes`, `variants` (`id`, `price_cents`, `duration_minutes`), `addons` (`id`, `price_cents`, `duration_minutes`) | dona |
| `service_pause`, `service_delete` | `service_id` | dona |
| `staff_deactivate` | `staff_member_id` | dona |
| `staff_services` | `staff_member_id`, `service_ids` (a lista nova) | dona |
| `work_schedule` | `staff_member_id`, `week` (o formato de `set_work_schedule`) | dona |
| `business_hours` | `week` | dona |
| `closure` | `starts_on`, `ends_on` | dona |
| `holiday_close` | `holiday_id` | dona |
| `time_off` | `staff_member_id`, `starts_at`, `ends_at` | dona, gerência, a própria |

Resposta (campos ausentes quando não se aplicam ao `kind`):

```json
{
  "kind": "staff_deactivate",
  "blocking": false,
  "refusal": null,
  "appointments_count": 4,
  "appointments": [
    { "appointment_id": "…", "starts_at": "…", "ends_at": "…",
      "client_label": "Juliana Martins", "staff_member_id": "…", "staff_display_name": "Paula",
      "services": ["Manicure em gel"] }
  ],
  "released": { "time_off": 1, "blocks": 2,
                "items": [ { "kind": "vacation", "starts_at": "…", "ends_at": "…" } ] },
  "schedules": [
    { "staff_member_id": "…", "display_name": "Ana",
      "before": [ { "weekday": 6, "starts_at": "08:00", "ends_at": "18:00" } ],
      "after":  [ { "weekday": 6, "starts_at": "08:00", "ends_at": "14:00" } ] }
  ],
  "services_without_staff": [ { "id": "…", "name": "Escova modelada" } ]
}
```

- `blocking: true` para `closure`, `holiday_close` e `time_off` com horários na lista: a
  gravação vai recusar `agenda_conflict`.
- `refusal` traz o código que a gravação daria por regra já conhecida sem horário (por
  exemplo `staff_inactive` numa folga, `work_schedule_outside_business_hours` numa jornada).
- `service_update` devolve só `appointments_count` (FR-012: "quantos são").
- Lista limitada a 50 itens, ordenada pelo início, com `appointments_count` sempre exato; a
  tela mostra "e mais 12" e leva à agenda.
- `client_label` segue a regra de nome da agenda (spec 005, Q7); para a profissional,
  "Cliente".
- Recusas: `not_found`, `forbidden`, `invalid_change`.

Resposta de exemplo por `kind` em `fixtures/rpc/preview_salon_change.<kind>.json`.

### `list_flagged_appointments(p_establishment_id uuid) → jsonb` e `keep_flagged_appointment(p_appointment_id uuid) → void`

A lista "Para decidir" (NGW-17, dona e gerência; registrado em 15/12/2026 a partir do banco, F100).

- `list_flagged_appointments` devolve `{total, appointments: [{appointment_id, starts_at, ends_at,
  client_label, services, staff, flags}]}`: os horários futuros com alguma marca ("fora da
  jornada", "profissional desativada", "serviço indisponível", "não faz mais este serviço").
  Resposta de exemplo em `fixtures/rpc/list_flagged_appointments.json`. A resposta não traz o fuso
  do salão: o app usa o `timezone` do salão aberto (São Paulo no beta). Devolver o fuso fica para
  a próxima mudança de banco desta função.
- `keep_flagged_appointment` tira o horário da lista sem mudar o atendimento. Recusas:
  `establishment_closed`, `invalid_appointment_status` e as da porta de ação da equipe (só dona e
  gerência).
- "Cancelar com aviso" usa `cancel_appointment_by_establishment` (tabela da seção 1).

## 4. Ações novas

### `update_business_hours(p_establishment_id uuid, p_week jsonb, p_trim_schedules boolean default false) → jsonb`

Grava o horário do salão. Com `p_trim_schedules`, corta as jornadas que saem dele, na mesma
transação (escolha 3B). Devolve `{ "schedules_trimmed": [ { "staff_member_id", "display_name" } ] }`.
Recusas: as de `set_business_hours`; sem o ajuste, `work_schedule_outside_business_hours`.

### `set_service_staff(p_service_id uuid, p_staff_member_ids uuid[]) → void`

Recusas: `not_found`, `forbidden`, `service_deleted`, `staff_service_mismatch` (profissional
de outro salão), `staff_member_inactive`.

### `reorder_staff_members(p_establishment_id uuid, p_staff_member_ids uuid[]) → void`

A lista tem de ser exatamente a equipe do salão (ativas e desativadas). Recusa: `invalid_order`.

### `add_me_as_staff_member(p_establishment_id uuid, p_staff jsonb) → uuid`

Cria o cadastro da dona, ligado à conta dela. Recusas: `account_already_linked`,
`staff_limit_reached` (detalhe: plano seguinte), as de `save_staff_member`.

### `erase_staff_member_data(p_staff_member_id uuid) → text[]`

Devolve os caminhos dos arquivos (grande e pequeno) para o app apagar no Storage. Recusas:
`not_found`, `forbidden`, `staff_member_active`, `establishment_closed`. Repetir num cadastro
já apagado devolve `[]` sem erro.

## 5. Ferramenta do admin

### `admin_import_salon_catalog(p_document jsonb, p_submit boolean default false, p_replace_salon_edits boolean default false) → jsonb`

Função nova e curta: liga a confirmação na transação e chama a `admin_import_catalog` da spec
004, que não muda e deixa de ser chamada direto pela ferramenta. Resposta igual à da 004,
mais:

- salão com edição pelo Negócios depois da última importação e sem `p_replace_salon_edits`:
  recusa `salon_edited_since_import` com o detalhe `{"salon_edited_at": "…"}`; a transação
  volta inteira e nada fica gravado;
- o resumo ganha `time_off_released`, `blocks_released` e, quando substituiu, 
  `replaced_salon_edits: true` e `salon_edited_at`.

A ferramenta (`tools/catalog_import`) passa a chamar `admin_import_salon_catalog`, ganha a
opção `--replace-salon-edits` no `import`, para antes de subir fotos quando o salão editou e a
opção não veio, mostra a data na recusa e as linhas novas no resumo; o `check` avisa quando
`admin_get_import_state` devolve `salon_edited_at`.

### `admin_get_import_state(...)`

Acrescenta `salon_edited_at` (ou `null`).

## 6. Avisos

Nenhum aviso novo (Assumptions da spec): a cliente só é avisada quando o salão cancela um
horário dela, pelo aviso que a spec 005 e a 006 já entregam. Abrir horário (folga cancelada,
jornada ou horário ampliado) avisa a lista de espera pela regra da 005, sem mudança.
