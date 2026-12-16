---
description: "Tarefas da spec 009: serviços, equipe e horários pelo salão no Horélia Negócios"
---

# Tasks: Horélia Negócios, serviços, equipe e horários pelo salão

> **Vale desde 03/12/2026.** O dono mandou seguir com o Negócios ("bora continuar mão na massa"), em resposta ao pedido de aprovação dos planos 008, 009 e 010 como recomendado. Parte das escolhas recomendadas:
>
> - **P1 = B** ([escolhas-do-plano.md](checklists/escolhas-do-plano.md)): a lista "Para
>   decidir" (NGW-17), com a migration 7, o pgTAP `168`, a rota `/to-decide` e o contador no
>   menu. As tarefas que mudam com outra resposta levam a marca **(Escolha P1)** e dizem o que
>   acontece com a P1-A (em geral: a tarefa sai).
> - **Prova curta da foto no Chrome feita em 03/12/2026 (F71): vale a saída do R11** (as duas
>   versões pelo `canvas` do navegador, sem o pacote `image`; ADR-0037). Muda a T072 e a T075;
>   a T077 não muda. O texto antigo desta nota, para referência:
> - **Prova curta da foto no Chrome dá certo** (research R11): a versão pequena sai do pacote
>   `image`. Se falhar, a saída do R11 (redução pelo `canvas` do navegador e o `image` fora do
>   app) muda só T072, T075 e T077, marcadas **(Saída R11)**.
> - As 8 escolhas da spec já estão respondidas pelo dono (1A, 2A, 3B, 4A, 5A, 6B, 7A e 8A) e
>   não mudam nada aqui.
>
> O ADR novo do plano é o **ADR-0037** (o 0036 já é `0036-ci-base-por-area.md`).

**Input**: documentos de `specs/009-negocios-catalogo-e-equipe/` ([plan.md](plan.md),
[spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md),
[contracts/](contracts/), [quickstart.md](quickstart.md)).

