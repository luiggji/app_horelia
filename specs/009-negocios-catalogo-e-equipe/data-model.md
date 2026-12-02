# Data Model: Horélia Negócios, serviços, equipe e horários pelo salão

**Plano**: [plan.md](plan.md) · **Decisões**: [research.md](research.md) · **Data**: 02/12/2026

Esta spec **não cria entidade nova de catálogo** (Key Entities da spec). Quase tudo já está no
banco das specs 001, 004 e 005 e da frente F30; o plano acrescenta uma coluna, uma tabela
privada, a recriação de cinco funções internas e funções novas de leitura e de ação.

## 1. O que já existe e é usado sem mudança

| Peça | Origem | Usada para | Quem grava hoje |
|---|---|---|---|
| `services`, `service_variants`, `service_addons` | 004 (C4) | serviços com opções e adicionais (FR-009 a FR-015) | `save_service`, `set_service_status`, `reorder_services`: só a dona; recusas `price_required`, `variants_too_few`, `service_name_taken`, `vetoed_term`, `taken_down`, `service_deleted`... |
| `establishment_niches` | 004 (C3) | ordem das categorias | `reorder_niches` (dona) |
| `staff_members`, `staff_services` | 004 (C5) | equipe, perfil público, quem faz o quê (FR-016 a FR-024) | `save_staff_member`, `update_staff_profile` (dona e a própria), `set_staff_member_active`, `set_staff_services`, `link_staff_member`; limite do plano por `enforce_staff_limit` (`staff_limit_reached`, detalhe com o plano seguinte) |
| `business_hours`, `work_schedules` | 004 (C6) | horário do salão e jornadas (FR-025, FR-026) | `set_business_hours`, `set_work_schedule`; jornada fora do salão recusada (`work_schedule_outside_business_hours`) |
| `establishment_closures`, `holidays`, `establishment_holiday_openings` | 004 (C6), 005 | fechamentos e feriados (FR-028) | `add_establishment_closure`, `remove_establishment_closure`, `set_holiday_opening`; sobre horário marcado: `agenda_conflict` com a lista (005) |
| `staff_time_off` e o espelho em `agenda_blocks` | 004 (C6), 005 | folgas e ausências (FR-029 a FR-031) | `create_time_off`, `cancel_time_off` (dona, gerência, a própria); sobre horário: `agenda_conflict`; em cadastro desativado: `staff_inactive` (F30) |
| `establishment_booking_rules` e o histórico `booking_rules.updated` | 005 (M1) | regras de agendamento (FR-032 a FR-034) | `update_booking_rules` (dona e admin), `invalid_booking_rule`; os já marcados guardam o prazo (`appointments.cancel_notice_hours`) |
| colunas de identidade e perfil de `establishments` | 001, 004 (C3) | identidade e perfil público (FR-035, FR-036) | edição direta da dona só nas colunas de texto e cor (`accent_color`, `tagline`, `description`, `instagram_handle`, `amenities`, `payment_methods`, `initials`), com a validação por gatilho (contraste, termos, formato); `logo_path` e `cover_path` não são gravados pela tela: logo e capa entram pelo `add_photo` (`kind` `logo` e `cover`, com a declaração de autorização; constitution VII, FR-038), e o gatilho da 004 mantém as duas colunas |
| `catalog_photos`, `photo_authorizations`, buckets `catalog-media` e `catalog-held` | 004 (C7, C8) | fotos e declaração (FR-037 a FR-039) | `add_photo`, `update_photo`, `delete_photo`, `reorder_photos`; moderação `admin_take_down_photo`... |
| `plans`, `subscriptions`, `private.establishment_plan` | 004 (C2) | "3 de 3 ativas no plano Flor" | admin |
| `private.release_future_agenda` e os gatilhos de desativação e de encerramento | F30 (`20261202130000`, `20261202130100`) | o que deixa de valer ao desativar (FR-020, FR-021) | gatilho |
| `private.appointment_flags` | 005 (M7) | marcas `outside_schedule`, `staff_inactive`, `service_unavailable` na agenda | leitura |
| `audit_log` e `private.write_audit` | 001 | histórico (FR-048) | gatilhos e funções |
| `catalog_imports`, `admin_import_catalog`, `admin_get_import_state` | 004 (C11) | importação do admin | admin |
| `private.detach_staff_records` | 004 (C12) | conta excluída da profissional: o cadastro perde a ligação | gatilho |

