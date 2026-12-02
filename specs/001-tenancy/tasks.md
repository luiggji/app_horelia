# Tasks: Tenancy: estabelecimentos, equipe, papéis e auditoria

**Input**: documentos de `specs/001-tenancy/` ([plan.md](plan.md), [spec.md](spec.md),
[data-model.md](data-model.md), [contracts/](contracts/), [research.md](research.md),
[quickstart.md](quickstart.md))

**Tests**: obrigatórios (constitution, princípio III; `CLAUDE.md`, seções 7 e 11). Cada
migration entra no mesmo commit que os testes pgTAP dela, e cada tabela com
`establishment_id` ganha a sua seção em `070_isolation`.

**Organização**: a ordem das migrations é fixa (as políticas de uma tabela usam funções
que leem outra), então as fases seguem as migrations do plano. As tabelas e a leitura
pública (migrations 1 a 6) são a fundação de todas as histórias; cada história ganha a
sua fase com as funções e os testes que a provam.

## Formato: `[ID] [P?] [Story] Descrição`

- **[P]**: pode rodar em paralelo (arquivo diferente, sem dependência pendente)
- **[Story]**: história da spec (US1 a US6 = US-001 a US-006)
- Caminhos a partir da raiz do repositório. "M1" a "M9" são as migrations do plano.

## Regras de toda migration (conferir antes de cada commit)

- Arquivo criado com `npx supabase migration new <nome>` (timestamp certo).
- Toda tabela nasce na mesma migration com `enable row level security`, as políticas
  (`to authenticated` ou `to anon, authenticated`, sempre com `(select auth.uid())`) e
  `grant` explícito por papel; nada para `service_role`; nenhum `insert` nem `delete`
  direto.
- Funções `security definer` com `set search_path = ''` e nomes qualificados; recusa de
  regra com `raise exception '<codigo>'` (`P0001`), falta de permissão com
  `using errcode = '42501'` (`forbidden`), registro inexistente com
  `using errcode = 'P0002'` (`not_found`).
- Validação: `npx supabase db reset`, `npx supabase test db` e
  `npx supabase db lint --schema public,private --fail-on error`, tudo verde.
- Commit `feat(db): ...` com `Refs:` dos FR e US no corpo.

---

## Phase 1: Setup (M1 e a base dos testes)

**Purpose**: schema `private`, tipos, helpers de teste e guardas ampliadas.

- [X] T001 Criar `supabase/migrations/<ts>_add_private_schema_and_tenancy_types.sql`: schema `private` (`revoke all ... from public`, `usage` só para `authenticated`); os 6 enums em `public` com os valores exatos de data-model.md (`membership_role`: `owner`, `manager`, `professional`; `membership_status`: `active`, `inactive`; `establishment_kind`: `salon`, `studio`, `clinic`, `solo`, `home_service`; `establishment_status`: `draft`, `pending_review`, `approved`, `suspended`, `closed`; `invitation_status`: `pending`, `awaiting_confirmation`, `accepted`, `declined`, `cancelled`, `expired`; `platform_role`: `admin`, `support`); `private.set_updated_at()`
- [X] T002 [P] Criar `supabase/tests/database/001_helpers.test.sql`: schema `tests` (só local e CI, fora de migration, idempotente, sem `rollback`), `tests.create_user(email, full_name)`, `tests.act_as(user_id)`, `tests.act_as_anon()`, `tests.act_as_postgres()` (trocam papel e claims do token como a API); conferir que roda antes dos outros arquivos e que o schema fica visível para eles (R13)
- [X] T003 [P] Ampliar `supabase/tests/database/000_foundation.test.sql`: `search_path` vazio em toda função `security definer` de `public` e `private`; nenhuma função de `public` ou `private` executável por `anon` fora de `list_public_establishments` e `get_public_establishment`; nenhuma função de `private` executável por `authenticated` fora dos helpers das políticas; `anon` sem `usage` em `private`
- [X] T004 Validar e fazer o commit de M1 com T002 e T003 (`feat(db): add private schema and tenancy types`)

---

## Phase 2: Foundational (M2 a M6: validações, tabelas, leitura pública e histórico)

**Purpose**: todas as tabelas, com RLS, GRANT, triggers e testes. Bloqueia todas as
histórias.

### M2: validações

