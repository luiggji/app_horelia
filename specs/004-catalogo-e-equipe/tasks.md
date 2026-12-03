# Tasks: Catálogo, equipe e identidade do salão de verdade

**Input**: documentos de `specs/004-catalogo-e-equipe/` ([plan.md](plan.md), [spec.md](spec.md),
[data-model.md](data-model.md), [contracts/](contracts/), [research.md](research.md),
[quickstart.md](quickstart.md)), aprovados pelo dono em 24/11/2026 (P1 a P8 com a
recomendação de cada uma).

**Tests**: obrigatórios (constitution, princípio III; `CLAUDE.md`, seções 7 e 11). Cada
migration entra no mesmo commit que os testes pgTAP dela; cada tabela com
`establishment_id` ganha a sua seção em `070_isolation`; cada ViewModel tem `bloc_test`;
cada tela tem widget nos estados de carregando, vazio, sem internet e erro e nos casos da
4.5 ([contracts/app.md](contracts/app.md#casos-do-workflowmd-45)).

**Organização**: a ordem das migrations é fixa (C1 a C12, plano, "Ordem das migrations"),
porque as regras de uma tabela usam as de outra. As fases do banco seguem as migrations,
e cada uma fecha a história que ela prova; o app e a ferramenta vêm depois das leituras
públicas (C9). As histórias da spec são US1 a US10 = US-021 a US-030.

## Formato: `[ID] [P?] [Story] Descrição`

- **[P]**: pode rodar em paralelo (arquivo diferente, sem dependência pendente)
- **[Story]**: história da spec (US1 = US-021 ... US10 = US-030)
- Caminhos a partir da raiz do repositório. "C1" a "C12" são as migrations do plano.

## Regras de toda migration (conferir antes de cada commit)

- Arquivo criado com `npx supabase migration new <nome>` (timestamp depois da última
  migration da `main`); nunca editar migration que já está na `main`.
- Toda tabela nasce na mesma migration com `enable row level security`, as políticas
  (`to authenticated`, sempre com `(select auth.uid())` ou helper) e `grant select` para
  `authenticated`; nada para `anon`; nada para `service_role`; nenhum `insert`, `update`
  nem `delete` direto (a exceção são as colunas do perfil público em `establishments`).
- Toda tabela com `establishment_id`: chave composta para o pai (`unique (establishment_id,
  id)` no pai), trigger `private.guard_establishment_open()`, trigger
  `private.set_updated_at()`, `created_at` e `updated_at`.
- Funções `security definer` com `set search_path = ''` e nomes qualificados; ordem:
  logada (`42501`), registro existe (`P0002`), papel naquele salão (`42501`), salão não
  encerrado (`establishment_closed`), regra (`P0001` com o código de
  [contracts/rpc.md](contracts/rpc.md#códigos-novos-p0001)), mudança. Violação de exclusão
  (`23P01`) nunca sai crua (R17).
- Helpers novos do `private` com `execute` para `authenticated` entram na lista curta de
  `000_foundation`; leituras públicas novas, na lista do `anon`.
- Validação: `npx supabase db reset`, `npx supabase test db` e
  `npx supabase db lint --schema public,private --fail-on error`, tudo verde.
- Commit `feat(db): ...` com `Refs:` dos FR e US no corpo.

---

## Phase 1: Setup (ADR e base dos testes)

**Purpose**: decisões registradas e helpers de cenário para os arquivos 100 a 116.

- [X] T001 Escrever `docs/architecture/adr/0028-catalogo-real-mapa-localizacao-importacao-fotos.md` a partir do rascunho de [research.md](research.md#rascunho-do-adr-0028-catálogo-real-mapa-localização-importação-e-fotos), com status "aceito", as quatro partes (mapa, localização, importação, fotos) e a frase do princípio VII da constitution 0.1.4 (P5) na parte 4 (`docs(adr): ...`)
- [X] T002 [P] Ampliar `supabase/tests/database/001_helpers.test.sql` com os construtores do catálogo, escritos como `postgres` direto nas tabelas: `tests.add_service(establishment, niche_code, name, ...)`, `tests.add_staff(establishment, display_name, profile default null, active default true)`, `tests.add_staff_service(staff, service)`, `tests.set_hours(establishment, weekday, starts, ends)`, `tests.add_photo(establishment, kind, ...)`, `tests.set_plan(establishment, plan_code)` e `tests.error_code(sql)` (a mensagem do erro, ou nulo); cada um criado na migration em que a tabela nasce, com o arquivo de helpers ampliado no mesmo commit

---

## Phase 2: Foundational (C1 a C3: taxonomia, planos e perfil do salão)

**Purpose**: o que todas as histórias usam. Bloqueia as fases seguintes.

### C1: tipos e taxonomia (US9, FR-001 a FR-003)

- [X] T003 Criar `supabase/migrations/<ts>_add_catalog_types_and_taxonomy.sql`: os 6 tipos (`price_mode`: `fixed`, `from`, `on_evaluation`; `service_status`: `active`, `paused`, `deleted`; `time_off_kind`: `day_off`, `vacation`, `block`, `other`; `photo_kind`: `logo`, `cover`, `gallery`, `service`, `staff`, `portfolio`; `amenity`: `wifi`, `coffee`, `parking`, `accessible`; `payment_method`: `pix`, `card`, `cash`); `private.search_fold(text)` `immutable` (minúsculas e `extensions.unaccent` com o dicionário fixo); `private.text_limit(value, max, field)` (`text_too_long` com o campo no `detail`)
- [X] T004 No mesmo arquivo: `niches` (`code` único `[a-z0-9-]`; `name` "de 2 a 60 caracteres"; `image_path` nulo; `position`; `active` padrão `true`) e `service_types` (`unique (id, niche_id)`; `code` único `<nicho>-<tipo>`; `name` "de 2 a 60 caracteres; único no nicho"; `synonyms text[]`; `is_other` "exatamente um por nicho"; `position`; `active`; `search_text` gerado com o nome e os sinônimos dobrados); índices (`niche_id`, `position`) e GIN de trigramas em `search_text`; RLS com leitura para `authenticated`, `grant select` só para `authenticated`
- [X] T005 No mesmo arquivo: carga inicial dos 15 nichos na ordem da VIS-04 e dos tipos com sinônimos da [lista aprovada](data-model.md#lista-inicial-q2b-para-o-dono-aprovar), cada nicho com "Outro" no fim; nenhum termo vetado em lugar nenhum
- [X] T006 No mesmo arquivo: `admin_save_niche(jsonb)`, `admin_save_service_type(jsonb)` (`service_type_in_use` ao mudar o nicho de um tipo em uso, conferido em C4), `admin_set_service_type_active(uuid, boolean)` (`service_type_required` no "Outro"), com `invalid_name` e `already_exists`; só o admin (`42501`)
- [X] T007 [P] [US9] Criar `supabase/tests/database/100_taxonomy.test.sql`: 15 nichos na ordem, cada um com exatamente um "Outro" no fim; nenhum termo vetado em nichos, tipos e sinônimos; `search_fold`; só o admin cria, muda e desativa (dona, profissional, suporte recusados); o "Outro" não desativa; visitante não lê as tabelas
- [X] T008 [P] Ampliar `supabase/tests/database/000_foundation.test.sql` se a lista curta mudar (C1 não acrescenta helper com `execute` para a API)
- [X] T009 Validar e fazer o commit de C1 (`feat(db): add catalog types and the horelia taxonomy`)

### C2: planos e o plano do salão (US2, FR-019, Q4)

- [X] T010 Criar `supabase/migrations/<ts>_add_plans_and_subscriptions.sql`: `plans` (`code` único `botao`, `flor`, `buque`, `jardim`; `name`; `max_active_staff` 1, 3, 5 e nulo; `position`; `active`) com a carga dos 4 planos; `subscriptions` (`establishment_id` único, `plan_id`, `assigned_by`), RLS (dona do salão, admin, suporte com acesso), `grant select` para `authenticated`; trigger de histórico `subscription.plan_set`; `private.plan_limit_of(establishment_id)` (sem linha, o Botão); `admin_update_plan` (`plan_not_found`, `invalid_name`, `invalid_limit`) e `admin_set_establishment_plan` (`plan_not_found`), com a condição `platform_admin`
- [X] T011 [P] [US2] Criar `supabase/tests/database/101_plans.test.sql`: os quatro planos e limites; admin muda limite sem desativar ninguém; plano do salão só pelo admin; a dona lê o do salão dela, gerência e profissional não; sem linha vale o Botão; histórico `subscription.plan_set` exatamente uma vez por mudança
- [X] T012 [P] Ampliar `supabase/tests/database/070_isolation.test.sql` com a seção `subscriptions` e `supabase/tests/database/060_audit_log.test.sql` com `subscription.plan_set`
- [X] T013 Validar e fazer o commit de C2 (`feat(db): add plans and the establishment plan`)

### C3: perfil público do salão, ordem das categorias e cidades (US8, FR-011, FR-030, FR-031, FR-045)

- [X] T014 Criar `supabase/migrations/<ts>_add_establishment_public_profile.sql`: colunas `description` ("até 300 caracteres"), `instagram_handle` ("sem `@`, minúsculas, de 1 a 30 caracteres `[a-z0-9._]`, sem ponto no começo, no fim ou repetido"), `amenities amenity[]`, `payment_methods payment_method[]` (padrão vazio, sem repetidos), `goes_to_client` (padrão `false`), `initials` ("de 1 a 3 letras maiúsculas", sugeridas pelo nome); trigger `private.establishments_validate_profile()` (`invalid_description`, `invalid_instagram`, `invalid_initials`; dobra e ordena as listas); `grant update` por coluna na dona
- [X] T015 No mesmo arquivo: `establishment_niches` (PK `establishment_id`, `niche_id`; `position`) com RLS da equipe, admin e suporte; `reorder_niches(p_establishment_id, p_niche_ids)` só da dona (`invalid_order` para nicho repetido ou inexistente); `cities` (`name`, `state`, `center geography`, `is_default` "exatamente uma", `active`) com Santo Antônio da Platina (padrão, -23,2958 / -50,0778) e Jacarezinho (-23,1608 / -49,9697); `admin_save_city` não entra (o admin acrescenta pelo SQL de plataforma até haver tela; fica registrado como acompanhamento)
- [X] T016 [P] [US8] Criar `supabase/tests/database/102_establishment_profile.test.sql`: validação de descrição, Instagram (com `@` e maiúsculas normalizados; ponto no começo, no fim e repetido recusados), iniciais, listas sem repetidos; só a dona edita (gerência e profissional mudam zero linhas); ordem das categorias; cidades com uma padrão
- [X] T017 [P] Ampliar `supabase/tests/database/031_public_read.test.sql`: a guarda de colunas de `establishments` com as seis colunas novas na lista da tabela; a leitura pública da spec 001 não muda de colunas; e `070_isolation` com a seção `establishment_niches`
- [X] T018 Validar e fazer o commit de C3 (`feat(db): add the public profile of the establishment`)

**Checkpoint**: taxonomia, planos e perfil do salão no banco; as histórias podem começar.

---

## Phase 3: User Story 1 - A dona monta o catálogo de serviços (P1) · US-021

**Goal**: serviços com modos de preço, opções, adicionais, ordem, pausa e exclusão, só
pela dona e só pelas funções.

**Independent Test**: `103_services` passando como dona, gerência, profissional, admin,
suporte e visitante.

- [X] T019 [US1] Criar `supabase/migrations/<ts>_add_services.sql`: `services` com as colunas e regras de [data-model.md](data-model.md#services) (`name` "de 2 a 60 caracteres; único por salão e nicho entre os não excluídos, sem diferença de acento e maiúscula"; `description` "até 300"; `preparation_note` "até 200"; `price_cents` por modo; `duration_minutes` "de 5 a 720"; `options_title` "até 60"; `buffer_after_minutes` "de 0 a 120, padrão 0"; `maintenance_cycle_days` "de 1 a 365"; `status`; `position`; `taken_down_at` e `taken_down_reason`; `import_key`; `deleted_at`), chave composta (`service_type_id`, `niche_id`) para `service_types`; `service_variants` (`name` "de 1 a 40; único no serviço", `duration_minutes` "de 5 a 720", `price_cents` "maior que zero") e `service_addons` (`duration_minutes` "de 0 a 240", `price_cents` "zero ou mais"), ambos por (`establishment_id`, `service_id`); índices da tabela de data-model.md
- [X] T020 [US1] No mesmo arquivo: RLS de leitura (equipe, admin, suporte), `grant select`; trigger de validação por linha; `private.apply_service(establishment, jsonb, capacity)` com as regras do documento (`service_type_inactive`, `invalid_service_name`, `service_name_taken`, `price_required`, `price_not_allowed`, `invalid_price`, `invalid_duration`, `variants_too_few`, `variant_incomplete`, `variants_not_allowed`, `addons_not_allowed`, `too_many_items` acima de 20, `invalid_buffer`, `invalid_maintenance_cycle`, `text_too_long`, `service_deleted`), regravando a mesma linha pelo `id`; opção e adicional que não vieram excluídos logicamente
- [X] T021 [US1] No mesmo arquivo: `save_service`, `set_service_status` (`service_deleted`, `invalid_status_transition`; excluir tira das ligações de C5 quando ela existir: o trigger de C5 cuida) e `reorder_services` (`invalid_order`), só da dona; `admin_save_service_type` passa a conferir `service_type_in_use`
- [X] T022 [P] [US1] Criar `supabase/tests/database/103_services.test.sql`: cada modo de preço; opções (menos de duas, incompleta, sob avaliação com opções); adicionais (sob avaliação com adicional recusado); nome repetido no nicho (com acento e maiúscula diferentes) e aceito em nichos diferentes; tipo de outro nicho recusado pela chave composta; tipo desativado barra serviço novo e mantém o antigo; pausar, reativar no mesmo lugar, excluir sem volta; gerência e profissional recusadas (`42501`); gravar de novo com o mesmo `id` não duplica; salão encerrado (`establishment_closed`); duração e preço de uma escolha (US-021, cenário 6: 2h50 e R$ 260,00)
- [X] T023 [P] [US1] Ampliar `supabase/tests/database/070_isolation.test.sql` com `services`, `service_variants` e `service_addons`: dona do A não lê nem muda o B; documento forjado com opção de um serviço do B recusado pela chave composta
- [X] T024 [US1] Validar e fazer o commit de C4 (`feat(db): add services with variants and add-ons`)

---

## Phase 4: User Story 2 - Equipe, quem faz o quê e o limite do plano (P1) · US-022

**Goal**: profissionais com e sem login, quem faz o quê, limite do plano e convite que
aponta para o registro.

**Independent Test**: `104_staff`, `105_staff_limit` e `106_staff_link` passando.

- [X] T025 [US2] Criar `supabase/migrations/<ts>_add_staff_members.sql`: `staff_members` (`unique (establishment_id, id)`; `profile_id` nulo `on delete set null`, único por salão; `display_name` "de 2 a 40"; `role_short` "até 40"; `role_long` "até 80"; `bio` "até 300"; `active`; `position`; `import_key`) e `staff_services` (PK `staff_member_id`, `service_id`; chaves compostas); índices; RLS (equipe, admin, suporte), `grant select`; `private.my_staff_member_ids()` (`execute` para `authenticated`, na lista curta de `000_foundation`)
- [X] T026 [US2] No mesmo arquivo: trigger `enforce_staff_limit` (`before insert or update of active`, trava a linha do salão, `staff_limit_reached` com o código do plano seguinte no `detail`); trigger de histórico (`staff_member.linked`, `.unlinked`, `.activated`, `.deactivated`); trigger em `services` que tira o serviço excluído de `staff_services`; `private.staff_does_service(staff, service)`
- [X] T027 [US2] No mesmo arquivo: `invitations.staff_member_id` (chave composta), `create_invitation` com `p_staff_member_id` (sai a versão de três parâmetros; `staff_member_required` no papel `professional`; `staff_member_already_linked`) e o trigger `link_staff_member_on_accept` (`after update of status`, liga ao virar `accepted`; `staff_member_already_linked`, `account_already_linked`)
- [X] T028 [US2] No mesmo arquivo: `private.apply_staff_member`, `save_staff_member` (`invalid_display_name`, `text_too_long`, `staff_limit_reached`), `update_staff_profile` (dona ou a própria com login: só `role_short`, `role_long`, `bio`), `set_staff_member_active`, `set_staff_services` (`staff_service_mismatch`), `link_staff_member` (`membership_not_active`, `staff_member_already_linked`, `account_already_linked`) e `unlink_staff_member`
- [X] T029 [P] [US2] Criar `supabase/tests/database/104_staff.test.sql`: cadastro sem login; quem faz o quê; profissional edita só o próprio perfil e não serviços nem outra profissional; vínculo desativado tira a edição; registro em dois salões sem ver um ao outro; serviço excluído sai das ligações
- [X] T030 [P] [US2] Criar `supabase/tests/database/105_staff_limit.test.sql`: limite do Flor (a quarta recusada com `buque` no `detail`); a dona que atende ocupa a vaga do Botão; plano menor não desativa ninguém e só deixa ativar abaixo do limite; reativar no limite recusado; sem plano vale o Botão; Jardim sem limite e sem `detail`
- [X] T031 [P] [US2] Criar `supabase/tests/database/106_staff_link.test.sql`: convite de profissional exige registro; aceite por e-mail e confirmação por link ligam; registro ou conta já ligados recusam o aceite inteiro (nada muda); dona liga a si e à gerência; vínculo inativo recusado; desligar; convite antigo sem registro continua valendo (a exclusão da conta fica para C12, T096)
- [X] T032 [P] [US2] Ampliar `supabase/tests/database/040_team.test.sql` (convite com registro, versão de três parâmetros removida), `060_audit_log.test.sql` (as quatro ações da equipe) e `070_isolation.test.sql` (`staff_members`, `staff_services`; mesma pessoa dona do A e profissional do B)
- [X] T033 [US2] Validar e fazer o commit de C5 (`feat(db): add staff members, services they do and the plan limit`)

---

## Phase 5: User Story 3 - Horários, jornadas, fechamentos, feriados e ausências (P1) · US-023

**Goal**: horário do salão, jornadas dentro dele, fechamentos, feriados, ausências e
"aberto agora" no fuso do salão.

**Independent Test**: `107_hours`, `108_time_off` e `109_open_now` passando.

- [X] T034 [US3] Criar `supabase/migrations/<ts>_add_hours_and_time_off.sql`: `business_hours` e `work_schedules` (`weekday` 1 a 7; `starts_at` e `ends_at` `time`, "`ends_at > starts_at`, `ends_at` até 24:00"; `exclude using gist` sem sobreposição no dia); trigger de constraint adiado `check_schedule_inside_hours` nas duas (`work_schedule_outside_business_hours` com o `detail`, P1); trigger `copy_business_hours` (`after insert` em `staff_members`)
- [X] T035 [US3] No mesmo arquivo: `establishment_closures` (`starts_on`, `ends_on` inclusivos, "no máximo 366 dias", `note` "até 120"), `holidays` (carga de 2026 a 2030: os nove da lei e a Sexta-feira Santa, sem Carnaval nem Corpus Christi, P4), `establishment_holiday_openings`, `staff_time_off` (`kind`, `starts_at`, `ends_at`, "no máximo 366 dias", `all_day`, `reason` "até 200", `created_by`, `deleted_at`; `exclude using gist` entre as vivas da mesma profissional); RLS da [matriz](contracts/policies.md#tabela-por-tabela) (jornada e ausência: a profissional só as dela); `grant select`
- [X] T036 [US3] No mesmo arquivo: `private.is_open_at(establishment, instante)`, `private.closed_days(establishment, de, ate)`, `private.apply_week_hours`; `set_business_hours`, `set_work_schedule` (`invalid_weekday`, `invalid_time_range`, `hours_overlap`, `work_schedule_outside_business_hours`), `add_establishment_closure` (`invalid_closure_range`, `text_too_long`), `remove_establishment_closure`, `set_holiday_opening`, `create_time_off` (dona, gerência e a própria; `invalid_time_off_range`, `time_off_overlaps`; dia inteiro de meia-noite a meia-noite local), `cancel_time_off`; `admin_save_holiday` (`invalid_name`)
- [X] T037 [P] [US3] Criar `supabase/tests/database/107_hours.test.sql`: faixas sobrepostas, invertidas e além da meia-noite recusadas com código (nunca `slot_unavailable`); jornada nasce igual ao horário; jornada fora recusada; reduzir o salão com jornada fora recusado (P1); fechamentos; feriados com e sem abertura; só a dona
- [X] T038 [P] [US3] Criar `supabase/tests/database/108_time_off.test.sql`: dona, gerência e a própria lançam; profissional para outra recusada; dia inteiro em `America/Sao_Paulo` e num fuso com horário de verão; cruzadas recusadas (`time_off_overlaps`); retirada aceita lançar de novo; a colega e o visitante não leem
- [X] T039 [P] [US3] Criar `supabase/tests/database/109_open_now.test.sql`: a tabela de casos de "aberto agora", "fecha às" e "abre às" (faixas, almoço, fechamento, feriado, virada do dia, salão em outro fuso, um fuso com horário de verão); a mesma tabela é usada pelo teste Dart de `Place.openStatus` (T071)
- [X] T040 [P] [US3] Ampliar `070_isolation.test.sql` com `business_hours`, `work_schedules`, `establishment_closures`, `establishment_holiday_openings` e `staff_time_off` (a profissional do A não lê a jornada nem a ausência da colega)
- [X] T041 [US3] Validar e fazer o commit de C6 (`feat(db): add business hours, work schedules and time off`)

---

## Phase 6: User Story 8 (banco) - Fotos, autorização e moderação (P2) · US-028

**Goal**: fotos no Storage e no banco, com limites iguais, declaração e moderação.

**Independent Test**: `110_photos`, `111_storage_policies` e `112_moderation` passando.

- [X] T042 [US8] Criar `supabase/migrations/<ts>_add_catalog_media.sql`: buckets `catalog-media` (público) e `catalog-held` (privado), 15 MB, `image/jpeg`, `image/png`, `image/webp`; `private.can_write_catalog_media(name)` e `private.can_read_catalog_media(name)` (na lista curta); políticas `catalog_media_insert`, `catalog_media_delete`, `catalog_media_select` e `catalog_held_admin` em `storage.objects`, sem `update`
- [X] T043 [US8] No mesmo arquivo: `catalog_photos` (colunas de [data-model.md](data-model.md#catalog_photos); `path` com formato e prefixo conferidos; `description` "até 150"; `title` "obrigatório, até 40" no portfólio; `tag` "até 16"; únicos parciais do logo, da capa, da foto do serviço e da profissional) e `photo_authorizations` (uma por foto); RLS (declarações: dona e quem declarou); triggers `enforce_photo_limits` (`photo_limit_reached`: 12 na galeria, 30 por portfólio) e `sync_brand_paths` (`establishments.logo_path` e `cover_path`); `revoke update (logo_path, cover_path)`
- [X] T044 [US8] No mesmo arquivo: `private.apply_photo`, `add_photo` (`invalid_media_path`, `photo_limit_reached`, `photo_authorization_required`, `portfolio_service_required`, `portfolio_service_not_done`, `text_too_long`; substitui logo, capa, foto do serviço e da profissional e devolve os caminhos), `update_photo`, `reorder_photos`, `delete_photo` (devolve as duas versões), `list_replaced_media`; `private.service_image_path` e `private.staff_photo_path`
- [X] T045 [P] [US8] Criar `supabase/tests/database/110_photos.test.sql`: limites por tipo; declaração obrigatória em `staff` e `portfolio`; portfólio com serviço que ela faz; logo e capa atualizam `establishments`; apagar devolve os caminhos; a dona não edita mais `logo_path` direto; a profissional só as dela
- [X] T046 [P] [US8] Criar `supabase/tests/database/111_storage_policies.test.sql`: dona envia no próprio prefixo e não no de outro; profissional só em `staff/<dela>/`; visitante não lista; ninguém sobrescreve; `catalog-held` só admin; `delete` provado com `storage.allow_delete_query` ligado na transação (a proteção do Supabase contra apagar por SQL fica de fora do que se prova)
- [X] T047 [P] [US8] Ampliar `030_establishments.test.sql` (logo e capa só por foto) e `070_isolation.test.sql` (`catalog_photos`, `photo_authorizations` e a seção dos arquivos)
- [X] T048 [US8] Validar e fazer o commit de C7 (`feat(db): add catalog photos, authorizations and storage buckets`)
- [X] T049 [US8] Criar `supabase/migrations/<ts>_add_catalog_moderation.sql`: `admin_take_down_photo`, `admin_restore_photo`, `admin_take_down_service`, `admin_restore_service` (`reason_required`, `reason_too_short` abaixo de 10, `already_taken_down`, `not_taken_down`); histórico `moderation.taken_down` e `moderation.restored` com o motivo
- [X] T050 [P] [US8] Criar `supabase/tests/database/112_moderation.test.sql` e ampliar `060_audit_log.test.sql`: tirar do ar e devolver foto e serviço, com motivo; a dona vê o motivo e não desfaz; histórico exatamente uma vez
- [X] T051 [US8] Validar e fazer o commit de C8 (`feat(db): add catalog moderation`)

---

## Phase 7: User Story 4 - Isolamento e leitura pública (P1) · US-024

**Goal**: o público lê só o que a spec diz, pelas oito funções; o envio para análise
confere as chaves novas.

**Independent Test**: `113_public_read`, `114_search`, `115_public_shape` e as seções de
`070_isolation` passando.

- [X] T052 [US4] Criar `supabase/migrations/<ts>_add_public_catalog_reads.sql`: helpers de visibilidade (`private.establishment_is_listed`, `private.visible_service_ids`, `private.visible_staff_ids`, `private.is_bookable_service`, `private.place_summary`); `list_public_taxonomy`, `search_public_places` (filtros, ordens, relevância `0,6 × texto + 0,4 × proximidade`, cidade do título, `location_required`, `invalid_filter`), `suggest_public_search`, `get_public_place`, `list_public_services`, `get_public_service`, `list_public_team`, `get_public_staff_member`, com as chaves de [contracts/public-read.md](contracts/public-read.md); `list_public_establishments` exige serviço visível; índices GIST em `location` e de trigramas
- [X] T053 [P] [US4] Criar `supabase/tests/database/113_public_read.test.sql`: cada leitura com salões em cada situação; serviço sem profissional, profissional sem serviço, salão sem serviço visível (fora das listas, abre pelo endereço com `has_visible_services` falso); portfólio com serviço fora do ar sai sem serviço; `home_service` sem rua e com o ponto arredondado também na distância; nada do FR-052 em resposta nenhuma
- [X] T054 [P] [US4] Criar `supabase/tests/database/114_search.test.sql`: as 30 buscas do SC-007 ([quickstart.md](quickstart.md#4-busca-sc-007)); filtros; ordens; relevância pela fórmula; sem localização; alternativas da busca vazia; sugestões com contagem por tipo; códigos de filtro inválido
- [X] T055 [P] [US4] Criar `supabase/tests/database/115_public_shape.test.sql`: as chaves de cada resposta iguais às listas do contrato
- [X] T056 [P] [US4] Ampliar `000_foundation.test.sql` (as oito leituras na lista do `anon`) e `031_public_read.test.sql` (lista exige serviço visível)
- [X] T057 [US4] Validar e fazer o commit de C9 (`feat(db): add the public catalog reads and search`)
- [X] T058 [US4] Criar `supabase/migrations/<ts>_extend_review_requirements.sql`: `private.missing_requirements` com as chaves `service`, `business_hours`, `cover`, `accent_color` (onze no total), mesma assinatura
- [X] T059 [P] [US4] Ampliar `030_establishments.test.sql` e `050_platform_review.test.sql`: envio e aprovação conferem as onze chaves
- [X] T060 [US4] Validar e fazer o commit de C10 (`feat(db): require catalog items before review`)

---

## Phase 8: User Story 5 - Importação do catálogo (P1) · US-025

**Goal**: o admin importa a planilha da dona, tudo ou nada, com todos os erros.

**Independent Test**: `116_import` passando e a importação local de ponta a ponta
([quickstart.md](quickstart.md#3-importação-de-ponta-a-ponta-banco-local)).

- [X] T061 [US5] Criar `supabase/migrations/<ts>_add_catalog_import.sql`: `catalog_imports` (RLS: dona e admin; histórico `catalog_import.applied`); `admin_get_import_state` (`establishment_not_imported`), `admin_import_catalog(p_document, p_submit)` com os passos de [contracts/import.md](contracts/import.md#admin_import_catalogp_document-jsonb-p_submit-boolean-default-false-returns-jsonb) (dona por e-mail: `owner_account_not_found`, `owner_account_not_eligible`; salão novo em `draft` e `listed = false`; cada item pelas `private.apply_*` com o erro em `{sheet, row, field, code}`; regras de conjunto; convites da equipe e `e_a_dona`, P8; o que saiu fica pausado ou inativo, foto apagada, P7; `import_invalid` com a lista), `admin_set_listed` (motivo obrigatório)
- [X] T062 [P] [US5] Criar `supabase/tests/database/116_import.test.sql` com os casos de [contracts/import.md](contracts/import.md#testes) e ampliar `060_audit_log.test.sql` e `070_isolation.test.sql` (`catalog_imports`)
- [X] T063 [US5] Validar e fazer o commit de C11 (`feat(db): add the catalog import`)
- [X] T064 [US5] Criar o pacote `tools/catalog_import/` no workspace (`pubspec.yaml` da raiz e do pacote, `analysis_options.yaml`), com `supabase`, `image`, `excel` e `args` em versões fixadas (ADR-0028); `bin/catalog.dart` com os comandos `template`, `check`, `import`, `list`, `plan`, `approve`, `publish`, `takedown`, `restore`, `reconcile`, `niche-images`
- [X] T065 [P] [US5] `tools/catalog_import/lib/sheet/`: leitura da planilha pelo nome da coluna (colunas fora de ordem, célula vazia, número com vírgula, hora `9:00` e `09:00`, duração `1h30`), erros com aba, linha e coluna; o modelo `catalogo-horelia.xlsx` com as listas de escolha e a aba "Como preencher" (inclusive `email`, `papel` e `e_a_dona` da aba Equipe, P8, e o texto da declaração, versão `2026-11`)
- [X] T066 [P] [US5] `tools/catalog_import/lib/photos/`: JPEG, PNG e WebP até 15 MB (HEIC recusado com a orientação, P6), versões de 2.048 e 800 px em JPEG (qualidade 82 e 80), SHA-256 da origem, envio com nome aleatório e apagamento do que foi enviado quando o banco recusa
- [X] T067 [P] [US5] `tools/catalog_import/lib/remote/`: entrada do admin pelo código por e-mail com a chave publicável lida de `apps/cliente/config/<env>.json` (sem chave secreta nem token por parâmetro), montagem do documento, chamadas às funções e o `reconcile`
- [X] T068 [P] [US5] Testes em `tools/catalog_import/test/` (leitura, erros, fotos, documento, `check` sem banco) e a planilha de exemplo com os três salões da demonstração
- [X] T069 [US5] Importação local de ponta a ponta com a planilha de exemplo (`import --env local`), conferida pelo `list`; commit `feat(catalog_import): ...` (escopo novo pedido ao orquestrador, se o commitlint recusar)

---

## Phase 9: User Story 7 - Perfil do lugar e da profissional de verdade (P2) · US-027

**Goal**: o perfil, os serviços, a equipe e as fotos de um salão real abrem pelo
endereço, atrás de `HORELIA_REAL_DATA`.

**Independent Test**: os testes de [contracts/app.md](contracts/app.md#testes-do-app) do
perfil e o roteiro do quickstart (seção 6).

- [X] T070 [US7] `apps/cliente/lib/app/features.dart` (`AppFeatures`, padrão por flavor) e o campo `HORELIA_REAL_DATA` nos `config/*.example.json`; `SupabaseClient` e as fontes no `app/di/injector.dart`
- [X] T071 [P] [US7] Mudanças de entidade da [tabela](contracts/app.md#o-que-muda-nas-entidades) do perfil (`distanceMeters` `int?`, `PlaceAddress.street` `String?` e `city`, `tagline` `String?`, `closedDays`, `DayHours.ranges`, `goesToClient`, `hasServices`, `Professional.role` e `bio` vazios, `PortfolioItem.serviceId` vazio) com as telas que as usam; `Place.openStatus(nowUtc)` com a mesma tabela de `109_open_now`
  - Feito: `DayHours.ranges` com `OpenRange` (os getters `opensAt` e `closesAt` ficam para a demonstração), `Place.isClosedOn` e a tabela de `109_open_now` em `place_open_now_test.dart`. Sem rua, o "Como chegar" some no topo e na aba Sobre; sem localização, a linha da nota e da distância some quando não há nota. As duas linhas de `booking` que liam `street` passaram a juntar o que existe (mudança mínima na área da frente 40).
- [X] T072 [P] [US7] `features/establishment/data/`: `PublicCatalogService` (funções de public-read.md, `POST`, endereços das fotos por `getPublicUrl`), DTOs freezed e `json_serializable`, mappers (endereço do `home_service`, imagem do nicho, texto automático das fotos do ARB, opções com preços iguais e diferentes), `SupabasePlaceRepository` e `CatalogPlaceRepository` (os três salões de demonstração continuam na demonstração), tudo por `guardSupabase`
  - Feito: `CatalogSource` (rpc e `getPublicUrl`) entra por `configureDependencies(catalog:)` e só é registrado com `HORELIA_REAL_DATA` ligada. Desvios: o salão sem cor fica com o ameixa da Horélia; foto, capa, serviço e nicho sem imagem mostram a superfície neutra do `horelia_ui` (`HNeutralImage`, token `line`), e logo e foto da profissional sem imagem mostram as iniciais (DS-02); o texto automático da foto da profissional não foi usado (a entidade não tem descrição de foto). `json_serializable` com `field_rename: snake` em `apps/cliente/build.yaml`.
- [x] T073 [US7] Estado `comingSoon` no `BookingViewModel` e no `WaitlistViewModel` para salão real (aviso do DS-06, por botão ou por link, FR-050) e o aviso "Em breve" no `horelia_ui` com golden
  - Não se aplica mais (conferido em 02/12/2026): a agenda real da spec 005 (T102, frente 40) marca horário em salão real de verdade, então não há aviso "Em breve" para mostrar no agendar nem na lista de espera; nenhum estado `comingSoon` existe no `BookingViewModel` nem no `WaitlistViewModel`.
  - Não feito: o `BookingViewModel` e o `WaitlistViewModel` são da frente 40 (spec 005, mesma chave), que troca a agenda de demonstração pela real e tira o `comingSoon`. Decidido pelo orquestrador (26/11): fica com a frente 40.
- [X] T074 [P] [US7] Testes: unitários dos mappers e repositórios; `bloc_test` do perfil ("sem serviços no momento", `comingSoon`); widget de cada tela em carregando, vazio, sem internet, erro, sem distância, sem rua, sem frase, textos no limite com fonte 2×, e os casos da 4.5 (aberta por link, parâmetro ruim, fuso); golden de página sem reticências
  - Feito em parte: unitários de mappers, `SupabasePlaceRepository` e `CatalogPlaceRepository`; widget do perfil sem distância, sem rua, sem frase, almoço e feriado; profissional sem especialidade e sem apresentação (o `HProfessionalCard` esconde a especialidade vazia). O nome e a frase do topo do perfil quebram inteiros (`HWrapText`, capa cresce com `coverHeightFor`), e o nome do serviço e a especialidade no cartão também; o golden `cli_20_place_services_large` foi atualizado. O `HProfessionalOption` (passo "Com quem?", área da frente 40) ainda corta nome e especialidade em duas linhas.

---

## Phase 10: User Story 6 - Início e Descobrir de verdade (P2) · US-026

**Goal**: nichos, "Perto de você", busca, sugestões, filtros e ordens reais, com
localização arredondada.

**Independent Test**: os testes do Descobrir e do Início de contracts/app.md e as 30
buscas do SC-007 no teste Dart do repositório.

- [X] T075 [US6] `features/permissions/data/`: `DeviceLocationService` (`geolocator`, ADR-0028, 5 s, arredonda a três casas, nada em log, Sentry ou PostHog) e textos de permissão em `android/` e `ios/`
  - Feito: `geolocator` 14.1.2 fixado; `DeviceLocationService` (5 s, três casas, nada guardado), `DeviceLocationRepository` (leitura em memória por 5 min) e `DevicePermissionsRepository` (só a localização é real; notificações seguem na demonstração). Textos de permissão no `AndroidManifest.xml` e no `Info.plist`.
- [X] T076 [P] [US6] `features/discover/data/`: `SupabaseSearchRepository` (`SearchResults.locationKnown`, `SearchFilters.area`, códigos `location_required` e `invalid_filter` em `ConflictCodes` do `horelia_core`), `RecentSearchesStore` (`shared_preferences`, até seis); chip "Horário hoje" e seção "Quando" escondidos com o catálogo real (P2)
  - Feito: `ConflictCodes.locationRequired` e `invalidFilter`; `DiscoverOptions` (sem "Horário hoje" e "Quando" e sem a troca Lista e Mapa com o catálogo real); "Mais perto" e "Distância" desligados sem localização, com o convite nos filtros, e a busca refeita sem eles quando o banco recusa com `location_required`. `HSearchField.maxLength` limita a busca a 100 caracteres. As buscas recentes somem ao sair da conta, ao abandonar o cadastro, na exclusão e na sessão encerrada pelo servidor (`DeviceEntryStore.clearPersonalData`).
- [X] T077 [P] [US6] `features/home/data/repositories/catalog_home_repository.dart` (nichos com `listed_place_count > 0` e "Perto de você" reais; o resto da demonstração); favoritos de salões reais em memória e na aba pela busca com `p_place_ids` (P3)
  - Feito: `CatalogHomeRepository` e `CatalogFavoritesRepository` (P3). O "Ver no mapa" do Início continua e cai no aviso calmo do mapa.
- [x] T078 [P] [US6] Testes: `bloc_test` do Descobrir com e sem localização, filtro recusado, busca vazia com alternativas; widget nos estados e na 4.5 (trocar filtro refaz a busca, falha mantém texto e filtros); teste Dart com as 30 buscas do SC-007; Patrol contra a pilha local com a planilha de exemplo (com e sem localização)
  - Dá para fazer agora (conferido em 02/12/2026): falta o teste Dart das 30 buscas do SC-007 (a lista já está no pgTAP, em `supabase/tests/database/114_search.test.sql`, e pode ser reaproveitada) e um cenário Patrol do Descobrir contra a pilha local com a planilha de exemplo, com e sem localização. Tamanho M.
  - Feito em parte: `bloc_test` do Descobrir e dos filtros com e sem localização, filtro recusado e vazio com alternativas; widget dos chips e do mapa indisponível. Faltam o teste Dart das 30 buscas do SC-007 e o Patrol contra a pilha local.
  - Em 03/12/2026 (F63): teste Dart das 30 buscas do SC-007 em `test/features/discover/data/repositories/sc007_searches_test.dart` (lista conferida contra o pgTAP 114; contra a pilha local com `HORELIA_SC007_DB_URL`: 30 de 30). Falta só o Patrol do Descobrir contra a pilha local (F67 escreve; o orquestrador roda no `e2e.yml`).
  - Em 03/12/2026 (F67): Patrol do Descobrir escrito, E26 (com localização) e E27 (sem), em `apps/cliente/integration_test/catalog/` (`685eb71`), com a planilha de exemplo importada pelo servidor auxiliar (`POST /catalog/sample`, `2a5ecbb`). Compila; **falta a primeira rodada verde no `e2e.yml`**. Risco conhecido: a posição falsa do E26 pode não chegar ao app (o conserto seria fixar a posição do emulador pelo servidor auxiliar).
  - Em 03/12/2026 (F54): **E26 e E27 verdes no `e2e.yml`** (rodada `47039305259`, só a pasta `catalog/`, 2 de 2, commits na `main` até o `b2d1c009`). No emulador a permissão de localização é dada por comando pelo servidor auxiliar (o Patrol não enxerga o diálogo do Android nessa imagem; o app pede e o Android abre o pedido, visto na rodada `47036008529`) e a posição é fixada por ele; a busca é enviada pelo próprio campo, a lista rola até o cartão e o perfil é conferido pelas abas (nome e frase ficam sobre a capa, sem toque, de propósito). Não rodou: a suíte inteira junta depois dessa mudança (última inteira: `47021088190`). O diálogo de verdade fica para a bancada no celular.

---

## Phase 11: User Story 10 - Mapa de verdade (P3) · US-030

**Goal**: o mapa do Google com os mesmos resultados, quando houver a chave.

**Independent Test**: roteiro do quickstart (seção 6, "Mapa"), com a chave do dono.

- [ ] T079 [US10] `features/discover/ui/widgets/google_discover_map.dart` com `google_maps_flutter` (ADR-0028), chaves por plataforma dos `dart-defines` (Gradle, `xcconfig` gerado, script injetado na web), estilo e pinos no `horelia_ui` com golden; "Buscar nesta área" com `area`; sem chave, a troca Lista e Mapa some (Q11). Depende do Google Cloud do dono (plano, item 11)
  - Espera as chaves do Google Maps (uma por plataforma), que dependem do projeto do dono no Google Cloud (conferido em 02/12/2026).
  - Feito em parte: sem a chave do mapa (o Google Cloud do dono ainda não existe), a troca Lista e Mapa some com o catálogo real e o mapa aberto por link mostra "O mapa chega em breve" com a volta para a lista. O `google_maps_flutter`, as chaves por plataforma, o estilo e os pinos ficam para quando houver a chave.
  - Em 03/12/2026 (F72): **feito no Android e na `main`** (`25aa3d58` o pacote `google_maps_flutter` 2.20.0; `bbd8981a` estilo e pinos no `horelia_ui` com golden; `f09e5e30` a chave `GOOGLE_MAPS_ANDROID_KEY` do `config/<env>.json` até o manifesto pelo Gradle; `97425056` o mapa, "Buscar nesta área" e "Centralizar em mim"; `9c91a34e`). Sem chave, tudo como antes. Cliente 2.810 testes, `horelia_ui` 325; APK montado pelo CI com o pacote (`47200187164`). **Falta para fechar:** a prova no celular com a chave de verdade (roteiro M1 a M9 em `docs/engineering/bancada-no-celular.md`, seção 4.4), o iPhone e a web (as chaves `GOOGLE_MAPS_IOS_KEY` e `GOOGLE_MAPS_WEB_KEY` já têm campo, sem uso) e passar a chave no `config/stg.json` que o `main.yml` monta.

---

## Phase 12: User Story 9 - Taxonomia no app (P3) · US-029

- [X] T080 [US9] `Niche.id` como código da Horélia e `ServiceSuggestion.name` como nome do tipo, lidos de `list_public_taxonomy` e `suggest_public_search`; imagem do nicho pelo `image_path` ou o fundo neutro (o banco já está em C1, T003 a T009)
  - Feito: `Niche.id` é o código, os nichos com `listed_place_count > 0` vão para o Início, e `ServiceSuggestion.name` é o nome do tipo.

---

## Phase 13: C12 (depois da migration 10 da spec 003)

- [X] T081 Criar `supabase/migrations/<ts>_add_staff_unlink_on_account_deletion.sql`: trigger `private.detach_staff_records()` em `profiles` (`after update of deleted_at`) que desliga os registros (Q5d), com `staff_member.unlinked`
- [X] T082 [P] Ampliar `supabase/tests/database/106_staff_link.test.sql` com a exclusão da conta e validar; commit `feat(db): unlink staff records when an account is deleted`

---

## Phase 14: Polish & Cross-Cutting Concerns

- [X] T083 `supabase/seed.sql`: catálogo dos salões fictícios (serviços com opções e adicionais, equipe, quem faz o quê, horários, um feriado aberto, um fechamento, ausências, sem fotos) e a conta de admin de teste (`.test`); `chore(db): seed the demo catalog`
- [X] T084 [P] `supabase/perf/catalog_volume.sql` (50 salões, 80 serviços e 20 profissionais por salão, 30 fotos de portfólio) e as medidas com `explain analyze` contra as metas de public-read.md
- [X] T089 Otimizar `search_public_places`, `suggest_public_search` e `list_public_team` até as metas de [public-read.md](contracts/public-read.md#metas-de-desempenho-sc-005), medindo com `supabase/perf/catalog_volume.sql`: na medida de 24/11/2026 (50 salões, 80 serviços e 20 profissionais por salão, 30 fotos de portfólio cada), p95 de 1,2 a 1,6 s na busca (meta 150 ms), 504 ms nas sugestões (meta 80 ms) e 420 ms na equipe (meta 120 ms); perfil (33 ms) e serviços (15 ms) dentro da meta. Primeiro passo: calcular os serviços visíveis uma vez por consulta (hoje `private.visible_service_ids` e `private.service_is_vetoed` rodam por linha), depois índice, e só então a visão materializada da R18
- [X] T085 [P] `docs/architecture/ARCHITECTURE.md` seções 6 (tabelas e colunas), 10 (`search_public_places`) e 11 (buckets e limites iguais); `supabase/README.md` (buckets, testes 100 a 116, importação, `reconcile`)
- [x] T086 [P] Pedidos ao orquestrador: `CLAUDE.md` (ferramenta e comandos), `docs/ROADMAP.md`, `docs/product/decisions.md` (P1 a P8), spec 001 (`data-model.md`, `contracts/`), spec 002 (nota do FR-005), a tabela "O que muda nas interfaces" desta spec (as quatro entidades acrescentadas), `docs/engineering/chaves-e-segredos.md` (três chaves do Maps)
  - Dá para fazer agora, pelo orquestrador (conferido em 02/12/2026). Já feito: `CLAUDE.md` (ferramenta e comandos) e `docs/product/decisions.md` (planos 003 a 005). Falta: marcar Catálogo e Equipe no `docs/ROADMAP.md` (Fase 2), a nota do FR-005 na spec 002, as três chaves do Maps em `docs/engineering/chaves-e-segredos.md` (hoje há uma linha só), a spec 001 (`data-model.md`, `contracts/`) e a tabela "O que muda nas interfaces" desta spec. Tamanho P.
  - **Feito em 03/12/2026** (F65, depois da conferência de leitura): spec 001 com o que a 004 mudou (`data-model.md`, `contracts/rpc.md`, `policies.md`, `data-api.md`), nota do FR-005 na spec 002, as quatro entidades na tabela de interfaces da spec 004 e as três chaves do Maps em `chaves-e-segredos.md`. `CLAUDE.md`, `ROADMAP.md` e `decisions.md` já estavam.
- [x] T087 `/security-review` e `anthropic-skills:supabase-security` com foco nas leituras públicas, nas políticas do Storage e na importação; achados viram tarefas nesta lista
  - Feito em 24/11/2026: duas revisões antes da nuvem. A primeira deixou as correções `e644aaa` (limites das leituras públicas), `05beca6` (arquivos do bucket por salão) e `9a3dc28` (importação só mexe no que uma importação escreveu), entre outras; a segunda (frente 36, sobre `b508e43`) está nas notas abaixo, com os achados A a E corrigidos e provados no pgTAP.
- [x] T088 `/speckit-converge` contra o código e o roteiro do quickstart
  - Feito em 02/12/2026 (frente F55, só leitura): nenhum achado crítico nem alto e nenhuma violação da constitution. Quatro lacunas parciais no app viraram a Phase 15 (T092 a T095). O banco, a importação e as leituras do catálogo real batem com a spec no que foi lido. Não foi conferido rodando: se as migrations das specs 005 e 007, que refazem as leituras públicas, mantêm o arredondamento da FR-047 e as exclusões da FR-052 (cabe ao pgTAP 113 e 115 no CI).

---

## Dependencies & Execution Order

- C1 → C2 → C3 → C4 → C5 → C6 → C7 → C8 → C9 → C10 → C11, nessa ordem; cada migration
  só é commitada com os testes dela verdes. C12 espera a migration 10 da spec 003 na `main`.
- O seed (T083) vem depois de C11. A ferramenta (T064 a T069) depende de C11; o app
  (T070 em diante) depende de C9 e C10.
- US9 (banco) está na fundação; US4 fecha depois das fotos (C7) porque as leituras
  públicas devolvem as fotos.

## Parallel Opportunities

- Dentro de cada migration, os arquivos de teste [P] são escritos ao lado da migration,
  mas o commit espera todos.
- A ferramenta (Phase 8, depois de T063) e o app (Phases 9 e 10) são frentes paralelas,
  em worktrees próprias.

## Implementation Strategy

1. Banco (C1 a C11) numa frente só, validado no local, levado para a `main` de uma vez
   pelo orquestrador: todo push com migration aplica na nuvem.
2. A ferramenta de importação, para o dono importar os salões de teste na nuvem.
3. O perfil do lugar real (US7), depois o Início e o Descobrir (US6), depois o mapa (US10).
4. C12 numa integração própria.

---

## Notas da implementação do banco (frente 32, 24/11/2026)

C1 a C11 escritas e validadas no banco local (`db reset`, `test db` com 869 testes em 30
arquivos, `db lint` sem erro). O que mudou em relação ao plano e aos contratos:

- **Sem índice de trigramas no nome de `establishments`**: a dona edita a linha direto, e
  a expressão de um índice roda com o privilégio de quem edita, que não executa
  `private.search_fold`. Com até 50 salões por cidade, o nome é lido em sequência (R18).
- **Códigos novos**, fora da lista de [contracts/rpc.md](contracts/rpc.md#códigos-novos-p0001):
  `title_required` (foto do portfólio sem título), `service_type_not_found`,
  `holiday_not_found` e `invalid_document` (importação). Tipo de serviço inexistente em
  `save_service` responde `P0002` (`not_found`).
- **Sem trigger de validação por linha em `services`**: as regras ficam em
  `private.apply_service`, e as `check` da tabela são a segunda barreira.
- **Histórico das ações novas** provado nos arquivos de cada uma (`101`, `104`, `106`,
  `112`, `116`); o `060` só ganhou o `staff_member.linked` do aceite.
- **Storage sem `update`**: o `move` do Storage pede `update`, então a ferramenta tira do
  ar e devolve com cópia e apagamento (`catalog-held` e `catalog-media`).
- **Logo e capa que saem da planilha** também são apagados na importação seguinte (P7
  vale para toda foto); a chave de importação da foto é única só entre as vivas.
- **`best_rated`** não exige localização: ordena pela distância até a referência, como
  `nearest`, até a spec de avaliações.
- **Termos vetados** (FR-001) devolvem a busca vazia mesmo com "botox capilar" entre os
  sinônimos aprovados de Progressiva; só a busca por "botox capilar" encontra.
- **`create_invitation`** de três parâmetros saiu; os testes da spec 001 (`040`, `060`)
  passaram a convidar profissional com o registro.
- **`tests.complete_catalog`** (helper novo): os testes da spec 001 que enviam para
  análise ou aprovam completam o catálogo (C10).
- **Migrations renumeradas** (pedido do orquestrador, 24/11/2026): as onze vêm depois da
  última da spec 003 (`20261124182200`), de `20261124190000_add_catalog_types_and_taxonomy`
  a `20261124191000_add_catalog_import`, na mesma ordem.
- **App, primeira parte**: `AppFeatures` (T070) registrado no get_it, lido na subida, e o
  `PublicCatalogService` (parte de T072) com os nomes dos parâmetros das oito leituras e a
  posição arredondada; ainda sem registro no DI, que entra com os repositórios reais e as
  mudanças de entidade (T071).
- **T089, desempenho das leituras públicas** (`supabase/perf/catalog_volume.sql`, 50 salões,
  80 serviços e 20 profissionais por salão, 30 fotos de portfólio cada, p95 de 30 execuções
  no banco local):

  | Leitura | Antes | Depois | Meta |
  |---|---|---|---|
  | `search_public_places` (texto, localização, "Mais perto") | 1.590 ms | 142 a 146 ms | 150 ms |
  | `search_public_places` (erro de digitação, preço, relevância) | 1.571 ms | 93 a 127 ms | 150 ms |
  | `search_public_places` (sem texto) | 1.201 ms | 70 a 82 ms | 150 ms |
  | `suggest_public_search` | 504 ms | 25 a 27 ms | 80 ms |
  | `get_public_place` | 33 ms | 20 a 22 ms | 80 ms |
  | `list_public_services` | 15 ms | 8 ms | 120 ms |
  | `list_public_team` | 420 ms | 41 a 42 ms | 120 ms |

  O que mudou: a visibilidade virou uma view em `private` (`visible_services`,
  `visible_staff`) lida uma vez por consulta, no lugar de uma função por linha; o termo
  vetado, o nome dobrado e o `tsvector` do nome ficam guardados em colunas geradas de
  `services` (`is_vetoed`, `search_name`, `search_tsv`) e o vetado também em
  `service_variants` e `service_addons`; a busca compara cada palavra uma vez por tipo,
  nicho e nome de serviço, agrupa preços e notas por salão e entrega ao resumo do lugar o
  preço e os nichos que já tem. Os limites de entrada, os termos vetados, só salões
  aprovados e listados e as chaves das respostas continuam (`113`, `114`, `115`). A busca
  com texto e localização fica perto da meta: a próxima medida, se ela passar no aparelho,
  é o índice de trigramas no `search_name`.

## Notas da nova revisão de segurança (frente 36, 24/11/2026)

A revisão de `b508e43` deixou cinco achados no banco, corrigidos nas próprias migrations
(nenhuma foi aplicada) e provados no pgTAP:

- **A. Cota por dona, em bytes, com os salões encerrados**: a cota de `catalog-media`
  passou do salão para a dona da organização, somando todos os salões dela, inclusive os
  encerrados (400 arquivos e 300 MB antes de qualquer aprovação; 3.000 arquivos e 2 GB
  depois), contando o tamanho que a API do Storage declara. Os buckets aceitam até 5 MB
  por arquivo (só as versões publicadas). `admin_list_closed_media` lista os arquivos de
  salão encerrado para o `reconcile` apagar. A conferência trava a cota da dona, mas a
  API do Storage confere num savepoint que ela desfaz: dois envios ao mesmo tempo ainda
  podem passar da cota em um arquivo cada ([policies.md](contracts/policies.md#storage)).
  Testes em `111`.
- **B. Uma foto, um arquivo**: a linha de `catalog_photos` nunca muda de `path`
  (`apply_photo` e o trigger `catalog_photos_keep_path`). Escolhido no lugar de uma tabela
  com todos os caminhos já usados porque o `path` já é único na tabela e a foto excluída
  fica (exclusão lógica): com o arquivo fixo na linha, a regra "nome que uma linha usou
  nunca volta" de `can_upload_catalog_media` passa a cobrir tudo, sem tabela nova. Pelo app,
  outro arquivo para a mesma foto é `invalid_media_path` com `path_changed`; na importação,
  a foto do código é excluída e uma linha nova entra. Uma declaração de autorização por
  foto. Testes em `110` e `116`.
- **C. Foto tirada do ar fica com o admin**: a substituição de logo, capa, foto do serviço
  e da profissional pula a tirada do ar (os índices de "uma só" contam só as publicadas),
  a dona não apaga o arquivo de nenhuma foto tirada do ar, excluída ou não, e
  `admin_restore_photo` devolve excluída a foto que foi substituída enquanto estava fora
  do ar. Na importação, o código de uma foto tirada do ar ganha foto nova com outro arquivo
  e `taken_down` com o mesmo arquivo de origem; `admin_get_import_state` diz qual é a foto
  de cada código. Testes em `112` e `116`.
- **D. Termos vetados**: `private.is_vetoed_text` substitui `is_vetoed_query` e lê o texto
  cru (acento, maiúscula, dígito por letra, sinal dentro da palavra, letras soltas e letra
  repetida), com uma conferência conservadora de uma letra de distância só para os termos
  longos e palavras de oito letras ou mais. "Harmonização" passou a valer só como
  substantivo (`harmoni[sz]ac`): o verbo "harmoniza" é como o visagismo fala e era recusado.
  "Preenchimento" continua vetado em qualquer contexto, como manda a lista de
  [data-model.md](data-model.md) (sem exceção para sobrancelha): "preenchimento de
  sobrancelha" é recusado e fica como pergunta ao dono. Vale também para especialidade e
  apresentação da profissional (trigger em `staff_members`) e para descrição e frase do
  salão (trigger de validação de `establishments`). Testes em `100` (nenhum nome ou
  sinônimo da lista aprovada é recusado; palavras comuns de beleza passam), `102`, `103`,
  `104` e `114`.
- **F. Nome do arquivo**: o caminho exige os ids no formato canônico e o nome no formato
  de um uuid aleatório (versão 4, minúsculas), na política do Storage, na `check` de
  `catalog_photos.path` e em `apply_photo`; 36 hífens não passam mais. Testes em `110` e
  `111`.
- **E (C12)** feita na integração com a spec 003 (24/11/2026): trigger em `profiles.deleted_at` desliga os registros, também em salão encerrado (T081, T082).
- **Desempenho da busca com texto e localização** (a revisão mediu p95 de 183 ms, meta
  150 ms, numa máquina ocupada). O índice de trigramas em `services.search_name` não
  ajuda: com 4.000 serviços o planejador lê a tabela em sequência (o filtro custa cerca de
  9 ms) e não usa o índice, então ele não entrou. O que pesava era chamar funções com
  `search_path` próprio (nunca embutidas) uma vez por linha: `private.word_matches` por
  serviço visível e palavra, e `private.search_doc` por sinônimo de cada serviço achado.
  A busca agora escreve a regra do nome por extenso e dobra os sinônimos uma vez por tipo
  (`search_public_places`, C9); a versão de três parâmetros de `word_matches`, que ficou
  sem uso, saiu. Mesmas respostas (conferido lado a lado). Medidas no banco local, com
  outra frente rodando testes Flutter na mesma máquina:

  | Leitura | Antes | Depois | Meta |
  |---|---|---|---|
  | `search_public_places` (texto, localização, "Mais perto"), `catalog_volume.sql`, p95 de 30 | 131 a 200 ms (5 rodadas; 4 acima da meta) | 87 a 129 ms (3 rodadas) | 150 ms |
  | a mesma, lado a lado na mesma transação, 40 execuções alternadas | p50 119 ms, p95 158 ms | p50 81 ms, p95 120 ms | 150 ms |
  | `search_public_places` (erro de digitação, preço), lado a lado | p50 86 ms, p95 110 ms | p50 68 ms, p95 78 ms | 150 ms |
  | `suggest_public_search`, `get_public_place`, `list_public_services`, `list_public_team` | sem mudança (25 a 33, 13 a 20, 8 a 13 e 42 a 69 ms) | | 80, 80, 120 e 120 ms |
- **Plano do `reconcile`** (para a ferramenta, T067): `admin_plan_media_reconcile` diz,
  arquivo por arquivo dos dois buckets, o que apagar (sem linha há mais de uma hora, salão
  encerrado, foto excluída), o que guardar em `catalog-held` (foto tirada do ar ainda
  pública), o que devolver (foto publicada em `catalog-held`) e o que falta (só avisa).
  Teste novo `117_media_reconcile`.

## Notas da ferramenta de importação (frente 36, 24/11/2026)

T064 a T069 feitos em `tools/catalog_import` ([README](../../tools/catalog_import/README.md)).
O que mudou em relação ao plano e aos contratos:

- **`excel_community` no lugar de `excel`** (ADR-0028 atualizado): o `excel` 4.0.6 prende o
  `archive` 3, que não resolve com o `image` 4 do workspace; o fork mantido resolve e
  escreve as listas de escolha. Os pacotes ficam em `lib/src/` (`sheet`, `photos`,
  `document`, `remote`, `importing`, `reconcile`, `cli`), não em `lib/sheet/`.
- **Vários salões num arquivo**: a coluna `salao` (o endereço web) diz de qual salão é cada
  linha quando a aba "Salão" tem mais de uma linha (a planilha de exemplo traz os três);
  cada salão vai na sua transação ([import.md](contracts/import.md#a-planilha)).
- **Endereços do exemplo**: `exemplo-bela-flor`, `exemplo-dalia` e `exemplo-iris`, porque
  os da demonstração já são salões do seed criados fora da importação
  ([quickstart.md](quickstart.md#3-importação-de-ponta-a-ponta-banco-local)).
- **O `reconcile`** usa `admin_plan_media_reconcile`, que cobre o que
  `admin_list_unregistered_media` e `admin_list_closed_media` listam (achado A).
- **Fotos**: as versões saem em JPEG 4:2:0 e sem metadados (nenhuma localização do celular
  vai a público); a qualidade baixa se uma versão passar de 5 MB. A cor do salão sem
  leitura sobre o fundo é apontada no `check` com o tom que passa (US-028, cenário 1).
- **Seed**: as contas do seed ganharam as colunas de token do Auth vazias (não nulas); sem
  isso o Auth recusa o código por e-mail com "Database error finding user".
- **Ponta a ponta local** (T069, na pilha local com o modelo de e-mail da spec 003 só na
  máquina): os três salões criados e enviados para análise; a mesma planilha de novo sem
  nenhum envio ao Storage; a corrigida pausou um serviço, mudou um preço e desativou uma
  profissional; a com erros parou no `check` com aba, linha e coluna; uma planilha com uma
  profissional acima do Botão e um termo vetado voltou do banco com aba e linha, sem gravar;
  `approve`, `list`, `publish`, `takedown` e `restore` (os dois arquivos foram para
  `catalog-held` e voltaram), `reconcile` (uma sobra apagada) e `niche-images` passaram.
- **Pedido ao orquestrador** (T086): `CLAUDE.md`, seções 4 e 5 (a ferramenta e os
  comandos).

## Decisões do dono de 26/11/2026 (frente 42)

As migrations da spec 004 ainda não estavam aplicadas em lugar nenhum, então mudaram no
lugar (sem migration de correção).

- [X] T087 Toda foto publicada leva a declaração "Tenho autorização de quem aparece nesta
  foto" (FR-035, Q8a): galeria, capa, logo, foto do serviço, da profissional e portfólio.
  `private.apply_photo` recusa sem ela com `photo_authorization_required` e grava a
  declaração (só inserção) para todo tipo; na importação, logo, capa e foto do serviço
  levam `authorization` no objeto da foto, o logo e a capa voltam com a linha da aba
  "Salão" e o campo (`logo`, `cover`); a planilha ganhou `autorizacao_logo`,
  `autorizacao_capa` (aba "Salão") e `autorizacao_foto` (aba "Serviços"), com a declaração
  no topo dessas abas, e `autorizacao` vale para a galeria também. pgTAP em `110_photos` e
  `116_import`; testes da ferramenta e planilhas de exemplo refeitas.
- [X] T088 Termos vetados (`private.is_vetoed_text`, C1): "preenchimento" passa no
  campo que também tem "sobrancelha(s)" ou "henna", em qualquer ordem (com a tolerância
  de grafia),
  "preenchimento" sozinho ou num texto com lábio ou rosto continua vetado, e "botulínica"
  sozinha é vetada. O nome do salão (`establishments.name`) passa pelo veto no trigger de
  C3 (`vetoed_term`, `detail` = `name`), o que cobre `create_establishment`, a edição da
  dona e a importação. pgTAP em `100_taxonomy`, `102_establishment_profile`,
  `103_services` e `116_import`.
- [X] T089 Duas comodidades novas (aprovadas pelo dono): `kids_area` ("Espaço para
  crianças") e `private_room` ("Sala reservada") no `public.amenity` (C1), na planilha
  (`comodidades`: "espaço para crianças", "espaço kids", "sala reservada"), no contrato de
  leitura pública e no FR-030. Sem filtro na busca por enquanto. pgTAP em
  `102_establishment_profile`; teste da leitura da planilha.
- [X] T090 Busca: duas letras vizinhas trocadas de lugar (palavra de cinco letras ou
  mais) encontram, como diz o contrato, sem baixar o limite dos trigramas:
  `private.swap_variants`/`swap_pattern` montam as variantes uma vez por consulta, e
  `search_public_places` (tipos, nichos, nomes dos serviços e do salão) e
  `suggest_public_search` aceitam a variante no começo de uma palavra;
  `private.is_vetoed_query` recusa o termo vetado com letras trocadas. pgTAP em
  `114_search`. Desempenho (`supabase/perf/catalog_volume.sql`, local): p95 de 107,5,
  108,8 e 58,2 ms nas três buscas (meta 150) e 28,5 ms nas sugestões (meta 80).
- [X] T091 Seed: os salões de teste ganharam o prefixo `teste-`
  (`teste-studio-bela-flor`, `teste-espaco-dalia`, `teste-atelie-iris`), porque o app manda
  os endereços da demonstração para os dados de demonstração e os salões reais locais não
  abriam. Quickstart e README da ferramenta atualizados.

---

## Phase 15: Convergence

Acrescentada pelo `/speckit-converge` de 02/12/2026 (T088). Todas dão para fazer agora,
sem chave nem decisão do dono.

- [x] T092 Foto do portfólio tirada do ar ou apagada, aberta por link, mostra um estado claro ("esta foto não está mais disponível", DS-06) com a volta para a página da profissional, em vez de abrir a primeira foto dela (`portfolio_photo_view.dart`, `found < 0 ? 0`), e o teste `professional_view_test.dart` "a photo that is not hers opens her first one" passa a cobrar o estado novo per FR-062 e contracts/app.md 4.5 (partial). Tamanho P
  - Feito em 03/12/2026 (frente F60): a foto que não está no portfólio dela mostra "Esta foto não está mais disponível" com "Ver a página de <nome>" e a volta do topo, nunca outra foto; testes "a photo taken down or not hers says it is gone and leads to her page" e "a photo that is gone still has a way back" em `professional_view_test.dart`.
- [x] T093 `ServiceDetailViewModel.load()` confere o salão do `slug` contra `service.placeId` e responde `NotFoundFailure` quando o serviço é de outro salão (hoje `/places/<slugA>/services/<serviçoDeB>` mostra o serviço de B dentro de A, e o agendar o descarta sem avisar), com teste de widget do link per FR-062 e CLAUDE.md regra 15 (partial). Tamanho P
  - Feito em 03/12/2026 (frente F60): o ViewModel recebe o `slug` do endereço, lê o salão junto com o serviço e responde `NotFoundFailure` quando `place.id` não é o `service.placeId`; `bloc_test` em `detail_view_models_test.dart` (mesmo salão, outro salão, salão que não carrega) e o teste de widget do link em `service_detail_view_test.dart` ("Não encontramos este serviço" com a volta).
- [x] T094 Com `HORELIA_REAL_DATA` ligada, abrir WhatsApp (`wa.me`), Instagram e "Como chegar" pelo `url_launcher` (já é dependência do app) em `place_view.dart` e no detalhe do agendamento, com as entradas `<queries>` no `AndroidManifest.xml`; o aviso `demoOutsideApp` fica só para os salões de demonstração per plan "Leituras que o plano adota", contracts/app.md "Links do perfil" e FR-047 (partial). O código dá para fazer agora; a prova é no celular. Tamanho P a M
  - Código feito em 03/12/2026 (frente F60): `openPlaceLink` e `ExternalLinks` (`lib/app/widgets/external_links.dart`) abrem `wa.me`, o perfil do Instagram e o ponto do salão no mapa com `LaunchMode.externalApplication` só para salão real com `HORELIA_REAL_DATA` ligada; salão de demonstração continua com o aviso, e o celular que não abre mostra "Não deu para abrir agora". Ligado na aba Sobre, no "Como chegar" do topo e no WhatsApp do detalhe do agendamento (o "Como chegar" do detalhe segue abrindo o perfil, como a spec 002 decidiu); `<queries>` com `VIEW` + `https` no manifesto. Testes em `test/app/widgets/external_links_test.dart`, `place_view_test.dart` e `appointment_detail_view_test.dart`. Falta a prova no celular.
- [x] T095 Goldens de página da CLI-20 à CLI-25 com dados no formato do real e textos no limite (nome do salão com 80 caracteres, serviço com 60, especialidade com 40), nos três tamanhos de celular com fonte 1,3×; hoje `flow_c_pages_test.dart` não tem `devices: true` e só a CLI-12 e a CLI-14 têm os três tamanhos. Completa o que a nota da T074 diz que ficou em parte per SC-010 e contracts/app.md "Golden de página" (partial). Tamanho M
  - **Feito em 03/12/2026** (F63): `test/features/flow_c_real_pages_test.dart`, CLI-20 a CLI-25 com respostas no formato real pelo mapper, nome de 80, serviço de 60 e especialidade de 40, três tamanhos e fonte 1,3×, sem texto cortado; achou e consertou o nome cortado no topo recolhido em 360×800 com fonte 1,3× (`12dea63a`).
