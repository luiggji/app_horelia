# Tasks: Conta e acesso de verdade no app Cliente

**Input**: documentos de `specs/003-conta-e-acesso/` ([plan.md](plan.md), [spec.md](spec.md),
[data-model.md](data-model.md), [contracts/](contracts/), [research.md](research.md),
[quickstart.md](quickstart.md)). Plano aprovado pelo dono em 24/11/2026, com a recomendação
de P1 a P9.

**Tests**: obrigatórios (constitution, princípio III; `CLAUDE.md`, seções 7 e 11; plano,
"Testes"). Cada migration entra no mesmo commit que o pgTAP dela; cada function com o
`deno test` dela; cada ViewModel com `bloc_test` em todos os estados; cada tela com teste de
widget em carregando, sem conexão, erro e sucesso; os casos da 4.5 do `WORKFLOW.md` (tabela
"Casos de borda de fluxo" do plano) em cada ação.

**Organização**: a fundação (banco, function, Auth local e a base do app) bloqueia as
histórias. Depois, as histórias seguem a "Ordem de entrega" do plano: US1 a US3 (primeira
entrega usável no Android), US5 e US6 (sessão e sair), US7 e US8 (exclusão e Meus dados),
US4 com o Google no Android e, por fim, a fase Apple (P3), que espera a conta da Apple.

## Formato: `[ID] [P?] [Story] Descrição`

- **[P]**: pode rodar em paralelo (arquivo diferente, sem dependência pendente)
- **[Story]**: história da spec. US1 = US-013 (convidada), US2 = US-014 (código), US3 =
  US-015 (cadastro), US4 = US-016 (Google e Apple), US5 = US-017 (sessão e volta ao ponto),
  US6 = US-018 (sair), US7 = US-019 (excluir), US8 = US-020 (Meus dados e cópia)
- Caminhos a partir da raiz do repositório. "M10" a "M15" são as migrations do plano
  (seção "Banco: o que muda sobre a spec 001").

## Regras de toda migration (conferir antes de cada commit)

- Arquivo criado com `npx supabase migration new <nome>` (timestamp depois das 9 da spec
  001); migration já na `main` nunca é editada.
- Tabela nova no `private`, com `enable row level security`, nenhuma política e nenhum
  `grant` para `anon` nem `authenticated` (data-model.md, "Tabelas novas"); `created_at` e
  `updated_at` com o trigger `private.set_updated_at`.
- Função `security definer` com `set search_path = ''` e nomes qualificados; `grant execute`
  explícito só para quem chama (`authenticated` nas do app, `service_role` nas das
  functions, `anon`, `authenticated` e `service_role` só na pré-requisição); recusa de
  regra com `raise exception '<codigo>'` (`P0001`), falta de permissão com
  `errcode = '42501'` (`forbidden`), registro inexistente com `errcode = 'P0002'`
  (`not_found`).
- Validação, tudo verde: `npx supabase db reset`, `npx supabase test db` e
  `npx supabase db lint --schema public,private --fail-on error`. Sem Docker, a frente diz
  "não validado localmente" e a prova fica com o CI.
- Commit `feat(db): ...` com `Refs:` dos FR e US no corpo. O Claude nunca aplica migration
  na nuvem: o CI aplica depois do push do orquestrador.

## Regras de toda tarefa do app

- MVVM do ADR-0024; a View fala só com o ViewModel; repositório devolve `Result` e nunca
  lança; toda chamada ao Supabase passa por `guardSupabase` (ADR-0019).
- Textos novos só no `apps/cliente/lib/l10n/app_pt.arb`, num bloco só, sem reordenar o que
  existe (WORKFLOW 2.7); cores, fontes e espaços só por tokens do `horelia_ui`.
- Nenhum nome, e-mail, celular, código, token ou id de conta em log, Sentry ou evento
  (FR-040, R19).
- `melos run gen`, `melos analyze`, `melos run format:check` e `melos run test:coverage`
  verdes antes de cada commit; cobertura de 80% em `domain/` e `ui/`.

---

## Phase 1: Setup (documentos e dependências)

**Purpose**: ADRs, dependências novas e as chaves de configuração que todas as fases usam
(fase 0 do plano).

- [X] T001 Criar `docs/architecture/adr/0026-pacotes-do-app-para-conta-e-e2e.md` a partir do rascunho do research (status "aceito", plano aprovado em 24/11/2026): `google_sign_in`, `sign_in_with_apple` (fase Apple), `crypto`, `shared_preferences`, `url_launcher`, `patrol` e `patrol_cli`, ação de emulador fixada pelo hash; versões ficam "a estável do dia da implementação, fixada no `pubspec.lock`"
- [X] T002 [P] Criar `docs/architecture/adr/0027-exclusao-por-anonimizacao-e-limpeza-externa.md` a partir do rascunho do research (status "aceito"): FK de `profiles` trocado pelo trigger em `auth.users`, `delete_my_account` com `amr` de até 10 minutos, `guard_request` como pré-requisição, `pg_cron` + `pg_net` + Vault chamando `account-cleanup`, `zod` e `supabase-js` nas functions, Deno no CI fixado pelo hash, planos B do R1 e do R9 (commit único com T001: `docs(adr): add the account and deletion decisions of spec 003`)
- [X] T003 [P] Acrescentar em `docs/engineering/chaves-e-segredos.md` as linhas da seção "Onde vai cada chave" do plano (`GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`, `TERMS_URL`, `PRIVACY_URL`, segredo do cliente web do Google, chave do Resend, `ANDROID_STG_KEYSTORE_BASE64` e senhas, `ACCOUNT_CLEANUP_SECRET`, `account_cleanup_url`, segredos do PostHog e da Apple), só nome e lugar, nunca valor
- [x] T004 [P] Acrescentar `GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`, `TERMS_URL` e `PRIVACY_URL` (vazios) em `apps/cliente/config/dev.example.json`, `stg.example.json` e `prod.example.json`, e ler as quatro chaves na configuração do app (`apps/cliente/lib/app/flavor.dart` ou onde o `SUPABASE_URL` é lido), com teste de "vazia vira `null`"
- [x] T005 [P] Subir `PersonName.maxLength` de 100 para 120 em `packages/horelia_core/lib/src/validation/person_name.dart` (FR-018, R25), com os testes de 120 aceito e 121 recusado em `packages/horelia_core/test/`
- [x] T006 [P] Acrescentar em `ConflictCodes` (`packages/horelia_core/lib/src/failures/app_failure.dart`) `accountDeleted = 'account_deleted'`, `reauthenticationRequired = 'reauthentication_required'`, `soleOwner = 'sole_owner'` e `providerUnavailable = 'provider_unavailable'`, com teste dos valores
- [x] T007 Adicionar as dependências do ADR-0026 em `apps/cliente/pubspec.yaml` (`google_sign_in`, `crypto`, `shared_preferences`, `url_launcher`; `patrol` em `dev_dependencies`), `melos bootstrap`, e conferir `melos analyze` (`build(deps): add the account packages of spec 003`); `sign_in_with_apple` só na fase Apple

---

## Phase 2: Foundational (banco, function, Auth local e base do app)

**Purpose**: tudo o que as histórias usam. Bloqueia todas as histórias. As partes 2A a 2C
são da frente do banco; a 2D é da frente do app e só depende da Phase 1.

**⚠️ CRITICAL**: nenhuma história começa antes da sua parte da fundação.

### 2A. Banco (M10 a M14, fase 1 do plano)

#### Base dos testes

