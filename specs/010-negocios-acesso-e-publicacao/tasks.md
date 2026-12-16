---
description: "Tarefas da spec 010: Horélia Negócios, primeiros passos, acesso da equipe e publicação na web"
---

# Tasks: Horélia Negócios: primeiros passos, acesso da equipe e publicação na web

> **Vale desde 03/12/2026.** O dono mandou seguir com o Negócios ("bora continuar mão na massa"), em resposta ao pedido de aprovação dos planos 008, 009 e 010 como recomendado. Parte das escolhas recomendadas do plano
> ([checklists/escolhas-do-plano.md](checklists/escolhas-do-plano.md)):
>
> - **P1-A**: a tela "Dados do salão" sai sem o mapa; até as chaves do Google Maps existirem, a
>   Horélia põe o ponto na análise (`salon set-location`).
> - **P2-A**: a sessão do "computador do salão" vale só para a aba em que a pessoa entrou
>   (`sessionStorage`).
>
> Cada tarefa que mudaria com outra resposta leva a marca **(P1)** ou **(P2)** e diz o que muda.
> As 8 escolhas da spec já estão na opção A (respondidas em 02/12/2026,
> [escolhas-do-dono.md](checklists/escolhas-do-dono.md)).

**Input**: documentos de `specs/010-negocios-acesso-e-publicacao/` ([plan.md](plan.md),
[spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md),
[contracts/](contracts/), [quickstart.md](quickstart.md)).

**Prerequisites**: spec aprovada pelo dono em 02/12/2026 (8 escolhas na A); plano escrito,
esperando a aprovação do dono (T001). A ordem de construção combinada é **009, depois 008,
depois 010**: o que a 010 precisa das outras duas aparece como **Espera a 009: …** ou
**Espera a 008: …**.

**Tests**: obrigatórios (constitution, princípio III; `CLAUDE.md`, seções 7 e 11). Cada
migration entra no mesmo commit que o pgTAP dela; as duas tabelas com `establishment_id`
(`onboarding_skips`, `establishment_terms_acceptances`) entram na varredura de isolamento entre
salões (`070`), e as tabelas da pessoa (`web_push_subscriptions` e as `private.*` do segundo
fator e da sessão) têm provado que ninguém do salão as lê (FR-054); cada ViewModel novo ou tocado
tem `bloc_test` em todos os estados; cada tela tem widget test de carregando, vazio quando
couber, sem internet, erro e sucesso, com teclado (ordem de foco, foco visível, Enter e Esc),
leitor de tela, fonte 2,0 e toque de 48; cada ação tem os casos da `WORKFLOW.md` 4.5 que se
aplicam ([tabela no fim](#casos-da-workflow-45-por-ação)); cada function tem `deno test` com
Auth, `fetch`, banco e serviço de push falsos.

**Organização**: a fase 0 junta a aprovação, as pranchas, a prova curta e a base das outras
specs. As fases 1 a 6 são as **seis frentes de implementação**, que correm ao mesmo tempo sem
mexer nos mesmos arquivos ([Frentes](#frentes-de-implementação)). A fase 7 é a integração, a
revisão de segurança e a nuvem; a fase 8 liga, uma a uma, as peças que esperam o dono. Dentro de
cada frente, a tarefa leva o rótulo da história que serve; a sem rótulo é transversal.

## Formato: `[ID] [P?] [Story] Descrição`

- **[P]**: pode rodar em paralelo dentro da frente (arquivo diferente, sem dependência pendente)
- **[Story]**: história da spec. [US1] = US-100 convite da dona e primeira entrada,
  [US2] = US-101 primeiros passos, [US3] = US-102 convidar a equipe e papéis,
  [US4] = US-103 tirar o acesso, [US5] = US-104 segurança do painel, [US6] = US-105 resumo,
  [US7] = US-106 Negócios no ar, [US8] = US-107 avisos no navegador,
  [US9] = US-108 dados do salão, [US10] = US-109 acesso da profissional ligado ao cadastro
- **Espera o dono**: a tarefa só começa (ou só termina) com algo que só o dono faz, com o nome
  exato do que falta. **Espera Tnnn**: depende de uma tarefa de outra frente, já integrada na
  `main` ou trazida para a branch da frente pelo orquestrador. **Espera a 009 / a 008**: depende
  de uma entrega dessas specs (os números de tarefa delas entram quando os `tasks.md` delas
  forem aprovados).
- "M1" a "M9" são as migrations desta spec, na ordem do plano. Caminhos a partir da raiz.
  `negocios/` = `apps/negocios/lib/features/`, `negocios-app/` = `apps/negocios/lib/app/`,
  `negocios-test/` = `apps/negocios/test/`, `cliente/` = `apps/cliente/lib/features/`,
  `cliente-test/` = `apps/cliente/test/features/`, `db-tests/` = `supabase/tests/database/`,
  `fn/` = `supabase/functions/`, `tool/` = `tools/catalog_import/`.

## O que vem das specs 009 e 008, tarefa por tarefa

| Precisa de | Por quê | Tarefas da 010 |
|---|---|---|
| **o banco da 009 e da 008 na base** (migrations depois de `20261202130100`) | as migrations da 010 vêm depois na linha do tempo; a M5 recria a porta do salão por onde passam as funções delas, e o pgTAP `184` roda as suítes delas | T007 monta a base; toda a frente A parte dela; T033 roda as suítes `160` a `168` das duas |
| **a 009: `save_staff_member` e o limite do plano no cadastro** | "convidar como profissional nova" cria o cadastro pela regra da 009 (FR-059) | T012, T083 |
| **a 009: a casca do salão (`SalonShell`, NGW-06), o menu e o `UnsavedChangesGuard`** | a 010 põe os itens dela no menu e as faixas na casca; a versão nova não recarrega por cima de um formulário | T067, T068 |
| **a 009: as rotas tipadas `/e/:id/services`, `/team`, `/team/new`, `/hours`, `/time-off`, `/rules`, `/identity`, `/photos`** e a NGW-10 (ficha da profissional) | a lista de primeiros passos abre essas telas; o bloco "Acesso ao Negócios" entra na ficha | T077, T078, T083 |
| **a 009: a chave `SALON_SETTINGS_ENABLED`** (proposta no `tasks.md` dela para esconder o menu novo) | a 010 publica o Negócios; a chave é **ligada no Negócios publicado em T116** | T078 (sem a chave, os itens mostram "A Horélia preenche para você"), T101 (o job leva a chave), T116 |
| **a 009: a gravação de "regras conferidas"** | o recomendado `agenda_rules` sai do banco; sem ela, só sai por "pular" | T025 |
| **a 008: a marca de quem fez a ação no aviso** ("agendado pelo salão") | quem fez não recebe o aviso no navegador (FR-043) | T040, T041 |

## Regras de toda migration (frente A)

- Arquivos `<ts>_add_access_types.sql`, `<ts>_add_owner_invitation_and_invitation_emails.sql`,
  `<ts>_add_registration_rpcs.sql`, `<ts>_add_onboarding.sql`, `<ts>_add_salon_gate.sql`,
  `<ts>_add_establishment_terms.sql`, `<ts>_add_trial_and_summary.sql`, `<ts>_add_web_push.sql`
  e `<ts>_add_access_account_effects.sql`, com o carimbo depois da última migration da 008 na
  base (T007). Nenhuma foi aplicada: se a `main` ganhar outra migration antes da integração, o
  carimbo sobe (depois de aplicada, nunca).
- Toda tabela nova nasce na mesma migration com `enable row level security`, **sem política e
  sem GRANT** para `anon` e `authenticated`; leitura e escrita só por função.
- Toda função nova ou recriada: `security definer`, `set search_path = ''`, nomes qualificados,
  `revoke execute ... from public, anon` e o `grant` exato do [rpc.md](contracts/rpc.md) (as
  `private.*` sem GRANT); recusa com `raise exception '<codigo>'` (ADR-0019), `not_found` com
  `errcode = 'P0002'`, `forbidden` com `42501`.
- Função recriada parte **da versão mais nova** (a da 008 ou da 009 quando elas recriaram) e só
  acrescenta; o pgTAP da spec dona continua verde.
- Tempo: o cálculo recebe `p_now timestamptz` quando dá; validade do convite, teste e meses do
  resumo sempre no fuso do salão (`private.local_date`, `private.local_day_start`).
- Toda ação nova grava o `audit_log` com as ações da migration 1 ([data-model.md](data-model.md#tipos-e-valores-novos-migration-1)), sem e-mail em claro
  (`private.mask_email`) e com documento mascarado (FR-022).
- Validação: `npx supabase db reset`, `npx supabase test db` e
  `npx supabase db lint --schema public,private --fail-on error`, tudo verde. Na sessão do
  Claude: `dockerd` e `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`; sem Docker, a prova fica
  com o CI e o relatório avisa.
- Commit próprio `feat(db): ...`, com o pgTAP no mesmo commit e `Refs:` dos FR e US.
- Arquivos divididos com specs anteriores (`000_foundation`, `070_isolation`,
  `093_account_cleanup`, `128_notifications`, `131_account_and_closing`,
  `supabase/tests/fixtures/generate.psql`, `supabase/seed.sql`, `supabase/config.toml`): só
  acrescentar, num bloco por migration, sem reordenar.
- **O Claude nunca aplica migration na nuvem.** A frente A trabalha só na branch dela; o banco
  chega à nuvem pelo push na `main`, depois da revisão de segurança independente (T107) e do
  "pode enviar" do dono (T108).

## Regras de toda tarefa de app (frentes C, D e E)

- MVVM do ADR-0024; repositório devolve `Result` e passa por `guardSupabase` (ADR-0019);
  service só embrulha a fonte (Supabase, Auth MFA, `dart:js_interop`, WebView), sem regra.
- `domain/` em Dart puro. O app nunca decide papel, segundo passo, sessão viva, versão mínima,
  termos ou o que falta: mostra o que `get_my_access`, `get_onboarding_state` e as outras
  funções devolvem (regra 17, FR-009, FR-017).
- Instantes em UTC convertidos com o fuso do salão; "hoje", validade e mês vêm do `Clock`
  injetado e do fuso do salão, nunca do aparelho.
- Textos só pelo ARB, **num bloco só** da frente; rotas, DI raiz e exportações: só acrescentar,
  num bloco, sem reordenar (WORKFLOW 2.7).
- Cores, fontes e espaços só pelos tokens do `horelia_ui`.
- Nenhum e-mail, código (de entrada, do app autenticador ou de recuperação), token de convite,
  id de convite, id de pessoa ou de salão em claro em log, Sentry ou PostHog (FR-051, ADR-0023).
- **Pacote novo** (regra de 01/12/2026): versão exata (sem `^`), publicada pelo menos 14 dias
  antes, anotada no commit e no ADR-0039. Nesta spec, só `webview_flutter` no app da cliente.
- Antes de declarar pronto: `melos run gen`, `melos analyze`, `melos run format:check`,
  `melos run test:coverage` (80% em `domain` e `ui`).

---

## Phase 0: Aprovação, pranchas, prova curta e base (fase 0 do plano)

**Purpose**: o que precisa existir antes do código que depende disso. Cada item trava só as
tarefas listadas nele.

- [x] T001 **Feito em 03/12/2026: plano aprovado pelo dono com P1-A e P2-A (o "bora continuar mão na massa" dele, lido como "como recomendado"). As frentes da 010 abrem depois da 009 e da 008; duas regras de produto seguem abertas com o dono (limite de profissionais no teste grátis e a base da taxa de cancelamento tardio).** Texto original: Aprovar o [plan.md](plan.md) e responder P1 e P2
  ([escolhas-do-plano.md](checklists/escolhas-do-plano.md)). Até lá este arquivo é rascunho e
  nenhuma frente abre; se a resposta não for a recomendada, o orquestrador refaz as tarefas
  marcadas (P1) ou (P2) antes de abrir as frentes
- [x] T002 **Aprovado pelo dono em 07/12/2026** (passo a passo, item 8: pranchas e textos como estão; ajustes na rodada de design). **Espera o dono.** Pranchas **NGW-30 Convite**, **NGW-31 Segundo passo**,
  **NGW-32 Termos do estabelecimento**, **NGW-33 Primeiros passos**, **NGW-34 Dados do salão**
  (com o estado "mapa desligado" da P1-A), **NGW-35 Acesso da equipe**, **NGW-38 Faixas e menu
  do painel** e os ajustes da **NGW-01** e **NGW-02**, com os estados da tabela do
  [app.md](contracts/app.md#telas-novas-e-ajustadas-ngw-30-a-ngw-39). A NGW-38 leva os itens de
  menu das três specs e é um ajuste da NGW-06 da 009, dona da casca e do menu (decisão do orquestrador em 03/12/2026). **Trava só as
  telas**: T068, T070, T071, T072, T073, T075, T078, T080, T082; domínio, dados, ViewModels e
  testes com falsos não esperam
- [x] T003 **Aprovado pelo dono em 07/12/2026** (passo a passo, item 8: pranchas e textos como estão; ajustes na rodada de design). **Espera o dono.** Pranchas **NGW-36 Resumo** e **NGW-37 Avisos no navegador**
  (podem ir com a NGW-38). **Trava só** T085 (tela) e T087 (tela)
- [x] T004 **Aprovado pelo dono em 07/12/2026** (passo a passo, item 8: pranchas e textos como estão; ajustes na rodada de design). **Espera a 009 e o dono.** Bloco "Acesso ao Negócios" na prancha da **NGW-10**
  (ficha da profissional), com as quatro situações do FR-062 e "Dar acesso", "Tirar acesso",
  "Devolver". **Trava só T083**
- [x] T005 **Feito em 16/12/2026 (F110, ramo `docs/f110-boards`):** revisão contra os padrões.
  Corrigido no código: títulos dos cartões da NGW-39 em `headline`, "Obrigatório para..." numa
  legenda própria, margem da página 24 (larga) e 16 (celular), a confirmação de "Sair deste
  salão" no mesmo molde das outras da página e, na cliente, a falha de "Sair de todos" num aviso
  de erro, como na exclusão. Os desvios que mudam comportamento ou pedem texto novo ficaram
  listados para o dono (relatório da F110 ao orquestrador).
  Orquestrador: revisar, sem prancha, a **NGW-39 Conta e segurança** e o "Sair de todos
  os lugares" do app da cliente (ajustes no padrão existente). **Trava só** a parte visual de
  T076 e T061
- [x] T006 Prova curta na pilha local (frente própria, só scratch, nada vai para a `main`),
  com o resultado escrito para os ADRs (T098): (a) TOTP do Supabase, `aal` e `amr` do `totp` no
  token depois do `verify`, e a idade do `amr` renovada a cada `verify`; (b) quais chamadas do
  Auth o CAPTCHA cobre (`/otp` sim; `/verify` a conferir) com a chave de teste; (c) o
  `supabase_flutter` na web guardando a sessão no `sessionStorage` por um `LocalStorage` próprio
  **(P2: com a B, provar também a passagem entre abas)**; (d) o Turnstile num `WebView` Android
  invisível devolvendo o token; (e) Web Push no Chromium com um service worker próprio na raiz
  ao lado do `flutter_service_worker.js`. Trava: (a) T029, T050, T074; (b) T057, T112; (c) T058;
  (d) T060; (e) T087, T100
  - (a), (b), (c) e (e) feitos na F83 em 07/12/2026 (resultado nos ADR-0038 a 0040); (d) não
    provado: roteiro no ADR-0039 para a bancada no celular. Destrava T029, T050, T074, T057,
    T112, T058, T087 e a parte da T100 que dependia de (e); a T060 espera o roteiro (d).
- [x] T007 **Feito em 07/12/2026: `wip/db-008-stack` (`209b4005`), com o lote, a 009 e a 008 por cima da `main` local; a numeração vai em `decisions.md`.** Orquestrador: montar `base/010-impl` a partir da `main` com o banco da 009 e da 008
  (**Espera a 009 e a 008: migrations na `main` ou nas branches delas**). A frente A parte daí.
  Pelo plano, a M5 (porta do salão) pode ser feita antes da 008, ligada com
  `salon_second_step = false`: se o orquestrador quiser, T028 a T034 sobem numa base só com a
  009 (decisão em T106)
- [x] T008 **Respondido pelo dono em 07/12/2026: sim** (aceita até 1 hora no app da cliente). Decidir se aceita que, no app da cliente, "Sair de todos os
  lugares" valha **em até 1 hora** (o tempo do token), e não na consulta seguinte como diz o
  FR-029; no Negócios, vale na consulta seguinte. **Recomendação: aceitar**, porque fechar na
  hora pediria a conferência da porta do salão em todas as leituras da cliente, e o risco é
  pequeno (o celular da cliente, uma hora). O orquestrador leva ao dono; o FR-029 não muda aqui.
  **Trava só** o texto da confirmação em T061 e T076 (com "não", volta ao plano)

As colisões entre as três specs já estão decididas (decisão do orquestrador em 03/12/2026): cenários de ponta a ponta 009 = E50 a
E59, 008 = E60 a E69, **010 = E70 a E79**; pgTAP 009 = `160` a `169`, 008 = `170` a `179`,
**010 = `180` a `189`**; cenários de disputa 009 = 16 a 18, 008 = 19 a 28, **010 do 29 em
diante**; a 009 é dona da casca e do menu (`SalonShell`, NGW-06), e a NGW-38 é um ajuste dela;
um guarda só para "texto digitado", o `UnsavedChangesGuard` da 009.

**Checkpoint**: plano aprovado e base montada. As frentes abrem.

---

## Phase 1: Frente A · banco (fases 1 a 3 do plano: M1 a M9, pgTAP, respostas de exemplo)

**Purpose**: toda regra desta spec no banco, provada. **Precisa de** T001 e T007. Não espera
prancha nem nada do dono.

### M1 `<ts>_add_access_types.sql`

- [x] T009 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** M1: `notification_kind` ganha `invitation_sent`, `establishment_submitted`,
  `establishment_approved`, `establishment_returned`, `trial_ending`, `trial_ended`,
  `second_factor_reset`; a audiência ganha `invitee` e `platform`; o canal ganha `web_push`;
  `private.legal_document_versions.kind` ganha `establishment_terms` e a coluna
  `change_summary text`; as 14 ações novas do `audit_log` do data-model, em
  `supabase/migrations/<ts>_add_access_types.sql`
- [x] T010 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] Ampliar `db-tests/000_foundation.test.sql`: os valores novos existem; nenhuma
  função nova sem `search_path = ''` nem com GRANT a `anon` (as guardas gerais já varrem; o
  teste fixa os nomes)

### M2 `<ts>_add_owner_invitation_and_invitation_emails.sql`

- [x] T011 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US1] M2: colunas de `public.invitations`: `issued_by_platform boolean not null
  default false` (o `check` `role <> 'owner'` vira `role <> 'owner' or issued_by_platform`),
  `email_masked text` (gravado na criação por `private.mask_email`), `email_erased_at
  timestamptz`, `replaced_by uuid` (FK para `invitations`), `last_email_at timestamptz`; backfill
  de `email_masked` nos convites que existem
- [x] T012 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US3] [US10] M2: `create_invitation` recriada a partir da versão mais nova: recusa
  `already_invited` (pendente para o mesmo e-mail no salão), `establishment_suspended` (FR-047)
  e `establishment_closed`; grava `email_masked`; com e-mail, `invitation_sent` na fila
  (audiência `invitee`, chave de deduplicação por convite); o limite do plano conferido quando o
  convite cria o cadastro no mesmo passo (**Espera a 009: `save_staff_member`** e o gatilho de
  limite; `staff_limit_reached` com o plano seguinte, FR-021); profissional sempre com
  `staff_member_id` (FR-059)
- [x] T013 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US3] M2: `resend_invitation(p_invitation_id) returns table(invitation_id uuid, token
  text)`: dona, ou admin para o convite de dona; cancela o antigo (`replaced_by`), cria um novo
  com mais 7 dias, o mesmo papel e cadastro; e-mail na fila; `invitation_not_pending` se o antigo
  já foi aceito; histórico `invitation.resent`
- [x] T014 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US1] M2: `get_invitation(p_invitation_id)` e `get_invitation_by_token(p_token)`
  `returns jsonb`: `state` (`pending`, `expired`, `cancelled`, `used`, `other_email`,
  `establishment_closed`), `establishment_name`, `role`, `expires_at`, `expires_on_local` (dia no
  fuso do salão), `invited_by_name`, `email_masked`; nada além do nome do salão fora de
  `pending` (FR-005); id ou token inexistente: `not_found`
- [x] T015 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US3] [US10] M2: `list_team_access(p_establishment_id)`: só a dona; por pessoa e por
  cadastro, `{staff_member_id, display_name, membership_id, role, access: none|invited|awaiting|
  active|inactive, invitation: {id, expires_at, email_masked, email_failed}}` (FR-062);
  `email_failed` lido da entrega da fila
- [x] T016 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US1] M2: `admin_create_establishment_draft(p_name, p_kind, p_owner_email) returns
  table(establishment_id uuid, invitation_id uuid, token text)` (rascunho sem dona + convite de
  dona `issued_by_platform`); `admin_invite_owner(p_establishment_id, p_email)`;
  `admin_import_catalog` recriada **uma vez só, aqui** (decisão do orquestrador em 03/12/2026): aceita `owner_email` sem conta
  (cria sem dona e chama `admin_invite_owner`) e recusa `p_submit = true` com
  `submit_is_owner_only` (FR-001, FR-003; fim da exceção da 004). O gatilho `memberships_keep_owner` continua valendo só
  para salão com vínculo