- [X] T005 Criar `supabase/migrations/<ts>_add_tenancy_validators.sql` com funções puras em `private`, sem `execute` para a API: `is_valid_cpf` e `is_valid_cnpj` (mesma regra do `horelia_core`, CNPJ alfanumérico: 12 caracteres `[0-9A-Z]` e 2 dígitos, letra vale código ASCII menos 48), `normalize_document`, `slugify` (com `extensions.unaccent`), `is_valid_slug` ("letras minúsculas sem acento, números e hífens, sem hífen no começo, no fim ou repetido; de 3 a 60 caracteres"), `is_reserved_slug` (a lista de data-model.md), `contrast_ratio` e `is_valid_accent_color` (`#RRGGBB`, pelo menos 4,5:1 contra `#F8F5F2`, fórmula da WCAG como `HoreliaColors.contrastRatio`), `is_valid_timezone` (`pg_timezone_names`), `is_valid_br_phone` (E.164 do Brasil, `+55` e 10 ou 11 dígitos; celular exige o 9), `is_valid_email`, `is_valid_postal_code` (8 dígitos), `is_valid_state` (UF)
- [X] T006 [P] Criar `supabase/tests/database/010_validators.test.sql` com tabelas de casos: CPF `52998224725`, `10000000108`, `10000002810` válidos e `52998224715`, `52998224726`, `11111111111` inválidos; CNPJ `11222333000181`, `12ABC34501DE35`, `10000008000101` válidos e `11222333000182`, `00000000000000`, `12ABC34501DE36`, `12ABC34501DE3A` inválidos (os exemplos dos testes Dart); slug, palavras reservadas, cor, fuso, telefone, e-mail, CEP e UF
- [X] T007 Validar e fazer o commit de M2 (`feat(db): add tenancy validators`)

### M3: conta e papéis da plataforma

- [X] T008 Criar `supabase/migrations/<ts>_add_profiles_and_platform_roles.sql`: `profiles` (`id` = `auth.users.id` com `on delete cascade`; `full_name` "de 2 a 120 caracteres"; `phone_e164` celular do Brasil), trigger de validação (`invalid_name`, `invalid_phone`), trigger `after insert` em `auth.users` com `private.handle_new_user()` (copia o nome do Google ou da Apple quando cabe na regra, nunca falha); `platform_roles` (`granted_by` nulo só no primeiro admin, `revoked_at`, `revoked_by`, único parcial em (`profile_id`, `role`) onde `revoked_at` é nulo); `private.is_platform_admin()` e `private.is_platform_support()`; políticas `profiles_select_own`, `profiles_update_own`, `platform_roles_select_own`, `platform_roles_select_admin`; `grant select, update (full_name, phone_e164) on profiles` e `grant select on platform_roles` para `authenticated`
- [X] T009 [P] Criar `supabase/tests/database/020_profiles.test.sql`: o perfil nasce com a conta (com e sem nome do provedor); a pessoa lê e edita só o próprio nome e celular; não edita `id`; outra pessoa não lê; visitante não lê; validações
- [X] T010 [P] Criar `supabase/tests/database/021_platform_roles.test.sql` (parte de M3): a pessoa lê os próprios papéis; o admin lê todos; ninguém escreve direto; helpers ignoram papel retirado
- [X] T011 Validar e fazer o commit de M3 (`feat(db): add profiles and platform roles with rls`)

### M4: estabelecimentos, vínculos, acessos do suporte e leitura pública (Q2)