- [X] T008 Ampliar `supabase/tests/database/001_helpers.test.sql`: `tests.act_as(p_user_id uuid, p_amr jsonb)` (mesma troca de papel do `act_as(uuid)`, com `amr` e `session_id` nas claims, como o Auth faz), `tests.email_code_amr(p_minutes_ago int default 0)` (`[{"method": "otp", "timestamp": <agora - minutos>}]`), `tests.add_identity(p_user_id, p_provider)` (linha em `auth.identities`) e `tests.add_auth_traces(p_user_id)` (uma sessão, um token de renovação, um código pendente e duas linhas de `auth.audit_log_entries` com IP); o `has_function` final continua passando

#### M10: ciclo de vida do perfil (FR-007, FR-030)

- [X] T009 Criar `supabase/migrations/<ts>_add_account_lifecycle_to_profiles.sql`: colunas `terms_version text`, `terms_accepted_at timestamptz`, `privacy_version text`, `privacy_accepted_at timestamptz` e `deleted_at timestamptz`, todas nulas, em `public.profiles`; `check` "com `deleted_at` preenchido, `full_name`, `phone_e164`, `terms_*` e `privacy_*` são nulos"; `private.profiles_validate()` passa a recusar `update` com `account_deleted` quando `old.deleted_at` não é nulo, menos com a marca `horelia.erasure` da transação; nenhum `grant` novo (só `full_name` e `phone_e164` continuam editáveis)
- [X] T010 [P] Ampliar `supabase/tests/database/020_profiles.test.sql`: colunas novas existem e nascem nulas; a pessoa não edita `terms_*`, `privacy_*` nem `deleted_at` direto (`42501`); perfil excluído recusa `update` com `account_deleted`, também para o `postgres`; o `check` do perfil anônimo recusa nome num perfil com `deleted_at`
- [X] T011 Validar e fazer o commit de M10 com T008 e T010 (`feat(db): add the account lifecycle columns to profiles`)

#### M11: termos versionados e pedido de cópia (FR-007, FR-037, Q3c, P5, P7)

- [X] T012 Criar `supabase/migrations/<ts>_add_legal_terms_and_data_copy_requests.sql`: `private.legal_document_versions` (`kind` "`terms` ou `privacy`", `version` texto curto, `published_at`, único em (`kind`, `version`)) com as versões `2026-11-rascunho` dos dois documentos; `private.current_legal_versions()` ("vigente = a de `published_at` mais recente que já passou"); `public.accept_legal_terms()` (grava versão e hora só quando a versão muda; recusa `account_deleted`; devolve `{terms_version, privacy_version}`); `private.data_copy_requests` (`status` "`pending`, `fulfilled` ou `cancelled`", `requested_at` padrão agora, `fulfilled_at` nulo, único parcial em `profile_id` onde `status = 'pending'`); `public.request_data_copy()` (cadastro completo, senão `profile_incomplete`, o código da spec 005; um pedido aberto por conta; devolve `{requested_at, already_requested}`; recusa `account_deleted`); `private.account_data_export(p_profile_id)` (JSON do perfil, e-mail e formas de entrar, vínculos, papéis, aceites e pedidos, sem `grant`)
- [X] T013 [P] Criar `supabase/tests/database/090_legal_and_data_copy.test.sql`: o aceite grava a versão vigente; chamar de novo não muda a hora; versão nova publicada é gravada na próxima chamada; versão com `published_at` no futuro não vale; pedido de cópia único por conta e repetir devolve o mesmo com `already_requested`; cadastro incompleto recusado; convidada (`anon`) não executa; perfil excluído recusado; `account_data_export` tem o e-mail e não é executável pela API
- [X] T014 [P] Ampliar `supabase/tests/database/000_foundation.test.sql`: toda tabela do `private` tem RLS; nenhuma tabela do `private` tem privilégio para `anon` nem `authenticated`
- [X] T015 Validar e fazer o commit de M11 (`feat(db): add versioned legal terms and data copy requests`)

#### M12: exclusão por anonimização (F10 da spec 001; FR-028 a FR-034; Q2, Q4, P1, P2)

- [X] T016 Criar `supabase/migrations/<ts>_add_account_deletion.sql`, parte 1: sai o FK `profiles.id → auth.users on delete cascade` e entra, na mesma migration, o trigger `before delete on auth.users` com `private.handle_deleted_user()` (origem `app` pela marca `horelia.deletion_origin` da transação; sem marca, `admin`); `private.account_deletions` (`origin` "`app` ou `admin`", `analytics_status` "`pending`, `done` ou `not_configured`", `apple_status` "`not_needed`, `pending`, `done` ou `no_token`", `attempts` padrão 0, `next_attempt_at` padrão agora, `last_error_code` nulo, `needs_attention` padrão `false`, `profile_id` único); `private.deleted_account_access_logs` (`occurred_at`, `ip_address inet` nulo, `action`, `purge_after` = exclusão + 6 meses, índice em `purge_after`)
- [X] T017 No mesmo arquivo, parte 2: `private.sole_owner_establishments(p_profile_id)` (salões não encerrados em que ela é a única dona ativa, com a situação) e `private.erase_account(p_profile_id, p_origin)` na ordem da tabela "O que a exclusão faz com cada dado": trava o perfil e sai sem fazer nada se já excluído; trava os salões dela e recusa tudo com `sole_owner` se algum estiver em análise, aprovado ou suspenso; encerra os rascunhos em que é a única dona (motivo `owner_account_deleted`); desativa os vínculos ativos em salões não encerrados (motivo `account_deleted`; o trigger da spec 001 cancela os convites que ela enviou como dona); cancela os convites por link que ela aceitou e ainda esperam a dona; apaga o e-mail de todo convite com o e-mail dela ou aceito por ela, cancelando os pendentes; encerra os acessos do suporte abertos por ela; retira os papéis da plataforma; cancela o pedido de cópia pendente; copia data, hora, IP e ação de `auth.audit_log_entries` para `private.deleted_account_access_logs` e apaga as originais; anonimiza o perfil e preenche `deleted_at`; grava `private.account_deletions` (`apple_status = pending` só com forma de entrar Apple); histórico com `self` (app) ou `system` (painel)
- [X] T018 No mesmo arquivo, parte 3: `invitations_one_channel` passa a aceitar e-mail e link nulos só em convite `accepted`, `declined` ou `cancelled`; o trigger `invitations_guard_open` passa a uma função própria que deixa passar, em salão encerrado, só a escrita da exclusão (`horelia.erasure`) e só nas colunas `email` e `status`; o histórico `invitation.created` passa a gravar o e-mail mascarado (`private.mask_email`, R5)
- [X] T019 No mesmo arquivo, parte 4: `public.get_account_deletion_summary()` (`first_name`, `upcoming_appointments` = 0, `blocking_establishments` e `drafts_to_close` com os nomes; recusa `account_deleted`) e `public.delete_my_account()` (sem conta: `42501`; perfil excluído: `account_deleted`; sem método de código por e-mail no `amr` com horário de até 10 minutos: `reauthentication_required`; marca a origem `app` e apaga a linha de `auth.users`; devolve `{deleted_at}`), as duas com `grant execute` só para `authenticated`
- [X] T020 [P] Criar `supabase/tests/database/091_account_deletion.test.sql` (contracts/rpc.md, "Testes pgTAP"): sem `amr`, com `amr` de Google e com código de 11 minutos é recusado e nada muda; com código: perfil anônimo, `auth.users`, `auth.identities`, `auth.sessions`, `auth.refresh_tokens` e `auth.one_time_tokens` sem linha dela; vínculos desativados; papéis retirados; acessos do suporte encerrados; convites aceitos e pendentes sem e-mail e os pendentes cancelados; pedido de cópia cancelado; registros de acesso copiados sem e-mail; nova conta com o mesmo e-mail nasce vazia (FR-033); dona única de salão aprovado, em análise e suspenso: `sole_owner` e nada muda; com outra dona ativa: passa e a outra lê o histórico inteiro (SC-010); rascunho encerrado (P1); salão encerrado não impede e não muda; o resumo lista os mesmos salões que a recusa; `delete from auth.users` como o painel aplica as mesmas regras com origem `admin` e `system`; `erase_account` duas vezes não muda nada; excluir alguém do Salão A não muda nenhuma linha do Salão B
- [X] T021 [P] Ampliar `supabase/tests/database/060_audit_log.test.sql`: `invitation.created` com o e-mail mascarado e sem o e-mail completo; em `091_account_deletion`, junto do cenário que os produz, provar que a exclusão gera exatamente `membership.deactivated` (motivo `account_deleted`), `invitation.cancelled` (`account_deleted` ou `inviter_no_longer_owner`), `platform_role.revoked`, `support_access.closed` e `establishment.status_changed` (`owner_account_deleted`), com `self` pelo app e `system` pelo painel
- [X] T022 [P] Ampliar `supabase/tests/database/020_profiles.test.sql`: apagar a conta de login deixa o perfil anônimo, com `deleted_at` (no lugar de "apaga o perfil")
- [X] T023 [P] Ampliar `supabase/tests/database/000_foundation.test.sql`: as funções novas do `public` só para `authenticated`, nenhuma do `private` para a API
- [X] T024 Validar e fazer o commit de M12 (`feat(db): delete accounts by anonymising the profile`)
- [X] T090 Pedido da spec 005 (research R20 dela), em M12: `private.count_upcoming_appointments(p_profile_id uuid) returns integer`, `security definer`, `set search_path = ''`, sem `grant` para a API, devolvendo 0, chamado por `get_account_deletion_summary` (`upcoming_appointments`); a spec 005 recria. Teste em `091_account_deletion` (devolve 0; `anon` e `authenticated` não executam)
- [X] T091 Pedido da spec 005, em M11: `private.export_agenda_data(p_profile_id uuid) returns jsonb`, `security definer`, `set search_path = ''`, sem `grant`, devolvendo `{}`, incluído em `private.account_data_export` como `agenda`; e `request_data_copy` recusa cadastro incompleto com `profile_incomplete`, o código da spec 005. Teste em `090_legal_and_data_copy`
- [X] T092 Pedido da spec 005, em M12: `private.guard_establishment_open()` deixa passar o `update` feito com a marca `horelia.erasure` da exclusão, e a marca vale da recusa da dona única até o fim de `private.erase_account` (inclusive o passo 12, o perfil, onde a spec 005 liga o trigger dela); `insert` continua recusado. Teste em `091_account_deletion` (`commit`: `feat(db): add the agenda hooks spec 005 needs from the deletion`)