- [x] T017 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US1] M2: `accept_invitation` recriada: aceita o convite de dona e cria o vínculo
  `owner` ativo na hora; histórico do convite, do aceite e de quem agiu (FR-002); o resto igual
- [x] T018 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** M2: `private.erase_expired_invitation_emails()` e a tarefa diária
  `invitations-erase-emails` (`17 5 * * *`): `email = null`, `email_erased_at = now()` 30 dias
  depois de vencido, cancelado ou recusado; histórico `invitation.email_erased` sem o e-mail
  (FR-049)
- [x] T019 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] [US1] `db-tests/180_owner_invitation.test.sql`: rascunho pelo admin, convite de
  dona, aceite vira dona ativa, outro e-mail (`invitation_email_mismatch`), vencido no fuso,
  cancelado, já usado, salão encerrado; `get_invitation*` sem dados além do nome; importação
  com e-mail sem conta; só admin cria
- [x] T020 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] [US3] [US10] `db-tests/181_team_invitations.test.sql`: mandar de novo,
  `already_invited`, salão suspenso e encerrado, limite do plano com o plano seguinte, gerência
  que não atende fora do limite, um cadastro com no máximo uma conta e uma conta com no máximo um
  cadastro por salão (SC-012), `list_team_access` nas cinco situações, só a dona, retenção do
  e-mail aos 30 dias com relógio de teste

### M3 `<ts>_add_registration_rpcs.sql`

- [x] T021 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US9] M3: `get_establishment_registration(p_establishment_id) returns jsonb` (dona
  tudo; gerência só `name`, endereço e `whatsapp_e164`; profissional `forbidden`, FR-056);
  `save_establishment_registration(p_establishment_id, p_public jsonb, p_private jsonb,
  p_request_id uuid) returns jsonb` (só a dona, uma transação, gatilhos de validação de hoje,
  `establishment.registration_updated` com documento mascarado, devolve o cadastro e
  `missing_requirements`, `p_request_id` idempotente); `set_establishment_listed(p_establishment_id,
  p_listed)` (`establishment_not_approved`, histórico `establishment.listed_changed`, FR-058). A
  010 só escreve as colunas dela (nome, tipo, documento, endereço, ponto, WhatsApp, e-mail de
  contato, fuso, endereço na web); as da 009 ficam com a 009
- [x] T022 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US9] **(P1)** M3: `admin_set_establishment_location(p_establishment_id, p_lat,
  p_lng, p_reason)`: só admin com o segundo passo, motivo obrigatório, histórico. Com a P1-B ou
  C, esta função sai (com a C, `save_establishment_registration` aceita latitude e longitude
  digitadas)
- [x] T023 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] [US9] `db-tests/182_registration.test.sql`: leitura por papel, escrita só da
  dona, documento mascarado no histórico, CPF e CNPJ alfanumérico, endereço na web reservado e
  repetido, `listed` só aprovado, salão encerrado recusa, `p_request_id` repetido não grava duas
  vezes, `missing_requirements` devolvido (SC-013)

### M4 `<ts>_add_onboarding.sql`

- [x] T024 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US2] M4: `public.onboarding_skips` (`establishment_id`, `profile_id`, `item text
  check (item in ('invite_team','web_notifications','install','agenda_rules'))`, `skipped_at`,
  `created_at`, `updated_at`; PK (`establishment_id`, `profile_id`, `item`); FK composta com
  `memberships`), RLS ligada, sem GRANT
- [x] T025 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US2] M4: `get_onboarding_state(p_establishment_id) returns jsonb` (só a dona tudo:
  `status`, `required` com as 11 chaves agrupadas em `registration`, `catalog`, `hours`,
  `identity`, `recommended` com `done` calculado no banco e `skipped`, `return_reason` do
  histórico, `submitted_at`, `approved_at`, `listed`; outros papéis só `status`, FR-013);
  `skip_onboarding_item(p_establishment_id, p_item, p_skip)`. `agenda_rules` feito quando a 009
  grava a conferência (**Espera a 009: gravação de "regras conferidas"**; sem ela, só por pular)
