---
description: "Tarefas da spec 008: marcar para a cliente e ficha da cliente no Horélia Negócios"
---

# Tasks: Horélia Negócios: marcar para a cliente e ficha da cliente

> **Vale desde 03/12/2026.** O dono mandou seguir com o Negócios ("bora continuar mão na massa"), em resposta ao pedido de aprovação dos planos 008, 009 e 010 como recomendado. Parte das escolhas recomendadas de
> [`checklists/escolhas-do-plano.md`](checklists/escolhas-do-plano.md):
>
> - **P1A**: o que o salão marca **conta** no limite de horários futuros que a cliente marca
>   pelo app (o limite da 005 já conta por conta, sem olhar a origem; nada muda no código, só
>   o teste prova).
> - **P2A**: o que o salão marca ou remarca já dentro do prazo de cancelamento ganha um prazo
>   menor, igual ao tempo que faltava (`private.salon_cancel_notice_hours`); a cliente que
>   cancela não fica "fora do prazo".
> - **P3A**: a profissional que digita o celular de uma ficha que ela não vê é levada a essa
>   ficha, vendo só o nome; depois de marcar, a ficha passa a ser dela (escolha 4).
>
> Cada tarefa que mudaria com outra resposta diz qual escolha, com a marca **(P1A)**,
> **(P2A)** ou **(P3A)** e o que mudaria. Se o dono responder diferente, o orquestrador ajusta
> essas tarefas antes de abrir as frentes.

**Input**: documentos de `specs/008-negocios-agendar-e-clientes/` ([plan.md](plan.md),
[spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md),
[contracts/](contracts/), [quickstart.md](quickstart.md)).

**Prerequisites**: spec aprovada pelo dono em 02/12/2026 (8 escolhas na opção A); plano
escrito, **esperando a aprovação** e as respostas P1 a P3 (T001). Ordem de construção
combinada: **009, depois 008, depois 010**.