#### M13: pré-requisição contra conta excluída (FR-024, FR-030, R9)

- [X] T025 Criar `supabase/migrations/<ts>_add_request_guard_for_deleted_accounts.sql`, sozinha (plano B limpo): `public.guard_request()` (recusa `account_deleted` quando o `auth.uid()` é de um perfil excluído; sem usuário não faz nada; `grant execute` para `anon`, `authenticated` e `service_role`), `alter role authenticator set pgrst.db_pre_request = 'public.guard_request'` e `notify pgrst, 'reload config'`
- [X] T026 [P] Criar `supabase/tests/database/092_request_guard.test.sql`: recusa o perfil excluído; passa para conta ativa, `anon` e `service_role`; a configuração do `authenticator` aponta para a função
- [X] T027 [P] Ampliar `supabase/tests/database/000_foundation.test.sql`: `guard_request` entra na lista curta do `anon`
- [X] T028 Validar e fazer o commit de M13 (`feat(db): refuse api calls from deleted accounts`)

#### M14: trabalhos da limpeza (FR-029, FR-030, Q4, P6, R6, R7)

- [X] T029 Criar `supabase/migrations/<ts>_add_account_cleanup_jobs.sql`: extensão `pg_net`; `public.claim_account_cleanups(p_limit int default 10)` (até `p_limit` linhas com passo pendente e `next_attempt_at` vencido, `for update skip locked`, soma uma tentativa e empurra a espera: 10 min, 30 min, 2 h, 6 h, depois 24 h; devolve `deletion_id`, `profile_id`, `analytics_pending`, `apple_pending`, `apple_refresh_token_ciphertext` e `apple_key_version`, nulos até a fase Apple); `public.finish_account_cleanup(p_deletion_id, p_step, p_outcome, p_error_code)` (passo `analytics` ou `apple`; saída `done`, `not_configured`, `no_token` ou `failed`; código "até 64 caracteres, só `[a-z0-9_]`"; `needs_attention` a partir da 20.ª tentativa; passo final nunca volta a `failed`); as duas só para `service_role`; `private.kick_account_cleanup()` (sem pendência ou sem `account_cleanup_url` e `account_cleanup_secret` no Vault, não chama nada; senão `net.http_post` com o cabeçalho `x-horelia-cleanup-secret`); `private.purge_expired_access_logs()` (apaga o vencido de `private.deleted_account_access_logs`, limpa o `payload` dos registros `user_deleted` do Auth e apaga o histórico do Auth com mais de 6 meses, P6); trabalhos `account-cleanup` (a cada 10 minutos) e `purge-access-logs` (03:17 UTC) no `pg_cron`
- [X] T030 [P] Criar `supabase/tests/database/093_account_cleanup.test.sql`: `claim` pega só o vencido, não pega a mesma linha duas vezes e empurra a espera; `finish` grava cada saída, liga `needs_attention` na 20.ª, não volta de `done` para `failed` e recusa código fora do formato; `kick` sem segredo no Vault não chama nada e, com segredo, enfileira uma chamada em `net.http_request_queue`; `purge` apaga só o vencido e tira o e-mail do `user_deleted`; os dois trabalhos existem em `cron.job`
- [X] T031 [P] Ampliar `supabase/tests/database/000_foundation.test.sql`: `pg_net` instalado; `claim_account_cleanups` e `finish_account_cleanup` executáveis por `service_role` e não por `anon` nem `authenticated`
- [X] T032 Validar e fazer o commit de M14 (`feat(db): add the account cleanup and access log jobs`)

#### Achados da revisão de segurança (24/11/2026), corrigidos nas migrations ainda não aplicadas