- [X] T012 Criar `supabase/migrations/<ts>_add_establishments_and_memberships.sql`: `organizations`; `establishments` com as colunas e regras de data-model.md (`slug` único; `name` "de 2 a 80 caracteres"; `listed` padrão `true`; `timezone` padrão `America/Sao_Paulo`; `latitude` e `longitude` "os dois juntos ou nenhum"; `location` gerada do ponto público, arredondado a duas casas no `home_service`; `accent_color` `#RRGGBB` com contraste; `tagline` "até 80 caracteres"); `establishments_private` (1 para 1; "tipo e número juntos ou nenhum"); `memberships` (único em (`establishment_id`, `profile_id`)); `support_access_grants` ("no máximo `starts_at` + 60 minutos"); os índices da tabela de data-model.md
- [X] T013 No mesmo arquivo: helpers `private.has_role`, `private.establishment_ids_for`, `private.has_support_access` (`execute` só para `authenticated`); triggers de validação (`slug_invalid`, `slug_reserved`, `invalid_name`, `invalid_timezone`, `invalid_accent_color`, `invalid_phone`, `invalid_email`, `invalid_address`, `invalid_tagline`, `invalid_document`), de transição de situação (`invalid_status_transition`, só as transições do plano), de somente leitura quando encerrado (`establishment_closed`) e de sempre uma dona ativa (`last_owner`, com trava da linha do estabelecimento)
- [X] T014 No mesmo arquivo: políticas e GRANT das cinco tabelas como em contracts/policies.md (sem política pública em `establishments`; `update` por coluna na dona)
- [X] T015 No mesmo arquivo: `public.list_public_establishments()` e `public.get_public_establishment(p_slug)` (`security definer`, `stable`, `execute` para `anon` e `authenticated`), com as colunas públicas e o endereço reduzido no `home_service` (data-model.md, "Leitura pública")
- [X] T016 [P] Ampliar `supabase/tests/database/001_helpers.test.sql` com `tests.create_establishment(owner, name, kind)`, `tests.complete_establishment(id)`, `tests.set_establishment_status(id, status)` (percorre as transições válidas), `tests.add_member(...)` e `tests.add_platform_role(...)`
- [X] T017 [P] Criar `supabase/tests/database/030_establishments.test.sql` (parte de M4): validações da edição direta; dona edita só as colunas liberadas; `status`, `organization_id` e `id` não aceitam escrita; transição inválida recusada; encerrado somente leitura; última dona
- [X] T018 [P] Criar `supabase/tests/database/031_public_read.test.sql` (US-004, FR-010, FR-011, SC-002): um salão em cada situação; visitante e cliente só listam o aprovado e listado; o não listado abre pelo endereço; tabelas inacessíveis direto para o visitante; `home_service` com CEP, rua, número e complemento nulos e ponto arredondado; colunas da tabela e da leitura pública iguais às listas de contracts/data-api.md
- [X] T019 [P] Criar `supabase/tests/database/032_establishments_private.test.sql` (parte de M4): só a dona lê e edita; gerência, profissional, cliente e visitante não; CPF no lugar do CNPJ; documento inválido recusado
- [X] T020 [P] Criar `supabase/tests/database/070_isolation.test.sql` com as seções de `establishments`, `establishments_private`, `memberships` e `support_access_grants`: Salão A e Salão B, uma pessoa de cada papel; leitura do B vazia; `update` direto no B altera zero linhas; `insert` e `delete` diretos recusados; pessoa com vínculo nos dois (SC-005); vínculo desativado
- [X] T021 Validar e fazer o commit de M4 (`feat(db): add establishments and memberships with rls`)

### M5: convites

- [X] T022 Criar `supabase/migrations/<ts>_add_invitations.sql`: `invitations` (`role` "só `manager` ou `professional`"; "exatamente um entre `email` e `token_hash`"; `status` "nunca guarda `expired`"; `expires_at` criação + 7 dias; `token_hash` único); `public.effective_status(invitations)` como coluna calculada; somente leitura quando encerrado; políticas `invitations_select_owner`, `_invitee`, `_admin`, `_support`; `grant select` para `authenticated`
- [X] T023 [P] Ampliar `supabase/tests/database/070_isolation.test.sql` com a seção de `invitations` e criar a base de `supabase/tests/database/040_team.test.sql` (quem lê cada convite; `effective_status` vencido)
- [X] T024 Validar e fazer o commit de M5 (`feat(db): add invitations with rls`)

### M6: histórico

- [X] T025 Criar `supabase/migrations/<ts>_add_audit_log.sql`: `audit_log` (só `created_at`); `grant select` para `authenticated` e nenhum de escrita; triggers `before update`, `before delete` e `before truncate` que recusam sempre (`audit_log_immutable`); `private.write_audit(...)`, `private.set_audit_context(capacity, reason)` e `private.clear_audit_context()`; triggers de histórico em `establishments`, `establishments_private` (documento mascarado), `memberships`, `invitations`, `platform_roles` e `support_access_grants`, com as ações de data-model.md; políticas `audit_log_select_owner` e `audit_log_select_admin`
- [X] T026 [P] Criar `supabase/tests/database/060_audit_log.test.sql`: edição direta dos dados privados gera um registro com o documento mascarado; editar o telefone do salão não gera registro; ninguém altera, apaga nem trunca, nem `postgres`; a dona lê só o do salão dela; o suporte não lê
- [X] T027 [P] Ampliar `supabase/tests/database/070_isolation.test.sql` com a seção de `audit_log`
- [X] T028 Validar e fazer o commit de M6 (`feat(db): add audit log with immutable triggers`)