**Tests**: obrigatórios (constitution, princípio III; `CLAUDE.md`, seções 7 e 11). Cada
migration entra no mesmo commit que o pgTAP dela; as tabelas novas com `establishment_id`
(`client_notes`, `client_merge_requests`) entram na varredura de isolamento (`070`) e no
`000_foundation` (RLS e GRANT na mesma migration); o caminho novo de marcar, encaixar e
remarcar pelo salão entra na disputa de horário (`supabase/tests/concurrency/run.sh`); cada
ViewModel novo ou tocado tem `bloc_test` em todos os estados; cada tela nova ou tocada tem
widget test de carregando, vazio, erro e sucesso, com teclado, leitor de tela, zoom de 200% (ou
fonte 2,0 no app da cliente) e área de toque 48; cada ação tem os casos da `WORKFLOW.md` 4.5
que se aplicam ([tabela no fim](#casos-da-workflow-45-por-ação)); cada molde novo tem
`deno test`.

**Numeração dos testes** (para não colidir com as specs 009 e 010, escritas no mesmo dia):
faixas fixas por spec, decididas pelo orquestrador em 02/12/2026: pgTAP 160-169 (009), **170-179
(008, usa 170 a 178)**, 180-189 (010); disputa 16-18 (009), **19-28 (008)**, 29 em diante (010);
ponta a ponta E50-E59 (009), **E60-E69 (008, usa E60 a E63)**, E70-E79 (010).

**Organização**: a fase 0 junta o que é do dono e do orquestrador antes do código, e a frente
curta de contratos. As fases 1 a 6 são as **seis frentes de implementação**, que correm ao
mesmo tempo sem mexer nos mesmos arquivos (tabela [Frentes](#frentes-de-implementação)). A
fase 7 é a integração, a revisão de segurança, a nuvem e o QA, com o orquestrador e o dono.
Dentro de cada frente, a tarefa leva o rótulo da história que serve; a sem rótulo é
transversal. A tabela [Onde cada história fica pronta](#onde-cada-história-fica-pronta) junta
as tarefas de cada história com o teste independente dela.

## Formato: `[ID] [P?] [Story] Descrição`

- **[P]**: pode rodar em paralelo dentro da frente (arquivo diferente, sem dependência
  pendente)
- **[Story]**: história da spec. [US1] = US-080 marcar para quem já é do salão, [US2] = US-081
  cliente nova sem app, [US3] = US-082 encaixe, [US4] = US-084 ficha (lista, busca, histórico,
  observação), [US5] = US-083 remarcar e cuidar do que o salão marcou, [US6] = US-085 a cliente
  com conta vê o que o salão marcou, [US7] = US-086 junção da ficha sem conta, [US8] = US-087
  apagar a ficha e exclusão da conta
- **Espera o dono**: a tarefa só começa (ou só termina) com algo que só o dono faz. **Espera
  Tnnn**: depende de uma tarefa de outra frente, já integrada na `main` ou trazida para a
  branch da frente pelo orquestrador. **Espera a 009: …**: depende de uma peça da spec 009,
  com o nome exato do plano dela ([plan da 009](../009-negocios-catalogo-e-equipe/plan.md)).
  **Espera 006-Tnnn**: tarefa da spec 006 ([tasks da 006](../006-push-e-preferencias/tasks.md)).
- "M1" a "M9" são as migrations desta spec, na ordem do plano. Caminhos a partir da raiz do
  repositório. `cliente/` = `apps/cliente/lib/features/`, `cliente-test/` =
  `apps/cliente/test/features/`, `negocios/` = `apps/negocios/lib/features/`,
  `negocios-test/` = `apps/negocios/test/features/`, `db-tests/` = `supabase/tests/database/`,
  `fn/` = `supabase/functions/`.

## O que vem da spec 009, peça por peça

A 008 é construída depois da 009. O que ela precisa de lá, com o nome exato:

| Precisa de | Peça da 009 | Por quê | Tarefas da 008 |
|---|---|---|---|
| **o banco da 009 antes** | as seis migrations da 009, de `20261203120000_add_salon_catalog_reads.sql` a `..._add_staff_account_effects.sql` (e a 7ª, se a P1 da 009 for B) | as migrations da 008 vêm depois na linha do tempo; a 008 recria funções que a 009 recria | toda a frente A parte da base com o banco da 009 (T009); na nuvem, o banco da 008 só sobe depois do da 009 (T115) |
| corpo de `private.appointment_flags` | migration 3 da 009, `..._add_change_preview.sql` (acrescenta a marca `staff_service_removed`) | a M3 da 008 recria a mesma função (`left join` e `outside_schedule` em dia fechado) | T020 parte do corpo da 009 |
| corpo de `private.account_data_export` e `get_account_deletion_summary` | migration 6 da 009, `..._add_staff_account_effects.sql` (acrescenta `staff_profiles`) | a M9 da 008 recria `account_data_export` (acrescenta `salon_records`) | T042 parte do corpo da 009 |
| leitura do catálogo do salão no Negócios | `get_salon_services` e `get_salon_team` (migration 1 da 009) | escolher serviços, opções, adicionais e profissionais no "Marcar" (R17) | T064; sem a 009, cai para `get_public_place` (já existe) |
| casca do salão | `SalonShell` (NGW-06), em `apps/negocios/lib/app/` | a seção "Clientes" entra no menu da casca | T058 |
| jornadas, folgas e desativação editáveis | NGW-11 e NGW-12 da 009 | o encaixe e o "fora da jornada" fazem sentido com as jornadas do salão; o código não depende delas | nenhuma trava; os testes usam o seed |
| lista de horários atingidos | NGW-16 e NGW-17 da 009 | ganha "Remarcar" pelo detalhe do horário (plano da 008, "O que é compartilhado") | T086, depois das duas specs na `main` |

A 010 vem depois e não trava nada da 008. Duas promessas da 008 para a 010, que os testes
provam: todas as funções novas passam por `private.require_salon_member` (onde a 010 põe o
segundo fator), e o salão não recebe aviso do que a própria equipe marca ou remarca (T037).

## Regras de toda migration (frente A)

- Arquivos com os nomes do plano, com o carimbo de data dado na implementação, **depois do
  último da 009** (os nomes ficam): `<ts>_add_salon_booking_types.sql`,
  `<ts>_allow_clients_without_account.sql`,
  `<ts>_make_agenda_safe_for_clients_without_account.sql`, `<ts>_add_client_records.sql`,
  `<ts>_add_salon_booking.sql`, `<ts>_add_salon_reschedule.sql`,
  `<ts>_add_salon_booking_notices.sql`, `<ts>_add_client_merge_requests.sql` e
  `<ts>_add_client_record_erasure_and_account_effects.sql`. Nenhuma foi aplicada: se a `main`
  ganhar outra migration antes da integração, o carimbo sobe (depois de aplicada, nunca).
- Toda tabela nova nasce na mesma migration com `enable row level security`, **sem política e
  sem GRANT** para `anon` e `authenticated` ([contracts/policies.md](contracts/policies.md)).
- Toda função nova ou recriada: `security definer`, `set search_path = ''`, nomes
  qualificados, `revoke execute ... from public, anon` e `grant execute ... to authenticated`
  só nas `public` da tabela de funções do policies.md (as `private.*` sem GRANT); recusa com
  `raise exception '<codigo>'` (ADR-0019), `not_found` com `errcode = 'P0002'`, `forbidden`
  com `42501`; papel conferido por `private.require_salon_member` no salão do registro.
- Função recriada parte **da versão mais nova na base** (a da 009 quando a 009 recriou; a da
  007, 006 ou 005 nos outros casos) e só acrescenta; o pgTAP da spec dona continua verde.
- Todo cálculo com tempo recebe `p_now timestamptz` (relógio de teste); dia e hora digitados
  pelo salão chegam como data e hora locais e o banco converte com o fuso do salão (ADR-0016).
- Nome, celular, recado interno e observação nunca vão para `audit_log` (só os nomes dos
  campos mudados), aviso, sinal ou `raise notice`.
- Validação: `npx supabase db reset`, `npx supabase test db` e
  `npx supabase db lint --schema public,private --fail-on error`, tudo verde. Na sessão do
  Claude: `dockerd` e `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`; sem Docker, a prova fica
  com o CI e o relatório avisa.
- Commit próprio `feat(db): ...`, com o pgTAP no mesmo commit e `Refs:` dos FR e US.
- Arquivos divididos com specs anteriores (`000_foundation`, `070_isolation`, `121`, `125`,
  `126`, `128`, `129`, `131`, `158`, `supabase/tests/fixtures/generate.psql`,
  `supabase/seed.sql`, `supabase/tests/concurrency/run.sh`): só acrescentar, num bloco por
  migration, sem reordenar.
- **O Claude nunca aplica migration na nuvem.** A frente A trabalha só na branch dela; o banco
  chega à nuvem pelo push na `main`, e só depois da revisão de segurança independente (T114)
  e do "pode enviar" do dono (T115).

## Regras de toda tarefa de app (frentes C e D)

- MVVM do ADR-0024; repositório devolve `Result` e passa por `guardSupabase` (ADR-0019);
  service só embrulha a fonte, sem regra. `domain/` em Dart puro.
- O app nunca decide conflito, prazo, papel nem situação: mostra as `actions` e as recusas que
  o banco devolve (regra 17). O Negócios nunca diz se alguém tem conta na Horélia (escolha 5).
- Instante em UTC mostrado no fuso do salão ("horário de Brasília"); dia e hora do encaixe
  enviados como data e hora locais, nunca convertidos pelo fuso do computador; "hoje" vem do
  `Clock` injetado e do fuso do salão.
- Textos só pelo ARB, **num bloco só** da frente em `apps/negocios/lib/l10n/app_pt.arb` ou
  `apps/cliente/lib/l10n/app_pt.arb`; rotas, menu, DI raiz e exportações: só acrescentar,
  num bloco, sem reordenar (WORKFLOW 2.7).
- Cores, fontes e espaços só pelos tokens do `horelia_ui`; calendário e horários com
  `HMonthCalendar` e `HTimeSlotGroup` (R17).
- Nome, celular, recado, observação, id de cliente ou de conta nunca em log, Sentry ou PostHog
  (FR-037); os eventos de [contracts/app.md](contracts/app.md#medição-posthog-adr-0023) só
  com os campos listados lá.
- Nenhum pacote novo (R18).
- Antes de declarar pronto: `melos run gen`, `melos analyze`, `melos run format:check`,
  `melos run test:coverage` (80% em `domain` e `ui`).

---

## Phase 0: Aprovação, pranchas, ponto de partida e contratos (fase 0 do plano)

**Purpose**: o que precisa existir antes do código que depende disso. Cada item trava só as
tarefas listadas nele.

- [x] T001 **Feito em 03/12/2026: plano aprovado pelo dono com P1A, P2A e P3A (o "bora continuar mão na massa" dele, lido como "como recomendado"). As frentes da 008 abrem depois da base da 009.** Texto original: Aprovar o [plan.md](plan.md) e responder P1 a P3
  ([escolhas-do-plano.md](checklists/escolhas-do-plano.md)). **Trava todas as frentes**
  ("sem spec e plano aprovados não há código"). Se alguma resposta não for a A, o orquestrador
  ajusta as tarefas marcadas (P1A, P2A, P3A) neste arquivo e no plano antes de abrir as frentes
- [x] T002 **Aprovado pelo dono em 07/12/2026** (passo a passo, item 8: pranchas e textos como estão; ajustes na rodada de design). **Espera o dono.** Pranchas **NGW-20 a NGW-23** (marcar: cliente; serviços e
  profissional; dia, horário e encaixe; revisão), no padrão das NGW-01 a 05, em 1280 × 800 e
  390 × 844, com o conteúdo e os estados da [tabela de telas](contracts/app.md#telas-novas-e-mudadas).
  **Trava só T061, T068 a T071** (as telas); domínio, dados, ViewModels e testes com falsos
  não esperam
- [x] T003 **Aprovado pelo dono em 07/12/2026** (passo a passo, item 8: pranchas e textos como estão; ajustes na rodada de design). **Espera o dono.** Pranchas **NGW-24 Clientes**, **NGW-25 Ficha da cliente** e
  **NGW-27 Diálogos da ficha** ("Juntar" e "Apagar dados da cliente"). **Trava só T074, T075
  e T080**
- [x] T004 **Aprovado pelo dono em 07/12/2026** (passo a passo, item 8: pranchas e textos como estão; ajustes na rodada de design). **Espera o dono.** Prancha **NGW-26 Remarcar**. **Trava só T077**
- [x] T005 **Aprovado pelo dono em 07/12/2026** (passo a passo, item 8: pranchas e textos como estão; ajustes na rodada de design). **Espera o dono.** Prancha **CLI-47 Juntar histórico** (folha no padrão do DS-06):
  pendente, aceito, recusado, vencido, já respondido, não encontrado, sem internet. **Trava só
  T094**
- [x] T006 **Aprovado pelo dono em 07/12/2026** (passo a passo, item 8: pranchas e textos como estão; ajustes na rodada de design). **Espera o dono.** Textos dos avisos novos ([avisos.md](contracts/avisos.md#textos-pt-br-hora-no-fuso-do-salão-rascunho-para-o-dono-aprovar))
  e do aviso da observação (`clientNoteNotice`). Não trava o começo (as frentes usam o
  rascunho); **trava T117** (a integração dos apps e da function): o texto aprovado entra em
  `private.notification_text` (T036), nos moldes (T052) e nos ARB (T056, T096) antes disso
- [ ] T007 **Espera o dono.** Levar ao advogado a base legal da ficha sem conta, a observação
  na cópia dos dados (escolha 8) e o papel de operadora da Horélia (FR-040), junto com os
  outros pontos do `CLAUDE.md`, seção 13. Não trava nenhuma frente; **trava a abertura para
  salões reais** (T120)
- [x] T008 **Feito em 16/12/2026 (F110, ramo `docs/f110-boards`):** pranchas V2 iguais ao código.
  NGW-03 (dia, semana, celular, estados) com "Marcar" ao lado de "Bloquear horário" (que vira
  contorno), as marcas "Sem app", "Pelo salão" e "Encaixe" nos horários e na legenda; na semana
  a barra quebra em duas linhas, como o `Wrap` do código. NGW-04 (Detalhe e Detalhe-celular)
  com o nome que abre a ficha, "Pelo salão" e "Sem app", "Marcado pelo salão, por Marina", o
  "Recado da equipe" e "Remarcar"; o WhatsApp fica também para a ficha sem app. CLI-40 e CLI-41
  com "Marcado pelo salão", CLI-51 com os três avisos e CLI-62 com o texto novo.
  Orquestrador: levar às pranchas, sem bloquear, os ajustes pequenos da NGW-03
  (botão "Marcar", "sem app", marcas "Pelo salão" e "Encaixe" na legenda), da NGW-04
  ("Remarcar", link para a ficha, origem, quem marcou, recado interno, WhatsApp também sem
  app), da CLI-40 e CLI-41 (etiqueta "Marcado pelo salão"), da CLI-51 (três tipos) e o texto
  da CLI-62
- [x] T009 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Orquestrador: ponto de partida da frente A. **Espera a 009: as seis migrations da
  009 prontas e revisadas** (`20261203120000_add_salon_catalog_reads.sql` a
  `..._add_staff_account_effects.sql`). Se o banco da 009 já estiver na `main`, a frente parte
  da `main`; senão, o orquestrador cria `base/008-impl` = `main` + o banco da 009 já revisado
  (cherry-pick do ramo do banco da 009), e a frente A parte dela. Nada desse ramo vai para a
  `main` antes do "pode enviar" do banco da 009
- [x] T010 Orquestrador: confirmar a numeração desta spec contra a 009 e a 010 (pgTAP 170 a
  178, cenários 19 a 28, E60 a E63) e os códigos de tela (NGW-20 a 27 depois das NGW-06 a 17
  da 009; a 010 começa em NGW-30). Se mudar, trocar neste arquivo e nos documentos desta pasta
  antes de abrir as frentes

### Frente 0 · contratos (curta, antes de C e D)

**Mexe só em**: `packages/horelia_core/`, `supabase/tests/fixtures/rpc/` (só os arquivos
novos desta spec, escritos à mão). **Espera T001.** Integrada pelo orquestrador antes de as
frentes C e D trocarem os falsos pelos mappers; a frente A refaz as respostas depois (T046).

- [x] T011 **Feito em 03/12/2026: F73, na `main` (`50e5fe3e`): 19 códigos (15 da 008 e 4 da 005 que faltavam no núcleo) e `ForeignPhone`; núcleo 102 testes.** [P] Somar a `ConflictCodes` em `packages/horelia_core/lib/src/failures/app_failure.dart`
  os códigos novos de [rpc-salao.md](contracts/rpc-salao.md#códigos-de-recusa-novos-p0001) e
  de [rpc-cliente.md](contracts/rpc-cliente.md): `outsideHours`, `startInPast`,
  `invalidLocalTime`, `professionalRequired`, `clientOverlap`, `clientUnavailable`,
  `phoneInUse`, `invalidClientName`, `invalidPhone`, `noteTooLong`, `noteChanged`,
  `clientHasAccount`, `mergeNotSuggested`, `mergeRequestOpen`, `mergeRequestTooSoon`,
  `mergeRequestExpired`, `mergeRequestAnswered` (e conferir que `agendaConflict`,
  `slotUnavailable`, `invalidPeriod`, `establishmentUnavailable`, `serviceUnavailable`,
  `invalidServiceChoice`, `professionalUnavailable`, `invalidAppointmentStatus`,
  `invalidRequest` já existem), com teste em
  `packages/horelia_core/test/src/failures/app_failure_test.dart`; e a entrada "outro país"
  ao lado do `BrazilianMobilePhone`: só o formato E.164 `^\+[1-9][0-9]{7,14}$`, sem `+55`
  (R18), com teste (`feat(core): add the salon booking and client record codes`)
- [x] T012 **Feito em 03/12/2026: F73, na `main` (`4473423a`): 39 respostas escritas à mão (25 de sucesso, 14 de recusa). Ficaram de fora, para a frente A definir: a recusa `professional_required` (a posição conta de 1, decisão do orquestrador) e o formato de `from_staff`/`to_staff` no histórico da remarcação.** [P] Escrever à mão, a partir de [contracts/](contracts/), uma resposta de exemplo
  por função e por recusa em `supabase/tests/fixtures/rpc/` (`<função>.json` e
  `<função>.refusal.<código>.json`): `list_salon_clients`, `get_salon_client` (normal, da
  profissional, juntada, conta excluída), `create_salon_client` (nova e `existing: true`),
  `update_salon_client`, `save_client_note` (e `note_changed`), `erase_salon_client`,
  `request_client_merge`, `book_appointment_by_establishment`, `fit_in_appointment` (e
  `outside_hours`, `agenda_conflict` com "ocupado", `client_overlap`, `start_in_past`,
  `invalid_local_time`), `get_salon_reschedule_month`, `get_salon_reschedule_slots`,
  `reschedule_appointment_by_establishment`, `get_salon_agenda` e `get_salon_appointment` com
  as chaves novas, `get_merge_request`, `answer_merge_request` e `list_my_appointments` com
  `booked_by_establishment` (`test(db): add the hand-written rpc fixtures of spec 008`)

**Checkpoint**: plano aprovado, pranchas pedidas com o que cada uma trava, a base com o banco
da 009, os números confirmados e os contratos no `horelia_core`.

---

## Phase 1: Frente A · banco (fases 1 a 3 do plano: M1 a M9, pgTAP, respostas, disputa, medição)

**Purpose**: a ficha com e sem conta segura em todo o banco, marcar, encaixar, remarcar, ficha,
observação, avisos, junção, apagamento, exclusão e cópia, provados no banco local. **Espera
T001 e T009**; não espera pranchas nem as outras frentes.

**Mexe só em**: `supabase/migrations/`, `supabase/tests/database/`, `supabase/tests/fixtures/`,
`supabase/tests/concurrency/`, `supabase/tests/bench/`, `supabase/seed.sql`,
`supabase/README.md`.

### M1 `<ts>_add_salon_booking_types.sql`

- [x] T013 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Criar a migration com os tipos de [data-model.md](data-model.md#tipos-m1):
  `alter type public.appointment_source add value 'establishment'`;
  `alter type public.notification_kind add value` `appointment_booked_by_establishment`,
  `appointment_rescheduled_by_establishment` e `client_merge_request`; tipo novo
  `public.client_merge_status` (`'pending'`, `'accepted'`, `'declined'`, `'cancelled'`;
  "vencido" é calculado). Sozinhos aqui: valor novo de enum não se usa na mesma transação
- [x] T014 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] Ampliar `db-tests/000_foundation.test.sql` (bloco da M1): os valores e o tipo
  existem
- [x] T015 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Validar e fazer o commit de M1 (`feat(db): add the salon booking types`; Refs:
  FR-003, FR-026, FR-024)

### M2 `<ts>_allow_clients_without_account.sql`

- [x] T016 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [US2] Criar a migration de [data-model.md](data-model.md#clients-m2-a-ficha-com-ou-sem-conta):
  em `public.clients`, `profile_id` passa a aceitar nulo; colunas `full_name text` ("só sem
  conta; de 1 a 80 caracteres, sem espaços nas pontas"), `phone_e164 text` (só sem conta,
  `private.is_valid_client_phone`), `created_by uuid`, `erased_at timestamptz`,
  `erased_by uuid`, `merged_into_client_id uuid` com FK composta
  `(establishment_id, merged_into_client_id)` para `clients (establishment_id, id)`;
  restrições `clients_kind`, `clients_not_merged_and_erased`, índice único parcial
  `clients_unlinked_phone_key (establishment_id, phone_e164) where profile_id is null and
  phone_e164 is not null`, índice `clients_establishment_created_idx`; função
  `private.is_valid_client_phone(text)` (brasileiro como `is_valid_br_phone(p, true)` ou outro
  país `^\+[1-9][0-9]{7,14}$`, sem `+55`); gatilhos novos `clients_guard_change` (só funções
  mudam; `profile_id` nunca muda depois de criado) e `clients_audit` (criar, corrigir, juntar,
  apagar; só os nomes dos campos)
- [x] T017 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [US1] Na mesma migration, em `public.appointments`: `client_profile_id` aceita nulo;
  colunas `booked_by uuid` (sem FK), `fit_in boolean not null default false`, `staff_note
  text`; restrições `appointments_source_shape` ("`source = 'app'` exige `client_profile_id` e
  `booked_by` nulo; `source = 'establishment'` exige `booked_by`") e
  `appointments_staff_note_length` (até 300); índice único parcial
  `appointments_salon_request_key (establishment_id, booked_by, request_id) where source =
  'establishment'` (FR-005); índice `appointments_client_starts_idx (establishment_id,
  client_id, starts_at desc)`; **GRANT por colunas**: `revoke select on public.appointments
  from authenticated` e `grant select (<todas as colunas menos staff_note e booked_by>)`;
  gatilho novo `appointments_match_client` (ficha do mesmo salão, viva no insert,
  `client_profile_id` igual ao `profile_id` dela); `appointments_guard_change` recriado com
  `is distinct from` em todas as colunas congeladas, `client_id` e `client_profile_id` só sob
  `horelia.client_merge = 'on'`, `source`, `booked_by` e `request_id` nunca, e
  `cancel_notice_hours` só sob `horelia.salon_action = 'reschedule'` **(P2A; com P2B,
  `cancel_notice_hours` continua congelado sempre)**; `appointment_items_guard_change`
  recriado: `staff_member_id` e `assigned_by_system` mudam só sob
  `horelia.salon_action = 'reschedule'`
- [x] T018 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] [US2] Criar `db-tests/170_clients_without_account.test.sql` (parte da M2):
  `clients_kind` nos três formatos, celular único por salão (e igual em outro salão),
  `appointments_source_shape`, `appointments_match_client` (ficha de outro salão, apagada,
  juntada, conta diferente), o congelamento com `is distinct from` (uma coluna nula não muda),
  `profile_id` que não muda, a chave do pedido do salão, `staff_note` acima de 300 recusado
- [x] T019 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] Ampliar `db-tests/000_foundation.test.sql` (bloco da M2: `select staff_note` e
  `select booked_by` em `appointments` falham para `authenticated` e `anon`; `search_path` e
  GRANT das funções novas) e `db-tests/125_*.test.sql` (transições da 005 continuam com as
  colunas congeladas), e fazer o commit de M2 (`feat(db): allow clients without an account`;
  Refs: FR-003, FR-006, FR-010, FR-035, US-081)

### M3 `<ts>_make_agenda_safe_for_clients_without_account.sql`

- [x] T020 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [US2] Criar a migration de [R3](research.md#r3-tudo-o-que-lê-a-conta-da-cliente-e-o-que-muda)
  e [R4](research.md#r4-um-só-ponto-de-contato-da-ficha-privateclient_contact):
  `private.client_contact(p_client_id) returns jsonb` (`name`, `whatsapp_e164`, `has_app`,
  `account_deleted`); recriadas a partir da versão mais nova na base:
  `private.appointment_flags` (**Espera a 009: corpo da migration
  `..._add_change_preview.sql`**, com `staff_service_removed`; `left join` em `profiles` e
  `outside_schedule` também em dia fechado com `private.is_closed_day`),
  `private.salon_agenda_at` (contato por `client_contact`; `client_id`, `source`, `fit_in`,
  `has_app`; `unclosed[]` com `client_id`), `private.salon_appointment_at` (contato pela ficha,
  `client_id`, `source`, `fit_in`, `booked_by_name`, `staff_note`; `can_open_record`),
  `private.agenda_conflicts` (nome pela ficha), `private.signal_appointment` (sem conta, só o
  sinal da agenda), `private.schedule_reminder`, `private.notify_appointment_change` e
  `private.notify_appointment_created` (sem conta, nenhum aviso de cliente; o aviso nunca vira
  aviso do salão por `client_profile_id` nulo), `private.appointment_json` (chave
  `booked_by_establishment`)
- [x] T021 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] [US2] Ampliar `db-tests/170_clients_without_account.test.sql` (parte da M3):
  cada linha do inventário do R3 com uma ficha sem conta (gravada por SQL de teste): a agenda
  mostra o horário com nome e WhatsApp da ficha; o detalhe idem; conflitos com o nome da ficha;
  o sinal sem conta não derruba a gravação; nenhum aviso de cliente nem do salão nasce do
  lembrete e do "cancelado pelo salão" sem conta; cada leitura da cliente da 005 e da 007
  ignora o agendamento sem conta
- [x] T022 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] Ampliar `db-tests/121_*` (conflitos com nome da ficha), `126_*` (agenda e
  detalhe com as chaves novas; `outside_schedule` em dia fechado), `128_*` (avisos da 005 com
  origem `establishment` ainda sem M7: nenhum aviso de cliente sem conta), `129_*` (sinal sem
  conta), `131_*` (encerramento com horários sem conta) e `158_*` (nenhum "Como foi?" sem conta)
- [x] T023 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Validar e fazer o commit de M3 (`feat(db): make the agenda safe for clients without
  an account`; Refs: FR-028, FR-030)

### M4 `<ts>_add_client_records.sql`

- [x] T024 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [US4] Criar a migration: tabelas `public.client_notes` ([data-model](data-model.md#client_notes-m4-a-observação-do-salão):
  PK `client_id`, FK composta, `body text not null` "de 1 a 500 caracteres; vazio apaga a
  linha", `updated_by`, `created_at`, `updated_at`; gatilho `client_notes_audit` com
  `client.note_changed` **sem o texto**) e `public.client_merge_requests`
  ([data-model](data-model.md#client_merge_requests-m4-o-pedido-de-junção): colunas, FKs
  compostas, `expires_at = requested_at + 7 dias`, `client_merge_requests_one_open` único
  `(unlinked_client_id) where status = 'pending'`, check `client_merge_requests_pair`), as
  duas com `enable row level security`, sem política e sem GRANT; `private.client_record_access`
  (R16: dona e gerência todas; profissional as fichas com um agendamento com serviço dela,
  pela mesma regra de `my_client_ids_as_staff`); funções `list_salon_clients`,
  `get_salon_client`, `create_salon_client`, `update_salon_client` e `save_client_note`
  exatamente como [rpc-salao.md](contracts/rpc-salao.md#fichas) (busca com
  `private.search_fold` e dígitos a partir de 2 caracteres; cursor `(last_visit_at,
  client_id)`; `p_limit` de 1 a 50; `possible_duplicate` e `merge` só para dona e gerência;
  `actions` calculadas; página de 50 agendamentos). `create_salon_client` aceita dona, gerência
  e profissional e devolve a ficha existente pelo celular (sem conta, ou com conta pelo celular
  atual da conta) **sem nunca procurar contas** (escolha 5); para a profissional que não vê a
  ficha, devolve só `id` e `name` **(P3A; com P3B, recusa com um código novo e não devolve o
  nome)**. Ficha e observação de salão encerrado: só leitura (`guard_establishment_open`)
- [x] T025 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] [US4] Criar `db-tests/171_client_records.test.sql`: lista e ordem (sem visita no
  fim, por nome), cursor, busca "cida", "Cída", "9876" e 1 caractere (ignorada); fichas
  apagadas, juntadas e de conta excluída fora; a profissional só vê as dela, com stats e
  histórico só dos atendimentos dela, sem `merge` e com `can_request_merge`,
  `can_edit_contact` e `can_erase` falsos; ficha de outro salão e fora do alcance respondem
  `not_found` igual à inexistente; criar com celular existente devolve a ficha
  (`existing: true`) sem gravar; **(P3A)** a profissional recebe a ficha que não via só com o
  nome; **celular de conta que nunca marcou no salão responde igual a um celular qualquer**
  (SC-006); corrigir nome e celular só sem conta (`client_has_account`, `phone_in_use`,
  `invalid_client_name`, `invalid_phone`); salão encerrado só lê; um registro no histórico por
  criar e corrigir, só com os nomes dos campos (SC-007)
- [x] T026 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] [US4] Criar `db-tests/172_client_notes.test.sql`: gravar, vazio apaga, 501
  caracteres `note_too_long`, `note_changed` com a versão atual, quem pode (profissional nas
  dela), o texto nunca em `audit_log`, `select` direto em `client_notes` falha para a API
- [x] T027 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] Ampliar `db-tests/070_isolation.test.sql` (bloco da M4): `client_notes` e
  `client_merge_requests` na varredura; ficha, observação e pedido de outro salão: nem ler nem
  mudar, por função e pela Data API; e `db-tests/000_foundation.test.sql` (RLS ligada, nenhuma
  política e nenhum GRANT nas duas tabelas novas)
- [x] T028 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Validar e fazer o commit de M4 (`feat(db): add client records and notes`; Refs:
  FR-015 a FR-020, FR-022, FR-034, US-084)

### M5 `<ts>_add_salon_booking.sql`

- [x] T029 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [US1] Criar a migration com os ajudantes `private.lock_client_record` (com conta, a
  `lock_client(profile_id)` da 005; sem conta, `agenda:client-record:<id>`),
  `private.client_overlap_in_salon` (só o mesmo salão, R9), `private.salon_local_start`
  (recusa a hora que não existe; a repetida pega a primeira), `private.outside_hours`,
  `private.salon_cancel_notice_hours(rule, starts_at, now)` **(P2A: o menor entre a regra do
  salão e as horas que faltam; com P2B, a função não existe e grava a regra do salão)** e
  `private.salon_book_at` (núcleo com `p_now`, na ordem da tabela do
  [R6](research.md#r6-o-que-o-encaixe-pula-e-o-que-nunca-pula): confirmação, campos, passado,
  hora local, salão por `assert_bookable_establishment`, serviços por
  `resolve_booking_lines`, profissional ativa e que faz o serviço, profissional = a de quem
  marca, `client_overlap`, e por último a gravação dos blocos com a exclusão decidindo e
  `agenda_conflicts` só para explicar; `for share` no salão e nas profissionais das linhas;
  teto técnico de 366 dias `invalid_period`); as funções públicas
  `book_appointment_by_establishment` e `fit_in_appointment` exatamente como
  [rpc-salao.md](contracts/rpc-salao.md#marcar-e-encaixar) (o livre conferido com
  `compute_slots` **sem** o limite por cliente; origem `establishment`, `booked_by`, recado
  interno, antecedência de lembrete da conta ou a padrão; `fit_in = true` no encaixe;
  `professional_required` sem profissional no encaixe; mesmo `p_request_id` devolve o mesmo
  agendamento); `audit_appointments` recriada (`appointment.created` com `source` e `fit_in`;
  `staff_note_changed: true` sem o texto)
- [x] T030 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] [US1] Criar `db-tests/173_salon_booking.test.sql`: marcar por dona, gerência e
  profissional (só a própria; outra profissional `forbidden`); horário livre igual ao do app
  para os mesmos serviços (FR-002); "sem preferência" pela regra da 005; sem limite por cliente
  quando o salão marca; **(P1A) o que o salão marca conta no limite do app: a cliente com 3
  horários marcados pelo salão recebe `booking_limit_reached` ao marcar pelo app (com P1B, o
  limite do app passa a contar só `source = 'app'` e o teste prova o contrário)**; **(P2A)**
  marcado a 1 hora do início com regra de 24 horas grava `cancel_notice_hours = 1` e a cliente
  cancela "no prazo"; pedido repetido devolve o mesmo; recado interno gravado, fora da leitura
  da cliente (`get_my_appointment`) e dos avisos; salão suspenso e encerrado
  (`establishment_unavailable`); profissional desativada; serviço fora do ar; ficha apagada ou
  juntada (`client_unavailable`); cancelar com motivo, concluído, faltou e a correção em 7 dias
  num horário marcado pelo salão funcionam como na 005 (FR-013); um registro no histórico por
  marcação (SC-007)
- [x] T031 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] [US3] Criar `db-tests/174_fit_in.test.sql`: cada linha da tabela do R6 (pula
  passo, antecedência, horizonte e limite; `outside_hours` com `detail` das profissionais e
  `closed_day`; confirmado grava; passado com 1 minuto de folga; 367 dias `invalid_period`);
  horário de verão com o relógio de teste (hora que não existe `invalid_local_time`, hora
  repetida pega a primeira); conflito com atendimento, limpeza, bloqueio, folga e outro salão
  (este só "ocupado", sem nome); `client_overlap` só no mesmo salão, e o horário dela em outro
  salão não é conferido nem revelado; encaixe que cruza a meia-noite fora da jornada
- [x] T032 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Validar e fazer o commit de M5 (`feat(db): add booking and fit-in by the salon`;
  Refs: FR-001 a FR-010, FR-036, US-080 a US-082)

### M6 `<ts>_add_salon_reschedule.sql`

- [x] T033 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [US5] Criar a migration: `private.salon_reschedule_at` e as funções
  `get_salon_reschedule_month`, `get_salon_reschedule_slots` e
  `reschedule_appointment_by_establishment` exatamente como [rpc-salao.md](contracts/rpc-salao.md#remarcar)
  e [R10](research.md#r10-remarcar-pelo-salão-num-só-lugar): sob
  `horelia.salon_action = 'reschedule'`, na mesma transação, libera os blocos antigos, muda os
  serviços (profissional nova ou a mesma; serviços, opções, preços e ordem não mudam; os
  intervalos entre eles ficam), grava os blocos novos (a exclusão decide), volta a
  "confirmado", refaz o lembrete (sempre, também quando só a profissional muda), manda o antigo
  para a lista de espera (005, FR-041), grava **um** registro
  `appointment.rescheduled_by_establishment` com `from_staff` e `to_staff` por serviço (só
  nomes de exibição), não mexe em `late_reschedule_used` e recalcula `cancel_notice_hours`
  com `salon_cancel_notice_hours` **(P2A; com P2B, mantém a regra do salão)**;
  `p_starts_at` ou `p_local_date` + `p_local_time`, nunca os dois (`invalid_request`); o
  mesmo destino de novo não muda nada; `private.salon_appointment_at` recriada com
  `can_reschedule` (aberto, antes do início, salão aprovado, papel permite)
- [x] T034 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] [US5] Criar `db-tests/175_salon_reschedule.test.sql`: trocar dia, hora e
  profissional; os serviços não mudam; os dois ou nada (conflito no novo deixa o antigo
  intacto); volta a confirmado de `attendance_confirmed` (FR-014); lembrete refeito; não gasta
  a remarcação fora do prazo da cliente; profissional só os dela e só para a própria agenda;
  já começou, concluído, faltou e cancelado recusados com a situação atual; regras do encaixe
  com `p_local_date`; profissional desativada remarcada para outra que faz o serviço (US-083,
  cenário 8); um registro no histórico por remarcação e nenhum do gatilho da 005 (SC-007);
  nenhuma outra transição nova (SC-007)
- [x] T035 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Validar e fazer o commit de M6 (`feat(db): add rescheduling by the salon`; Refs:
  FR-011 a FR-014, US-083)

### M7 `<ts>_add_salon_booking_notices.sql`

- [x] T036 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [US6] Criar a migration de [avisos.md](contracts/avisos.md): recriar
  `private.notification_text` (textos dos três tipos, hora no fuso do salão; **o texto final
  espera T006**), `private.push_kinds` (com os três) e `private.push_data` (`appointment_id`,
  `starts_at`, `expires_at` nos dois de horário; `merge_request_id` e `expires_at` no pedido);
  nos gatilhos e funções: origem `establishment` gera `appointment_booked_by_establishment`
  para a cliente com conta (em vez de "Horário confirmado") e **nenhum**
  `establishment_new_appointment`; a remarcação sob `horelia.salon_action = 'reschedule'` gera
  `appointment_rescheduled_by_establishment` e **nenhum**
  `establishment_appointment_rescheduled`; chaves de deduplicação
  `booked_by_establishment:<id>`, `rescheduled_by_establishment:<id>:<epoch>`; silêncio das
  21h às 8h com a exceção do mesmo dia local (005, Q8); grupo "Confirmações e lembretes"
- [x] T037 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] [US6] Criar `db-tests/176_salon_notices.test.sql` e ampliar `db-tests/128_*`:
  quem recebe o quê (tabela de [avisos.md](contracts/avisos.md#quem-recebe-o-quê)): marcação e
  remarcação pelo salão avisam a cliente com conta e **nunca o salão** (promessa para a 010);
  sem conta, nada; marcado com menos de 30 minutos, sem lembrete e o aviso sai na hora mesmo no
  silêncio; com mais de 30 minutos, lembrete com a antecedência padrão da conta e pedido de
  presença como em qualquer horário (FR-027); push e e-mail pelas chaves de canal; "Confirmações e lembretes" sempre ligado;
  nenhum texto com recado, observação, motivo ou nome de quem agiu
- [x] T038 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Validar e fazer o commit de M7 (`feat(db): add the salon booking notices`; Refs:
  FR-026 a FR-029, US-085)

### M8 `<ts>_add_client_merge_requests.sql`

- [x] T039 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [US7] Criar a migration de [R13](research.md#r13-junção-pedido-aceite-e-o-que-muda-de-lugar):
  `private.merge_request_state(row, now)`; `request_client_merge` (dona e gerência, só o par
  sugerido: mesmo salão, uma sem conta, uma com conta, celular da sem conta igual ao celular
  atual da conta; `merge_request_open`, `merge_request_too_soon` com
  `greatest(responded_at, expires_at) + 30 dias`; cria o aviso `client_merge_request`, às 8h
  quando pedido no silêncio), `get_merge_request` e `answer_merge_request` como
  [rpc-cliente.md](contracts/rpc-cliente.md#pedido-de-junção-cli-47) (só a conta do pedido;
  `account_deleted`; celular conferido de novo no aceite; aceite sob `horelia.client_merge =
  'on'` move `client_id` e `client_profile_id`, liga lembrete e antecedência dela nos futuros,
  junta as observações (a da conta primeiro, separadas por uma linha em branco; o limite de
  500 não vale para a junção), apaga nome e celular da sem conta e grava
  `merged_into_client_id`; o sinal da agenda e o da conta saem para cada agendamento movido
  (FR-030); trava as duas fichas; a mesma resposta de novo devolve o mesmo
  estado); histórico `client.merge_requested`, `client.merge_accepted`,
  `client.merge_declined`, `client.merge_cancelled`
- [x] T040 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] [US7] Criar `db-tests/178_client_merge.test.sql`: só o par sugerido
  (celulares diferentes e duas sem conta: `merge_not_suggested`); um pedido aberto; 7 dias e
  vencido calculado; 30 dias depois de recusado ou vencido; aceite move os agendamentos, junta
  as observações, deixa a ficha antiga apontando para a nova e liga os lembretes; recusa não
  muda nada; o sinal sai para cada agendamento movido; celular que mudou recusa no aceite; profissional não pede; a contagem do pedido
  sem detalhe; conta de outra pessoa `not_found`
- [x] T041 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Validar e fazer o commit de M8 (`feat(db): add client merge requests`; Refs: FR-023,
  FR-024, US-086)

### M9 `<ts>_add_client_record_erasure_and_account_effects.sql`

- [x] T042 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [US8] Criar a migration de [R15](research.md#r15-exclusão-da-conta-apagamento-pela-dona-e-cópia-dos-dados):
  `erase_salon_client` (só a dona, só sem conta: cancela os futuros pelo salão com o motivo
  `client_data_erased`, sem aviso; apaga `staff_note` dos agendamentos da ficha e
  `client_notes`; cancela o pedido aberto; marca `erased_at` e `erased_by` com `full_name` e
  `phone_e164` nulos; `client_has_account`, `client_unavailable`, `forbidden`); gatilho
  `profiles_erase_client_records` (`after update of deleted_at on profiles`, na mesma transação
  do `private.erase_account`, sob `horelia.erasure`: apaga as observações das fichas da conta,
  o `staff_note` dos agendamentos dela e os pedidos de junção dela; fichas sem conta não são
  tocadas); `private.export_salon_records(profile_id)`; recriar `private.export_agenda_data`
  (com `source` por agendamento, sem `staff_note`) e `private.account_data_export` (com
  `salon_records`) **Espera a 009: corpo de `account_data_export` da migration
  `..._add_staff_account_effects.sql`** (com `staff_profiles`)
- [x] T043 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] [US8] Criar `db-tests/177_client_account_effects.test.sql` e ampliar
  `db-tests/131_*`: exclusão da conta pelo `private.erase_account` com ficha, observação,
  recado interno, pedido aberto e futuros marcados pelo salão: futuros cancelados e contados
  em `get_account_deletion_summary`, observação, recado e pedidos apagados, ficha sem nome nem
  contato e fora da lista; **nenhuma observação, nome ou celular sobra** em ficha,
  agendamento, aviso ou pedido (SC-008); cópia dos dados com `salon_records` e `source`, sem
  ficha sem conta e sem recado interno; `erase_salon_client` (só sem conta, cancela futuros e
  devolve a contagem, o sinal da agenda sai para cada futuro cancelado (FR-030), mantém os
  feitos sem nome, sai da lista e da busca; gerência e
  profissional `forbidden`); numa ficha com conta, a dona só apaga a observação
- [x] T044 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Validar e fazer o commit de M9 (`feat(db): add client record erasure and account
  effects`; Refs: FR-021, FR-038, FR-039, US-087)

### Exemplos, respostas de exemplo, disputa e medição

- [x] T045 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] Ampliar `supabase/seed.sql` (só banco local; bloco da 008), no Studio Bela Flor:
  a Dona Cida sem conta com 6 atendimentos e um futuro marcado pelo salão; a Lívia com conta e
  uma ficha sem conta com o mesmo celular (junção); um encaixe fora da jornada; uma observação
  de exemplo (`chore(db): add salon booking examples to the local seed`)
- [x] T046 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Ampliar `supabase/tests/fixtures/generate.psql` (bloco da 008) e gerar com
  `supabase/tests/fixtures/generate.sh` cada arquivo de T012 (sucessos e recusas), substituindo
  os escritos à mão; conferir que nenhuma resposta do Negócios traz e-mail ou diz se a ficha
  tem conta além de `has_app` da ficha do salão, e que nenhuma resposta da cliente traz
  `staff_note` ou `booked_by` (`test(db): add the rpc fixtures of spec 008`)
- [x] T047 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] Criar os cenários `supabase/tests/concurrency/scenarios/19_salon_vs_client_same_slot.sh`,
  `20_two_reception_same_slot.sh`, `21_fit_in_vs_block.sh`, `23_fit_in_vs_closing.sh`,
  `24_fit_in_vs_deactivation.sh`, `25_same_salon_request.sh`,
  `26_two_salons_same_professional.sh` e `28_create_client_same_phone.sh` (no padrão dos que
  existem; dez sessões e exatamente um vencedor, ou exatamente uma ficha, como no
  [quickstart](quickstart.md#4-disputa-de-horário-sc-002)) e somar a
  `supabase/tests/concurrency/run.sh`. **Espera T032**
- [x] T048 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] Criar `22_salon_reschedule_vs_app_booking.sh` e `27_merge_vs_booking.sh` (nunca
  fica um horário numa ficha juntada) e somar a `run.sh`. **Espera T035 e T041**
- [x] T049 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] Criar `supabase/tests/bench/measure_clients.psql`: 5.000 fichas num salão,
  200 agendamentos numa ficha; `list_salon_clients` com e sem busca abaixo de 1 s no percentil
  95, `get_salon_client` abaixo de 1,5 s, `book_appointment_by_establishment`,
  `fit_in_appointment` e `reschedule_appointment_by_establishment` abaixo de 2 s (SC-003,
  SC-004, FR-042); resultado anotado no relatório
- [x] T050 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** [P] Atualizar `supabase/README.md`: ficha sem conta, contextos
  `horelia.salon_action` e `horelia.client_merge`, os cenários 19 a 28 e o arquivo de medição
- [x] T051 **No ramo `feat/008-db-salon-booking` (F82, 07/12/2026; último commit `d22cf1ea`, 12 migrations, pgTAP 171 a 179 e disputa 22 a 32, pela numeração de `decisions.md`); entra na `main` depois do banco da 009, com o "pode enviar" do dono.** Validação completa da frente (`db reset`, `test db`, `db lint`, `generate.sh` sem
  diferença, `concurrency/run.sh`, medição) e relatório com o resumo para a revisão de
  segurança (T114)

**Checkpoint (frente A pronta)**: M1 a M9 com pgTAP verdes no local, respostas de exemplo,
disputa e medição; fica na branch até T114 e T115.

---

## Phase 2: Frente B · funções do servidor (fase 3 do plano)

> **Em 03/12/2026 (F74): T052 a T055 prontas no ramo `feat/008-functions-notices`** (`d7ff74e`,
> `88c6b75`; 129 testes das funções verdes). Não entram na `main` antes do banco da 008. Os
> textos de rascunho estão só em `templates/salon_notice_texts.ts` (sem artigo antes do nome do
> salão, como a decisão de 02/12). Esperam a frente A: a resposta de exemplo de verdade (T046)
> no lugar da escrita à mão em `testdata/`, e as chaves que a M7 grava no aviso
> (`appointment_id`, `old_starts_at`, `merge_request_id`, `completed_count`, `upcoming_count`,
> `expires_at`). O app da cliente precisa ler `merge_request_id` do push. As caixas das
> tarefas são marcadas quando o ramo entrar.

**Purpose**: os moldes de e-mail dos três avisos na `dispatch-notifications`. Começa já,
contra os contratos; só o teste de contrato espera a frente A.

**Mexe só em**: `supabase/functions/` (sem pacote novo: `deno.json` e `deno.lock` não mudam).

- [x] T052 **Na `main` em 07/12/2026 (`0904f502`, envio da 008).** [P] [US6] Criar `fn/dispatch-notifications/templates/appointment_booked_by_establishment.ts`,
  `appointment_rescheduled_by_establishment.ts` e `client_merge_request.ts` no padrão dos
  outros (`common.ts`): assunto e texto de [avisos.md](contracts/avisos.md#textos-pt-br-hora-no-fuso-do-salão-rascunho-para-o-dono-aprovar)
  (o texto final espera T006), botão "Ver no app" (os dois primeiros, para o horário) e
  "Responder no app" (o pedido, para `/merge-requests/<id>`), o link discreto de WhatsApp do
  salão; registrar em `fn/dispatch-notifications/templates/mod.ts`. Testes em
  `fn/dispatch-notifications/templates/templates_test.ts`: hora no fuso do salão, um e vários
  serviços, link certo, **nenhum recado interno, observação, motivo ou nome de quem agiu**
- [x] T053 **Na `main` em 07/12/2026 (`952a050e`, envio da 008).** [P] [US6] Em `fn/dispatch-notifications/handler_test.ts`: um item de push de cada
  tipo novo monta a mensagem só de dados com os campos de `push_data` (`appointment_id`,
  `starts_at`, `expires_at`; `merge_request_id`, `expires_at`) pelo `push/message.ts` da 006
- [x] T054 **No ramo `test/008-contract-e2e` (F92, 07/12/2026; último commit `b2e47cbf`); entra na `main` junto com o Negócios da 008 (F84).** Teste de contrato: os esquemas `zod` aceitam as respostas de
  exemplo de `claim_notification_deliveries` com os três tipos e recusam o mesmo objeto sem o
  campo obrigatório
- [x] T055 **No ramo `test/008-contract-e2e` (F92, 07/12/2026; último commit `b2e47cbf`); entra na `main` junto com o Negócios da 008 (F84).** Validar (`deno fmt --check && deno lint`, `deno check --frozen */index.ts`,
  `deno test --frozen --allow-env`) e fazer o commit
  (`feat(functions): add the salon booking e-mails`; Refs: FR-026, FR-029)

**Checkpoint (frente B pronta)**: `deno test` verde com os três moldes; o contrato passa com
as respostas da frente A.

---

## Phase 3: Frente C · Horélia Negócios (fases 4 e 5 do plano)

**Purpose**: as features `clients` e `salon_booking`, as telas NGW-20 a 27, os ajustes na
agenda (NGW-03 e 04), a seção "Clientes" e o lado do Negócios dos cenários E60 a E63. Começa
pelo domínio, pelos dados e pelos ViewModels com falsos; as telas esperam as pranchas.

**Mexe só em**: `apps/negocios/` (inclusive `integration_test/` e o bloco da frente no ARB,
nas rotas, no menu e no DI raiz).

### Base

- [x] T056 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [P] Bloco da 008 em `apps/negocios/lib/l10n/app_pt.arb` com as chaves de
  [contracts/app.md](contracts/app.md#textos-arb-pt-br-do-negócios-rascunho) e as mensagens
  de cada recusa nova; `melos run gen`
- [x] T057 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [P] Em `apps/negocios/lib/app/l10n/failure_messages.dart`, uma mensagem para cada
  código novo de T011 (FR-032), com teste. **Espera T011**
- [x] T058 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** Rotas tipadas em `apps/negocios/lib/app/router/app_router.dart` (bloco da 008):
  `/e/:establishmentId/book?client=&date=&staff=`, `/e/:establishmentId/clients?q=`,
  `/e/:establishmentId/clients/:clientId` e
  `/e/:establishmentId/appointments/:appointmentId/reschedule`, cada uma com saída sem tela
  embaixo (a agenda ou a lista de clientes); seção **"Clientes"** no menu para os três papéis
  (**Espera a 009: `SalonShell` (NGW-06) em `apps/negocios/lib/app/`**; até lá, em
  `apps/negocios/lib/app/widgets/negocios_top_bar.dart`, e o orquestrador resolve o conflito
  por rebase; o texto da Navegação no `contracts/app.md` muda para a `SalonShell` quando a 009
  for aprovada, decisão do orquestrador de 02/12/2026); DI em `negocios/clients/clients_di.dart`, `negocios/salon_booking/salon_booking_di.dart`
  e no `apps/negocios/lib/app/di/injector.dart`; testes de rota
- [x] T059 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [P] Eventos de [contracts/app.md](contracts/app.md#medição-posthog-adr-0023) em
  `apps/negocios/lib/app/observability/analytics.dart` (`salon_booking_started`,
  `salon_booking_done` com `duration_ms` para o SC-001, `salon_booking_refused`,
  `salon_reschedule_done`, `client_record_opened`, `client_note_saved`,
  `client_merge_requested`), com teste provando que nenhum leva nome, celular, recado,
  observação ou id

### Ficha: domínio e dados (servem às US1, US2, US4, US7, US8)

- [x] T060 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [P] [US4] `negocios/clients/domain/`: entidades `SalonClient`, `SalonClientRecord`,
  `ClientStats`, `ClientNote`, `MergeState`; `ClientsRepository` (interface); casos de uso
  `CreateOrFindClient` (devolve a ficha existente, com `existing`; **(P3A)** aceita a ficha
  devolvida só com o nome) e `SaveClientNote` (conflito `note_changed` com a versão nova);
  testes em `negocios-test/clients/domain/`
- [x] T061 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [P] [US4] `negocios/clients/data/`: `ClientsService`, DTOs freezed, mappers lidos
  das respostas de exemplo (T012), `SupabaseClientsRepository` por `guardSupabase`; testes
  em `negocios-test/clients/data/`

### Agenda (US1, US5)

- [x] T062 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US1] `negocios/agenda/`: `SalonAppointment` ganha `clientId`, `source`, `fitIn`,
  `bookedByName`, `staffNote`, `canReschedule`, `canOpenRecord`; `AgendaEntry` ganha
  `hasApp`, `source`, `fitIn`; mappers lidos das respostas de exemplo; testes
- [x] T063 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US1] [US5] NGW-03 (`negocios/agenda/ui/views/`): botão primário "Marcar" (abre `/book`
  com o dia e, para a profissional, ela mesma), "sem app" no cartão, marcas "Pelo salão" e
  "Encaixe" na legenda; NGW-04: "Remarcar" quando `canReschedule`, nome da cliente que leva à
  ficha quando `canOpenRecord`, origem, quem marcou, recado interno, WhatsApp também para quem
  não tem o app (FR-028); widget tests dos estados novos. **Espera T002** (vai junto da NGW-23)

### Marcar: domínio, dados e ViewModels (US1, US2, US3)

- [x] T064 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US1] `negocios/salon_booking/domain/` e `data/`: `BookingDraft`, `FitInRequest`,
  `RescheduleDraft`, `SalonBookingRepository`; caso de uso `SubmitSalonBooking` (livre ou
  encaixe; com `outside_hours`, devolve as profissionais para a confirmação e reenvia com
  `confirm = true` e o **mesmo** `request_id`); `SupabaseSalonBookingRepository`: livres pelas
  funções públicas da 005 (`get_availability_month`, `get_available_slots`,
  `get_nearest_slots`), gravação pelas novas, catálogo por **Espera a 009: `get_salon_services`
  e `get_salon_team`** (sem a 009 na base, por `get_public_place`); `request_id` pelo mesmo
  gerador do app, um por revisão; testes unitários e de mappers
- [x] T065 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US1] `SalonBookingViewModel` (passos cliente → serviços e profissional → dia e
  horário → revisão) e `FitInViewModel` em `negocios/salon_booking/ui/view_models/`, com
  `bloc_test` em todos os estados: trocar serviço ou profissional limpa o horário e recarrega;
  trocar o dia recarrega; trocar a cliente mantém o resto (regra 14); `submitting` trava tudo;
  falha mantém escolhas e recado (regra 13); `slot_unavailable` chama os 3 mais próximos;
  `agenda_conflict` com o que atrapalha ("Ocupado" para outro salão); a profissional só se vê
- [x] T066 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US2] Na criação de "Cliente nova" (ViewModel do passo da cliente): nome e celular
  obrigatórios, "outro país" pelo formato E.164 (T011), erro no campo sem perder o digitado,
  celular existente mostra "Já existe uma ficha com este celular: {name}" com "Usar esta
  ficha"; a ficha criada continua quando o horário é perdido depois (US-081, cenário 6);
  `bloc_test`

### Marcar: telas (US1, US2, US3)

- [x] T067 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US1] Conferência dos parâmetros de `/book` (regra 15): `client` (ficha viva do
  salão que a pessoa vê), `date` (`YYYY-MM-DD` no calendário do salão; ruim abre hoje),
  `staff` (ativa, e a própria quando é profissional); inválido mostra o estado com saída para
  a agenda; testes de rota e de ViewModel
- [x] T068 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US2] **NGW-20 Marcar: cliente** em `negocios/salon_booking/ui/views/`: busca nas
  fichas (esqueleto, sem resultado com "Cliente nova", sem internet), "Cliente nova",
  celular existente, enviando travado; widget tests. **Espera T002**
- [x] T069 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US1] **NGW-21 Marcar: serviços e profissional**: até 5 serviços, opção,
  adicionais, profissional ou "Sem preferência" (dona e gerência); carregando, salão sem
  serviço no ar, profissional desativada, erro; widget tests. **Espera T002**
- [x] T070 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US3] **NGW-22 Marcar: dia e horário**: livres como no app, "Encaixe" com hora livre
  (enviada como data e hora locais), confirmação "Fora da jornada de {names}. Marcar mesmo
  assim?" e "O salão não abre neste dia", conflito com a lista do que atrapalha, passado, hora
  que não existe, dia sem horário com "Encaixe" ao lado; widget tests, inclusive com o
  computador em outro fuso. **Espera T002**
- [x] T071 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US1] **NGW-23 Marcar: revisão**: cliente ("sem app"), serviços, profissionais,
  início e fim no fuso do salão ("horário de Brasília"), marcas "Encaixe" e "Fora da jornada",
  recado interno (300, "Só a equipe vê"), "Marcar"; enviando com voltar desligado e toque
  duplo sem efeito; recusas do FR-032 com o motivo; sucesso fecha e abre o horário na agenda;
  widget tests. **Espera T002**

### Ficha: ViewModels e telas (US4)

- [x] T072 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US4] `ClientsViewModel`, `ClientRecordViewModel`, `ClientNoteViewModel` e
  `EditClientViewModel` em `negocios/clients/ui/view_models/`, com `bloc_test` em todos os
  estados (lista paginada, busca a partir de 2 caracteres, vazio, sem internet; ficha da
  profissional sem os botões; `note_changed` com a versão nova ao lado do texto dela; texto
  não salvo fica no campo; ficha juntada leva à nova; conta excluída; corrigir com
  `phone_in_use`)