- [X] T093 Perfil excluído não recebe vínculo (criado, reativado, promovido, confirmado por convite): trigger `memberships_guard_deleted_profile` com `private.assert_profile_active` (trava o perfil em modo compartilhado, antes de `memberships_keep_owner` travar o salão; desativar e outras escritas passam); `sole_owner_establishments` e `memberships_keep_owner` só contam donas com conta; pgTAP em `091` (item 1)
- [X] T094 Exclusão suave do Auth (`should_soft_delete`): trigger `after update of deleted_at on auth.users` chama `erase_account` com o e-mail de antes; recusa `sole_owner`; pgTAP em `091` (item 2)
- [X] T095 Passo 11 (registros de acesso) sai da transação da exclusão e vai para o trabalho diário, com `access_logs_moved_at`; research R6 e plan registram o atraso de até 24 horas; pgTAP em `091` e `093` (item 3)
- [X] T096 `account-cleanup`: 404 na busca do PostHog é `failed` (`posthog_404`); `not_configured` fica pendente e é tentado de novo; `deno test` e `093` (item 4)
- [X] T097 Funções da spec 001 recusam conta excluída sozinhas: triggers em `organizations`, `establishments` e `invitations` (aceite); pgTAP em `091` (item 5)
- [X] T098 `handle_new_user` recusa conta nova com o `id` de um perfil excluído; pgTAP em `091` (item 6)
- [ ] T099 `pg_net`: tirar de `anon` e `authenticated` o acesso ao schema `net` (item 7). **Não dá por migration**: os `GRANT` são do `supabase_admin`, que o `postgres` não revoga; registrado na migration 14 e no README (manter `net` fora dos schemas expostos)
  - Espera o dono (conferido em 02/12/2026): não há o que fazer no código. Falta o dono conferir no painel do Supabase (Data API, schemas expostos) que `net` não está na lista.
- [X] T100 CI: segredos do Supabase só nos passos que os usam; `deno check` e `deno test` com `--frozen` (item 9)
- [X] T101 `account-cleanup` recusa segredo com menos de 32 caracteres (`server_misconfigured`); README com `openssl rand -base64 32` (item 10)
- [X] T102 contracts/auth-config.md: telefone (SMS) desligado e "Secure email change" ligado, porque a exclusão aceita o método `otp` (item 11)
- [X] T103 pgTAP da conferência do código: `recovery`, `email_change`, horário em texto, `amr` fora de lista e horário no futuro não contam (item 12)
- [X] T104 Histórico: `invitation.created` gravado antes da migration 12 com o e-mail completo é mascarado uma vez, e a função é apagada logo depois; pgTAP em `060` (item 13)
- [ ] T105 CAPTCHA (Turnstile ou hCaptcha) na entrada, antes do beta (item 8): fica com o dono, pelo orquestrador
  - Espera o dono (conferido em 02/12/2026): conta do Cloudflare com o Turnstile (ou hCaptcha) e a chave. Depois disso, ligar no Auth e no app é uma frente pequena.

**Checkpoint 2A**: a cadeia M10 a M14 passa no banco local; nenhuma tabela nova alcançável
pela API; a exclusão é tudo ou nada.

### 2B. Edge Function `account-cleanup` e CI (fase 2 do plano)

- [X] T033 Criar `supabase/functions/deno.json` com `npm:zod` e `jsr:@supabase/supabase-js` em versões fixadas, `fmt` e `lint` do projeto; e `supabase/functions/_shared/` com `http.ts` (resposta JSON e erro `{code}` sem eco da entrada), `log.ts` (só id da exclusão, passo e código curto), `secret.ts` (comparação em tempo constante) e `db.ts` (cliente com a `service_role` lida de `Deno.env`)
- [X] T034 Criar `supabase/functions/account-cleanup/handler.ts` (contracts/edge-functions.md): cabeçalho `x-horelia-cleanup-secret` igual a `ACCOUNT_CLEANUP_SECRET`, senão 401 `unauthorized`; corpo `{ "limit"?: inteiro de 1 a 50 }` validado com `zod`, senão 400 `invalid_request`; para cada linha de `claim_account_cleanups`: PostHog (sem chave: `not_configured`; pessoa achada pelo `distinct_id` e apagada com os eventos; 2xx ou "não existe": `done`; outra: `failed` com `posthog_<status>`) e Apple (sem token: `no_token`; com token: `failed` com `apple_revoke_unavailable` até a fase Apple); grava cada saída com `finish_account_cleanup`; devolve 200 `{processed, failed}`; e `supabase/functions/account-cleanup/index.ts` (`Deno.serve` com o cliente real)
- [X] T035 [P] Criar `supabase/functions/account-cleanup/handler_test.ts` com `fetch` e banco falsos: segredo ausente ou errado (401, nada processado); corpo inválido (400); PostHog sem chave (`not_configured`); PostHog 200, 404 e 500 (`done`, `done`, `failed`); Apple sem token (`no_token`); uma falha não impede a linha seguinte; a mesma linha não é processada duas vezes na mesma chamada; console espionado sem e-mail, token nem chave
- [X] T036 Acrescentar `[functions.account-cleanup]` com `verify_jwt = false` em `supabase/config.toml` e `supabase/functions/.env.local` no `.gitignore` do Supabase; rodar `deno fmt --check`, `deno lint` e `deno test` em `supabase/functions` (sem Deno na sessão: dizer "não rodado") e fazer o commit (`feat(functions): add the account cleanup function`)
- [X] T037 Acrescentar o job `functions` em `.github/workflows/checks.yml` (Deno instalado por ação fixada pelo hash do commit, na versão do `edge_runtime`; `deno fmt --check`, `deno lint`, `deno test` em `supabase/functions`; só quando `supabase/functions/**` muda) e o job `functions-deploy` em `.github/workflows/main.yml` (`npx supabase functions deploy` com as credenciais do Environment `staging`, depois dos testes; sem credenciais, só avisa) (`ci(ci): check and deploy the edge functions`)

### 2C. Supabase Auth na pilha local (contracts/auth-config.md)

- [X] T038 Criar `supabase/templates/access-code.html` (R12: código `{{ .Token }}` grande, "vale por 10 minutos e só uma vez", "use no app para continuar", "se não foi você, ignore este e-mail: sem o código ninguém entra na sua conta", sem link, sem botão, sem imagem externa) e ajustar `supabase/config.toml` sem mexer nas portas: `otp_expiry = 600`, `max_frequency = "60s"`, `[auth.rate_limit]` com `email_sent = 20`, `token_verifications = 30`, `sign_in_sign_ups = 30` e `token_refresh = 150`, `[auth.email.template.confirmation]` e `[auth.email.template.magic_link]` com o assunto "Seu código de acesso à Horélia" e o modelo; `[auth.external.google]` e `[auth.external.apple]` desligados (`feat(auth): use the six-digit code template locally`)

### 2D. Base do app (fase 3 do plano)