- [x] T026 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US2] M4: `submit_establishment_for_review` recriada (`establishment_submitted` na
  fila, audiência `platform`; `establishment.submitted`; continua recusando
  `establishment_incomplete` com as chaves e `invalid_status_transition` no segundo envio);
  `approve_establishment` e `return_establishment_to_draft` recriadas com `establishment_approved`
  e `establishment_returned` (com o motivo) na fila para o e-mail de contato; `admin_set_listed`
  só para moderação com motivo obrigatório (FR-003; a recusa do `p_submit` da importação já
  entrou em T016, na M2)
- [x] T027 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] [US2] `db-tests/183_onboarding.test.sql` e bloco em `db-tests/070_isolation.test.sql`
  para `onboarding_skips`: estado por papel, pular vale só para aquela dona, envio incompleto com
  as chaves, envio duplo, devolução com motivo, aprovação, e-mails na fila sem dado de cliente,
  fim da exceção da importação

### M5 `<ts>_add_salon_gate.sql`

- [x] T028 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US5] M5: `private.shared_device_sessions`, `private.second_factor_recovery_codes`
  (`code_hash` por `crypt` com `gen_salt('bf')`), `private.second_factor_attempts`,
  `private.app_compatibility` (`negocios`, `min_build`), `private.security_switches`
  (`salon_second_step` e `admin_second_step` nascem `false`), com as colunas do data-model
- [x] T029 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US5] M5: `private.session_is_live()`, `private.second_step_ok()` (`aal2` e `amr` do
  `totp` com menos de 30 dias; **Espera T006 (a)**), `private.client_build_ok()` (lê
  `x-horelia-build`; sem o cabeçalho vale)
- [x] T030 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US5] M5: `private.require_salon_member`, `private.establishment_ids_for` e
  `private.has_role` recriadas com as três recusas, nesta ordem: `session_ended`,
  `client_outdated`, `second_step_required` (só `owner` e `manager`, só com
  `salon_second_step` ligada); `private.is_platform_admin` exige o segundo passo com
  `admin_second_step` ligada (FR-027); `change_membership_role`, `deactivate_membership`,
  `reactivate_membership` e `leave_establishment` passam pela porta
- [x] T031 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US5] M5: `get_my_access(p_establishment_id)` (nunca recusa pelos estados; não é da
  equipe: `not_found`), `list_my_establishments` recriada (`second_step_needed` por salão e o
  convite de dona), `mark_shared_device_session() returns {expires_at}` **(P2: com a B, igual;
  só o app muda)**, `sign_out_everywhere()` (histórico `session.signed_out_everywhere`)
- [x] T032 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US5] M5: `create_recovery_codes()` (só `aal2`; apaga o lote anterior; 10 códigos uma
  vez), `private.use_recovery_code`, `private.record_second_step_attempt` (5 erros: trava 15
  min; acerto zera), `private.reset_second_factor`, `admin_reset_second_factor(p_email,
  p_reason)` (marca o pedido; `second_factor_reset` na fila para a pessoa); históricos
  `second_factor.*`
- [x] T033 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] [US5] `db-tests/184_salon_gate.test.sql`: sessão apagada recusa na consulta
  seguinte; computador do salão depois de 8 horas (relógio de teste); segundo passo por papel e
  por chave (a Júlia gerente num salão e profissional no outro); `amr` com 31 dias; versão do
  painel abaixo do `min_build`; admin sem segundo passo com a chave ligada; uma função de cada
  spec (005, 007, 008, 009) por papel; e **as suítes inteiras da 005, 007, 008 e 009 verdes no
  mesmo commit** (SC-003, SC-005, SC-006)
- [x] T034 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] [US5] `db-tests/185_recovery_codes.test.sql`: lote de 10, uso único, hash que não
  volta por nenhuma função, novo lote apaga o anterior, trava conta os códigos de recuperação

### M6 `<ts>_add_establishment_terms.sql`

- [x] T035 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US1] M6: `public.establishment_terms_acceptances` (colunas e único do data-model,
  RLS sem GRANT); `accept_establishment_terms(p_establishment_id, p_terms_version,
  p_privacy_version)` (só a dona; `terms_version_outdated`; histórico
  `establishment_terms.accepted`); `private.current_establishment_terms()` (**sem versão
  publicada, nada é pedido**); `admin_publish_legal_version(p_kind, p_version,
  p_change_summary)`; `get_my_access` passa a devolver `terms`, `terms_version`,
  `privacy_version` e `change_summary` (dona: termos do estabelecimento; outros: termos da conta
  da spec 003)
- [x] T036 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] [US1] `db-tests/186_establishment_terms.test.sql` e bloco no `070`: aceite, versão
  nova pedida de novo com o resumo, versão mudada no meio, sem versão publicada nada é pedido,
  dona de dois salões aceita por salão, isolamento

### M7 `<ts>_add_trial_and_summary.sql`

- [x] T037 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US6] M7: `subscriptions` ganha `trial_starts_on date`, `trial_ends_on date`,
  `activated_at timestamptz`; gatilho na primeira aprovação (dia no fuso do salão; aprovação
  depois de suspensão não reinicia; `subscription.trial_started`); `admin_activate_plan`,
  `admin_extend_trial(p_establishment_id, p_days, p_reason)`; `get_salon_summary(p_establishment_id,
  p_year, p_month)` (só dona e admin; `invalid_month`; taxa nula sem atendimento terminado;
  `over_limit`); tarefa `subscriptions-trial-notices` (`37 11 * * *`) com `trial_ending` e
  `trial_ended` uma vez cada para a audiência `platform`. Nada trava no fim (FR-033)
- [x] T038 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] [US6] `db-tests/187_trial_and_summary.test.sql`: início na aprovação no fuso
  (aprovação às 23h30 de Brasília), extensão com motivo, avisos uma vez, resumo só da dona,
  gerência e profissional recusadas, mês sem atendimento, mês inválido, acima do limite depois de
  plano menor

### M8 `<ts>_add_web_push.sql`

- [x] T039 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US8] M8: `public.web_push_subscriptions` (colunas do data-model; `endpoint text
  unique`; sem `establishment_id`; RLS sem GRANT); `register_web_push_subscription` (idempotente
  pelo `endpoint`; passa para a conta atual se era de outra) e `unregister_web_push_subscription`
- [x] T040 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [US8] M8: `private.web_push_targets(p_notification_id)` (decidido na entrega: dona e
  gerência ativas sempre, profissional só se o horário é do cadastro dela, fora quem fez a ação
  — **Espera a 008: marca de quem fez** —, fora salão encerrado), `private.web_push_data` (só
  `kind`, ids, `starts_at` UTC, fuso e serviço, FR-044), `claim_notification_deliveries` e
  `finish_notification_delivery` recriadas com `web_push`, `finish_web_push_target` (apaga em 404
  e 410); canal `web_push` **desligado** em `private.notification_channels`
- [x] T041 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] [US8] `db-tests/188_web_push.test.sql`, bloco no `128_notifications` e no `070`:
  inscrição da pessoa ilegível pelo salão (FR-054), destinatários por papel, quem fez não recebe
  (marcado pelo salão na 008), acesso tirado, saiu do salão, salão encerrado, dados sem nome,
  telefone ou recado da cliente, canal desligado termina `skipped` (SC-008)

### M9 `<ts>_add_access_account_effects.sql`

- [x] T042 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** M9: `private.erase_account` apaga `second_factor_recovery_codes`,
  `second_factor_attempts`, `web_push_subscriptions`, `shared_device_sessions` e
  `onboarding_skips` da conta; os aceites dos termos ficam ligados ao perfil anonimizado;
  `get_account_deletion_summary` ganha `second_factor` e `web_push_devices`;
  `private.account_data_export` ganha convites feitos e recebidos (e-mail mascarado), aceites,
  inscrições (rótulo e datas) e se há segundo fator; `kick_account_cleanup` com o passo dos
  fatores TOTP (regra 12 da seção 7, FR-050)
- [x] T043 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] `db-tests/189_access_account_effects.test.sql` e blocos no `131` e no `093`:
  exclusão de dona com outra dona, de profissional (cadastro fica sem login, FR-061), resumo,
  cópia sem segredo nenhum, convites para o e-mail dela cancelados com `email_masked`

### Transversal da frente A

- [x] T044 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** `supabase/config.toml`: `[auth.mfa.totp] enroll_enabled = true`, `verify_enabled =
  true`; `[functions.second-step] verify_jwt = true`; o bloco `[auth.captcha]` com
  `provider = "turnstile"` e a chave secreta **de teste** pública, **com `enabled = false`**
  (ligado só em T112, depois de os três clientes mandarem o token; achado A6)
- [x] T045 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** `supabase/seed.sql`: um rascunho sem dona com convite de dona para a pessoa de teste,
  um salão com Júlia (gerência) e Carla (profissional com cadastro), um convite vencido, uma
  versão de teste dos termos do estabelecimento **só no seed local**, `security_switches` em
  `false`
- [x] T046 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** Respostas de exemplo de cada função nova ou recriada e de cada recusa nova em
  `supabase/tests/fixtures/generate.psql` e `supabase/tests/fixtures/rpc/` (rodar
  `supabase/tests/fixtures/generate.sh`); lidas pelos testes de contrato de T054, T063, T090 e
  T097
- [x] T047 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** [P] [US3] Cenário de disputa **29** em `supabase/tests/concurrency/` (a 010 numera do 29
  em diante): 10 sessões
  aceitando o mesmo convite (e-mail e link) e 10 confirmações da dona: exatamente um vínculo, um
  cadastro ligado a uma conta (SC-012)
- [x] T048 **No ramo `feat/010-db-access` (F91, 07/12/2026; último commit `62811751`); numeração do orquestrador (pgTAP 181 a 190, disputa 33).** Verificação da frente: `db reset`, `test db` inteiro (com as suítes da 005 a 009),
  `db lint`, concorrência; relatório com o que rodou e o que ficou para o CI

**Checkpoint**: M1 a M9 verdes, respostas de exemplo geradas. Fica na branch até T107 e T108.

---

## Phase 2: Frente B · functions (fase 3 do plano)

**Purpose**: segundo passo, e-mails novos e Web Push no servidor. Começa já (com Auth, banco e
serviço de push falsos); o contrato espera T046.

- [x] T049 [P] [US8] `fn/_shared/web_push.ts`: JWT VAPID ES256 e cifra `aes128gcm` (RFC 8291)
  só com WebCrypto, sem biblioteca; `deno test` com os vetores da RFC 8291 e da RFC 8292
  Pronta no ramo `feat/010-functions` (F86, 07/12/2026); entra na `main` depois do banco da 008 e da frente A da 010.
- [x] T050 [P] [US5] `fn/second-step/index.ts` e `handler.ts`: `POST /verify` (`{factor_id,
  code}`; confere a trava; `challenge` e `verify` do Auth **com o token da pessoa**; grava a
  tentativa; `200 {session}` ou `409 {code, locked_until}`), `POST /recover` (`{code}`; trava,
  código, apaga os fatores pelo Auth admin, histórico), `POST /admin-reset` (`{request_id}`);
  entrada validada com zod; nada de código, e-mail ou id de pessoa em log ou Sentry (lista
  branca do ADR-0034); `deno test` com o Auth falso: acerto, erro, 5 erros, trava vencida,
  recuperação usada duas vezes, reset (**Espera T006 (a)** para o formato do token)
  Pronta no ramo `feat/010-functions` (F86, 07/12/2026); entra na `main` depois do banco da 008 e da frente A da 010.
- [x] T051 [P] [US1] [US2] [US6] `fn/dispatch-notifications/`: moldes de e-mail
  `invitation_sent` (salão, quem convidou, papel em palavras simples, validade no fuso do salão,
  botão para `NEGOCIOS_WEB_URL` + `/invite/<id>` ou `/join?token=`; FR-004),
  `establishment_submitted`, `establishment_approved`, `establishment_returned` (com o motivo),
  `trial_ending`, `trial_ended`, `second_factor_reset`; audiências `invitee` e `platform`
  (`HORELIA_OPS_EMAIL` vazio: `skipped`; `NEGOCIOS_WEB_URL` vazio: o convite não sai); nenhum
  dado de cliente (FR-051); `deno test` de cada molde
  Pronta no ramo `feat/010-functions` (F86, 07/12/2026); entra na `main` depois do banco da 008 e da frente A da 010.
