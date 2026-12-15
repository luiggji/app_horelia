---
description: "Tarefas da spec 005: agenda e agendamento de verdade, iguais nos dois lados"
---

# Tasks: Agenda e agendamento de verdade, iguais nos dois lados

**Input**: documentos de `specs/005-agenda-e-agendamento/` ([plan.md](plan.md),
[spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md),
[contracts/](contracts/), [quickstart.md](quickstart.md)), mais o contrato que a spec 004
entrega à 005 (`specs/004-catalogo-e-equipe/contracts/spec-005.md`) e o plano da spec 003.

**Prerequisites**: spec aprovada pelo dono em 23/11/2026; plano aprovado em 24/11/2026,
com a recomendação de cada pergunta (P1 a P11).

**Tests**: obrigatórios (constitution, princípio III; `CLAUDE.md`, seções 7 e 11). Cada
migration entra no mesmo commit que o pgTAP dela; cada tabela com `establishment_id`
ganha a sua seção em `070_isolation`; cada ViewModel tocado ou novo tem `bloc_test` em
todos os estados; cada tela tocada tem widget test dos estados novos; cada componente novo
tem golden em fonte 1,0 e 2,0; cada ação tem os casos da `WORKFLOW.md` 4.5 que se aplicam
(tabela do [plan.md](plan.md#casos-de-borda-de-fluxo-workflow-45-por-ação)).

**Organização**: as fases seguem a "Ordem de entrega" do plano (fases 0 a 8): primeiro o
banco, depois o agendamento de verdade no app da cliente no Android, e só então a agenda
do salão na web. Dentro de cada fase, cada tarefa leva o rótulo da história que ela serve.
A tabela [Onde cada história fica pronta](#onde-cada-história-fica-pronta) junta as tarefas
de cada história, com o teste independente dela. A fase 3 é só da US1; as fases 4 a 9
juntam várias histórias, e nelas a tarefa sem rótulo é transversal (validar e fazer o
commit de uma migration, seed, revisão de textos). Preparação (fase 1), fundação (fase 2)
e fechamento (fase 10) não levam rótulo.

## Formato: `[ID] [P?] [Story] Descrição`

- **[P]**: pode rodar em paralelo (arquivo diferente, sem dependência pendente)
- **[Story]**: história da spec. [US1] = US-040 horários livres, [US2] = US-041 marcar,
  [US3] = US-042 sem horário em dobro, [US4] = US-043 agenda do salão, [US5] = US-044 ao
  vivo, [US6] = US-045 cancelar, [US7] = US-046 remarcar, [US8] = US-047 lista de espera,
  [US9] = US-048 lembretes e avisos, [US10] = US-049 presença, [US11] = US-050 fim do
  atendimento e histórico, [US12] = US-051 o salão muda a agenda com horários à frente
- **Espera 004 / Espera 003 / Espera o dono**: a tarefa só começa quando aquilo existe na
  branch da frente (ou na `main`). "C1" a "C12" são as migrations da spec 004; "003-M10" a
  "003-M15", as da spec 003; "M1" a "M13", as desta spec, na ordem do plano.
- Caminhos a partir da raiz do repositório. `cliente/` = `apps/cliente/lib/features/`,
  `negocios/` = `apps/negocios/lib/`, `db-tests/` = `supabase/tests/database/`.

## Esperas de fora desta spec

| De quem | O que | Tarefas que esperam |
|---|---|---|
| spec 004, banco | C4 (`services`, opções, adicionais), C5 (`staff_members`, `staff_services`, `private.my_staff_member_ids`), C6 (horários, jornadas, fechamentos, feriados, `staff_time_off`, `private.closed_days`, `private.is_open_at`) | T022 a T036 (helpers de teste e M2 a M4) |
| spec 004, banco | helpers de visibilidade da C9 (`private.is_bookable_service`, `private.staff_does_service`, `private.visible_staff_ids`) | T037 a T043 (M5) |
| spec 004, banco | C9 (leituras públicas) e o teste `115_public_shape` | T093 a T095 (M13) |
| spec 004, banco | seed do catálogo dos salões fictícios | T096 |
| spec 004, app | fase 4 do app (`AppFeatures`, `HORELIA_REAL_DATA`, cliente do Supabase no DI, estado `comingSoon`) e fase 5 (Início e Descobrir reais) | T097, T102, T110, T115 |
| spec 003, banco | 003-M10 (`profiles.deleted_at`; cadastro completo = `full_name` e `phone_e164` preenchidos e `deleted_at` nulo) | T044 a T059 (M6), T080 a T082 (M10) |
| spec 003, banco | 003-M13 (`guard_request`) | os casos de conta excluída de T051 e T081 |
| spec 003, banco | 003-M14 (`pg_net`, Vault) | T071 a T075 (M8) |
| spec 003, banco | 003-M11 e 003-M12 (`private.account_data_export`, `private.erase_account`, `get_account_deletion_summary`) e os dois stubs pedidos em T007 | T090 a T092 (M12) |
| spec 003, functions | a pilha de Edge Functions do ADR-0027 (`zod`, `supabase-js`, job Deno no CI, `account-cleanup` como modelo) | T086 a T089 |
| spec 003, app | `AuthRepository` e `ProfileRepository` reais no app da cliente | T099 (e, por ele, a validação da fase 7a no aparelho); T117 (`horelia_auth`) |
| spec 003, CI | `e2e.yml` e Patrol (ADR-0026) | T133, T134 |
| dono | aprovar as pranchas NGW-01 a NGW-04 | T013 → T118 a T122 e as telas da fase 9 (T125, T127 a T129) |
| dono | conta e token do Cloudflare Pages (P6) | T132 |
| dono | domínio confirmado no Resend e os segredos dos avisos | só para ligar o e-mail (quickstart, seção 8); nenhuma tarefa trava |

## Regras de toda migration (conferir antes de cada commit)

- Arquivo criado com `npx supabase migration new <nome>`. **Timestamp**: as migrations
  desta spec vêm depois da última da 003 e da 004 (plano, "Ordem das migrations"). Uma
  migration escrita antes delas é renomeada para um timestamp posterior antes de ir para a
  `main` (nenhuma migration desta spec foi aplicada, então renomear é seguro; depois de
  aplicada, nunca).
- Toda tabela nasce na mesma migration com `enable row level security`, as políticas de
  [contracts/policies.md](contracts/policies.md) (`to authenticated`, sempre com
  `(select auth.uid())`) e `grant` explícito por papel; nada para `anon` em tabela; nenhum
  `insert`, `update` nem `delete` para a API.
- Funções `security definer` com `set search_path = ''` e nomes qualificados; recusa de
  regra com `raise exception '<codigo>'` (`P0001`), falta de permissão com `42501`
  (`forbidden`), registro inexistente ou de outra pessoa com `P0002` (`not_found`).
- O cálculo fica em `private.*` com `p_now timestamptz`; a função pública passa `now()`.
  Nenhuma regra lê o fuso da sessão: todo dia, período, prazo e silêncio é do fuso do salão.
- Validação: `npx supabase db reset`, `npx supabase test db` e
  `npx supabase db lint --schema public,private --fail-on error`, tudo verde. Sem Docker na
  sessão, a prova fica com o CI, e o relatório da frente avisa.
- Commit próprio `feat(db): ...`, com o pgTAP no mesmo commit e `Refs:` dos FR e US.
- Arquivos divididos com as frentes da 003 e da 004 (`000_foundation`, `001_helpers`,
  `060_audit_log`, `070_isolation`, `115_public_shape`, `seed.sql`): só acrescentar, num
  bloco por migration, sem reordenar.

## Regras de toda tarefa de app

- MVVM do ADR-0024; repositório devolve `Result` e passa por `guardSupabase` (ADR-0019);
  `23P01` e `slot_unavailable` chegam como `ConflictFailure(slot_unavailable)`.
- DTO `freezed` em `data/models/`, mapeador em `data/mappers/`; instante em UTC convertido
  com o fuso do salão; nenhuma regra com o relógio ou o fuso do aparelho (o `Clock` vem
  injetado).
- Textos só pelo ARB, num bloco só por frente (WORKFLOW 2.7); cores, fontes e espaços só
  pelos tokens do `horelia_ui`; estados novos com os avisos do DS-06, sem prancha nova no
  app da cliente.
- Nenhum nome, celular, e-mail, recado ou dado de agendamento em log, Sentry ou PostHog
  (FR-065).
- Antes de declarar pronto: `melos run gen`, `melos analyze`, `melos run format:check`,
  `melos run test:coverage` (80% em `domain` e `ui`).

---

## Phase 1: Preparação (fase 0 do plano)

**Purpose**: decisões escritas, códigos de recusa, o desenho das telas do salão para o dono
aprovar e o ajudante de sinais do Realtime, que não espera nada.

- [x] T001 [P] Escrever `docs/architecture/adr/0029-sincronia-ao-vivo-por-sinais.md` a partir do rascunho do research (R13), com status "aceito" (plano aprovado em 24/11/2026), o "conferir na implementação" do `realtime.send` e o plano B da tabela `public.realtime_signals`
- [x] T002 [P] Escrever `docs/architecture/adr/0030-avisos-agendados-no-banco.md` a partir do rascunho do research (R14), com o teto diário de 80 e-mails e a fila `pgmq` só para as vagas
- [x] T003 [P] Escrever `docs/architecture/adr/0031-negocios-web-cloudflare-pages.md` a partir do rascunho do research (P6 respondida com a recomendação: Cloudflare Pages, `wrangler` fixado no `package.json` da raiz, CSP do rascunho)
- [x] T004 [P] Atualizar `docs/architecture/adr/0006-agenda-blocks-exclusion.md` para "aceito": dono da agenda `coalesce(profile_id, id)` calculado por trigger, re-chaveamento só dos blocos futuros, tipos `appointment`, `buffer`, `time_off` e `block`, sem `processing` no MVP (research R1 e R2)
- [x] T005 [P] Acrescentar a `ConflictCodes` em `packages/horelia_core/lib/src/failures/app_failure.dart` os códigos usados pelos dois apps: `establishmentUnavailable` (`establishment_unavailable`), `bookingLimitReached`, `clientOverlap`, `serviceUnavailable`, `professionalUnavailable`, `noPreferenceDisabled`, `noteTooLong`, `waitlistDateInvalid`, `agendaConflict` e `profileIncomplete` (`profile_incomplete`; a 003 não definiu código, então vale este), com teste em `packages/horelia_core/test/src/failures/app_failure_test.dart` (`feat(core): add the agenda conflict codes`)
- [x] T006 Conferir, assim que a frente da 004 tiver C4 a C6 e C9 na branch dela, os nomes e as formas de [contracts/entradas-da-004.md](contracts/entradas-da-004.md) contra `specs/004-catalogo-e-equipe/contracts/spec-005.md`: `staff_members.position` (ordem da equipe), `staff_time_off.kind` com os quatro valores (`day_off`, `vacation`, `block`, `other`), `services.status` e `taken_down_at`, `business_hours.weekday` ISO, `private.closed_days`; e que `private.my_staff_member_ids()` nasce na C5 (esta spec reaproveita, não recria). Diferença de forma vira pergunta no relatório **Feito (frente 37)**: nomes e formas conferem com `spec-005.md` da 004; nenhuma diferença de forma.
- [x] T007 Pedir ao orquestrador, para a frente da 003 (o plano da 003 ainda não os tem): as funções `private.count_upcoming_appointments(p_profile_id uuid) returns int` (devolve 0) e `private.export_agenda_data(p_profile_id uuid) returns jsonb` (devolve `{}`), chamadas por `get_account_deletion_summary` e `private.account_data_export`, para a M12 recriar; e a guarda de salão encerrado honrando a marca `horelia.erasure` também nas tabelas da agenda (research R20). **Entregue pela spec 003**: as duas funções já existem na branch da 003 (stubs que devolvem 0 e `'{}'`) e são chamadas por `get_account_deletion_summary` e `account_data_export`; `erase_account` liga a marca `horelia.erasure` na transação inteira, então as guardas das tabelas da agenda só precisam respeitá-la, e isso fica nas migrations desta spec

### Desenho das telas do salão (antes de qualquer código do Negócios)

As pranchas NGW-01 a NGW-04 (Negócios web) são telas; o prefixo não é NEG para não
confundir com as decisões NEG-01 a NEG-09 do `docs/product/decisions.md` (a spec cita NEG-07
e NEG-08, que são decisões). Ficam numa página nova do canvas do Claude Design, "V2 ·
Negócios beta", com o design system atual (DS-00 a DS-06), em tela larga (1280 × 800) e no
celular (390 × 844), com os estados carregando (DS-01), vazio, sem internet, erro e sem
permissão (DS-06).

- [x] T008 [P] Prancha NGW-01 Entrar (e-mail e código de 6 dígitos, só código no beta, P5), com `HTextField`, `HCodeField`, `HButton` e `HNotice`; código salvo em `docs/design/fontes/claude-design-v2/V2-NGW-01-Entrar.dc.html` (tela larga, e-mail) e `V2-NGW-01-Codigo-celular.dc.html` (celular, código)
- [x] T009 [P] Prancha NGW-02 Escolher o salão: lista dos salões com o papel, encerrado como somente leitura, convites pendentes para o e-mail dela com "Aceitar" (P7), vazio ("Você ainda não faz parte de nenhum salão"); `docs/design/fontes/claude-design-v2/V2-NGW-02-Escolher-o-salao.dc.html` e `V2-NGW-02-Sem-salao-celular.dc.html`
- [x] T010 [P] Prancha NGW-03 Agenda: dia em colunas por profissional (a partir de 1024 px) e em lista por profissional no celular; semana em grade de 7 dias; escolha da profissional (dona e gerência), dia anterior e seguinte, "Hoje"; lista "Ficou sem fechar"; as peças atendimento, limpeza, bloqueio, ausência, "ocupado" (outro salão, sem detalhe) e sem fechar; `docs/design/fontes/claude-design-v2/V2-NGW-03-Agenda-dia.dc.html`, `V2-NGW-03-Agenda-semana.dc.html`, `V2-NGW-03-Agenda-celular.dc.html` e os estados em `V2-NGW-03-Agenda-estados.dc.html`
- [x] T011 [P] Prancha NGW-04 Detalhe do horário: painel ao lado na tela larga e folha de baixo no celular; nome da cliente e link discreto de WhatsApp, serviços, quem atende, recado, situação, presença ("confirmada", "sem resposta"), marcas (cancelou ou remarcou fora do prazo, fora da jornada, profissional desativada, serviço fora do ar, fechado sozinho, conta excluída), histórico e só as ações que o servidor permite; folhas "Bloquear horário" (início, fim, recado), "Cancelar" (motivo obrigatório) e a confirmação de "Faltou"; `docs/design/fontes/claude-design-v2/V2-NGW-04-Detalhe.dc.html`, `V2-NGW-04-Detalhe-celular.dc.html` e `V2-NGW-04-Folhas.dc.html`
- [x] T012 Revisar as quatro pranchas (resultado e especificação em [contracts/componentes-agenda.md](contracts/componentes-agenda.md)): render com `node tools/design/render_v2.cjs V2-NGW` (PNG em `build/design/v2`), `design:accessibility-review` (contraste AA, foco pelo teclado com `focusRing`, área de toque 48 × 48, leitor de tela lendo cada horário como "15:00 a 16:00, Maria, escova com Ana Paula, confirmado"), `design:ux-copy` nos textos; escrever a especificação dos componentes `HAgendaTimeline`, `HAgendaEntry`, `HAgendaWeekCell` e `HSidePanel` (variantes, estados, tokens) para o pedido da seção do `docs/design/design-system.md` ao orquestrador (T141)
- [x] T013 **Espera o dono.** Portão: o dono aprova NGW-01 a NGW-04 no canvas (item 2 da lista do dono no plano). Sem a aprovação, T118 a T122 e as telas da fase 9 não começam. **Aprovado pelo dono em 26/11/2026, com as cinco recomendações** (`docs/product/decisions.md`, seção 6.2)

### Sinais do Realtime (fase 6 do plano; não espera nada)

- [x] T014 [P] Criar `packages/horelia_data/lib/src/realtime/horelia_realtime.dart`: `HoreliaRealtime.watch(String topic)` devolve `Stream<void>` de um canal privado do Broadcast, renova o token do canal quando a sessão renova, emite um sinal ao reconectar e junta sinais seguidos em 300 ms; exportar em `packages/horelia_data/lib/horelia_data.dart` (bloco só); testes com canal falso em `packages/horelia_data/test/src/realtime/horelia_realtime_test.dart` (sinal, junção de 300 ms, reconexão, token renovado, cancelar a assinatura) (`feat(data): add the realtime signals helper`)

**Checkpoint**: decisões aceitas, códigos no `horelia_core`, pranchas aprovadas (ou na fila
do dono) e o ajudante de sinais pronto.

---

## Phase 2: Fundação do banco (fase 1 do plano: M1 a M4)

**Purpose**: tipos, regras da agenda, blocos com a exclusão, agendamentos, fichas, lista de
espera e tabelas dos avisos, todos protegidos e testados. Bloqueia todas as histórias.

### M1 `add_agenda_types_and_booking_rules` (só depende da spec 001: pode começar já)

- [x] T015 Criar `supabase/migrations/<ts>_add_agenda_types_and_booking_rules.sql`: os 13 tipos com os valores exatos de [data-model.md](data-model.md#tipos-enumerados) (`appointment_status`: `confirmed`, `attendance_confirmed`, `completed`, `no_show`, `cancelled_by_client`, `cancelled_by_establishment`; `appointment_source`: `app`; `agenda_block_kind`: `appointment`, `buffer`, `time_off`, `block`; `reminder_lead`: `minutes_30`, `hours_2`, `hours_6`, `hours_24`; `day_period`: `morning`, `afternoon`, `evening`; `cancel_reason`: `unforeseen`, `changed_mind`, `found_other_time`, `other`; `waitlist_status`: `active`, `booked`, `left`, `removed`; `close_outcome`: `completed`, `no_show`; `notification_audience`: `client`, `establishment`; `notification_kind`: os 8 da tabela dos avisos; `notification_status`: `scheduled`, `delivered`, `cancelled`; `delivery_channel`: `email`, `whatsapp`, `push`; `delivery_status`: `queued`, `sending`, `sent`, `failed`, `skipped`)
- [x] T016 No mesmo arquivo: `establishment_booking_rules` (`min_advance_minutes` "padrão 30; de 0 a 1.440", `horizon_days` "padrão 60; de 1 a 365", `slot_step_minutes` "padrão 30; de 5 a 120", `free_cancel_hours` "padrão 24; de 0 a 168", `late_tolerance_minutes` "padrão 15; de 0 a 120", `max_future_bookings_per_client` "padrão 3; de 1 a 20", `no_preference_enabled` "padrão `true`"); trigger `after insert` em `establishments` e as linhas dos salões que já existem; `private.set_updated_at`; guarda de salão encerrado; política `booking_rules_select_team` e `grant select` para `authenticated`; histórico `booking_rules.updated` (antes e depois); a `check` de `audit_log.actor_capacity` ganha `client`, sem mexer nas linhas antigas (research R12)
- [x] T017 No mesmo arquivo, ajudantes de tempo em `private` (sem `execute` para a API): `local_instant(p_day date, p_time time, p_tz text)` (nulo para hora que não existe, a primeira ocorrência para hora repetida), início e fim do dia local em instantes, dia local de um instante, período de um instante ("manhã (antes do meio-dia), tarde (12h às 18h), noite (18h em diante)"), e as constantes da plataforma numa função imutável (recado até 300 caracteres, até 5 serviços, "poucas vagas" = 1 ou 2, silêncio das 21h às 8h)
- [x] T018 [P] Criar `db-tests/120_booking_rules.test.sql`: padrões da Q8 em salão novo e nos antigos; valores fora dos limites recusados; a equipe lê, outro salão não, cliente e visitante não; nenhuma escrita direta; mudança gera um registro com antes e depois
- [x] T019 [P] Criar `db-tests/130_time_zones.test.sql` (base): `local_instant` em `America/Sao_Paulo`, `America/Santiago` (troca à meia-noite) e `America/New_York` (troca às 2h) em datas de 2026; hora que não existe dá nulo, hora repetida dá a primeira; limites de um dia de 23 h e de um de 25 h; períodos na virada das 12h e das 18h
- [x] T020 [P] Ampliar `db-tests/000_foundation.test.sql` (os tipos; `search_path` vazio nas funções novas; ajudantes fora do alcance da API), `db-tests/060_audit_log.test.sql` (condição `client` aceita; linhas antigas intactas) e `db-tests/070_isolation.test.sql` (seção de `establishment_booking_rules`)
- [x] T021 Validar e fazer o commit de M1 (`feat(db): add agenda types and booking rules`; Refs: FR-001, FR-002, FR-066)

### Helpers de cenário

- [x] T022 **Espera 004: C4 a C6.** Ampliar `db-tests/001_helpers.test.sql`, reaproveitando os helpers de catálogo da 004: `tests.create_agenda_salon(...)` (Studio Bela Flor aprovado, fuso `America/Sao_Paulo`, Ana Paula e Juliana na escova de 45 min, Bianca na manicure, horário do salão e jornadas das 9h às 18h com almoço), `tests.create_client(email, full_name, phone)` com o cadastro completo, `tests.link_staff_login(staff_member_id, profile_id)` (a Ana com login no Studio Bela Flor e no Espaço Dália) e instantes fixos no fuso do salão para passar como `p_now`; entra no commit da M2

### M2 `add_agenda_blocks`

- [x] T023 **Espera 004: C5, C6.** Criar `supabase/migrations/<ts>_add_agenda_blocks.sql`: `agenda_blocks` com as colunas de [data-model.md](data-model.md#agenda_blocks-compromissos-na-agenda-adr-0006) (`period` "`[início, fim)`; início antes do fim; no máximo 24 h no tipo `block`"; `note` "só em `block`: o recado, até 300 caracteres"; `appointment_id` "obrigatório em `appointment` e `buffer`" e `appointment_item_id` "obrigatório em `appointment`" como `uuid` **sem FK nesta migration**, porque as tabelas nascem na M3; `time_off_id` "obrigatório em `time_off`, único entre os ativos"; `agenda_owner_id` só por trigger); `exclude using gist (agenda_owner_id with =, period with &&) where (active)`; os índices de data-model.md; `private.agenda_owner_of`; reaproveitar `private.my_staff_member_ids()` da C5 (o plano diz que a M2 cria, mas a 004 já criou com o mesmo sentido); triggers `before insert, update` (dono da agenda, guarda de salão encerrado, `block_in_past`, `invalid_period`, `reason_too_long`) e a tradução do `23P01` para `agenda_conflict` com a lista `[{ "starts_at", "ends_at", "kind" }]` no `detail`, sem nome de cliente de outro salão; políticas `agenda_blocks_select_managers` e `agenda_blocks_select_own_staff`, `grant select`; histórico `agenda_block.created` e `agenda_block.released` só no tipo `block`
- [x] T024 No mesmo arquivo, os triggers nas tabelas da 004 (contrato `spec-005.md` da 004): o espelho de `staff_time_off` (`after insert, update`, inclusive o `deleted_at`) mantém o bloco `time_off` para os quatro tipos e recusa a ausência por cima de atendimento (`agenda_conflict` com a lista, Q5), e a migration copia as ausências vivas; o re-chaveamento em `staff_members` (`after update of profile_id`) muda o dono só dos blocos ativos que ainda não terminaram e recusa a ligação com conflito em outro salão; e a recusa da P1: fechamento em `establishment_closures` (criar ou aumentar) e retirada de `establishment_holiday_openings` por cima de atendimento ativo (`agenda_conflict` com a lista). A tabela de migrations do plano não põe a P1 em nenhuma migration; fica aqui, junto das outras recusas da Q5 **Nota**: P1 com triggers adiados até o fim da transação (a importação da 004 apaga e regrava fechamentos e aberturas); folgas da mesma conta em dois salões podem se cruzar (faixa por folga na exclusão).
- [x] T025 [P] Criar `db-tests/121_agenda_blocks.test.sql`: sobreposição recusada e encostar aceito; dono com e sem login; a Ana nos dois salões com um dono só; re-chavear ao ligar, desligar e religar, só o futuro; ligação recusada com conflito; espelho das ausências (os quatro tipos; criar, mudar, apagar; as existentes copiadas); ausência, fechamento e retirada da abertura no feriado por cima de atendimento recusados com a lista (o bloco de atendimento criado como `postgres` no teste); bloqueio no passado, maior que 24 h e recado com mais de 300 caracteres; guarda de salão encerrado; o `detail` sem dado do outro salão
- [x] T026 [P] Ampliar `db-tests/070_isolation.test.sql` (seção de `agenda_blocks`: A não lê B, profissional não lê colega, a Ana no A não lê o bloco dela no B, escrita direta recusada) e `db-tests/060_audit_log.test.sql` (um registro por bloqueio criado e liberado; `time_off` sem registro aqui, R12) **Nota**: a Ana, pela matrícula dela no B, lê o próprio bloco do B; o teste prova que ninguém do A lê o B.
- [x] T027 Validar e fazer o commit de M2 (`feat(db): add agenda blocks with exclusion constraint`; Refs: FR-022, FR-024, FR-028, FR-058)

### M3 `add_appointments_and_clients`

- [x] T028 **Espera 004: C4, C5.** Criar `supabase/migrations/<ts>_add_appointments_and_clients.sql`: `clients` ("Único: (`establishment_id`, `profile_id`)"; sem nome nem celular); `appointments` (as colunas de data-model.md; `note` "até 300 caracteres"; `request_id` "único com `client_profile_id`"; `waitlist_entry_id` sem FK até a M4); `appointment_items` (`position` "1 a 5, a ordem", único com o agendamento; colunas congeladas; `price_cents` "nulo em 'sob avaliação'"); as FKs de `agenda_blocks.appointment_id` e `appointment_item_id`; os índices de data-model.md; guarda de salão encerrado nas três (honrando a marca `horelia.erasure` quando a 003 a tiver)
- [x] T029 No mesmo arquivo: trigger `before update` em `appointments` com a máquina de situações (só os pares da tabela do FR-052; qualquer outro `invalid_status_transition`) e as colunas congeladas imutáveis (cliente, salão, regras do momento, `request_id`); `private.display_status(appointments, p_now)` (`awaiting_close` quando `confirmed` ou `attendance_confirmed` e o fim passou); helpers `private.my_appointment_ids_as_staff()` e `private.my_client_ids_as_staff()` (`execute` para `authenticated`); políticas de [policies.md](contracts/policies.md) para `clients`, `appointments` e `appointment_items`, só `grant select`; histórico `appointment.created`, `appointment.rescheduled` (um registro só, com a situação no antes e no depois), `appointment.status_changed` e `appointment.reminder_changed`
- [x] T030 [P] Criar `db-tests/125_status_machine.test.sql` (base): cada par da tabela aceito e cada par fora dela recusado; colunas congeladas imutáveis; `display_status` com `awaiting_close`
- [x] T031 [P] Ampliar `db-tests/060_audit_log.test.sql` (um registro por mudança; remarcar gera um) e `db-tests/070_isolation.test.sql` (seções de `clients`, `appointments` e `appointment_items`: cliente 1 não lê a 2, profissional não lê os da colega, A não lê B, visitante sem acesso, escrita direta recusada)
- [x] T032 Validar e fazer o commit de M3 (`feat(db): add appointments and client records`; Refs: FR-016, FR-020, FR-052, FR-053, FR-056, FR-057, FR-061, SC-009)

### M4 `add_waitlist_and_notification_tables`

- [x] T033 Criar `supabase/migrations/<ts>_add_waitlist_and_notification_tables.sql`: `waitlist_entries` (`local_date` "de hoje até o horizonte", `periods` "pelo menos um", `lines` no formato de `p_lines`, "Único entre as ativas: (`client_profile_id`, `establishment_id`, `local_date`)", "vencida" calculada por função, guarda de salão encerrado); a FK de `appointments.waitlist_entry_id`; `profile_notification_preferences` (`reminder_lead` "padrão `hours_24`"); `notifications` (`dedupe_key` "único", sem a guarda de salão encerrado); `notification_deliveries` (`attempts` "padrão 0; `failed` na sexta", sem endereço nem texto, sem `grant` para a API); `private.notification_channels` com `in_app` ligado e `email` (teto 80), `whatsapp` e `push` desligados, RLS sem política; a fila `pgmq` `agenda_openings`; as políticas e os `grant` de [policies.md](contracts/policies.md); os índices de data-model.md
- [x] T034 [P] Criar `db-tests/127_waitlist.test.sql` e `db-tests/128_notifications.test.sql` (base): restrições, a cliente lê só as próprias entradas e os avisos dela já entregues, "vencida" calculada, ninguém lê `notification_deliveries` nem os canais
- [x] T035 [P] Ampliar `db-tests/070_isolation.test.sql` (seções de `waitlist_entries`, `profile_notification_preferences`, `notifications`, `notification_deliveries`) e `db-tests/000_foundation.test.sql` (a fila e `private.notification_channels` fora da API)
- [x] T036 Validar e fazer o commit de M4 (`feat(db): add waitlist and notification tables`; Refs: FR-040, FR-045, FR-049, FR-050)

**Checkpoint**: as 9 tabelas e a do `private` existem, protegidas e testadas; o banco ainda
não oferece horário nem marca nada.

---

## Phase 3: User Story 1 · horários livres no banco (fase 1 do plano: M5) (Priority: P1) 🎯

**Goal**: os horários livres, o calendário do mês, os mais próximos e o próximo horário,
calculados a partir das entradas da 004 (US-040).

**Independent Test**: `122_availability` e `130_time_zones` verdes num salão com três
profissionais, jornadas e horários marcados, para um serviço, dois em sequência e "sem
preferência"; a medição do SC-003 dentro da meta.

- [x] T037 [US1] **Espera 004: C4 a C6 e os helpers de visibilidade da C9.** Criar `supabase/migrations/<ts>_add_availability.sql`: `private.resolve_booking_lines` (de 1 a 5 linhas; `private.is_bookable_service`; opção obrigatória e do próprio serviço; adicionais do serviço; profissional ativa que faz o serviço; recusas `service_unavailable`, `professional_unavailable`, `invalid_service_choice`, `no_preference_disabled`); faixas do salão e da jornada do dia (com `private.closed_days` e o feriado que o salão não abre); `private.compute_slots(salão, linhas, de, até, p_now, p_ignore_appointment_id)` em SQL de conjunto (candidatos no passo do salão a partir do início de cada faixa em hora local, por `local_instant`; serviços em sequência; limpeza depois do último serviço de cada profissional, dentro da jornada; interseção com o horário do salão; `not exists` contra o GiST; antecedência, horizonte e salão `approved`); `private.day_levels` (`closed`, `full`, `few` com 1 ou 2, `available`; a contagem para no terceiro); `private.nearest_slots` (até 3, de 3 dias antes a 7 depois, nunca o pedido); `private.assign_staff` (a menos ocupada no dia local em todos os salões, empate por `position` e depois `id`)
- [x] T038 [US1] No mesmo arquivo: `private.next_free_slot_for_staff` (serviço mais curto que ela faz, opção mais curta, sem adicionais, com a limpeza), `private.next_free_slot_for_establishment` (o mais cedo da equipe visível), `private.has_free_slot_on`; as funções públicas `get_availability_month`, `get_available_slots` e `get_nearest_slots` com as formas de [rpc-cliente.md](contracts/rpc-cliente.md#horários-livres-convidada-e-cliente), `establishment_unavailable` fora de `approved`, `grant execute` para `anon` e `authenticated`, nada de quem marcou nem do motivo de um bloqueio
- [x] T039 [P] [US1] Criar `db-tests/122_availability.test.sql` com a tabela de casos do SC-002 (jornada, pausa, compromissos, sequência, "sem preferência", antecedência, horizonte, feriado, fechamento, limpeza, outro salão da mesma profissional, meia-noite) e os cenários 1 a 10 da US-040; calendário com os quatro níveis; mais próximos; salão fora de `approved` sem horário; convidada vê o mesmo, sem dado de ninguém; próximo horário da profissional e do salão, "tem horário no dia"
- [x] T040 [P] [US1] Ampliar `db-tests/130_time_zones.test.sql`: horários nos dias de troca de `America/Santiago` e `America/New_York` (hora que não existe não é oferecida, repetida vale a primeira, dias de 23 e 25 h certos); fuso da sessão diferente não muda o resultado; trocar o fuso do salão mantém os instantes marcados
- [x] T041 [P] [US1] Ampliar `db-tests/000_foundation.test.sql`: as três funções de horários livres na lista curta do `anon`
- [x] T042 [US1] Criar `supabase/tests/bench/run.sh` e o gerador (25 salões, 10 profissionais cada, jornadas das 9h às 19h com almoço, 60 dias com 60% da agenda ocupada; recusa rodar fora da pilha local) e medir com `explain analyze`, 100 vezes cada: dia com um serviço e com "sem preferência" e dois serviços (< 1 s), mês (< 1,5 s), 20 cartões (< 1,5 s). Fora da meta: plano B do research (R4, R19) e nova medição antes de seguir; os números vão no relatório da frente **Feito**: dia 4 ms, dois serviços 25 ms, mês 324 ms, 20 cartões 724 ms (p95, 66 mil agendamentos); carga do volume com triggers desligados.
- [x] T043 [US1] Validar e fazer o commit de M5 (`feat(db): add availability calculation`; Refs: FR-003 a FR-011, FR-015, FR-067, FR-070, SC-002, SC-003)

**Checkpoint**: o banco calcula horários livres de verdade; a convidada já consegue
consultar pela função.

---

## Phase 4: Funções da cliente e do salão no banco (fase 2 do plano: M6, M7 e a disputa)

**Goal**: marcar, ler, cancelar, remarcar, presença, lembrete, lista de espera e leitura dos
avisos pela cliente; a agenda do salão com bloquear, liberar, cancelar e fechar; a disputa
real provada com 10 conexões (a parte do banco de US-041 a US-051).

**Independent Test**: `123`, `124`, `125`, `126`, `127` e `128` verdes, e
`supabase/tests/concurrency/run.sh` com exatamente um vencedor em cada combinação.

### M6 `add_client_booking_rpcs` (um arquivo, um commit)

- [x] T044 [US2] **Espera 003: 003-M10.** Criar `supabase/migrations/<ts>_add_client_booking_rpcs.sql` com `book_appointment` como no research R6. **Ordem dos parâmetros**: `(p_establishment_id uuid, p_lines jsonb, p_starts_at timestamptz, p_request_id uuid, p_note text default null, p_waitlist_entry_id uuid default null)`; o contrato põe `p_request_id` depois de `p_note`, o que o Postgres não aceita (parâmetro sem padrão depois de um com padrão), e o app chama por nome. Faz: trava `pg_advisory_xact_lock` pela conta; pedido repetido devolve o mesmo agendamento sem gravar nem gerar histórico; confere logada, cadastro completo (`profile_incomplete`: `full_name` e `phone_e164` preenchidos e `deleted_at` nulo), salão `approved`, linhas, horário (`slot_unavailable`), limite (`booking_limit_reached`, com o limite no `detail`), sobreposição com outro horário dela em qualquer salão (`client_overlap`, com o id do outro no `detail`) e recado (`note_too_long`); "sem preferência" pelo `assign_staff`, tentando a próxima numa subtransação até 5 vezes; `23P01` vira `slot_unavailable`; cria a ficha no primeiro agendamento, nunca pelo celular; grava agendamento, serviços e blocos (atendimento e limpeza); congela prazo e tolerância; a antecedência do lembrete vem da preferência; marca `booked` a entrada da lista de espera dela naquele salão e dia; `private.set_audit_context('client', ...)`
- [x] T045 [US2] No mesmo arquivo: `list_my_appointments(p_scope)` (`upcoming` com a lista de espera ativa, `past` do mais novo ao mais antigo) e `get_my_appointment` com a forma `Appointment` de [rpc-cliente.md](contracts/rpc-cliente.md#agendamentos-da-cliente) (`display_status`, `address_line` completo também de quem atende em casa, `accepts_bookings`, `attendance_requested`, `late_reschedule_available`, `free_cancel_until`, `rating` nulo); outra pessoa recebe `not_found`
- [x] T046 [US6] No mesmo arquivo: `cancel_appointment` (antes do início; fora do prazo só com `p_accept_late`, marcando `cancelled_late`; motivo opcional do tipo `cancel_reason`; desativa os blocos; repetir devolve o estado; `cancel_notice_passed`, `invalid_appointment_status`)
- [x] T047 [US7] No mesmo arquivo: `get_reschedule_month` e `get_reschedule_slots` (mesmos serviços e profissionais, sem os blocos do próprio agendamento; `late_reschedule_used`, `invalid_appointment_status`, `establishment_unavailable`) e `reschedule_appointment` (troca os blocos na mesma transação; fora do prazo uma vez com `p_accept_late`, marcando `late_reschedule_used` e `rescheduled_late_at`; `reschedule_notice_passed` quando o prazo venceu com a tela aberta; volta a `confirmed` e o pedido de presença recomeça; prazo do horário novo com as horas congeladas; mesmo início repetido não muda nada; `slot_unavailable` deixa no horário antigo; `client_overlap`)
- [x] T048 [US10] No mesmo arquivo: `confirm_attendance` (de início − 24 h até o início, só de `confirmed`; já confirmada devolve o estado sem erro; `attendance_not_open`, `invalid_appointment_status`)
- [x] T049 [US9] No mesmo arquivo: `set_appointment_reminder` (histórico `appointment.reminder_changed`), `get_notification_preferences`, `save_notification_preferences`, `get_notification_channels`, `list_my_notifications` (com `place_slug`, `appointment_id` e `has_offer`), `count_my_unread_notifications`, `mark_notification_read` e `mark_all_notifications_read` (idempotentes)
- [x] T050 [US8] No mesmo arquivo: `join_waitlist` (cadastro completo; salão `approved`; uma entrada por dia, o mesmo dia de novo atualiza; `waitlist_date_invalid`, `waitlist_periods_required` e os códigos de linha), `leave_waitlist` (sair de novo ou de uma vencida não é erro; `not_found`) e `get_waitlist_offer` (`{ "status": "expired" }` quando a entrada venceu ou saiu)
- [x] T051 [P] [US2] Criar `db-tests/123_booking.test.sql`: cenários 1 a 10 da US-041 no banco; cada recusa (inclusive horário que ficou perto demais ou passou do horizonte, salão suspenso, serviço ou profissional que saiu, cadastro incompleto); convidada recebe `42501`; pedido repetido devolve o mesmo; ficha criada no primeiro e nunca ligada pelo celular; valores e regras congelados depois de o salão mudar preço, duração e prazo; "sem preferência" escolhe a menos ocupada contando o outro salão; entrada da lista atendida. **Espera 003: 003-M13** para o caso da conta excluída
- [x] T052 [P] [US6] Criar `db-tests/124_reschedule_cancel.test.sql` com cancelar: dentro e fora do prazo (com e sem `p_accept_late`), começado, já cancelado, concluído e com falta recusados, repetição sem erro, blocos liberados
- [x] T053 [US7] Ampliar `db-tests/124_reschedule_cancel.test.sql` com remarcar: dentro do prazo duas vezes, fora do prazo uma vez, a terceira recusada com `late_reschedule_used`; `reschedule_notice_passed`; o horário novo pego deixa o antigo; presença volta a `confirmed`; prazo contado do horário novo
- [x] T054 [P] [US10] Ampliar `db-tests/125_status_machine.test.sql`: janela da presença (antes das 24 h recusada, começado recusado, repetida sem erro)
- [x] T055 [P] [US8] Ampliar `db-tests/127_waitlist.test.sql`: entrar (uma por dia, de novo atualiza), sair, vencer no fim do dia, atendida ao marcar; convidada e salão suspenso recusados
- [x] T056 [P] [US9] Ampliar `db-tests/128_notifications.test.sql`: preferência padrão e gravada; canais; lista, contagem e marcar como lido, só os dela
- [x] T057 [P] [US2] Ampliar `db-tests/070_isolation.test.sql` e `db-tests/000_foundation.test.sql`: cliente 1 chamando cada função com um id da cliente 2 recebe `not_found` (FR-062); as funções só para `authenticated`, menos as três de horários livres
- [x] T058 [US3] Criar `supabase/tests/concurrency/run.sh` (só na pilha local; recusa outro host) e os cenários em `supabase/tests/concurrency/scenarios/`: abre 10 sessões `psql` ao mesmo tempo, cada uma com o papel e as claims de uma pessoa como a API, larga juntas e confere o resultado. Combinações desta migration: 10 clientes no mesmo horário da Ana (1 passa, 9 `slot_unavailable`); a Ana em dois salões (1 passa); remarcar para as 16h contra marcar as 16h (quem remarcava continua no antigo); a mesma cliente em dois aparelhos e dois salões (1 passa, o outro `client_overlap`); o mesmo `request_id` 10 vezes (1 agendamento, 10 respostas iguais) **Nota**: fixture em `.psql` (o `supabase test db` roda todo `.sql` de `supabase/tests`).
- [x] T059 Validar M6 com os testes, o roteiro de concorrência e a medição de marcar, remarcar e cancelar em `supabase/tests/bench/run.sh` (< 2 s em 95% dos casos; fora da meta, parar e relatar) e fazer o commit (`feat(db): add client booking rpcs`; Refs: FR-012 a FR-021, FR-035 a FR-040, FR-043, FR-045, FR-051, FR-055, FR-062, SC-001, SC-004) **Feito**: marcar 11 ms, remarcar 10 ms, cancelar 3 ms (p95).

### M7 `add_salon_agenda_rpcs` (um arquivo, um commit)

- [x] T060 [US4] Criar `supabase/migrations/<ts>_add_salon_agenda_rpcs.sql`: um ponto único de conferência da pessoa do salão (o papel conferido no salão do registro, nunca "em algum salão"), usado por todas as funções do salão, onde a exigência do segundo fator entra depois (P4; hoje não exige); `private.assert_staff_action(p_appointment_id, p_roles)` ("profissional do horário" = qualquer uma que atende um dos serviços, P10); `list_my_establishments` (vínculos ativos, encerrado como somente leitura, convites pendentes para o e-mail confirmado dela); `get_salon_agenda` com a forma de [rpc-salao.md](contracts/rpc-salao.md#agenda-neg-03) (a profissional só a dela, `p_staff_member_id` de outra é `forbidden`; `busy_elsewhere` sem detalhe; marcas `late_cancel`, `late_reschedule`, `outside_schedule`, `staff_inactive`, `service_unavailable`, `auto_closed`, `unclosed`, `account_deleted` calculadas na hora; `attendance` com `no_answer`; `unclosed`); `get_salon_appointment` (cabeçalho, serviços, histórico lido do `audit_log`, ações permitidas calculadas: `can_cancel`, `can_complete`, `can_mark_no_show`, `can_correct`)
- [x] T061 [US4] No mesmo arquivo: `block_agenda_time` (dona e gerência para qualquer profissional, a profissional só a dela), `release_agenda_block` (liberar de novo não é erro) e `cancel_appointment_by_establishment` (antes do início; motivo obrigatório até 300 caracteres, gravado só no `audit_log.reason`; desativa os blocos; repetir devolve o estado; `reason_required`, `reason_too_long`, `invalid_appointment_status`)
- [x] T062 [US11] No mesmo arquivo: `close_appointment` (concluído a partir do início; faltou depois do início mais a tolerância congelada, liberando os blocos; correção `completed` ⇄ `no_show` só dona e gerência até 7 dias depois do início; `appointment_not_started`, `no_show_too_early`, `correction_window_passed`, `invalid_status_transition`, `forbidden`)
- [x] T063 [US12] No mesmo arquivo: `update_booking_rules` (a dona; o admin no beta, com a condição `platform_admin`, P3; só as chaves enviadas, dentro dos limites; `invalid_booking_rule` com a chave no `detail`) e `get_attendance_metrics` (a dona e o admin; SC-011)
- [x] T064 [P] [US4] Criar `db-tests/126_salon_agenda.test.sql`: cenários 2 a 8 da US-043 no banco; o que dona, gerência e profissional veem; "ocupado" do outro salão sem detalhe; bloquear, liberar, cancelar com motivo, concluir, faltou e corrigir; ações calculadas; duas pessoas do salão no mesmo horário (vale a primeira, a segunda recebe `invalid_appointment_status`); as marcas da Q5 depois de diminuir a jornada, desativar a profissional e tirar o serviço do ar
- [x] T065 [P] [US11] Ampliar `db-tests/125_status_machine.test.sql`: tempos e papéis pelo `close_appointment` (tolerância congelada, 7 dias, correção só dona e gerência)
- [x] T066 [P] [US12] Ampliar `db-tests/120_booking_rules.test.sql`: `update_booking_rules` pela dona e pelo admin, gerência recusada, limites, a regra nova não muda agendamento marcado
- [x] T067 [P] [US4] Ampliar `db-tests/060_audit_log.test.sql` (um registro por ação do salão, com a condição `owner`, `manager`, `professional` ou `platform_admin`; o motivo só no histórico) e `db-tests/070_isolation.test.sql` (funções do salão com ids do B dão `forbidden`; profissional com a colega; vínculo desativado) **Nota**: os registros por papel estão em `126` e `120`.
- [x] T068 [US3] Ampliar `supabase/tests/concurrency/` com a combinação cliente contra bloqueio do salão no mesmo intervalo (um dos dois; o outro recusado)
- [x] T069 Validar M7 com os testes e o roteiro e fazer o commit (`feat(db): add salon agenda rpcs`; Refs: FR-023 a FR-028, FR-054, FR-056, FR-057, FR-063, SC-008, SC-011)
- [x] T070 [P] [US3] Rodar o roteiro de concorrência no job Supabase de `.github/workflows/checks.yml`, depois do pgTAP (`ci(ci): run the booking race scenarios`)

**Checkpoint**: o banco marca, remarca, cancela, confirma presença e fecha; a disputa está
provada. O app da cliente já pode trocar a demonstração pela agenda real (fase 7a).

---

## Phase 5: Avisos, lista de espera, tempo real e tarefas (fase 3 do plano: M8 a M11)

**Goal**: lembretes e avisos agendados no banco e entregues na lista do app (e por e-mail
quando o dono ligar), a rodada da lista de espera, os sinais ao vivo e o fechamento
automático (US-044, US-047, US-048, US-050).

**Independent Test**: com `p_now` fixo, `127`, `128`, `129` e `132` provam cada aviso no
momento certo, a rodada, a autorização dos sinais e as tarefas; `deno test` da function.

### M8 `add_notification_scheduling`

- [x] T071 [US9] **Espera 003: 003-M14 (`pg_net` e Vault).** Criar `supabase/migrations/<ts>_add_notification_scheduling.sql`: `private.notify` (`dedupe_key` repetida não grava; aviso já vencido é entregue na lista do app na mesma transação), `private.schedule_reminder` (Q8: antecedência passada cai para 6 h, 2 h, 30 min; nenhum com menos de 30 min; silêncio das 21h às 8h vai para as 8h se ainda faltar 30 min, senão para as 20h da véspera; nenhum se as duas saídas passaram, research R15), `private.quiet_hours_adjust` (exceção do mesmo dia para cancelamento e vaga), `private.notification_text` (pt-BR, nomes de dia e mês escritos na função, hora no fuso do salão; nunca o recado, dado de outra cliente ou o motivo interno); triggers em `appointments` para os 6 avisos que nascem dele na tabela de data-model.md (a vaga é da M9 e o resumo das 21h, da M11), cancelando o lembrete em cancelamento, falta e encerramento e refazendo na remarcação e na troca da antecedência **Nota**: os avisos de criação nascem de um trigger por comando em `appointment_items`.
- [x] T072 [US9] No mesmo arquivo: `private.deliver_due_notifications(p_now)` (entrega, escreve título e texto, cria um envio por canal ligado); `claim_notification_deliveries` e `finish_notification_delivery` (`grant execute` só para `service_role`; ordem sorteada com `for update skip locked`; teto diário vira `skipped` com `daily_cap`; sem endereço, `skipped` com `no_address`; espera de 1, 2, 4, 8 e 16 min e `failed` na sexta); `private.kick_notification_dispatch` (`pg_net` com `notifications_dispatch_url` e `notifications_dispatch_secret` do Vault; sem eles, não faz nada); `private.set_notification_channel`
- [x] T073 [P] [US9] Ampliar `db-tests/128_notifications.test.sql`: cada aviso da tabela no momento certo e com o conteúdo mínimo; nenhum para horário cancelado ou mudado; lembrete pela Q8 (antecedência passada, silêncio nos dois sentidos, as duas saídas no passado); falta não avisa a cliente; canal ligado e desligado; teto diário; `claim` e `finish` só para `service_role`; espera crescente; nenhum recado no `payload`
- [x] T074 [P] [US9] Ampliar `db-tests/000_foundation.test.sql`: `claim_notification_deliveries` e `finish_notification_delivery` na lista da `service_role`, fora do `anon` e do `authenticated`
- [x] T075 [US9] Validar e fazer o commit de M8 (`feat(db): add notification scheduling`; Refs: FR-036, FR-045 a FR-050)

### M9 `add_waitlist_offers`

- [x] T076 [US8] **Espera 004: C4 a C6.** Criar `supabase/migrations/<ts>_add_waitlist_offers.sql`: triggers que põem a vaga na fila `agenda_openings` (bloco ativo que deixa de valer, um dia local por dia tocado; jornada e horário do salão, fechamento retirado, abertura no feriado criada, profissional ou serviço reativados, serviço ligado a mais uma profissional, com `local_date` nulo para todos os dias do horizonte); `private.process_agenda_openings(p_now)` (até 100 mensagens, 60 s de invisibilidade, agrupa por salão e dia, arquiva a de salão fora de `approved`); `private.offer_waitlist_entry(p_entry_id, p_now)` (serve pelo FR-042; aviso só com um início que não estava em `last_offered_slots` e 5 min depois do último; o mesmo `deliver_at` para a rodada; mesmo dia na hora, outro dia às 8h); trigger na entrada nova que confere na hora (FR-044); vencida nunca recebe aviso
- [x] T077 [P] [US8] Ampliar `db-tests/127_waitlist.test.sql`: cenários 2 a 10 da US-047 (todas avisadas na mesma rodada sem reservar, a profissional escolhida, vagas juntas em um aviso, vaga às 22h para amanhã sai às 8h, às 7h para hoje sai na hora, entrar com vaga já aberta avisa na hora, marcar tira a entrada, vencida sem aviso); entrada de serviço tirado do ar fica e nunca serve
- [x] T078 [US3] Ampliar `supabase/tests/concurrency/` com a combinação aviso da lista de espera contra cliente comum (1 agendamento)
- [x] T079 [US8] Validar e fazer o commit de M9 (`feat(db): add waitlist offers`; Refs: FR-041, FR-042, FR-044, SC-007)

### M10 `add_agenda_realtime`

- [x] T080 [US5] **Espera 003: 003-M10.** Criar `supabase/migrations/<ts>_add_agenda_realtime.sql`: `private.can_listen_topic(p_topic)` (`client:<profile_id>` a própria conta não excluída; `agenda:<establishment_id>` dona e gerência com vínculo ativo; `agenda:<establishment_id>:<staff_member_id>` dona, gerência e a pessoa ligada; qualquer outro formato recusado); política `agenda_topics_select` em `realtime.messages` para `authenticated`, sem política de `insert`; triggers com `realtime.send(..., private => true)` em `appointments`, `agenda_blocks` (também o tópico do outro salão da mesma profissional, só com o dia e o id), `waitlist_entries` e `notifications` (entregue e lido), com payload só de tipos, ids e dias locais (tabela dos sinais em [avisos-e-tarefas.md](contracts/avisos-e-tarefas.md#sinais-do-tempo-real)). Conferir `realtime.send` na pilha local da CLI 3.2.0; se não funcionar, o plano B do R13 é uma decisão nova: parar e relatar ao orquestrador
- [x] T081 [P] [US5] Criar `db-tests/129_realtime_authorization.test.sql`: cada tópico com cada papel; conta excluída e vínculo desativado recusados; os payloads gravados depois de cada ação sem nenhum dado pessoal
- [x] T082 [US5] Validar e fazer o commit de M10 (`feat(db): add agenda realtime signals`; Refs: FR-030, FR-033, FR-034)

### M11 `add_agenda_jobs`

- [x] T083 [US11] Criar `supabase/migrations/<ts>_add_agenda_jobs.sql`: `private.auto_close_appointments(p_now)` (concluído com `closed_automatically` e condição `system` quando o dia local do fim acabou há um dia inteiro; às 21h no fuso de cada salão, o aviso `establishment_unclosed_summary`), `private.purge_notification_deliveries(p_now)` (mais de 90 dias) e as 4 tarefas do `pg_cron` (`agenda-deliver-notifications` `* * * * *`, `agenda-waitlist-openings` `* * * * *`, `agenda-auto-close` `7 * * * *`, `agenda-purge-deliveries` `23 4 * * *`), cada uma com `pg_try_advisory_lock`
- [x] T084 [P] [US11] Criar `db-tests/132_jobs.test.sql` (fechamento no fim do dia seguinte pelo fim do horário, também depois da meia-noite; aviso das 21h por fuso; limpeza; tarefas registradas; trava contra duas execuções) e ampliar `db-tests/060_audit_log.test.sql` (fechamento automático gera um registro `system`) **Nota**: o registro `system` do fechamento está em `132`; a trava contra duas execuções não tem teste (pgTAP roda numa sessão só).
- [x] T085 [US11] Validar e fazer o commit de M11 (`feat(db): add agenda scheduled jobs`; Refs: FR-048, FR-054, SC-006)

### Edge Function `dispatch-notifications`

- [x] T086 [US9] **Espera 003: a pilha de functions do ADR-0027.** Criar `supabase/functions/dispatch-notifications/index.ts`: cabeçalho `x-horelia-dispatch-secret` comparado em tempo constante (401 sem ou errado); corpo validado por `zod` (`limit` de 1 a 50, padrão 20); `claim_notification_deliveries`; e-mail por `POST https://api.resend.com/emails` com `Idempotency-Key` igual ao `delivery_id` (2xx `sent`; 429 e 5xx `failed` com o código; 4xx de endereço `failed` final `resend_4xx`); `whatsapp` e `push` `skipped` com `not_configured`; devolve as contagens; uma falha não derruba as outras; nada pessoal no console
- [x] T087 [P] [US9] Criar os modelos em `supabase/functions/dispatch-notifications/templates/<kind>.ts`, um por tipo (pt-BR, hora no fuso do salão; sem recado, dado de outra cliente, motivo interno nem link para o app; o do salão sem o nome da cliente, P9, e com `NEGOCIOS_WEB_URL`), revisados com `design:ux-copy`
- [x] T088 [P] [US9] Criar `supabase/functions/dispatch-notifications/index_test.ts` (`deno test`): segredo ausente e errado; `zod`; a chave de idempotência; repetição por código; console espionado sem dado pessoal; modelos sem recado **Nota**: o arquivo é `handler_test.ts`, como na `account-cleanup`.
- [x] T089 [US9] `[functions.dispatch-notifications] verify_jwt = false` em `supabase/config.toml` e a publicação no `.github/workflows/main.yml` junto das functions da 003; commit (`feat(functions): add dispatch-notifications`; Refs: FR-049, FR-050) **Nota**: o `main.yml` já publica todas as functions; não mudou.

**Checkpoint**: avisos e lembretes saem na lista do app; o e-mail espera só o dono ligar.

---

## Phase 6: Conta, encerramento e leituras públicas (fase 4 do plano: M12, M13)

**Goal**: o que a exclusão da conta e o encerramento fazem na agenda, e o próximo horário de
verdade nos cartões (US-040, US-051).

**Independent Test**: `131_account_and_closing` e os casos de cartões do `122` e do
`115_public_shape` verdes. Estas migrations só vão para a `main` com a 003 e a 004 na
nuvem (plano, "Como as migrations chegam à nuvem", passo 4).

- [x] T090 [US12] **Espera 003: 003-M11, 003-M12 e os stubs de T007.** Criar `supabase/migrations/<ts>_add_account_and_closing_effects.sql`: trigger `after update of deleted_at` em `profiles` (horários futuros dela para `cancelled_by_client` com a condição `system` e o motivo `account_deleted` no `audit_log.reason`, não em `cancellation_reason`; salões avisados; entradas `removed`; avisos dela apagados; recado apagado de todos os agendamentos dela, também em salão encerrado, pela marca `horelia.erasure`; preferência apagada; atendimentos feitos ficam, sem nome e sem contato); `close_establishment` recriada (antes de mudar a situação: não começados para `cancelled_by_establishment` com a condição `owner` e o motivo `establishment_closed`; começados e abertos concluídos pela regra da Q4 com `system`; entradas `removed`; avisos agendados do salão cancelados, menos os de cancelamento); `private.count_upcoming_appointments` e `private.export_agenda_data` recriadas; `private.attendance_metrics_all` e `private.agenda_consistency_report` (SC-011, SC-012)
- [x] T091 [P] [US12] Criar `db-tests/131_account_and_closing.test.sql`: conta excluída (tudo acima; o resumo da CLI-64 conta os horários futuros; a agenda mostra `account_deleted`; a profissional com login excluída tem os blocos re-chaveados sem conflito); salão suspenso (sem horário, sem marcar, sem lista de espera, cancelar aceito, remarcar recusado, a equipe vê, cancela e fecha); salão encerrado (horários futuros cancelados e clientes avisadas, começados concluídos, somente leitura depois); assinatura em atraso não muda nada para a cliente (NEG-07); e ampliar `db-tests/060_audit_log.test.sql` com os registros da exclusão e do encerramento **Nota**: assinatura em atraso não existe no banco da 004 (sem situação em `subscriptions`): nada a testar; os registros da exclusão e do encerramento estão em `131`.
- [x] T092 [US12] Validar e fazer o commit de M12 (`feat(db): add account and closing effects on the agenda`; Refs: FR-059, FR-060, FR-064, SC-012)
- [x] T093 [US1] **Espera 004: C9 e `115_public_shape`.** Criar `supabase/migrations/<ts>_fill_availability_in_public_reads.sql`: recriar com a mesma forma `get_public_place`, `search_public_places` (`p_when` `today` e `tomorrow` pelo `has_free_slot_on`, só na página de resultados), `suggest_public_search` ("Com horário hoje por aqui"), `list_public_team` e `get_public_staff_member`, preenchendo `next_free_slot`, `free_cancel_hours`, `late_tolerance_minutes` e `accepts_no_preference`
- [x] T094 [P] [US1] Ampliar `db-tests/122_availability.test.sql` (cartões e filtros) e `db-tests/115_public_shape.test.sql` da 004 (as chaves novas; o plano lista só 4 arquivos ampliados, este é o quinto); medir os 20 cartões de novo com `supabase/tests/bench/run.sh` **Feito**: página de busca de 20 cartões 853 ms, "Horário hoje" 1,13 s (p95).
- [x] T095 [US1] Validar e fazer o commit de M13 (`feat(db): fill availability in public reads`; Refs: FR-009, FR-010)
- [x] T096 **Espera 004: seed do catálogo.** Ampliar `supabase/seed.sql` (só local): regras da agenda nos salões fictícios, uma cliente de teste com um agendamento dentro e outro fora do prazo, uma entrada na lista de espera (`chore(db): seed agenda test data`)

**Checkpoint**: a cadeia M1 a M13 inteira verde no local, pronta para o orquestrador.

---

## Phase 7: App da cliente com a agenda real (fase 5 do plano)

**Goal**: as telas da spec 002 trocam a demonstração pela agenda real, atrás das mesmas
interfaces, sem redesenho.

**Independent Test**: com `HORELIA_REAL_DATA` ligada e a pilha local, os passos 1 a 5 do
[quickstart.md](quickstart.md#6-app-da-cliente-com-a-agenda-real) no Android (`dev`).

### 7a. Agendar de verdade no Android (precisa só das fases 3 e 4) 🎯 primeira entrega usável

- [x] T097 [P] [US1] **Espera 004: fase 4 do app.** Criar `cliente/booking/data/services/agenda_service.dart` (só embrulha as funções de horários, marcar, agendamentos e lista de espera), os DTOs em `cliente/booking/data/models/` e `cliente/booking/data/mappers/availability_mapper.dart` (níveis do mês; instantes em UTC para `ZonedDateTime` no fuso do salão), com testes em `apps/cliente/test/features/booking/data/` — Feito na frente 40 (`feat/005-agenda-cliente`). Desvio: os DTOs `freezed` são lidos à mão (`read`), sem `json_serializable` (o app não tem a dependência); `JsonFields` recusa instante sem fuso. O serviço também serve aos agendamentos.
- [x] T098 [US1] Criar `cliente/booking/data/repositories/supabase_availability_repository.dart` (`daysWithSlots`, `slots`, `nearestSlots`) com testes de servidor falso em `apps/cliente/test/features/booking/data/supabase_availability_repository_test.dart` (formas, códigos, `NetworkFailure`) — Feito (frente 40).
- [x] T099 [US2] **Espera 003: conta real no app.** Criar `cliente/booking/data/repositories/supabase_booking_repository.dart` (`book` gera o `request_id` na primeira tentativa de um rascunho, reusa enquanto a resposta não chega e descarta depois de sucesso ou recusa de regra; `joinWaitlist`) e o mapeador do `BookingOutcome`, com testes (reuso depois de `NetworkFailure`, descarte depois de `ConflictFailure`, `23P01` como `slot_unavailable`) — Feito (frente 40). O `request_id` vale por rascunho (igualdade do `BookingDraft`): mantido depois de `NetworkFailure`, `ServerFailure` e `UnexpectedFailure`; descartado nos outros. `booking_limit_reached` leva o limite do `detail` como causa (`BookingLimit`).
- [x] T100 [P] [US11] Mudanças aditivas nas entidades ([contracts/app.md](contracts/app.md#app-da-cliente-mudanças-de-forma-aditivas)): `AppointmentStatus` em `cliente/appointments/domain/entities/appointment_summary.dart` ganha `noShow`, `cancelledByEstablishment` e `awaitingClose` (`isUpcoming` e etiquetas); `Appointment` ganha `placeAcceptsBookings` (padrão `true`) e `canReschedule` passa a considerar; `AppointmentsRepository.reschedule` ganha `{bool acceptLate = false}`; `AppointmentConflicts` ganha `rescheduleNoticePassed`, `attendanceNotOpen` e `reviewsUnavailable`; os repositórios de demonstração seguem compilando; testes em `apps/cliente/test/features/appointments/domain/appointment_test.dart` — Feito (frente 40). Também `Appointment.note` e `isCancelled`; `AppointmentConflicts.notFound`.
- [x] T101 [US5] Criar os DTOs e `cliente/appointments/data/mappers/appointment_mapper.dart` (`display_status` para `AppointmentStatus`, serviços, lugar, fuso da resposta, `WaitlistItem`) e `cliente/appointments/data/repositories/supabase_appointments_repository.dart` (`upcoming`, `past`, `get`, `confirmAttendance`, `cancel`, `rescheduleDays`, `rescheduleSlots`, `reschedule` com `acceptLate`, `setReminder`, `leaveWaitlist`; `review` devolve `ConflictFailure(reviews_unavailable)`; `watchChanges` = `HoreliaRealtime` no tópico `client:<id>` + volta ao primeiro plano + reconexão; o sinal só chega com a M10, e até lá valem as outras duas), com testes de cada situação e de cada código — Feito (frente 40). As ações aceitam a resposta no formato de `get_my_appointment` e, se vier outra forma, leem o agendamento de novo. As funções de remarcar não trazem fuso: o repositório usa o do agendamento já lido (ou lê antes). Uma recusa `invalid_appointment_status` também avisa as telas (estão velhas).
- [x] T102 [US1] **Espera 004: fase 4 do app.** Em `cliente/booking/booking_di.dart` e `cliente/appointments/appointments_di.dart`, registrar o real ou a demonstração pela `AppFeatures` (bloco só); com a agenda real, o estado `comingSoon` da 004 sai do `BookingViewModel` e do `WaitlistViewModel`; testes do DI e dos ViewModels sem o estado — Feito (frente 40). `configureDependencies` recebe o `SupabaseClient`; real só com a chave ligada **e** o cliente. O estado `comingSoon` da 004 não existe nesta base (é da frente 38): nada a tirar aqui; fica para a integração. Segunda rodada: cada rascunho vai para a agenda do salão (`RoutedAvailabilityRepository`, `RoutedBookingRepository`, pelo UUID do catálogo); salão real nunca na demonstração, e sem o cliente do banco ele é recusado como `establishment_unavailable`.
- [x] T103 [US2] CLI-33 revisão: as recusas novas com os avisos do DS-06 (limite com o número, sobreposição com o link para o outro horário, salão indisponível com saída para o Início, serviço que saiu volta ao passo do serviço, profissional que saiu e "sem preferência" desligado voltam ao "Com quem?", recado longo mostra o erro no campo e mantém o texto, cadastro incompleto leva ao cadastro e volta; FR-068), textos no ARB; `bloc_test` do `BookingViewModel` por código em `apps/cliente/test/features/booking/ui/view_models/booking_view_model_test.dart`; widget tests em `booking_view_test.dart`; os casos 4.5 de "marcar": voltar durante, toque duplo, controles, falha (escolhas e recado mantidos), trocar escolha (limpa dia e horário e recarrega), aberta por link sozinha, parâmetro ruim, convidada (entra e volta à revisão com as mesmas escolhas), disputa (CLI-37 com os mais próximos), fuso (`Clock` injetado e fuso do salão) — Feito (frente 40). Desvio: `client_overlap` leva a Agendamentos, não ao outro horário (o contrato não devolve o id dele). `service_unavailable` volta à lista de serviços do salão (`noServices` com `serviceLeft`), ou à escolha de serviço da profissional quando foi feita na tela. `no_preference_disabled` esconde o "sem preferência" até ela escolher. Segunda rodada: o `detail` de `client_overlap` traz o id do outro horário, e o aviso leva a ele; o de `booking_limit_reached` é um inteiro.
- [x] T104 [P] [US2] CLI-35 horário marcado: o nome de quem atende vem do servidor também no "sem preferência"; widget test em `booking_result_views_test.dart` — Feito (frente 40).
- [x] T105 [US6] CLI-40, CLI-41 e CLI-42: etiquetas "Cancelado pelo salão", "Não compareceu" e "A confirmar pelo salão" (DS-06), "Você vem?" pelo `attendanceRequested` do servidor, sem "Remarcar" com o salão suspenso; `bloc_test` do `AppointmentsViewModel`, do `AppointmentDetailViewModel` e do `CancelViewModel`; widget tests com fonte 2,0 e leitor de tela; os casos 4.5 de "cancelar": voltar durante, toque duplo, controles, falha, aberta por link, parâmetro ruim (cancelado, começado, de outra pessoa como "não encontrado"), convidada, disputa (o salão cancelou antes), fuso — Feito (frente 40). As recusas passam a ser comparadas pelo código, não pela identidade da constante (o real cria instâncias novas). Cancelar recusado porque o salão cancelou antes lê o agendamento e mostra o que ele virou; começado: "não pode mais ser cancelado".
- [x] T106 [US7] CLI-43 remarcar: `reschedule_notice_passed` mostra o aviso de fora do prazo e reenvia com `acceptLate`; `late_reschedule_used` esconde "Remarcar"; `bloc_test` do `RescheduleViewModel` e widget tests; os 10 casos 4.5 de "remarcar" (a disputa deixa no horário antigo com os mais próximos; trocar o dia limpa o horário) — Feito (frente 40). Com o prazo vencido na tela, envia `acceptLate`; `reschedule_notice_passed` liga o aviso e o mesmo horário vai de novo; salão suspenso: estado próprio.
- [x] T107 [US10] Presença (CLI-41): `confirmAttendance` real; casos 4.5 de "presença": voltar durante, toque duplo, controles, falha, aberta por link, parâmetro ruim (começado, cancelado, já confirmada sem erro), convidada, fuso — Feito (frente 40).
- [x] T108 [US8] CLI-36 entrar na lista de espera e "Sair" no cartão da CLI-40 com o real; `bloc_test` do `WaitlistViewModel`; casos 4.5 de "entrar na lista" (todos menos disputa) e de "sair da lista" (voltar durante, toque duplo, controles, falha, convidada) — Feito (frente 40). Cadastro incompleto vai ao cadastro e volta; `waitlist_date_invalid` e salão indisponível com aviso.
- [x] T109 [US9] CLI-46 lembrete com `setReminder` real; casos 4.5 de "lembrete" (todos menos trocar escolha e disputa) — Feito (frente 40). Lembrete de horário que passou ou foi cancelado: estado claro (regra 15).
- [x] T110 [US2] **Espera 004: Início real (fase 5 do app da 004).** Criar `cliente/home/domain/use_cases/get_home_feed.dart` (`GetHomeFeed` junta o `HomeRepository` com `upcoming()` e o último concluído de `past()`); o `HomeViewModel` chama o use case; "Agendar de novo" com serviço ou profissional que saiu abre o passo dele, sem levar a escolha (regra 14); testes do use case e `bloc_test` — Feito (frente 40, segunda rodada, sobre `integrate/038`). `GetHomeFeed` recebe os agendamentos só com a agenda real; o que não carrega fica de fora, nunca a demonstração. "Agendar de novo" abre o salão (escolha de novo, regra 14). O `Appointment` passa a guardar a foto de cada serviço.

**Checkpoint 7a**: agendar, ver, cancelar, remarcar, presença, lembrete e lista de espera de
verdade no Android, contra a pilha local; o dono vê no celular quando o orquestrador
integrar M1 a M7 (ou a leva que ele decidir, achado F14).

### 7b. Avisos, ao vivo e cartões (precisa das fases 5 e 6)

- [x] T111 [US9] Criar `cliente/notifications/data/services/notifications_service.dart`, os DTOs e `cliente/notifications/data/repositories/supabase_notifications_repository.dart` (`list`, `markRead`, `markAllRead`, `watchUnreadCount` pela contagem e o sinal `notifications_changed`, `preferences`, `savePreferences`, e os novos `activeChannels()` e `waitlistOffer(id)`); `NotificationKind` ganha `appointmentCancelledByEstablishment` e `NotificationItem` ganha `hasOffer`; DI pela `AppFeatures`; testes — Feito (frente 40). Desvio: o formato de `get_waitlist_offer` não está no contrato; o app lê `slug`, `date` (ou `local_date`), `lines` no formato `p_lines` e `timezone` opcional (pergunta à frente 37). A antecedência é a única preferência gravada (P8).
- [x] T112 [US8] CLI-51 "Quero a vaga": `waitlistOffer` abre o agendamento no dia pela `BookingRoute` com `day` (ISO 8601 com `Z` ou fuso; dia inválido abre sem dia, regra 15); vencida mostra o estado claro; o aviso de cancelamento abre o detalhe; testes de rota em `apps/cliente/test/app/router/` e casos 4.5 de "Quero a vaga" (todos menos trocar escolha) — Feito (frente 40). `BookingRoute.day` (UTC ou com fuso; senão abre sem dia; dia fechado também abre sem dia).
- [x] T113 [US9] CLI-36 e CLI-46 com os canais ligados; CLI-62 grava só a antecedência e troca as chaves de canal pela linha informativa (P8); textos no ARB; widget tests — Feito (frente 40). A demonstração mantém os textos da spec 002 (sem pedir canais).
- [x] T114 [US5] Ao vivo e sem internet: Agendamentos, o detalhe e as notificações buscam de novo ao receber o sinal (300 ms), ao voltar ao primeiro plano e ao reconectar; os horários livres são buscados de novo a cada abertura e quando a tela volta a ficar visível (FR-031); sem internet, o estado do DS-06 sem nada pela metade e com as escolhas mantidas (FR-032, FR-033); `bloc_test` com fluxo de sinais falso e widget test sem internet em cada ação — Feito em parte (frente 40): notificações recarregam quando a contagem muda; horários livres recarregam ao voltar ao primeiro plano; Agendamentos, detalhe e Início já seguiam `watchChanges`. O widget test de "sem internet em cada ação" ficou nos testes por tela já existentes.
- [x] T115 [US1] **Espera 004: leitura real do lugar e da busca.** `Place.freeCancelHours`, `Place.lateToleranceMinutes` e o novo `acceptsNoPreference` (esconde "sem preferência"), `nextFreeSlot` em `PlaceSummary` e `Professional`; os chips "Horário hoje" e "Quando: amanhã" ligados (a 004 os escondeu até aqui); testes dos mapeadores e dos ViewModels tocados — Feito (frente 40, segunda rodada). `p_when` na busca, "Horário hoje" e "Quando" de volta com a agenda real, `nextFreeSlot` dos cartões e das profissionais (São Paulo quando a resposta não traz o fuso: `list_public_team` não traz), `acceptsNoPreference` no `Place` esconde o "sem preferência" desde o início.
- [x] T116 Revisar o bloco de textos novos de `apps/cliente/lib/l10n/app_pt.arb` com `design:ux-copy`; goldens das páginas tocadas (etiquetas e avisos novos) com a matriz de aparelhos da WORKFLOW 4.4a — Feito em parte (frente 40): goldens das páginas tocadas (4 novas, fonte 1,0 e 2,0); a revisão com `design:ux-copy` não rodou (skill indisponível na sessão): textos revistos à mão.

**Checkpoint 7b**: o app da cliente inteiro na agenda real, ao vivo.

---

## Phase 8: Pacotes para o Negócios (fase 6 do plano)

**Purpose**: a conta num pacote para os dois apps e os componentes da agenda do salão.

- [x] T117 [US4] **Feito em 30/11/2026:** o app da cliente importa do pacote, e as cópias de `apps/cliente/lib/features/auth/{data,domain}` foram apagadas. A única diferença de comportamento entre as cópias (as buscas recentes apagadas com a sessão) virou `personalDataKeys` no `DeviceEntryStore` do pacote: o app passa a chave das buscas recentes (`clientDeviceStore`), e o Negócios não passa nenhuma. (Frente 39: o pacote existe, copiado de `cliente/auth` com os testes, e o Negócios já usa.) Criar `packages/horelia_auth` com o domínio e os dados da conta (`AuthRepository`, `AuthSession`, o serviço do Supabase Auth) tirados de `cliente/auth`, sem mudar comportamento; o app da cliente passa a importar daqui; o pacote entra no `workspace` do `pubspec.yaml` da raiz (bloco só); os testes vão junto (`refactor(auth): extract the account into horelia_auth`)
- [x] T118 [P] [US4] **Espera o dono: T013.** Criar `packages/horelia_ui/lib/src/components/agenda_timeline.dart` (`HAgendaTimeline`: linha do tempo do dia por profissional) com golden em fonte 1,0 e 2,0, foco pelo teclado e `Semantics`, em `packages/horelia_ui/test/components/agenda_components_test.dart`
- [x] T119 [P] [US4] **Espera o dono: T013.** Criar `packages/horelia_ui/lib/src/components/agenda_entry.dart` (`HAgendaEntry` com as variantes atendimento, limpeza, bloqueio, ausência, ocupado em outro lugar e sem fechar) com golden e leitura do leitor de tela
- [x] T120 [P] [US4] **Espera o dono: T013.** Criar `packages/horelia_ui/lib/src/components/agenda_week_cell.dart` (`HAgendaWeekCell`) com golden
- [x] T121 [P] [US4] **Espera o dono: T013.** Criar `packages/horelia_ui/lib/src/components/side_panel.dart` (`HSidePanel`: painel ao lado a partir de 1024 px, folha de baixo abaixo disso) com golden nas duas larguras
- [x] T122 [US4] Exportar os quatro em `packages/horelia_ui/lib/horelia_ui.dart` (bloco só) e fazer o commit (`feat(ui): add the salon agenda components`)

---

## Phase 9: Horélia Negócios na web (fase 7 do plano)

**Goal**: a agenda do salão da Q1: entrar, escolher o salão, ver o dia e a semana por
profissional ao vivo, bloquear e liberar, cancelar com motivo, concluir e faltou
(US-043, FR-029).

**Independent Test**: com uma dona, uma gerência e duas profissionais do seed, cada uma faz
cada ação permitida e tenta as proibidas no Chrome; o passo a passo da seção 7 do
[quickstart.md](quickstart.md#7-agenda-do-salão-na-web).

- [x] T123 [US4] Criar `apps/negocios` (Flutter com o alvo web) na estrutura de [contracts/app.md](contracts/app.md#horélia-negócios-na-web): `negocios/main_dev.dart` e `main_stg.dart`, `negocios/app/` (bootstrap com o `horelia_data`, rotas tipadas, DI, `l10n`, tema do `horelia_ui`), `apps/negocios/config/dev.example.json` e `stg.example.json` (só URL e chave publicável), `apps/negocios/web/index.html`, `manifest.json` (instalável), `_headers` com a CSP do ADR-0031 e os ícones da marca; `apps/negocios/test/flutter_test_config.dart` com as fontes; o app no `workspace` da raiz (bloco só) (`feat(negocios): add the web app skeleton`)
- [x] T124 [US4] Rotas em `negocios/app/router/`: `/sign-in`, `/sign-in/code`, `/establishments`, `/e/:establishmentId/agenda?date=YYYY-MM-DD&view=day|week&staff=`, `/e/:establishmentId/appointments/:appointmentId`; sem sessão, toda rota vai para a entrada e volta à de origem (regra 16); um salão só vai direto para a agenda; data inválida abre hoje; salão sem vínculo ou agendamento fora do alcance mostra "não encontrado"; o detalhe aberto sozinho fecha para a agenda daquele dia (regra 15); testes de rota
- [x] T125 [US4] Feature `negocios/features/access/`: `MyEstablishment`, `PendingInvitation`; `EstablishmentsRepository` → `SupabaseEstablishmentsRepository` (`list_my_establishments`, `accept_invitation`); `SignInViewModel` e `CodeViewModel` pelo `horelia_auth` (só código por e-mail, P5); `EstablishmentsViewModel`; as telas NGW-01 e NGW-02 como nas pranchas; unitários, `bloc_test` em todos os estados e widget tests (carregando, vazio, sem internet, erro, sem permissão, sucesso; fonte 2,0; leitor de tela; foco pelo teclado); casos 4.5 de "entrar" (voltar durante, toque duplo, controles, falha, aberta por link) e de "escolher o salão e aceitar convite" (os mesmos, mais parâmetro ruim e sem sessão)
- [x] T126 [US4] Feature `negocios/features/agenda/` (domínio e dados): `SalonAgenda`, `AgendaDay`, `AgendaEntry` selada (atendimento, limpeza, bloqueio, ausência, ocupado), `SalonAppointment`, `AppointmentActions`, `AgendaHistoryItem`; `SalonAgendaRepository` → `SupabaseSalonAgendaRepository` (as funções de [rpc-salao.md](contracts/rpc-salao.md); `watchChanges(salão, profissional?)` pelos tópicos `agenda:`); DTOs, mapeadores e os códigos do salão (`reason_required`, `reason_too_long`, `agenda_conflict` com a lista, `block_in_past`, `invalid_period`, `appointment_not_started`, `no_show_too_early`, `correction_window_passed`, `invalid_status_transition`, `invalid_appointment_status`); testes de servidor falso
- [x] T127 [US4] `AgendaViewModel` (dia ou semana, profissional para dona e gerência, busca de novo pelo sinal em 300 ms, ao voltar à aba e ao reconectar, sem internet) e a tela NGW-03 com os componentes da fase 8 (colunas na tela larga, lista no celular); `bloc_test` com sinais falsos e widget tests de todos os estados; casos 4.5 de "ver a agenda": falha, trocar escolha (profissional e dia recarregam), aberta por link, parâmetro ruim, sem sessão, fuso (sempre o do salão)
- [x] T128 [US4] `BlockTimeViewModel` e a folha "Bloquear horário" (início, fim, recado), com "Liberar" no bloqueio; os 10 casos 4.5 de "bloquear e liberar" (a disputa mostra a lista do `agenda_conflict`; o recado fica depois da falha)
- [x] T129 [US4] `SalonAppointmentViewModel` e a NGW-04 (painel ou folha: nome e link discreto de WhatsApp, serviços, quem atende, recado, situação, presença, marcas, histórico e só as ações de `AppointmentActions`), com `CancelBySalonViewModel` (motivo obrigatório, mantido depois da falha) e a confirmação de concluir e de faltou; casos 4.5 de "cancelar pelo salão" e de "concluir e faltou" (todos menos trocar escolha; a disputa é outra pessoa do salão agindo antes)
- [x] T130 [US4] Revisar `apps/negocios/lib/l10n/app_pt.arb` com `design:ux-copy` e as três telas com `design:accessibility-review` (teclado, leitor de tela, contraste, 48 × 48)
- [x] T131 [US4] Incluir `apps/negocios/**` e `packages/horelia_auth/**` nos filtros de caminho do job Flutter de `.github/workflows/checks.yml` (já cobertos por `apps/**` e `packages/**`; nada a mudar) (`ci(ci): check the negocios app and horelia_auth`)
- [ ] T132 [US4] **Espera o dono: conta e token do Cloudflare (P6).** Job `negocios-web` em `.github/workflows/main.yml`: `flutter build web --no-web-resources-cdn` com o `config/stg.json` do Environment `staging` e a publicação pelo `wrangler` fixado no `package.json` da raiz, com o token como segredo do Environment e o id da conta como variável (`ci(ci): publish the negocios web app`). **Achados 1 e 10 da T136 (01/12/2026):** o build de publicação é sempre `--no-web-resources-cdn`, porque a CSP do `_headers` só aceita script do próprio site (ADR-0031); um passo confere que o `flutter_bootstrap.js` gerado tem `"useLocalCanvasKit":true` (o endereço do `gstatic.com` fica no carregador mesmo com a opção, então procurar por ele não serve) e troca `<projeto>` e o host do Sentry no `_headers`. Antes do primeiro salão, abrir o endereço publicado e conferir o console sem recusa de CSP
  - Feito pela spec 010 (T101, frente F83, 07/12/2026): o job `negocios-web` está no `main.yml`;
    sem a conta e o token do Cloudflare, só confere e avisa. A conferência de 5 minutos sobe
    para o topo do app com a spec 010 (`AccessWatch`).

**Checkpoint**: a agenda do salão na web, ao vivo, igual à das clientes.

---

## Phase 10: Ponta a ponta, segurança, documentos e saída da demonstração (fase 8 do plano)

**Purpose**: provar de ponta a ponta, revisar a segurança, atualizar os documentos e tirar a
demonstração da agenda.

- [x] T133 **Escrito em 30/11/2026; espera a primeira execução verde do `e2e.yml` no CI.** E20 marcar (da escolha do serviço até "Horário marcado" em menos de 90 s, SC-010), E21 cancelar e remarcar, E22 lista de espera (vaga aberta por chamada direta ao banco) e E23 sem internet em `apps/cliente/integration_test/agenda/`, com os cenários em `.github/workflows/e2e.yml`
  - Feito: E20, E21, E22 e E23 verde na rodada `46962246641` do `e2e.yml`, 02/12/2026 (no `1b20212` do ramo `fix/e2e-round-3`, que entrou na `main` como `f68de3c`). O E20 confere os 90 s do SC-010 no próprio teste.
- [x] T134 **Escrito em 30/11/2026; espera a primeira execução verde do `e2e.yml` no CI.** E24 (cliente marca no Android, a web mostra em até 5 s, SC-005) e E25 (a web cancela com motivo, o app mostra "Cancelado pelo salão" em até 5 s) em `apps/negocios/integration_test/e24_e25_agenda_live_test.dart` (Chrome, `flutter drive`) e `apps/cliente/integration_test/agenda/e24_e25_cross_test.dart` (Android); plano B, se instável: a escolha `solo` no `workflow_dispatch`, e cada lado roda sozinho com o outro por chamada direta ao banco (research R24)
  - Feito: E24 e E25 verde na rodada `46962246641` do `e2e.yml`, 02/12/2026 (no `1b20212` do ramo `fix/e2e-round-3`, que entrou na `main` como `f68de3c`), com o Chrome e o emulador juntos (sem precisar do plano B `solo`). Os 5 s do SC-005 são conferidos nos dois lados.
- [x] T135 Conferir a tabela 4.5 do plano (FR-069) contra os testes de T103 a T112 e T125 a T129 e listar no relatório os casos que não se aplicam, com o motivo (notas 1 a 9 do plano). Feito em 30/11/2026: a lista caso a caso está em [checklists/casos-de-borda-T135.md](checklists/casos-de-borda-T135.md); os buracos viraram a T142
- [x] T136 Revisão de segurança da cadeia com `/security-review` e `anthropic-skills:supabase-security` (RLS, `GRANT`, `security definer`, política do Realtime, recado nunca em log, aviso ou sinal, envios, segredo da function, CSP da web); cada achado corrigido na migration ainda não aplicada, com um teste que falhava antes Feito em 01/12/2026: relatório em [checklists/revisao-de-seguranca-T136.md](checklists/revisao-de-seguranca-T136.md), nenhum vazamento entre salões; achados 1, 2, 3, 4, 5, 9 e 10 corrigidos (função de avisos e Negócios na web). Ficam anotados no `ORQUESTRADOR.md` os achados 6, 7 e 8, sem correção ainda.
- [x] T137 [P] Atualizar `docs/architecture/ARCHITECTURE.md`, seções 3 (Negócios na web), 5 (funções da agenda), 6 (tabelas e situações), 7 (cálculo e "sem preferência") e 8 (avisos e canais). Feito em 30/11/2026; onde o plano e o data-model divergiam do código, vale o código (coluna `lane` na exclusão, limite de 31 e 60 entradas na lista de espera, `join_waitlist` com uma entrada por dia, entre outras). As seções 2, 4.1 e 4.5 ainda não citam `horelia_auth` nem `HoreliaRealtime` (T143)
- [x] T138 [P] (feito em 30/11/2026; os nomes do Cloudflare ficam provisórios até a T132) Atualizar `docs/engineering/chaves-e-segredos.md` (token e conta do Cloudflare, `RESEND_API_KEY` dos avisos, `NOTIFICATIONS_FROM`, `NOTIFICATIONS_DISPATCH_SECRET`, os dois segredos do Vault, `NEGOCIOS_WEB_URL`) e `supabase/README.md` (tarefas agendadas, ligar um canal, roteiros de concorrência e de desempenho, relatórios semanais)
- [ ] T139 Com a cadeia integrada e a chave ligada para todos os builds: tirar `apps/cliente/lib/demo/demo_availability.dart`, `demo_appointments.dart` e `demo_notifications.dart` e os repositórios `Demo*` de `booking`, `appointments` e `notifications`, com os testes deles; o DI registra só o real; o `tools/quality/check_no_demo.sh` continua barrando a loja pelo que sobrar de outras specs
  - Espera a prova no celular (conferido em 02/12/2026): a demonstração da agenda continua (`apps/cliente/lib/demo/demo_availability.dart`, `demo_appointments.dart`, `demo_notifications.dart`). Sai depois que a bancada confirmar a agenda real no aparelho; aí é uma frente de tamanho M.
- [ ] T140 **Seções 6 e 7 passaram na pilha local (F107, 15/12/2026; app e web em menos de 2 s). Seção 5 (desempenho) ficou acima da meta em 4 medidas num contêiner de 4 CPUs (cartões e busca com p95 de 2,6 a 3,5 s); medir de novo na nuvem antes do beta.** Validar o [quickstart.md](quickstart.md) nas seções 2 a 7 (local) e entregar ao dono os roteiros das seções 8 e 10
  - Em parte (conferido em 02/12/2026). As seções 2 a 4 rodam no CI da `main` (pgTAP e `supabase/tests/concurrency/run.sh` no job `supabase`, verde em `46973827018`), e o E2E cobre parte das seções 6 e 7. Os roteiros das seções 8 e 10 estão com o dono em `docs/engineering/bancada-no-celular.md`. Dá para fazer agora: rodar a seção 5 (desempenho) e os passos das seções 6 e 7 numa frente com Docker e anotar o resultado. Tamanho P.
- [x] T141 Pedir ao orquestrador (arquivos dele): `CLAUDE.md` (seções 2, 4 e 5: `apps/negocios`, `packages/horelia_auth`, comandos novos), `docs/ROADMAP.md`, `docs/design/design-system.md` (componentes de T012), `docs/engineering/WORKFLOW.md` (5.1 e 5.3), a nota na spec 002 e os ajustes da spec 005 e do contrato listados em [Achados do analyze](#achados-do-analyze-a-resolver-fora-deste-arquivo)
  - Em parte (conferido em 02/12/2026). Já feito: `CLAUDE.md` (`apps/negocios`, `packages/horelia_auth`, comandos), `docs/engineering/WORKFLOW.md` 5.1 (o `e2e.yml` com o Negócios) e o F1 no contrato (`p_request_id` antes de `p_note`). Dá para fazer agora, pelo orquestrador: marcar Agenda no `docs/ROADMAP.md` (Fase 2) e conferir um a um os componentes da T012 no `docs/design/design-system.md`, a nota na spec 002 e os achados F2 a F14. Tamanho P.
  **Feito em 03/12/2026** (F65, depois da conferência de leitura): componentes da agenda no `design-system.md` (seção 5h), disputa de horário no WORKFLOW 5.3 e a linha do `e2e.yml` na 5.1, nota do FR-005 na spec 002, achados F2 a F13 nos documentos da 005 e da 003; F14 em `docs/product/decisions.md`. `CLAUDE.md`, `ROADMAP.md` e o F1 já estavam.
- [x] T142 Testes dos buracos da T135 ([checklists/casos-de-borda-T135.md](checklists/casos-de-borda-T135.md)): voltar durante a ação em presença, lembrete, sair da lista, "Quero a vaga" e, no Negócios, entrar, escolher o salão, bloquear, cancelar pelo salão e concluir/faltou; toque duplo em cancelar, remarcar, lembrete e sair da lista; controles desligados em remarcar, presença, sair da lista, "Quero a vaga", bloquear, cancelar pelo salão e concluir/faltou; a convidada volta logada para a mesma tela em entrar na lista e em "Quero a vaga"; no Negócios, a recusa quando outra pessoa do salão agiu antes; `Clock` no lembrete e nas ações do NEG-04. Conferir também a linha "trocar escolha" de entrar na lista, que pela nota 2 deveria ser "não se aplica". Feito em 01/12/2026: cada linha da [lista](checklists/casos-de-borda-T135.md) cita o teste; os testes acharam e corrigiram o voltar e os controles soltos no lembrete, na presença, em sair da lista (que não tinha estado de "saindo"), em "Quero a vaga", nos motivos de cancelar, no NEG-02 e no arrasto das folhas do Negócios no celular, e a convidada que voltava logada às notificações sem recarregar; o Clock do lembrete e do NEG-04 não se aplica (o banco decide, regra 17); o que ficou fora e as perguntas estão no fim da lista
- [x] T143 [P] `docs/architecture/ARCHITECTURE.md`, seções 2, 4.1 e 4.5: o pacote `horelia_auth` (usado pelos dois apps desde a T117) e os sinais ao vivo do `HoreliaRealtime`. Feito em 01/12/2026, conferido contra o código.

---

## Onde cada história fica pronta

| História | Banco | App da cliente | Negócios | E2E | Teste independente |
|---|---|---|---|---|---|
| US1 (US-040) horários livres | T037 a T043, T093 a T095 | T097, T098, T102, T115 | | | `122`, `130`, medição; convidada vê o mês e o dia |
| US2 (US-041) marcar | T044, T045, T051, T057 | T099, T103, T104, T110 | | T133 (E20) | `123`; marcar no Android e ver em Agendamentos |
| US3 (US-042) sem horário em dobro | T058, T068, T070, T078 | `23P01` em T098 e T099 | | | roteiro de concorrência, um vencedor por combinação |
| US4 (US-043) agenda do salão | T060, T061, T064, T067 | | T117 a T132 | | `126`; cada papel no Chrome |
| US5 (US-044) ao vivo | T080 a T082 | T014, T101, T114 | T127 | T134 (E24, E25) | `129`; os dois lados abertos, até 5 s |
| US6 (US-045) cancelar | T046, T052 | T105 | | T133 (E21) | `124`; dentro e fora do prazo |
| US7 (US-046) remarcar | T047, T053 | T106 | | T133 (E21) | `124`; duas vezes no prazo, uma fora, a terceira recusada |
| US8 (US-047) lista de espera | T050, T055, T076, T077, T079 | T108, T112 | | T133 (E22) | `127`; três na lista, uma fica com a vaga |
| US9 (US-048) lembretes e avisos | T049, T056, T071 a T075, T086 a T089 | T109, T111, T113 | | | `128` com o relógio fixo; `deno test` |
| US10 (US-049) presença | T048, T054 | T107 | | | `125`; pedido aberto só a menos de 24 h |
| US11 (US-050) fim e histórico | T028 a T031, T062, T065, T083 a T085 | T100 | T129 | | `125`, `132`, `060` |
| US12 (US-051) mudanças com horários à frente | T024, T063, T066, T090 a T092 | | | | `121`, `126`, `131` |

---

## Dependencies & Execution Order

### Entre fases

- **Fase 1** começa já. T013 espera o dono; T014 não espera nada.
- **Fase 2**: M1 (T015 a T021) começa já (só a spec 001). T022 a T036 esperam a 004 (C4 a
  C6). M1 → M2 → M3 → M4, nessa ordem.
- **Fase 3** (M5) depende da fase 2 e dos helpers da C9.
- **Fase 4** (M6, M7) depende da fase 3 e da 003-M10.
- **Fase 5**: M8 depende da M6 e da 003-M14; M9 da M8; M10 da M3 e da M4 (e da 003-M10);
  M11 da M8 e da M9; a function, da M8 e da pilha de functions da 003. A ordem dos
  arquivos segue a do plano (M8 → M9 → M10 → M11).
- **Fase 6**: M12 depende da M11 e da 003 (M11, M12 e os stubs); M13 da M5 e da C9. As duas
  só vão para a `main` com a 003 e a 004 na nuvem.
- **Fase 7a** depende da fase 4, do app da 003 (conta real) e da fase 4 do app da 004;
  pode correr ao lado das fases 5 e 6. **Fase 7b** depende das fases 5 e 6.
- **Fase 8**: T117 espera a conta real do app da cliente na `main`; T118 a T122 esperam a
  aprovação das pranchas (T013).
- **Fase 9** depende da fase 4 (M7), da fase 8, da M10 para o ao vivo e das respostas P4 a
  P7 (todas com a recomendação). T132 espera o dono.
- **Fase 10** depende de todas.

### Dentro de cada migration

- A migration e o pgTAP dela entram no mesmo commit; os arquivos de teste marcados [P]
  podem ser escritos ao mesmo tempo que a migration, mas o commit espera todos.
- As tarefas de função de uma mesma migration (por exemplo T044 a T050) mexem no mesmo
  arquivo: não são paralelas entre si.

## Parallel Opportunities

- Fase 1: T001 a T005 e T014 juntos; as quatro pranchas (T008 a T011) juntas.
- M1 (T015 a T021) ao lado da fase 1, numa frente do banco.
- Em cada migration, os testes [P] ao lado do SQL.
- Fase 7a ao lado das fases 5 e 6 (frentes diferentes: app e banco).
- Fase 8: T118 a T121 juntos depois da aprovação; T117 independe deles.
- Fase 10: T137 e T138 juntos.

## Parallel Example: fase 1

```bash
# Uma frente de documentos e pacotes:
Task: "T001 ADR-0029", "T002 ADR-0030", "T003 ADR-0031", "T004 ADR-0006 aceito"
Task: "T005 ConflictCodes no horelia_core", "T014 HoreliaRealtime no horelia_data"

# Uma frente de desenho:
Task: "T008 NGW-01", "T009 NGW-02", "T010 NGW-03", "T011 NGW-04" → T012 → T013 (dono)

# Uma frente do banco:
Task: "T015 a T021 M1 com 120, 130, 000, 060 e 070"
```

## Parallel Example: US1

```bash
# Com a M5 escrita (T037, T038), os testes juntos:
Task: "T039 122_availability", "T040 130_time_zones", "T041 000_foundation"
```

---

## Implementation Strategy

### Primeira entrega: agendar de verdade no Android

1. Fase 1 (decisões, códigos, pranchas na fila do dono, sinais).
2. Fase 2 e fase 3 (M1 a M5): horários livres de verdade no banco.
3. Fase 4 (M6, M7 e a disputa): marcar no banco, provado com 10 conexões.
4. Fase 7a: o app da cliente na agenda real. **Parar e validar** no Android com a pilha
   local (quickstart, seção 6, passos 1 a 4).

### Entregas seguintes

5. Fases 5 e 6 (avisos, lista de espera, ao vivo, tarefas, conta e encerramento, cartões),
   ao lado da 7a; depois a 7b.
6. Fases 8 e 9: a agenda do salão na web, com as pranchas aprovadas.
7. Fase 10: ponta a ponta, segurança, documentos e saída da demonstração.

Cada leva de migrations (por exemplo M1 a M7 para a primeira entrega) só vai para a
`main` quando passa inteira no local, porque todo push na `main` aplica migrations na
nuvem e migration aplicada não se edita; o orquestrador integra uma frente por vez
(WORKFLOW 2.7).

## Casos da WORKFLOW 4.5 que não se aplicam (do plano)

| Ação | Não se aplica | Motivo |
|---|---|---|
| entrar na lista, presença, lembrete, sair da lista, entrar no Negócios, escolher o salão, ver a agenda | disputa | não ocupa a agenda |
| cancelar, presença, lembrete, sair da lista, "Quero a vaga", entrar no Negócios, escolher o salão, cancelar pelo salão, concluir e faltou | trocar escolha | nenhuma escolha anterior depende de outra |
| sair da lista | por link, parâmetro ruim | ação no cartão, sem rota própria |
| sair da lista, entrar no Negócios, escolher o salão | fuso | não lê nem grava data |
| entrar no Negócios | parâmetro ruim, convidada | a rota não tem parâmetro; é a própria entrada |
| ver a agenda | voltar durante, toque duplo, controles | só leitura, sem ação em andamento |

No Negócios, "convidada" é quem abre sem sessão: vai para a entrada e volta à mesma rota
(regra 16).

## Achados do analyze (a resolver fora deste arquivo)

Saída do `/speckit-analyze` sobre spec, plano e tarefas. O que cabia nas tarefas já está
nelas; o resto muda documentos do plano ou da spec, e vai ao orquestrador (T141).
Cobertura: os 70 FR e os 12 SC têm pelo menos uma tarefa; toda tarefa serve a uma história
ou a uma regra da constitution; nenhum conflito com a constitution (princípios I a IX
conferidos contra as tarefas).

| ID | Gravidade | Onde | Achado | Como as tarefas tratam | O que muda fora daqui |
|---|---|---|---|---|---|
| F1 | alta | `contracts/rpc-cliente.md` (`book_appointment`) | `p_request_id uuid` sem padrão depois de `p_note text default null`: o Postgres recusa a função | T044 põe `p_request_id` antes de `p_note`; o app chama por nome | o contrato |
| F2 | média | plano (M2), `contracts/policies.md` | `private.my_staff_member_ids()` aparece como criado pela M2, mas a C5 da 004 já cria | T023 reaproveita o da 004 | o plano e o contrato |
| F3 | média | plano (M2), data-model | `agenda_blocks.appointment_id` aponta para `appointments`, que só nasce na M3; `appointments.waitlist_entry_id` aponta para `waitlist_entries`, que só nasce na M4 | as FKs entram na M3 (T028) e na M4 (T033) | uma nota no data-model |
| F4 | média | plano, tabela das migrations | a recusa da P1 (fechamento e feriado por cima de horário marcado) não está em nenhuma migration | T024 põe na M2, com as outras recusas da Q5 | a linha da M2 no plano |
| F5 | baixa | plano (Scale/Scope: "4 ampliados") | a 004 pede que a 005 amplie o `115_public_shape` | T094 amplia; são 5 arquivos ampliados | o número no plano |
| F6 | média | plano e research (NEG-01 a NEG-04), `decisions.md` (NEG-01 a NEG-09), spec (NEG-07, NEG-08) | o mesmo prefixo para telas e decisões | as tarefas avisam a diferença | renomear as telas (por exemplo `NEGW-01`) ou anotar no inventário |
| F7 | baixa | plano e data-model (exclusão e encerramento) | "motivo `account_deleted`" e "`establishment_closed`" não cabem em `cancel_reason` | T090 grava no `audit_log.reason` | uma nota no data-model |
| F8 | alta | spec 003 (plano e contratos) | não tem os stubs `count_upcoming_appointments` e `export_agenda_data`, nem o código `profile_incomplete` | T007 pede os stubs; T005 fixa `profile_incomplete` | o plano da 003 |
| F9 | baixa | spec, FR-009 | cita só "Horário hoje"; o plano entrega também "amanhã" e as sugestões | T093 e T115 entregam os três | a spec (já listado no plano) |
| F10 | baixa | spec, Q8 | sem a linha "nenhum lembrete quando as duas saídas do silêncio já passaram" | T071 segue o research R15 | a spec (já listado no plano) |
| F11 | baixa | spec, US-046 | sem a recusa `reschedule_notice_passed` quando o prazo vence com a tela aberta | T047 e T106 seguem o research R7 | a spec (já listado no plano) |
| F12 | baixa | `contracts/rpc-salao.md` (`staff[].sort_order`) | a 004 chama a ordem da equipe de `position` | T060 lê `position` e devolve a chave do contrato | nenhum (só nome de chave) |
| F13 | baixa | plano, "Ordem de entrega", fase 5 | não cita que o app real precisa da conta real da 003 e da fase 4 do app da 004 | T097, T099 e T102 marcam a espera | a linha da fase 5 no plano |
| F14 | média | plano, "Como as migrations chegam à nuvem", passo 2 | "só quando a cadeia inteira passa no local" não diz se M1 a M7 podem ir antes de M8 a M11; a primeira entrega no celular depende disso | as tarefas tratam cada leva como uma cadeia | decisão do orquestrador (e do dono, se mudar o plano) |

## Emenda FR-071: pôr no calendário do celular (aprovada pelo dono em 26/11/2026)

A FR-071 chega à `main` com o texto do `spec.md` pelo orquestrador; estas tarefas são do
app da cliente (frente 40, `feat/005-agenda-cliente`).

- [x] T142 [US2] ADR-0032 e o pacote `add_2_calendar` 3.1.1 no mesmo commit; `<queries>` do intent de inserir evento no `AndroidManifest.xml` (sem `WRITE_CALENDAR` nem `READ_CALENDAR`) e o `NSCalendarsUsageDescription` exigido pela revisão da App Store no `Info.plist`, sem nunca pedir acesso
- [x] T143 [US2] `CalendarEvent` e `DeviceCalendarRepository` no domínio de `appointments`; `DeviceCalendarService` (`Add2CalendarService`, único que importa o pacote; iOS 15 e 16 e web não abrem) e `SystemCalendarRepository` em `data/` (Android sem app de calendário: `calendar_unavailable`; iOS fechado sem salvar: sucesso); testes com serviço falso em `apps/cliente/test/features/appointments/calendar_test.dart`
- [x] T144 [US2] `AppointmentDetailViewModel.addToCalendar(title)` e `canAddToCalendar` (só por vir e antes do início; toque duplo faz um só): CLI-35 e CLI-41 abrem a tela do sistema com os serviços e o salão no título, início e fim no fuso do salão e o endereço quando aparece; sem botão no cancelado e no passado; aparelho que não abre: aviso. Testes de ViewModel (por vir, cancelado, cancelado pelo salão, passado, começado, não abre, toque duplo) e de widget nas duas telas
- [x] T145 [US7] Depois de remarcar e de cancelar, o aviso "Se você pôs no calendário do celular, ajuste (apague) por lá também" (CLI-43 e CLI-42), com widget tests

---

## Phase 11: Convergence

Acrescentada pelo `/speckit-converge` de 02/12/2026 (frente F55, só leitura): nenhum achado
crítico nem alto e nenhuma violação da constitution. Os 71 FR e os 12 SC foram conferidos
contra o código. Cada tarefa diz se dá para fazer agora ou o que espera.

- [x] T146 [US7] A tela de remarcar recarrega o mês e o dia escolhido quando o app volta para a frente (como o `booking_view.dart` faz com o `AppLifecycleListener`), larga o horário que sumiu e nunca recarrega enquanto confirma; `bloc_test` e widget per FR-031 e T114 (partial). Dá para fazer agora. Tamanho P
  - Feito em 03/12/2026 (frente F60): `RescheduleViewModel.refresh()` relê o mês do calendário e os horários do dia escolhido, larga o horário que sumiu e não faz nada enquanto confirma ou carrega um mês (a resposta que chega durante a confirmação também é descartada); a `reschedule_view.dart` chama ao voltar para a frente com o `AppLifecycleListener`. Testes no grupo "coming back to the app (FR-031)" de `reschedule_view_model_test.dart` e em `reschedule_view_test.dart`.
- [x] T147 [US4] Registrar no `contracts/app.md` a demonstração do Negócios (`apps/negocios/lib/demo/`, ligada por padrão: `HORELIA_REAL_DATA` vale `false` no `config.dart` e no `stg.example.json`) e fazer o build publicado da web falhar sem `HORELIA_REAL_DATA=true` (conferência no job da T132 ou o `tools/quality/check_no_demo.sh` olhando também o `apps/negocios`) per plan R21 e T132 (unrequested). A conferência dá para fazer agora; a publicação espera a T132. Tamanho P
  - Evidência (03/12/2026): `NegociosConfig.ensureFitFor` para a partida de `stg` e `prod` sem `HORELIA_REAL_DATA=true` (`test/app/config_test.dart`); `stg.example.json` e `prod.example.json` com `true`; `tools/quality/check_negocios_real_data.sh` (com `_test.sh`, 9 casos) fica pronto para o job da T132, porque o `main.yml` ainda não constrói o Negócios; demonstração registrada no `contracts/app.md`.
- [x] T148 [US4] Mapear no Negócios `establishment_closed` (salão encerrado com a agenda aberta) e `invitation_expired` (hoje cai em `invitationFailed` e não em `invitationGone`) para textos próprios em `failure_messages.dart` e `establishments_view.dart`, com testes de widget per FR-068 (partial). Dá para fazer agora. Tamanho P
  - Evidência (03/12/2026): `failureLine` dá a `establishment_closed` o texto `establishmentClosedAction` (agenda e avaliações); o novo `invitationFailureLine` dá a `invitation_expired` o `invitationExpired`, a `invitation_not_pending` e `invitation_revoked` o `invitationGone`, e ao salão encerrado o `invitationEstablishmentClosed`; testes de widget em `access_views_test.dart` (7 recusas do convite) e `agenda_actions_hold_test.dart` (cancelar num salão encerrado, nas duas larguras).
- [x] T149 Testes dos casos que sobraram da `checklists/casos-de-borda-T135.md` fora da T142: cancelar pelo salão um agendamento já cancelado ou concluído, convite vencido, liberar um bloqueio que não existe, a folha de bloquear aberta por link sem saída a não ser enviar, e meia-noite no fuso dos outros ViewModels per FR-069 e regras 13 a 17 (partial). Dá para fazer agora. Tamanho P a M
  Em 03/12/2026 (F64, Negócios 456 → 478 testes): cancelar um já cancelado ou concluído (`7879fa1` e o link novo), convite vencido (`c515946`, mais o celular e o cubit), liberar bloqueio que não existe, a folha de bloquear fechada sem enviar (não tem link próprio) e meia-noite no fuso da agenda e do bloqueio; o teste da meia-noite achou e corrigiu a folha de bloquear que abria num horário passado depois das 23:00 (`1330e99`). Falta o lado do app da cliente (meia-noite nos outros ViewModels, F67).
  **Feito em 03/12/2026** com o lado do app da cliente (F67, `0c266f5`): meia-noite no fuso do salão no detalhe, cancelar, remarcar, agendar, lista de espera e Agendamentos, às 23:50 de sexta e 00:10 de sábado, passando com o aparelho em outros fusos; nenhum defeito achado. No Negócios, a segunda rodada da F64 (`79dad7d`, `0c318e4`) fechou o bloqueio que não existe mais e o bloquear depois das 23:45.
- [x] T150 Responder com o dono as três perguntas abertas da `checklists/casos-de-borda-T135.md` ("Fechar" na folha do lembrete aberta por link; texto de `invalid_appointment_status` na NGW-04; "Sair" desligado enquanto aceita o convite) e aplicar as respostas per FR-069 (partial). Espera o dono. Tamanho P depois da resposta
  - Decidido pelo orquestrador em 02/12/2026 (`docs/product/decisions.md`) e feito: (a) a folha do lembrete aberta por link tem "Fechar" que sai sem salvar e fica desligado enquanto salva (já estava no código desde o `66022fd`; testes em `reminder_view_test.dart`, grupo "opened by a link"); (b) cada recusa de cancelar no Negócios tem o seu texto e o detalhe recarrega (`651cde2`); (c) "Sair" fica desligado durante o aceite do convite (teste reforçado no `da51d22`). A `checklists/casos-de-borda-T135.md` ainda descreve a folha sem "Fechar": vale o código.
- [x] T151 Caso de duas sessões em `supabase/tests/concurrency/` provando que um segundo `run_agenda_job` não faz nada enquanto o primeiro segura o `private.job_lock` (hoje sem teste, porque o pgTAP roda numa sessão só) per FR-054, SC-006 e T084 (partial). Dá para fazer agora. Tamanho P. **Feita (F96, `1c9370cc`, na `main` em 08/12/2026):** cenário 34 (`34_agenda_job_lock.sh`), verde 3 vezes seguidas
- [x] T152 **Feita pela F103 em 15/12/2026: revisão à mão dos 54 textos do bloco (a skill não estava na sessão); 7 mudaram, sem mudar regra (lista no relatório da F103, para o dono vetar se quiser); golden CLI-30 refeito.** Rodar `design:ux-copy` no bloco da spec 005 do `apps/cliente/lib/l10n/app_pt.arb` e aplicar o que vier (os textos foram revistos à mão) per T116 (partial). Dá para fazer agora. Tamanho P
- [ ] T153 Limite por conta de agendamentos futuros (total e por hora), além do `max_future_bookings_per_client` por salão, numa migration nova com pgTAP per T136 achado 8 e constitution VII (missing). Espera o dono: a revisão pôs antes da abertura nas lojas. Tamanho M
- [ ] T154 Avisos ao salão por um e-mail conferido: confirmar o `establishments_private.contact_email` ou usar o e-mail confirmado da dona, que pode entrar na US-108 da spec 010 per T136 achado 7, FR-027 e FR-048 (missing). Espera o dono: a revisão pôs depois do beta. Tamanho M
- [ ] T155 Ler o salão `for share` em `private.assert_bookable_establishment` na próxima migration da spec 005, para a disputa entre marcar e encerrar o salão não depender da ordem dos inserts (o cenário 11 da concorrência já cobre) per a revisão da correção do bloqueio de salão encerrado (partial). Escolha do dono (item opcional da revisão). Tamanho P