**Checkpoint**: as 9 tabelas existem, protegidas e testadas; a leitura pública funciona.

---

## Phase 3: User Story 1 - Dona cria o seu estabelecimento (P1) · US-001

**Goal**: uma conta cria o salão, vira dona, completa os dados e envia para análise.

**Independent Test**: `030_establishments` e `032_establishments_private` provam criação
em rascunho com endereço único, CPF no lugar do CNPJ, envio recusado com a lista do que
falta, envio aceito e visitante recusado.

- [X] T029 [US1] Criar `supabase/migrations/<ts>_add_establishment_rpcs.sql`: `create_establishment(p_name, p_kind)` (organização reaproveitada, endereço sugerido com `-2`, `-3`..., dados privados vazios, vínculo `owner`), `establishment_missing_requirements(p_establishment_id)` (chaves `name`, `document`, `address`, `location`, `whatsapp`, `contact_email`, `timezone`), `submit_establishment_for_review` (`establishment_incomplete` com as chaves no `detail`), `close_establishment`; `grant execute` só para `authenticated`
- [X] T030 [P] [US1] Ampliar `supabase/tests/database/030_establishments.test.sql` com os cenários 1 a 5 da US-001, o endereço repetido e o reservado, e `close_establishment`
- [X] T031 [P] [US1] Ampliar `supabase/tests/database/060_audit_log.test.sql`: criar gera exatamente `establishment.created` e `membership.created`; enviar e encerrar geram um `establishment.status_changed` cada
- [X] T032 [P] [US1] Ampliar `supabase/tests/database/070_isolation.test.sql`: dona do A chamando as funções de M7 com o id do B recebe `42501`
- [X] T033 [US1] Validar e fazer o commit de M7 (`feat(db): add establishment rpcs`)

---

## Phase 4: User Story 2 - Cada estabelecimento só enxerga os próprios dados (P1) · US-002

**Goal**: isolamento provado por tabela e por função.

**Independent Test**: `070_isolation` inteiro verde.

- [X] T034 [US2] Revisar `supabase/tests/database/070_isolation.test.sql` contra a tabela de contracts/policies.md ("O que os testes de isolamento provam") e completar o que faltar para cada tabela com `establishment_id` (entra no commit da migration em andamento)

---

## Phase 5: User Story 3 - Dona monta a equipe com papéis fixos (P1) · US-003

**Goal**: convites por e-mail e por link, troca de papel, desativar, reativar e sair.

**Independent Test**: `040_team` prova os cenários 1 a 9 da US-003 e o SC-004.

- [X] T035 [US3] Criar `supabase/migrations/<ts>_add_team_rpcs.sql`: `create_invitation` (token de dois `gen_random_uuid()`, só o SHA-256 guardado, devolvido uma vez), `cancel_invitation`, `accept_invitation` (e-mail confirmado em `auth.users`, sem diferenciar maiúsculas), `accept_invitation_link` (uso único por `update ... where status = 'pending' and expires_at > now()`), `confirm_invitation`, `decline_invitation`, `change_membership_role`, `deactivate_membership`, `reactivate_membership`, `leave_establishment` (Q4)
- [X] T036 [P] [US3] Ampliar `supabase/tests/database/040_team.test.sql` com os cenários 1 a 9 da US-003, convite aceito duas vezes, convite para quem já é da equipe, Apple com e-mail oculto (convite por link) e a última dona saindo
- [X] T037 [P] [US3] Ampliar `supabase/tests/database/060_audit_log.test.sql` com uma ação de cada função de M8 (um registro por ação; aceite por e-mail gera `invitation.accepted` e `membership.created`)
- [X] T038 [P] [US3] Ampliar `supabase/tests/database/070_isolation.test.sql`: funções de M8 com ids do B recebem `42501`; dona do A e profissional do B não gere a equipe do B
- [X] T039 [US3] Validar e fazer o commit de M8 (`feat(db): add team rpcs`)

---

## Phase 6: User Story 4 - Cliente e visitante só veem salões aprovados e dados públicos (P2) · US-004