- [x] T052 [US8] `fn/dispatch-notifications/`: canal `web_push` com `_shared/web_push.ts`:
  lê `web_push_targets` e `web_push_data`, mensagem `v: 1` do
  [web-e-avisos.md](contracts/web-e-avisos.md#mensagem-de-web-push), `TTL` até o início, `Urgency:
  high`; `201` sucesso, `404` e `410` chamam `finish_web_push_target`, `429` e `5xx` repetem pela
  regra da fila, o resto `failed`; sem `WEB_PUSH_VAPID_PRIVATE_KEY` termina `skipped`; idempotente
  pelo id da entrega; log só com o id da entrega e o código; `deno test` com o serviço de push
  falso (**Espera T049**)
  Pronta no ramo `feat/010-functions` (F86, 07/12/2026); entra na `main` depois do banco da 008 e da frente A da 010.
- [x] T053 [P] `fn/account-cleanup/`: passo novo que apaga os fatores TOTP da conta excluída
  pelo Auth admin, idempotente; `deno test`
  Pronta no ramo `feat/010-functions` (F86, 07/12/2026); entra na `main` depois do banco da 008 e da frente A da 010.
- [x] T054 **Feita pela F106 em 15/12/2026: os testes das funções leem as respostas de exemplo da 010; as de `claim_second_step_attempt` e `release_second_step_attempt` vêm com a F109.** Contrato: os handlers de T050 a T053 leem as respostas de exemplo de T046 (**Espera
  T046**)
- [x] T055 Verificação: `deno fmt --check`, `deno lint`, `deno check --frozen */index.ts`,
  `deno test --frozen --allow-env`
  Pronta no ramo `feat/010-functions` (F86, 07/12/2026); entra na `main` depois do banco da 008 e da frente A da 010.

---

## Phase 3: Frente D · pacotes e app da cliente (fase 4 do plano)

**Purpose**: o que os dois apps e a ferramenta usam (`horelia_core`, `horelia_auth`,
`horelia_data`) e os dois ajustes do app da cliente. **Vai antes das frentes C e E**: o
orquestrador traz T056 a T058 para as branches delas assim que ficarem prontas.

- [x] T056 [P] `packages/horelia_core/`: os 11 códigos novos em `ConflictCodes`
  (`session_ended`, `client_outdated`, `second_step_required`, `second_step_locked`,
  `second_step_invalid`, `already_invited`, `establishment_suspended`,
  `establishment_not_approved`, `terms_version_outdated`, `submit_is_owner_only`,
  `invalid_month`), com teste
  Feito pela F85 em 07/12/2026 (`0b9c2d1a`).
- [x] T057 [US5] [US7] `packages/horelia_auth/`: `requestEmailCode(email, {captchaToken})` (sem
  token e com a chave vazia, como hoje), `signOut({everywhere})` (chama `sign_out_everywhere` e
  `signOut(scope: global)`), `MfaService` (interface no domínio, `enroll`, `challenge`, `verify`,
  `factors`, `unenroll`) com a implementação Supabase em `data/`; testes com falsos (**Espera
  T006 (b)** para saber se o `verifyOTP` também leva o token)
  Feito pela F85 em 07/12/2026 (`2698bd2e`, `ade6209e`): `verifyEmailCode` sem token (T006 b); `captcha_failed` chega como `ServerFailure`; o rodapé do commit do segundo fator cita FR-023 a FR-025, mas vale FR-023 e FR-024 (o FR-025 é a trava, da função).
- [x] T058 [US5] **(P2)** `packages/horelia_data/`: `BrowserSessionStorage` (o `sessionStorage`
  por `dart:js_interop`, import condicional para a web), usado no lugar do `localStorage` quando
  a sessão é de computador do salão; limpa os dois ao sair; o cabeçalho `x-horelia-build` nas
  chamadas quando o app passa o número; testes (**Espera T006 (c)**). Com a P2-B: a sessão passa
  entre as abas por `BroadcastChannel` e some ao fechar a última (mais código e teste)
  Feito pela F85 em 07/12/2026 (`87ae6db8`): `BrowserSessionStorage` e `PanelSessionStorage`; o Negócios precisa chamar `useSharedDevice` em toda entrada, e `HoreliaSupabase.initialize` ganhou `sessionStorage` e `build` (a frente C liga os dois no bootstrap do Negócios; o `CrossTabSignOut` ainda olha o armazenamento seguro).
- [x] T059 [US5] `apps/cliente/pubspec.yaml`: `webview_flutter` na versão exata que cumpre os 14
  dias, conferida contra o Flutter 3.47.9 (**Espera T098**, o ADR-0039)
  Feito pela F85 em 07/12/2026 (`52f224cc`); o build Android `stg` e a checagem das permissões com o pacote novo esperam o CI.
- [x] T060 **Feita pela F101, na `main` desde 15/12/2026 (`7f8a17fe`).** [US5] `cliente/auth/`: `TurnstileService` (WebView invisível com a `turnstile.html`
  publicada pelo Negócios, `?sitekey=`; devolve o token; tempo esgotado ou erro: "Não
  conseguimos confirmar agora. Tente de novo em instantes."; chave vazia desliga), o token no
  pedido de código, o estado "Conferindo…" no ViewModel, as chaves `TURNSTILE_SITE_KEY` e
  `TURNSTILE_PAGE_URL` (`<endereço do Negócios>/turnstile.html`) em
  `apps/cliente/config/*.example.json` (a página só existe depois de T115); textos no ARB; `bloc_test` e widget test (com o desafio aberto em folha, acessível)
  (**Espera T006 (d)** e T059)
- [x] T061 **Feita pela F101, na `main` desde 15/12/2026 (`7f8a17fe`); visual no padrão de "Excluir conta" (T005).** [US5] `cliente/profile/`: "Sair de todos os lugares" em Meus dados, com confirmação,
  regra 13 (trava, toque duplo, falha mantém a tela), volta à entrada sem telas na pilha;
  `bloc_test` e widget test (a parte visual **Espera T005**). O texto da confirmação **Espera
  T008**: com o "sim" do dono, diz que no app da cliente a saída vale em até 1 hora
- [ ] T062 **Escrito pela F101 e ligado no `run.sh` e no `e2e.yml` pela F103 (15/12/2026); falta a primeira rodada no GitHub.** [US7] `apps/cliente/integration_test/e75_turnstile_test.dart`: entrar com a chave de
  teste que sempre passa; com a que sempre falha, a mensagem e nenhum pedido de código (SC-010)
  (roda de verdade em T112, com o CAPTCHA ligado na pilha local)
- [ ] T063 **Em parte: contrato do `horelia_auth` na `main` (F101, `7f8a17fe`) e verificação verde (F106); falta o build `stg`, que o `main.yml` faz.** Contrato e verificação: os mappers do `horelia_auth` leem as respostas de exemplo de
  T046 (**Espera T046**); `melos analyze`, `format:check`, `test:coverage`; build `stg` do app
  da cliente

---

## Phase 4: Frente C · Horélia Negócios (fases 5 e 6 do plano)

**Purpose**: as seis features novas, a porta das rotas, as faixas e as telas NGW-30 a NGW-39.
Começa com os serviços de demonstração e as respostas de exemplo; **Espera T056 a T058** (o
orquestrador traz para a branch). As telas esperam as pranchas (T002, T003, T004).

### Base

- [x] T064 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** Bloco da frente no ARB do Negócios; `apps/negocios/config/*.example.json` com
  `TURNSTILE_SITE_KEY`, `WEB_PUSH_VAPID_PUBLIC_KEY`, `ESTABLISHMENT_TERMS_URL` (vazias desligam);
  leitura em `negocios-app/config.dart`; o número da versão por `--dart-define=NEGOCIOS_BUILD`
  (padrão `0` no desenvolvimento)
- [x] T065 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US1] `negocios/access/`: `EstablishmentsRepository.getAccess` (`get_my_access`) e
  `markSharedDevice`; `InvitationsRepository` (`get`, `getByToken`, `accept`, `acceptLink`);
  entidades, DTOs freezed, mappers e serviço de demonstração; testes unitários dos mappers
- [x] T066 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US5] `negocios-app/router/`: `AccessGate` no `redirect`, nesta ordem:
  `session = ended` → entrada com aviso; `client = outdated` → recarregar; `second_step = enroll
  | verify` → NGW-31; `terms = accept` → NGW-32; rascunho e dona → NGW-33 como inicial; o resto
  → agenda; rotas tipadas novas do [app.md](contracts/app.md#rotas-tipadas-go_router_builder);
  testes unitários da ordem e de cada rota aberta por link (regra 15)
- [x] T067 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US7] `negocios-app/`: `AccessWatch` (a conferência de 5 minutos e ao voltar para a
  aba, tirada da agenda e posta no topo; as telas da 008 e da 009 não fazem a sua),
  `VersionWatch` (lê `version.json` no mesmo ritmo, com `Clock` de teste), a consulta ao
  `UnsavedChangesGuard` da 009 (**Espera a 009: `UnsavedChangesGuard`**; um guarda só, sem
  registro próprio da 010), o cabeçalho `x-horelia-build`; em `client_outdated`, guarda o rascunho
  no `sessionStorage` por rota, mostra "Atualizando o Horélia Negócios para continuar",
  recarrega e devolve o rascunho (FR-040); testes
- [x] T068 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US7] Itens e faixas na casca do salão (**Espera a 009: `SalonShell`, NGW-06**;
  **Espera T002**, NGW-38): itens Primeiros passos, Resumo, Equipe (acesso), Dados do salão e
  Avisos, visíveis por papel (FR-016); faixas versão nova, atualizando, sem internet, suspenso
  (motivo só para a dona), encerrado, teste acabando ou acabado, "Trocar de pessoa" no
  computador do salão; ordem: sem internet, atualizando, suspenso, teste; widget tests de cada
  faixa sozinha e de duas juntas
- [x] T069 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US7] Sem internet (FR-041): a casca troca o conteúdo por "Você está sem internet" e
  "Tentar de novo", nunca uma agenda guardada; volta sozinha quando a rede volta; widget test

### US1 · a dona recebe o convite e entra pela primeira vez

- [x] T070 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US1] [US5] **(P2)** NGW-01 ajustada (**Espera T002**): o Turnstile pelo script de
  `challenges.cloudflare.com` com `dart:js_interop` no modo gerenciado (chave vazia desliga; o
  desafio no lugar do botão; "Não conseguimos confirmar agora…"); "Este é o computador do
  salão" (marca → `BrowserSessionStorage` e `mark_shared_device_session` logo depois da
  entrada; com a P2-B, a sessão vale em todas as abas); "O Horélia Negócios é só para
  convidados no beta" com o contato da Horélia; e-mail preenchido ao vir do convite;
  `bloc_test` e widget tests
- [x] T071 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US1] NGW-02 ajustada (**Espera T002**): o convite de dona na lista; rascunho,
  suspenso e encerrado; "segundo passo" ao lado do salão que pede; widget tests
- [x] T072 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US1] NGW-30 Convite (**Espera T002**): ViewModel e tela para `/invite/:invitationId`
  e `/join?token=`; válido (salão, papel em palavras simples, quem convidou, validade no fuso do
  salão), aceitando (travado, regra 13), vencido, cancelado, já usado ("Ir para o salão" se já é
  da equipe), de outro e-mail (mascarado, "Sair e entrar com outro e-mail"), salão encerrado,
  aguardando a confirmação da dona, não encontrado; sem sessão, entrada com o e-mail e volta pela
  `from` sem telas de entrada na pilha (regra 16); o token nunca em log; `bloc_test`, widget e
  teste de rota
- [x] T073 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US1] NGW-32 Termos (**Espera T002**): `TermsRepository`
  (`acceptEstablishmentTerms`, `acceptAccountTerms`); a dona aceita os termos e a privacidade do
  estabelecimento, a equipe os da conta; versão nova com o resumo; `terms_version_outdated`
  recarrega a versão; link de `ESTABLISHMENT_TERMS_URL` (vazia esconde); `bloc_test` e widget

### US5 · o painel protege a conta e o computador do salão

- [x] T074 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US5] `negocios/security/`: `SecondFactorRepository` (`enroll`, `verify`,
  `recover`, `createRecoveryCodes`, `factors`) sobre o `MfaService` e a function `second-step`;
  `SessionRepository` (`signOutEverywhere`, `switchPerson`); mappers dos `409`; testes
- [x] T075 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US5] NGW-31 Segundo passo (**Espera T002**): criar (por quê em uma frase, QR do
  Supabase num `<img>` por `HtmlElementView`, chave para digitar, código para confirmar, 10
  códigos com "Copiar" e "Baixar"); pedir (código do app, "Usar um código de recuperação",
  trava com a hora no fuso do salão); código errado limpa só o código; recuperação usada (dona e
  gerência criam de novo; profissional volta à agenda com a sugestão); sem internet; regra 13;
  `bloc_test` e widget
- [x] T076 **No ramo `feat/010-negocios-access` (F90, parte 1, 07/12/2026); entra na `main` depois do banco da 010.** [US5] **(P2)** NGW-39 Conta e segurança (`/account/security`; a parte visual
  **Espera T005**): ligar o segundo fator (opcional para a profissional), códigos novos, "Sair de
  todos os lugares" com confirmação (o texto **Espera T008**), aviso do computador do salão; "Trocar de pessoa" e sair no
  computador do salão limpam `sessionStorage`, `localStorage` da sessão, cache de imagens,
  preferências da agenda e rascunhos; teste que confere nada guardado depois de sair (SC-007);
  `bloc_test` e widget

### US2 · a lista de primeiros passos

- [x] T077 **No ramo `feat/010-negocios-access` (F90, parte 2, 07/12/2026; último commit `53b9bfd4`); entra na `main` depois do banco da 010.** [US2] `negocios/onboarding/`: `OnboardingRepository` (`state`, `skip`, `submit`),
  entidades, mappers e ViewModel (recarrega ao voltar de uma tela, FR-009); cada item
  obrigatório aponta para a rota da 009 ou para a NGW-34 (**Espera a 009: rotas tipadas**);
  com `SALON_SETTINGS_ENABLED` desligada ou sem a rota, o item mostra "A Horélia preenche para
  você"; o item `install` é pulado pelo app quando o navegador diz que está instalado;
  `bloc_test` de todos os estados
- [x] T078 **No ramo `feat/010-negocios-access` (F90, parte 2, 07/12/2026; último commit `53b9bfd4`); entra na `main` depois do banco da 010.** [US2] NGW-33 Primeiros passos (`/e/:id/start`; **Espera T002**): rascunho com itens;
  tudo pronto; enviando (travado); recusado com o que o banco disse; em análise (2 dias úteis);
  devolvido com o motivo no alto; aprovado uma vez ("está no ar" e "Aparecer na busca"); visão de
  quem não é dona (FR-013); widget tests e teste de rota

### US9 · dados de cadastro do salão

- [x] T079 **No ramo `feat/010-negocios-access` (F90, parte 2, 07/12/2026; último commit `53b9bfd4`); entra na `main` depois do banco da 010.** [US9] `negocios/registration/`: `RegistrationRepository` (`get`, `save` com
  `p_request_id`, `setListed`), entidades, mappers e ViewModel; `bloc_test`
- [x] T080 **No ramo `feat/010-negocios-access` (F90, parte 2, 07/12/2026; último commit `53b9bfd4`); entra na `main` depois do banco da 010.** [US9] **(P1)** NGW-34 Dados do salão (`/e/:id/registration`; **Espera T002**): dona
  editando, salvando, campo recusado em destaque com o motivo (o que foi digitado fica),
  gerência só leitura (sem documento e e-mail), profissional "só da dona", atendimento em
  domicílio, "Aparecer na busca" só aprovado; **com a P1-A**, sem mapa e com "A Horélia confere o
  ponto no mapa para você" (com a B, a tela espera T125; com a C, campos de latitude e
  longitude); widget tests

### US3 e US10 · convidar a equipe e dar acesso à profissional

- [x] T081 **No ramo `feat/010-negocios-access` (F90, parte 2, 07/12/2026; último commit `53b9bfd4`); entra na `main` depois do banco da 010.** [US3] [US10] `negocios/team_access/`: `TeamAccessRepository` (`list`, `invite`,
  `resend`, `cancel`, `confirm`, `decline`, `changeRole`, `deactivate`, `reactivate`, `leave`),
  entidades com as quatro situações, mappers e ViewModel; trocar o papel de profissional para
  gerência limpa o cadastro escolhido (regra 14); `bloc_test`
- [x] T082 **No ramo `feat/010-negocios-access` (F90, parte 2, 07/12/2026; último commit `53b9bfd4`); entra na `main` depois do banco da 010.** [US3] [US4] NGW-35 Acesso da equipe (`/e/:id/team`; **Espera T002**): pessoas,
  convites e quem aceitou por link; convidar por e-mail ou link; "E-mail não enviado" e "Copiar
  link"; mandar de novo, cancelar, confirmar, recusar, mudar papel, tirar e devolver com diálogo;
  limite do plano com o plano seguinte; última dona explicada; salão suspenso; outros papéis "só
  da dona"; regra 13 em cada ação; widget tests
- [x] T083 **No ramo `feat/010-negocios-access` (F90, parte 2, 07/12/2026; último commit `53b9bfd4`); entra na `main` depois do banco da 010.** [US10] Bloco "Acesso ao Negócios" na ficha da profissional da 009 (**Espera a 009:
  NGW-10** e **Espera T004**): a situação, "Dar acesso" (convite ligado ao cadastro), "Tirar
  acesso", "Devolver"; "convidar como profissional nova" chama `save_staff_member` da 009 antes
  do convite (FR-059); widget tests

### US4 · tirar o acesso sem perder a agenda

- [x] T084 **No ramo `feat/010-negocios-access` (F90, parte 2, 07/12/2026; último commit `53b9bfd4`); entra na `main` depois do banco da 010.** [US4] Perder o acesso com a tela aberta: o `AccessWatch` e as recusas `not_found` e
  `forbidden` levam à escolha do salão com o aviso, nas duas abas (FR-019); "Sair deste salão"
  no menu para quem não é a única dona (FR-020, `last_owner` explicado); testes com duas abas
  simuladas

### US6 · resumo

- [x] T085 **Feito pela F90; conferido item a item pela F103 em 15/12/2026.** [US6] `negocios/summary/` e NGW-36 (`/e/:id/summary?month=YYYY-MM`; a tela **Espera
  T003**): `SummaryRepository.get(month)`; teste com dias, acabando, acabado, plano ativado,
  acima do limite, mês sem atendimento ("ainda sem atendimentos"), trocando o mês (recarrega,
  regra 14); mês inválido vira o mês atual no fuso do salão; nenhum botão de pagamento ou preço
  (FR-032); `bloc_test` e widget

### US7 · instalar e versão nova

- [x] T086 **Feito pela F90; conferido pela F103 em 15/12/2026.** [US7] `InstallPrompt` em `negocios-app/`: guarda o `beforeinstallprompt` por
  `dart:js_interop`, mostra a sugestão uma vez com "Agora não" (lembrado no `localStorage`, que
  não é dado do salão); no iPhone, o passo a passo de "Compartilhar" e "Adicionar à Tela de
  Início"; marca o item `install`; testes com o evento falso

### US8 · avisos no navegador

- [x] T087 **Feito pela F90; conferido pela F103 em 15/12/2026.** [US8] `negocios/web_notifications/` e NGW-37 (`/e/:id/notifications`; a tela
  **Espera T003**): `WebPushService` (`dart:js_interop`: registra `push-sw.js`, permissão,
  `subscribe` com a chave VAPID pública); `WebPushRepository` (`state`, `enable`, `disable`);
  convite com "Ligar" e "Agora não" antes do pedido do navegador; ligado; negado (como reativar,
  nunca pede sozinho); iPhone no Safari (instalar primeiro); sem suporte; chave vazia esconde a
  tela; `unregister` antes de sair da conta (FR-046); `bloc_test` e widget (**Espera T006 (e)**)
- [x] T088 **Feito pela F90; conferido pela F103 em 15/12/2026.** [US8] Toque no aviso: a rota `/e/:id/appointments/:appointmentId` abre o detalhe com a
  situação de agora (cancelado, remarcado); horário de outro salão ou inexistente: "não
  encontrado"; aberta sozinha tem saída para a escolha do salão (regra 15); teste de rota

### Medição, contrato e ponta a ponta

- [x] T089 **Feito pela F90 (os seis eventos com teste das propriedades); conferido pela F103 em 15/12/2026.** [P] Eventos `invitation_accepted` (`role`), `onboarding_submitted`,
  `second_factor_enrolled`, `web_push_enabled` (`platform`), `pwa_installed`,
  `new_version_reloaded`, sem dado pessoal, preparados para quando o PostHog for ligado na web;
  teste que confere as propriedades
- [x] T090 **Feito pela F98 e pela F99 (teste de contrato da 010 com `acceptor_name` e `acceptor_email`); na `main` desde 15/12/2026.** Contrato: os mappers da frente leem cada resposta de exemplo e cada recusa de T046
  (**Espera T046**)
- [x] T091 **Feito pela F98 e pela F99: E70 a E74 verdes no Chrome com a pilha local (08/12/2026); na `main` desde 15/12/2026.** E2E no Chrome em `apps/negocios/integration_test/` (faixa E70 a E79 da 010):
  E70 convite de dona até o envio para análise (Mailpit); E71 convite da equipe por e-mail e por
  link, papel e tirar acesso com a outra aba aberta; E72 **(P2)** segundo passo, código de
  recuperação e computador do salão (outra aba pede entrada; fechar e abrir pede entrada); E73
  versão nova com texto digitado; E74 aviso no navegador no Chromium com o serviço de push falso
  (**Espera a frente A no banco local**)
- [x] T092 **Feito pela F99 em 08/12/2026 e no gancho de push do orquestrador em 15/12/2026.** Verificação: `melos run gen`, `analyze`, `format:check`, `test:coverage` (80%);
  `flutter build web -t lib/main_dev.dart`

---

## Phase 5: Frente E · ferramenta do admin (fase 4 do plano)

**Purpose**: o admin entra com Turnstile e segundo passo e abre salões pelo convite. Começa com
o `gateway` falso e as respostas de exemplo; **Espera T057** para o `captchaToken`.

- [x] T093 [US5] `tool/`: `login` pede o token do Turnstile colado (abre a página de
  `TURNSTILE_PAGE_URL` no navegador do computador, que só existe depois de T115), o código do e-mail e o código do app autenticador (por
  `second-step /verify`); a chave secreta nunca é usada; testes com o `gateway` falso
  Pronta no ramo `feat/010-admin-tool` (F87, 07/12/2026); entra na `main` depois do banco da 009 (com a trava da importação) e da frente A da 010.
- [x] T094 [US5] `tool/`: `mfa enroll` (mostra a chave e o `otpauth://`; confirma com um
  código; mostra os 10 códigos uma vez) e `mfa reset --email --reason`
  (`admin_reset_second_factor` e `second-step /admin-reset`); testes
  Pronta no ramo `feat/010-admin-tool` (F87, 07/12/2026); entra na `main` depois do banco da 009 (com a trava da importação) e da frente A da 010.
- [x] T095 [US1] [US6] [US9] `tool/`: `salon create --name --kind --owner-email`, `salon
  invite-owner --slug --email`, **(P1)** `salon set-location --slug --lat --lng --reason` (sai
  com a P1-B ou C), `plan activate --slug --plan`, `trial extend --slug --days --reason`, `terms
  publish --kind --version --summary`; `import --submit` sai com a mensagem de que o envio é da
  dona; a análise mostra quando o documento está em outro salão (FR-057; conferir o que a
  função de plataforma da spec 001 já devolve); testes
  Pronta no ramo `feat/010-admin-tool` (F87, 07/12/2026); entra na `main` depois do banco da 009 (com a trava da importação) e da frente A da 010.
  O `publish` ficou só para tirar da busca, com motivo (FR-003); o `salon set-location` ficou, como manda a P1-A.
- [x] T096 [P] [US8] `tools/web_push/generate_vapid_keys.ts`: gera o par VAPID sem rede (Deno,
  WebCrypto), escreve a pública na tela e diz onde guardar a privada; teste
  Pronta no ramo `feat/010-admin-tool` (F87, 07/12/2026); entra na `main` depois do banco da 009 (com a trava da importação) e da frente A da 010.
- [x] T097 **Feita pela F106 em 15/12/2026: os comandos novos leem as respostas de exemplo; quatro comandos do admin ganham respostas com a F108.** Contrato com as respostas de exemplo de T046 (**Espera T046**); `tool/README.md` com
  os comandos novos; `fvm dart analyze` e `fvm dart test`
  O `README.md` já tem os comandos novos (F87); falta o contrato.

---

## Phase 6: Frente F · publicação, CI e documentos (fase 7 do plano, parte de site e documentos)

**Purpose**: o site, a regra de segurança, o job de publicação e os documentos. Começa já;
T098 primeiro.

- [x] T098 `docs/architecture/adr/0038-segundo-fator-e-sessao-do-painel.md`,
  `0039-verificacao-de-entrada-com-turnstile.md` (com `webview_flutter` e a versão exata) e
  `0040-avisos-no-navegador-e-versao-nova.md`, com o resultado da prova T006; ADR-0031
  atualizado (acréscimos da CSP, `Cache-Control`, `_redirects`); ADR-0011 e ADR-0033 com a nota
  de que foram completados
  - Feito no ramo da F83 (07/12/2026).
- [x] T099 [US7] `apps/negocios/web/_headers`: a CSP do
  [web-e-avisos.md](contracts/web-e-avisos.md#csp-depois-desta-spec) e `Cache-Control: no-cache`
  em `/index.html`, `/version.json`, `/flutter_bootstrap.js`, `/main.dart.js`, `/push-sw.js`,
  `/turnstile.html`; HSTS e redirecionamento para HTTPS (FR-036); checagem em
  `tools/quality/check_negocios_csp.sh` (nenhum `'unsafe-inline'` em `script-src`, nenhum `*`,
  só as origens da lista) com teste de exemplos. **(P1)** O Google Maps só entra em T125
  - Feito no ramo da F83 (07/12/2026).
- [x] T100 **Feito pela F90 (o teste dos textos do `push-sw.js` contra o ARB está em `web_push_data_test`); conferido pela F103 em 15/12/2026.** [US7] [US8] `apps/negocios/web/`: `manifest.json` (`id: "/"`, `start_url:
  "/#/establishments"`, `scope: "/"`); `push-sw.js` (push com os dois textos montados por
  `Intl.DateTimeFormat('pt-BR', {timeZone})`, `tag = appointment_id`, `notificationclick` abre ou
  foca o detalhe, `offline.html` quando a navegação falha, nada mais guardado); `offline.html`
  (sem script de fora); `turnstile.html` (`?sitekey=`; manda o token ao WebView e mostra para
  copiar na ferramenta); teste em Node que confere os textos do `push-sw.js` contra as chaves do
  ARB do Negócios (**Espera T064** para as chaves) (**Espera T006 (e)**)
  - Na F83 (07/12/2026): feitos `manifest.json`, `push-sw.js`, `offline.html`, `turnstile.html`
    (com `turnstile.js` e `turnstile.css`) e o teste do `push-sw.js` em Node; falta o teste que
    confere os textos contra o ARB (espera T064). A T087 precisa responder
    `horelia.isShowingSalon`.
- [x] T101 [US7] `.github/workflows/main.yml`: job `negocios-web` (T132 da spec 005):
  `flutter build web --no-web-resources-cdn -t lib/main_stg.dart` com
  `NEGOCIOS_BUILD=${{ github.run_number }}` e o config montado das variáveis do Environment
  `staging` (`TURNSTILE_SITE_KEY`, `WEB_PUSH_VAPID_PUBLIC_KEY`, `ESTABLISHMENT_TERMS_URL` e a
  `SALON_SETTINGS_ENABLED` da 009, que nasce desligada), o `_headers` montado com o projeto e o
  Sentry, a checagem de T099, `wrangler pages deploy` com a versão fixada; **pulado com aviso
  sem `CLOUDFLARE_ACCOUNT_ID`**; ações fixadas pelo hash (ADR-0022); a área em
  `tools/ci/changes.py` (ADR-0036)
  - Feito no ramo da F83 (07/12/2026).
- [x] T102 **Feito pela F98 e pela F99 (`run.sh E7` e o `e2e.yml` com as Edge Functions); a primeira rodada no GitHub ainda não aconteceu.** `tools/e2e/run.sh` e `.github/workflows/e2e.yml`: os cenários de T091 e T062
  (E70 a E75), o Chromium com a permissão de notificação e o serviço de push falso, o
  Mailpit
- [x] T103 [P] `docs/architecture/ARCHITECTURE.md` (3.1 segundo fator, 5 porta do salão e Web
  Push, 13 hospedagem), `docs/engineering/chaves-e-segredos.md` (`TURNSTILE_SITE_KEY`,
  `WEB_PUSH_VAPID_*`, `WEB_PUSH_SUBJECT`, `ESTABLISHMENT_TERMS_URL`, `HORELIA_OPS_EMAIL`,
  `TURNSTILE_PAGE_URL`), `supabase/README.md` (a function `second-step`, as chaves de
  segurança e como ligar o canal `web_push`)
  - Feito no ramo da F83 (07/12/2026).
- [x] T104 Texto para o orquestrador aplicar nos arquivos dele: `CLAUDE.md` (seções 2, 3, 5 e
  13), `docs/engineering/ORQUESTRADOR.md`, `docs/product/decisions.md`, e as correções nas outras
  specs da tabela [Contradições e ajustes](plan.md#contradições-e-ajustes-em-outros-documentos):
  001 (convite de dona), 003 (CAPTCHA, "Sair de todos os lugares"), 004 (FR-059 e
  `admin_import_catalog`), 005 (T132 e a conferência no topo), 006 (canal `web_push`), 008 e 009
  (as regras de "Entre as specs"), e nesta spec o item 7 de "O que o dono configura", o FR-029 e
  a entidade "Inscrição de avisos no navegador" (o FR-029 só depois da resposta do dono em T008)
  - Feito no ramo da F83 (07/12/2026).

---

## Phase 7: Integração, segurança e nuvem (fase 7 do plano)

**Purpose**: levar as frentes para a `main` numa ordem segura, revisar a segurança antes de o
banco ir para a nuvem. Tarefas do orquestrador e do dono.

- [ ] T105 Orquestrador: integrar primeiro T098 (ADRs) e T103; os pacotes da frente D (T056 a
  T058) entram na `main` logo que prontos, porque nada os chama ainda e com as chaves vazias
  nada muda; o app da cliente da frente D (T059 a T062) e as frentes B, C e E **não** entram
  antes do banco da 010 na nuvem: o "Sair de todos os lugares" chamaria `sign_out_everywhere`,
  que ainda não existe (achado A9)
- [ ] T106 Orquestrador: decidir se a M5 sobe antes (com `salon_second_step = false`, dando à
  008 a porta final para testar, como o plano sugere) ou junto do resto da frente A
- [x] T107 **Fechado em 15/12/2026: "pode enviar" da F94 para o banco e as funções da 010, para as correções F93, F95 e F97, para a migration da F99 (`1c716f31`) e para as notas R-N6 e R-N7 da F102 (`d4e76d35`).** **F94, 07/12/2026 (`16850fbe`): "não pode enviar", com quatro achados médios (M1 a M4) e sete baixos (B1 a B7). As correções estão com a F93 (banco), a F95 (funções, `horelia_auth` e ferramenta) e a F90 (B4 e B7 no Negócios); depois, a F94 confere de novo.** **Revisão de segurança independente** (frente nova, só leitura, sem ver as conclusões
  das frentes): `/security-review` e `anthropic-skills:supabase-security` sobre M1 a M9, as três
  functions, o `_headers`, o `push-sw.js`, a `turnstile.html`, a ferramenta e o
  `BrowserSessionStorage`: tabelas sem política e sem GRANT; `search_path` e `revoke` em cada
  função; a ordem da porta; a `service_role` só na function; os códigos com hash; nada de dado
  pessoal no log, no Sentry, no e-mail e no aviso. Cada achado volta para a frente dona e é
  corrigido antes de T108
- [ ] T108 **Espera o dono, e o banco da 009 e da 008 na nuvem.** O orquestrador manda o resumo
  da frente A e da T107 e espera o "pode enviar o banco da 010"; o push na `main` aplica as
  migrations (migration aplicada não se edita)
- [ ] T109 Depois do push: CI verde; o dono confere no SQL Editor (as duas chaves de
  `security_switches` em `false`, o canal `web_push` desligado, nenhuma versão de
  `establishment_terms` publicada, `min_build` do Negócios)
- [ ] T110 Orquestrador: integrar, uma frente por vez, com a verificação local antes de cada
  push: o app da cliente (T059 a T062), B, C (o Negócios novo passa a ir ao ar pelo job quando o Cloudflare existir), E
- [ ] T111 **Espera o dono: o token do CI com a permissão das functions** (ORQUESTRADOR 4, item
  0). Até lá a `second-step` não é publicada, o Negócios mostra "Segundo passo indisponível" e
  T123 não acontece
- [ ] T112 **Passo pronto pela F103 em 15/12/2026 (`run_captcha` no `run.sh`, com `SUPABASE_AUTH_CAPTCHA_ENABLED=true`; o E75 roda por último e sozinho, e o `e2e.yml` passa o `TURNSTILE_PAGE_URL`); falta a rodada no GitHub (T113).** Orquestrador: com C, D e E na `main`, ligar o `[auth.captcha]` da pilha local
  (`enabled = true` com a chave de teste em `supabase/config.toml`), rodar E75 e o teste da chave
  que falha (SC-010) (**Espera T006 (b)**)
- [ ] T113 Orquestrador: rodar o `e2e.yml` (os cenários desta spec e a regressão)
- [ ] T114 **Em parte: acessibilidade feita pela F103 em 15/12/2026 (`access_and_publishing_a11y_test.dart`; três achados corrigidos). Falta o leitor de tela de verdade na bancada. Revisão de segurança completa feita pela F105 em 15/12/2026; os achados do banco e da função `second-step` foram corrigidos pela F108 e F109 e estão na nuvem desde 16/12/2026; faltam os passos do dono (ligar o segundo passo na nuvem, T123, e publicar as funções, T111).** Revisão de acessibilidade das NGW-30 a NGW-39 com `design:accessibility-review`
  (teclado, leitor de tela, zoom de 200%, contraste, toque de 48; SC-011) e
  `anthropic-skills:security-audit` antes de o beta abrir para salões reais; achados voltam como
  tarefas

---

## Phase 8: Ligar com o dono (fase 8 do plano)

**Purpose**: cada peça nasce desligada; ligar é o último passo e não muda código. Ordem do
[plan.md](plan.md#chaves-que-esperam-o-dono).

- [ ] T115 [US7] **Espera o dono: conta e token do Cloudflare** (`CLOUDFLARE_API_TOKEN` e
  `CLOUDFLARE_ACCOUNT_ID` no Environment `staging`). O próximo push na `main` publica no
  `*.pages.dev`; `NEGOCIOS_WEB_URL` (segredo das functions) com o endereço; conferir a CSP e o
  HTTPS no endereço publicado
- [ ] T116 [US2] Ligar `SALON_SETTINGS_ENABLED = true` na variável do `staging` usada pelo job
  `negocios-web` (T101), no Negócios publicado por T115 (**Espera a 009: telas prontas e o
  roteiro dela**); a partir daqui os primeiros passos abrem as telas da 009
- [ ] T117 [US5] **Espera o dono: chaves do Turnstile** (o widget com o `*.pages.dev`), depois
  de T115 (a `turnstile.html` que o app da cliente e a ferramenta abrem só existe com o Negócios
  publicado; achado A7), na ordem: 1) `TURNSTILE_SITE_KEY` nos configs e no `staging`; 2) o app da cliente com o widget
  chega a quem testa; 3) **só então** o segredo no painel do Supabase (Auth, CAPTCHA)
- [ ] T118 [US3] **Espera o dono: domínio de envio no Resend** e `NOTIFICATIONS_FROM` com ele;
  até lá o convite só chega ao e-mail do dono e o Negócios mostra "E-mail não enviado" e "Copiar
  link"
- [ ] T119 [US2] [US6] **Espera o dono: a caixa de e-mail da Horélia** em `HORELIA_OPS_EMAIL`
  (segredo das functions)
- [ ] T120 [US8] **Espera o dono: o par VAPID** (gerado com T096): a privada e o
  `WEB_PUSH_SUBJECT` nos segredos das functions, a pública nos configs e no `staging`; prova num
  celular; `private.set_notification_channel('web_push', true)` no SQL Editor
- [ ] T121 [US1] **Espera o dono: termos do advogado** (termos do estabelecimento e privacidade):
  página no ar, `ESTABLISHMENT_TERMS_URL`, `terms publish --kind establishment_terms`
- [ ] T122 [US5] **Espera o dono: o segundo fator do admin** (`catalog.dart mfa enroll`); depois
  `admin_second_step = true` no SQL Editor; antes do primeiro convite de dona na nuvem
- [ ] T123 [US5] Depois de T111 e T115: `salon_second_step = true` no SQL Editor; as donas e
  gerentes dos pilotos criam o fator no próximo acesso (SC-006)
- [ ] T124 [US7] **Espera o dono: domínio** (ORQUESTRADOR 4, item 7): domínio no projeto do
  Cloudflare, `apps/negocios/web/_redirects` do `*.pages.dev` para o novo (mantendo caminho e
  `#`, FR-038), `NEGOCIOS_WEB_URL` novo, o domínio na lista do widget do Turnstile
- [ ] T125 [US9] **(P1)** **Espera o dono: chaves do Google Maps** (ORQUESTRADOR 4, item 8): o
  mapa na NGW-34, a chave no config e o Google na CSP (T099). Com a P1-B, a NGW-34 só vai ao ar
  aqui
- [ ] T126 **Espera o dono: aparelhos** (um Android com Chrome, um iPhone com iOS 16.4 ou mais
  novo, um computador com Edge): roteiro do [quickstart.md](quickstart.md#7-aparelhos-de-verdade);
  o que falhar volta como tarefa
- [ ] T127 Medição no beta, com os 5 primeiros salões: SC-001 (tempo do e-mail ao envio),
  SC-002 (nenhum salão novo pela planilha), SC-004 (e-mail em até 5 minutos), SC-008 (aviso em
  até 1 minuto), SC-009 (versão nova em até 24 horas), SC-010 (9 de 10 sem desafio, pelo painel
  do Turnstile)
- [ ] T128 Orquestrador: aplicar o texto de T104, marcar as tarefas feitas e atualizar o
  `docs/engineering/ORQUESTRADOR.md`

**Checkpoint**: o Negócios no ar, a dona entra pelo convite e envia para análise, a equipe com
o papel certo, o painel protegido e os avisos chegando.

---

## Frentes de implementação

As seis frentes correm ao mesmo tempo, cada uma na sua branch e worktree, sem arquivo em comum
(WORKFLOW 2.7). O orquestrador integra na ordem de T105 a T113.

| Frente | Tarefas | Mexe em | Precisa antes de começar | Prova que roda | Pronta quando |
|---|---|---|---|---|---|
| **A · banco** | T009 a T048 | `supabase/migrations/`, `supabase/tests/`, `supabase/seed.sql`, `supabase/config.toml` | T001, T007 | `db reset`, `test db` (com as suítes da 005 a 009), `db lint`, concorrência | M1 a M9 verdes, respostas de exemplo geradas; fica na branch até T107 e T108 |
| **B · functions** | T049 a T055 | `supabase/functions/` | T001; T046 só para o contrato | `deno fmt`, `lint`, `check`, `test` | `second-step`, moldes, Web Push e o passo da limpeza com testes verdes |
| **C · Negócios** | T064 a T092 | `apps/negocios/lib`, `apps/negocios/test`, `apps/negocios/integration_test`, `apps/negocios/config`, o ARB do Negócios | T001; T056 a T058; as pranchas para as telas; a 009 para a casca, as rotas e a NGW-10; T046 para o contrato; a frente A local para o E2E | `melos analyze`, `test:coverage`, build web, E70 a E74 | telas com testes verdes e 80%; E2E escritos |
| **D · pacotes e app da cliente** | T056 a T063 | `packages/horelia_core`, `packages/horelia_auth`, `packages/horelia_data`, `apps/cliente`, `pubspec.lock` | T001; T098 para o pacote (T059); T005 para a tela (T061) | `melos analyze`, `test:coverage`, build `stg` | os três pacotes prontos (vão para a `main` cedo); Turnstile e "Sair de todos os lugares" no app |
| **E · ferramenta do admin** | T093 a T097 | `tools/catalog_import`, `tools/web_push` | T001; T057 | `fvm dart analyze`, `fvm dart test` | comandos novos com testes; README em dia |
| **F · publicação, CI e documentos** | T098 a T104 | `apps/negocios/web`, `.github/workflows`, `tools/quality`, `tools/ci`, `tools/e2e`, `docs/architecture`, `docs/engineering/chaves-e-segredos.md`, `supabase/README.md` | T001; T006 para os ADRs e o service worker | checagem da CSP, teste dos textos do `push-sw.js`, `flutter build web` servido com o `_headers` | ADRs aceitos; site e job prontos (pulado sem o token); texto de T104 entregue |

**Ordem de integração**: F (ADRs) e os pacotes de D → A (depois de T107 e T108) → app da cliente (D) → B → C → E → T112 (CAPTCHA
local) → fase 8. **Podem começar logo depois de T001**: B, C (domínio, dados, ViewModels com
falsos), D, E (com `gateway` falso) e F. **A** começa com T007. **Esperam**: as telas (pranchas
T002 a T005), a casca e as rotas da 009, a marca de quem fez da 008, e tudo da fase 8.

## O que precisa do dono, e quando

1. **Já** (T001): aprovar o plano e responder P1 e P2.
2. **Sem travar o início** (T002 a T004, T008): as pranchas NGW-30 a NGW-38 e os ajustes da NGW-01, 02
   e 10; cada uma trava só a sua tela.
3. **Para o banco ir para a nuvem** (T108): o "pode enviar o banco da 010", depois dos da 009 e
   da 008.
4. **Para a `second-step` ir ao ar** (T111): o token do CI com a permissão das functions.
5. **Para ligar cada peça** (T115 a T125), com o nome exato: **conta e token do Cloudflare**;
   **chaves do Turnstile**; **domínio de envio no Resend**; **a caixa de e-mail da Horélia**
   (`HORELIA_OPS_EMAIL`); **o par VAPID**; **termos do advogado**; **o seu segundo fator de
   admin**; **domínio**; **chaves do Google Maps** (só com a P1-A ou B).
6. **Aparelhos** (T126) e a medição com os primeiros salões (T127).

## Onde cada história fica pronta

| História | Banco | Functions | Pacotes e cliente | Negócios | Ferramenta e site | Fases 7 e 8 | Teste independente |
|---|---|---|---|---|---|---|---|
| US1 (US-100) convite da dona | T011, T014, T016, T017, T019, T035, T036 | T051 | | T065, T070 a T073 | T095 | T121, T122 | `180`, `186`; E70 |
| US2 (US-101) primeiros passos | T024 a T027 | T051 | | T077, T078 | | T116, T119 | `183`; E70 |
| US3 (US-102) equipe e papéis | T012, T013, T015, T020, T047 | T051 | | T081, T082 | | T118 | `181`, `184`; E71 |
| US4 (US-103) tirar acesso | T030, T033 | | | T082, T084 | | | `184`; E71 |
| US5 (US-104) segurança | T028 a T034 | T050 | T057, T058, T060, T061 | T066, T070, T074 a T076 | T093, T094 | T111, T112, T117, T122, T123 | `184`, `185`; E72, E75 |
| US6 (US-105) resumo | T037, T038 | T051 | | T085 | T095 | T119 | `187` |
| US7 (US-106) no ar | T029 (`min_build`) | | T057 | T067 a T069, T086 | T099 a T101 | T115, T124 | checagem da CSP; E73; roteiro 1, 5, 7 |
| US8 (US-107) avisos | T039 a T041 | T049, T052 | | T087, T088 | T096, T100 | T120 | `188`; E74; roteiro 2 a 4 |
| US9 (US-108) dados do salão | T021 a T023 | | | T079, T080 | T095 | T125 | `182` |
| US10 (US-109) acesso da profissional | T012, T015, T020, T047 | | | T081, T083 | | | `181`; concorrência; E71 |

---

## Dependencies & Execution Order

### Entre fases e frentes

- **Fase 0**: T001 antes de tudo; T002 a T005 só travam as telas citadas; T006 trava os itens
  listados nele; T007 antes da frente A; T008 só trava o texto de T061 e T076.
- **Frente A**: M1 → M2 → M3 → M4 → M5 → M6 → M7 → M8 → M9 (M2 usa os tipos da M1; M4 lê os
  convites para `invite_team`; M5 recria a porta por onde passam as funções da M2 a M4; M6
  soma `terms` ao `get_my_access` da M5; M7 lê a aprovação recriada na M4; M8 lê `web_push` da
  M1; M9 lê tudo). T044 e T045 a qualquer momento; T046 e T047 depois de M9; T048 no fim. Com
  T106, a M5 pode subir antes da M2 a M4 (aí a M5 vem primeiro e a ordem da lista muda).
- **Frente B**: T049, T050, T051 e T053 em paralelo; T052 espera T049; T054 espera T046.
- **Frente D**: T056 a T058 primeiro (vão para C e E); T059 espera T098; T060 espera T059 e
  T006 (d); T061 espera T005 para a parte visual; T062 roda em T112; T063 no fim.
- **Frente C**: T064 a T067 primeiro; T068 espera a 009 e T002; telas esperam as pranchas; T077,
  T078 e T083 esperam a 009; T087 espera T006 (e); T090 espera T046; T091 espera a frente A
  local; T092 no fim.
- **Frente E**: espera T057; T097 espera T046.
- **Frente F**: T098 primeiro; T100 espera T064 (chaves do ARB) e T006 (e); T101 espera T099;
  T102 espera T091 e T062.
- **Fase 7**: T105 a qualquer momento; T107 depois das frentes A a F prontas; T108 depois de
  T107 e dos bancos da 009 e da 008 na nuvem; T109 depois de T108; T110 depois de T109 (o app da cliente da frente D entra junto); T112
  depois de T110; T113 depois de T112; T114 antes de abrir o beta.
- **Fase 8**: T115 primeiro; T116 depois de T115 e da 009 pronta; T117 a T121 em qualquer ordem
  depois de T115; T122 antes do primeiro convite de dona na nuvem; T123 depois de T111 e T115;
  T124 e T125 quando o dono tiver; T126 depois de T115, T117 e T120; T127 no beta; T128 no fim.

### Dentro de cada migration

- A migration e o pgTAP dela entram no mesmo commit; os testes [P] podem ser escritos ao lado do
  SQL, mas o commit espera todos.
- As tarefas de uma mesma migration (por exemplo T011 a T018) mexem no mesmo arquivo: não são
  paralelas entre si.

## Parallel Opportunities

- No começo, cinco frentes ao mesmo tempo: B (T049, T050, T051, T053), C (T064, T065, T074,
  T077, T079, T081), D (T056 a T058), E (T096) e F (T098, T099, T103); A logo depois de T007.
- Na frente A, os pgTAP [P] de cada migration ao lado do SQL; T047 ao lado de T046.
- Na frente C, os domínios e ViewModels de `access`, `security`, `onboarding`, `registration`,
  `team_access` e `summary` em paralelo (pastas diferentes).
- Na frente F, ADRs, `_headers` e documentos juntos.

## Parallel Example: começo da spec

```bash
# Frente A (branch feat/010-banco, a partir de base/010-impl):
Task: "T009 M1 tipos", "T010 000_foundation"

# Frente B (branch feat/010-funcoes):
Task: "T049 web_push.ts", "T050 second-step", "T051 moldes", "T053 account-cleanup"

# Frente C (branch feat/010-negocios):
Task: "T065 access", "T074 security", "T077 onboarding", "T081 team_access"

# Frente D (branch feat/010-pacotes):
Task: "T056 ConflictCodes", "T057 horelia_auth", "T058 horelia_data"

# Frente E (branch feat/010-ferramenta):
Task: "T096 gerador VAPID"

# Frente F (branch feat/010-web-ci-docs):
Task: "T098 ADRs", "T099 _headers", "T103 documentos"
```

---

## Implementation Strategy

### Primeira entrega: a dona entra pelo convite e envia para análise

1. T001, T007; frente A até M6 (T009 a T036); frente D (T056 a T058); frente B T050 e T051;
   frente C até T080 (com as pranchas de T002); frente E T093 a T095.
2. Em local, E70 (convite de dona até o envio para análise) verde. **Parar e validar** com o
   orquestrador (o plano chama de primeira entrega usável).

### Depois

3. M7 a M9, a equipe (T081 a T084), o resumo, os avisos, a instalação e a versão nova; o site e o
   job (frente F).
4. T105 a T113: banco na nuvem depois do "pode enviar", depois as frentes, depois o CAPTCHA
   local.
5. T115 a T127: ligar cada peça com o dono, o roteiro nos aparelhos e a medição.

---

## Casos da WORKFLOW 4.5 por ação

"tarefa" = onde o teste está; "n/a" = não se aplica (motivo nas notas).

| Ação (tela) | Voltar durante | Toque duplo | Controles | Falha | Trocar escolha | Por link | Parâmetro ruim | Convidada (sem sessão) | Disputa | Fuso |
|---|---|---|---|---|---|---|---|---|---|---|
| aceitar convite (NGW-30) | T072 | T072, T019, T047 | T072 | T072 | n/a¹ | T072, E70 | T014, T072 (vencido, cancelado, usado, outro e-mail, encerrado, inexistente) | T072 (volta sem telas de entrada) | T047 | T014, T072 (validade no fuso do salão) |
| convidar, mandar de novo (NGW-35, NGW-10) | T082, T083 | T082, T020 (`already_invited`) | T082 (e-mail e papel travados) | T082 (e-mail e papel ficam) | T081 (profissional → gerência limpa o cadastro) | T082 (`/e/:id/team` de outro papel) | T020 | n/a² | T047 | T015 (validade) |
| tirar, devolver, mudar papel, sair (NGW-35, menu) | T082, T084 | T082 | T082 (motivo travado) | T082 (motivo fica) | n/a¹ | T082 | T033 (`not_found` de outro salão) | n/a² | n/a³ | n/a⁴ |
| enviar para análise (NGW-33) | T078 | T078, T027 (`invalid_status_transition`) | T078 | T078 (a lista mostra o que o banco disse) | n/a¹ | T078 (`/e/:id/start` de outro papel) | T027 | n/a² | n/a³ | n/a⁴ |
| criar o segundo fator e digitar o código (NGW-31) | T075 | T075, T050 | T075 | T075 (código errado limpa só o código; trava com a hora) | n/a¹ | T066, T075 (`/second-step` sem sessão: entrada) | T050 (código ruim) | T066 | n/a³ | T075 (fim da trava no fuso do salão) |
| aceitar os termos (NGW-32) | T073 | T073, T036 | T073 | T073 | n/a¹ | T066 | T036 (`terms_version_outdated`) | T066 | n/a³ | n/a⁴ |
| salvar dados do salão (NGW-34) | T080 | T080, T023 (`p_request_id`) | T080 | T080 (o digitado fica; campo em destaque) | n/a¹ | T080 (`/e/:id/registration` da profissional) | T023 | n/a² | n/a³ | n/a⁴ |
| entrar com Turnstile (NGW-01, app da cliente) | T070, T060 | T070, T060 | T070, T060 | T070, T060 (serviço fora: mensagem, sem pedir código) | n/a¹ | T072 (vindo do convite) | n/a⁵ | T072 | n/a³ | n/a⁴ |
| "Sair de todos os lugares" (NGW-39, Meus dados) | T076, T061 | T076, T061 | T076, T061 | T076, T061 | n/a¹ | T066 | n/a⁵ | n/a² | n/a³ | n/a⁴ |
| ligar avisos (NGW-37) | T087 | T087, T041 (idempotente) | T087 | T087 (negado: como reativar) | n/a¹ | T087 | n/a⁵ | n/a² | n/a³ | n/a⁴ |
| tocar no aviso | n/a⁶ | n/a⁶ | n/a⁶ | T088 | n/a¹ | T088, E74 | T088 (outro salão ou inexistente: "não encontrado"; mudado: situação de agora) | T066 | n/a³ | T100 (texto no fuso do salão) |
| resumo (NGW-36) | n/a⁶ | n/a⁶ | n/a⁶ | T085 ("Tentar de novo") | T085 (trocar o mês recarrega) | T085 | T038, T085 (mês inválido → mês atual no fuso do salão) | n/a² | n/a³ | T038, T085 |
| atualizar para a versão nova (faixa) | T067 | T067 | T067 (não recarrega com ação travada) | T067 | n/a¹ | n/a⁷ | n/a⁵ | n/a² | n/a³ | n/a⁴ |

Notas: ¹ a ação não depende de uma escolha anterior; ² só existe com conta; ³ não há disputa
por um recurso único além das listadas; ⁴ nada nela depende de dia ou hora; ⁵ sem parâmetro;
⁶ sem espera na tela (leitura ou toque instantâneo); ⁷ não é uma tela própria.

## Cobertura dos requisitos

Cada FR e cada SC da spec tem pelo menos uma tarefa.

| Requisito | Tarefas |
|---|---|
| FR-001 | T016, T019, T070, T095 |
| FR-002 | T013, T017, T019, T095 |
| FR-003 | T016, T026, T027, T095 |
| FR-004 | T012, T051, T118 |
| FR-005 | T014, T019, T072 |
| FR-006 | T035, T036, T073, T121 |
| FR-007 | T035, T073 |
| FR-008 | T025, T077, T078 |
| FR-009 | T025, T077 |
| FR-010 | T024, T025, T077, T078, T086 |
| FR-011 | T026, T027, T051, T078 |
| FR-012 | T026, T051, T078 |
| FR-013 | T025, T027, T078 |
| FR-014 | T012, T081, T082 |
| FR-015 | T012, T020, T083 |
| FR-016 | T030, T033, T066, T068 |
| FR-017 | T030, T033, T066 |
| FR-018 | T012, T013, T020, T082 |
| FR-019 | T030, T033, T067, T084, T091 |
| FR-020 | T030, T084 |
| FR-021 | T012, T020, T082 |
| FR-022 | T009, T012, T013, T017, T021, T026, T031, T032, T035 |
| FR-023 | T030, T033, T066, T075, T123 |
| FR-024 | T032, T034, T050, T075, T076 |
| FR-025 | T029, T032, T033, T050, T075 |
| FR-026 | T032, T050, T051, T094 |
| FR-027 | T030, T033, T093, T094, T122 |
| FR-028 | T028, T031, T033, T058, T070, T076, T091 |
| FR-029 | T031, T057, T061, T076 |
| FR-030 | T044, T057, T060, T062, T070, T093, T112, T117 |
| FR-031 | T037, T038, T095 |
| FR-032 | T037, T085 |
| FR-033 | T037, T051, T068, T085, T119 |
| FR-034 | T037, T038, T085 |
| FR-035 | T037, T038 |
| FR-036 | T099, T115 |
| FR-037 | T099, T101, T107 |
| FR-038 | T101, T115, T124 |
| FR-039 | T086, T100, T126 |
| FR-040 | T029, T058, T067, T068, T091, T101 |
| FR-041 | T069, T100, T126 |
| FR-042 | T087 |
| FR-043 | T040, T041, T052 |
| FR-044 | T040, T041, T052, T088, T100 |
| FR-045 | T087 |
| FR-046 | T039, T040, T041, T087 |
| FR-047 | T012, T068, T082 |
| FR-048 | T012, T014, T040, T068, T071 |
| FR-049 | T011, T018, T020 |
| FR-050 | T042, T043, T053 |
| FR-051 | T051, T052, T089, T107 |
| FR-052 | T068 a T088 (estados de cada tela), T114 |
| FR-053 | T072, T073, T075, T078, T080, T082 |
| FR-054 | T024, T027, T035, T036, T039, T041 |
| FR-055 | T021, T080 |
| FR-056 | T021, T023, T080 |
| FR-057 | T021, T023, T095 |
| FR-058 | T021, T023, T080 |
| FR-059 | T012, T083 |
| FR-060 | T017, T020, T047 |
| FR-061 | T030, T043, T082, T083 |
| FR-062 | T015, T082, T083 |
| SC-001 | T091, T127 |
| SC-002 | T026, T127 |
| SC-003 | T019, T020, T023, T027, T033, T036, T038, T041 |
| SC-004 | T051, T091, T127 |
| SC-005 | T033, T084, T091 |
| SC-006 | T033, T123 |
| SC-007 | T058, T076, T091 |
| SC-008 | T041, T052, T091, T126, T127 |
| SC-009 | T067, T091, T127 |
| SC-010 | T062, T112, T127 |
| SC-011 | T114 |
| SC-012 | T020, T047 |
| SC-013 | T023, T080 |

## Achados do analyze

Saída do `/speckit-analyze` sobre spec, plano, research, data-model, contratos e tarefas
(03/12/2026). O que era número ou referência e cabia nesta pasta já foi corrigido; o resto vai
ao orquestrador, com a recomendação. Cobertura: os 62 FR (FR-001 a FR-062) e os 13 SC têm pelo
menos uma tarefa (100%); toda tarefa serve a uma história, a uma regra da constitution ou a um
portão do dono; nenhum conflito com a constitution (princípios I a IX conferidos); nenhum
marcador pendente. 128 tarefas.

| ID | Gravidade | Onde | Achado | Como ficou | O que muda fora daqui |
|---|---|---|---|---|---|
| A1 | alta | plano da 008, plano da 009 e este plano (E2E) | as três specs numeravam os cenários do Chrome a partir de E50 | **decidido** (decisão do orquestrador em 03/12/2026): 009 = E50 a E59, 008 = E60 a E69, 010 = E70 a E79; plano, `app.md`, quickstart e tarefas da 010 renumerados (E70 a E75); disputa da 010 do 29 em diante (T047) | nenhum |
| A2 | média | planos da 008 e da 009 (pgTAP) | as duas usavam a faixa `160` a `168` | **decidido** (decisão do orquestrador em 03/12/2026): 009 = `160` a `169`, 008 = `170` a `179`, 010 = `180` a `189` (já era) | nenhum |
| A3 | alta | este plano ("Entre as specs": "010 desenha a estrutura" do menu) contra o plano da 009 (a casca `SalonShell`, NGW-06) | duas specs diziam ser donas da casca e do menu | **decidido** (decisão do orquestrador em 03/12/2026): a 009 é dona; a NGW-38 é ajuste da NGW-06; plano e `app.md` ajustados; T002 e T068 | nenhum |
| A4 | média | research R10 (`UnsavedWorkRegistry`) contra o plano da 009 (`UnsavedChangesGuard`) | o mesmo conceito com dois nomes | **decidido** (decisão do orquestrador em 03/12/2026): um guarda só, o `UnsavedChangesGuard` da 009; plano, research, `app.md` e T067 trocados | nenhum |
| A5 | baixa | data-model, migration 4 ("a aprovação começa o teste (migration 6)") | a coluna e o gatilho do teste estão na migration 7 | corrigido para "migration 7" | nenhum |
| A6 | alta | research R7 e quickstart ("a pilha local liga o CAPTCHA com a chave de teste") | ligado no `config.toml` desde a frente A, todo pedido de código sem token é recusado: os E2E da 003 a 009, o app da cliente e a ferramenta param de entrar na pilha local até as frentes C, D e E estarem na `main` | T044 põe o bloco com `enabled = false`; T112 liga depois de C, D e E integradas e roda E75; **decidido** (decisão do orquestrador em 03/12/2026): linha acrescentada ao R7 | nenhum |
| A7 | média | `web-e-avisos.md` (tabela de chaves) | o app da cliente e a ferramenta abrem a `turnstile.html` publicada pelo Negócios, mas nenhuma chave diz o endereço dela; e a página só existe com o Negócios publicado | **decidido** (decisão do orquestrador em 03/12/2026): `TURNSTILE_PAGE_URL` no `config/<flavor>.json` do app da cliente e no `.env` da ferramenta; plano e contratos ajustados; T060, T093, T103; T117 espera T115 | nenhum |
| A8 | média | spec (FR-029, item 7 de "O que o dono configura", entidade "Inscrição de avisos no navegador") contra o plano | o plano já lista as três diferenças; a do FR-029 muda um requisito: no app da cliente, "Sair de todos os lugares" vale em até 1 hora, não na consulta seguinte | virou a tarefa T008, **Espera o dono**, com a recomendação de aceitar; o FR-029 não muda aqui; T061 espera a resposta | o orquestrador leva ao dono |
| A9 | média | plano, "Frentes" ("D vai antes da C e da E") | se a frente D inteira entrasse cedo na `main`, o "Sair de todos os lugares" do app da cliente chamaria `sign_out_everywhere` antes de o banco existir na nuvem | T105: só os pacotes (T056 a T058) entram cedo; o app da cliente entra com T110 | nenhum |
| A10 | baixa | research, casos de borda ("o segundo envio recusa `invalid_transition`") | o código do banco é `invalid_status_transition` | corrigido no research; T027 e a tabela 4.5 usam o nome certo | nenhum |
| A11 | baixa | plano, research, `web-e-avisos.md` | ADRs numerados 0036 a 0038, mas o `ADR-0036` é do CI e o `ADR-0037` da 009 | trocados para ADR-0038, ADR-0039 e ADR-0040, na mesma ordem | nenhum |
| A12 | baixa | plano (migrations 2 e 4) | `admin_import_catalog` é recriada duas vezes (M2 aceita o e-mail sem conta; M4 recusa `p_submit`) | **decidido** (decisão do orquestrador em 03/12/2026): recriada uma vez só, na M2; data-model, plano, research e T016 e T026 ajustados | nenhum |
| A13 | baixa | data-model (M5) | a tabela de migrations do plano não cita `list_my_establishments` recriada, que o `rpc.md` pede | T031 recria na M5 | nenhum |
| A14 | baixa | spec FR-007 e data-model (M6) | o data-model descreve o `terms` do `get_my_access` só para a dona; a equipe aceita os termos da conta (spec 003) | T035 diz que o `terms` vale para os dois casos | nenhum |
| A15 | baixa | spec FR-057 ("o admin vê na análise quando o mesmo documento está em outro salão") | o rastreio do plano não cita onde | T095 confere o que a função de plataforma da 001 já devolve e mostra na ferramenta | nenhum |
| A16 | info | constitution I ("RLS, políticas e GRANT explícito") | as tabelas novas nascem com RLS, sem política e sem GRANT (só funções), como na 006 e na 007; é o caso mais fechado da regra | nada | nenhum |
| A17 | info | SC-006 (100% das donas e gerentes com segundo fator) | depende de `salon_second_step` ligada, que espera a `second-step` publicada (token do CI, item 0) | T111 e T123; o beta não deve abrir a salões além dos pilotos antes de T123 | nenhum |

Não conferido nesta passada: nada foi rodado (só documentos). Os nomes exatos das rotas, das
funções e da chave `SALON_SETTINGS_ENABLED` da 009 e da marca de quem fez da 008 entram quando
os `tasks.md` delas forem aprovados; a prova curta (T006) pode mudar T029, T050, T057, T058,
T060, T087 e T100.