- [x] T073 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US4] Conferência dos parâmetros de `/clients/:clientId` e `/clients?q=` (regra 15):
  juntada abre a nova; apagada, de outro salão ou inexistente mostram "Não encontramos esta
  cliente" com saída para a lista; testes
- [x] T074 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US4] **NGW-24 Clientes** em `negocios/clients/ui/views/`: nome, celular, "Tem o
  app" ou "Sem app", última visita, selo "Pode ser a mesma cliente" (dona e gerência);
  esqueleto, vazio com "Marcar para uma cliente", busca sem resultado, sem internet com
  "Tentar de novo", fim da lista; widget tests. **Espera T003**
- [x] T075 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US4] **NGW-25 Ficha da cliente**: dados, WhatsApp do salão, desde quando, números,
  histórico paginado (cada item abre o detalhe), observação com contador de 500 e o aviso
  `clientNoteNotice`, "Marcar" (abre `/book?client=`), "Corrigir nome e celular" (sem conta,
  dona e gerência), estados da tabela de telas; widget tests. **Espera T003**

### Remarcar (US5)

- [x] T076 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US5] `SalonRescheduleViewModel` em `negocios/salon_booking/ui/view_models/`:
  profissional por serviço (os serviços fixos), livres por `get_salon_reschedule_month` e
  `get_salon_reschedule_slots` com `p_moves`, encaixe como na NGW-22; trocar a profissional de
  um serviço limpa o horário; `invalid_appointment_status` com a situação; `bloc_test`
