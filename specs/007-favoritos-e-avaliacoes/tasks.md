---
description: "Tarefas da spec 007: favoritos e avaliações de verdade"
---

# Tasks: Favoritos e avaliações de verdade

**Input**: documentos de `specs/007-favoritos-e-avaliacoes/` ([plan.md](plan.md),
[spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md),
[contracts/](contracts/), [quickstart.md](quickstart.md)).

**Prerequisites**: spec aprovada pelo dono em 01/12/2026 (8 respostas na opção A); plano
aprovado em 01/12/2026, "como recomendado" (P1 a P3 na opção A, já escritas na spec, no plano,
no research e nos contratos).

**Tests**: obrigatórios (constitution, princípio III; `CLAUDE.md`, seções 7 e 11). Cada
migration entra no mesmo commit que o pgTAP dela; toda tabela com `establishment_id` entra na
varredura de isolamento entre salões (`070`), e as tabelas da conta (`favorites`,
`store_review_prompts`) têm o isolamento entre contas provado (FR-040); cada ViewModel tocado
ou novo tem `bloc_test` em todos os estados; cada tela tocada tem widget test dos estados
novos, com fonte 2,0, leitor de tela e área de toque 48; cada ação tem os casos da
`WORKFLOW.md` 4.5 que se aplicam ([tabela no fim](#casos-da-workflow-45-por-ação)); cada passo
novo das functions tem `deno test` com `fetch` e banco falsos.

**Organização**: a fase 0 junta as pranchas, as regras de conteúdo, a prova curta das fotos e
o ponto de partida do banco. As fases 1 a 6 são as **seis frentes de implementação**, que
correm ao mesmo tempo sem mexer nos mesmos arquivos (tabela
[Frentes](#frentes-de-implementação)). A fase 7 é a integração, a revisão de segurança, a
nuvem e o roteiro no celular, com o orquestrador e o dono. Dentro de cada frente, a tarefa leva
o rótulo da história que serve; a sem rótulo é transversal. A tabela
[Onde cada história fica pronta](#onde-cada-história-fica-pronta) junta as tarefas de cada
história com o teste independente dela.

## Formato: `[ID] [P?] [Story] Descrição`

- **[P]**: pode rodar em paralelo dentro da frente (arquivo diferente, sem dependência
  pendente)
- **[Story]**: história da spec. [US1] = US-070 favoritar, [US2] = US-071 convidada,
  [US3] = US-072 avaliar, [US4] = US-073 fotos, [US5] = US-074 ver as avaliações,
  [US6] = US-075 resposta do salão, [US7] = US-076 pedir análise, [US8] = US-077 pedido da loja
- **Espera o dono**: a tarefa só começa (ou só termina) com algo que só o dono faz. **Espera
  Tnnn**: depende de uma tarefa de outra frente, já integrada na `main` ou trazida para a
  branch da frente pelo orquestrador. **Espera 006-Tnnn**: depende de uma tarefa da spec 006
  ([tasks da 006](../006-push-e-preferencias/tasks.md)).
- "M1" a "M8" são as migrations desta spec, na ordem do plano. Caminhos a partir da raiz do
  repositório. `cliente/` = `apps/cliente/lib/features/`, `cliente-test/` =
  `apps/cliente/test/features/`, `negocios/` = `apps/negocios/lib/features/`,
  `negocios-test/` = `apps/negocios/test/features/`, `db-tests/` = `supabase/tests/database/`,
  `fn/` = `supabase/functions/`.

## O que vem da spec 006, tarefa por tarefa

A 007 é escrita sobre a 006. Três graus de dependência:

| Precisa de | Por quê | Tarefas da 007 |
|---|---|---|
| **o banco da 006 antes** (M1 a M4 da 006, `20261201120000` a `20261201120300`, hoje no ramo `feat/006-db-push`, esperando o "pode enviar" do dono) | as migrations da 007 vêm depois na linha do tempo, e a M7 e a M8 recriam funções que a 006 recriou (`deliver_notification`, `push_kinds`, `push_data`, `claim_notification_deliveries`, `get_notification_preferences`, `set_notification_preference`, `get_account_deletion_summary`) | toda a frente A parte da base com o banco da 006 (T008); só a M7 (T042 a T046) e a M8 (T049) dependem do conteúdo dela; na nuvem, o banco da 007 só sobe depois do da 006 (T112) |
| **o push ligado** (canal `push` ligado pelo dono, 006-T076) | o "Como foi?" no celular | nada trava: o convite sai na lista e por e-mail com o push desligado ([avisos.md](contracts/avisos.md#se-a-spec-006-ainda-não-estiver-no-ar)); só o passo 2 do roteiro no celular (T117) confere a notificação, e só se o push estiver ligado |
| **o app da 006 na `main`** | a feature `push`, a CLI-62 de verdade e o `NotificationPreferences` da 006 | T086 (chave da CLI-62: a primeira rodada da 006 já está na `main`); T087 (o tipo novo no push do celular) **Espera 006-T047 e 006-T048** (segunda rodada do app da 006), para as duas specs não mexerem ao mesmo tempo em `cliente/push/` |
| **as functions da 006 na `main`** | o canal push e o `_shared/sentry.ts` | T058 e T059 (já na `main` desde 01/12/2026); T060 (contrato) espera também a resposta de exemplo da 006-T024 |

O resto (favoritos, avaliar, fotos, leituras públicas, busca, resposta, moderação, quadro da
loja, exclusão) funciona só com a lista do app e o e-mail, sem nada da 006 além da base do
banco.

## Regras de toda migration (frente A)

- Arquivos com os nomes do plano, depois de `20261201120300_add_push_account_effects_and_jobs`
  (spec 006): `20261202120000_add_review_types.sql`, `20261202120100_add_favorites.sql`,
  `20261202120200_add_reviews_and_photos.sql`, `20261202120300_add_review_lifecycle.sql`,
  `20261202120400_add_public_review_reads.sql`,
  `20261202120500_add_review_replies_and_reports.sql`, `20261202120600_add_review_notices.sql`
  e `20261202120700_add_review_account_effects_and_jobs.sql`. Nenhuma foi aplicada: se a `main`
  ganhar outra migration antes da integração, o timestamp sobe (depois de aplicada, nunca).
- Toda tabela nova nasce na mesma migration com `enable row level security`, **sem política e
  sem GRANT** para `anon` e `authenticated` ([contracts/policies.md](contracts/policies.md)).
- Toda função nova ou recriada: `security definer`, `set search_path = ''`, nomes
  qualificados, `revoke execute ... from public, anon` e o `grant` exato da tabela de funções
  do policies.md (mesmo em `create or replace`); recusa com `raise exception '<codigo>'`
  (ADR-0019), `not_found` com `errcode = 'P0002'`, `forbidden` com `42501`.
- Função recriada parte **da versão mais nova** (a da 006 quando a 006 recriou; a da 005 ou da
  004 nos outros casos) e só acrescenta; o pgTAP da spec dona continua verde.
- O cálculo com tempo recebe `p_now timestamptz`; prazo para avaliar, data da avaliação e
  silêncio sempre no fuso do salão (`private.local_date`, `private.local_day_start`).
- Validação: `npx supabase db reset`, `npx supabase test db` e
  `npx supabase db lint --schema public,private --fail-on error`, tudo verde. Na sessão do
  Claude: `dockerd` e `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`; sem Docker, a prova fica
  com o CI e o relatório avisa.
- Commit próprio `feat(db): ...`, com o pgTAP no mesmo commit e `Refs:` dos FR e US.
- Arquivos divididos com specs anteriores (`000_foundation`, `070_isolation`,
  `093_account_cleanup`, `128_notifications`, `131_account_and_closing`,
  `supabase/tests/fixtures/generate.psql`, `supabase/seed.sql`): só acrescentar, num bloco por
  migration, sem reordenar.
- **O Claude nunca aplica migration na nuvem.** A frente A trabalha só na branch dela; o banco
  chega à nuvem pelo push na `main`, e só depois da revisão de segurança independente (T111)
  e do "pode enviar" do dono (T112).

## Regras de toda tarefa de app (frentes C e D)

- MVVM do ADR-0024; repositório devolve `Result` e passa por `guardSupabase` (ADR-0019);
  service só embrulha a fonte (Supabase, Storage, `image_picker`, `in_app_review`), sem regra.
- `domain/` em Dart puro: nada de Flutter, Supabase ou pacote de plataforma nas entidades, nos
  repositórios abstratos e nos casos de uso.
- Instante em UTC convertido com o fuso do salão; prazo, "hoje" e datas vêm do `Clock`
  injetado e do fuso do salão, nunca do fuso do aparelho. O app nunca decide quem pode avaliar:
  mostra o `state` e o `can_review` que o banco devolve (regra 17).
- Textos só pelo ARB, **num bloco só** da frente em `apps/cliente/lib/l10n/app_pt.arb` ou
  `apps/negocios/lib/l10n/app_pt.arb`; rotas, DI raiz e exportações: só acrescentar, num bloco,
  sem reordenar (WORKFLOW 2.7).
- Cores, fontes e espaços só pelos tokens do `horelia_ui`. A cor do salão só na borda da
  resposta (DS-02); filtros, estrelas, abas e botões na paleta da Horélia (FR-024).
- Nenhum texto da avaliação, nome, e-mail, celular, id de conta ou de salão em claro em log,
  Sentry ou PostHog (FR-042, ADR-0023).
- **Pacote novo** (regra decidida em 01/12/2026): entra com **versão exata** (sem `^`),
  publicada **pelo menos 14 dias antes** do dia em que entra, conferida na página do pacote no
  pub.dev e anotada no commit e no ADR-0035.
- Antes de declarar pronto: `melos run gen`, `melos analyze`, `melos run format:check`,
  `melos run test:coverage` (80% em `domain` e `ui`).

---

## Phase 0: Pranchas, regras, prova curta e ponto de partida (fase 0 do plano)

**Purpose**: o que precisa existir antes do código que depende disso. Nenhuma frente espera a
fase 0 inteira: cada item trava só as tarefas listadas nele.

- [x] T001 **Espera o dono.** Prancha **NGW-05 Avaliações do salão** (nova, no padrão das
  NGW-01 a 04), com o conteúdo da tabela [Dependências de design](plan.md#dependências-de-design):
  nota e número com "As clientes veem a nota a partir de 3 avaliações", filtros "Todas" e "Sem
  resposta", cartão, "Responder", "Editar", "Apagar", folha com contador de 500, diálogo "Pedir
  análise" com os seis motivos, pedido aberto e decisão, avaliação tirada do ar, visão da
  profissional, carregando, vazio e erro. **Trava só T099** (a tela); T095 a T098 não esperam
- [x] T002 **Espera o dono.** Prancha **CLI-44 ajustada**: a frase "A avaliação aparece com o
  seu primeiro nome e a inicial do sobrenome", as fotos com progresso, "Tentar de novo" e
  "Tirar", a declaração embaixo das fotos só com foto e o motivo do botão desligado, "Você já
  avaliou" com "Apagar avaliação", os estados por link. **Trava só T076 e T079** (a tela);
  domínio, dados, ViewModel e testes com falsos não esperam
- [x] T003 **Espera o dono.** Prancha **CLI-24 ajustada**: "As clientes destacam" embaixo da
  nota, a aba com 1 ou 2 avaliações (sem média, barras e destaques), o filtro sem resultado
  com "Ver todas". **Trava só T082**
- [x] T004 **Espera o dono.** Ajuste da **CLI-13** com a linha "Nota" e os chips "4 ou mais" e
  "4,5 ou mais" ao lado de "Melhor avaliados" (resposta P1). **Trava só a parte de tela de
  T084**; o filtro no banco (T031) e no repositório não esperam
- [x] T005 **Espera o dono.** (a) **Regras de conteúdo das avaliações** (o que tira uma
  avaliação do ar), no mesmo texto das regras de foto do salão (spec 004, Q8c), para os termos
  de uso, a validar com o advogado junto com os outros pontos de LGPD; (b) **quem analisa os
  pedidos no beta** e em quanto tempo responde (sugestão da spec: o dono, em até 2 dias úteis).
  Não trava nenhuma frente (a ferramenta usa os seis motivos da US-076); **trava T114** (o
  app com avaliações chega às clientes) e entra no README da ferramenta (T101)
- [ ] T006 Prova curta das fotos (research R11), numa branch descartável
  `spike/007-image-picker` que **nunca** vai para a `main`, num Android de verdade (o celular
  do dono no cabo, na sessão ligada ao computador dele) ou num emulador Android de entrada, se
  a sessão tiver um: `image_picker` com `maxWidth`/`maxHeight` 2048 e qualidade 82; provar e
  anotar (a) que a galeria com PNG e com WebP devolve JPEG; (b) o tempo da versão de 800 px com
  o pacote `image` num isolate (meta: menos de 1 s num Android de entrada); (c) que no Android
  13 ou mais novo a escolha de fotos do sistema não pede permissão de arquivos. A versão de
  cada pacote da prova segue a regra dos 14 dias. **Trava só T078**
- [ ] T007 Decidir o caminho com o resultado de T006 e registrar no relatório ao orquestrador
  (e, pela frente F, no ADR-0035, T103): **deu certo** → segue o R11; **falhou** em (a) ou
  (b) → saída do R11: a versão grande também é convertida com o `image`, no mesmo isolate.
  Apagar a branch `spike/007-image-picker` depois do relatório
- [x] T008 Orquestrador: ponto de partida da frente A. Se o banco da 006 já estiver na `main`,
  a frente parte da `main`; senão, o orquestrador cria `base/007-impl` = `main` +
  `git cherry-pick origin/base/006-impl..origin/feat/006-db-push` (o banco da 006 já revisado)
  e a frente A parte dela. Nada desse ramo vai para a `main` antes do "pode enviar" do banco da
  006 (006-T073)

**Checkpoint**: as pranchas e as regras estão pedidas ao dono, com o que cada uma trava; a
saída das fotos está decidida; a frente A tem a base com o banco da 006.

---

## Phase 1: Frente A · banco (fases 1 a 3 do plano: M1 a M8, pgTAP, respostas de exemplo, concorrência)

**Purpose**: favoritos, avaliações, fotos, nota, leituras públicas, busca, resposta,
moderação, avisos, quadro da loja e exclusão, protegidos e testados no banco local. **Espera
T008** (a base com o banco da 006); não espera pranchas nem as outras frentes.

**Mexe só em**: `supabase/migrations/`, `supabase/tests/database/`, `supabase/tests/fixtures/`,
`supabase/tests/concurrency/`, `supabase/seed.sql`.

### M1 `20261202120000_add_review_types.sql`

- [x] T009 Criar `supabase/migrations/20261202120000_add_review_types.sql` com os tipos de
  [data-model.md](data-model.md#tipos-novos-migration-1): `public.review_status`
  (`published`, `replaced`, `cancelled_no_show`, `taken_down`), `public.review_highlight`
  (`service`, `punctuality`, `result`, `ambience`, `fair_price`, nessa ordem),
  `public.review_report_reason` (`offensive`, `personal_data`, `advertising`,
  `inappropriate_photo`, `wrong_place`, `other`), `public.review_report_status` (`open`,
  `upheld`, `dismissed`) e `alter type public.notification_kind add value` `review_invitation`
  e `review_replied` (sozinhos aqui: valor novo de enum não se usa na mesma transação, R13)
- [x] T010 [P] Ampliar `db-tests/000_foundation.test.sql` (bloco da M1): os quatro tipos e os
  dois valores existem, na ordem do data-model; nenhuma tabela ou função nova ainda
- [x] T011 Validar e fazer o commit de M1 (`feat(db): add the review types`; Refs: FR-015,
  FR-032, FR-033, FR-036)

### M2 `20261202120100_add_favorites.sql`

- [x] T012 [US1] Criar `supabase/migrations/20261202120100_add_favorites.sql`: `public.favorites`
  ([data-model.md](data-model.md#publicfavorites-migration-2)): PK `(profile_id,
  establishment_id)`, `created_at`, `updated_at` com `private.set_updated_at`, índice
  `favorites_profile_created_idx`, sem `deleted_at`, sem `target_type`, RLS ligada, **sem
  política e sem GRANT**; `public.set_favorite(p_establishment_id uuid, p_favorite boolean)`
  idempotente ([rpc-cliente.md](contracts/rpc-cliente.md#favoritos): `account_deleted`,
  `profile_incomplete`; guardar só lugar público, senão `not_found`; limite de 500 com
  `favorites_limit_reached`; tirar nunca recusa por lugar fora do ar; responde
  `{establishment_id, is_favorite, favorited_at}`) e `public.list_my_favorites(p_latitude,
  p_longitude, p_limit, p_offset)` (só públicos, o mais recente primeiro, `total` dos públicos,
  cada lugar por `private.place_summary`; `invalid_filter` fora de 1 a 50 ou deslocamento
  negativo; localização só para a consulta, como na spec 004)
- [x] T013 [US1] No mesmo arquivo, recriar a partir da versão da 005 `private.place_summary`,
  `private.place_summary_without_agenda`, `public.get_public_place`,
  `public.suggest_public_search` e `public.search_public_places` só com `is_favorite`
  (verdadeiro para a conta logada que guardou o lugar; falso para convidada), sem outra
  mudança de forma; GRANT de novo em cada uma
- [x] T014 [P] [US1] Criar `db-tests/150_favorites.test.sql` ([policies.md](contracts/policies.md#o-que-o-pgtap-prova)):
  guardar, tirar, guardar de novo (idempotência), toque repetido termina no último estado,
  limite de 500 (o 501.º recusado, tirar no limite funciona), lugar suspenso, encerrado e não
  aprovado some de `list_my_favorites` e do `total` e volta quando o salão volta (FR-006),
  tirar um lugar fora do ar funciona, conta excluída (`account_deleted`) e cadastro incompleto
  (`profile_incomplete`) recusados; **a conta B não lê nem muda os favoritos da A; `anon` e
  `authenticated` não leem `favorites` direto; nenhuma leitura pública ou do salão diz quem
  favoritou** (FR-009, FR-040); `is_favorite` certo na busca, no perfil e na sugestão, falso
  para `anon`
- [x] T015 [P] Ampliar `db-tests/000_foundation.test.sql` (bloco da M2): `favorites` na guarda
  de RLS com a exceção documentada "RLS sem política" (como `push_devices` da 006); nenhum
  GRANT de tabela; `search_path = ''` e `revoke` nas funções novas e recriadas
- [x] T016 Validar e fazer o commit de M2 (`feat(db): keep favorites in the account`; Refs:
  US-070, FR-001 a FR-009, FR-040)

### M3 `20261202120200_add_reviews_and_photos.sql`

- [x] T017 [US3] Criar `supabase/migrations/20261202120200_add_reviews_and_photos.sql` com
  `public.reviews`, `public.review_photos`, `public.review_photo_authorizations` e
  `public.establishment_ratings`, coluna por coluna como no [data-model.md](data-model.md#publicreviews-migration-3)
  (FK compostas com `establishment_id`, `appointment_id` único, `author_profile_id` anulável,
  `author_name` de 1 a 60, `rating` 1 a 5, `highlights` sem repetição e no máximo 5, `body` até
  500 depois do `btrim` e vazio vira `null`, `service_names`, `niche_codes`, `request_id`; os
  índices `reviews_one_live_per_author`, `reviews_request_key`, `reviews_public_idx`,
  `reviews_author_idx` e os dois `check` de par; `review_photos` com `position` 1 a 3, `path`
  único, tamanho e dimensões; a declaração com `statement_version` e `photo_count`;
  `establishment_ratings` com `average` gerada); RLS ligada, **sem política e sem GRANT** em
  todas; gatilhos `reviews_guard_change` (colunas congeladas, `frozen_column`; transições da
  tabela do data-model, `invalid_status_transition`), `reviews_refresh_rating` (chama
  `private.refresh_establishment_rating` na mesma transação, FR-028),
  `reviews_audit` (sem texto nem nome) e `review_photo_authorizations_refuse_change`
- [x] T018 [US4] No mesmo arquivo, a fila `private.review_media_purges` (nasce aqui, com as
  fotos: data-model, [fila](data-model.md#privatereview_media_purges-migration-3)), o gatilho
  `review_photos_purge` (after delete: as duas versões nos dois buckets) e
  `reviews_enqueue_photo_purge` (substituída apaga as fotos dela); RLS ligada, sem GRANT
- [x] T019 [US4] No mesmo arquivo, os buckets `review-media` (público, 5 MB, `image/jpeg`) e
  `review-held` (privado) e as políticas de `storage.objects` de
  [policies.md](contracts/policies.md#storage): `insert` da cliente por
  `private.can_upload_review_media(name, metadata)` (nome `<uuid v4>(.sm)?.jpg`, conta ativa e
  completa, freio de 18 arquivos sem avaliação em 24 h); `select` e `delete` no `review-media`
  só para `private.is_platform_admin()` (a ferramenta move a foto tirada do ar); todas as
  operações no `review-held` só para o admin; nenhum `update`. Conferir no banco local, antes
  de escrever `submit_review`, que o `owner_id` do objeto enviado pela sessão da cliente é o
  `auth.uid()` dela (é o que o envio confere, R11)
- [x] T020 [US3] No mesmo arquivo, as funções internas de [data-model.md](data-model.md#funções-internas-novas):
  `private.review_deadline` (fim do 30.º dia depois do dia do atendimento, no fuso do salão),
  `private.review_eligibility` (`ok`, `not_found`, `review_not_allowed`,
  `review_window_closed`, `review_already_exists`; salão suspenso é `ok`, encerrado é
  `review_not_allowed`, FR-014), `private.review_author_name` ("Juliana M."; só o primeiro
  nome sem sobrenome), `private.refresh_establishment_rating` (recontagem do salão, `insert …
  on conflict do update`), `private.review_json(p_review, p_audience)` (`author` aqui; nunca
  `author_profile_id` em `public` e `salon`) e `private.can_upload_review_media`
- [x] T021 [US3] No mesmo arquivo, as funções da cliente de [rpc-cliente.md](contracts/rpc-cliente.md#avaliar):
  `public.get_review_context` (nunca recusa por estado; `can_review`, `reviewed`, `not_yet`,
  `not_allowed`, `window_closed`; outra conta e inexistente respondem `not_found`);
  `public.submit_review` com os 11 passos da tabela (trava `for update` do atendimento;
  `request_id` devolve a mesma avaliação; `invalid_request`; conferência dos arquivos com
  `owner_id`, versão `.sm.jpg`, sem avaliação, JPEG até 5 MB, 1 a 2048 px →
  `review_photo_invalid`; `photo_authorization_required`; substitui a anterior no ar no mesmo
  salão; grava fotos e declaração `review-photos-1`; cancela o `review_invitation` ainda não
  entregue; responde no formato `author` com `store_prompt_eligible`); `public.delete_my_review`
  (apaga a linha em qualquer situação, cascata, fila de arquivos, nota recalculada, responde
  `{appointment_id, can_review}`). `account_deleted` por `assert_profile_active` em todas
  (FR-044)
- [x] T022 [P] [US3] Criar `db-tests/151_review_submit.test.sql` (SC-001): cada recusa de
  `review_eligibility` (futuro, a confirmar pelo salão, cancelado, faltou, outra conta,
  inexistente, salão encerrado), o prazo de 30 dias no fuso do salão com `p_now` (último
  minuto do 30.º dia aceita, primeiro minuto do 31.º recusa) e com o horário de verão
  (`America/Santiago`), o mesmo `request_id` devolve a mesma avaliação (toque duplo), dois
  envios do mesmo atendimento com `request_id` diferente (o segundo `review_already_exists`),
  salão suspenso aceita e a avaliação fica fora da leitura pública, nota fora de 1 a 5,
  destaque repetido e texto de 501 caracteres (`invalid_request`), "Juliana M." e só o
  primeiro nome, o convite agendado é cancelado no envio, `get_review_context` em cada estado
  e `not_found` igual para outra conta e inexistente, `account_deleted`, `profile_incomplete`
- [x] T023 [P] [US4] Criar `db-tests/153_review_photos.test.sql`: a política do bucket (nome
  fora do formato recusado, conta excluída e incompleta recusadas, o 19.º arquivo em 24 h
  recusado; a cliente não lê, não muda e não apaga objetos; o admin lê e apaga no
  `review-media` e tudo no `review-held`); `submit_review` recusa arquivo de outra conta, sem a
  versão pequena, já usado por outra avaliação, maior que 5 MB, com dimensão acima de 2048
  (`review_photo_invalid`); com foto e sem declaração, `photo_authorization_required`; a
  declaração não muda (`frozen_column`); apagar e substituir põem as duas versões na fila
- [x] T024 [P] Ampliar `db-tests/000_foundation.test.sql` e `db-tests/070_isolation.test.sql`
  (blocos da M3): as quatro tabelas e a fila na guarda de RLS sem política; nenhum GRANT;
  `reviews`, `review_photos`, `review_photo_authorizations` e `establishment_ratings` na
  varredura de isolamento entre salões (FR-039, FR-041)
- [x] T025 Validar e fazer o commit de M3 (`feat(db): add reviews of completed visits with
  photos`; Refs: US-072, US-073, FR-010 a FR-012, FR-014 a FR-019, FR-021, FR-041, FR-044)

### M4 `20261202120300_add_review_lifecycle.sql`

- [x] T026 [US3] Criar `supabase/migrations/20261202120300_add_review_lifecycle.sql`: gatilho
  `appointments_review_effects` (after update de `status` em `appointments`):
  `completed → no_show` passa a avaliação (`published` ou `taken_down`) para
  `cancelled_no_show` e cancela o `review_invitation` ainda não entregue (FR-013);
  `no_show → completed` devolve a avaliação a `published`, ou a `replaced` com
  `replaced_by_review_id` se ela já tiver outra no ar no salão (resposta P3); tudo na mesma
  transação da correção, com `audit_log`. O agendamento do convite **não** entra aqui (é da M7)
- [x] T027 [US3] No mesmo arquivo, recriar `private.appointment_json` (a partir da versão da
  005) com `rating` (só em `published`), `can_review`, `review_deadline` e o objeto `review`
  de [rpc-cliente.md](contracts/rpc-cliente.md#cartões-de-anteriores-cli-40)
  (`replaced_by_published_at` para a frase "Substituída…", `taken_down_reason`)
- [x] T028 [P] [US3] Criar `db-tests/152_review_lifecycle.test.sql`: substituição pela visita
  nova (a anterior `replaced`, a nota conta só a nova, o cartão antigo traz a data da nova);
  apagar pela autora (cascata em fotos, declaração e resposta; "Avaliar" volta no prazo e não
  volta fora dele); correção para "faltou" (sai da nota, cartão sem avaliação) e volta para
  "concluído" (volta à nota; ou `replaced` com outra no ar) (resposta P3); envio e correção
  disputando a trava (quem grava primeiro vence; o envio depois da falta recebe
  `review_not_allowed`); colunas congeladas e transições fora da tabela recusadas;
  `appointment_json` em cada `review.status`
- [x] T029 Validar e fazer o commit de M4 (`feat(db): follow the review when a visit is
  corrected`; Refs: US-072, FR-013, FR-020, FR-021)

### M5 `20261202120400_add_public_review_reads.sql`

- [x] T030 [US5] Criar `supabase/migrations/20261202120400_add_public_review_reads.sql`:
  `private.public_rating` (só com `live_count >= 3`: `average`, `star_counts`,
  `top_highlights` com os três mais marcados, desempate pela ordem do tipo, só com pelo menos 1
  marca; abaixo de 3, nulos e `count` 0, resposta 5, FR-026a); `review_json` com o formato
  `public` (sem autora, sem atendimento, sem profissional, sem fotos tiradas do ar);
  `public.get_public_place_reviews` de [rpc-cliente.md](contracts/rpc-cliente.md#avaliações-do-lugar-público)
  (`anon` e `authenticated`; só `published` de salão público, senão `not_found`; filtros
  `all`, `photos` e nicho; cursor `<published_at µs>.<id>`; 1 a 50; `filters` só com nichos
  que têm avaliação; `total_live` sempre; `accent_color` e `timezone`)
- [x] T031 [US5] No mesmo arquivo, `private.place_summary`, `private.place_summary_without_agenda`
  e `public.get_public_place` com `rating` e `review_count` de `public_rating`; `drop` e
  `create` de `public.search_public_places` (e `private.search_places_without_agenda`) com
  `p_min_rating numeric default null` (aceita `4.0` e `4.5`; sem nota não passa), `best_rated`
  pela média (sem nota no fim, depois número de avaliações, depois distância) e a relevância
  `0,5 × texto + 0,3 × distância + 0,2 × nota` com 0,5 para quem não tem nota (R7); GRANT de
  novo; o app de hoje, que não manda o parâmetro, segue funcionando
- [x] T032 [P] [US5] Criar `db-tests/154_public_reviews.test.sql`: só `published` de salões
  públicos (suspenso, encerrado, não aprovado → `not_found`); **busca recursiva nas chaves e
  nos valores de cada resposta pública (`get_public_place_reviews`, `get_public_place`,
  `search_public_places`, `list_my_favorites`) pelo uuid da autora: nenhuma ocorrência**
  (FR-039); regra das 3 (2 avaliações: lista sem média, sem barras e sem destaques; 3: tudo);
  barras, média com uma casa e os três destaques; filtros por foto e nicho; páginas sem
  repetir nem pular com avaliação nova no meio; foto tirada do ar fora; resposta do salão com o
  nome; avaliação tirada do ar ou cancelada pela falta some da lista e da nota na mesma
  transação (FR-028, SC-006)
- [x] T033 [P] [US5] Criar `db-tests/155_search_rating.test.sql`: `best_rated` com e sem nota
  (sem nota no fim); `p_min_rating` 4,0 e 4,5 (sem nota não passa; 4,0 exato passa); termo de
  nota na relevância (salão sem nota no meio da escala); **plano pago não muda a nota nem a
  ordem** (FR-027); chamada sem o parâmetro novo responde como antes
- [x] T034 Validar e fazer o commit de M5 (`feat(db): show the real rating in public reads
  and search`; Refs: US-074, FR-022 a FR-028, FR-026a, FR-039)

### M6 `20261202120500_add_review_replies_and_reports.sql`

- [x] T035 [US6] Criar `supabase/migrations/20261202120500_add_review_replies_and_reports.sql`:
  `public.review_replies` e `public.review_reports` ([data-model.md](data-model.md#publicreview_replies-migration-6)),
  RLS ligada, sem política e sem GRANT; `review_replies_audit` (publicar, editar e apagar com o
  texto antigo e o novo e o papel); `review_reports_one_open`; `review_reports_audit`; o gatilho
  `reviews_close_open_report` (before delete em `reviews`: o pedido aberto fecha como
  `dismissed` com o motivo do sistema "A autora apagou a avaliação")
- [x] T036 [US6] No mesmo arquivo, as funções do salão de [rpc-salao-e-admin.md](contracts/rpc-salao-e-admin.md#salão):
  `public.list_salon_reviews` (dona, gerência e profissional por
  `private.require_salon_member`; `published` e `taken_down`; `unanswered`; `can_reply` só para
  dona e gerência; a profissional recebe sem `report`; `summary` com `public_threshold`;
  `invalid_filter`); `public.save_review_reply` (dona e gerência; `review_not_published`; 1 a
  500; idempotente com o mesmo texto; **sem aviso ainda**: o aviso entra na M7);
  `public.delete_review_reply`; `[US7]` `public.request_review_analysis` (dona e gerência;
  `review_not_published`; `other` pede nota de 10 a 300; com um aberto, devolve o aberto).
  Avaliação de outro salão responde `not_found`
- [x] T037 [US7] No mesmo arquivo, as funções do admin (`private.is_platform_admin()`, motivo
  por `private.moderation_reason`): `admin_list_review_reports`, `admin_take_down_review`
  (fecha o pedido aberto como `upheld`), `admin_restore_review` (ou `replaced`),
  `admin_take_down_review_photo`, `admin_restore_review_photo`, `admin_dismiss_review_report`
- [x] T038 [P] [US6] Criar `db-tests/156_review_replies.test.sql`: dona e gerência publicam,
  editam e apagam; o mesmo texto de novo não muda nada; profissional lê sem `can_reply` e é
  recusada (`forbidden`) ao responder; **o salão A não lê as avaliações internas nem responde
  as do salão B** (`not_found`; US-075, cenário 7); resposta só em `published`; histórico no
  `audit_log`; nenhum `author_profile_id`, e-mail ou celular na resposta
- [x] T039 [P] [US7] Criar `db-tests/157_review_moderation.test.sql`: pedido só por dona e
  gerência; um aberto por avaliação (o segundo devolve o primeiro); **o salão A não lê nem cria
  pedidos sobre as avaliações do B**; admin tira do ar (some da leitura pública e da nota),
  devolve (volta, ou `replaced`), tira e devolve uma foto, recusa o pedido (avaliação fica no
  ar); não admin recebe `forbidden`; motivo curto recusado; a autora apaga com pedido aberto e
  ele fecha como `dismissed`; histórico com quem, quando e motivo (FR-035)
- [x] T040 [P] Ampliar `db-tests/000_foundation.test.sql` e `db-tests/070_isolation.test.sql`
  (blocos da M6): `review_replies` e `review_reports` na guarda de RLS e na varredura de
  isolamento
- [x] T041 Validar e fazer o commit de M6 (`feat(db): let the salon reply to and report
  reviews`; Refs: US-075, US-076, FR-029 a FR-031, FR-033 a FR-035)

### M7 `20261202120600_add_review_notices.sql`

- [x] T042 Criar `supabase/migrations/20261202120600_add_review_notices.sql` (**parte das
  versões da 006**: só funciona sobre a base de T008): coluna `review_invitation boolean not
  null default true` em `public.profile_notification_preferences`;
  `private.in_app_only_kinds()` com `review_replied`; recriar `private.notification_text` (os
  textos de [avisos.md](contracts/avisos.md#textos), "o seu atendimento" com mais de um
  serviço), `private.deliver_notification` (lê `in_app_only_kinds` antes de qualquer envio de
  fora; `review_invitation` confere atendimento `completed`, sem avaliação, no prazo, conta
  ativa, senão `cancelled`; `review_replied` confere que a avaliação e a resposta existem; a
  chave nova no "tipo ligado"), `private.push_kinds` e `private.push_data`
  (`review_invitation` com `appointment_id` e `expires_at = review_deadline`, sem o nome do
  serviço), `public.claim_notification_deliveries` (convite já avaliado, com falta ou fora do
  prazo → `skipped` com `stale`), `public.get_notification_preferences` e
  `public.set_notification_preference` (aceita `review_invitation`)
- [x] T043 [US3] No mesmo arquivo, `private.schedule_review_invitation(p_appointment_id,
  p_now)` com os quatro passos de [avisos.md](contracts/avisos.md#review_invitation-fr-036)
  (`greatest(ends_at + 2 h, p_now)` ajustado ao silêncio; não nasce depois do prazo, com
  avaliação ou conta excluída; `dedupe_key = 'review_invitation:<appointment_id>'`) e o
  gatilho `appointments_schedule_review_invitation` (after update de `status`, todo
  `* → completed`: o salão marca, o fechamento automático da 005, a volta de "faltou"; resposta
  P2); `[US6]` recriar `public.save_review_reply` com o aviso `review_replied` na primeira
  publicação, `deliver_at = now()`, `dedupe_key = 'review_replied:<review_id>'`, só quando a
  autora tem conta
- [x] T044 [P] Criar `db-tests/158_review_notices.test.sql` com `p_now`: o convite nasce ao
  concluir pelo salão (fim + 2 h), pelo fechamento automático (na hora do fechamento, resposta
  P2) e na volta de "faltou" (o convite cancelado volta a `scheduled`; um já entregue não se
  repete); respeita o silêncio das 21h às 8h no fuso do salão; um por atendimento; cancelado
  por avaliação, por falta e pela exclusão; não nasce depois do prazo; a entrega e o `claim`
  conferem a situação (`cancelled` e `skipped`/`stale`); a chave `review_invitation` desligada
  tira o e-mail e o push e mantém a lista; `review_replied` só na lista, uma vez por avaliação
  (editar, apagar e publicar de novo não avisam de novo); textos dos dois tipos; `push_data`
  sem serviço
- [x] T045 [P] Ampliar `db-tests/128_notifications.test.sql` (bloco da M7): os tipos novos na
  entrega e as funções recriadas mantêm os casos da 005 e da 006
- [x] T046 Validar e fazer o commit de M7 (`feat(db): invite to review and tell the author
  about the reply`; Refs: US-072, US-075, FR-032, FR-036)

### M8 `20261202120700_add_review_account_effects_and_jobs.sql`

- [x] T047 [US8] Criar `supabase/migrations/20261202120700_add_review_account_effects_and_jobs.sql`:
  `public.store_review_prompts` (RLS ligada, sem política e sem GRANT) e
  `public.claim_store_review_prompt(p_review_id uuid) returns boolean` ([rpc-cliente.md](contracts/rpc-cliente.md#pedido-de-avaliação-na-loja):
  `true` só com avaliação dela, `published`, nota 4 ou 5, enviada há até 10 minutos e a última
  vez nula ou há mais de 3 meses, marcando a vez no mesmo passo; senão `false`;
  `account_deleted`)
- [x] T048 No mesmo arquivo, `public.claim_review_media_purges` e
  `public.finish_review_media_purge` (só `service_role`, [rpc-salao-e-admin.md](contracts/rpc-salao-e-admin.md#funções-só-para-a-service_role-edge-function-account-cleanup));
  `private.purge_review_media_orphans(p_now)` (arquivos sem avaliação há mais de 24 h, fotos
  de avaliações canceladas pela falta depois dos 7 dias de correção, e a fila feita há mais de
  30 dias); a tarefa `reviews-purge-media` (`41 4 * * *`, pelo `run_agenda_job` da 005, com
  trava); `private.kick_account_cleanup` recriado a partir da versão da 003 para chamar a
  função também quando há arquivo vencido na fila
- [x] T049 **Regra 12 da seção 7.** No mesmo arquivo, `private.erase_reviews_of_profile()` e
  o gatilho `profiles_erase_reviews` (after update de `deleted_at` de nulo para preenchido, na
  mesma transação de `private.erase_account`, spec 003, FR-029) com a tabela de
  [data-model.md](data-model.md#o-que-a-exclusão-da-conta-faz-fr-043-fr-044): favoritos
  apagados; avaliações com "Cliente da Horélia", `author_profile_id` e `request_id` nulos;
  fotos e declarações apagadas e arquivos na fila com `account_deleted`; pedidos de análise
  ficam; `store_review_prompts` apagado. Recriar `public.get_account_deletion_summary` **a
  partir da versão da 006 (M4)** com `live_reviews` e `review_photos`, e
  `private.account_data_export` com as partes `favorites` e `reviews` por
  `private.export_review_data` (salão, data, situação, nota, destaques, texto, serviços,
  resposta, lista das fotos sem o arquivo)
- [x] T050 [P] Criar `db-tests/159_review_account_effects.test.sql` (SC-008), **chamando
  `private.erase_account`** (não um `update` solto): favoritos apagados; avaliações no ar com
  "Cliente da Horélia" e sem `author_profile_id`; a nota do salão não muda; fotos e
  declarações apagadas e as duas versões de cada foto na fila; pedidos ficam;
  `store_review_prompts` apagado; tudo ou nada (uma falha no meio desfaz tudo); o resumo com
  `live_reviews` e `review_photos` antes da exclusão; a cópia com `favorites` e `reviews`;
  `set_favorite`, `submit_review`, `delete_my_review` e `claim_store_review_prompt` depois da
  exclusão recusados com `account_deleted` (FR-044); `claim_store_review_prompt` com nota 3,
  4 e 5, depois de 10 minutos, dentro e depois de 3 meses, avaliação de outra conta (SC-007);
  `claim_review_media_purges` e `finish_review_media_purge` recusados para `authenticated`; a
  tarefa diária pega o arquivo solto de mais de 24 h e não o de 23 h
- [x] T051 [P] Ampliar `db-tests/131_account_and_closing.test.sql` (resumo e cópia na forma
  nova, os campos da 005 e da 006 intactos) e `db-tests/093_account_cleanup.test.sql`
  (`kick_account_cleanup` chama a função com arquivo vencido na fila e não chama sem nada)
- [x] T052 Validar e fazer o commit de M8 (`feat(db): erase reviews with the account and ask
  for store reviews`; Refs: US-077, FR-037, FR-043, FR-044)

### Exemplos, respostas de exemplo e concorrência

- [x] T053 [P] Ampliar `supabase/seed.sql` (só banco local; bloco da 007): no Studio Bela Flor,
  uma cliente de teste com um atendimento concluído há 2 dias, um há 40 dias e um "faltou"; 5
  avaliações com destaques, uma com foto de exemplo e uma com resposta; no Ateliê Íris, 2
  avaliações ([quickstart.md](quickstart.md#2-banco-local)) (`chore(db): add review examples
  to the local seed`)
- [x] T054 Ampliar `supabase/tests/fixtures/generate.psql` (bloco da 007) e gerar com
  `supabase/tests/fixtures/generate.sh` cada arquivo nomeado em [rpc-cliente.md](contracts/rpc-cliente.md)
  e [rpc-salao-e-admin.md](contracts/rpc-salao-e-admin.md) (sucessos e recusas), mais
  `claim_notification_deliveries.review_invitation.json` e `claim_review_media_purges.json`;
  conferir que nenhum arquivo traz o uuid de uma autora em leitura pública (`test(db): add the
  rpc fixtures of spec 007`)
- [x] T055 [P] Criar o cenário em `supabase/tests/concurrency/scenarios/` (no padrão dos que
  existem) e somar a `supabase/tests/concurrency/run.sh`: 10 sessões enviando a avaliação do
  mesmo atendimento com `request_id` diferente → exatamente uma avaliação; envio contra a
  correção para "faltou" → um resultado consistente (avaliação `cancelled_no_show` ou envio
  recusado), nunca avaliação no ar de atendimento com falta
- [x] T056 Validação completa da frente (`db reset`, `test db`, `db lint`, `generate.sh` sem
  diferença, `concurrency/run.sh`) e relatório com o resumo para a revisão de segurança (T111)

**Checkpoint (frente A pronta)**: M1 a M8 com pgTAP verdes no local, respostas de exemplo e
concorrência; fica na branch até T111 e T112.

---

## Phase 2: Frente B · funções do servidor (fase 3 do plano)

**Purpose**: o molde do "Como foi?" na `dispatch-notifications` e o passo das fotos na
`account-cleanup`. Começa já, contra os contratos e um banco falso; só o teste de contrato
espera a frente A.

**Mexe só em**: `supabase/functions/` (sem pacote novo: `deno.json` e `deno.lock` não mudam).

- [x] T057 [P] [US3] Criar `fn/dispatch-notifications/templates/review_invitation.ts` no padrão
  dos outros (`common.ts`): assunto e texto de [avisos.md](contracts/avisos.md#textos), botão
  "Avaliar" para `/appointments/<id>/review`, sem recado nem profissional; registrar em
  `fn/dispatch-notifications/templates/mod.ts`. Testes em
  `fn/dispatch-notifications/templates/review_invitation_test.ts` (ou no teste dos moldes que
  já existe): um serviço e vários, link certo, nenhum dado de outra pessoa
- [x] T058 [P] [US6] Em `fn/dispatch-notifications/handler_test.ts` (e, só se o teste mostrar
  que precisa, em `handler.ts`): um item de e-mail de tipo sem molde (`review_replied`) vira
  `skipped` sem envio; um item de push `review_invitation` monta a mensagem só de dados com
  `appointment_id` e `expires_at` pelo `fn/dispatch-notifications/push/message.ts` da 006, sem
  campo de serviço (spec 006, Q7)
- [x] T059 Em `fn/account-cleanup/handler.ts`, o passo das fotos (R12): `claim_review_media_purges`
  → apaga as duas versões em cada bucket pela API do Storage com a `service_role` → 
  `finish_review_media_purge`; "não existe" conta como apagado; falha guarda o código curto e
  o `reportFailure` do `_shared/sentry.ts` da 006 com o id da fila; nenhum caminho de arquivo
  no log; o passo nunca segura o passo das contas. Testes em `fn/account-cleanup/handler_test.ts`
  com `fetch` e banco falsos: apagou, já não existia, falha e nova tentativa, nada na fila, o
  console espionado nunca recebe o caminho do arquivo (FR-043, SC-008)
- [x] T060 **Espera T054 e 006-T024.** Teste de contrato: os esquemas `zod` aceitam
  `supabase/tests/fixtures/rpc/claim_notification_deliveries.review_invitation.json` e
  `claim_review_media_purges.json` e recusam o mesmo objeto sem o campo obrigatório
- [x] T061 Validar (`deno fmt --check && deno lint`, `deno check --frozen */index.ts`,
  `deno test --frozen --allow-env`) e fazer os commits por peça
  (`feat(functions): add the review invitation e-mail`,
  `feat(functions): purge review photos from storage`; Refs: FR-036, FR-043)

**Checkpoint (frente B pronta)**: `deno test` verde com o molde e o passo das fotos; o teste de
contrato passa com as respostas de exemplo da frente A.

---

## Phase 3: Frente C · app da cliente (fase 4 do plano)

**Purpose**: favoritos de verdade, a feature `reviews`, as telas CLI-13, 24, 40, 44, 50, 51,
62 e 64 ajustadas, o quadro da loja e os cenários E40 a E43. Começa já pelo domínio, pelos
textos e pelos ViewModels, com falsos e o modo demonstração; as telas esperam as pranchas.

**Mexe só em**: `apps/cliente/` (inclusive `pubspec.yaml`, `android/`, `config/*.example.json`,
`integration_test/`, e o bloco da frente no ARB, nas rotas e no DI raiz),
`packages/horelia_core/` (códigos), `tools/e2e/` e o `pubspec.lock` da raiz.

### Base

- [x] T062 [P] Somar a `ConflictCodes` em `packages/horelia_core/lib/src/failures/app_failure.dart`:
  `favoritesLimitReached`, `reviewNotAllowed`, `reviewWindowClosed`, `reviewAlreadyExists`,
  `photoAuthorizationRequired`, `reviewPhotoInvalid`, `reviewNotPublished`,
  `reviewReportOpen`, com teste em `packages/horelia_core/test/src/failures/app_failure_test.dart`
  (`feat(core): add the favorite and review codes`)
- [x] T063 [P] Bloco de textos da frente em `apps/cliente/lib/l10n/app_pt.arb` com a tabela de
  [app.md](contracts/app.md#textos-arb-pt-br) (palavras das notas, estrelas, declaração,
  estados por link, cartões de Anteriores, destaques, filtros, "Nota" e os dois chips, fotos,
  favoritos, a chave da CLI-62, o push) e as mensagens dos códigos novos; `melos run gen`;
  revisão com `design:ux-copy`
- [ ] T064 **Espera T103** (ADR-0035) **e T007.** Somar a `apps/cliente/pubspec.yaml`, com
  **versão exata publicada há pelo menos 14 dias** (regra de 01/12/2026, conferida no pub.dev e
  anotada no commit): `image_picker` e `in_app_review` (a estável mais nova que cumpre a regra e
  roda no Flutter 3.47.9) e `image` na mesma versão que o workspace já usa (4.13.1, da
  `tools/catalog_import`); `pubspec.lock` da raiz; `CAMERA` em
  `apps/cliente/android/app/src/main/AndroidManifest.xml` (pedida só no toque em "Tirar
  foto"), sem permissão de leitura de arquivos (`build(deps): add image picker and in-app
  review to the client app`; Refs: ADR-0035)
- [x] T065 [P] `STORE_REVIEW_ENABLED` em `apps/cliente/config/dev.example.json`,
  `stg.example.json` e `prod.example.json` (falso nos exemplos), lido pela configuração em
  `apps/cliente/lib/app/config/`; teste: ausente ou falso → quadro da loja desligado

### US1 · favoritar de verdade

- [x] T066 [US1] Domínio em `cliente/favorites/domain/`: `FavoritesRepository` com
  `choose(String placeId, {required bool favorite}) → Future<Result<bool>>` no lugar de
  `toggle`, `list({int offset})` com o total e `changes()` igual; `FavoriteChange` acompanha;
  `favorite_toggle.dart` sai se só servia ao `toggle`. Testes das entidades
- [x] T067 [US1] `cliente/favorites/data/services/favorites_service.dart` (`set_favorite`,
  `list_my_favorites` pelo `guardSupabase`) e
  `cliente/favorites/data/repositories/supabase_favorites_repository.dart` (R1: junta os toques
  do mesmo lugar por 300 ms e manda só o último; emite a mudança otimista em `changes()`
  **antes** da resposta; na falha, emite a volta e devolve a falha; `favorites_limit_reached`
  com o texto do ARB); DTO e mapeador; sai `catalog_favorites_repository.dart`; o
  `demo_favorites_repository.dart` acompanha; `cliente/favorites/favorites_di.dart`; evento
  `favorite_set` (`favorite`, `screen`). Testes com `mocktail` e relógio falso em
  `cliente-test/favorites/supabase_favorites_repository_test.dart`: toque duplo manda um só
  com o último estado, falha volta, respostas fora de ordem terminam no último toque
- [x] T068 [US1] `cliente/favorites/ui/view_models/favorites_view_model.dart` e o estado
  (`loading`, `success(places, total)`, `empty`, `failure`, `guest`; "Desfazer" por 4 s que
  chama `choose(favorite: true)`; mais páginas ao rolar) e
  `cliente/favorites/ui/views/favorites_view.dart` (CLI-50: título "3 lugares", cartão da
  busca, vazio com "Descobrir lugares", esqueleto, erro com "Tentar de novo", convite para
  convidada que recarrega ao voltar logada). `bloc_test` em todos os estados e widget tests
  (fonte 2,0, leitor de tela, área de toque 48, aberta por link sozinha com saída)
- [x] T069 [US1] O coração do Início (`cliente/home/`), do Descobrir em lista e mapa
  (`cliente/discover/`) e do perfil do lugar (`cliente/establishment/`) passa a usar `choose` e
  a ouvir `changes()`, sem recarregar a tela (FR-002); falha volta o coração com o aviso do
  DS-06 (FR-003). Testes de ViewModel de cada tela: mudança numa tela aparece nas outras;
  falha volta; toque duplo

### US2 · convidada que quer favoritar ou avaliar

- [x] T070 [US2] `PendingFavorite(placeId)` na memória dos ViewModels do Início, do Descobrir e
  do perfil do lugar: o toque da convidada abre o fluxo de entrada da spec 003 pela rota de
  origem (`apps/cliente/lib/app/router/entry_flow.dart`); ao voltar logada e com o cadastro
  completo, conclui `choose(favorite: true)`; cadastro incompleto passa pelo completar cadastro
  (FR-008) e volta; fechar o convite descarta a intenção, sem nada no servidor. Testes de
  ViewModel e de rota: volta à mesma tela com o coração cheio, sem telas de login na pilha
  (regra 16), fechar sem entrar, cadastro incompleto

### US3 · avaliar um atendimento concluído

- [x] T071 [US3] Criar com `tools/create_feature.sh cliente reviews` o esqueleto de
  `cliente/reviews/` ([app.md](contracts/app.md#feature-reviews-nova)) e o domínio em Dart
  puro: `ReviewContext` (com o `state`), `MyReview`, `ReviewDraft` (com o `requestId` gerado
  uma vez), `ReviewPhotoDraft`, `PlaceReviewsPage`, `RatingSummary`, `PublicReview`,
  `ReviewReply`, `ReviewHighlight` (troca o `ReviewPraise` da spec 002, mesma ordem e valores),
  `ReviewFilter`; os repositórios abstratos `ReviewsRepository` e `StoreReviewRepository`;
  testes das entidades (nome e iniciais)
- [x] T072 [US3] DTOs freezed em `cliente/reviews/data/models/` e
  `cliente/reviews/data/mappers/review_mapper.dart` (datas no fuso do salão). Testes com as
  respostas de exemplo (`get_review_context*.json`, `submit_review*.json`,
  `get_public_place_reviews*.json`, `delete_my_review.json`); até T054 chegar, com cópias
  locais do formato do contrato, trocadas pelos arquivos gerados em T091
- [x] T073 [US3] `cliente/reviews/data/services/reviews_service.dart` e
  `cliente/reviews/data/repositories/supabase_reviews_repository.dart` (`context`, `submit`,
  `delete`, `placeReviews`, com as falhas da tabela do contrato) e
  `demo_reviews_repository.dart` (modo demonstração com as avaliações fictícias da spec 002);
  `cliente/reviews/reviews_di.dart` e o bloco no DI raiz (`apps/cliente/lib/app/di/injector.dart`).
  Testes do repositório: cada recusa vira o `ConflictFailure` certo, `not_found`, rede
- [x] T074 [US3] Caso de uso `cliente/reviews/domain/use_cases/submit_review.dart`: sobe as
  fotos que faltam, uma por uma, com o progresso de cada uma; só com todas no ar chama `submit`
  com o `requestId` do rascunho; uma foto que falha deixa o rascunho como está (FR-019). Testes:
  ordem, falha de uma foto, nova tentativa não sobe de novo o que já subiu, toque duplo cai na
  mesma avaliação
- [x] T075 [US3] `cliente/appointments/ui/view_models/review_view_model.dart` e o estado
  (trocam os atuais): abre por `context` e trata cada `state` (`can_review`, `reviewed` com
  "Apagar avaliação" e confirmação, `not_yet`, `not_allowed`, `window_closed`, `not_found`);
  convidada vê o convite e recarrega ao voltar logada (US-071, cenário 5); nota com a palavra;
  destaques; texto até 500; "Enviar avaliação" desligado sem nota ou sem a declaração, com o
  motivo; durante o envio, tudo travado e um envio por toque duplo; falha mantém tudo com o
  aviso do DS-06 (regra 13); envio recusado por `review_not_allowed` mostra "Este atendimento
  não pode mais ser avaliado"; eventos `review_opened` (`from`), `review_submitted` (`rating`,
  `highlight_count`, `has_text`, `photo_count`), `review_failed` (`code`) e `review_deleted`,
  sem texto (FR-042). `bloc_test` em todos os estados
- [x] T076 [US3] **Espera T002.** `cliente/appointments/ui/views/review_view.dart` (CLI-44)
  pela prancha ajustada: estrelas com o nome da nota para o leitor de tela, destaques com o
  estado, contador, a frase do nome, cada estado por link com saída (Anteriores ou
  Agendamentos, regra 15), `PopScope(canPop: false)` durante o envio, anel no botão. Widget
  tests: carregando, cada estado, erro, envio travado, falha, fonte 2,0, leitor de tela, área
  de toque 48
- [x] T077 [US3] `Appointment` em `cliente/appointments/domain/entities/appointment.dart` com
  `review` (`MyReviewSummary?`), `canReview` e `reviewDeadline` vindos do servidor (sai o
  getter calculado no app, regra 17); DTO e mapeador; sai `AppointmentsRepository.review` (e
  das implementações Supabase e demo); CLI-40 em
  `cliente/appointments/ui/views/appointments_view.dart` e no detalhe: "Avaliar" por
  `canReview`, "Você avaliou" com a nota, "Substituída pela sua avaliação de …", "A sua
  avaliação foi tirada do ar: …", "Não compareceu" sem avaliação. Testes do mapeador, do
  ViewModel e widget tests de cada cartão

### US4 · fotos na avaliação

- [ ] T078 [US4] **Espera T064 e T007.** `cliente/reviews/data/services/review_photo_service.dart`:
  galeria e câmera pelo `image_picker` (2048 px, qualidade 82, ou a saída de T007), versão de
  800 px com o `image` num isolate, recusa antes de reduzir acima de 15 MB ou fora de JPEG, PNG
  e WebP (`reviewPhotoTooLarge`, `reviewPhotoFormat`), permissão negada vira um resultado que a
  tela explica; envio das duas versões como `<uuid v4>.jpg` e `<uuid v4>.sm.jpg` ao bucket
  `review-media` pelo cliente do Supabase; `ReviewsRepository.uploadPhoto`. Testes com falsos:
  formato, tamanho, permissão negada, falha de rede, nomes sem id de conta ou de salão
- [ ] T079 [US4] **Espera T076 e T078** (mesmo arquivo da tela). Na CLI-44 e no
  `ReviewViewModel`: "Adicionar foto" (galeria ou câmera), até 3, progresso por foto, "Tentar
  de novo" e "Tirar"; a declaração "Tenho autorização de quem aparece nestas fotos" só com
  foto, desmarcada; tirar todas esconde e desmarca; o motivo do botão desligado; permissão
  negada explica onde liberar e a avaliação segue sem foto. `bloc_test` e widget tests desses
  casos
- [ ] T080 [P] [US4] Visualizador de foto em tela cheia em `cliente/reviews/ui/widgets/` com a
  descrição "Foto {index} de {count} da avaliação de {name}" e área de toque 48 para fechar;
  widget test com leitor de tela

### US5 · ver as avaliações de um lugar

- [x] T081 [US5] `cliente/establishment/ui/view_models/reviews_view_model.dart` e o estado
  passam a usar `ReviewsRepository.placeReviews` com cursor: regra das 3 (sem `summary` abaixo
  de 3), filtros vindos do servidor, mais páginas, filtro sem resultado, erro com "Tentar de
  novo"; sai `PlaceRepository.getReviews` (das implementações Supabase, catálogo e demo) e
  `cliente/establishment/domain/entities/review.dart` vai para `reviews/domain`. `bloc_test`
  em todos os estados
- [x] T082 [US5] **Espera T003.** `cliente/establishment/ui/widgets/reviews_tab.dart` (CLI-24)
  pela prancha ajustada: média com uma casa, número, barras e "As clientes destacam" só com 3
  ou mais; filtros "Todas", "Com fotos" e nichos; "Ver todas" no filtro vazio; esqueleto de
  linhas ao carregar mais; "Juliana M." com as iniciais, data no fuso do salão, serviços,
  destaques, texto, fotos pequenas (abrem T080); resposta do salão com a borda na cor do salão
  pelo token do DS-02 (escurecida sem contraste); nenhuma estrela por profissional nem selo.
  Widget tests: vazio da CLI-24, 1 ou 2 avaliações, 3 ou mais, filtro vazio, mais páginas,
  erro, convidada, fonte 2,0, leitor de tela
- [x] T083 [P] [US5] Nota nos cartões: os mapeadores de `place_summary` em
  `cliente/discover/data/` e `cliente/establishment/data/` leem `rating` e `review_count`; os
  cartões do Início, Descobrir, mapa e Favoritos mostram "4,9 (128)" só quando há nota
  (FR-026). Testes dos mapeadores e widget test do cartão com e sem nota
- [x] T084 [US5] CLI-13: `SearchFilters.minRating` (`null`, `4.0`, `4.5`) em
  `cliente/discover/domain/entities/search_filters.dart`; `FiltersViewModel` e
  `SupabaseSearchRepository` mandam `p_min_rating` e a ordem `best_rated` de verdade; **a parte
  de tela espera T004**: a linha "Nota" com "4 ou mais" e "4,5 ou mais", um de cada vez, em
  `cliente/discover/ui/views/filters_view.dart` (resposta P1). Testes do repositório, do
  ViewModel e widget test (escolher, trocar, limpar, fonte 2,0)

### Avisos e preferências

- [x] T085 [US6] CLI-51 (`cliente/notifications/`): os tipos `review_invitation` (ícone, toque
  para `ReviewRoute(id)`) e `review_replied` (toque para `PlaceRoute(slug, tab: reviews)`), com
  os dados do aviso de [avisos.md](contracts/avisos.md#para-onde-o-toque-leva); aviso de tipo
  desconhecido segue ignorado. Testes do mapeador e do ViewModel; teste de rota: convite aberto
  por convidada mostra o convite para entrar e volta (regra 16)
- [x] T086 [US3] CLI-62: `NotificationPreferences.reviewInvitation` em
  `cliente/notifications/domain/entities/notification_preferences.dart` (DTO e mapeador),
  `setPreference('review_invitation', …)`, a chave "Como foi o atendimento" em
  `notification_preferences_view.dart` com o comportamento das outras chaves da 006 (salva
  sozinha, trava, volta se falhar). `bloc_test` e widget test da chave
- [ ] T087 [US3] **Espera 006-T047 e 006-T048** (segunda rodada do app da 006 integrada). Em
  `cliente/push/`: o tipo `review_invitation` no mapeador da mensagem, o texto
  `pushReviewInvitation` ("Como foi o seu atendimento no {place}?") e o toque para
  `ReviewRoute` em `apps/cliente/lib/app/router/push_taps.dart`, com `expires_at` no fim do
  prazo. Testes do mapeador, do texto e da rota

### US8 · pedido de avaliação na loja

- [ ] T088 [US8] `cliente/reviews/data/services/store_review_service.dart` (embrulha o
  `in_app_review`), `play_store_review_repository.dart` (`claim_store_review_prompt` e, com
  `true`, o quadro do sistema) e `disabled_store_review_repository.dart` (web, iPhone,
  `STORE_REVIEW_ENABLED` falso: nunca chama nada); caso de uso
  `cliente/reviews/domain/use_cases/maybe_ask_store_review.dart` chamado quando a CLI-44 volta
  para Anteriores depois de um envio com `store_prompt_eligible`; falha engolida e registrada
  sem dado pessoal; evento `store_review_requested`. Testes com o relógio de teste (SC-007):
  nota 3 não chama; 4 e 5 chamam o `claim`; `false` não abre o quadro; web e iPhone nunca;
  nenhuma chamada ao agendar, ao abrir o app ou ao favoritar

### Exclusão da conta (regra 12)

- [x] T089 [US3] CLI-64 (`cliente/profile/ui/views/delete_account_view.dart` e o DTO do resumo
  em `cliente/profile/data/`): "As suas N avaliações continuam no ar, sem o seu nome. As fotos
  delas são apagadas." quando `live_reviews > 0` (a frase das fotos só com `review_photos >
  0`). Widget tests com zero, com avaliações sem foto e com fotos

### Demonstração, contrato e ponta a ponta

- [x] T090 [P] Modo demonstração (`apps/cliente/lib/app/demo/`): os salões fictícios seguem
  com as avaliações deles pelo `DemoReviewsRepository`, os favoritos pelo
  `DemoFavoritesRepository`, e nenhuma tela de demonstração chama o Supabase. Teste em
  `apps/cliente/test/demo/`
- [x] T091 **Espera T054.** Somar ao `apps/cliente/test/contract/rpc_fixtures_test.dart` as
  respostas novas da cliente (favoritos, contexto, envio e recusas, apagar, leitura pública
  com 0, 2 e muitas avaliações, `appointment_json` em cada `review.status`, o resumo da
  exclusão, `claim_store_review_prompt`), lidas pelos DTOs e mapeadores de verdade.
  **Feita (F96, `9ff8068b`, na `main` em 08/12/2026):** somou `can_review`,
  `review_deadline_passed` e `review_*` nos 4 status, `past.reviews` e o resumo da exclusão;
  nenhuma resposta de exemplo faltou
- [x] T092 **Espera a frente A no banco local da frente** (a branch da A trazida pelo
  orquestrador). Em `tools/e2e/bridge.dart`, só para a pilha local: concluir um atendimento
  de teste, mudar a data dele (40 dias atrás) e marcar "faltou"
  **Feito em 03/12/2026** (F54, `tools/e2e/bridge.dart` com `POST /visit`; usado pelos E40 a E44 na rodada `47005906149`, que passaram).
- [x] T093 **Espera T092.** Cenários Patrol em `apps/cliente/integration_test/reviews/`:
  `e40_favorites_two_devices_test.dart`, `e41_guest_favorite_test.dart`,
  `e42_review_with_photo_test.dart` e `e43_review_bad_links_test.dart`
  ([quickstart.md](quickstart.md#5-ponta-a-ponta)); o lado da cliente de E44
  (`apps/cliente/integration_test/reviews/e44_reply_cross_test.dart`, no padrão do
  `e24_e25_cross_test.dart`); somar a `tools/e2e/run.sh` (inclusive o Negócios de E44, de
  T100) e ao `apps/cliente/integration_test/README.md`
  **Feito em 03/12/2026** (F54): E40 a E43 e o lado Android do E44 passaram na rodada `47005906149` do `e2e.yml` (ramo `wip/orchestrator-main`, `cross=paired`). O E42 vai sem foto (as fotos esperam a prova no celular).
- [ ] T094 Validar (`melos run gen`, `melos analyze`, `melos run format:check`,
  `melos run test:coverage`; `flutter build apk --flavor stg` e `flutter build web`) e fazer os
  commits por peça (`feat(cliente): ...`; Refs dos US e FR de cada uma)

**Checkpoint (frente C pronta)**: favoritos, avaliações, fotos, aba de avaliações, filtros,
avisos, quadro da loja e CLI-64 com testes verdes e cobertura de 80%; E40 a E43 e o lado da
cliente de E44 escritos (rodam na fase 7).

---

## Phase 4: Frente D · Horélia Negócios (fase 5 do plano)

**Purpose**: a lista de avaliações do salão, a resposta e o pedido de análise (NGW-05).
Começa já pelo domínio, pelos dados e pelos ViewModels; a tela espera a prancha.

**Mexe só em**: `apps/negocios/` (o bloco da frente no ARB, nas rotas, no menu e no DI raiz).

- [x] T095 [P] [US6] Criar a feature `negocios/reviews/` ([app.md](contracts/app.md#feature-reviews-nova-1))
  com o domínio em Dart puro: `SalonReview`, `SalonReviewsPage` (com `role`, `canReply`,
  `summary`), `ReviewReport`, `SalonReviewsRepository` (`list`, `saveReply`, `deleteReply`,
  `requestAnalysis`); testes das entidades
- [x] T096 [US6] DTOs, mapeadores, `negocios/reviews/data/services/salon_reviews_service.dart`
  e `supabase_salon_reviews_repository.dart`, com `Result` e as recusas (`forbidden`,
  `not_found`, `review_not_published`, `invalid_request`); `negocios/reviews/reviews_di.dart` e
  o bloco no DI raiz (`apps/negocios/lib/app/di/injector.dart`). Testes dos mapeadores com as
  respostas de exemplo (`list_salon_reviews*.json` e as outras; cópias locais até T054) e do
  repositório
- [x] T097 [US6] `salon_reviews_view_model.dart` (lista, filtros "Todas" e "Sem resposta",
  páginas, profissional sem resposta), `reply_view_model.dart` (publicar, editar, apagar; regra
  13: trava, um envio por toque duplo, falha mantém o texto) e `[US7]` `report_view_model.dart`
  (seis motivos, "Outro" com nota obrigatória, pedido aberto devolvido). `bloc_test` em todos
  os estados
- [x] T098 [P] [US6] Bloco de textos da frente em `apps/negocios/lib/l10n/app_pt.arb` (títulos,
  "Sem resposta", "Responder", "Editar", "Apagar resposta", "Publicar resposta", contador,
  "Pedir análise", os seis motivos, decisões, vazio "Ainda sem avaliações. Elas aparecem aqui
  depois dos atendimentos concluídos.", "As clientes veem a nota a partir de 3 avaliações");
  `melos run gen`
- [x] T099 [US6] **Espera T001.** `negocios/reviews/ui/views/salon_reviews_view.dart` (NGW-05),
  a folha de resposta e o diálogo "Pedir análise" em `negocios/reviews/ui/widgets/`, pela
  prancha; a rota `/reviews` em `apps/negocios/lib/app/router/app_router.dart` e o item no menu
  (`apps/negocios/lib/app/widgets/negocios_top_bar.dart`); a cor do salão só na borda da
  resposta. Widget tests: carregando, vazio, erro, sucesso, com dona e com profissional, folha
  e diálogo travados durante a ação, rota aberta direto (saída), fonte 2,0, leitor de tela
- [x] T100 [US6] **Espera T092.** O lado do Negócios de E44 em
  `apps/negocios/integration_test/e44_review_reply_test.dart` (a dona entra, abre
  "Avaliações", responde); somar ao `apps/negocios/test/contract/` as respostas novas do salão
  (**Espera T054**); validar (`melos analyze`, `format:check`, `test:coverage`,
  `flutter build web`) e fazer os commits por peça (`feat(negocios): ...`; Refs: US-075,
  US-076, FR-029 a FR-033)
  **Feito em 03/12/2026** (F54): o par E44 (resposta do salão, da web para o app) passou na rodada `47005906149`.

**Checkpoint (frente D pronta)**: NGW-05 com testes verdes e cobertura de 80%; o lado do
Negócios de E44 escrito.

---

## Phase 5: Frente E · ferramenta de catálogo (fase 6 do plano, parte do admin)

**Purpose**: os comandos do admin para decidir os pedidos de análise, pelo mesmo caminho das
fotos do salão (FR-034). Começa já, contra o contrato e um `gateway` falso.

**Mexe só em**: `tools/catalog_import/`.

- [x] T101 [US7] Em `tools/catalog_import/lib/src/cli/commands.dart`,
  `tools/catalog_import/lib/src/remote/gateway.dart` e um arquivo novo
  `tools/catalog_import/lib/src/reviews/` (ou ao lado do `takedown` que já existe): os comandos
  `reviews --env <env> [--status open|upheld|dismissed]`, `takedown --review <id> --reason`,
  `takedown --review-photo <id> --reason` (chama `admin_take_down_review_photo` e move as duas
  versões do `review-media` para o `review-held` com a sessão do admin), `restore (--review |
  --review-photo)` (move de volta) e `dismiss --report <id> --reason`, de
  [rpc-salao-e-admin.md](contracts/rpc-salao-e-admin.md#admin-linha-de-comando-no-beta); entra
  com código por e-mail e a chave publicável, nunca com chave secreta; nenhum texto de
  avaliação no log. Testes com o `gateway` falso: cada comando, motivo curto recusado, foto já
  movida, não admin. `tools/catalog_import/README.md` com os comandos e quem analisa e em quanto
  tempo (T005)
- [x] T102 Validar (`fvm dart analyze`, `fvm dart test` na pasta da ferramenta) e fazer o
  commit (`feat(catalog): decide review reports from the command line`; Refs: US-076, FR-034)

**Checkpoint (frente E pronta)**: os cinco comandos com testes verdes e o README em dia; o
teste contra o banco local fica para a fase 7.

---

## Phase 6: Frente F · documentos e CI (fase 6 do plano, parte de documentos)

**Purpose**: o ADR-0035, a arquitetura, os README, as chaves, a checagem de permissões e o
`STORE_REVIEW_ENABLED` no build `stg`. Começa já; o ADR é a primeira tarefa, porque a frente C
espera por ele para somar os pacotes.

**Mexe só em**: `docs/architecture/adr/`, `docs/architecture/ARCHITECTURE.md`,
`docs/engineering/chaves-e-segredos.md`, `supabase/README.md`, `tools/quality/` e
`.github/workflows/main.yml`. `CLAUDE.md`, `docs/engineering/WORKFLOW.md`,
`docs/product/decisions.md`, `docs/ROADMAP.md`, `docs/engineering/ORQUESTRADOR.md`, as specs
002, 004, 005 e 006 e os `tasks.md` são do orquestrador: a frente manda o texto pronto no
relatório (T109).

- [x] T103 [P] Escrever `docs/architecture/adr/0035-fotos-das-avaliacoes-e-quadro-da-loja.md` a
  partir do rascunho do [research.md](research.md#dependências-novas-e-o-rascunho-do-adr-0035),
  com status "aceito" (plano aprovado em 01/12/2026), a regra das versões (exata, publicada há
  pelo menos 14 dias, decisão de 01/12/2026), o `CAMERA` na lista de permissões e o resultado
  da prova (T007; se ainda não saiu, o ADR entra com o R11 e a saída descrita, e ganha a nota
  depois) (`docs(adr): add adr-0035 for review photos and the store review`)
- [x] T104 [P] Atualizar `docs/architecture/ARCHITECTURE.md` (modelo de dados e seções de
  fluxos): `favorites` só de lugares e **sem** `target_type` (resposta 7), as tabelas de
  avaliação sem GRANT, a nota em `establishment_ratings`, os buckets `review-media` e
  `review-held`, os dois tipos de aviso
- [x] T105 [P] Atualizar `supabase/README.md`: conferir a fila de fotos
  (`private.review_media_purges`) e os pedidos de análise abertos pelo SQL Editor, sem ler
  texto de avaliação; as consultas do [quickstart.md](quickstart.md#7-na-nuvem)
- [x] T106 [P] Atualizar `docs/engineering/chaves-e-segredos.md`: `STORE_REVIEW_ENABLED` no
  `config/<flavor>.json` (não é segredo; ligado só no `stg` até o app estar publicado);
  nenhuma chave nova
- [x] T107 [P] Em `tools/quality/check_android_permissions.sh` (da 006), somar `CAMERA` à lista
  permitida e um manifesto de exemplo com `CAMERA` em `tools/quality/fixtures/`; o teste dos
  exemplos continua passando e falhando onde deve
- [ ] T108 Em `.github/workflows/main.yml`, no passo "Write config/stg.json": somar
  `STORE_REVIEW_ENABLED: true` ao `stg`; ações fixadas pelo hash (ADR-0022)
  (`ci(ci): turn on the store review in the stg build`)
- [ ] T109 Texto pronto para o orquestrador aplicar nos arquivos dele (no relatório da frente):
  `CLAUDE.md` (seção 2, estado; seção 5, os comandos novos da ferramenta de catálogo e os
  cenários E40 a E44; seção 3, `image_picker` e `in_app_review` pelo ADR-0035);
  `docs/product/decisions.md` 6.5 (P1 a P3 do plano, na opção A); `docs/ROADMAP.md` (EP-08);
  as notas na spec 002 (contratos `FavoritesRepository.toggle`, `PlaceRepository.getReviews`,
  `AppointmentsRepository.review`, `Review`, `PlaceReviews`, `ReviewPraise`), na spec 004
  (FR-044, Q10c e Q10d: termo de nota e "Melhor avaliados"), na spec 005 (dois tipos novos no
  contrato de avisos) e na spec 006 (a chave `review_invitation` e o `CAMERA` na lista); e o
  pedido de ajuste das pranchas CLI-62, CLI-51, CLI-40 e CLI-64 (os pequenos, que não travam)

**Checkpoint (frente F pronta)**: ADR-0035 aceito; arquitetura, README e chaves em dia;
`CAMERA` na checagem; `STORE_REVIEW_ENABLED` no `stg`; texto dos arquivos do orquestrador
entregue.

---

## Phase 7: Integração, segurança, nuvem e celular (fases 6 e 7 do plano)

**Purpose**: levar as frentes para a `main` numa ordem segura, revisar a segurança antes do
banco ir para a nuvem e provar no celular com o dono. Tarefas do orquestrador e do dono.

- [x] T110 Orquestrador: integrar primeiro T103 (o ADR, para os pacotes da frente C) e o resto
  da frente F que não fala de código ainda fora da `main` (T104 a T107). As frentes B, C, D e
  E **não** entram na `main` antes do banco da 007 estar na nuvem: o app e o Negócios chamariam
  funções que ainda não existem (os favoritos de hoje quebrariam), e a `account-cleanup`
  chamaria `claim_review_media_purges` a cada 10 minutos. Até lá, elas testam contra a branch da
  frente A trazida pelo orquestrador
- [x] T111 **Revisão de segurança independente** (uma frente nova, só de leitura, sem ver as
  conclusões das frentes): `/security-review` e `anthropic-skills:supabase-security` sobre M1 a
  M8, as políticas do Storage, as duas functions, o envio de fotos do app e a ferramenta:
  tabelas sem política e sem GRANT; nenhuma leitura pública com o id da autora (FR-039);
  `search_path` e `revoke` em cada função; quem do salão lê e responde; o freio do bucket; a
  `service_role` só na fila; a recusa `account_deleted`; o que vai para PostHog e Sentry. Cada
  achado volta para a frente dona do arquivo e é corrigido antes de T112
- [x] T112 **Espera o dono, e o banco da 006 na nuvem** (006-T073 e 006-T074). O orquestrador
  manda ao dono o resumo da frente A e da revisão T111 e espera o "pode enviar o banco da
  007": o push da frente A na `main` aplica as migrations na nuvem, e migration aplicada não
  se edita
- [ ] T113 Depois do push na `main`: CI verde com as migrations aplicadas; o dono confere no SQL
  Editor ([quickstart.md](quickstart.md#7-na-nuvem): nenhuma avaliação nos salões reais, os
  canais como estavam, os dois buckets)
- [ ] T114 **Espera T005** (regras de conteúdo e quem analisa). Integrar, uma frente por vez
  e com a verificação completa local antes de cada push (WORKFLOW 2.7): B (functions
  publicadas), C, D (Negócios publicado na web), E, e o resto de F (T108); a partir daqui as
  clientes podem favoritar e avaliar de verdade
- [x] T115 Orquestrador: rodar o `e2e.yml` (E40 a E44 e a regressão) contra a pilha local do
  runner
  **Feito em 03/12/2026**, rodada `47005906149`: 18 cenários do Android passaram (os 14 de antes mais E40 a E43), os pares E24+E25 e E44 passaram. Falhou só o E5, que estava pulado até hoje e é da spec 003 (T069 de lá, segue aberta).
- [ ] T116 **Espera o dono.** Build `stg` no **teste interno do Google Play**, com
  `STORE_REVIEW_ENABLED` ligado: enviar uma avaliação com nota 5 e ver o quadro da loja (ou
  nada, se o Android decidir não mostrar); outra com nota 5 no mesmo dia não pede de novo
  (roteiro, passo 4)
- [ ] T117 **Espera o dono.** Roteiro de 6 passos no celular ([quickstart.md](quickstart.md#6-no-celular-android)):
  favoritar e conferir na prévia web; o "Como foi?" depois de um atendimento concluído por um
  salão de teste (lista e e-mail; a notificação do celular só se o push da 006 estiver ligado,
  006-T076); fotos da câmera e da galeria, com a câmera negada uma vez; a chave "Como foi o
  atendimento"; a exclusão de uma conta de teste com avaliação com foto e o arquivo fora do
  Storage em até 24 horas (SC-008). Anotar o tempo até a avaliação aparecer no perfil (SC-006);
  o que falhar volta como tarefa nova
- [ ] T118 **Espera o dono.** QA com três pessoas: avaliar só com nota e destaques, a partir
  do toque em "Avaliar", em até 30 segundos (SC-005)
- [ ] T119 Orquestrador: aplicar o texto de T109 nos arquivos dele, marcar as tarefas feitas
  neste arquivo e atualizar o `docs/engineering/ORQUESTRADOR.md`
- [ ] T120 Quatro semanas depois de as avaliações abrirem no beta: medir o SC-003 (avaliações
  sobre atendimentos concluídos, pela contagem no banco e o evento `review_submitted`) e o
  SC-004 (texto, foto e destaques pelo `review_submitted`); revisar as metas de 30%, 25% e 60%
  com o dono

**Checkpoint**: favoritos e avaliações na nuvem, provados no celular com o dono, com o quadro
da loja no teste interno do Play.

---

## Frentes de implementação

As seis frentes correm ao mesmo tempo, cada uma na sua branch e worktree, sem arquivo em comum
(WORKFLOW 2.7). O orquestrador integra na ordem de T110 a T114.

| Frente | Tarefas | Mexe em | Precisa antes de começar | Pronta quando |
|---|---|---|---|---|
| **A · banco** | T009 a T056 | `supabase/migrations/`, `supabase/tests/database/`, `supabase/tests/fixtures/`, `supabase/tests/concurrency/`, `supabase/seed.sql` | T008 (a base com o banco da 006); nada de design nem do dono | M1 a M8 com pgTAP verdes no local, respostas de exemplo geradas, concorrência verde; fica na branch até T111 e T112 |
| **B · funções** | T057 a T061 | `supabase/functions/` | nada (as functions da 006 já estão na `main`); T054 e 006-T024 só para o contrato (T060) | `deno fmt`, `lint`, `check` e `test` verdes com o molde e o passo das fotos |
| **C · app da cliente** | T062 a T094 | `apps/cliente/`, `packages/horelia_core/`, `tools/e2e/`, `pubspec.lock` | nada para o domínio, os textos, os ViewModels e os testes com falsos; T103 e T007 para os pacotes e as fotos (T064, T078); T002, T003 e T004 para as telas (T076, T079, T082, parte de T084); 006-T047 e 006-T048 para o push (T087); T054 para o contrato (T091); a frente A no banco local para o E2E (T092, T093) | análise, formato e testes com 80% verdes; build `stg` e web; E40 a E43 e o lado da cliente de E44 escritos |
| **D · Negócios** | T095 a T100 | `apps/negocios/` | nada para o domínio, os dados e os ViewModels; T001 para a tela (T099); T054 para o contrato; T092 para o E44 | NGW-05 com testes verdes e 80%; build web; o lado do Negócios de E44 escrito |
| **E · ferramenta de catálogo** | T101 e T102 | `tools/catalog_import/` | nada para começar (contrato e `gateway` falso); T005 para a linha "quem analisa" do README | os cinco comandos com testes; README em dia |
| **F · documentos e CI** | T103 a T109 | `docs/architecture/`, `docs/engineering/chaves-e-segredos.md`, `supabase/README.md`, `tools/quality/`, `.github/workflows/main.yml` | nada; T007 para a nota da prova no ADR (pode entrar depois) | ADR-0035 aceito; documentos em dia; `CAMERA` na checagem; `STORE_REVIEW_ENABLED` no `stg`; texto de T109 entregue |

**Podem começar agora**: B, C (domínio, textos, ViewModels, favoritos, avaliações com falsos),
D (domínio, dados, ViewModels), E e F. **A frente A** começa assim que o orquestrador montar a
base com o banco da 006 (T008), sem esperar o "pode enviar" dele. **Esperam**: as telas da
CLI-44, CLI-24, CLI-13 e NGW-05 (pranchas T001 a T004); os pacotes e as fotos (ADR T103 e a
prova T006/T007); o push do convite no celular (segunda rodada do app da 006).

A fase 0 (T001 a T008) e a fase 7 (T110 a T120) são do orquestrador e do dono.

## O que precisa do dono, e quando

1. **Já, sem travar o início** (T001 a T004): as pranchas NGW-05, CLI-44 e CLI-24 ajustadas e a
   linha "Nota" da CLI-13. Cada uma trava só a tela dela; o resto das frentes anda.
2. **Para a prova das fotos** (T006): um Android no cabo, se a sessão não tiver emulador; leva
   minutos e trava só o envio de fotos.
3. **Antes de as clientes usarem** (T005, trava T114): o texto das regras de conteúdo (para os
   termos de uso, a validar com o advogado) e quem analisa os pedidos, em quanto tempo.
4. **Para o banco ir para a nuvem** (T112): primeiro o "pode enviar" do banco da 006
   (pedido em 01/12/2026); depois o "pode enviar o banco da 007", lendo o resumo da frente A e
   da revisão de segurança independente (T111).
5. **No celular** (T116, T117): o app no teste interno do Google Play para o quadro da loja, e
   o roteiro de 6 passos com um celular com câmera.
6. **QA com três pessoas** (T118) e, **depois de quatro semanas de beta** (T120), rever as
   metas de avaliações.

## Onde cada história fica pronta

| História | Banco | Funções | App da cliente | Negócios e ferramenta | Fase 7 | Teste independente |
|---|---|---|---|---|---|---|
| US1 (US-070) favoritar | T012 a T016 | | T066 a T069, T083 | | T117 | `150`; E40; roteiro, passo 1 |
| US2 (US-071) convidada | T012 | | T068, T070, T075, T085 | | T115 | E41; teste de rota de T070 |
| US3 (US-072) avaliar | T017, T020 a T022, T026 a T029, T043 | T057 | T071 a T077, T086, T087, T089 | | T115, T117 | `151`, `152`, `158`; E42, E43; roteiro, passo 2 |
| US4 (US-073) fotos | T018, T019, T023 | T059 | T078 a T080 | T101 (foto tirada do ar) | T117 | `153`; E42; roteiro, passo 3 |
| US5 (US-074) ver avaliações | T030 a T034 | | T081 a T084 | | T115 | `154`, `155`; E42 |
| US6 (US-075) resposta | T035, T036, T038, T043 | T058 | T085 | T095 a T100 | T115 | `156`; E44 |
| US7 (US-076) pedir análise | T035 a T037, T039 | | | T097, T099, T101 | T115 | `157`; comandos da ferramenta contra o banco local |
| US8 (US-077) loja | T047, T050 | | T088 | | T116 | `159`; teste de `MaybeAskStoreReview`; roteiro, passo 4 |

---

## Dependencies & Execution Order

### Entre fases e frentes

- **Fase 0**: T001 a T005 esperam o dono e só travam as tarefas citadas em cada uma; T006 →
  T007; T008 antes da frente A.
- **Frente A** começa depois de T008. M1 → M2 → M3 → M4 → M5 → M6 → M7 → M8, nessa ordem (M3
  usa os tipos da M1; M4 lê `reviews`; M5 lê favoritos e avaliações; M6 lê `public_rating`; M7
  recria `save_review_reply` da M6 e as funções da 006; M8 lê fotos, favoritos e a fila da
  M3); T053 a T055 depois de M8; T056 no fim.
- **Frente B** começa já. T057, T058 e T059 em paralelo (arquivos diferentes; T058 só toca o
  `handler_test.ts` da `dispatch-notifications`); T060 espera T054 e 006-T024.
- **Frente C** começa já por T062, T063, T065, T066 a T075, T077, T080, T081, T083, T085,
  T086, T088, T089 e T090, com o modo demonstração e falsos. T064 espera T103 e T007; T078
  espera T064; T076 espera T002; T079 espera T076 e T078; T082 espera T003; a tela de T084
  espera T004; T087 espera 006-T047 e 006-T048; T091 espera T054; T092 espera a frente A no
  banco local; T093 espera T092; T094 no fim.
- **Frente D** começa já por T095 a T098; T099 espera T001; T100 espera T054 e T092.
- **Frente E** começa já; o README espera T005 para a linha de quem analisa.
- **Frente F** começa já; T103 primeiro. T108 só entra na `main` com T114.
- **Fase 7**: T110 (ADR e documentos) a qualquer momento; T111 depois das frentes A a E
  prontas; T112 depois de T111 e do banco da 006 na nuvem; T113 depois de T112; T114 depois de
  T113 e de T005; T115 depois de T114; T116 a T118 depois de T114; T119 no fim; T120 quatro
  semanas depois.

### Dentro de cada migration

- A migration e o pgTAP dela entram no mesmo commit; os testes [P] podem ser escritos ao
  mesmo tempo que o SQL, mas o commit espera todos.
- As tarefas de uma mesma migration (por exemplo T017 a T021) mexem no mesmo arquivo: não são
  paralelas entre si.

## Parallel Opportunities

- No começo, cinco frentes ao mesmo tempo: B (T057 a T059), C (T062, T063, T065, T066, T071),
  D (T095, T098), E (T101) e F (T103 a T107); A logo depois de T008.
- Na frente A, os testes [P] de cada migration ao lado do SQL; T053 e T055 juntos.
- Na frente C, favoritos (T066 a T069) e avaliações (T071 a T075) ao mesmo tempo; T080, T083 e
  T090 a qualquer momento.
- Na frente D, T095 e T098 juntos.
- Na frente F, T103 a T107 juntos.

## Parallel Example: começo da spec

```bash
# Frente A (branch feat/007-banco, a partir de base/007-impl):
Task: "T009 M1 tipos", "T010 000_foundation"

# Frente B (branch feat/007-funcoes):
Task: "T057 molde review_invitation", "T058 handler_test", "T059 account-cleanup fotos"

# Frente C (branch feat/007-app-cliente):
Task: "T062 ConflictCodes", "T063 ARB", "T066 domínio favoritos", "T071 domínio reviews"

# Frente D (branch feat/007-negocios):
Task: "T095 domínio reviews", "T098 ARB"

# Frente E (branch feat/007-catalogo):
Task: "T101 comandos de avaliação"

# Frente F (branch docs/007-docs-ci):
Task: "T103 ADR-0035", "T104 ARCHITECTURE", "T106 chaves-e-segredos", "T107 permissões"
```

---

## Implementation Strategy

### Primeira entrega: favoritos na conta

1. T008 e a frente A até M2 (T009 a T016); a frente C até T070.
2. Em local, o coração guardado na conta e igual em dois aparelhos (E40, E41). **Parar e
   validar** com o orquestrador (o plano chama de primeira entrega usável).

### Depois

3. M3 a M8 e o resto da frente C (avaliar, fotos, aba, filtros, avisos, loja), a frente D, a E
   e a F.
4. T110 a T114: o banco na nuvem depois dos dois "pode enviar" (006 e 007), depois as
   frentes.
5. T115 a T118: E2E, teste interno do Play, roteiro no celular e QA com pessoas.
6. T119 e T120: documentos do orquestrador e a medição no beta.

---

## Casos da WORKFLOW 4.5 por ação

"tarefa" = onde o teste está; "n/a" = não se aplica (motivo nas notas).

| Ação (tela) | Voltar durante | Toque duplo | Controles | Falha | Trocar escolha | Por link | Parâmetro ruim | Convidada | Disputa | Fuso |
|---|---|---|---|---|---|---|---|---|---|---|
| coração (Início, Descobrir, perfil, CLI-50) | n/a¹ | T067, T069, T014 | n/a¹ | T067, T069 | n/a² | T068 | T014 (lugar fora do ar) | T070, E41 | T067 (último vence) | n/a³ |
| "Desfazer" (CLI-50) | n/a¹ | T068 | n/a¹ | T068 | n/a² | n/a⁴ | n/a⁴ | n/a⁵ | n/a⁶ | n/a³ |
| "Enviar avaliação" (CLI-44) | T075, T076 | T074, T075, T022 | T075, T076 | T075, T079 | T079 (tirar todas as fotos desmarca a declaração; a nota não limpa nada) | T075, T076, E43 | T022, T075, E43 | T075, T085 | T022, T028, T055 | T022 (prazo no fuso do salão e horário de verão) |
| subir foto (CLI-44) | T079 | T074 | T079 | T074, T078, T079 | n/a² | n/a⁴ | T078 (formato, tamanho), T023 | n/a⁵ | n/a⁶ | n/a³ |
| "Apagar avaliação" (CLI-44) | T075 | T075 | T075 | T075 | n/a² | T075 | T028 (`not_found`) | n/a⁵ | n/a⁶ | n/a³ |
| filtros da aba (CLI-24) e "Nota" (CLI-13) | n/a¹ | n/a¹ | n/a¹ | T081, T084 | T081, T084 (trocar o filtro recarrega a lista) | T082 | T032 | T082 (aba pública) | n/a⁶ | T082 (data no fuso do salão) |
| chave "Como foi o atendimento" (CLI-62) | T086 | T086 | T086 | T086 | n/a² | T086 | n/a⁷ | T086 | n/a⁶ | n/a³ |
| tocar no aviso (CLI-51, push) | n/a¹ | T085, T087 | n/a¹ | T085 | n/a² | T085, T087 | T085 (avaliação já feita ou fora do prazo abre o estado certo da CLI-44) | T085 | n/a⁶ | T087 (`expires_at`) |
| "Publicar resposta" (NGW-05) | T097, T099 | T097, T038 | T097, T099 | T097 | n/a² | T099 | T038 (`not_found`, `review_not_published`) | n/a⁸ | n/a⁶ | T099 |
| "Pedir análise" (NGW-05) | T097, T099 | T097, T039 | T097, T099 | T097 | n/a² | T099 | T039 | n/a⁸ | n/a⁶ | n/a³ |

Notas: ¹ ação instantânea, sem espera na tela (o coração é otimista); ² a ação não depende de
uma escolha anterior; ³ nada nela depende de dia ou hora; ⁴ não é uma tela própria; ⁵ só
existe com conta (a convidada não chega a ela); ⁶ não há disputa por um recurso único além das
já listadas; ⁷ a chave é fixa, sem parâmetro; ⁸ só equipe do salão.

## Cobertura dos requisitos

Cada FR e cada SC da spec tem pelo menos uma tarefa.

| Requisito | Tarefas |
|---|---|
| FR-001 | T012, T014, T066, T067 |
| FR-002 | T067, T069, T093 |
| FR-003 | T012, T067, T069 |
| FR-004 | T012, T068 |
| FR-005 | T068 |
| FR-006 | T012, T013, T014 |
| FR-007 | T070, T093 |
| FR-008 | T012, T014, T070 |
| FR-009 | T013, T014 |
| FR-010 | T020, T021, T022, T075 |
| FR-011 | T017, T021, T022, T028, T077 |
| FR-012 | T020, T021, T075, T076, T077 |
| FR-013 | T026, T028, T055 |
| FR-014 | T020, T022, T030, T032 |
| FR-015 | T017, T021, T022, T071, T075 |
| FR-016 | T075, T076 |
| FR-017 | T017, T021, T023, T079 |
| FR-018 | T019, T021, T023, T078 |
| FR-019 | T074, T078, T079 |
| FR-020 | T027, T028, T077 |
| FR-021 | T021, T028, T075 |
| FR-022 | T030, T032, T081, T082 |
| FR-023 | T020, T030, T032, T082 |
| FR-024 | T082, T099 |
| FR-025 | T030, T032, T081, T082 |
| FR-026 | T030, T031, T032, T083 |
| FR-026a | T017, T030, T032, T082 |
| FR-027 | T031, T033, T084 |
| FR-028 | T017, T032, T081 |
| FR-029 | T036, T038, T096, T097, T099 |
| FR-030 | T035, T036, T038, T097, T099 |
| FR-031 | T097, T099 |
| FR-032 | T042, T043, T044, T058, T085 |
| FR-033 | T036, T039, T097, T099 |
| FR-034 | T037, T039, T101 |
| FR-035 | T035, T037, T039 |
| FR-036 | T042, T043, T044, T045, T057, T058, T085, T086, T087 |
| FR-037 | T047, T050, T088, T116 |
| FR-038 | T088, T103 |
| FR-039 | T019, T024, T030, T032, T054, T111 |
| FR-040 | T012, T014, T015 |
| FR-041 | T015, T024, T040 |
| FR-042 | T067, T075, T088 |
| FR-043 | T049, T050, T051, T059, T089 |
| FR-044 | T021, T047, T050 |
| SC-001 | T022 |
| SC-002 | T067, T069, T093 |
| SC-003 | T075, T120 |
| SC-004 | T075, T120 |
| SC-005 | T118 |
| SC-006 | T017, T032, T117 |
| SC-007 | T050, T088 |
| SC-008 | T050, T059, T117 |

## Achados do analyze

Saída do `/speckit-analyze` sobre spec, plano, research, data-model, contratos e tarefas
(01/12/2026). O que cabia dentro de `specs/007-favoritos-e-avaliacoes/` já foi corrigido; o
resto vai ao orquestrador. Cobertura: os 45 FR (FR-001 a FR-044 e FR-026a) e os 8 SC têm pelo
menos uma tarefa; toda tarefa serve a uma história, a uma regra da constitution ou a um portão
do dono; nenhum conflito com a constitution (princípios I a IX conferidos contra as tarefas);
nenhum marcador pendente.

| ID | Gravidade | Onde | Achado | Como ficou | O que muda fora daqui |
|---|---|---|---|---|---|
| A1 | alta | policies.md e data-model (Storage) contra o R10 e o `rpc-salao-e-admin.md` | o `review-media` não tinha `select` nem `delete` para ninguém, mas a ferramenta do admin precisa mover a foto tirada do ar para o `review-held` (e de volta): o comando falharia | `select` e `delete` no `review-media` só para `is_platform_admin()`, como o `catalog-media` da 004; a cliente continua sem nenhuma das duas; T019 cria e T023 prova | nenhum |
| A2 | média | data-model e plano (ordem das migrations) | a fila `private.review_media_purges` nascia na M8, mas os gatilhos da M3 (apagar e substituir foto) e `delete_my_review` já escrevem nela | a fila e os gatilhos que a alimentam passam para a M3; as funções da `service_role`, a tarefa diária e o `kick_account_cleanup` ficam na M8 (data-model, plano; T018, T048) | nenhum |
| A3 | média | data-model (`review_reports`) e `rpc-cliente.md` (`delete_my_review`) | `delete_my_review` (M3) fechava o pedido de análise aberto, mas a tabela de pedidos só nasce na M6 | o fechamento vira o gatilho `reviews_close_open_report` (before delete em `reviews`) criado na M6, sem recriar a função (data-model, contrato, plano; T035, T039) | nenhum |
| A4 | média | data-model, `avisos.md` e R5 (gatilho do convite) | o gatilho `appointments_review_effects` (M4) agendava o convite, mas `schedule_review_invitation` só nasce na M7 | a M4 cuida da avaliação e cancela o convite na falta; o agendamento em todo `* → completed` vira o gatilho `appointments_schedule_review_invitation` da M7 (data-model, avisos, research, plano; T026, T043) | nenhum |
| A5 | baixa | `avisos.md` (convite único) contra o data-model (reagendar na volta de "faltou") | "um por atendimento" parecia impedir o novo agendamento depois da falta corrigida | conferido no `private.notify` da 005: ele reativa um convite `cancelled` com a mesma chave e não toca num já entregue; escrito no avisos e no data-model; T044 prova | nenhum |
| A6 | média | plano, "Ordem de entrega" | o plano põe o app (fase 4) e o Negócios (fase 5) logo depois das migrations, sem dizer que eles só podem chegar à `main` depois do banco na nuvem; o app chamaria funções que ainda não existem, e os favoritos de hoje quebrariam | nota acrescentada à "Ordem de entrega" do plano; T110 e T114 fixam a ordem: banco na nuvem primeiro (depois do da 006), depois B, C, D e E | o orquestrador segue essa ordem |
| A7 | baixa | plano, fase 0 | o ADR-0035 e os códigos novos do `horelia_core` estão na fase 0 do plano | o ADR fica na frente F (T103) e os códigos na frente C (T062), com a C esperando o ADR para somar os pacotes (T064), para cada pasta ter uma frente só (como a 006, achado F7) | nenhum |
| A8 | baixa | spec, Assumptions, item 3, e avisos.md | o banco da 006 ainda não está na `main` (está no ramo `feat/006-db-push`, esperando o "pode enviar") | T008 monta a base com ele; T112 só sobe o banco da 007 depois do da 006; a saída "reescrever a M7 sobre a 005" do avisos.md fica para o orquestrador decidir, se a 006 travar | decidir só se o banco da 006 não subir |
| A9 | info | spec, FR-043 e a regra 12 da seção 7 | a regra 12 fala em `private.erase_account`; o plano usa um gatilho em `profiles`, como a 005 e a 006 | T049 exige o gatilho na mesma transação do `erase_account`, e T050 prova chamando o `erase_account` | nenhum |
| A10 | info | spec, SC-003 | o SC-003 pede a porcentagem de atendimentos concluídos avaliados; os eventos do FR-042 dão o numerador, não o denominador | T120 mede com a contagem no banco (concluídos e avaliações) e o evento | nenhum |

Não conferido nesta passada: nada foi rodado (só documentos). As versões exatas de
`image_picker` e `in_app_review` que cumprem a regra dos 14 dias, o comportamento do
`image_picker` com PNG e WebP (T006) e a forma exata do `push/message.ts` e do `push_taps.dart`
da 006 depois da segunda rodada do app são conferidos na implementação (T058, T064, T087).