Nenhuma tabela de negócio nova: o princípio I (`establishment_id`, RLS, GRANT e pgTAP de
isolamento) já vale para todas as acima. As funções novas reforçam o isolamento conferindo o
vínculo antes de ler.

## 2. Mudanças no esquema

### 2.1 `staff_members.data_erased_at` (coluna nova)

| Coluna | Tipo | Regra |
|---|---|---|
| `data_erased_at` | `timestamptz` null | gravada só por `erase_staff_member_data`; nunca volta a `null`; fica fora do `GRANT` e das leituras públicas |

Sem índice (lida só junto do cadastro). O gatilho de veto e o de limite não mudam.

### 2.2 `private.salon_catalog_edits` (tabela nova, privada)

A marca de edição pelo salão da escolha 8A ([research.md](research.md#r9-a-trava-da-importação-escolha-8a)).

| Coluna | Tipo | Regra |
|---|---|---|
| `establishment_id` | `uuid` PK, FK `establishments` | uma linha por salão |
| `last_edited_at` | `timestamptz` not null | hora da última mudança feita por alguém do salão |
| `last_edited_by` | `uuid` FK `profiles` null | quem mudou (`on delete set null`, para a exclusão de conta) |
| `created_at`, `updated_at` | `timestamptz` | padrão |

RLS ligada, **sem política e sem GRANT** para `anon` e `authenticated`: só as funções `security
definer` leem. Não guarda o que mudou, só quando e quem.

**Gatilho** `private.mark_salon_edit()`, `after insert or update or delete ... for each row`, em
`establishments` (só quando muda coluna de perfil ou identidade), `establishment_niches`,
`services`, `service_variants`, `service_addons`, `staff_members`, `staff_services`,
`business_hours`, `work_schedules`, `establishment_closures`, `establishment_holiday_openings`
e `catalog_photos`. Marca (`insert ... on conflict do update`) quando:

1. `current_setting('horelia.audit_reason', true)` não é `catalog_import`; e
2. `auth.uid()` tem vínculo ativo (dona, gerência ou profissional) no salão da linha.

Caso contrário (admin, suporte, tarefa do sistema, a própria importação), não faz nada. A
spec 010 (dados de cadastro do salão) passa pelo mesmo gatilho de `establishments` e não cria
marca própria.

### 2.3 Só se o dono escolher P1-B: `appointment_flag_reviews`

A lista "Para decidir" ([escolhas-do-plano.md](checklists/escolhas-do-plano.md)) precisa
lembrar que a dona escolheu "Manter".

| Coluna | Tipo | Regra |
|---|---|---|
| `establishment_id` | `uuid` not null | FK composta com o agendamento (princípio I) |
| `appointment_id` | `uuid` PK | um registro por horário |
| `flags` | `text[]` not null | as marcas que existiam quando a dona manteve; marca nova (diferente) faz o horário voltar à lista |
| `kept_by` | `uuid` FK `profiles` null (`on delete set null`) | quem manteve |
| `kept_at`, `created_at`, `updated_at` | `timestamptz` | padrão |

RLS ligada, sem GRANT direto; lida e escrita só por `list_flagged_appointments(p_establishment_id)`
e `keep_flagged_appointment(p_appointment_id)` (dona e gerência, como o cancelamento pelo
salão da 005). pgTAP `168` com isolamento. Não guarda dado da cliente; a exclusão da conta
não precisa tocar (o agendamento já é tratado pela 005).

### 2.4 Tipos

Nenhum tipo novo. Os códigos de `kind` da prévia são texto conferido pela função.

## 3. Funções novas

Todas `security definer`, `set search_path = ''`, nomes qualificados, `revoke` de `public` e
`anon`, `grant execute ... to authenticated` (exceto as `private.*`, sem GRANT). Contratos
completos em [contracts/rpc.md](contracts/rpc.md).

| Função | Quem | O que faz | Recusas novas |
|---|---|---|---|
| `public.get_salon_services(p_establishment_id, p_service_id default null)` | equipe do salão, suporte com acesso, admin | serviços por categoria, na ordem, com situação, motivo de quem tirou do ar, avisos `no_staff` e `no_schedule`, quem faz, foto; `can_edit` | n/a |
| `public.get_salon_team(p_establishment_id, p_staff_member_id default null)` | equipe, suporte, admin | equipe na ordem, situação, ligação com conta ("sem acesso"), foto, serviços, `data_erased_at`; plano, limite e ativas; `can_edit`, `can_manage_time_off` | n/a |
| `public.get_salon_schedule(p_establishment_id, p_staff_member_id default null)` | equipe (profissional: só a própria jornada e as próprias folgas com motivo), suporte, admin | horário do salão, jornadas, fechamentos, feriados do ano e a escolha de abrir, folgas futuras e em curso; fuso do salão | n/a |
| `public.get_salon_identity(p_establishment_id)` | equipe, suporte, admin | identidade, perfil público, iniciais sugeridas, fotos por tipo com situação e motivo, limites por tipo | n/a |
| `public.suggest_accent_color(p_color)` | qualquer pessoa logada | o tom escurecido que passa na regra de contraste do banco (`private.is_valid_accent_color`), para a prévia da cor | `invalid_accent_color` (existe) |
| `public.get_booking_rules(p_establishment_id)` | equipe, suporte, admin | valores, padrões da Horélia, limites de cada regra | n/a |
| `public.preview_salon_change(p_establishment_id, p_change)` | por `kind`: folga para dona, gerência e a própria; o resto só a dona | o que a mudança atinge (R3), calculado e nunca guardado | `invalid_change` |
| `public.update_business_hours(p_establishment_id, p_week, p_trim_schedules)` | dona | horário do salão; com `p_trim_schedules`, corta as jornadas para caber, na mesma transação, com histórico (escolha 3B) | n/a (as de `set_business_hours`) |
| `public.set_service_staff(p_service_id, p_staff_member_ids)` | dona | quem faz o serviço | `staff_member_inactive` |
| `public.reorder_staff_members(p_establishment_id, p_staff_member_ids)` | dona | ordem da equipe | `invalid_order` (existe) |
| `public.add_me_as_staff_member(p_establishment_id, p_staff)` | dona | cria o cadastro da dona ligado à conta dela | `account_already_linked`, `staff_limit_reached` (existem) |
| `public.erase_staff_member_data(p_staff_member_id)` | dona | apaga os dados pessoais de um cadastro desativado; devolve os caminhos dos arquivos | `staff_member_active` |
| `private.affected_appointments(...)` | interna | horários futuros válidos de um salão, filtrados por profissional, serviço, opção, adicional, período ou dias da semana, com o nome da cliente pela regra da agenda | n/a |
| `private.trim_schedules_to_hours(p_establishment_id, p_week)` | interna | a interseção jornada × horário novo, usada pela prévia e pela gravação | n/a |
| `private.plan_usage(p_establishment_id)` | interna | plano, limite, ativas e plano seguinte (a spec 010 reusa no resumo) | n/a |
| `private.export_staff_data(p_profile_id)` | interna | os perfis públicos de profissional da conta, para a cópia dos dados | n/a |
| `public.admin_import_salon_catalog(p_document, p_submit, p_replace_salon_edits)` | admin | liga a confirmação da transação, chama a `admin_import_catalog` da 004 e devolve o resultado com o resumo ampliado | `salon_edited_since_import` (pelo gatilho) |
| `private.catalog_imports_check_salon_edits()` | gatilho `before insert` em `catalog_imports` | a trava da escolha 8A e o resumo com `time_off_released`, `blocks_released`, `replaced_salon_edits`, `salon_edited_at` | `salon_edited_since_import` |

### 3.1 Códigos de recusa novos

| Código | Onde | Texto para a dona (ARB) |
|---|---|---|
| `invalid_change` | `preview_salon_change` com `kind` ou campos inválidos | erro genérico ("Não conseguimos conferir esta mudança. Tente de novo.") |
| `staff_member_inactive` | `set_service_staff` com profissional desativada | "Esta profissional está desativada. Reative antes de marcar serviços." |
| `staff_member_active` | `erase_staff_member_data` com cadastro ativo | "Desative a profissional antes de apagar os dados." |
| `salon_edited_since_import` | importação de salão editado, sem `p_replace_salon_edits` | só na ferramenta do admin: "O salão edita pelo Negócios desde 12/12/2026. Para substituir, rode de novo com --replace-salon-edits." |

Entram no `horelia_core` (lista de códigos conhecidos), como nas specs 005 e 007.

## 4. Funções recriadas (migration nova, nunca editando a aplicada)

| Função | Mudança | Por quê |
|---|---|---|
| `private.appointment_flags` | marca nova `staff_service_removed`: horário confirmado de uma profissional que não faz mais o serviço daquele item | FR-023 (R4) |
| `private.release_future_agenda` | soma o que libera em `horelia.released_tally` (`time_off`, `blocks`) | FR-046 (R10) |
| `public.admin_import_catalog` | **não é recriada**: só perde o `execute` de `authenticated` (a ferramenta passa a chamar `admin_import_salon_catalog`) | escolha 8A (R9) |
| `public.admin_get_import_state` | devolve também `salon_edited_at` | o `check` da ferramenta avisa antes |
| `private.account_data_export` | acrescenta `staff_profiles` por `private.export_staff_data` | FR-044, regra 7.12 |
| `public.get_account_deletion_summary` | acrescenta `staff_profiles` (salões em que o perfil público continua) | FR-044, regra 7.12 |

`get_salon_agenda` e `get_salon_appointment` não mudam: já devolvem o que `appointment_flags`
calcula.

## 5. Histórico (FR-048)

| Ação | Quem escreve | O que guarda | Já existia? |
|---|---|---|---|
| `staff_member.activated`, `staff_member.deactivated` | gatilho de `staff_members` | antes e depois de `active` | sim |
| `agenda.released` | `release_future_agenda` | números de folgas e bloqueios liberados | sim (F30) |
| `booking_rules.updated` | gatilho de `establishment_booking_rules` | antes e depois de cada regra | sim (005) |
| `work_schedule.trimmed` | `update_business_hours` com ajuste | por profissional: dias e faixas antes e depois | **novo** |
| `staff_member.data_erased` | `erase_staff_member_data` | só o id do cadastro (sem nome, foto nem texto) | **novo** |
| `catalog_import.applied` | gatilho de `catalog_imports` | resumo com `time_off_released`, `blocks_released` e, se houve, `replaced_salon_edits` e `salon_edited_at` | sim, resumo ampliado |

Edições comuns do catálogo (nome, preço, foto) seguem fora do histórico (spec 004, FR-056).

## 6. Estados e transições

Nenhuma máquina de estados nova. As de serviço (`active` → `paused` → `active`; qualquer →
`deleted`, sem volta; tirado do ar é um campo à parte e não deixa excluir) e de profissional
(`active` ↔ inativo, com o limite ao ativar) são as da 004. O cadastro ganha um fato sem
volta:

```text
ativo ──desativar──▶ inativo ──apagar dados──▶ inativo, data_erased_at gravado
  ▲                     │                               │
  └─────reativar────────┘◀──────────reativar────────────┘   (volta sem foto, apresentação e portfólio)
```

## 7. Privacidade e regra 7.12

| Dado | De quem | O que a exclusão da conta faz | Cópia dos dados | Apagar pela dona (6B) |
|---|---|---|---|---|
| nome de exibição, especialidades, apresentação, foto e portfólio no salão | da profissional | o cadastro perde a ligação e fica no salão (004, FR-017); o resumo passa a avisar ("Seu perfil de profissional no Espaço Dália continua; a dona pode apagá-lo") | `staff_profiles` (novo) | apaga especialidades, apresentação, foto e portfólio; o nome fica |
| motivo interno da folga | do salão | não muda | não entra (é registro do salão) | some com a folga cancelada pela desativação |
| nome da cliente nas prévias | da cliente | a prévia mostra o que a agenda mostra (conta excluída aparece como na agenda, marca `account_deleted`) | n/a (não é guardado) | n/a |

Nenhuma prévia é guardada, e nenhuma resposta das funções novas vai para log, Sentry ou
PostHog com nome de cliente ou de profissional (FR-049, ADR-0023): os eventos de uso levam só
o `kind` e números.

## 8. RLS, GRANT e o que o pgTAP prova

Resumo; a lista completa está em [contracts/policies.md](contracts/policies.md).

- Nenhuma tabela nova exposta à API; `private.salon_catalog_edits` sem GRANT.
- Cada função nova: chamada sem vínculo → `not_found`; com vínculo e sem papel → `forbidden`;
  suporte com acesso → lê e não grava; salão encerrado → lê e não grava
  (`establishment_closed`); salão suspenso → grava e nada fica público.
- Isolamento (`070` ampliado e `160` a `167`): a dona do Salão A não lê nem muda nada do B
  por nenhuma função nova, a prévia do A nunca lista horário do B, nem da mesma profissional
  que atende nos dois (PER-03).
- Apagar dados (`164`): depois da ação, nenhuma linha de `staff_members`, `catalog_photos` ou
  `audit_log` guarda o texto ou a descrição apagados (SC-009).