- [x] T077 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US5] **NGW-26 Remarcar** e a conferência de `/appointments/:id/reschedule` (já
  começou, fechado ou cancelado: estado com a situação e saída para o detalhe); "Para trocar o
  serviço, cancele e marque de novo."; widget tests. **Espera T004**

### Juntar e apagar (US7, US8)

- [x] T078 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US7] `MergeViewModel` (`request_client_merge`; "aguardando a cliente até {date}",
  "a cliente não aceitou" com a data do próximo pedido; `merge_request_open`,
  `merge_request_too_soon`), com `bloc_test`
- [x] T079 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US8] `EraseClientViewModel` (`erase_salon_client`; contagem de futuros antes;
  ficha com conta só apaga a observação), com `bloc_test`
- [x] T080 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** [US7] **NGW-27 Diálogos da ficha** ("Juntar" com os números e "Nada muda até ela
  aceitar"; "Apagar dados da cliente" só para a dona, com quantos futuros serão cancelados);
  enviando travado, erro com o diálogo aberto; "Juntar" e "Apagar" fora da tela da
  profissional; widget tests. **Espera T003**

### Acessibilidade, contrato e ponta a ponta

- [x] T081 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** Testes de teclado (ordem de foco, foco visível, pular para o conteúdo), leitor de
  tela (rótulos, avisos de resultado lidos), zoom de 200% e toque 48 nas NGW-20 a 27 e nas
  mudanças da NGW-03 e 04 (FR-041); revisão com `design:accessibility-review`
- [x] T082 **No ramo `test/008-contract-e2e` (F92, 07/12/2026; último commit `b2e47cbf`); entra na `main` junto com o Negócios da 008 (F84).** Testes de contrato: os mappers de `clients`, `salon_booking` e
  `agenda` leem as respostas geradas pela frente A (T012 é substituído); diferença vira
  correção no mapper, não na resposta
- [x] T083 **No ramo `test/008-contract-e2e` (F92, `f6eef91a` e `d2fe7770`): E60 e E61 passaram no Chrome com a pilha local. No E60, a "recepção" é a dona da Bela Flor até o seed ganhar a Carla (gerência, T124).** [US1] [US3] Cenários **E60** e **E61** do Negócios no Chrome em
  `apps/negocios/integration_test/` ([quickstart](quickstart.md#5-ponta-a-ponta)): a recepção
  acha a Lívia, marca às 14h e vê na agenda, depois marca por cima e recebe "horário
  indisponível" com os mais próximos; "Cliente nova" para a Dona Cida, encaixe às 8h30 de
  sábado com a confirmação, recado interno, a agenda mostra "Encaixe" e "sem app". **Espera
  a frente A no banco local**
- [x] T084 **No ramo `test/008-contract-e2e` (F92, `157ac071` e `b2e47cbf`): o lado do Negócios de E62 e E63 passou no Chrome, cada um sozinho.** [US6] [US7] Lado do Negócios de **E62** (marca e remarca para a Lívia) e **E63**
  (pede a junção) em `apps/negocios/integration_test/`, no padrão de
  `e24_e25_agenda_live_test.dart`. **Espera T083**
- [x] T085 **No ramo `feat/008-negocios-salon-booking` (F84, 07/12/2026; último commit `6cd28070`); entra na `main` depois do banco da 008.** Validação da frente (`melos run gen`, `melos analyze`, `melos run format:check`,
  `melos run test:coverage` com 80% em `domain` e `ui`, `flutter build web`) e commits por
  peça (`feat(negocios): ...`; Refs dos FR e US)
- [x] T086 **Feita pela F107 em 15/12/2026: as listas da 009 (NGW-16 e NGW-17) só tinham Manter e Cancelar; agora cada horário tem "Remarcar", que leva à NGW-26, com testes.** [US5] **Espera a 009 e a 008 na `main`.** Conferir que as listas de horários
  atingidos da 009 (NGW-16 e NGW-17) abrem o detalhe NGW-04 com "Remarcar"; se abrirem outra
  tela, acrescentar o botão "Remarcar" que leva à NGW-26, com teste

**Checkpoint (frente C pronta)**: NGW-20 a 27 e as mudanças da agenda com testes verdes e 80%;
build web; o lado do Negócios de E60 a E63 escrito.

---

## Phase 4: Frente D · app da cliente (fase 6 do plano)

**Purpose**: a etiqueta "Marcado pelo salão", os três avisos na lista e no push, o texto da
CLI-62 e a tela nova CLI-47. Começa pelo domínio, pelos textos e pelos ViewModels com falsos e
o modo demonstração; a CLI-47 espera a prancha.

**Mexe só em**: `apps/cliente/lib/`, `apps/cliente/test/` (e o bloco da frente no ARB, nas
rotas e no DI raiz).

- [x] T087 **Feito em 03/12/2026: F80, na `main` (`d2407368`).** [P] [US6] `cliente/appointments/`: `Appointment.bookedByEstablishment` no domínio,
  DTO e mapper (`booked_by_establishment`, lido das respostas de exemplo), e no repositório de
  demonstração (`demo_appointments_repository.dart`) um horário marcado pelo salão; testes
- [x] T088 **Feito em 03/12/2026: F80, na `main` (`836620ac`); os goldens da CLI-40 mudaram com a etiqueta.** [US6] Etiqueta discreta "Marcado pelo salão" (`HTag`) no cartão da CLI-40
  (Próximos e Anteriores) e no detalhe da CLI-41; o resto do detalhe igual (cancelar,
  remarcar, lembrete, calendário, WhatsApp); widget tests com fonte 2,0 e leitor de tela
- [x] T089 **Feito em 03/12/2026: F80, na `main` (`2fa1eb29`); o `merge_request_id` é lido do `payload` e, se não vier, ao lado dos outros ids.** [P] [US6] `cliente/notifications/`: os três tipos na CLI-51 com ícone e destino
  (o horário, ou a CLI-47 por `merge_request_id` do `payload`); mapper e widget tests
- [ ] T090 [US6] `cliente/push/`: destino dos três tipos no toque da notificação (horário, ou
  `/merge-requests/:requestId`), com teste. **Espera 006-T047 e 006-T048** (segunda rodada do
  app da 006, para as duas specs não mexerem ao mesmo tempo em `cliente/push/`)
- [x] T091 **Feito em 03/12/2026: F80, na `main` (`07791f96`).** [P] [US6] Texto da descrição de "Confirmações e lembretes" na CLI-62, citando
  "horários marcados ou mudados pelo salão"; teste de texto
- [x] T092 **Feito em 03/12/2026: F80, na `main` (`07ac507f`).** [P] [US7] `cliente/salon_merge/` (feature nova pequena, com
  `tools/create_feature.sh cliente salon_merge`): `MergeRequest`, `MergeRequestRepository`,
  service e DTO de `get_merge_request` e `answer_merge_request`, repositório de demonstração;
  testes de domínio e mapper
- [x] T093 **Feito em 03/12/2026: F80, na `main` (`e9f7b167`).** [US7] `MergeRequestViewModel` com `bloc_test`: carregando, pendente, enviando
  (travado), aceito, recusado, vencido, já respondido em outro aparelho
  (`merge_request_answered`), não encontrado, sem internet, `account_deleted`; a escolha não se
  perde na falha
- [x] T094 **Feito em 03/12/2026: F80, na `main` (`d39ac734`), com as diferenças da prancha anotadas abaixo.** [US7] **CLI-47 Juntar histórico** (`MergeRequestView`): nome do salão, "{visits} e
  {upcoming}", "Você decide até {date}" no fuso do salão, "Aceitar" e "Agora não", o que
  acontece depois do aceite; widget tests com fonte 2,0, leitor de tela e toque 48. **Espera
  T005**
- [x] T095 **Feito em 03/12/2026: F80, na `main` (`5c8ad5dc`).** [US7] Rota tipada `/merge-requests/:requestId` (também por push e e-mail) em
  `apps/cliente/lib/app/`: aberta sem conta convida a entrar e volta para ela sem telas de
  login na pilha (regra 16); sem tela embaixo, saída para Início (regra 15); DI; testes de rota
- [x] T096 **Feito em 03/12/2026: F80, na `main` (`d39ac734`).** [P] Bloco da 008 em `apps/cliente/lib/l10n/app_pt.arb`: `appointmentBySalon`,
  `mergeRequestTitle`, `mergeRequestBody`, `mergeRequestDeadline`, `mergeRequestAccept`,
  `mergeRequestDecline`, `mergeRequestAccepted`, `mergeRequestExpired`,
  `mergeRequestAnswered` e as mensagens das recusas da junção; `melos run gen`
- [x] T097 **Feito em 03/12/2026: F80, na `main` (`e9f7b167`).** [P] [US7] Evento `merge_request_answered` (`accepted`) sem dado pessoal, com teste
- [x] T098 **No ramo `test/008-contract-e2e` (F92, 07/12/2026; último commit `b2e47cbf`); entra na `main` junto com o Negócios da 008 (F84).** Testes de contrato: os mappers de `appointments`,
  `notifications` e `salon_merge` leem as respostas geradas pela frente A
- [x] T099 **Feito em 03/12/2026: F80: gen, analyze e format limpos, cliente 2.901 testes; o build do Android é provado pelo CI.** Validação da frente (`melos run gen`, `melos analyze`, `melos run format:check`,
  `melos run test:coverage` com 80%, build `stg` e web) e commits por peça
  (`feat(cliente): ...`; Refs dos FR e US)

> **Em 03/12/2026 (F80):** frente D na `main`, menos a T090 (espera a segunda rodada do app da
> 006) e a T098 (espera o banco). O app aceita o detalhe de `client_overlap` como id ou como
> objeto (`add1ffb5`). Diferenças da prancha da CLI-47: sem logo nem endereço do salão e sem a data
> da resposta (o contrato de `get_merge_request` não traz); a frente A soma `answered_at`, o
> logo e o endereço à resposta, e o app passa a mostrar na T098. Frases sem artigo antes do
> nome do salão. Pedido cancelado ou sem valor: "Este pedido não vale mais. Nada mudou no seu
> histórico. Se quiser juntar, fale com o salão."

**Checkpoint (frente D pronta)**: etiqueta, avisos, push e CLI-47 com testes verdes e 80%.

---

## Phase 5: Frente E · ponta a ponta do lado da cliente

**Purpose**: o lado da cliente de E62 e E63 (Patrol) e o roteiro do E2E. **Espera a frente A
no banco local e T087 a T095** para rodar; o código pode ser escrito antes.

**Mexe só em**: `apps/cliente/integration_test/`, `tools/e2e/`.

- [ ] T100 **Escrito no ramo `test/008-contract-e2e` (F92, `4c4fdcfc`) e compilando; falta rodar no emulador Android (sem `/dev/kvm` na nuvem): pelo `e2e.yml` ou na bancada.** [US6] **E62** em `apps/cliente/integration_test/agenda/e62_booked_by_salon_test.dart`:
  o salão marca e remarca para a Lívia (pelo `tools/e2e/bridge.dart` ou pelo lado do Negócios
  de T084); o app mostra "Marcado pelo salão" e o horário novo em até 5 s, e os avisos chegam
  na lista (SC-005)
- [ ] T101 **Escrito no ramo `test/008-contract-e2e` (F92, `4c4fdcfc`) e compilando; falta rodar no emulador Android (sem `/dev/kvm` na nuvem): pelo `e2e.yml` ou na bancada.** [US7] **E63** em `apps/cliente/integration_test/agenda/e63_merge_request_test.dart`:
  a recepção pede a junção; a cliente abre a CLI-47 pelo aviso, aceita, e os horários da ficha
  sem conta aparecem em Agendamentos
- [ ] T102 **Escrito no ramo `test/008-contract-e2e` (F92, `c7f6fd4e`) e compilando; falta rodar no emulador Android (sem `/dev/kvm` na nuvem): pelo `e2e.yml` ou na bancada.** `tools/e2e/run.sh` e `tools/e2e/bridge.dart` (o que E62 e E63 precisam, só na pilha
  local) e `apps/cliente/integration_test/README.md` com E60 a E63; `bash tools/e2e/run.sh E6`
  roda os quatro

> **Em 07/12/2026 (F92):** contrato e ponta a ponta da 008 no ramo `test/008-contract-e2e`. Ficaram
> quatro tarefas pequenas para depois:

- [x] T123 **Feito pela F93 (migration `20261205120900`); na nuvem desde 15/12/2026 com o banco da 010.** **Em andamento: F93, ramo `fix/010-db-follow-ups`, migration `20261205120900` (vai para a `main` junto com o banco da 010).** `list_my_notifications` devolve `merge_request_id`
  no `payload` de `client_merge_request`, como diz o contrato (`rpc-cliente.md`, "Avisos novos
  na lista do app"); hoje não devolve, e o aviso na lista não abre a CLI-47. Migration nova
  (`20261204121200`), com pgTAP. No `generate.psql`, a captura de `claim_notification_deliveries`
  com os avisos do salão (hoje só no `testdata/capture_salon_notices.sh` da função) e respostas
  de exemplo com encaixe, cliente sem app e horário aberto com `client_id`; `generate.sh`
  inteiro (as respostas de `get_my_appointment*` e `list_my_appointments` estão sem
  `booked_by_establishment`). Muda o banco da 008 depois da revisão: precisa de nova
  conferência antes do "pode enviar"
- [ ] T124 Opcional, depois da integração: a Carla (gerência, o papel da recepção na spec 008)
  com login de teste na Bela Flor, e o E60 com ela em vez da dona. A permissão da gerência para
  marcar já é provada no pgTAP `174_salon_booking`
- [x] T125 [US7] App da cliente: a CLI-47 mostra o logo, o endereço e a data da resposta que
  `get_merge_request` já devolve, como na prancha aprovada (diferença anotada na T094); widget
  tests. Depois da T123. **Feita (F96, `ef50e5dd` e `d55c865f`, na `main` em 08/12/2026):** logo
  ou iniciais, "bairro · cidade" e "Você aceitou/não aceitou este pedido em {dia}" no fuso do
  salão. A rua e o número, as iniciais e a cor do salão da prancha entram com a frente F97
  (`address_line`, `initials` e `accent_color` em `get_merge_request`)
- [x] T126 **Feito pela F103 em 15/12/2026 (`agenda_link_after_detail_test.dart`); na `main`.** Negócios: a agenda aberta por link logo depois do detalhe de um horário fica no dia
  anterior (achado da F92 no E62). Reproduzir; se for defeito, corrigir com teste (regra 15)

**Checkpoint (frente E pronta)**: E60 a E63 verdes na pilha local.

---

## Phase 6: Frente F · documentos

**Purpose**: as mudanças de texto na spec 005 e as correções nas outras specs e documentos que
o plano lista ([plano](plan.md#passagens-da-spec-005-que-esta-spec-substitui)). Começa depois
de T001; não espera código.

**Mexe só em**: `specs/005-agenda-e-agendamento/`, `specs/006-push-e-preferencias/spec.md`,
`specs/009-negocios-catalogo-e-equipe/spec.md`, `specs/010-negocios-acesso-e-publicacao/spec.md`,
`docs/architecture/ARCHITECTURE.md`, `docs/product/decisions.md`.

- [x] T103 **Feito em 03/12/2026: F75, na `main` (`a44700f1`).** [P] Aplicar em `specs/005-agenda-e-agendamento/spec.md` as seis passagens do plano,
  com o texto exato de lá: premissa "O salão não remarca no MVP", "Fora do escopo", FR-020,
  FR-052 (a linha do "(novo)" e a linha nova da remarcação pelo salão), nota na Q7 e nota na
  Q1 (`docs(specs): point spec 005 to the salon booking of spec 008`)
- [x] T104 **Feito em 03/12/2026: F75, na `main` (`7a691d01`).** [P] Em `specs/005-agenda-e-agendamento/contracts/avisos-e-tarefas.md`, os três
  tipos novos e a regra "quem faz não recebe"; em `contracts/rpc-salao.md`, as chaves novas
  da agenda e do detalhe ([rpc-salao.md](contracts/rpc-salao.md#leituras-da-005-que-mudam-m3-m6))
- [x] T105 **Feito em 03/12/2026: F75, na `main` (`0adf86f7` e `8be96f04`).** [P] Em `specs/006-push-e-preferencias/spec.md`, a descrição da CLI-62 cita os
  horários marcados ou mudados pelo salão; em `specs/009-negocios-catalogo-e-equipe/spec.md`,
  "Dependências": a 008 trouxe a remarcação e a lista ganha "Remarcar" levando à NGW-26 (T086);
  em `specs/010-negocios-acesso-e-publicacao/spec.md`, premissas: resolvido, não há papel de
  recepção separado
- [x] T106 **Feito em 03/12/2026: F75, na `main` (`d1bc2567`).** [P] Em `docs/architecture/ARCHITECTURE.md`: a matriz da seção 5 (a profissional vê
  as fichas das clientes dela com histórico e observação; encaixe e remarcar pelo salão na
  spec 008) e o modelo de dados (ficha com ou sem conta, `client_notes`,
  `client_merge_requests`, colunas novas de `appointments`)
- [x] T107 **Feito em 03/12/2026: F75, texto em `texto-para-o-orquestrador.md` (`e25a3aaa`), aplicado pelo orquestrador no `decisions.md`.** [P] Em `docs/product/decisions.md`: a linha AGP (encaixe é marcar fora das regras
  públicas, nunca por cima), as 8 respostas de 02/12/2026 e as respostas P1 a P3
  **(texto conforme T001)**
- [x] T108 **Feito em 03/12/2026: F75, texto em `texto-para-o-orquestrador.md`, aplicado no `CLAUDE.md` (seção 2), no `ROADMAP.md` e no `WORKFLOW.md` 4.5; o bloco de comandos da seção 5 do `CLAUDE.md` entra com T047 a T049.** Relatório ao orquestrador com o texto pronto para os arquivos dele: `CLAUDE.md`
  (seção 2, estado da 008; seção 5, cenários 19 a 28 e `measure_clients.psql`),
  `docs/ROADMAP.md` (Fase 4: encaixe e ficha apontam para a 008), `docs/engineering/WORKFLOW.md`
  4.5 (os casos da 008, do [R20](research.md#r20-testes-e-casos-de-borda-de-fluxo-workflow-45-por-ação))

**Checkpoint (frente F pronta)**: specs e documentos de fora da pasta em dia; texto do
orquestrador entregue.

---

## Phase 7: Integração, segurança, nuvem e QA (fases 7 e 8 do plano)

**Purpose**: levar as frentes para a `main` numa ordem segura, revisar a segurança antes do
banco ir para a nuvem e provar na nuvem com o dono. Tarefas do orquestrador e do dono.

- [ ] T109 Orquestrador: integrar a frente 0 (T011, T012) logo que pronta (o `horelia_core`
  e as respostas à mão não chamam nada da nuvem) e a frente F que só descreve (T103 a T107)
  quando o plano estiver aprovado
- [x] T110 **Cumprida em 07/12/2026: o banco da 008 subiu sozinho e o Negócios, as funções e o app só no envio seguinte.** Orquestrador: as frentes B, C, D e E **não** entram na `main` antes do banco da 008
  estar na nuvem: o Negócios e o app chamariam funções que ainda não existem, e a
  `dispatch-notifications` receberia tipos que o banco ainda não cria. Até lá, elas testam
  contra a branch da frente A trazida pelo orquestrador
- [x] T111 **Conferida em 07/12/2026: as cinco funções que a 009 e a 008 recriam (`account_data_export`, `affected_appointments`, `appointment_flags`, `book_appointment_at`, `flagged_appointments_at`) só ganharam o que a 008 pede; nada da 009 se perdeu.** Orquestrador: na integração, conferir que nenhuma função recriada pela 008 perdeu o
  que a 009 pôs nela (`appointment_flags`, `account_data_export`), comparando com a última
  migration aplicada (plano, "O que é compartilhado")
- [ ] T112 Orquestrador: depois de T110, rodar a verificação completa de cada frente na `main`
  rebaseada (WORKFLOW 2.7)
- [ ] T113 Orquestrador: conferir com a frente F que as tarefas marcadas (P1A, P2A, P3A)
  bateram com a resposta do dono em T001
- [x] T114 **Feito em 07/12/2026: F89, "pode enviar" (`498fb7d0`) e reconferência com "pode enviar" (`a4c46b54`), no ramo `docs/008-db-security-review`; B1 a B5 corrigidos pela F82.** **Revisão de segurança independente** (uma frente nova, só de leitura, sem ver as
  conclusões das frentes): `/security-review` e `anthropic-skills:supabase-security` sobre M1
  a M9, a function e as chamadas dos dois apps: as duas tabelas novas sem política e sem GRANT;
  `staff_note` e `booked_by` fora do `select` da API; `search_path`, `revoke` e papel em cada
  função; **nenhum caminho do Negócios revela se alguém tem conta** (SC-006); a profissional
  só vê o que a escolha 4 permite; contextos `horelia.salon_action` e `horelia.client_merge`
  ligados só pelas funções; exclusão e apagamento sem sobra (SC-008); `account_deleted` na
  junção; nada pessoal em PostHog, Sentry, aviso ou sinal. Cada achado volta para a frente dona
  do arquivo e é corrigido antes de T115
- [x] T115 **Feito: "pode enviar o banco da 008" do dono em 07/12/2026.** **Espera o dono, e o banco da 009 na nuvem.** O orquestrador manda ao dono o resumo
  da frente A (T051) e da revisão T114 e espera o **"pode enviar o banco da 008"**: o push da
  frente A na `main` aplica as migrations na nuvem, e migration aplicada não se edita
- [x] T116 **O dono conferiu no SQL Editor em 15/12/2026 (12 migrations); a `dispatch-notifications` espera o token do CI.** **CI em 07/12/2026 (rodada 47947026617): as 12 migrations da 008 aplicadas; a `dispatch-notifications` não publicou (token do CI sem `edge_functions_write`); falta o dono conferir no painel.** Depois do push na `main`: CI verde com as migrations aplicadas; o dono confere no
  painel do Supabase que as nove entraram ([quickstart](quickstart.md#7-na-nuvem-staging))
- [ ] T117 **Espera T006 e T116.** Integrar, uma frente por vez e com a verificação completa
  local antes de cada push (WORKFLOW 2.7): B (function publicada), C (Negócios publicado na
  web), D, E
- [ ] T118 Orquestrador: rodar o `e2e.yml` (E60 a E63 e a regressão da 005 a 007 e da 009)
  contra a pilha local do runner
- [ ] T119 **Espera o dono.** Roteiro na nuvem ([quickstart](quickstart.md#7-na-nuvem-staging)):
  passos 1 a 4 da seção 6 no Negócios publicado; com o app `stg` no Android, marcar e
  remarcar para a conta de teste (push com o app fechado, se o canal da 006 estiver ligado;
  e-mail com "Ver no app"); junção com a conta de teste pela CLI-47; anotar na tabela de
  `docs/engineering/bancada-no-celular.md`; o que falhar volta como tarefa nova
- [ ] T120 **Espera o dono e T007.** QA com a recepção de um salão do beta: marcar para quem já
  tem ficha em menos de 45 s e para uma cliente nova sem app em menos de 75 s, no computador e
  no celular (SC-001, com o `duration_ms` de `salon_booking_done`); só depois do advogado
  (T007) a ficha sem conta abre para salões reais
- [ ] T121 Orquestrador: aplicar o texto de T108 nos arquivos dele, marcar as tarefas feitas
  neste arquivo e atualizar o `docs/engineering/ORQUESTRADOR.md`
- [ ] T122 Nas quatro primeiras semanas de cada salão do beta: conferência semanal do SC-009
  (90% dos atendimentos como agendamento com cliente, não bloqueio com recado) e do SC-010
  (zero horários diferentes entre a agenda do salão e os Agendamentos das clientes, pelo
  `agenda_consistency_report` da 005)

**Checkpoint**: marcar, encaixar, remarcar e a ficha na nuvem, provados com o dono e com uma
recepção do beta.

---

## Frentes de implementação

As frentes correm ao mesmo tempo, cada uma na sua branch e worktree, sem arquivo em comum
(WORKFLOW 2.7). O orquestrador integra na ordem de T109 a T117.

| Frente | Tarefas | Mexe em | Precisa antes de começar | Prova que está pronta |
|---|---|---|---|---|
| **0 · contratos** | T011, T012 | `packages/horelia_core/`, `supabase/tests/fixtures/rpc/` (só arquivos novos) | T001 | `melos analyze` e `melos test` no `horelia_core`; as respostas à mão batem com os contratos |
| **A · banco** | T013 a T051 | `supabase/migrations/`, `supabase/tests/database/`, `supabase/tests/fixtures/`, `supabase/tests/concurrency/`, `supabase/tests/bench/`, `supabase/seed.sql`, `supabase/README.md` | T001, T009 (base com o banco da 009); nada de design | `db reset`, `test db` (170 a 178 e os ampliados), `db lint`, `generate.sh` sem diferença, `concurrency/run.sh` (19 a 28), `measure_clients.psql` nas metas |
| **B · funções** | T052 a T055 | `supabase/functions/` | T001; T046 só para o contrato (T054) | `deno fmt`, `lint`, `check` e `test` verdes |
| **C · Negócios** | T056 a T086 | `apps/negocios/` (inclusive `integration_test/`) | T001; T011 integrada para T057; T002 a T004 para as telas; T046 para o contrato; a frente A no local para E60 a E63; a 009 para T058, T064 e T086 | `melos analyze`, `format:check`, `test:coverage` (80%), `flutter build web`; E60 e E61 verdes |
| **D · app da cliente** | T087 a T099 | `apps/cliente/lib/`, `apps/cliente/test/` | T001; T005 para a CLI-47; 006-T047 e 006-T048 para o push (T090); T046 para o contrato | `melos analyze`, `format:check`, `test:coverage` (80%), build `stg` e web |
| **E · ponta a ponta da cliente** | T100 a T102 | `apps/cliente/integration_test/`, `tools/e2e/` | T001; para rodar, a frente A no local, T084 e T087 a T095 | `bash tools/e2e/run.sh E6` verde |
| **F · documentos** | T103 a T108 | `specs/005-*/`, `specs/006-*/spec.md`, `specs/009-*/spec.md`, `specs/010-*/spec.md`, `docs/architecture/ARCHITECTURE.md`, `docs/product/decisions.md` | T001 | revisão de texto contra o plano; links conferidos |

**Ordem de integração**: 0 → F (texto) → A (só depois de T114 e T115, e do banco da 009 na
nuvem) → B → C → D → E. **Podem começar logo depois de T001**: 0, B, C (domínio, dados,
ViewModels com falsos), D (domínio, textos, ViewModels, CLI-47 sem a tela), F. **A frente A**
começa com a base de T009. **Esperam**: as telas (pranchas T002 a T005), o push da cliente
(segunda rodada do app da 006), a seção no menu e o catálogo (a 009).

A fase 0 (T001 a T010) e a fase 7 (T109 a T122) são do orquestrador e do dono.

## O que precisa do dono, e quando

1. **Antes de tudo** (T001): aprovar o plano e responder P1 a P3.
2. **Já, sem travar o início** (T002 a T005): as pranchas NGW-20 a 27 e CLI-47. Cada uma trava
   só a tela dela.
3. **Antes de os apps irem para a `main`** (T006, trava T117): os textos dos avisos e do aviso da
   observação.
4. **Para o banco ir para a nuvem** (T115): primeiro o "pode enviar" do banco da 009; depois o
   "pode enviar o banco da 008", lendo o resumo da frente A e da revisão de segurança (T114).
5. **Na nuvem** (T119): o roteiro com o Negócios publicado e o app `stg`.
6. **Antes dos salões reais** (T007, T120): o advogado e o QA com uma recepção do beta.

## Onde cada história fica pronta

| História | Banco | Funções | Negócios | App da cliente e E2E | Fase 7 | Teste independente |
|---|---|---|---|---|---|---|
| US1 (US-080) marcar | T017, T029, T030 | | T062 a T065, T067, T069, T071, T083 | | T118, T120 | `173`; cenários 19, 20, 25; E60 |
| US2 (US-081) cliente nova | T016, T018, T020, T021, T024 | | T060, T061, T066, T068 | | T120 | `170`, `171`; cenário 28 |
| US3 (US-082) encaixe | T029, T031 | | T064, T065, T070, T083 | | T118 | `174`; cenários 21, 23, 24, 26; E61 |
| US4 (US-084) ficha | T024 a T027 | | T060, T061, T072 a T075 | | T119 | `171`, `172`, `070`; roteiro, passo 1 |
| US5 (US-083) remarcar | T017, T033, T034 | | T063, T076, T077, T086 | | T119 | `175`; cenário 22; roteiro, passo 3 |
| US6 (US-085) a cliente vê | T020, T036, T037 | T052 a T054 | T084 | T087 a T091, T100 | T118, T119 | `176`; E62 |
| US7 (US-086) junção | T039, T040 | T052 | T078, T080, T084 | T092 a T097, T101 | T119 | `178`; cenário 27; E63 |
| US8 (US-087) apagar e exclusão | T042, T043 | | T079, T080 | | T119 | `177`; roteiro, passos 7 e 8 |

---

## Dependencies & Execution Order

### Entre fases e frentes

- **Fase 0**: T001 antes de tudo; T002 a T007 esperam o dono e só travam as tarefas citadas;
  T008 a qualquer momento; T009 espera o banco da 009 pronto; T010 antes de abrir as frentes.
- **Frente 0** depois de T001; integrada antes de C e D trocarem os falsos pelos mappers.
- **Frente A** depois de T001 e T009. M1 → M2 → M3 → M4 → M5 → M6 → M7 → M8 → M9, nessa ordem
  (M2 usa os tipos da M1; M3 protege as leituras antes de existir ficha sem conta; M4 lê o que
  a M3 recriou; M5 usa as fichas; M6 usa o núcleo da M5; M7 avisa sobre M5 e M6; M8 usa o aviso
  da M7 e as tabelas da M4; M9 lê fichas e pedidos). T045 e T049 depois de M5; T047 depois de
  M5; T048 depois de M6 e M8; T046 depois de M9; T050 e T051 no fim. **Primeira entrega
  usável** (plano): M1 a M5.
- **Frente B** começa já; T054 espera T046.
- **Frente C** começa já por T056, T059, T060, T061, T062, T064 a T066, T072, T076, T078, T079,
  com falsos; T057 espera T011; T058 espera a `SalonShell` da 009 (ou usa a barra de hoje);
  T063, T068 a T071 esperam T002; T074, T075 e T080 esperam T003; T077 espera T004; T082 espera
  T046; T083 espera a frente A no banco local; T084 espera T083; T085 no fim; T086 espera a 009
  e a 008 na `main`.
- **Frente D** começa já por T087, T089, T091 a T093, T096, T097; T090 espera 006-T047 e
  006-T048; T094 espera T005; T098 espera T046; T099 no fim.
- **Frente E** escreve já; roda depois da frente A no local, de T084 e de T087 a T095.
- **Frente F** começa depois de T001; T108 no fim.
- **Fase 7**: T109 a qualquer momento depois de T001; T114 depois das frentes A a E prontas;
  T115 depois de T114 e do banco da 009 na nuvem; T116 depois de T115; T117 depois de T116 e
  T006; T118 depois de T117; T119 e T120 depois de T117 (T120 também de T007); T121 no fim;
  T122 nas quatro primeiras semanas de cada salão.

### Dentro de cada migration

- A migration e o pgTAP dela entram no mesmo commit; os testes [P] podem ser escritos ao mesmo
  tempo que o SQL, mas o commit espera todos.
- As tarefas de uma mesma migration (por exemplo T016 e T017) mexem no mesmo arquivo: não são
  paralelas entre si.

## Parallel Opportunities

- Logo depois de T001: frente 0 (T011, T012), B (T052, T053), C (T056, T059, T060, T061,
  T062), D (T087, T089, T091, T092, T096) e F (T103 a T107) ao mesmo tempo; A depois de T009.
- Na frente A, os testes [P] de cada migration ao lado do SQL; T045, T047, T049 e T050 juntos.
- Na frente C, ficha (T060, T061, T072) e marcar (T064, T065) ao mesmo tempo.
- Na frente D, T087, T089, T091, T092 e T096 juntos.

## Parallel Example: começo da spec

```bash
# Frente 0 (branch feat/008-contratos):
Task: "T011 ConflictCodes e outro país", "T012 respostas à mão"

# Frente A (branch feat/008-banco, a partir de base/008-impl):
Task: "T013 M1 tipos", "T014 000_foundation"

# Frente B (branch feat/008-funcoes):
Task: "T052 três moldes", "T053 handler_test"

# Frente C (branch feat/008-negocios):
Task: "T056 ARB", "T060 domínio da ficha", "T064 domínio de marcar"

# Frente D (branch feat/008-app-cliente):
Task: "T087 bookedByEstablishment", "T092 salon_merge", "T096 ARB"

# Frente F (branch docs/008-docs):
Task: "T103 spec 005", "T106 ARCHITECTURE", "T107 decisions"
```

---

## Implementation Strategy

### Primeira entrega: marcar pelo salão para quem já é cliente

1. T001, T009, frente 0 e a frente A até M5 (T013 a T032); a frente C até T071 (com as
   pranchas T002).
2. Em local, a recepção marca e encaixa para a Lívia e para a Dona Cida (E60, E61). **Parar e
   validar** com o orquestrador (o plano chama de primeira entrega usável).

### Depois

3. M6 a M9 e o resto da frente C (ficha, remarcar, juntar, apagar), a D, a E e a F.
4. T114 e T115: o banco na nuvem depois dos dois "pode enviar" (009 e 008); depois as frentes
   (T117).
5. T118 a T120: E2E, roteiro na nuvem e QA com a recepção.
6. T121 e T122: documentos do orquestrador e a conferência semanal do beta.

---

## Casos da WORKFLOW 4.5 por ação

"tarefa" = onde o teste está; "n/a" = não se aplica (motivo nas notas).

| Ação (tela) | Voltar durante | Toque duplo | Controles | Falha | Trocar escolha | Por link | Parâmetro ruim | Convidada | Disputa | Fuso |
|---|---|---|---|---|---|---|---|---|---|---|
| "Marcar" (NGW-23) | T065, T071 | T065, T071, T030 | T065, T071 | T065, T071 | T065 | T067, E60 | T067 | n/a¹ | T047, T048, T030 | T071, T031 |
| Encaixe (NGW-22) | T065, T070 | T064, T065 | T065, T070 | T065 | T065 | T067 | T067, T031 | n/a¹ | T047 (21, 23, 24, 26) | T070, T031 |
| "Cliente nova" (NGW-20) | T066, T068 | T066, T025 | T066, T068 | T066 | n/a² | T067 | T067 | n/a¹ | T047 (28) | n/a³ |
| "Remarcar" (NGW-26) | T076, T077 | T076, T034 | T076, T077 | T076 | T076 | T077 | T077, T034 | n/a¹ | T048 (22) | T077, T034 |
| salvar observação (NGW-25) | T072, T075 | T072 | T072, T075 | T072 | n/a² | T073 | T073 | n/a¹ | T026 (`note_changed`) | n/a³ |
| corrigir nome e celular (NGW-25) | T072 | T072 | T072 | T072 | n/a² | T073 | T073, T025 | n/a¹ | T047 (28) | n/a³ |
| "Juntar" (NGW-27) | T078, T080 | T078, T040 | T080 | T078, T080 | n/a² | T073 | T073, T040 | n/a¹ | T048 (27) | T078 (data do próximo pedido no fuso do salão) |
| "Apagar dados" (NGW-27) | T079, T080 | T079, T043 | T080 | T079, T080 | n/a² | T073 | T073, T043 | n/a¹ | n/a⁴ | n/a³ |
| aceitar ou recusar a junção (CLI-47) | T093, T094 | T093, T040 | T093, T094 | T093 | n/a² | T095, E63 | T093 (vencido, respondido, não encontrado) | T095 | T048 (27) | T094 (prazo no fuso do salão) |
| tocar no aviso (CLI-51, push) | n/a⁵ | T089, T090 | n/a⁵ | T089 | n/a² | T090, T095 | T089 (horário cancelado ou pedido vencido abre o estado certo) | T095 | n/a⁴ | T090 |
| etiqueta "Marcado pelo salão" (CLI-40, 41) | n/a⁵ | n/a⁵ | n/a⁵ | n/a⁶ | n/a² | n/a⁶ | n/a⁶ | n/a⁶ | n/a⁴ | n/a³ |

Notas: ¹ o Negócios só tem equipe logada, não há convidada; ² a ação não depende de uma escolha
anterior; ³ nada nela depende de dia ou hora; ⁴ não há disputa por um recurso único além das
listadas; ⁵ ação instantânea ou só leitura; ⁶ a etiqueta vive no cartão e no detalhe, que já
têm esses testes na 005.

## Cobertura dos requisitos

Cada FR e cada SC da spec tem pelo menos uma tarefa.

| Requisito | Tarefas |
|---|---|
| FR-001 | T029, T030, T058, T063 a T065, T067 a T071 |
| FR-002 | T029, T030, T064 |
| FR-003 | T013, T017, T029, T030, T062, T063 |
| FR-004 | T017, T029, T030, T037, T071 |
| FR-005 | T017, T029, T030, T047, T064, T065 |
| FR-006 | T016, T018, T024, T025, T047, T060, T066, T068 |
| FR-007 | T029, T031, T070 |
| FR-008 | T020, T029, T031, T063, T070 |
| FR-009 | T029, T031, T070 |
| FR-010 | T017, T029, T031, T033, T047, T048 |
| FR-011 | T033, T034, T076, T077 |
| FR-012 | T017, T033, T034, T076 |
| FR-013 | T030, T034, T063 |
| FR-014 | T033, T034, T103 |
| FR-015 | T024, T025, T049, T072, T074 |
| FR-016 | T024, T025, T072, T075 |
| FR-017 | T024, T026, T072, T075 |
| FR-018 | T016, T024, T025, T072, T075 |
| FR-019 | T024, T025, T072, T080 |
| FR-020 | T016, T024, T075 |
| FR-021 | T042, T043, T079, T080 |
| FR-022 | T024, T025, T046, T114 |
| FR-023 | T024, T039, T040, T074, T078 |
| FR-024 | T013, T024, T039, T040, T080, T092 a T095 |
| FR-025 | T020, T087, T088 |
| FR-026 | T013, T036, T037, T052, T053, T089 a T091 |
| FR-027 | T020, T033, T036, T037 |
| FR-028 | T020, T021, T037, T063 |
| FR-029 | T036, T037 |
| FR-030 | T020, T021, T022, T039, T040, T043, T100 |
| FR-031 | T016, T024, T025, T026, T029, T030, T034, T039 |
| FR-032 | T011, T057, T065, T071 |
| FR-033 | T065 a T080, T093 a T095 (casos da 4.5) |
| FR-034 | T024, T027, T114 |
| FR-035 | T017, T019, T024, T027, T114 |
| FR-036 | T029, T030, T033 |
| FR-037 | T059, T097, T114 |
| FR-038 | T042, T043 |
| FR-039 | T042, T043 |
| FR-040 | T007, T056, T075 |
| FR-041 | T081, T088, T094 |
| FR-042 | T049 |
| SC-001 | T059, T120 |
| SC-002 | T047, T048 |
| SC-003 | T049 |
| SC-004 | T049 |
| SC-005 | T020, T100, T118 |
| SC-006 | T025, T027, T046, T114 |
| SC-007 | T025, T030, T034 |
| SC-008 | T043, T114 |
| SC-009 | T122 |
| SC-010 | T122 |

## Achados do analyze

Saída do `/speckit-analyze` sobre spec, plano, research, data-model, contratos e tarefas
(02/12/2026). O que cabia dentro de `specs/008-negocios-agendar-e-clientes/` e era só número ou
referência já foi corrigido; o resto vai ao orquestrador. Cobertura: os 42 FR e os 10 SC têm
pelo menos uma tarefa (SC-001, SC-009 e SC-010 são medidos com pessoas e no beta: T120, T122);
toda tarefa serve a uma história, a uma regra da constitution ou a um portão do dono; nenhum
conflito com a constitution (princípios I a IX conferidos); nenhum marcador pendente.

| ID | Gravidade | Onde | Achado | Como ficou | O que muda fora daqui |
|---|---|---|---|---|---|
| A1 | alta | plano, quickstart, research e contratos contra os planos da 009 e da 010 | a 008 usava pgTAP `160` a `168`, cenários `16` a `25` e E50 a E53; a 009 usa `160` a `169`, `16` a `18` e E50 a E53, e a 010 usa `180` a `189` e E50 a E55: arquivos com o mesmo número | renumerado nesta pasta: pgTAP **170 a 178**, cenários **19 a 28**, ponta a ponta **E60 a E63** | resolvido pelo orquestrador (02/12/2026): faixas fixas por spec (T010) |
| A2 | média | plano (Status: "o texto segue a recomendação de cada uma, marcada resposta P1") | nenhuma passada do plano, do data-model ou dos contratos traz a marca "resposta P1"; conferido na 005 (`20261126120500`): o limite do app conta os horários futuros da conta sem olhar a origem, então P1A já vale sem mudar código | T030 prova P1A e diz o que mudaria com P1B; linha 20 em "Decisões técnicas tomadas" do plano | nenhum |
| A3 | média | plano, frentes C e E, e Project Structure | o plano punha o E2E na frente E (`apps/cliente/integration_test/`), mas E60, E61 e o lado do salão de E62 e E63 rodam no Negócios, cujos testes ficam em `apps/negocios/integration_test/` (como `e24_e25_agenda_live_test.dart`), pasta da frente C; e o `supabase/README.md` estava na frente E, mas é pasta da frente A | corrigido no plano (só caminho e dono): Negócios na frente C (T083, T084), lado da cliente na E (T100 a T102), README na A (T050) | nenhum |
| A4 | média | `contracts/app.md` (Navegação) contra o plano da 009 | a 008 põe "Clientes" na `NegociosTopBar`; a 009 cria a casca `SalonShell` (NGW-06) com o menu, e diz que a 008 acrescenta "Clientes" nela | T058 espera a `SalonShell` e, sem ela, usa a barra de hoje (nota na T058) | o texto do `contracts/app.md` muda quando a 009 for aprovada (orquestrador) |
| A5 | média | spec, FR-030 | "juntar e apagar DEVEM aparecer ... em até 5 s", mas o plano e o data-model não dizem que a junção e o apagamento mandam o sinal ao vivo | T039, T040 e T043 passam a exigir e provar o sinal; linhas no data-model (M8 e M9) | nenhum |
| A6 | média | plano ("O que é compartilhado") contra as migrations 3 e 6 da 009 | a 009 recria `private.appointment_flags` e `private.account_data_export` (e `get_account_deletion_summary`); a 008 recria as duas primeiras depois | T020 e T042 partem do corpo da 009 (Espera a 009); T111 confere na integração | nenhum |
| A7 | baixa | spec, Edge Cases ("Muitas fichas") | citava SC-004 para a busca com 5.000 fichas; a meta da busca é o SC-003 | corrigido na spec (só referência) | nenhum |
| A8 | baixa | spec FR-036 e research R19 | o bloqueio por atraso do plano ainda não existe no banco (é da spec de assinatura); a 008 cobre suspenso e encerrado pela mesma porta | T029, T030 e T033 cobrem `establishment_unavailable`; o atraso entra com a spec de assinatura sem mudar a 008 | nenhum agora |
| A9 | baixa | plano, frente 0 | a frente 0 escreve à mão em `supabase/tests/fixtures/rpc/`, pasta da frente A | sequencial: a frente 0 é integrada antes, e a frente A substitui os arquivos em T046; os mappers se ajustam em T082 e T098 | nenhum |
| A10 | baixa | FR-013 e FR-027 | cancelar, fechar e lembrete do que o salão marcou só apareciam de forma indireta | T030 e T037 passam a provar os dois | nenhum |
| A11 | info | plano, linha 10 ("Sem `tasks.md` até a aprovação") | este arquivo existe antes da aprovação | é rascunho, como diz o topo; vale só depois de T001 | o orquestrador atualiza a linha quando o dono aprovar |
| A12 | info | plano ("Outros documentos que mudam", última linha) | a marcação pelo app (005, `book_appointment_at`) lê o salão sem trava, a mesma brecha que o R8 fecha para o salão | fora do escopo da 008 | já está no lote de ajustes do banco `20261202140100_lock_salon_when_booking`, esperando o "pode enviar" do dono |

Não conferido nesta passada: nada foi rodado (só documentos). O corpo exato das funções que a
009 recria, os nomes finais da `SalonShell` e das leituras do catálogo e a forma do
`push/message.ts` depois da segunda rodada da 006 são conferidos na implementação (T020, T042,
T058, T064, T090).