**Prerequisites**: spec aprovada pelo dono em 02/12/2026 (escolhas 1A a 8A, "como
recomendado"); plano escrito, **esperando a aprovação do dono e a resposta da P1** (T001).
Nenhuma tarefa de código começa antes de T001.

**Tests**: obrigatórios (constitution, princípio III; `CLAUDE.md`, seções 7 e 11). Cada
migration entra no mesmo commit que o pgTAP dela; toda função nova entra na varredura de
isolamento entre salões (`070`), inclusive a profissional que atende em dois salões
(PER-03); cada ViewModel tem `bloc_test` em todos os estados; cada tela tem widget test de
carregando, vazio, sem internet, erro, sucesso e só consulta, com fonte 2,0, leitor de tela,
teclado, largura de 640 px (zoom de 200%) e toque de 48; cada ação tem os casos da
`WORKFLOW.md` 4.5 que se aplicam ([tabela no fim](#casos-da-workflow-45-por-ação)).

**Organização**: a fase 0 junta o que é do dono e do orquestrador antes do código (aprovação,
pranchas, prova curta da foto, ponto de partida). As fases 1 a 4 são as **quatro frentes de
implementação**, que correm ao mesmo tempo sem arquivo em comum
([Frentes](#frentes-de-implementação)). A fase 5 é a integração, as revisões independentes, a
nuvem e o roteiro com pessoas. Dentro de cada frente, a tarefa leva o rótulo da história que
serve; a sem rótulo é transversal. A tabela
[Onde cada história fica pronta](#onde-cada-história-fica-pronta) junta as tarefas de cada
história com o teste independente dela.

## Formato: `[ID] [P?] [Story] Descrição`

- **[P]**: pode rodar em paralelo dentro da frente (arquivo diferente, sem dependência
  pendente)
- **[Story]**: história da spec. [US1] = US-090 serviços, [US2] = US-091 equipe,
  [US3] = US-092 horário do salão e jornadas, [US4] = US-093 folgas, [US5] = US-094 regras,
  [US6] = US-095 identidade e fotos, [US7] = US-096 salões e papéis, [US8] = US-097 a cliente
  vê o salão como ele está, [US9] = US-098 dados de quem saiu, [US10] = US-099 importação
- **Espera o dono**: a tarefa só começa (ou só termina) com algo que só o dono faz.
  **Espera Tnnn**: depende de uma tarefa de outra frente, já integrada na `main` ou trazida
  para a branch da frente pelo orquestrador.
- "M1" a "M7" são as migrations desta spec, na ordem do plano (M7 só com a P1-B). Caminhos a
  partir da raiz do repositório. `negocios/` = `apps/negocios/lib/`, `negocios-test/` =
  `apps/negocios/test/`, `db-tests/` = `supabase/tests/database/`.

## O que vem de outras specs

| Precisa de | Situação em 02/12/2026 | Tarefas da 009 |
|---|---|---|
| Banco da 004 e da 005 (catálogo, agenda, `appointment_flags` da 005 M7) | na nuvem | toda a frente A parte da `main` |
| Frente F30 (`20261202130000`, `20261202130100`: desativar libera folgas e bloqueios; nada novo em cadastro desativado) | na nuvem desde 02/12/2026 | M3 (prévia `staff_deactivate`), M5 (`release_future_agenda` recriada), FR-020 e FR-021; nenhuma espera |
| Banco da 007 (M8: `private.account_data_export` e `get_account_deletion_summary` na versão mais nova) | na nuvem | M6 parte da versão da 007 |
| Agenda do Negócios (005: `AgendaRepository`, `cancel_appointment_by_establishment`, NGW-03 e NGW-04) | na `main` | T053 (cancelar pela folha), T080 (texto da marca nova) |
| Spec 010 (acesso da gerência e das profissionais; publicação do Negócios na web) | aprovada, plano esperando o dono | só a fase 5: o roteiro com donas (T102) espera o Negócios publicado; até lá, as telas valem para a dona sozinha |
| Specs 008 e 010 (casca do salão, rotas, `plan_usage`) | aprovadas, planos esperando o dono | a 009 **cria** essas peças (plano, "Entre specs"); as migrations sobem na ordem 009, 008, 010 (T008) |

## Regras de toda migration (frente A)

- Arquivos depois de `20261202130100_refuse_blocks_on_inactive_staff` (F30), com os nomes:
  `20261203120000_add_salon_catalog_reads.sql`, `20261203120100_add_team_actions.sql`,
  `20261203120200_add_change_preview.sql`, `20261203120300_add_business_hours_trim.sql`,
  `20261203120400_add_import_lock.sql`, `20261203120500_add_staff_account_effects.sql` e, com a
  P1-B, `20261203120600_add_flagged_appointments.sql`. Nenhuma foi aplicada: se a `main` ganhar
  outra migration antes da integração (008 ou 010, por exemplo), o timestamp sobe (depois de
  aplicada, nunca).
- Toda tabela nova nasce na mesma migration com `enable row level security`, **sem política e
  sem GRANT** para `anon` e `authenticated` ([contracts/policies.md](contracts/policies.md#3-grant)).
- Toda função nova ou recriada: `security definer`, `set search_path = ''`, nomes
  qualificados, `revoke execute ... from public, anon` e o `grant execute ... to
  authenticated` da tabela do policies.md (as `private.*` sem GRANT); recusa com
  `raise exception '<codigo>'` (ADR-0019), `not_found` com `errcode = 'P0002'`, `forbidden`
  com `42501`. Sem vínculo, salão inexistente ou de outro: `not_found`; com vínculo e sem
  papel: `forbidden`; suporte com acesso aberto e admin: leem com `can_edit = false`; salão
  encerrado: lê e recusa gravação com `establishment_closed`.
- Função recriada parte **da versão mais nova** (005 M7 para `appointment_flags`, F30 para
  `release_future_agenda`, 007 M8 para a cópia e o resumo da conta, 004 C11 para
  `admin_get_import_state`) e só acrescenta; o pgTAP da spec dona continua verde.
- O cálculo com tempo recebe `p_now timestamptz default now()` quando decide "futuro";
  horas do salão como `time` no fuso IANA do salão; nada pelo fuso da sessão.
- Validação: `npx supabase db reset`, `npx supabase test db` e
  `npx supabase db lint --schema public,private --fail-on error`, tudo verde. Na sessão do
  Claude: `dockerd` e `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`; sem Docker, a prova fica
  com o CI e o relatório avisa.
- Commit próprio `feat(db): ...`, com o pgTAP no mesmo commit e `Refs:` dos FR e US.
- Arquivos divididos com specs anteriores (`000_foundation`, `070_isolation`, `116_import`,
  `131_account_and_closing`, `supabase/tests/fixtures/generate.psql`, `supabase/seed.sql`,
  `supabase/tests/concurrency/run.sh`): só acrescentar, num bloco por migration, sem
  reordenar.
- **O Claude nunca aplica migration na nuvem.** A frente A trabalha só na branch dela; o banco
  chega à nuvem pelo push na `main`, e só depois da revisão de segurança independente (T094)
  e do "pode enviar" do dono (T096).

## Regras de toda tarefa do Negócios (frente B)

- MVVM do ADR-0024 ([contracts/app.md](contracts/app.md#2-features-repositórios-e-viewmodels));
  repositório devolve `Result` e passa por `guardSupabase` (ADR-0019); service só embrulha a
  fonte (Supabase, Storage, `image_picker`), sem regra; use case só nos quatro do app.md.
- `domain/` em Dart puro. Datas pelo `ZonedDateTime` e pelo `EstablishmentTimeZone` do
  `horelia_core`; horas do salão pelo `WallClockTime` (T044); o fuso do salão sempre escrito
  na tela (R15); nada pelo fuso do navegador.
- A tela nunca decide papel nem regra: mostra `can_edit`, `can_manage_time_off`, avisos,
  prévia e recusa que o banco devolve (regra 17, FR-001, FR-008). Ação que o papel não
  permite fica **escondida**, não desligada.
- Estados: `initial`, `loading`, `success`, `empty`, `failure` com `offline` separado, e nas
  telas com ação `saving` (trava, regra 13), `confirming` (prévia aberta) e `refused(code)`
  (formulário intacto). Sem internet e recusa nunca viram "não existe" (FR-050).
- Textos só pelo ARB, **num bloco só** da frente em `negocios/l10n/app_pt.arb`; rotas
  (`negocios/app/router/app_router.dart`), DI raiz (`negocios/app/di/injector.dart`) e
  exportações: só acrescentar, num bloco, sem reordenar (WORKFLOW 2.7).
- Cores, fontes e espaços só pelos tokens do `horelia_ui`. A cor do salão só em detalhes
  (DS-02) e **sempre com o código escrito** (FR-051).
- Nenhum nome de cliente ou de profissional, preço, texto ou id de cliente em log, Sentry ou
  PostHog (FR-049, ADR-0023).
- Pacote novo: versão exata (sem `^`), conferida no ADR-0035 e registrada no ADR-0037.
- **Tela espera a prancha aprovada pelo dono** (FR-054). Domínio, dados, ViewModel e testes
  com falsos não esperam.
- Telas novas atrás de `SALON_SETTINGS_ENABLED` (T045), desligado até T102 (princípio VIII).
- Antes de declarar pronto: `melos run gen`, `melos analyze`, `melos run format:check`,
  `melos run test:coverage` (80% em `domain` e `ui`) e `flutter build web`.

---

## Phase 0: Aprovação, pranchas, prova curta e ponto de partida (fase 0 do plano)

**Purpose**: o que precisa existir antes do código que depende disso. Cada item trava só as
tarefas listadas nele.

- [x] T001 **Feito em 03/12/2026: plano aprovado pelo dono com a P1 = B (o "bora continuar mão na massa" dele, lido como "como recomendado").** Texto original: Aprovar o [plan.md](plan.md) e responder a P1 de
  [escolhas-do-plano.md](checklists/escolhas-do-plano.md) (recomendação: B). **Trava todas as
  tarefas de código.** Com a P1-A, o orquestrador risca T036 a T038, T078, T079 e as partes
  marcadas (Escolha P1) de T005, T039, T047, T049 e T085, e este arquivo deixa de ser
  rascunho
- [x] T002 **Feito em 03/12/2026: pranchas prontas em `docs/design/previas/009/` (54, lista em `checklists/pranchas.md`); valem as respostas recomendadas das 7 perguntas até o dono dizer o contrário, e a rodada de design revê.** Texto original: Pranchas **NGW-06 Casca do salão** (menu com o grupo "Salão",
  aviso de suspenso e de encerrado, selo "Só consulta", contador "Para decidir" com a P1-B) e
  **NGW-16 Folha "O que muda"** (números, lista com "e mais 12", jornadas antes e depois,
  "Confirmar" ou "Entendi", "Cancelar com aviso" por horário, recusa com lista nova), no
  computador e no celular, com os estados de [contracts/app.md](contracts/app.md#1-telas-novas-e-mudadas).
  Outra frente está desenhando. **Trava T047 e T053** (e, por elas, todas as telas)
- [x] T003 **Feito em 03/12/2026: pranchas prontas em `docs/design/previas/009/` (54, lista em `checklists/pranchas.md`); valem as respostas recomendadas das 7 perguntas até o dono dizer o contrário, e a rodada de design revê.** Texto original: Pranchas **NGW-07 Serviços**, **NGW-08 Serviço**, **NGW-09
  Equipe** e **NGW-10 Profissional** (estados do app.md). **Trava T057, T058, T062 e T063**
- [x] T004 **Feito em 03/12/2026: pranchas prontas em `docs/design/previas/009/` (54, lista em `checklists/pranchas.md`); valem as respostas recomendadas das 7 perguntas até o dono dizer o contrário, e a rodada de design revê.** Texto original: Pranchas **NGW-11 Horários do salão**, **NGW-12 Folgas e
  ausências** e **NGW-13 Regras** (pode vir na mesma rodada). **Trava T067, T068 e T071**
- [x] T005 **Feito em 03/12/2026: pranchas prontas em `docs/design/previas/009/` (54, lista em `checklists/pranchas.md`); valem as respostas recomendadas das 7 perguntas até o dono dizer o contrário, e a rodada de design revê.** Texto original: Pranchas **NGW-14 Identidade e perfil público**, **NGW-15
  Fotos** e, **(Escolha P1)** com a P1-B, **NGW-17 Para decidir**. **Trava T076, T077 e
  T079**. O texto "Não faz mais este serviço" nas NGW-03 e NGW-04 é ajuste de prancha
  existente e não trava nada (T080)
- [x] T006 **Feito em 03/12/2026: F71 mediu no Chromium sem tela (foto de 12 MP, mediana de 3 rodadas, 1x e 4x mais lento). Pelo caminho do R11 a pequena leva 1,6 s (JPEG), 3,3 s (PNG) e 4,1 s (WebP) no 4x, e o seletor não converte PNG nem WebP. Pelo `canvas` as duas versões saem em 1,1 a 1,8 s no 4x, sempre JPEG. Não medido: notebook de verdade, EXIF, HEIC, Safari e Firefox.** Prova curta da foto no Chrome (research R11), numa branch descartável
  `spike/009-photo-web` que **nunca** vai para a `main`: no `apps/negocios`, `image_picker`
  1.2.4 (com `image_picker_for_web` 3.1.1) com `maxWidth`/`maxHeight` 2048 e qualidade 82 e o
  `image` 4.13.1 para a versão de 800 px, na linha principal (sem isolate na web); medir uma
  foto de 12 MP no Chrome de um notebook de entrada (meta: versão pequena em menos de 2 s) e
  conferir que PNG e WebP saem JPEG. **Trava só T072**
- [x] T007 **Feito em 03/12/2026: saída do R11 (canvas, sem o `image`), registrada no ADR-0037; ramo da prova ficou só local e foi apagado.** Decidir o caminho com o resultado de T006 e registrar no relatório ao orquestrador
  e no ADR-0037 (T089): **deu certo** → segue o R11; **passou de 2 s** → saída do R11 (a
  versão pequena também pelo `canvas` do navegador via `image_picker_for_web`, e o `image`
  sai do app). Apagar a branch `spike/009-photo-web` depois do relatório
- [x] T008 **Feito em 03/12/2026:** frentes F68 (A), F69 (B, primeira fatia), F70 (C) e F71 (D, com a prova da foto) abertas a partir da `main` (`c61d0c00`); o lote de ajustes do banco (`20261202140000` e `20261202140100`) entra antes das migrations da 009; a 008 e a 010 ainda não têm frente de banco. Texto original: Orquestrador: ponto de partida. Todas as frentes partem da `main` (F30 e 007 já na
  nuvem). Combinar com as frentes da 008 e da 010 a ordem das migrations (009, depois 008,
  depois 010) e que a casca do salão (`SalonShell`), as rotas `/e/:id/...` desta spec e
  `private.plan_usage` são da 009 (plano, "Entre specs"); se a 008 ou a 010 chegar antes à
  `main`, os timestamps da frente A sobem (T042)

**Checkpoint**: plano aprovado com a P1; pranchas pedidas com o que cada uma trava; o caminho
das fotos decidido; a ordem das migrations combinada.

---

## Phase 1: Frente A · banco (fases 1 a 3 do plano: M1 a M7, pgTAP, respostas de exemplo, concorrência)

> **Em 03/12/2026 (F68): T009 a T042 prontas no ramo `feat/009-db-salon-catalog`** (11 commits,
> `f9b1191` a `cc8e41d`): `db reset`, 74 arquivos e 2.680 testes de pgTAP, `db lint`, 110
> respostas de exemplo e a disputa (5 rodadas) verdes na pilha local; também com o lote de
> ajustes da 007 por baixo (2.756 testes). Fica no ramo até a revisão de segurança independente
> (F76) e o "pode enviar" do dono; entra depois do lote de ajustes e junto com a ferramenta (a
> M5 troca a função que a ferramenta chama). As caixas são marcadas quando o ramo entrar.
> Decidido pelo orquestrador: cadastro de profissional com a conta excluída aparece com acesso
> `none` (a 004 já solta o cadastro); `get_salon_team` leva `can_edit_profile` por cadastro.

**Purpose**: leituras por tela, ações da equipe, prévia, marca nova da agenda, ajuste das
jornadas, trava da importação, conta da profissional e (P1-B) a lista "Para decidir",
protegidos e testados no banco local. **Espera T001**; não espera pranchas nem as outras
frentes.

**Mexe só em**: `supabase/migrations/`, `supabase/tests/database/`, `supabase/tests/fixtures/`,
`supabase/tests/concurrency/`, `supabase/seed.sql`, `supabase/README.md`.

### Dados de teste

- [x] T009 Ampliar `supabase/seed.sql` (um bloco "spec 009", só acrescentando e reusando os
  salões que já existem quando servem), como no [quickstart.md](quickstart.md#1-pré-requisitos):
  **Salão A** (Studio Bela Flor, plano Flor, três profissionais ativas, horários marcados na
  semana, um serviço sem ninguém, uma profissional com folga e dois bloqueios futuros);
  **Salão B** (Espaço Dália, com Paula, que também atende no A, PER-03); um salão **suspenso**
  e um **encerrado**; um salão fora do Paraná (outro fuso IANA, R15); contas de dona,
  gerência e profissional de cada salão, suporte com acesso aberto e admin. Tudo fictício
  (`-- Fictional ...`). Conferir `npx supabase db reset` verde

### M1 `20261203120000_add_salon_catalog_reads.sql`

- [x] T010 [US1] Criar `supabase/migrations/20261203120000_add_salon_catalog_reads.sql` com
  `private.plan_usage(p_establishment_id)` (plano, limite, ativas e plano seguinte; a 010
  reusa) e as leituras de [contracts/rpc.md](contracts/rpc.md#2-leituras-novas), cada uma
  com o vínculo conferido antes de ler e `can_edit` calculado pelo banco:
  `public.get_salon_services(p_establishment_id, p_service_id default null)` (por categoria
  na ordem da cliente, `status`, `taken_down` `null` ou `{at, reason}`, `warnings` ⊂
  `no_staff`, `no_schedule` por `private.is_bookable_service`, sem excluídos; com
  `p_service_id`, o serviço completo com opções, adicionais, descrição, "Antes de vir",
  limpeza e ciclo); `[US2]` `public.get_salon_team(p_establishment_id, p_staff_member_id
  default null)` (`plan` por `plan_usage`, `access` ∈ `none`, `linked`, `no_access`, `is_me`,
  `data_erased_at`, `can_manage_time_off`; para a profissional, as colegas sem `bio` longa e
  sem portfólio); `[US3] [US4]` `public.get_salon_schedule(p_establishment_id,
  p_staff_member_id default null)` (fuso, horário do salão, jornadas, fechamentos, feriados do
  ano corrente e do próximo com `opens`, folgas futuras e em curso com `started`; `reason` só
  para dona, gerência e a própria; a profissional recebe só a própria jornada e as próprias
  folgas); `[US6]` `public.get_salon_identity(p_establishment_id)` (identidade, perfil
  público, `suggested_initials`, fotos por tipo com `taken_down` e `limits`); `[US6]`
  `public.suggest_accent_color(p_color)` (qualquer pessoa logada; `{chosen, valid,
  suggested}` pela mesma `private.is_valid_accent_color`; `invalid_accent_color` fora de
  `#RRGGBB`); `[US5]` `public.get_booking_rules(p_establishment_id)` (`rules`, `defaults` e
  `limits` das constantes e checagens da tabela, num lugar só)
- [x] T011 [P] [US7] Criar `db-tests/160_salon_catalog_reads.test.sql` ([policies.md](contracts/policies.md#4-o-que-o-pgtap-prova)):
  cada leitura por papel (dona, gerência, profissional, suporte, admin, sem vínculo, outro
  salão, visitante `anon` sem `execute`); `can_edit` e `can_manage_time_off` por papel;
  motivos de folga só para quem pode; profissional vê só a própria jornada e folgas; avisos
  `no_staff` e `no_schedule`; plano "4 de 3" depois de plano menor (ninguém desativado,
  FR-019); salão encerrado e suspenso leem; `suggest_accent_color` devolve tom que passa em
  `is_valid_accent_color`; a dona do A recebe `not_found` em cada leitura do B
- [x] T012 [P] Ampliar `db-tests/000_foundation.test.sql` (bloco da M1): `search_path = ''`,
  `revoke` de `public` e `anon` e `execute` só para `authenticated` nas seis funções; nenhuma
  tabela nova; nenhum `insert`/`update`/`delete` novo para os papéis da API
- [x] T013 Validar e fazer o commit de M1 (`feat(db): add the salon catalog reads for
  negocios`; Refs: US-090 a US-096, FR-005 a FR-009, FR-018, FR-019, FR-031, FR-033, FR-035,
  FR-040, FR-041)

### M2 `20261203120100_add_team_actions.sql`

- [x] T014 [US2] Criar `supabase/migrations/20261203120100_add_team_actions.sql`: coluna
  `staff_members.data_erased_at timestamptz null` ([data-model.md](data-model.md#21-staff_membersdata_erased_at-coluna-nova):
  "gravada só por `erase_staff_member_data`; nunca volta a `null`; fica fora do `GRANT` e das
  leituras públicas"; sem índice; gatilhos de veto e de limite intactos);
  `public.set_service_staff(p_service_id, p_staff_member_ids)` (só a dona; troca a lista
  inteira numa transação por `private.apply_staff_services`; recusas `not_found`,
  `forbidden`, `service_deleted`, `staff_service_mismatch`, `staff_member_inactive`);
  `public.reorder_staff_members(p_establishment_id, p_staff_member_ids)` (a lista tem de ser
  exatamente a equipe do salão, ativas e desativadas; senão `invalid_order`);
  `public.add_me_as_staff_member(p_establishment_id, p_staff)` (cria e liga à conta da dona
  na mesma transação, por `apply_staff_member`, `enforce_staff_limit` e a regra de
  `link_staff_member`; `account_already_linked`, `staff_limit_reached` com o plano seguinte,
  as de `save_staff_member`; devolve o `uuid`); `[US9]`
  `public.erase_staff_member_data(p_staff_member_id)` (R8: só a dona, só desativado, senão
  `staff_member_active`; apaga `role_short`, `role_long`, `bio`; marca `deleted_at` na foto e
  em todo o portfólio, **inclusive tirado do ar**, apagando `description`, `title` e `tag`;
  grava `data_erased_at`; histórico `staff_member.data_erased` **só com o id**; devolve os
  caminhos grande e pequeno; repetir devolve `[]`; `establishment_closed`)
- [x] T015 [P] [US9] Criar `db-tests/164_staff_erasure.test.sql`: só desativado; só a dona
  (gerência, profissional, suporte recusados); apaga especialidades, apresentação, foto e
  portfólio (inclusive tirado do ar) e os textos das fotos; nome e horários passados ficam;
  `photo_authorizations` ficam; histórico sem conteúdo; reativar volta sem dados e com
  `data_erased_at`; repetir não falha; **nenhum texto apagado sobra em `staff_members`,
  `catalog_photos` e `audit_log`** (busca pelos textos de antes, SC-009)
- [x] T016 [P] [US2] Criar `db-tests/166_team_actions.test.sql`: `set_service_staff` com
  desativada, de outro salão e serviço excluído; atomicidade (uma recusa não grava metade);
  `reorder_staff_members` com lista incompleta, repetida e de outro salão; `add_me_as_staff_member`
  no limite, já ligada, no plano Botão (ocupa a única vaga); a última dona se desativando
  como profissional continua dona; limite do plano recusado em adicionar e reativar (SC-007)
- [x] T017 [P] Ampliar `db-tests/000_foundation.test.sql` (bloco da M2): `data_erased_at`
  sem `GRANT update` para `authenticated`; as quatro funções nas guardas
- [x] T018 Validar e fazer o commit de M2 (`feat(db): add team actions and staff data
  erasure`; Refs: US-091, US-098, FR-010, FR-016, FR-017, FR-024, FR-042, FR-043)

### M3 `20261203120200_add_change_preview.sql`

- [x] T019 [US1] Criar `supabase/migrations/20261203120200_add_change_preview.sql`:
  `private.affected_appointments(...)` (futuros e válidos de **um** salão, filtrados por
  profissional, serviço, opção, adicional, período ou dias da semana; `client_label` pela
  regra de nome da agenda, spec 005 Q7, "Cliente" para a profissional; nunca horário de outro
  salão); `private.trim_schedules_to_hours(p_establishment_id, p_week)` (interseção jornada ×
  horário novo por dia; faixa que não cruza some; ampliar nunca amplia);
  `public.preview_salon_change(p_establishment_id, p_change)` com os dez `kind` de
  [rpc.md](contracts/rpc.md#3-a-prévia) e a permissão por `kind` (`time_off`: dona, gerência
  e a própria; o resto só a dona), resposta com `appointments_count` sempre exato,
  `appointments` até 50 ordenados pelo início, `released` (folgas e bloqueios que a F30
  libera), `schedules` antes e depois, `services_without_staff`, `blocking` (`closure`,
  `holiday_close`, `time_off` com horários), `refusal` (por exemplo `staff_inactive`,
  `staff_limit_reached`, `work_schedule_outside_business_hours`); `service_update` só com
  `appointments_count`; `invalid_change` para `kind` ou campo inválido; usar as mesmas
  funções internas que a gravação usa (SC-005); `[US2]` recriar `private.appointment_flags` a
  partir da versão da 005 M7 com `staff_service_removed` (horário confirmado de profissional
  que não faz mais o serviço daquele item), sem mudar as marcas antigas
- [x] T020 [P] [US1] Criar `db-tests/161_change_preview.test.sql`: cada `kind`; **o número da
  prévia igual ao efeito depois de gravar** pela função de sempre (SC-005: desativar,
  `staff_services`, `business_hours` com ajuste, `service_pause`, `time_off` recusado); só
  futuros válidos (cancelados e passados fora); nome da cliente por papel; **nada de outro
  salão, nem da mesma profissional no outro salão** (PER-03, FR-047); `blocking` e `refusal`;
  `invalid_change`; limite de 50 com total exato; gerência só pede `time_off`; profissional
  só a própria folga; meta de desempenho anotada com `explain analyze` no volume do seed
- [x] T021 [P] [US2] Criar `db-tests/162_staff_service_removed_flag.test.sql`: a marca nova
  aparece só para horário confirmado da profissional que deixou o serviço; as marcas antigas
  não mudam; **nenhum horário muda de serviço, preço, duração, profissional ou regra** depois
  de mudar preço, duração, regra, jornada, desmarcar serviço, pausar, excluir e desativar
  (SC-004, FR-002)
- [x] T022 Validar e fazer o commit de M3 (`feat(db): preview what a salon change affects`;
  Refs: US-090 a US-093, FR-002, FR-003, FR-012, FR-013, FR-020, FR-023, FR-027, FR-030,
  FR-049)

### M4 `20261203120300_add_business_hours_trim.sql`

- [x] T023 [US3] Criar `supabase/migrations/20261203120300_add_business_hours_trim.sql`:
  `public.update_business_hours(p_establishment_id, p_week, p_trim_schedules boolean default
  false)` (R5): sem ajuste, o mesmo que `set_business_hours` (recusa
  `work_schedule_outside_business_hours` com a lista); com ajuste, grava o horário e corta as
  jornadas por `private.trim_schedules_to_hours` na mesma transação, com histórico
  `work_schedule.trimmed` por profissional (dias e faixas antes e depois, sem dado de
  cliente, capacidade `owner`); devolve `{schedules_trimmed: [{staff_member_id,
  display_name}]}`; `set_business_hours` não muda
- [x] T024 [P] [US3] Criar `db-tests/163_business_hours_trim.test.sql`: sem ajuste, a recusa de
  sempre; com ajuste, a interseção (faixa que some, dia vazio, duas faixas); ampliar não
  amplia jornada; horário marcado fora continua e fica `outside_schedule`; histórico com o
  antes e o depois; fuso fora do Paraná; só a dona
- [x] T025 Validar e fazer o commit de M4 (`feat(db): trim work schedules with the salon
  hours`; Refs: US-092, FR-025 a FR-027, FR-048)

### M5 `20261203120400_add_import_lock.sql`

- [x] T026 [US10] Criar `supabase/migrations/20261203120400_add_import_lock.sql`:
  `private.salon_catalog_edits` ([data-model.md](data-model.md#22-privatesalon_catalog_edits-tabela-nova-privada):
  `establishment_id` `uuid` PK FK `establishments`; `last_edited_at` `timestamptz not null`;
  `last_edited_by` `uuid` FK `profiles` null `on delete set null`; `created_at`,
  `updated_at`), RLS ligada, **sem política e sem GRANT**; `private.mark_salon_edit()` `after
  insert or update or delete for each row` em `establishments` (só colunas de perfil e
  identidade), `establishment_niches`, `services`, `service_variants`, `service_addons`,
  `staff_members`, `staff_services`, `business_hours`, `work_schedules`,
  `establishment_closures`, `establishment_holiday_openings` e `catalog_photos`, marcando
  (`insert ... on conflict do update`) só quando `horelia.audit_reason` não é
  `catalog_import` **e** `auth.uid()` tem vínculo ativo no salão; recriar
  `private.release_future_agenda` (F30) somando em `horelia.released_tally`; gatilho `before
  insert` `private.catalog_imports_check_salon_edits()` em `catalog_imports` (trava a linha do
  salão; recusa `salon_edited_since_import` com `{salon_edited_at}` sem
  `horelia.replace_salon_edits`; põe `time_off_released`, `blocks_released` e, com a
  confirmação, `replaced_salon_edits: true` e `salon_edited_at` no resumo e no
  `catalog_import.applied`); `public.admin_import_salon_catalog(p_document, p_submit default
  false, p_replace_salon_edits default false)` (liga a marca da transação e chama a
  `admin_import_catalog` da 004 sem mudar uma linha dela); `revoke execute` de
  `admin_import_catalog` de `authenticated`; recriar `admin_get_import_state` com
  `salon_edited_at`
- [x] T027 [P] [US10] Criar `db-tests/165_import_lock.test.sql`: a marca nasce por edição da
  dona, da gerência (folga não marca) e da profissional (perfil); **não** nasce por
  importação, admin, suporte nem tarefa; importação sem confirmação recusa e **nada fica
  gravado**; com confirmação grava, registra e o resumo traz os campos novos; o resumo conta
  folgas e bloqueios liberados por desativação na planilha; `admin_get_import_state` devolve
  a data; custo do gatilho medido com a importação de um salão grande (risco do plano)
- [x] T028 [P] [US10] Ampliar `db-tests/116_import.test.sql` (bloco da M5): pela função nova,
  a importação de salão nunca editado continua igual à 004 (atualiza, não duplica, pausa o
  que saiu); `admin_import_catalog` não é mais chamável por `authenticated`
- [x] T029 [P] Ampliar `db-tests/000_foundation.test.sql` (bloco da M5):
  `salon_catalog_edits` na guarda de RLS com a exceção "RLS sem política"; nenhum GRANT
- [x] T030 Validar e fazer o commit de M5 (`feat(db): lock the admin import after salon
  edits`; Refs: US-099, FR-045, FR-046, FR-048)

### M6 `20261203120500_add_staff_account_effects.sql`

- [x] T031 [US9] Criar `supabase/migrations/20261203120500_add_staff_account_effects.sql`:
  `private.export_staff_data(p_profile_id)` (por salão: nome do salão, nome de exibição,
  especialidades, apresentação, situação e número de fotos); recriar a partir da versão da
  007 M8 `private.account_data_export` com `staff_profiles` e
  `public.get_account_deletion_summary` com `staff_profiles` (salões em que o perfil público
  continua e que a dona pode apagá-lo); `private.erase_account` e
  `private.detach_staff_records` não mudam (regra 7.12, FR-044)
- [x] T032 [P] [US9] Ampliar `db-tests/131_account_and_closing.test.sql` (bloco da M6): resumo
  da exclusão e cópia dos dados com `staff_profiles`; a conta excluída solta o cadastro e ele
  fica no salão com `access = no_access`; conta sem cadastro de profissional devolve lista
  vazia
- [x] T033 [P] [US7] Criar `db-tests/167_salon_states_and_roles.test.sql`: matriz papel ×
  situação × função (as da 004 e da 005 que o Negócios passa a chamar e as novas): rascunho,
  análise e aprovado gravam; **suspenso grava e nada fica público** (`get_public_place`,
  busca); encerrado só lê (`establishment_closed`); suporte só lê (`forbidden` em toda
  escrita); gerência só folga; vínculo desativado no meio é recusado
- [x] T034 [P] [US7] Ampliar `db-tests/070_isolation.test.sql` (bloco da 009): todas as
  funções novas na varredura entre Salão A e Salão B (leituras, prévia de cada `kind`, ações,
  `erase`), inclusive Paula nos dois salões (SC-003)
- [x] T035 Validar e fazer o commit de M6 (`feat(db): show staff profiles in the account
  export and deletion summary`; Refs: US-096, US-098, FR-044, FR-047)

### M7 `20261203120600_add_flagged_appointments.sql` (Escolha P1)

- [x] T036 [US1] **(Escolha P1: só com a P1-B.)** Criar
  `supabase/migrations/20261203120600_add_flagged_appointments.sql`:
  `public.appointment_flag_reviews` ([data-model.md](data-model.md#23-só-se-o-dono-escolher-p1-b-appointment_flag_reviews):
  `establishment_id` `uuid not null` com FK composta com o agendamento; `appointment_id`
  `uuid` PK; `flags` `text[] not null` ("as marcas que existiam quando a dona manteve; marca
  nova (diferente) faz o horário voltar à lista"); `kept_by` `uuid` FK `profiles` null `on
  delete set null`; `kept_at`, `created_at`, `updated_at`), RLS ligada, sem GRANT direto;
  `public.list_flagged_appointments(p_establishment_id)` (futuros com marca, sem os mantidos
  com as mesmas marcas, com o total para o contador do menu, `client_label` pela regra da
  agenda) e `public.keep_flagged_appointment(p_appointment_id)` (dona e gerência, como o
  cancelamento pelo salão da 005)
- [x] T037 [P] [US1] **(Escolha P1.)** Criar `db-tests/168_flagged_appointments.test.sql`
  (lista, manter, marca nova devolve à lista, passado sai, papéis, profissional recusada) e
  somar a tabela (com a exceção documentada "RLS sem política", como `favorites` da 007;
  achado A6) e as duas funções aos blocos de `000_foundation` e `070_isolation`
- [x] T038 **(Escolha P1.)** Validar e fazer o commit de M7 (`feat(db): list the flagged
  appointments to decide`; Refs: US-090, US-091, FR-013, FR-020, FR-023)

### Contrato, concorrência e README

- [x] T039 Somar a `supabase/tests/fixtures/generate.psql` (um bloco por migration) uma
  resposta de exemplo por leitura nova, por `kind` da prévia
  (`preview_salon_change.<kind>.json`), por ação nova e por recusa nova (`invalid_change`,
  `staff_member_inactive`, `staff_member_active`, `salon_edited_since_import`) e, **(Escolha
  P1)**, `list_flagged_appointments`; rodar `npx supabase db reset &&
  supabase/tests/fixtures/generate.sh` e conferir os arquivos em
  `supabase/tests/fixtures/rpc/` sem dado real (`test(db): add sample responses for the
  salon catalog functions`)
- [x] T040 [P] Criar os cenários `supabase/tests/concurrency/scenarios/16_activate_vs_activate.sh`
  (duas ativações com uma vaga: exatamente uma vence, a outra `staff_limit_reached`, SC-007),
  `17_closure_vs_booking.sh` (fechamento e folga contra agendamento novo:
  `agenda_conflict`, nada pela metade) e `18_trim_vs_booking.sh` (ajuste das jornadas contra
  agendamento: o agendamento entra e fica `outside_schedule`); somá-los ao `run.sh` se ele
  listar cenários; rodar `supabase/tests/concurrency/run.sh` com os antigos
- [x] T041 [P] Atualizar `supabase/README.md`: a marca de edição do salão e a trava da
  importação; as consultas do [quickstart.md](quickstart.md#7-na-nuvem) para o SQL Editor
- [x] T042 Fechar a frente A: cadeia inteira verde no local (reset, pgTAP, lint, fixtures,
  concorrência); timestamps conferidos contra a `main` do dia (T008); relatório ao
  orquestrador. A branch fica parada até T094 e T096

**Checkpoint (frente A pronta)**: M1 a M6 (e M7) com pgTAP verdes, respostas de exemplo
geradas, cenários 16 a 18 verdes.

---

## Phase 2: Frente B · Horélia Negócios (fases 0, 4 e 5 do plano)

> **Em 03/12/2026 (F69):** base, prévia "O que muda" e US1 Serviços na `main`, com o menu
> desligado (Negócios 697 testes, cobertura de 98% no que foi criado). Para a rodada de design:
> sem arrastar na ordem (setas), sem foto do serviço (espera T072), marcador da categoria em
> ameixa, "Manter" na lista da prévia (T078), o instante de carregando antes do aviso de "nada
> atingido". A alinhar com as respostas de exemplo do banco (T083): o formato de
> `get_salon_services` com `p_service_id`.
>
> **Em 03/12/2026 (F77):** Equipe (NGW-09, NGW-10) na `main`, com o menu desligado. A Jornada
> da NGW-10 usa um adaptador provisório (`StaffScheduleSource`) até o repositório de horários
> da T064/T065 entrar: ligar e apagar o adaptador. O portfólio só navega para a NGW-15. Para a
> rodada de design: foto real com Trocar e Tirar, "Desativada em" e os dias de trabalho na
> lista e o fuso em `get_salon_team` (o banco não manda), o anel na cor do salão, e o contato
> do "Falar com a Horélia". A conferir na NGW-08: ir para o cadastro novo depois de criar pode
> perguntar "Sair sem salvar?" à toa (a NGW-10 já espera o próximo quadro).

**Purpose**: as seis features, a casca, a guarda e as telas NGW-06 a NGW-17. **Espera
T001**; domínio, dados e ViewModels começam já, com falsos montados das respostas do
[rpc.md](contracts/rpc.md); as telas esperam as pranchas.

**Mexe só em**: `apps/negocios/**` (inclusive `integration_test/` e `config/*.example.json`),
`packages/horelia_core/**`, `pubspec.lock`.

### Base do app (bloqueia as features)

- [x] T043 **Feito em 03/12/2026: F69, na `main` (`a97d0b3c`).** [P] Em `packages/horelia_core/lib/src/failures/app_failure.dart` (`ConflictCodes`):
  os quatro códigos novos (`invalid_change`, `staff_member_inactive`, `staff_member_active`,
  `salon_edited_since_import`) e os códigos das specs 004 e 005 que as telas traduzem e ainda
  não estão na lista ([rpc.md](contracts/rpc.md#1-funções-que-já-existem-e-o-negócios-passa-a-chamar));
  teste em `packages/horelia_core/test/`
- [x] T044 **Feito em 03/12/2026: F69, na `main` (`8e23881b`).** [P] Criar `packages/horelia_core/lib/src/time/wall_clock_time.dart` (`WallClockTime`:
  hora sem dia, de `"HH:MM"` 00:00 a 23:59, comparação, faixa invertida e depois da
  meia-noite recusadas como no banco) com exportação e teste unitário
- [x] T045 **Feito em 03/12/2026: F69, na `main` (`d67e373c`); menu desligado por padrão (`SALON_SETTINGS_ENABLED`).** Em `negocios/app/config.dart` e `apps/negocios/config/*.example.json`:
  `SALON_SETTINGS_ENABLED` (padrão `false`), que liga o grupo "Salão" do menu e as rotas novas
  (princípio VIII); teste do config
- [x] T046 **Feito pela F100 em 15/12/2026 (bloco `toDecide*`).** **Em parte (03/12/2026): o bloco base dos textos e recusas está na `main` (`8ebe8641`, F69); cada história soma os seus.** Somar a `negocios/l10n/app_pt.arb` (um bloco só) os textos de
  [contracts/app.md](contracts/app.md#5-textos-principais-arb-pt-br-tom-da-marca), as recusas
  traduzidas das funções da 004, da 005 e das novas (texto do
  [data-model.md](data-model.md#31-códigos-de-recusa-novos)), os nomes das marcas da agenda
  com "Não faz mais este serviço", os estados vazios e as frases das sete regras; `melos run
  gen`
- [x] T047 **Feito em 03/12/2026: F69, na `main` (`1ab9157c`); diferenças da NGW-06 anotadas para a rodada de design (ícones do menu, link "Falar com a Horélia", resumos no celular, cadeado por item); o contador "Para decidir" ainda sem fonte (T078).** [US7] **Espera T002.** Criar `negocios/app/widgets/salon_shell.dart` (NGW-06):
  menu com Agenda, Avaliações e o grupo "Salão" (Serviços, Equipe, Horários, Folgas, Regras,
  Identidade e fotos), atrás de T045; aviso de salão suspenso ("Seu salão está suspenso. As
  mudanças aparecem quando ele voltar.") e encerrado ("Salão encerrado: só consulta"); selo
  "Só consulta" quando `can_edit` é falso; **(Escolha P1)** o item "Para decidir · N" com o
  total de `list_flagged_appointments`; computador e celular; widget tests (cada situação,
  só consulta, contador, teclado, leitor, 640 px)
- [x] T048 **Feito em 03/12/2026: F69, na `main` (`79ea2822`).** [P] Criar `negocios/app/widgets/unsaved_changes_guard.dart` (R14): `PopScope` e troca
  de rota perguntam "Você tem mudanças não salvas. Sair mesmo assim?"; na web, `beforeunload`
  por `dart:js_interop` com o import condicional que já existe
  (`other_tab_storage_web.dart`); sem pacote novo; testes com o lado web trocado
- [x] T049 **Feito em 03/12/2026: F69, na `main` (`1ab9157c`); mais a rota `/e/:id/salon` (lista das partes no celular), fora do contrato, aceita pelo orquestrador.** [US7] Somar a `negocios/app/router/app_router.dart` (um bloco) as rotas tipadas de
  [contracts/app.md](contracts/app.md#4-rotas-tipadas-go_router_builder), com
  **(Escolha P1)** `/e/:establishmentId/to-decide`: cada uma confere o parâmetro (vínculo,
  serviço do salão não excluído, cadastro do salão, `?staff=`, `?kind=`) e mostra
  `not_found_view.dart` com saída; `new` sem `can_edit` volta à lista com "Só a dona muda os
  serviços"; saída por `canPop` ou rota de origem; recarrega ao trocar de salão; sessão
  vencida passa pela entrada e volta à mesma rota sem tela de entrada na pilha (regras 15 e
  16); `melos run gen`; testes de rota em `negocios-test/app/`

### Prévia comum `salon_changes` (FR-003, NGW-16)

- [x] T050 **Feito em 03/12/2026: F69, na `main` (`c2016b3a`).** [P] Criar o domínio em `negocios/features/salon_changes/domain/`: `ChangePreview`,
  `AffectedAppointment`, `ScheduleChange` (os dez `kind`, com os campos de entrada do rpc.md)
  e `ChangePreviewRepository.preview(change)`; testes unitários do texto do resumo por `kind`
- [x] T051 **Feito em 03/12/2026: F69, na `main` (`d6950e2c`).** Criar `negocios/features/salon_changes/data/` (DTO `freezed`, mapper,
  `SupabaseChangePreviewService`, repositório com `guardSupabase`) e `salon_changes_di.dart`;
  testes do mapper com respostas montadas do rpc.md (as de verdade entram em T083)
- [x] T052 **Feito em 03/12/2026: F69, na `main` (`d6950e2c`).** Criar `ChangePreviewViewModel` em `negocios/features/salon_changes/ui/view_models/`
  com `bloc_test`: carregando, erro, sem internet, nada atingido (confirma direto, sem folha),
  lista longa ("e mais 12"), `blocking` ("Entendi"), `refusal`, confirmando (trava, toque
  duplo), e `agenda_conflict` na confirmação refaz a prévia com a lista nova (regra 17,
  "Um horário acabou de ser marcado")
- [x] T053 **Feito em 03/12/2026: F69, na `main` (`923d28cc`).** **Espera T002.** Criar a folha NGW-16 em
  `negocios/features/salon_changes/ui/widgets/change_preview_sheet.dart`: números, lista
  (dia e hora no fuso do salão, cliente, profissional, serviço), o que deixa de valer,
  jornadas antes e depois, "Confirmar" ou "Entendi", e depois de confirmar "Cancelar com
  aviso" por horário pelo `AgendaRepository` (`cancel_appointment_by_establishment`), com
  saída para a agenda; widget tests de cada estado, leitor de tela e teclado

### US1 · Serviços (NGW-07, NGW-08)

- [x] T054 **Feito em 03/12/2026: F69, na `main` (`ff2b3231`).** [P] [US1] Criar o domínio em `negocios/features/services/domain/`: `SalonService`,
  `ServiceCategory`, `ServiceDraft` (`Money` no preço, `Duration` na duração),
  `SalonServicesRepository` (`load`, `loadService`, `save`, `setStatus`, `reorder`,
  `reorderCategories`, `setStaff`) e o use case `SaveServiceWithStaff` (serviço e quem faz,
  em ordem, com a prévia `service_update` quando muda preço ou duração); testes unitários
- [x] T055 **Feito em 03/12/2026: F69, na `main` (`19c463f6`).** [US1] Criar `negocios/features/services/data/` (`SupabaseSalonServicesService` com
  `get_salon_services`, `save_service`, `set_service_status`, `reorder_services`,
  `reorder_niches`, `set_service_staff`; DTOs, mappers, repositório) e `services_di.dart`;
  testes do mapper e do repositório (cada recusa vira `ConflictFailure(code)`)
- [x] T056 **Feito em 03/12/2026: F69, na `main` (`b7b193fc`).** [US1] Criar `ServicesViewModel` e `ServiceFormViewModel` com `bloc_test`: todos os
  estados; trocar o nicho limpa o tipo e recarrega os tipos (regra 14); salvar trava e toque
  duplo grava uma vez; recusa mantém o formulário (`service_name_taken`, `vetoed_term` com o
  campo); pausar e excluir pedem a prévia; tirado do ar mostra o motivo e não reativa
  (FR-015); o formulário não tem preço nem duração por profissional (FR-011); mover para cima e para baixo; duas pessoas editando: recarrega o salvo; sessão
  vencida
- [x] T057 **Feito em 03/12/2026: F69, na `main` (`a050fade`).** [US1] **Espera T003 e T047.** Criar a NGW-07 em
  `negocios/features/services/ui/views/services_page.dart`: lista por categoria na ordem da
  cliente, situação, avisos "Ninguém faz este serviço: a cliente não vê" e "Sem horário para
  agendar", arrastar e "Mover para cima"/"Mover para baixo" pelo teclado e leitor, pausar,
  reativar; imagem do nicho quando não há foto; nome longo com "…"; widget tests (carregando
  com esqueleto, vazio "Seu salão ainda não tem serviços" com "Criar serviço", erro, sem
  internet, só consulta, tirado do ar, fonte 2,0, 640 px)
- [x] T058 **Feito em 03/12/2026: F69, na `main` (`a050fade`).** [US1] **Espera T003 e T053.** Criar a NGW-08 em
  `negocios/features/services/ui/views/service_form_page.dart` com todos os campos do FR-010
  e "quem faz" no mesmo formulário, a prévia ao mudar preço ou duração (número, FR-012), ao
  pausar e ao excluir (lista), dentro do `UnsavedChangesGuard`; widget tests (erro por
  campo, salvando, recusa, confirmando, serviço excluído por link, de outro salão por link,
  tirado do ar)

### US2 e US9 · Equipe e dados de quem saiu (NGW-09, NGW-10)

- [x] T059 **Feito em 03/12/2026: F77, na `main` (`670006db`).** [P] [US2] Criar o domínio em `negocios/features/team/domain/`: `StaffMember`,
  `PlanUsage`, `SalonTeamRepository` (`load`, `loadMember`, `save`, `updateProfile`,
  `setActive`, `setServices`, `reorder`, `addMe`, `eraseData`) e os use cases
  `DeactivateStaffMember` (prévia → confirmar → cancelar os escolhidos) e `[US9]`
  `EraseStaffMemberData` (apagar → apagar os arquivos devolvidos; falha no Storage não
  desfaz, só vai ao Sentry sem caminho de arquivo); testes unitários
- [x] T060 **Feito em 03/12/2026: F77, na `main` (`66a61d29`).** [US2] Criar `negocios/features/team/data/` (`get_salon_team`, `save_staff_member`,
  `update_staff_profile`, `set_staff_member_active`, `set_staff_services`,
  `reorder_staff_members`, `add_me_as_staff_member`, `erase_staff_member_data` e o
  `remove` no bucket `catalog-media`) e `team_di.dart`; testes do mapper e do repositório
- [x] T061 **Feito em 03/12/2026: F77, na `main` (`f8d7940a`).** [US2] Criar `TeamViewModel` e `StaffMemberViewModel` com `bloc_test`: todos os
  estados; "3 de 3" e "4 de 3" (só deixa ativar abaixo do limite); `staff_limit_reached` com o
  plano seguinte; desativar com prévia (horários, folgas e bloqueios que somem, serviços sem
  ninguém); desmarcar serviço com horários mostra a prévia `staff_services`; reativar;
  "Eu também atendo"; `[US9]` apagar dados só com desativada, confirmação "não dá para
  desfazer"; visão da própria profissional (só perfil e folgas); trava e toque duplo; duas
  abas
- [x] T062 **Feito em 03/12/2026: F77, na `main` (`c65cf7ef`).** [US2] **Espera T003 e T047.** Criar a NGW-09 em
  `negocios/features/team/ui/views/team_page.dart`: equipe na ordem, foto ou iniciais,
  situação, "sem acesso", uso do plano, adicionar, "Eu também atendo", desativar, reativar,
  ordenar pelo teclado; widget tests (vazio "Ninguém na equipe ainda", limite do plano com o
  contato da Horélia, "4 de 3", só consulta, erro, sem internet)
- [x] T063 **Feito em 03/12/2026: F77, na `main` (`c65cf7ef`).** [US2] **Espera T003 e T053.** Criar a NGW-10 em
  `negocios/features/team/ui/views/staff_member_page.dart`: perfil público, serviços que faz,
  jornada da semana com "Igual ao horário do salão" (FR-026, prévia `work_schedule`),
  portfólio (abre a NGW-15), desativar e reativar com a prévia, `[US9]` "Apagar dados
  pessoais" só em desativada e "Dados apagados em 12/01/2026"; dentro do
  `UnsavedChangesGuard`; widget tests (desativada por link, de outro salão por link, visão da
  própria profissional, fonte 2,0, apresentação de 300 caracteres)

### US3 e US4 · Horários do salão e folgas (NGW-11, NGW-12)

- [x] T064 [P] [US3] Criar o domínio em `negocios/features/schedule/domain/`: `WeekHours`,
  `HourRange` (`WallClockTime`), `Closure`, `HolidayOpening`, `[US4]` `TimeOff`,
  `SalonScheduleRepository` (`load`, `saveBusinessHours(trim)`, `saveWorkSchedule`,
  `addClosure`, `removeClosure`, `setHolidayOpening`, `createTimeOff`, `cancelTimeOff`);
  validações que só antecipam a recusa (faixa invertida, sobreposta, depois da meia-noite);
  testes unitários com o fuso do navegador trocado
- [x] T065 [US3] Criar `negocios/features/schedule/data/` (`get_salon_schedule`,
  `update_business_hours`, `set_work_schedule`, `add_establishment_closure`,
  `remove_establishment_closure`, `set_holiday_opening`, `create_time_off`,
  `cancel_time_off`; datas de folga e fechamento como instantes ou `date` calculados no fuso
  do salão) e `schedule_di.dart`; testes do mapper
- [x] T066 [US3] Criar `BusinessHoursViewModel` e `[US4]` `TimeOffViewModel` com `bloc_test`:
  todos os estados; prévia `business_hours` com o ajuste ("A jornada de Ana e de Paula passa a
  terminar às 14h no sábado") e a contagem fora da jornada; fechamento e feriado com `blocking`
  e a lista; trocar a profissional recarrega a jornada e limpa as datas da folga (regra 14);
  folga em desativada (`staff_inactive`, "Esta profissional está desativada"); cancelar folga
  começada encerra só o resto; `agenda_conflict` refaz a prévia; relógio de teste com o fuso
  do navegador diferente do salão
- [x] T067 [US3] **Espera T004 e T053.** Criar a NGW-11 em
  `negocios/features/schedule/ui/views/business_hours_page.dart`: semana com faixas e dia
  fechado, "Horários no {zoneName}" sempre escrito, fechamentos, feriados com "abrir neste
  dia", a prévia do ajuste; widget tests (erro por faixa, salvando, confirmando ajuste,
  recusa de fechamento com lista, só consulta, salão em outro fuso)
- [x] T068 [US4] **Espera T004 e T053.** Criar a NGW-12 em
  `negocios/features/schedule/ui/views/time_off_page.dart`: folgas futuras e em curso por
  profissional, lançar (tipo, dia inteiro ou horas, motivo interno), cancelar; motivo só para
  quem pode; widget tests (vazio "Nenhuma folga marcada", recusa por horário marcado com saída
  para a agenda, desativada, visão da própria profissional, gerência lançando)

### US5 · Regras de agendamento (NGW-13)

- [x] T069 [P] [US5] Criar `negocios/features/booking_rules/` domain e data (`BookingRules`,
  `BookingRulesRepository` com `load` e `save`, `get_booking_rules`, `update_booking_rules`
  com `invalid_booking_rule` e o detalhe da regra) e `booking_rules_di.dart`; testes
- [x] T070 [US5] Criar `BookingRulesViewModel` com `bloc_test`: todos os estados; limites do
  banco antecipados ("de 1 a 365 dias"); "Voltar ao padrão"; o aviso "Vale para os
  agendamentos novos" antes de salvar; trava e toque duplo
- [x] T071 [US5] **Espera T004 e T047.** Criar a NGW-13 em
  `negocios/features/booking_rules/ui/views/booking_rules_page.dart`: as sete regras com a
  frase do que fazem para a cliente e o padrão da Horélia (FR-033); widget tests (erro por
  regra, confirmando, só consulta, fonte 2,0)

### US6 · Identidade e fotos (NGW-14, NGW-15)

- [x] T072 **Feito em 03/12/2026: F79, na `main` (`40c1825c`): `image_picker` 1.2.4 e `web` 1.1.2, sem o `image` (saída R11, ADR-0037).** [US6] **Espera T007 e T089.** Somar a `apps/negocios/pubspec.yaml` `image_picker:
  1.2.4` e `image: 4.13.1` (versões exatas, ADR-0035 e ADR-0037) e atualizar o
  `pubspec.lock` com `melos bootstrap`. O `image_picker` ainda **não** está no lockfile do
  workspace (só o `image` 4.13.1, transitivo): se o app da cliente somar o `image_picker`
  antes, o orquestrador resolve o lockfile na integração; se não, esta tarefa é a primeira a
  trazê-lo (achado A2). **(Saída R11)**: sem o `image`
- [x] T073 [P] [US6] Criar o domínio em `negocios/features/identity/domain/`: `SalonIdentity`,
  `CatalogPhoto`, `SalonIdentityRepository` (`load`, `save`, `suggestColor`),
  `CatalogPhotosRepository` (`add`, `update`, `delete`, `reorder`) e o use case
  `UploadCatalogPhoto` (escolher → reduzir → subir as duas versões → `add_photo`; falha em
  qualquer passo apaga o que subiu); testes unitários (contador da frase de 80)
- [x] T074 [US6] Criar `negocios/features/identity/data/` (`SupabaseSalonIdentityService` com
  `get_salon_identity`, o `update` direto nas colunas de texto e cor de `establishments`
  (`accent_color`, `tagline`, `initials`, `description`, `instagram_handle`, `amenities`,
  `payment_methods`) e `suggest_accent_color`; `add_photo`, `update_photo`, `delete_photo`,
  `reorder_photos`, com **logo e capa pelo `add_photo` com `kind` `logo` e `cover` e a
  declaração** (o gatilho da 004 mantém `logo_path` e `cover_path`; constitution VII, FR-038;
  achado A1)) e
  `identity_di.dart`; testes do mapper e das recusas (`invalid_accent_color`,
  `photo_authorization_required`, `photo_limit_reached`, `portfolio_service_required`,
  `portfolio_service_not_done`, `title_required`, `taken_down`)
- [x] T075 [US6] **Espera T072.** Criar `CatalogPhotoUploader` em
  `negocios/features/identity/data/services/catalog_photo_uploader.dart` (R11: versão grande
  até 2048 px JPEG 82 pelo `image_picker_for_web`, pequena de 800 px pelo `image` na linha
  principal, nomes `<salão>/<área>/<uuid>.jpg` e `.sm.jpg` no `catalog-media`); testes com o
  seletor falso. **(Saída R11)**: a pequena também pelo `canvas`
- [x] T076 [US6] Criar `IdentityViewModel` e `PhotosViewModel` com `bloc_test` e **(Espera
  T005 e T047)** a NGW-14 em `negocios/features/identity/ui/views/identity_page.dart`: logo
  e capa (com a declaração "Tenho autorização de quem aparece nesta foto", achado A1), cor
  com o código escrito e o tom sugerido ("Usar este tom"), frase com contador,
  iniciais, descrição, Instagram, comodidades, pagamento, prévia do topo do perfil e do
  cartão como a cliente vê (DS-02: a cor só em detalhes); widget tests (cor sem leitura, sem
  logo ou capa com iniciais, enviando, só consulta, contraste)
- [x] T077 [US6] **Espera T005, T053 e T075.** Criar a NGW-15 em
  `negocios/features/identity/ui/views/photos_page.dart`: galeria (até 12), foto de cada
  serviço, foto e portfólio de cada profissional (até 30, com título, rótulo e serviço),
  descrição para leitor de tela, ordenar, apagar, a declaração "Tenho autorização de quem
  aparece nesta foto" (sem ela, não envia); a profissional só a própria foto e portfólio;
  widget tests (vazio por tipo, enviando com progresso e "Tentar de novo" com a foto ainda
  escolhida, recusas, tirada do ar com o motivo). **(Saída R11)**: sem mudança de tela

### Para decidir e agenda

- [x] T078 **Feito pela F100 em 15/12/2026; na `main`.** [US1] **(Escolha P1: só com a P1-B.)** Em `negocios/features/salon_changes/`:
  `ToDecideViewModel` e os métodos `listFlagged` e `keep` no repositório
  (`list_flagged_appointments`, `keep_flagged_appointment`, cancelar pelo
  `AgendaRepository`), com `bloc_test` (carregando, vazio "Nada para decidir", erro,
  cancelando, manter tira da lista)
- [x] T079 **Feito pela F100 em 15/12/2026; na `main`.** [US1] **(Escolha P1.) Espera T005 e T078.** Criar a NGW-17 em
  `negocios/features/salon_changes/ui/views/to_decide_page.dart`: os horários futuros com
  "fora da jornada", "profissional desativada", "serviço indisponível" ou "não faz mais este
  serviço", com "Cancelar com aviso" e "Manter"; widget tests
- [x] T080 **Feito em 03/12/2026: F77, na `main` (`1cf674dd`); o detalhe NGW-04 com a marca nova ficou sem teste de tela próprio (a agenda NGW-03 tem).** [P] [US2] Em `negocios/features/agenda/`: a marca `staff_service_removed` em
  `AppointmentFlag`, no mapper e no texto "Não faz mais este serviço" da agenda e do detalhe
  (NGW-03 e NGW-04); testes do mapper e de widget

### Transversais da frente B

- [x] T081 **Feito pela F100 em 15/12/2026, com a correção do vínculo desativado no meio da ação; na `main`.** [US7] Testes transversais em `negocios-test/app/`: gerência e suporte só consultam
  (ações escondidas, FR-008), salão suspenso edita com o aviso, encerrado só lê, trocar de
  salão com formulário aberto pergunta e recarrega tudo, vínculo desativado no meio da
  edição recusa e leva para fora do salão mantendo a mensagem (US-096, cenário 4)
- [x] T082 **Feito pela F100 em 15/12/2026; na `main`.** [P] Eventos do PostHog de [contracts/app.md](contracts/app.md#6-medição-adr-0023)
  (`catalog_service_saved`, ..., `change_preview_confirmed`) pela observabilidade que o
  Negócios já tem; teste de que nenhum evento leva nome, preço, texto ou id de cliente
- [x] T083 **Pronta no ramo `test/009-contract-e2e` (F88, 07/12/2026); entra na `main` depois do banco da 009.** **Espera T039.** Somar a `negocios-test/contract/rpc_fixtures_test.dart` as
  respostas de exemplo novas, lidas pelos mappers de T051, T055, T060, T065, T069, T074 e
  T078
- [x] T084 **Feito pela F100 em 15/12/2026; na `main`.** Revisão própria de acessibilidade das telas prontas (teclado, foco visível, leitor,
  640 px, toque de 48, contraste AA, cor com código) e listar no relatório os casos do 4.5
  que não se aplicam (FR-053); validar (`melos run gen`, `melos analyze`,
  `format:check`, `test:coverage`, `flutter build web`)
- [x] T085 **Pronta no ramo `test/009-contract-e2e` (F88, 07/12/2026); entra na `main` depois do banco da 009.** **Espera a frente A no banco local (T042).** Os cenários E50 a E53 do
  [quickstart.md](quickstart.md#5-ponta-a-ponta-no-chrome) em
  `apps/negocios/integration_test/e50_services_test.dart`, `e51_team_test.dart`,
  `e52_hours_test.dart` e `e53_roles_test.dart`, com o cabeçalho do que cada um prova e a
  ponte de `integration_test/support/bridge.dart` (só pilha local); **(Escolha P1)** o E51
  confere também o horário na "Para decidir"
- [ ] T086 Fazer os commits por peça (`feat(core): ...`, `feat(negocios): ...`; Refs dos US e
  FR) e o relatório da frente

**Checkpoint (frente B pronta)**: as doze telas (onze com a P1-A) com testes verdes e 80%,
build web, E50 a E53 escritos.

---

## Phase 3: Frente C · ferramenta do admin (US10)

**Purpose**: a ferramenta chama a importação com a trava. **Espera T001**; contra o banco,
espera M5 no local (T030); os testes com `gateway` falso não esperam.

**Mexe só em**: `tools/catalog_import/**`.

- [x] T087 [US10] Em `tools/catalog_import/lib/src/remote/gateway.dart`,
  `tools/catalog_import/lib/src/cli/commands.dart` e
  `tools/catalog_import/lib/src/importing/importer.dart`: chamar
  `admin_import_salon_catalog` (nunca mais `admin_import_catalog`); opção
  `--replace-salon-edits` no `import`; com `admin_get_import_state.salon_edited_at` e sem a
  opção, **parar antes de subir as fotos** e mostrar "O salão edita pelo Negócios desde
  12/12/2026. Para substituir, rode de novo com --replace-salon-edits."; a recusa
  `salon_edited_since_import` com a data; o resumo com `time_off_released`,
  `blocks_released`, `replaced_salon_edits` e `salon_edited_at`; o `check` avisa quando há
  `salon_edited_at`; testes em `tools/catalog_import/test/` com `gateway` falso
- [x] T088 [US10] Atualizar `tools/catalog_import/README.md` (a opção nova, o resumo, quando
  usar); validar (`fvm dart analyze`, `fvm dart test` na pasta) e fazer o commit
  (`feat(catalog): refuse to overwrite salon edits without confirmation`; Refs: US-099,
  FR-045, FR-046)

**Checkpoint (frente C pronta)**: comandos com testes verdes; o teste contra o banco local
fica para T101.

---

## Phase 4: Frente D · documentos e CI

**Purpose**: o ADR, a arquitetura, o E2E no CI e o texto para o orquestrador. Começa já.

**Mexe só em**: `docs/architecture/`, `tools/e2e/`, `.github/workflows/e2e.yml`.

- [x] T089 **Feito em 03/12/2026: F71, na `main` (`5990a1ae`).** [P] Escrever `docs/architecture/adr/0037-fotos-do-catalogo-pelo-negocios-na-web.md`
  a partir do [research.md](research.md#r11-fotos-pelo-negócios-na-web): status "aceito"
  quando o plano for aprovado; `image_picker` 1.2.4, `image_picker_for_web` 3.1.1 e `image`
  4.13.1 no `apps/negocios`, citando a conferência de idade e de mantenedor do ADR-0035;
  sem isolate na web; o resultado da prova (T007; se ainda não saiu, o ADR entra com o R11 e
  a saída, e ganha a nota depois) (`docs(adr): add adr-0037 for catalog photos on the web`)
- [x] T090 **Feito em 03/12/2026: F71, na `main` (`b40640a1`).** [P] Atualizar `docs/architecture/ARCHITECTURE.md`: o salão edita o catálogo pelo
  Negócios; a importação vira primeira carga e recarga combinada, com a trava; a marca de
  edição; a prévia; `data_erased_at`; com a P1-B, `appointment_flag_reviews`
- [x] T091 **Pronta no ramo `test/009-contract-e2e` (F88, 07/12/2026); entra na `main` depois do banco da 009.** **Espera T085** para os nomes dos arquivos. Em `tools/e2e/run.sh`: os cenários E50 a
  E53 no lado do Chrome (filtro `e5`), ao lado do E24 e do E25; em
  `.github/workflows/e2e.yml`, só se o passo do Negócios precisar mudar (ações fixadas pelo
  hash, ADR-0022) (`ci(ci): run the salon catalog scenarios in the e2e workflow`)
- [x] T092 **Feito em 03/12/2026: F71, texto em `texto-t092-para-o-orquestrador.md` (`ab04a38f`); o orquestrador aplica quando a 009 entrar.** Texto pronto para o orquestrador aplicar nos arquivos dele (no relatório da
  frente): `CLAUDE.md` (seção 2, estado; seção 5, a opção `--replace-salon-edits` e o filtro
  `e5`); `docs/ROADMAP.md` (Fase 4); `docs/product/decisions.md` (respostas da 009 e da P1);
  as notas da tabela "Contradições e ajustes" do plano nas specs 004 (a ferramenta chama
  `admin_import_salon_catalog`), 005 (`staff_service_removed`; onde fica a lista da Q5),
  008 (regras com a 009; "Remarcar" na NGW-04 que as listas já abrem) e 010 (o convite reusa
  a NGW-10; o FR-016 bate com a escolha 1A; `plan_usage`); na própria spec 009, as três
  linhas que ainda dizem que a F30 espera o "pode enviar"; e o
  `docs/engineering/ORQUESTRADOR.md`

**Checkpoint (frente D pronta)**: ADR-0037 escrito; arquitetura em dia; E2E no roteiro; texto
de T092 entregue.

---

## Phase 5: Integração, revisões, nuvem e pessoas (fases 6 e 7 do plano)

**Purpose**: levar à `main` na ordem certa, com as revisões independentes e os portões do
dono.

- [x] T093 Orquestrador: integrar primeiro T089 e T090 (documentos, sem código fora da `main`).
  As frentes B e C **não** entram na `main` antes do banco da 009 estar na nuvem: as telas e a
  ferramenta chamariam funções que ainda não existem. Até lá, elas testam contra a branch da
  frente A trazida pelo orquestrador
- [x] T094 **Revisão de segurança independente** (uma frente nova, só de leitura, sem ver as
  conclusões das frentes): `/security-review` e `anthropic-skills:supabase-security` sobre M1
  a M7, o apagar no Storage do Negócios e a ferramenta: vínculo conferido em cada leitura e
  na prévia; nada de outro salão na prévia (PER-03); permissão por `kind`; `search_path`,
  `revoke` e GRANT em cada função; `salon_catalog_edits` e `appointment_flag_reviews` sem
  GRANT; `data_erased_at` sem `update`; nenhum texto apagado no `audit_log`;
  `admin_import_catalog` sem `execute` para `authenticated`; o gatilho da marca não deixa o
  admin ou o suporte marcar; o que vai para PostHog e Sentry. Cada achado volta para a frente
  dona do arquivo e é corrigido antes de T096
- [x] T095 **Feito pela F103 em 15/12/2026 (revisão independente; nada a corrigir nas telas da 009). Para o horelia_ui, na rodada de design: a borda dos campos em taupe tem contraste ~2:1 (WCAG 1.4.11 pede 3:1).** **Revisão de acessibilidade independente** (`design:accessibility-review`, uma
  frente só de leitura) sobre as telas da frente B rodando no Chrome: teclado, leitor de
  tela, zoom de 200%, contraste AA, toque de 48, a cor sempre com o código (SC-008); os
  achados voltam para a frente B antes de T098
- [x] T096 **Espera o dono.** O orquestrador manda ao dono o resumo da frente A e da revisão
  T094 e espera o "pode enviar o banco da 009": o push da frente A na `main` aplica as
  migrations na nuvem (ADR-0021), e migration aplicada não se edita. Sobe antes das
  migrations da 008 e da 010 (T008)
- [x] T097 **O dono rodou a conferência no SQL Editor em 15/12/2026 (a tela mostrou só a última resposta, 12; as outras o CI já tinha conferido).** **CI verde em 07/12/2026 (rodada 47943250341: as 11 migrations do lote e da 009 aplicadas); falta o dono conferir no SQL Editor.** Depois do push na `main`: CI verde com as migrations aplicadas; o dono confere no
  SQL Editor ([quickstart.md](quickstart.md#7-na-nuvem): `salon_catalog_edits` vazia, as
  quatro funções, o parâmetro novo da importação)
- [x] T098 Integrar, uma frente por vez e com a verificação completa local antes de cada push
  (WORKFLOW 2.7): C (ferramenta), B (Negócios, com `SALON_SETTINGS_ENABLED` desligado) e o
  resto de D (T091)
- [ ] T099 Orquestrador: rodar o `e2e.yml` (E50 a E53 e a regressão E24, E25) contra a pilha
  local do runner; o que falhar volta como tarefa nova
- [ ] T100 **Em parte, pela F107 em 15/12/2026 (Negócios em outro fuso, cliente na web): SC-006 com a mudança visível em cerca de 4 s; sacola com serviço pausado e links antigos passaram. Achados corrigidos pela F107: salão sem coordenadas abre no app (`7d885484`) e o preço mudado durante a confirmação é recusado com `price_changed` e mostrado para a cliente confirmar de novo (cenário 2 da US-097; na nuvem em 16/12/2026). Faltou o que o E50 a E53 cobre.** [US8] Orquestrador, na pilha local: o roteiro à mão do
  [quickstart.md](quickstart.md#3-negócios-no-chrome-à-mão-cada-história) (US-090 a US-098),
  com o app da cliente aberto no mesmo salão (prévia web) e o relógio do computador em outro
  fuso: a mudança aparece para a cliente na próxima abertura em até 60 s (anotar o tempo,
  SC-006); a sacola confere de novo depois de pausar ou mudar preço; link antigo de serviço
  pausado e de profissional desativada mostra o estado da 004 com saída (FR-004, US-097); o
  que falhar volta como tarefa nova
- [x] T101 **Feita pela F107 em 15/12/2026 na pilha local: os quatro pontos passaram (salão novo importa; editado recusa com a data e nada muda; com a opção grava e mostra as linhas; `reconcile` apagou os arquivos soltos).** [US10] Orquestrador: os comandos da ferramenta contra o banco local
  ([quickstart.md](quickstart.md#4-ferramenta-do-admin)): salão nunca editado importa como na
  004; editado recusa com a data e nada gravado; com a opção grava e o resumo mostra as linhas
  novas; `reconcile` apaga os arquivos dos dados apagados que sobraram (SC-009)
- [ ] T102 **Espera o dono e o Negócios publicado (spec 010).** Roteiro do SC-001 com três
  donas do beta: cada uma muda um preço, cria um serviço, desativa uma profissional e muda um
  horário sozinha, cronometrado (meta: até 10 minutos), no computador e no celular. Com o
  roteiro aprovado, o orquestrador liga `SALON_SETTINGS_ENABLED` no config do Negócios publicado (onde
  ele é escrito é decisão da spec 010, que publica o Negócios; achado A9)
- [x] T103 **Feito em 07/12/2026: o texto da T092 aplicado no CLAUDE.md, no ROADMAP e nas notas das specs 004, 005, 008, 009 e 010; as decisões já estavam em `decisions.md`; o arquivo do texto saiu.** Orquestrador: aplicar o texto de T092 nos arquivos dele, marcar as tarefas feitas
  neste arquivo e atualizar o `docs/engineering/ORQUESTRADOR.md`
- [ ] T104 Trinta dias depois de a primeira dona usar o Negócios: medir o SC-002 (nenhum
  pedido de recarga ao admin, salvo salão novo) e o SC-006 (eventos do PostHog e o tempo
  anotado em T100) com o dono

---

## Frentes de implementação

As quatro frentes correm ao mesmo tempo, cada uma na sua branch e worktree, sem arquivo em
comum (WORKFLOW 2.7). O app da cliente **não muda** (contracts/app.md): só é conferido em
T100. Não há Edge Function nova.

| Frente | Tarefas | Mexe em | Precisa antes de começar | Prova que roda | Pronta quando |
|---|---|---|---|---|---|
| **A · banco** | T009 a T042 | `supabase/migrations/`, `supabase/tests/`, `supabase/seed.sql`, `supabase/README.md` | T001; nada de design | `db reset`, `test db`, `db lint`, `fixtures/generate.sh`, `concurrency/run.sh` | M1 a M6 (e M7) verdes no local; fica na branch até T094 e T096 |
| **B · Negócios** | T043 a T086 | `apps/negocios/**`, `packages/horelia_core/**`, `pubspec.lock` | T001 para domínio, dados e ViewModels com falsos; T002 a T005 para as telas; T007 e T089 para o pacote (T072); T039 para o contrato (T083); T042 para o E2E (T085) | `melos run gen`, `analyze`, `format:check`, `test:coverage`, `flutter build web`; E50 a E53 contra o banco local | telas com testes verdes e 80%; build web; E2E escritos |
| **C · ferramenta** | T087, T088 | `tools/catalog_import/**` | T001 (contrato e `gateway` falso) | `fvm dart analyze`, `fvm dart test` | testes verdes; README em dia |
| **D · documentos e CI** | T089 a T092 | `docs/architecture/`, `tools/e2e/`, `.github/workflows/e2e.yml` | T001; T007 para a nota da prova; T085 para o E2E | `bash tools/e2e/run.sh e5` na fase 5 | ADR-0037, arquitetura, E2E no roteiro, texto de T092 |

**Ordem de integração** (T093 a T098): D (ADR e arquitetura) → revisão de segurança (T094)
→ "pode enviar" do dono (T096) → A (banco na nuvem) → C → B (menu desligado) → resto de D
(E2E) → E2E e roteiros → menu ligado depois do SC-001 (T102).

A fase 0 (T001 a T008) e a fase 5 (T093 a T104) são do orquestrador e do dono.

## O que precisa do dono, e quando

1. **Já** (T001): aprovar o plano e responder a P1 (recomendação: B). Trava todo o código.
2. **Pranchas** (T002 a T005), na ordem sugerida: NGW-06 e NGW-16; NGW-07 a 10; NGW-11 a 13;
   NGW-14, 15 (e 17). Cada rodada trava só as telas dela; banco, ferramenta e o resto do app
   andam.
3. **Para o banco ir para a nuvem** (T096): o "pode enviar o banco da 009", lendo o resumo da
   frente A e da revisão de segurança (T094).
4. **Depois do push** (T097): três consultas no SQL Editor.
5. **Com o Negócios publicado** (T102, spec 010): três donas do beta para o SC-001.
6. **Trinta dias depois** (T104): rever o SC-002 e o SC-006.
7. **Fora das tarefas** (plano): o ponto das declarações de autorização para o advogado e o
   `reconcile` todo dia.

## Onde cada história fica pronta

| História | Banco | Negócios | Ferramenta e docs | Fase 5 | Teste independente |
|---|---|---|---|---|---|
| US1 (US-090) serviços | T010, T019, T020, T036, T037 | T050 a T058, T078, T079 | | T099, T100 | `161`, `162`; E50 |
| US2 (US-091) equipe | T014, T016, T019, T021, T040 | T059 a T063, T080 | | T099, T100 | `162`, `166`, cenário 16; E51 |
| US3 (US-092) horários | T019, T023, T024, T040 | T044, T064 a T067 | | T099, T100 | `163`, cenário 18; E52 |
| US4 (US-093) folgas | T010, T019, T040 | T064 a T066, T068 | | T099, T100 | `161`, cenário 17; E53 |
| US5 (US-094) regras | T010 | T069 a T071 | | T100 | `160`; widget tests da NGW-13 |
| US6 (US-095) identidade e fotos | T010 | T072 a T077 | T089 | T100 | `160`; widget tests da NGW-14 e 15 |
| US7 (US-096) papéis | T011, T033, T034 | T047, T049, T081 | | T094, T099 | `070`, `160`, `167`; E53 |
| US8 (US-097) a cliente | T021, T033 | | | T100 | `162`, `167`; roteiro de T100 |
| US9 (US-098) quem saiu | T014, T015, T031, T032 | T059 a T063 | | T101 | `164`, `131` |
| US10 (US-099) importação | T026 a T028 | | T087, T088 | T101 | `165`, `116`; comandos contra o banco local |

---

## Dependencies & Execution Order

### Entre fases e frentes

- **Fase 0**: T001 trava todo o código; T002 a T005 travam só as telas citadas; T006 → T007;
  T008 antes do primeiro commit da frente A.
- **Frente A**: T009 primeiro; M1 → M2 → M3 → M4 → M5 → M6 → M7, nessa ordem (M2 usa as
  leituras da M1 nos testes; M3 usa `plan_usage` para o `refusal`; M4 usa
  `trim_schedules_to_hours` da M3; M5 recria a função da F30; M6 lê `data_erased_at` da M2;
  M7 lê as marcas da M3); T039 a T041 depois de M6 (M7); T042 no fim.
- **Frente B**: T043 a T046 e T048 primeiro; T050, T054, T059, T064, T069, T073 já, em
  paralelo; dados e ViewModels de cada feature em seguida; T047 espera T002; T049 espera
  T047; T053 espera T002; telas esperam a prancha da rodada (T003 a T005) e, quando têm
  prévia, T053; T072 espera T007 e T089; T075 espera T072; T079 espera T078; T083 espera
  T039; T085 espera T042; T084 e T086 no fim.
- **Frente C**: começa já; o teste contra o banco espera T030 (é T101, na fase 5).
- **Frente D**: T089 e T090 já; T091 espera T085; T092 a qualquer momento.
- **Fase 5**: T093 a qualquer momento; T094 depois das frentes A, B e C prontas; T095 depois
  da frente B; T096 depois de T094; T097 depois de T096; T098 depois de T097 e T095; T099 a
  T101 depois de T098; T102 depois de T099 e do Negócios publicado; T103 no fim; T104 trinta
  dias depois.

### Dentro de cada migration

- A migration e o pgTAP dela entram no mesmo commit; os testes [P] podem ser escritos ao
  mesmo tempo que o SQL, mas o commit espera todos.
- As tarefas de uma mesma migration mexem no mesmo arquivo: não são paralelas entre si.

## Parallel Opportunities

- No começo (depois de T001): A (T009, T010), B (T043, T044, T050, T054, T059, T064, T069,
  T073), C (T087) e D (T089, T090).
- Na frente A, os testes [P] de cada migration ao lado do SQL; T040 e T041 juntos.
- Na frente B, as seis features em paralelo até a camada de ViewModel; T080 e T082 a qualquer
  momento.

## Parallel Example: começo da spec

```bash
# Frente A (branch feat/009-db):
Task: "T009 seed", "T010 M1 leituras", "T011 160", "T012 000_foundation"

# Frente B (branch feat/009-negocios):
Task: "T043 ConflictCodes", "T044 WallClockTime", "T050 domínio da prévia",
      "T054 domínio dos serviços", "T059 domínio da equipe", "T064 domínio dos horários"

# Frente C (branch feat/009-catalog-tool):
Task: "T087 trava e --replace-salon-edits"

# Frente D (branch docs/009-docs-ci):
Task: "T089 ADR-0037", "T090 ARCHITECTURE"
```

---

## Implementation Strategy

### Primeira entrega: a dona muda preço e equipe

1. T001; a frente A até M3 (T009 a T022); a frente B até T063 (casca, prévia, serviços,
   equipe), com as pranchas T002 e T003.
2. No local, a dona do Salão A muda um preço com a prévia, pausa um serviço e desativa uma
   profissional (E50, E51). **Parar e validar** com o orquestrador (o plano chama de
   primeira entrega usável).

### Depois

3. M4 a M7, horários, folgas, regras, identidade, fotos e "Para decidir"; as frentes C e D.
4. T093 a T098: revisões, o banco na nuvem depois do "pode enviar", depois C, B e D.
5. T099 a T102: E2E, roteiros e o SC-001 com as donas; o menu ligado.
6. T103 e T104: documentos do orquestrador e a medição no beta.

---

## Casos da WORKFLOW 4.5 por ação

"tarefa" = onde o teste está; "n/a" = não se aplica (motivo nas notas). "Convidada e conta"
vira "sessão vencida" (FR-053).

| Ação (tela) | Voltar durante | Toque duplo | Controles | Falha | Trocar escolha | Por link | Parâmetro ruim | Sessão vencida | Disputa | Fuso |
|---|---|---|---|---|---|---|---|---|---|---|
| Salvar serviço (NGW-08) | T056, T058 | T056 | T056, T058 | T056 | T056 (nicho limpa tipo) | T049, T058 | T049, T058 (excluído, de outro salão) | T049, T056 | T056 (duas pessoas: último vence) | n/a¹ |
| Pausar ou excluir serviço (NGW-07, 08) | T052, T053 | T052 | T053 | T052 | n/a² | T058 | T056 (já excluído, tirado do ar) | T049 | T020, T052 (prévia × confirmação) | n/a¹ |
| Ordenar serviços e equipe (NGW-07, 09) | n/a³ | T056, T061 | n/a³ | T056, T061 | n/a² | T057, T062 | T016 (`invalid_order`) | T049 | n/a⁴ | n/a¹ |
| Salvar profissional e serviços dela (NGW-10) | T061, T063 | T061 | T063 | T061 | n/a² | T049, T063 | T063 (de outro salão, desativada) | T049, T061 | T016, T040 (limite do plano) | n/a¹ |
| Desativar, reativar, apagar dados (NGW-09, 10) | T061, T063 | T061 | T063 | T059, T061 | n/a² | T063 | T015, T061 (já desativada, já apagada) | T049 | T040, T061 (duas abas) | n/a¹ |
| Horário do salão e jornada (NGW-10, 11) | T066, T067 | T066 | T067 | T066 | T066 (trocar a profissional recarrega a jornada) | T049, T067 | T049 (profissional de outro salão) | T049, T066 | T040 (ajuste × agendamento) | T024, T064, T066, T067 |
| Fechamento, feriado (NGW-11) | T066, T067 | T066 | T067 | T066 | n/a² | T067 | T066 (fechamento removido) | T049 | T040, T066 (fechamento × agendamento) | T024, T066 |
| Folga (NGW-12) | T066, T068 | T066 | T068 | T066 | T066 (trocar a profissional limpa as datas) | T049, T068 | T049, T068 (desativada, de outro salão) | T049, T066 | T040, T066 (folga × agendamento) | T064, T066 |
| Regras (NGW-13) | T070, T071 | T070 | T071 | T070 | n/a² | T071 | n/a⁵ | T049, T070 | n/a⁴ | n/a¹ |
| Identidade e fotos (NGW-14, 15) | T076, T077 | T076 | T076, T077 | T077 (a foto escolhida fica) | n/a² | T049, T076 | T049, T077 (foto excluída ou tirada do ar) | T049, T076 | n/a⁴ | n/a¹ |
| Cancelar com aviso e Manter (NGW-16, 17) | T053, T079 | T052, T078 | T053 | T052, T078 | n/a² | T079 | T037 (horário passado, outro salão) | T049 | T037 (marca nova volta à lista) | T053 (dia e hora no fuso do salão) |

Notas: ¹ nada nela depende de dia ou hora; ² a ação não depende de uma escolha anterior;
³ ação instantânea, sem espera na tela; ⁴ não há disputa por um recurso único além das já
listadas; ⁵ a rota não tem parâmetro além do salão (conferido em T049).

## Cobertura dos requisitos

Cada FR e cada SC da spec tem pelo menos uma tarefa.

| Requisito | Tarefas |
|---|---|
| FR-001 | T010, T055, T060, T065, T074, T081 |
| FR-002 | T021, T100 |
| FR-003 | T019, T020, T050 a T053 |
| FR-004 | T100 |
| FR-005 | T011, T033, T081 |
| FR-006 | T011, T033, T068, T081 |
| FR-007 | T010, T011, T061, T063, T068, T077 |
| FR-008 | T047, T081 |
| FR-009 | T010, T011, T057 |
| FR-010 | T014, T016, T054 a T058 |
| FR-011 | T056, T058 (nenhum campo por profissional) |
| FR-012 | T019, T020, T054, T058 |
| FR-013 | T019, T036 a T038, T053, T078, T079 |
| FR-014 | T056, T057 |
| FR-015 | T010, T056, T057 |
| FR-016 | T059 a T063 |
| FR-017 | T014, T016, T061, T062 |
| FR-018 | T010, T011, T016, T061, T062 |
| FR-019 | T011, T061, T062 |
| FR-020 | T019, T020, T059, T061, T063 |
| FR-021 | T020, T066, T068 |
| FR-022 | T015, T061, T063 |
| FR-023 | T019, T021, T061, T080 |
| FR-024 | T014, T016, T061, T062 |
| FR-025 | T023, T024, T064 a T067 |
| FR-026 | T063, T066 |
| FR-027 | T019, T023, T024, T066, T067 |
| FR-028 | T019, T065 a T067 |
| FR-029 | T064 a T066, T068 |
| FR-030 | T019, T020, T040, T066, T068 |
| FR-031 | T010, T011, T068 |
| FR-032 | T069 a T071 |
| FR-033 | T010, T070, T071 |
| FR-034 | T070, T071 |
| FR-035 | T010, T073, T074, T076 |
| FR-036 | T076 |
| FR-037 | T073 a T077 |
| FR-038 | T074, T076, T077 |
| FR-039 | T010, T074, T077 |
| FR-040 | T033, T047, T081 |
| FR-041 | T033, T047, T081 |
| FR-042 | T014, T015, T059, T063, T101 |
| FR-043 | T014, T015, T063 |
| FR-044 | T031, T032 |
| FR-045 | T026 a T028, T087, T101 |
| FR-046 | T026, T027, T087 |
| FR-047 | T020, T034, T094 |
| FR-048 | T014, T023, T024, T026 |
| FR-049 | T019, T020, T082, T094 |
| FR-050 | T052, T057, T058, T062, T063, T067, T068, T071, T076, T077, T079 |
| FR-051 | T047, T057, T076, T084, T095 |
| FR-052 | T048, T049 |
| FR-053 | T084 e a [tabela 4.5](#casos-da-workflow-45-por-ação) |
| FR-054 | T002 a T005 |
| SC-001 | T102 |
| SC-002 | T082, T104 |
| SC-003 | T011, T034, T094 |
| SC-004 | T021 |
| SC-005 | T020 |
| SC-006 | T082, T100, T104 |
| SC-007 | T016, T040 |
| SC-008 | T084, T095 |
| SC-009 | T015, T101 |
| SC-010 | T027 |

## Achados do analyze

Saída do `/speckit-analyze` sobre spec, plano, research, data-model, contratos e tarefas
(02/12/2026). O que cabia dentro de `tasks.md` foi corrigido na primeira passada; A1 a A5 foram corrigidos
também no plano, no research, no data-model e no rpc.md depois da decisão do orquestrador
(02/12/2026). A spec não foi mexida.
Cobertura: os 54 FR e os 10 SC têm pelo menos uma tarefa (100%); toda tarefa serve a uma
história, a uma regra da constitution ou a um portão do dono; nenhum marcador pendente;
nenhum conflito com a constitution que fique sem tarefa. O ADR novo do plano foi renumerado
de 0036 para **0037** no `plan.md` e no `research.md` (o 0036 é `0036-ci-base-por-area.md`).

| ID | Gravidade | Onde | Achado | Como ficou | O que muda fora daqui |
|---|---|---|---|---|---|
| A1 | alta | data-model §1 e rpc.md §1 (identidade por `update` direto com `logo_path` e `cover_path`) contra a constitution VII e o FR-038 | a constitution e o FR-038 pedem a declaração em logo e capa; o banco da 004 já trata logo e capa como `catalog_photos` (`photo_kind` `logo` e `cover`, pelo `add_photo` com a declaração, e um gatilho mantém as colunas). Os contratos dão a entender que a tela grava os caminhos direto, sem declaração | T074 e T076 mandam logo e capa pelo `add_photo` com a declaração; o `update` direto fica só para texto e cor | corrigido no data-model §1 e no rpc.md §1 (decisão do orquestrador, 02/12/2026) |
| A2 | média | research R11 e plano (Technical Context): "as mesmas versões, já no lockfile do workspace" | só o `image` 4.13.1 está no `pubspec.lock` (transitivo); o `image_picker` ainda não entrou (o app da cliente espera a prova no celular) | T072 avisa que o Negócios pode ser o primeiro a trazê-lo; o ADR-0037 (T089) cita a conferência do ADR-0035 | corrigido no research e no plano |
| A3 | baixa | research R13 ("Cinco features") e R17 ("as dez telas") contra o plano e o app.md (seis features, doze telas) | contagem desatualizada; a sexta feature é `salon_changes` | as tarefas seguem o plano (seis features, NGW-06 a NGW-17) | corrigido no research |
| A4 | baixa | plano, "Documentos a atualizar" (ARCHITECTURE como pedido ao orquestrador) contra a tabela de frentes (`docs/**` com a frente de documentos) | dono do arquivo ambíguo | T090 deixa com a frente D, como a 007 (T104 de lá) | confirmado pelo orquestrador: frente D |
| A5 | baixa | rpc.md (`get_salon_services` e `get_salon_team` com segundo parâmetro opcional) contra o data-model §3 (um parâmetro só) | assinatura diferente entre os dois documentos | T010 segue o rpc.md (o formulário precisa do serviço completo) | corrigido no data-model |
| A6 | info | constitution I ("políticas e GRANT na mesma migration") contra `private.salon_catalog_edits` e `appointment_flag_reviews` "sem política e sem GRANT" | padrão da casa desde a 006 e a 007 (só funções `security definer` leem), com a exceção documentada na guarda do `000_foundation` | T029 e T037 somam as tabelas à exceção; `appointment_flag_reviews` tem `establishment_id` e isolamento no `070` | nenhum |
| A7 | info | plano, fase 0 (`WallClockTime`, códigos e seed na fase 0) | para cada pasta ter uma frente só, códigos e `WallClockTime` ficam na frente B (T043, T044) e o seed na A (T009), como a 007 (achado A7 de lá) | já no arquivo | nenhum |
| A8 | info | spec, "O que já existe", "O que o dono providencia" (item 2) e Dependências | a F30 aparece esperando o "pode enviar"; ela está na nuvem desde 02/12/2026 | nenhuma tarefa espera a F30; T092 leva o texto ao orquestrador | o orquestrador atualiza as três linhas da spec |
| A9 | baixa | plano, princípio VIII ("item de menu desligado no `config/<flavor>.json`") | o nome da chave não estava definido e o config do Negócios publicado é da spec 010 | T045 cria `SALON_SETTINGS_ENABLED` (nome proposto); T102 liga onde a 010 decidir | a 010 diz onde o config publicado é escrito |
| A10 | baixa | SC-006 (95% das medições em até 60 s) | nenhum evento do PostHog mede o tempo até a cliente ver; a garantia vem da leitura nova ao abrir (spec 004), sem cache | T100 mede à mão; T104 revê no beta com o dono | nenhum |

Não conferido nesta passada: nada foi rodado (só documentos). As versões e a idade do
`image_picker` e do `image` são conferidas de novo em T072; a forma exata dos códigos que já
existem no `ConflictCodes` e do `rpc_fixtures_test.dart`, em T043 e T083.