**Goal**: vitrine sem dado privado. A leitura pública já entra em M4 (T015, T018), porque
a Q2 faz dela parte do contrato da tabela.

- [X] T040 [US4] Ampliar `supabase/tests/database/031_public_read.test.sql` (no commit de M9): o salão aprovado por `approve_establishment` aparece na consulta seguinte; o suspenso por `suspend_establishment` some

---

## Phase 7: User Story 5 - Horélia aprova, suspende e dá suporte com rastro (P2) · US-005

**Goal**: curadoria do admin e suporte de leitura por prazo.

**Independent Test**: `021_platform_roles`, `050_platform_review` e `051_support_access`.

- [X] T041 [US5] Criar `supabase/migrations/<ts>_add_platform_rpcs.sql`: `approve_establishment`, `return_establishment_to_draft`, `suspend_establishment` (motivo obrigatório: `reason_required`), `reactivate_establishment`, `get_establishment_review` (nomes das donas e quantos outros salões têm o mesmo documento), `read_establishment_private` (grava `establishment_private.read`, ADR-0025), `grant_platform_role`, `revoke_platform_role`, `open_support_access` ("de 1 a 60 minutos": `invalid_duration`), `close_support_access`; `private.bootstrap_platform_admin(p_email)` sem `grant` para a API
- [X] T042 [P] [US5] Criar `supabase/tests/database/050_platform_review.test.sql`: cenários 1 a 3 e 6 da US-005; admin que também é dona fica registrado como `platform_admin`; aviso de documento repetido; SC-006
- [X] T043 [P] [US5] Criar `supabase/tests/database/051_support_access.test.sql`: cenários 4 e 5 da US-005; suporte não altera nada; acesso vencido ou encerrado não lê; leitura dos dados privados registrada
- [X] T044 [P] [US5] Ampliar `supabase/tests/database/021_platform_roles.test.sql`: dar e retirar papel só pelo admin; o primeiro admin pelo comando único, recusado se já houver admin
- [X] T045 [US5] Validar e fazer o commit de M9 com T040 (`feat(db): add platform rpcs`)

---

## Phase 8: User Story 6 - Tudo o que muda permissões fica registrado (P3) · US-006

**Goal**: SC-003 provado para todas as ações do FR-022.

- [X] T046 [US6] Ampliar `supabase/tests/database/060_audit_log.test.sql` (no commit de M9) com as ações de M9 e conferir que cada ação da tabela de data-model.md tem um caso que exige exatamente um registro, com autor, data, antes e depois

---

## Phase 9: Polish & Cross-Cutting Concerns

- [X] T047 Atualizar `supabase/seed.sql` com os quatro estabelecimentos fictícios de data-model.md (`chore(db): seed fictional establishments`)
- [X] T048 [P] Incluir o schema `private` no lint do job Supabase de `.github/workflows/checks.yml` (`ci(ci): lint the private schema too`)
- [X] T049 [P] Atualizar `docs/architecture/adr/0005-multi-tenant-rls.md` para "aceito" (três papéis, helpers no `private`, forma em conjunto) e `docs/architecture/ARCHITECTURE.md` seções 5 e 6 (papéis, matriz com "Gerência e recepção", admin não edita o perfil, colunas de `profiles`, `establishments_private`, leitura pública pela função)
- [X] T050 [P] Atualizar `supabase/README.md`: schema `private`, helpers de teste e o comando do primeiro admin, que o dono roda
- [X] T051 Revisão de segurança antes de levar para a `main` (feita pelo orquestrador em 23/11/2026; nenhum vazamento entre salões; achados na fase 10)
- [x] T052 Pedir ao orquestrador o ajuste do item Tenancy em `docs/ROADMAP.md` (arquivo do orquestrador)
  - Feito em `e1e83c9`, 23/11/2026: o item Tenancy está marcado na Fase 2 do `docs/ROADMAP.md` (conferido em 02/12/2026).

---

## Phase 10: Achados da revisão de segurança (23/11/2026)

Corrigidos nas migrations originais (ainda não aplicadas), cada um com um teste pgTAP que
falhava antes:

- [X] T053 F1: convite lido só pelo e-mail confirmado da conta (`private.current_user_confirmed_email()`), não pela claim do token; `enable_confirmations = true` em `supabase/config.toml`
- [X] T054 F2: `grant_platform_role` e `private.bootstrap_platform_admin` só para uma conta com o e-mail confirmado e sem SSO (`account_not_eligible`, `account_ambiguous`)
- [X] T055 F3: convites de quem deixa de ser dona ativa são cancelados (`inviter_no_longer_owner`); aceitar e confirmar conferem de novo (`invitation_revoked`)
- [X] T056 F4: `list_awaiting_confirmations` mostra à dona o nome e o e-mail mascarado de quem aceitou um link (FR-016)
- [X] T057 F5: edição dos dados públicos registrada (`establishment.updated`); `approve_establishment` confere os dados obrigatórios (`establishment_incomplete`); sem nova análise na edição (decisão do dono)
- [X] T058 F6: acesso do suporte com motivo de pelo menos 10 caracteres, um aberto por salão e no máximo 5 abertos (`reason_too_short`, `support_access_already_open`, `too_many_support_accesses`)
- [X] T059 F7: endereço na web tentado até `-50` (`slug_unavailable`); no máximo 3 rascunhos por conta (`too_many_drafts`)
- [X] T060 F9: histórico descrito como imutável para os papéis da API, não para o dono do banco (ADR-0025, testes)
- [X] T061 F11: guardas de catálogo (`anon` sem privilégio em tabela do `public`; `authenticated` sem `insert`, `delete` e `truncate`); helpers de teste recusam rodar fora da pilha local
- [X] T062 F12: contatos falsos no seed e nos testes (`example.com`, `.test`, telefones de zeros)

Para depois (não feitos):

- [ ] T063 F8: erro uniforme para quem chama sem permissão. Hoje algumas funções respondem `not_found` antes de conferir o papel, o que revela se um id existe; decidir com o dono entre responder sempre `forbidden` (ou sempre `not_found`) para quem não tem papel no salão, e ajustar `contracts/rpc.md` e os testes
  - Espera o dono (conferido em 02/12/2026): escolher a resposta única para quem não tem papel no salão. Depois disso, é uma migration nova com os testes (as funções da 001 já estão na nuvem, então não dá para editar a migration original).
- [x] T064 F10: chaves estrangeiras para a exclusão da conta (spec 003, FR-030 a FR-032): hoje `profiles.id` apaga em cascata com `auth.users` e as outras tabelas barram o apagamento; a conta passa a ser anonimizada e as linhas ficam. Coordenar com a frente da spec 003
  - Feito pela T016 da spec 003 em `48bf6f5`, 24/11/2026 (`supabase/migrations/20261124181327_add_account_deletion.sql`): sai o `profiles_id_fkey` com cascata e entra o trigger `before delete on auth.users`, que anonimiza o perfil; na nuvem desde 26/11/2026.

---

## Dependencies & Execution Order

- M1 → M2 → M3 → M4 → M5 → M6 → M7 → M8 → M9, nessa ordem (cada uma usa o que a
  anterior criou). Cada migration só é commitada com os testes dela verdes.
- US1 (M7) depende da fundação inteira. US3 (M8) depende de M7 só para os testes que
  criam o salão pela função. US5 (M9) e o fechamento de US4 e US6 vêm por último.
- US2 não tem migration própria: as seções de `070_isolation` entram com cada migration.
- A fase 9 começa depois de M9.

## Parallel Opportunities

- Dentro de cada migration, os arquivos de teste marcados [P] podem ser escritos ao
  mesmo tempo que a migration (arquivos diferentes), mas o commit espera todos.
- T048, T049 e T050 são independentes entre si.

## Implementation Strategy

1. Fundação (M1 a M6): todas as tabelas protegidas e a leitura pública.
2. MVP: US1 (M7), com o isolamento das funções.
3. US3 (M8), depois US5 (M9) fechando US4 e US6.
4. Polish, revisão de segurança e entrega ao orquestrador. A cadeia inteira só vai para a
   `main` quando tudo passa no local, porque todo push na `main` aplica as migrations na
   nuvem.

## Aplicação na nuvem

- 23/11/2026: as 9 migrations foram aplicadas no projeto da nuvem pelo CI (execução manual do workflow `main`, depois que o envio original ficou descartado na fila). Em 24/11/2026 o dono conferiu no painel: "Confirm email" ligado, `private` fora de "Exposed schemas", as 11 migrations em `supabase_migrations.schema_migrations` e as 9 tabelas no `public` com RLS ligado e sem leitura pelo visitante.