- [x] T039 [P] Acrescentar os erros do Auth em `packages/horelia_data/lib/src/errors/supabase_failure_mapper.dart` (`email_address_not_authorized` e `email_provider_disabled` viram `ServerFailure`; `otp_disabled` vira `UnauthenticatedFailure`; `account_deleted`, `reauthentication_required` e `sole_owner` chegam como `ConflictFailure` pelo caminho do `P0001`), com teste por código em `packages/horelia_data/test/`
- [x] T040 [P] Desligar o `detectSessionInUri` no bootstrap em `packages/horelia_data/lib/src/bootstrap/horelia_supabase.dart` (R15, R23), com teste
- [x] T041 [P] Criar `apps/cliente/lib/features/auth/data/services/device_entry_store.dart` (`shared_preferences`: `horelia.installed`, `horelia.entry_choice`, `horelia.last_sign_in_method`; na primeira abertura depois de instalar, limpa o armazenamento seguro antes de tudo) e o teste em `apps/cliente/test/features/auth/data/services/device_entry_store_test.dart`
- [x] T042 [P] Criar `apps/cliente/lib/features/auth/data/services/supabase_auth_service.dart` (`signInWithOtp`, `verifyOtp(type: email)`, `signInWithIdToken`, `signOut(scope: local)`, `onAuthStateChange`, sessão e usuário atuais) e `apps/cliente/lib/features/auth/data/services/profile_service.dart` (`select` e `update` da própria linha de `profiles`; RPCs `accept_legal_terms`, `get_account_deletion_summary`, `delete_my_account`, `request_data_copy`), cada um com teste com o cliente falso
- [x] T043 Mudar o domínio em `apps/cliente/lib/features/auth/domain/`: `AuthSession` ganha `needsProfile`; `SignInOutcome` (`signedIn`, `needsProfile`, `cancelled`); `ClientProfileDraft` (nome e celular em texto, podem vir vazios); `AuthRepository` ganha `sessionEnded()`, `currentAccountId()` e `abandonSignUp()` e as entradas devolvem `SignInOutcome` (contracts/app.md, "Interfaces de domínio"); ajustar os ViewModels e testes que usam as formas antigas no mesmo commit
- [x] T044 Criar `apps/cliente/lib/features/auth/data/repositories/supabase_auth_repository.dart`: sessão restaurada do armazenamento seguro; marca "cadastro completo" com o id da conta no armazenamento seguro (FR-022, R15); `accept_legal_terms` depois de cada entrada sem segurar a entrada; sessão terminada pelo servidor ou `ConflictFailure(account_deleted)` limpa o aparelho (tabela do R16), marca convidada e emite `sessionEnded()` uma vez; `signOut` local, também sem internet; e o teste em `apps/cliente/test/features/auth/data/repositories/supabase_auth_repository_test.dart` com os serviços falsos (cada caminho de sucesso e falha)
- [x] T045 Criar `apps/cliente/lib/features/auth/data/repositories/supabase_profile_repository.dart` e `apps/cliente/lib/features/profile/data/repositories/supabase_account_repository.dart` com os mappers em `data/mappers/` (linha de `profiles` → `ClientProfileDraft` e `Account`; `identities` → `Set<SignInMethod>`; JSON do resumo → `AccountDeletionSummary`), e os testes de repositório e mapper
- [x] T046 Trocar `DemoAuthRepository`, `DemoProfileRepository` e `DemoAccountRepository` pelos reais em todos os builds em `apps/cliente/lib/features/auth/auth_di.dart` e `apps/cliente/lib/features/profile/profile_di.dart` (Q1, R17); apagar as três versões de demonstração e os testes delas
- [x] T047 Criar `apps/cliente/lib/app/demo/demo_session_bridge.dart` (copia a sessão real, com `needsProfile` contando como convidada, e o perfil real para o `DemoController`) e tirar a troca "convidada ou com conta" de `apps/cliente/lib/app/demo/demo_panel.dart` ("Recomeçar" não mexe na sessão), com os testes em `apps/cliente/test/app/demo/`
- [x] T048 [P] Filtro do Sentry em `apps/cliente/lib/app/observability/sentry_setup.dart`: sem usuário; `beforeSend` e `beforeBreadcrumb` apagam e-mail, telefone, sequência de 6 dígitos, JWT e `sb_…`; `AuthException` só com tipo e código; testes com cada tipo de dado em `apps/cliente/test/app/observability/sentry_setup_test.dart` (FR-040, SC-006)
- [x] T049 [P] `Analytics` ganha `identify(accountId)` e `reset()` em `apps/cliente/lib/app/observability/analytics.dart`; `AnalyticsIdentityBinder` na casca identifica ao entrar e chama `reset` ao sair, excluir e quando a sessão termina; eventos do funil (contracts/app.md, "Eventos de uso") com `method` como única propriedade; teste com um `Analytics` falso
- [x] T050 Constante única `EmailCodePolicy.resendInterval = Duration(seconds: 60)` no domínio de `auth`, usada pelo `CodeViewModel` no lugar dos 45 s (FR-010), com o teste da contagem por `fake_async`

**Checkpoint**: banco, function e base do app prontos; as histórias podem começar.

---

## Phase 3: User Story 1 - Navegar como convidada (Priority: P1) · US-013

**Goal**: convidada sem nada no servidor, convite para entrar em todo ponto que exige conta.

**Independent Test**: aparelho limpo, "Continuar como convidada", fechar e reabrir, tocar em
cada ponto que exige conta; nenhuma linha nova em `auth.users` (E1).

- [x] T051 [US1] `continueAsGuest()` no `SupabaseAuthRepository` grava `horelia.entry_choice = guest` sem servidor, e reabrir abre no Início de convidada (FR-001), com teste de repositório
- [x] T052 [P] [US1] Testes de widget de "Convidada e conta" nas telas que exigem conta (coração, confirmar agendamento, avaliar, Agendamentos, Favoritos, sino, "Entrar" no Perfil) e nas abertas por link (Meus dados, Privacidade, Excluir conta, detalhe de agendamento) mostrando o convite (FR-002), em `apps/cliente/test/app/router/` ou junto de cada tela
- [x] T053 [US1] **Escrito em 30/11/2026; espera a primeira execução verde do `e2e.yml`.** E2E E1 em `apps/cliente/integration_test/e1_guest_test.dart` (Patrol): Entrar → convidada → Início; reabrir; convites; nenhuma conta criada
  - Feito: E1 verde na rodada `46962246641` do `e2e.yml`, 02/12/2026 (no `1b20212` do ramo `fix/e2e-round-3`, que entrou na `main` como `f68de3c`).

---

## Phase 4: User Story 2 - Entrar com código por e-mail (Priority: P1) · US-014

**Goal**: código de 6 dígitos de verdade, com os limites e erros do servidor.

**Independent Test**: e-mail novo, código errado, código certo, cadastro; e-mail com cadastro
completo entra direto (E2, E7).

- [x] T054 [US2] `requestEmailCode` (`shouldCreateUser: true`, e-mail em minúsculas e sem espaço) e `verifyEmailCode` → `SignInOutcome` no `SupabaseAuthRepository`; grava `last_sign_in_method = email_code`; testes de sucesso, `ValidationFailure(code, invalidCode)`, `rate_limited`, `ServerFailure` e `NetworkFailure`
- [x] T055 [US2] `SignInViewModel` (`apps/cliente/lib/features/auth/ui/view_models/sign_in_view_model.dart`): "Não deu para enviar o código agora" com o Google como saída para `rate_limited` e `ServerFailure` (FR-014), nunca "enviado"; eventos `sign_in_started`, `sign_in_code_requested`, `sign_in_failed`; `bloc_test` em todos os estados e toque duplo com uma chamada só
- [x] T056 [US2] `CodeViewModel` (`apps/cliente/lib/features/auth/ui/view_models/code_view_model.dart`): confere no sexto dígito; "Código incorreto ou vencido"; "Muitas tentativas" para `rate_limited` (FR-013); reenvio que falha não reinicia a contagem; só os 6 dígitos contam; evento `sign_in_completed` com `account: new` ou `existing`; `bloc_test` com `fake_async`
- [x] T057 [US2] Links dos Termos e da Política no Entrar (`apps/cliente/lib/features/auth/ui/widgets/legal_text.dart`) com `url_launcher` no navegador do app; sem endereço, abre o "Em breve" de hoje (FR-007, R20); teste de widget
- [x] T058 [P] [US2] Testes de widget de `sign_in_view_test.dart`, `email_sign_in_view_test.dart` e `code_view_test.dart` em `apps/cliente/test/features/auth/ui/views/`: carregando, sem conexão (e-mail e dígitos mantidos), erro, sucesso; voltar e gesto travados durante a conferência; campos e "Trocar e-mail" desligados durante a ação; "Trocar e-mail" volta com o e-mail para corrigir; código aberto por link sem e-mail volta ao Entrar; Entrar aberto com conta vai ao Início
- [x] T059 [US2] Textos novos no `apps/cliente/lib/l10n/app_pt.arb`, num bloco só (código não enviado, Google indisponível, sessão terminada, exclusão recusada, rascunho encerrado, folha final, código vencido na folha, pedido de cópia recebido), e `melos run gen`
- [x] T060 [US2] **Escrito em 30/11/2026; espera a primeira execução verde do `e2e.yml`.** E2E E2 e E7 em `apps/cliente/integration_test/` com o código lido da API do Mailpit (porta 54324) pelo destinatário `e2e-<aleatório>@example.test` (`e2_new_account_test.dart`, `e7_resend_code_test.dart`)
  - Feito: E2 e E7 verde na rodada `46962246641` do `e2e.yml`, 02/12/2026 (no `1b20212` do ramo `fix/e2e-round-3`, que entrou na `main` como `f68de3c`).

---

## Phase 5: User Story 3 - Completar o cadastro na primeira vez (Priority: P1) · US-015

**Goal**: nome e celular no perfil que já existe; voltar do cadastro encerra a sessão.

**Independent Test**: conta nova pelo código, perfil vazio, Concluir, nome e celular salvos;
reabrir antes de concluir volta ao cadastro (E2, E3).

- [x] T061 [US3] `getProfile()` → `ClientProfileDraft` (aceita nome inválido vindo do provedor, para o erro aparecer no campo) e `saveProfile` (grava, marca "cadastro completo", sessão vai a `signedIn`) no `SupabaseProfileRepository`; `invalid_name` e `invalid_phone` do banco viram erro no campo; testes
- [x] T062 [US3] `SignUpViewModel` (`apps/cliente/lib/features/auth/ui/view_models/sign_up_view_model.dart`): rascunho com o nome do provedor; voltar chama `abandonSignUp()` (FR-019); depois de concluir, primeira abertura vai às permissões e ao Início, entrada no meio do caminho volta à origem sem as permissões (FR-021); evento `sign_up_completed`; `bloc_test` em todos os estados
- [x] T063 [P] [US3] Teste de widget em `apps/cliente/test/features/auth/ui/views/sign_up_view_test.dart`: voltar, gesto e "Concluir" travados ao salvar; nome e celular mantidos na falha; sem CPF, idade nem novidades; cadastro aberto sem sessão vai ao Entrar; já completo vai ao destino
- [x] T064 [US3] Reabrir o app com conta sem cadastro completo abre o cadastro (FR-019), pela marca do armazenamento seguro ou pela leitura do perfil, com teste do `entry_flow.dart` em `apps/cliente/test/app/router/`
- [x] T065 [US3] **Escrito em 30/11/2026; espera a primeira execução verde do `e2e.yml`.** E2E E3 em `apps/cliente/integration_test/e3_abandon_sign_up_test.dart`: conta nova → cadastro → voltar → Entrar sem sessão; reabrir → Entrar
  - Feito: E3 verde na rodada `46962246641` do `e2e.yml`, 02/12/2026 (no `1b20212` do ramo `fix/e2e-round-3`, que entrou na `main` como `f68de3c`).

**Checkpoint**: primeira entrega usável no Android (US1 a US3).

---

## Phase 6: User Story 5 - Sessão guardada e volta ao ponto de origem (Priority: P1) · US-017

**Goal**: reabrir sem entrar de novo, também sem internet; sessão terminada pelo servidor
vira convidada com um aviso.

**Independent Test**: E4, E5 e E10.

- [x] T066 [US5] Restauração da sessão na abertura (`apps/cliente/lib/app/bootstrap.dart` e `SupabaseAuthRepository.currentSession()`): com a marca "cadastro completo" daquela conta, Início com conta sem internet; erro de rede nunca encerra a sessão (FR-022, FR-023); testes
- [x] T067 [US5] `SessionNoticeViewModel` (novo) em `apps/cliente/lib/app/shell/` ouve `sessionEnded()` e mostra uma vez "A sua sessão terminou. Entre de novo para continuar." com o aviso do DS-06 (FR-024); `bloc_test` e teste de widget da casca
- [x] T068 [P] [US5] Testes de widget da volta ao ponto de origem (revisão do agendamento, coração, aba Agendamentos): depois de entrar, a mesma tela recarrega com conta e voltar não mostra tela de entrada (FR-025, SC-004)
- [x] T069 [US5] **Escrito em 30/11/2026; espera a primeira execução verde do `e2e.yml`.** E2E E4, E5 e E10 em `apps/cliente/integration_test/` (E10: a conta é excluída por SQL na pilha local e a próxima ação mostra o aviso uma vez) (`e4_saved_session_test.dart`, `e5_back_to_origin_test.dart`, `e10_session_ended_test.dart`)
  - Aberta por causa do E5. O E4 e o E10 ficaram verde na rodada `46962246641` do `e2e.yml`, 02/12/2026 (no `1b20212` do ramo `fix/e2e-round-3`, que entrou na `main` como `f68de3c`); o E5 foi pulado de propósito (`skip: true` em `e5_back_to_origin_test.dart`, à espera da spec 007). Dá para fazer agora: a spec 007 refez os favoritos e está na `main`, então falta tirar o `skip`, acertar o roteiro se o coração mudou e rodar o `e2e.yml` (conferido em 02/12/2026).
  - **Feito em 03/12/2026:** E4, E5 e E10 verdes na rodada `47021088190` do `e2e.yml` (na `main`, `580f6d8`). O E5 tinha falhado na rodada anterior por tempo do teste (a checagem rodava com a tela de entrar ainda saindo na animação); a correção `a6cfa27` espera a entrada sumir e confere que nada sobrou na pilha.

---

## Phase 7: User Story 6 - Sair da conta (Priority: P2) · US-018

**Goal**: sair na hora, neste aparelho, sem confirmação.

**Independent Test**: E6.

- [x] T070 [US6] "Sair da conta" real no `ProfileViewModel` (`apps/cliente/lib/features/profile/ui/view_models/profile_view_model.dart`): `signOut()` local, limpa o aparelho pela tabela do R16 (o selo "Último acesso" fica), `Analytics.reset()`, evento `signed_out`, `SignInRoute().go`; toque duplo faz uma saída só; `bloc_test` e teste de widget, também sem internet (FR-027)
- [x] T071 [US6] **Escrito em 30/11/2026; espera a primeira execução verde do `e2e.yml`.** E2E E6 em `apps/cliente/integration_test/e6_sign_out_test.dart`
  - Feito: E6 verde na rodada `46962246641` do `e2e.yml`, 02/12/2026 (no `1b20212` do ramo `fix/e2e-round-3`, que entrou na `main` como `f68de3c`).

---

## Phase 8: User Story 7 - Excluir a conta pelo app (Priority: P2) · US-019

**Goal**: exclusão imediata com o código do e-mail na folha final; recusa da dona única
antes de gastar um código.

**Independent Test**: E8 e E9 no app; `091` no banco (dona única, rascunho, painel,
isolamento).

- [x] T072 [US7] `deletionSummary()`, `requestDeletionCode()` (`shouldCreateUser: false`) e `deleteAccount(code)` (confere o código, chama `delete_my_account`, sai neste aparelho e limpa tudo; sai `AccountDeletion.simulated`) no `SupabaseAccountRepository`, com testes de `sole_owner`, `reauthentication_required`, código errado, `NetworkFailure` e sucesso
- [x] T073 [US7] `DeleteAccountViewModel` e `DeleteConfirmationViewModel` (`apps/cliente/lib/features/profile/ui/view_models/`): resumo com `blockingEstablishments` mostra a recusa com os nomes sem pedir código; `draftsToClose` mostra o aviso do rascunho; estados `codeSending`, `codeSent(secondsToResend)`, `wrongCode`, `deleting`, `refused`, `failure`, `deleted`; `sole_owner` recarrega o resumo; `reauthentication_required` mostra "O código venceu. Peça outro."; `bloc_test` em todos os estados
- [x] T074 [P] [US7] Testes de widget de `apps/cliente/lib/features/profile/ui/widgets/delete_confirmation_sheet.dart` e da tela Excluir conta: "Sim, excluir" desligado até 6 dígitos; "Manter minha conta" principal; folha travada (voltar, gesto, botões) enquanto exclui; falha mantém a folha aberta com o código e mostra "Não deu para excluir a sua conta. Nada foi apagado."; sucesso vai a `SignInRoute().go` (Entrar) sem nada da conta na pilha; convidada vê o convite
- [x] T075 [US7] **Escrito em 30/11/2026; espera a primeira execução verde do `e2e.yml`.** E2E E8 e E9 em `apps/cliente/integration_test/` (no banco, perfil anônimo e nenhuma linha em `auth.users`; entrar de novo com o mesmo e-mail dá cadastro vazio) (`e8_delete_account_test.dart`, `e9_delete_offline_test.dart`)
  - Feito: E8 e E9 verde na rodada `46962246641` do `e2e.yml`, 02/12/2026 (no `1b20212` do ramo `fix/e2e-round-3`, que entrou na `main` como `f68de3c`).

---

## Phase 9: User Story 8 - Ver e corrigir os meus dados (Priority: P3) · US-020

**Goal**: Meus dados com a conta de verdade e o pedido de cópia.

**Independent Test**: trocar o celular, salvar e ver depois de reabrir; E11.

- [x] T076 [US8] `getAccount()` e `updateAccount()` reais (nome e celular do perfil; e-mail e formas de entrar de `identities`), atualizando a memória que o Início e o Perfil leem; `AccountViewModel` com "Dados salvos" e "Não deu para salvar os seus dados. Nada mudou."; `bloc_test` e teste de widget com o que digitou mantido na falha (FR-036)
- [x] T077 [US8] `requestDataCopy()` → `DataCopyRequest` e `PrivacyViewModel` com "Pedido recebido. A cópia chega no e-mail da sua conta em até 15 dias."; toque duplo faz um pedido só; `bloc_test` e teste de widget (FR-037)
- [x] T078 [US8] **Escrito em 30/11/2026; espera a primeira execução verde do `e2e.yml`.** E2E E11 em `apps/cliente/integration_test/e11_data_copy_test.dart`
  - Feito: E11 verde na rodada `46962246641` do `e2e.yml`, 02/12/2026 (no `1b20212` do ramo `fix/e2e-round-3`, que entrou na `main` como `f68de3c`).

---

## Phase 10: User Story 4 - Entrar com Google no Android (Priority: P1) · US-016

**Goal**: Google com a janela do aparelho; mesmo e-mail, mesma conta.

**Independent Test**: roteiro do dono no Android (quickstart, seção 6, item 2); o E2E não
usa Google.

Desde a T117 da spec 005 (30/11/2026), o domínio e os dados da conta ficam em
`packages/horelia_auth`. Decisão do orquestrador: as janelas nativas do Google e da Apple
(`google_sign_in`, `sign_in_with_apple`, `crypto`) ficam no app da cliente, atrás de uma
interface do pacote que devolve o `idToken` e o nonce; o `SupabaseAuthRepository` do pacote
ganha `signInWithGoogle()` e `signInWithApple()` sobre essa interface. Assim o pacote e o
Negócios não carregam os plugins nativos. Onde as tarefas abaixo citam
`apps/cliente/lib/features/auth/data/...` para o repositório, leia `packages/horelia_auth`.

- [ ] T079 [US4] `apps/cliente/lib/features/auth/data/services/google_sign_in_service.dart`: inicializa com o `serverClientId` (`GOOGLE_WEB_CLIENT_ID`) e um nonce (SHA-256 com `crypto`), abre a janela e devolve o `idToken`; cancelar vira `cancelled`; sem os serviços do Google, `ConflictFailure(provider_unavailable)`; testes com o pacote falso
  - Espera o dono (conferido em 02/12/2026): projeto no Google Cloud com os clientes web e Android (SHA-1). Hoje `signInWithGoogle()` do `horelia_auth` devolve `provider_unavailable` e o `google_sign_in` já está no `pubspec.yaml` do app. O código e os testes com o pacote falso podem ser adiantados, mas a prova só vem com o projeto, no celular.
- [ ] T080 [US4] `signInWithGoogle()` → `SignInOutcome` no `SupabaseAuthRepository` (`signInWithIdToken(provider: google)`, nome do Google no cadastro, `last_sign_in_method = google`) e o `SignInViewModel` com "Entrar com Google não está disponível neste aparelho" e cancelar sem mensagem; botão escondido na prévia web; `bloc_test` e widget com a janela aberta travando voltar
  - Espera o dono (conferido em 02/12/2026): projeto no Google Cloud com os clientes web e Android (SHA-1). Hoje `signInWithGoogle()` do `horelia_auth` devolve `provider_unavailable` e o `google_sign_in` já está no `pubspec.yaml` do app. O código e os testes com o pacote falso podem ser adiantados, mas a prova só vem com o projeto, no celular.
- [ ] T081 [US4] Assinatura do APK `stg` com a chave fixa (`ANDROID_STG_KEYSTORE_BASE64` e senhas do Environment `staging`) em `apps/cliente/android/app/build.gradle.kts` e `.github/workflows/main.yml`, com volta para a de debug e aviso no log quando o segredo não existe (`ci(ci): sign the stg apk with a fixed key`)
  - Espera o dono (conferido em 02/12/2026): gerar a chave fixa do `stg` e salvar `ANDROID_STG_KEYSTORE_BASE64` e as senhas no Environment `staging`. A mudança no Gradle e no `main.yml`, com a volta para a chave de debug quando o segredo não existe, dá para fazer agora (hoje o `build.gradle.kts` assina o `stg` com a de debug).

---

## Phase 11: Fase Apple (US4 e US7, adiada pela P3)

**Purpose**: botão da Apple no iPhone, `apple-link`, revogação na exclusão. Só começa com a
conta do Apple Developer Program e um jeito de compilar para o iPhone.

- [ ] T082 [US4] Criar `supabase/migrations/<ts>_add_apple_credentials.sql` (M15): `private.apple_credentials` (`profile_id` PK → `profiles`, `refresh_token_ciphertext` "cifrado com AES-GCM (vetor junto), base64", `key_version smallint`); `public.save_apple_credential(p_profile_id, p_ciphertext, p_key_version)` só para `service_role` (`upsert`; `account_deleted` e `not_found`); `claim_account_cleanups` devolve o token cifrado; `finish_account_cleanup` apaga a linha com `done` no passo `apple`; `supabase/tests/database/094_apple_credentials.test.sql` e `000_foundation` ampliado
  - Espera o dono (conferido em 02/12/2026): conta do Apple Developer Program e um jeito de compilar para o iPhone (P3). Nada da fase Apple existe ainda (sem migration, sem `supabase/functions/apple-link/`, `signInWithApple()` devolve `provider_unavailable`).
- [ ] T083 [US4] Criar `supabase/functions/apple-link/` (`index.ts`, `handler.ts`, `handler_test.ts`; contracts/edge-functions.md): `auth.getUser(token)`, troca do código na Apple, `sub` igual ao da forma de entrar Apple (senão 403 `identity_mismatch`), token cifrado com `APPLE_TOKEN_KEY`, 204; e a revogação de verdade no passo Apple da `account-cleanup` (segredo do cliente ES256 pela Web Crypto, 200 `done`, outra `failed` com `apple_<status>`), com os testes do contrato
  - Espera o dono (conferido em 02/12/2026): conta do Apple Developer Program e um jeito de compilar para o iPhone (P3). Nada da fase Apple existe ainda (sem migration, sem `supabase/functions/apple-link/`, `signInWithApple()` devolve `provider_unavailable`).
- [ ] T084 [US4] `AppleSignInService`, `AppleLinkService` e `signInWithApple()` no app (nonce, nome só na memória, `apple-link` sem segurar a entrada), botão só no iPhone, `GOOGLE_IOS_CLIENT_ID` e o esquema de URL no `Info.plist`; testes de serviço, repositório e ViewModel
  - Espera o dono (conferido em 02/12/2026): conta do Apple Developer Program e um jeito de compilar para o iPhone (P3). Nada da fase Apple existe ainda (sem migration, sem `supabase/functions/apple-link/`, `signInWithApple()` devolve `provider_unavailable`).

---

## Phase 12: Polish & Cross-Cutting Concerns

- [X] T085 [P] Atualizar `supabase/README.md`: Vault (`account_cleanup_url` e `account_cleanup_secret` com `vault.create_secret`), segredos das functions, `npx supabase functions serve account-cleanup --env-file supabase/functions/.env.local`, a consulta salva dos pedidos de cópia abertos (P5) e o `private.account_data_export`
- [x] T086 [P] Atualizar `docs/architecture/ARCHITECTURE.md` (4.4 sessão restaurada e aviso; 5 e 6 `profiles` sem FK para o Auth e com `deleted_at` e as tabelas do `private`; 8 `pg_net`; 12 filtro do Sentry)
- [x] T087 Revisão de segurança antes da `main` (`/security-review` e `anthropic-skills:supabase-security`): RLS e GRANT das tabelas novas, `security definer`, pré-requisição, segredos, nenhum dado pessoal em log
  - Feito em 24/11/2026: revisão do banco e da `account-cleanup` registrada em `8711dcb` (achados T093 a T105, corrigidos antes da nuvem) e a parte do app em `ab58225` (só códigos curtos nos eventos de falha).
- [x] T088 Rodar o quickstart inteiro (seções 1 a 5) e listar no relatório o que passou, o que não rodou e por quê, e os casos da 4.5 que não se aplicam (disputa de horário; fuso de agenda)
  - Feito, conferido em 02/12/2026: seções 1 a 3 (pgTAP, Edge Functions, testes do app) verdes no CI da `main` (`46973827018`, no `71c0d0e`: `supabase`, `functions` e `flutter`); seção 4 na rodada `46962246641` do `e2e.yml` (todos menos o E5, que segue na T069); seção 5 nos testes de widget da 4.5 desta lista. Não se aplicam: disputa de horário e fuso de agenda (a conta não marca horário).
- [x] T089 Pedidos ao orquestrador no relatório da frente: `CLAUDE.md` (comandos do Deno e do Patrol; regra "toda spec que cria dado do perfil acrescenta em `erase_account`, no resumo e no `account_data_export`"); `docs/ROADMAP.md` (EP-01); nota na spec 002 (Q1); `docs/product/decisions.md` (respostas de P1 a P9); confirmar com o dono o adiamento do Sentry nas functions (R24)
  - Feito, conferido em 02/12/2026: `CLAUDE.md` tem os comandos do Deno e do Patrol (seção 5) e a regra 12 da seção 7; `docs/ROADMAP.md` tem o EP-01 com a spec 003; a nota na spec 002 é de 24/11/2026; `docs/product/decisions.md` tem os planos 003 a 005, os textos da conta e o Sentry nas funções (depois virou o ADR-0034 da spec 006).

---

## Dependencies & Execution Order

- **Phase 1** primeiro. T001 e T002 vão juntos num commit; T003 a T007 são independentes.
- **2A (banco)**: T008 → M10 → M11 → M12 → M13 → M14, nessa ordem (cada migration usa o que
  a anterior criou: M12 cancela os pedidos de M11; M14 lê a fila de M12). Cada migration
  só é commitada com os testes dela verdes.
- **2B (function)** depende de M14 (as funções que ela chama). T037 (CI) depende de T036.
- **2C (Auth local)** não depende do banco; o E2E depende dela.
- **2D (base do app)** depende só da Phase 1 (T004 a T007) e roda em paralelo com 2A a 2C,
  em outra frente. T043 antes de T044 a T047.
- **Histórias**: US1 a US3 dependem de 2C e 2D (e de M10 e M11 para o aceite dos termos);
  US5 e US6 dependem de US2; US7 depende de M12 a M14, 2B e US5; US8 depende de M11 e US5;
  US4 (Google) depende de US2 e do item 4 da lista do dono; a fase Apple depende da conta
  da Apple (P3).
- **Polish** depois das histórias que a entrega leva.

## Parallel Opportunities

- No banco, os arquivos de teste marcados [P] podem ser escritos junto com a migration
  (arquivos diferentes), mas o commit espera todos verdes.
- A frente do app (2D e as histórias) anda em paralelo com a do banco: o contrato que ela
  usa está em contracts/rpc.md e contracts/app.md.
- T048 e T049 (privacidade) são independentes de T044 a T047.
- Os testes de widget de cada história ([P]) podem ser escritos junto com o ViewModel.

## Implementation Strategy

1. **Fundação**: ADRs, migrations M10 a M14 com pgTAP, `account-cleanup`, Auth local e a
   base do app.
2. **MVP (primeira entrega usável no Android)**: US1, US2 e US3, com E1 a E3 e E7.
3. **Sessão e sair**: US5 e US6, com E4 a E6 e E10.
4. **Exigência das lojas**: US7 e US8, com E8, E9 e E11.
5. **Google no Android** (US4), quando o dono tiver o cliente OAuth e a chave fixa do `stg`.
6. **Fase Apple**, quando houver a conta da Apple.
7. A cadeia do banco só vai para a `main` quando tudo passa no local: todo push na `main`
   aplica as migrations na nuvem, e migration aplicada não se edita.

## Casos de borda de fluxo (WORKFLOW 4.5) por tarefa

| Caso | Tarefas |
|---|---|
| Voltar durante a ação | T058, T063, T074, T080 |
| Toque duplo | T055, T056, T070, T073, T077 |
| Controles durante a ação | T058, T063, T074 |
| Falha da ação | T058, T063, T074, T076 |
| Trocar uma escolha anterior | T058 ("Trocar e-mail"), T060 (E7) |
| Aberta por link, sozinha | T052, T058, T063 |
| Link com parâmetro ruim | T058, T063 |
| Convidada e conta | T052, T068, T053, T069 |
| Disputa de horário | não se aplica: nenhuma ação desta spec marca horário |
| Fuso | não se aplica a datas de agenda; contagem de 60 s pelo `Clock` injetado (T050, T056) |
