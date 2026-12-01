---
description: "Tarefas da spec 006: notificações no celular Android e preferências de verdade"
---

# Tasks: Notificações no celular Android e preferências de verdade

**Input**: documentos de `specs/006-push-e-preferencias/` ([plan.md](plan.md),
[spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md),
[contracts/](contracts/), [quickstart.md](quickstart.md)).

**Prerequisites**: spec aprovada pelo dono em 01/12/2026 (Q1 a Q9); plano aprovado em
01/12/2026, "como recomendado" (P1 a P4 na opção A, já escritas na spec, no plano e nos
contratos).

**Tests**: obrigatórios (constitution, princípio III; `CLAUDE.md`, seções 7 e 11). Cada
migration entra no mesmo commit que o pgTAP dela; as tabelas desta spec são da conta, sem
`establishment_id`, e o isolamento provado é entre contas (FR-046); cada ViewModel tocado ou
novo tem `bloc_test` em todos os estados; cada tela tocada tem widget test dos estados
novos, com fonte 2,0 e leitor de tela; cada ação tem os casos da `WORKFLOW.md` 4.5 que se
aplicam ([tabela no fim](#casos-da-workflow-45-por-ação)); cada handler das functions tem
`deno test` com `fetch` e banco falsos.

**Organização**: a fase 0 é a prova no celular e o que o dono configura antes dela. As
fases 1 a 4 são as **quatro frentes de implementação**, que correm ao mesmo tempo sem mexer
nos mesmos arquivos (tabela [Frentes](#frentes-de-implementação)). A fase 5 é a integração,
a revisão de segurança, a nuvem e o roteiro no celular, com o orquestrador e o dono. Dentro
de cada frente, a tarefa leva o rótulo da história que serve; a sem rótulo é transversal
(validar e fazer o commit de uma migration, dependências, documentos). A tabela
[Onde cada história fica pronta](#onde-cada-história-fica-pronta) junta as tarefas de cada
história com o teste independente dela.

## Formato: `[ID] [P?] [Story] Descrição`

- **[P]**: pode rodar em paralelo dentro da frente (arquivo diferente, sem dependência
  pendente)
- **[Story]**: história da spec. [US1] = US-060 receber no celular, [US2] = US-061 permitir,
  [US3] = US-062 só a conta certa, [US4] = US-063 tocar abre a tela certa, [US5] = US-064
  preferências, [US6] = US-065 erros das funções no Sentry
- **Espera o dono**: a tarefa só começa (ou só termina) com algo que só o dono faz. **Espera
  Tnnn**: depende de uma tarefa de outra frente, já integrada na `main` ou trazida para a
  branch da frente pelo orquestrador.
- "M1" a "M4" são as migrations desta spec, na ordem do plano. Caminhos a partir da raiz do
  repositório. `cliente/` = `apps/cliente/lib/features/`, `cliente-test/` =
  `apps/cliente/test/features/`, `db-tests/` = `supabase/tests/database/`, `fn/` =
  `supabase/functions/`.

## Regras de toda migration (frente A)

- Arquivos com os nomes do plano, depois de `20261126121200_fill_availability_in_public_reads`:
  `20261201120000_add_push_devices.sql`, `20261201120100_extend_notification_preferences.sql`,
  `20261201120200_add_push_deliveries.sql` e
  `20261201120300_add_push_account_effects_and_jobs.sql`. Nenhuma foi aplicada: se a `main`
  ganhar outra migration antes da integração, o timestamp sobe (depois de aplicada, nunca).
- `push_devices` nasce na mesma migration com `enable row level security`, **sem política e
  sem GRANT** para `anon` e `authenticated` ([contracts/policies.md](contracts/policies.md)).
- Toda função nova ou recriada: `security definer`, `set search_path = ''`, nomes
  qualificados, `revoke execute ... from public, anon` e o `grant` exato da tabela de
  funções do policies.md (mesmo em `create or replace`); recusa com
  `raise exception '<codigo>'` (ADR-0019).
- O cálculo com tempo recebe `p_now timestamptz`; dia, fim do dia e silêncio sempre no fuso
  do salão.
- Validação: `npx supabase db reset`, `npx supabase test db` e
  `npx supabase db lint --schema public,private --fail-on error`, tudo verde. Na sessão do
  Claude: `dockerd` e `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`; sem Docker, a prova fica
  com o CI e o relatório avisa.
- Commit próprio `feat(db): ...`, com o pgTAP no mesmo commit e `Refs:` dos FR e US.
- Arquivos divididos com specs anteriores (`000_foundation`, `128_notifications`,
  `131_account_and_closing`, `supabase/tests/fixtures/generate.psql`): só acrescentar, num
  bloco por migration, sem reordenar.
- **O Claude nunca aplica migration na nuvem.** A frente A trabalha só na branch dela; o
  banco chega à nuvem pelo push na `main`, e só depois do "pode enviar" do dono e da revisão
  de segurança independente (T072, T073).

## Regras de toda tarefa de app (frente C)

- MVVM do ADR-0024; repositório devolve `Result` e passa por `guardSupabase` (ADR-0019);
  service só embrulha a fonte (Firebase, `flutter_local_notifications`, canal de
  plataforma, Supabase), sem regra.
- `domain/` em Dart puro: nada de Firebase, Flutter ou Supabase nas entidades, nos
  repositórios abstratos e nos casos de uso.
- Instante em UTC convertido com o fuso do salão; o "hoje" e o "amanhã" vêm do `Clock`
  injetado e do fuso do salão, nunca do fuso do aparelho.
- Textos só pelo ARB, **num bloco só** da frente em `apps/cliente/lib/l10n/app_pt.arb`;
  rotas, DI raiz e exportações: só acrescentar, num bloco, sem reordenar (WORKFLOW 2.7).
- Cores, fontes e espaços só pelos tokens do `horelia_ui`; estados novos com os avisos do
  DS-06, sem prancha nova.
- Nenhum código do aparelho, nome, e-mail, celular ou texto de aviso em log, Sentry ou
  PostHog (FR-045); em modo debug também não.
- Antes de declarar pronto: `melos run gen`, `melos analyze`, `melos run format:check`,
  `melos run test:coverage` (80% em `domain` e `ui`).

---

## Phase 0: Prova no celular e portões do dono (fase 0 do plano)

**Purpose**: provar o risco principal do plano (research R1: o Firebase ligado só pelo Dart,
sem o plugin `google-services`) num celular de verdade antes de a frente C fixar o
bootstrap, e deixar claro o que o dono configura e quando. As frentes A, B e D não esperam
esta fase; a frente C espera só nas tarefas marcadas.

- [ ] T001 **Espera o dono.** Antes da prova, o dono configura (quickstart, 7.1, passos 1, 2,
  4 e 5, e 7.2, passo 1; nada disso entra no repositório nem no chat): o projeto
  "horelia-staging" no Firebase, **sem** Google Analytics; o app Android
  `br.com.horelia.cliente.dev`; o `google-services.json` do `dev` guardado fora do
  repositório; os quatro valores (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`,
  `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`) no `apps/cliente/config/dev.json`
  local (fora do git); a chave privada da conta de serviço baixada num arquivo fora do
  repositório, só para a prova; um celular com Android 13 ou mais novo com a depuração por
  USB ligada.
- [ ] T002 **Espera T001.** Prova curta (research R1), na máquina do dono com o celular no
  cabo (sessão ligada ao computador dele ou sessão local do dono), numa branch descartável
  `spike/006-firebase-dart` que **nunca** vai para a `main`: `firebase_core` e
  `firebase_messaging` só nessa branch; `Firebase.initializeApp(options: FirebaseOptions(...))`
  com os quatro valores do `--dart-define-from-file` em `apps/cliente/lib/main_dev.dart`;
  sem o plugin `google-services` no `build.gradle.kts`; handler de segundo plano numa função
  de topo com `@pragma('vm:entry-point')`; um script descartável `spike/send_data_message.ts`
  (Deno, API HTTP v1, JWT RS256 pela WebCrypto, a chave lida de um caminho fora do
  repositório) manda uma mensagem **só de dados** com prioridade alta. Provar e anotar:
  (a) o código do aparelho é obtido (nunca impresso em log que vá para o repositório ou o
  chat); (b) a mensagem chega com o app aberto, em segundo plano e fechado pelo gesto (não
  "forçar parada"); (c) o handler de segundo plano roda e consegue mostrar uma notificação
  local; (d) o mesmo build sem os quatro valores abre normalmente, sem push (FR-011). A prova
  também tira o risco do envio sem SDK (research R7)
- [ ] T003 Decidir o caminho com o resultado de T002 e registrar no relatório ao orquestrador
  (e, pela frente D, no ADR-0033, T061): **deu certo** → segue o research R1, e
  T040 e T069 não rodam; **falhou** → saída do R1: o plugin
  `google-services` aplicado só quando existe `apps/cliente/android/app/src/<flavor>/google-services.json`
  (T040), o CI monta o arquivo do `stg` a partir de um segredo do Environment
  `staging` (T069), e o dono cria esse segredo. Apagar a branch `spike/006-firebase-dart`
  depois do relatório
- [ ] T004 **Espera o dono** (não trava nenhuma frente; trava a fase 5). O resto da
  configuração, com o passo a passo do quickstart, seção 7: o app `br.com.horelia.cliente.stg`
  no mesmo projeto e as quatro variáveis do `stg` no Environment `staging` do GitHub (7.1,
  passos 3 e 6); o segredo `FCM_SERVICE_ACCOUNT` nas Edge Functions e o arquivo da chave
  apagado do computador (7.2, passos 2 e 3); o projeto "horelia-functions" no Sentry com
  `SENTRY_DSN`, `SENTRY_ENVIRONMENT=staging` e o alerta por e-mail (7.3); o token do CI com
  "Edge Functions: Read-write" no `SUPABASE_ACCESS_TOKEN` do Environment `staging` (7.4); os
  celulares de teste (um com Android 13 ou mais novo e, se der, um com Android 12 ou mais
  antigo, de outra marca)

**Checkpoint**: o caminho do Firebase no app está decidido (R1 ou a saída), e o dono sabe o
que falta configurar antes da nuvem.

---

## Phase 1: Frente A · banco (fase 1 do plano: M1 a M4, pgTAP e respostas de exemplo)

**Purpose**: aparelhos, preferências, o canal push na fila de avisos, os efeitos na exclusão
da conta e a tarefa dos 90 dias, protegidos e testados no banco local. Começa já: não espera
a fase 0 nem as outras frentes.

**Mexe só em**: `supabase/migrations/`, `supabase/tests/database/`, `supabase/tests/fixtures/`.

### M1 `20261201120000_add_push_devices.sql`

- [ ] T005 [US3] Criar `supabase/migrations/20261201120000_add_push_devices.sql`: `public.push_devices`
  com as colunas de [data-model.md](data-model.md#publicpush_devices): `id uuid` PK
  `gen_random_uuid()`; `profile_id uuid not null` → `profiles(id)`; `token text not null`,
  **único**, "1 a 4096 caracteres"; `platform text not null`, `check (platform = 'android')`;
  `app_flavor text not null`, `check in ('dev','stg','prod')`; `app_version text`, "até 32
  caracteres"; `created_at`, `updated_at` (trigger `private.set_updated_at`) e `last_seen_at`
  `timestamptz not null default now()`; sem `deleted_at` (esquecer é apagar); índices
  `push_devices_token_key` (único), `push_devices_profile_idx (profile_id)` e
  `push_devices_last_seen_idx (last_seen_at)`; RLS ligada, **nenhuma política, nenhum GRANT**
  para `anon` e `authenticated`
- [ ] T006 [US3] No mesmo arquivo, as funções de [contracts/rpc-push.md](contracts/rpc-push.md):
  `public.register_push_device(p_token text, p_flavor text, p_app_version text default null) returns jsonb`
  (`private.require_signed_in()`; `private.assert_profile_active` → `account_deleted`;
  `invalid_push_token` para vazio ou mais de 4096; `invalid_push_flavor` fora de `dev`, `stg`,
  `prod`; `insert ... on conflict (token) do update`: mesma conta atualiza `last_seen_at`,
  `app_version` e `app_flavor` sem mudar o `id`; outra conta troca `profile_id` e gera `id`
  novo; mais de 10 aparelhos na conta apaga o de `last_seen_at` mais antigo; devolve
  `{ "device_id" }`, nunca o código); `public.unregister_push_device(p_device_id uuid)` (apaga só
  o da conta; de outra conta ou inexistente, nada e sem erro; conta excluída pode chamar);
  `public.forget_push_device(p_device_id uuid)` (só `service_role`); e
  `private.purge_stale_push_devices(p_now timestamptz) returns int` (apaga `last_seen_at` há
  mais de 90 dias). `revoke` e `grant` da tabela de funções do policies.md
- [ ] T007 [P] [US3] Criar `db-tests/140_push_devices.test.sql`: registrar; o mesmo código de
  novo na mesma conta mantém o `id` e atualiza `last_seen_at`; o mesmo código por outra conta
  vira uma linha só, com `profile_id` dela e `id` novo; o 11.º aparelho apaga o mais antigo;
  `invalid_push_token` (vazio e 4097 caracteres) e `invalid_push_flavor`; a conta B não apaga
  o aparelho da A com `unregister_push_device` (a linha continua, e a chamada não diz se ele
  existe); conta excluída recebe `account_deleted` no registro e consegue desregistrar;
  `anon` e `authenticated` não leem `push_devices` (nem `token`, nem contagem);
  `forget_push_device` recusado para `authenticated`; a resposta do registro não traz o código
- [ ] T008 [P] Ampliar `db-tests/000_foundation.test.sql` (bloco da M1): `push_devices` na guarda
  de RLS, com a exceção documentada de "RLS sem política" igual à de
  `notification_deliveries`; nenhum GRANT para `anon`; `search_path = ''` nas funções novas;
  `private.purge_stale_push_devices` fora do alcance da API
- [ ] T009 Validar e fazer o commit de M1 (`feat(db): add push devices`; Refs: US-062, FR-019,
  FR-022, FR-023, FR-024, FR-046)

### M2 `20261201120100_extend_notification_preferences.sql`

- [ ] T010 [US5] Criar `supabase/migrations/20261201120100_extend_notification_preferences.sql`:
  em `profile_notification_preferences`, `waitlist_opening`, `push_enabled` e `email_enabled`
  `boolean not null default true` (padrões da Q3); `private.notification_preferences_of(p_profile_id)`
  (as quatro escolhas, com `coalesce` para conta sem linha); `public.get_notification_preferences()`
  recriada devolvendo `{ "reminder_lead", "waitlist_opening", "push", "email" }` (a chave
  `reminder_lead` fica igual, para o app que já está na `main` seguir funcionando);
  `public.set_notification_preference(p_key text, p_value boolean) returns jsonb` (conta
  ativa, senão `account_deleted`; `p_key` em `waitlist_opening`, `push`, `email`, senão
  `invalid_preference_key`; `p_value` nulo: `invalid_preference_value`;
  `insert ... on conflict (profile_id) do update` só da coluna da chave; devolve o mesmo
  objeto de `get_notification_preferences`; o mesmo valor duas vezes dá o mesmo resultado).
  `save_notification_preferences` (antecedência) não muda. `revoke` e `grant` do policies.md
- [ ] T011 [P] [US5] Criar `db-tests/141_notification_preferences.test.sql`: padrões da Q3 em
  conta sem linha e em conta com a linha antiga da spec 005; uma chave por chamada não muda as
  outras (duas sessões mudando chaves diferentes não apagam a escolha uma da outra); chave e
  valor errados recusados com os códigos; toque duplo idempotente; conta excluída recebe
  `account_deleted`; a conta A não lê nem muda as preferências da B (política e funções);
  `anon` sem acesso; nenhuma escrita direta na tabela
- [ ] T012 Validar e fazer o commit de M2 (`feat(db): extend notification preferences with type and channel keys`;
  Refs: US-064, FR-029, FR-031, FR-032, FR-033, FR-034)

### M3 `20261201120200_add_push_deliveries.sql`

- [ ] T013 [US1] Criar `supabase/migrations/20261201120200_add_push_deliveries.sql`:
  `private.push_kinds()` (`appointment_reminder`, `appointment_cancelled_by_establishment`,
  `waitlist_opening`; "Horário confirmado" fora, Q1) e `private.push_data(p_notification public.notifications)`
  com os campos da tabela [Dados curtos do push](data-model.md#dados-curtos-do-push-privatepush_data)
  (`notification_id`, `kind`, `establishment_name`, `timezone`, `starts_at` e
  `appointment_id` nos avisos de horário, `ask_attendance` no lembrete, `local_date` e
  `period_label` na vaga, `expires_at` = início do horário ou, na vaga, o fim do dia dela no
  fuso do salão), todos os instantes em UTC e **sem** serviço, profissional, endereço ou
  recado (Q7, FR-003, FR-028)
- [ ] T014 [US1] No mesmo arquivo, `private.deliver_notification` recriada com a tabela
  [Que envios nascem](data-model.md#que-envios-nascem-quando-um-aviso-é-entregue): `email`
  quando o canal está ligado e (aviso do salão ou (`email_enabled` e o tipo ligado)); `push`
  quando o canal está ligado, o aviso é de cliente, o tipo está em `push_kinds()`,
  `push_enabled` e o tipo ligado (`waitlist_opening` para a vaga, sempre para os outros);
  sem aparelho, o envio push nasce `skipped` com `no_device`; `whatsapp` nunca. O aviso
  continua entregue na lista com o título e o texto completos da spec 005, no mesmo momento
  (silêncio e "mesmo dia" da spec 005, FR-036)
- [ ] T015 [US1] No mesmo arquivo, `public.claim_notification_deliveries(p_limit int default 20)`
  recriada (mesma assinatura e mesma ordem com `for update skip locked`): para o push, as
  conferências na ordem de [data-model.md](data-model.md#o-que-o-envio-confere-antes-de-mandar)
  (canal desligado → `not_configured`; conta excluída → `account_deleted`; preferência
  desligada depois da entrega → `preference_off`; lembrete de horário que não está mais
  `confirmed` nem `attendance_confirmed` ou vaga que não vale mais → `stale`; horário já
  começado ou dia da vaga acabado → `expired`; sem aparelho agora → `no_device`), marcando
  `skipped` com o código; item de push com `delivery_id`, `channel`, `kind`, `audience`,
  `attempts`, `timezone`, `devices` (`device_id` e `token`) e `push` (dados curtos), com `to`,
  `payload` e `title` nulos; item de e-mail como hoje, mais `attempts` e as conferências de
  conta excluída e de preferência
- [ ] T016 [US1] No mesmo arquivo, `public.finish_notification_delivery` recriada (mesma
  assinatura): `fcm_unregistered` e `fcm_invalid` finais na hora, como `resend_4xx`;
  `fcm_auth`, `fcm_429`, `fcm_5xx` e `timeout` repetem com a espera crescente da spec 005 até
  `failed`; no push, `p_provider_message_id` até 200 caracteres
- [ ] T017 [P] [US1] Criar `db-tests/142_push_deliveries.test.sql`: cada linha da tabela de
  envios (canal ligado e desligado, aviso de cliente e de salão, os três tipos e "Horário
  confirmado", cada combinação de `push_enabled`, `email_enabled` e `waitlist_opening`);
  `no_device` ao nascer; cada conferência do `claim` com o seu código, inclusive a
  preferência desligada **depois** da entrega (FR-035) e o horário cancelado entre a entrega e
  o envio (FR-005); remarcado: só o lembrete da hora nova (spec 005, FR-047); `attempts`
  devolvido; códigos finais e que repetem no `finish`; dados curtos sem serviço,
  profissional, endereço nem recado (conferir as chaves exatas do objeto); `expires_at` no
  fuso do salão, com a virada do horário de verão (`America/Santiago`) e o fim do dia da
  vaga; cancelamento pelo salão às 22h nasce às 8h e às 7h do mesmo dia nasce na hora, com o
  relógio de teste (`p_now`); `claim` e `finish` recusados para `authenticated`
- [ ] T018 [P] [US5] Ampliar `db-tests/128_notifications.test.sql` (bloco da M3): o e-mail respeita
  `email_enabled` e o tipo desligado (Q4: o aviso fica na lista); `preference_off` no e-mail;
  `attempts` no item de e-mail; o teto de 80 e-mails por dia não conta push
- [ ] T019 Validar e fazer o commit de M3 (`feat(db): add the push channel to notification deliveries`;
  Refs: US-060, US-064, FR-001 a FR-006, FR-010, FR-028, FR-032, FR-033, FR-035, FR-036)

### M4 `20261201120300_add_push_account_effects_and_jobs.sql`

- [ ] T020 [US3] Criar `supabase/migrations/20261201120300_add_push_account_effects_and_jobs.sql`
  (regra 12 da seção 7): trigger `profiles_erase_push_devices` em `profiles`
  (`private.erase_push_devices_of_profile()`), no mesmo momento do `profiles_erase_agenda` da
  spec 005, de modo que `private.erase_account` apague os aparelhos **na mesma transação**;
  `public.get_account_deletion_summary()` recriada com `push_devices` (inteiro: quantos
  recebem hoje); `private.export_agenda_data` recriada (o que alimenta
  `private.account_data_export`): `reminder_lead` vira `notification_preferences` com as
  quatro escolhas, e entra `push_devices` com `platform`, `app_flavor`, `created_at` e
  `last_seen_at`, **sem** `token` e sem `id`; tarefa `push-purge-devices` do `pg_cron` em
  `41 4 * * *` (UTC) chamando `private.purge_stale_push_devices(now())`. `revoke` e `grant` do
  policies.md
- [ ] T021 [P] [US3] Criar `db-tests/143_push_account_effects.test.sql`: `private.erase_account`
  apaga todos os aparelhos da conta e só os dela; com a exclusão desfeita (falha no meio), os
  aparelhos continuam (tudo ou nada, spec 003, FR-029); depois da exclusão, o envio que
  estava na fila termina `skipped` com `account_deleted` e nenhum push sai; o resumo conta só
  os aparelhos da conta; a cópia dos dados traz as quatro escolhas e os aparelhos sem `token`
  nem `id` (procurar a palavra `token` e o valor do código no texto inteiro da cópia, FR-045);
  a tarefa existe com a agenda certa; `purge_stale_push_devices` com `p_now` apaga 91 dias e
  guarda 89; a rotina de 90 dias da spec 005 apaga os envios de push junto com os avisos
  (FR-039)
- [ ] T022 [P] Ampliar `db-tests/131_account_and_closing.test.sql` (bloco da M4): a cópia com
  `notification_preferences` no lugar de `reminder_lead`; o resumo com `push_devices`
- [ ] T023 Validar e fazer o commit de M4 (`feat(db): forget push devices on account deletion and after 90 days`;
  Refs: US-062, FR-022, FR-039, FR-040, FR-045, SC-007)

### Respostas de exemplo (contrato entre banco, função e app)

- [ ] T024 Ampliar `supabase/tests/fixtures/generate.psql` (bloco da spec 006) e rodar
  `supabase/tests/fixtures/generate.sh` depois do `db reset`: `register_push_device.json`,
  `register_push_device.refusal.invalid_push_token.json`, `get_notification_preferences.json`
  (forma nova), `set_notification_preference.json`,
  `set_notification_preference.refusal.invalid_preference_key.json`,
  `get_account_deletion_summary.json` (com `push_devices`) e
  `claim_notification_deliveries.push.json` (como `service_role`, dentro da transação
  desfeita, com um aviso de lembrete e dois aparelhos de teste, códigos falsos). Commit
  `test(db): add the contract fixtures of spec 006`

**Checkpoint (frente A pronta)**: as quatro migrations e os quatro arquivos pgTAP novos, mais
os três ampliados, verdes no local (`db reset`, `test db`, `db lint`); as respostas de
exemplo geradas. Nada vai para a `main` sem T072 e T073.

---

## Phase 2: Frente B · funções do servidor (fase 2 do plano)

**Purpose**: o canal push na `dispatch-notifications` (FCM pela API HTTP v1, sem SDK) e o
Sentry nas duas functions, sem dado pessoal. Começa já, contra o contrato
([contracts/envio-push-e-sentry.md](contracts/envio-push-e-sentry.md)) e um banco falso; só
o teste de contrato espera a frente A.

**Mexe só em**: `supabase/functions/` (inclusive `deno.json` e `deno.lock`).

- [x] T025 [US6] **Espera T062** (ADR-0034 integrado ou no mesmo lote). Somar `@sentry/deno` ao
  `fn/deno.json` (versão exata, a estável mais nova que roda no Deno 2 do CI) e ao
  `fn/deno.lock`; `deno check --frozen */index.ts` verde (`build(deps): add sentry to the edge functions`;
  Refs: ADR-0034)
- [ ] T026 [US6] Criar `fn/_shared/sentry.ts` (research R12): liga só com `SENTRY_DSN`;
  `defaultIntegrations: false`, `sendDefaultPii: false`, `tracesSampleRate: 0`, `environment`
  do `SENTRY_ENVIRONMENT`, sem `release`; `reportFailure({ fn, step, code, deliveryId? })` e
  `reportException(error, { fn, step })`; `beforeSend` com a **lista branca** (`fn`, `step`,
  `code`, `deliveryId`, `deletionId`, `environment`, tipo e pilha da exceção), apagando
  `request`, `user`, `extra`, `contexts` e `breadcrumbs`; a mensagem da exceção passa pelo
  filtro que troca e-mail, números longos e textos entre aspas por `[removido]`;
  `fingerprint = [fn, step, code]`; no máximo um evento por `(fn, step, code)` em cada
  execução; `flush(2000)`. Testes em `fn/_shared/sentry_test.ts`: sem `SENTRY_DSN` nada sai e
  nada quebra; com um `fetch` falso, o evento só tem os campos da lista; uma exceção com
  e-mail e um código de aparelho na mensagem chega limpa; o segundo evento igual na mesma
  execução não sai
- [ ] T027 [P] [US1] Criar `fn/dispatch-notifications/push/fcm.ts` (research R7): lê e valida com
  `zod` o `FCM_SERVICE_ACCOUNT` (`project_id`, `client_email`, `private_key`); JWT RS256 pela
  WebCrypto com o escopo `https://www.googleapis.com/auth/firebase.messaging`; token de
  acesso guardado em memória por 55 minutos; `POST .../v1/projects/<project_id>/messages:send`
  com 10 s de espera; tradução de cada resposta na tabela do contrato (200; 404
  `UNREGISTERED`, 400 `INVALID_ARGUMENT` no `token` e 403 `SENDER_ID_MISMATCH` →
  `fcm_unregistered`; outro 400 → `fcm_invalid`; 401 ou falha do token → `fcm_auth`; 429 →
  `fcm_429`; 5xx → `fcm_5xx`; sem resposta → `timeout`). Testes em
  `fn/dispatch-notifications/push/fcm_test.ts`: os campos do JWT, assinado com uma chave de
  teste gerada no próprio teste; token guardado e renovado depois de 55 minutos (relógio
  falso); cada linha da tabela de respostas
- [ ] T028 [P] [US1] Criar `fn/dispatch-notifications/push/message.ts`: a mensagem de
  [contracts/envio-push-e-sentry.md](contracts/envio-push-e-sentry.md) a partir do item do
  `claim` e do `device_id` de cada aparelho: **só `data`** (sem bloco `notification`), `v: "1"`,
  valores em texto, campos vazios fora; `android.priority = HIGH` nos três tipos (FR-008);
  `ttl` = segundos até `expires_at`, entre 0 e 28 dias; `collapse_key` = `notification_id`.
  Testes em `fn/dispatch-notifications/push/message_test.ts`: forma exata; nenhum campo de
  serviço, profissional, endereço ou recado (Q7); `ttl` certo perto do limite; `ttl` 0 não
  monta mensagem
- [ ] T029 [US1] Em `fn/dispatch-notifications/handler.ts`, o canal push: esquema `zod` do item
  de push (`attempts`, `devices`, `push`, `timezone`); sem `FCM_SERVICE_ACCOUNT`, `skipped` com
  `not_configured` (FR-011); `ttl` 0 → `skipped` com `expired`, sem mandar; uma mensagem por
  aparelho; `forget_push_device(device_id)` para cada `fcm_unregistered`; resultado da linha:
  `sent` se algum aparelho recebeu (guarda o `name` do primeiro), `failed` com o código que
  repete se nenhum recebeu e algum repete, `failed` com o primeiro código final se todos são
  finais; o push nunca segura o e-mail do mesmo lote. Testes em
  `fn/dispatch-notifications/handler_test.ts`: um aparelho recebe e outro some; todos somem;
  um 5xx; sem segredo; `forget_push_device` chamado só para quem sumiu; o console espionado
  nunca recebe código de aparelho, texto do aviso ou e-mail
- [ ] T030 [US6] Em `fn/dispatch-notifications/handler.ts`, o Sentry: `reportFailure` na última
  tentativa (pelo `attempts` do `claim`), em código final que não é `fcm_unregistered` e em
  `fcm_auth` em qualquer tentativa; `reportException` nas exceções não esperadas; `flush`
  antes de responder. Testes no mesmo `handler_test.ts` com o `fetch` do Sentry falso: o que
  vai e o que não vai, e nada sem `SENTRY_DSN`
- [ ] T031 [P] [US6] Em `fn/account-cleanup/handler.ts`, o Sentry: `reportFailure` no passo que
  ficou `failed` (com `deletionId`) e `reportException`; `flush` antes de responder. Testes
  em `fn/account-cleanup/handler_test.ts`
- [ ] T032 [US1] **Espera T024.** Teste de contrato em `fn/dispatch-notifications/handler_test.ts`:
  o esquema do item de push aceita `supabase/tests/fixtures/rpc/claim_notification_deliveries.push.json`
  e recusa o mesmo objeto sem `devices`
- [ ] T033 Validar (`deno fmt --check && deno lint`, `deno check --frozen */index.ts`,
  `deno test --frozen --allow-env`) e fazer os commits por peça
  (`feat(functions): send push notifications through fcm`,
  `feat(functions): report function errors to sentry`; Refs: US-060, US-065, FR-006,
  FR-041 a FR-043)

**Checkpoint (frente B pronta)**: `deno test` verde com o push e o Sentry, sem nenhum segredo
no repositório; o teste de contrato passa com a resposta de exemplo da frente A.

---

## Phase 3: Frente C · app da cliente (fases 3 e 4 do plano)

**Purpose**: a feature `push`, o bootstrap, o Android, a notificação montada no celular, o
toque, a oferta, as preferências de verdade e as telas que citam canais, com testes e os
cenários E30 a E33. Começa já pelo domínio e pelas telas; o que liga o Firebase espera a
fase 0.

**Mexe só em**: `apps/cliente/` (inclusive `pubspec.yaml`, `android/`, `config/*.example.json`,
`integration_test/` e o bloco da frente no ARB, nas rotas e no DI raiz),
`packages/horelia_core/` (códigos), `tools/design/build_brand.cjs` (ícone pequeno),
`tools/e2e/` e o `pubspec.lock` da raiz.

### Base

- [ ] T034 [P] Somar a `ConflictCodes` em `packages/horelia_core/lib/src/failures/app_failure.dart`:
  `invalidPushToken` (`invalid_push_token`), `invalidPushFlavor` (`invalid_push_flavor`),
  `invalidPreferenceKey` (`invalid_preference_key`) e `invalidPreferenceValue`
  (`invalid_preference_value`), com teste em `packages/horelia_core/test/src/failures/app_failure_test.dart`
  (`feat(core): add the push and preference codes`)
- [ ] T035 [P] Criar com `tools/create_feature.sh cliente push` o esqueleto de `cliente/push/`
  ([contracts/app.md](contracts/app.md#feature-nova-push-libfeaturespush)) e o domínio em Dart
  puro: `PushPermission` (`granted`, `denied`, `notAsked`, `unsupported`), `PushMessage`
  (`notificationId`, `kind`, `deviceId`, `establishmentName`, `timezone`, `startsAt?`,
  `appointmentId?`, `askAttendance`, `localDate?`, `periodLabel?`, `expiresAt`),
  `NotificationOffer` (`never`, `laterAtSignUp`, `laterTwice`, `granted`, `deniedBySystem`),
  `OfferMoment` (`signUp`, `signIn`, `booked`), `PushTap`, e os repositórios abstratos
  `PushRepository` e `NotificationOfferRepository` com os métodos do contrato
- [ ] T036 [P] Bloco de textos da frente em `apps/cliente/lib/l10n/app_pt.arb`: os títulos e
  textos da tabela do FR-003 (lembrete com e sem "Você vem?", cancelamento, vaga), as
  palavras do dia ("hoje", "amanhã", dia da semana com a data), os nomes das categorias
  "Seus horários" e "Vagas da lista de espera", o aviso "As notificações estão desligadas no
  celular", "Abrir ajustes", as frases de canais da CLI-36, da CLI-46 e da CLI-62 por
  combinação e a linha da CLI-64 "As notificações param em todos os seus aparelhos";
  `melos run gen`; revisão com `design:ux-copy`
- [ ] T037 **Espera T061** (ADR-0033) **e T003.** Somar `firebase_core`, `firebase_messaging`
  e `flutter_local_notifications` a `apps/cliente/pubspec.yaml` (a estável mais nova de cada
  uma que roda no Flutter 3.47.9, os dois do Firebase da mesma família) e ao `pubspec.lock`;
  conferir o `minSdk` exigido contra o de `apps/cliente/android/app/build.gradle.kts`
  (`build(deps): add firebase messaging and local notifications`; Refs: ADR-0033)
- [ ] T038 [P] Quatro chaves vazias (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_PROJECT_ID`,
  `FIREBASE_MESSAGING_SENDER_ID`) em `apps/cliente/config/dev.example.json`,
  `stg.example.json` e `prod.example.json`, lidas pela configuração do app em
  `apps/cliente/lib/app/config/`; teste: qualquer uma vazia → push desligado no build
  (FR-011)
- [ ] T039 [US1] Android (research R11 e R16): em `apps/cliente/android/app/src/main/AndroidManifest.xml`,
  `POST_NOTIFICATIONS`, `firebase_messaging_auto_init_enabled = false`,
  `com.google.android.gms.permission.AD_ID` com `tools:node="remove"`, nenhuma permissão de
  alarme exato e nenhum receptor de lembrete agendado (FR-012); em
  `apps/cliente/android/app/src/main/kotlin/br/com/horelia/cliente/MainActivity.kt`, o canal
  `br.com.horelia/settings` com um método que abre `Settings.ACTION_APP_NOTIFICATION_SETTINGS`
  da Horélia; o ícone pequeno `ic_stat_horelia` (silhueta do símbolo em uma cor) gerado por
  `tools/design/build_brand.cjs` em `apps/cliente/android/app/src/main/res/drawable-*/`, sem
  redesenhar o logo; sem o plugin `google-services` no `build.gradle.kts`
- [ ] T040 **Só se T003 escolher a saída.** Em `apps/cliente/android/app/build.gradle.kts`,
  aplicar o plugin `google-services` só quando existe `src/<flavor>/google-services.json`;
  `.gitignore` confere que esses arquivos ficam fora do git; o build sem o arquivo continua
  sem push (FR-011)

### US3 · só a conta certa recebe (aparelhos)

- [ ] T041 [US3] Services em `cliente/push/data/services/`, sem regra: `FirebaseMessagingService`
  (código do aparelho, `deleteToken`, troca do código, mensagens com o app aberto),
  `LocalNotificationsService` (categorias, mostrar, `cancelAll`, toque e detalhes da
  abertura), `PushDevicesService` (`register_push_device` e `unregister_push_device` pelo
  `guardSupabase`) e `SystemSettingsService` (o canal `br.com.horelia/settings`); o
  `push.device_id` e o `push.pending_token_delete` no `shared_preferences`
- [ ] T042 [US3] `FirebasePushRepository` e `DisabledPushRepository` em `cliente/push/data/repositories/`:
  `permission()`; `requestPermission()` com uma chamada em andamento por vez; `syncDevice()`
  (com conta e permissão: código → `register_push_device` → guarda o `device_id`; sem
  permissão: `unregister_push_device` e apaga o `device_id`; código trocado pelo Firebase:
  registra o novo; `account_deleted`: apaga o `device_id`); `forgetDevice()`;
  `openSystemSettings()`; `DisabledPushRepository` responde `unsupported` e não faz nada.
  Testes com `mocktail` em
  `cliente-test/push/push_repository_test.dart`: cada caminho do `syncDevice`, troca de código,
  falha do registro mantém a permissão e tenta na próxima abertura, nenhuma chamada no
  `Disabled`
- [ ] T043 [US3] Caso de uso `SignOutAndForgetDevice` em `cliente/push/domain/use_cases/`, na
  ordem de [contracts/app.md](contracts/app.md#sair-da-conta-fr-020-research-r5) (apaga o
  `device_id`; `cancelAll`; `unregister_push_device` com até 2 s; sai do Supabase;
  `deleteToken` ou a pendência); o "Sair da conta" do perfil (`cliente/profile/ui/view_models/`)
  passa a chamá-lo; a exclusão da conta (`delete_confirmation_view_model.dart`) faz os passos
  1, 2 e 5; trocar de conta passa pelos mesmos passos. Testes em
  `cliente-test/push/sign_out_and_forget_device_test.dart` e nos ViewModels do perfil: a ordem;
  sem internet (passos 1 e 2 na hora, pendência guardada); 2 s sem resposta seguem; a
  pendência roda na próxima abertura **antes** de qualquer registro; voltar durante, toque
  duplo e controles travados no "Sair da conta" (WORKFLOW 4.5)
- [ ] T044 [US3] **Espera T037 e T003.** Bootstrap e DI: em `apps/cliente/lib/app/bootstrap.dart`,
  com as quatro chaves, `Firebase.initializeApp(options: …)`, o handler de segundo plano, as
  duas categorias com os nomes do ARB e os toques; sem elas, no iPhone ou na web,
  `DisabledPushRepository` (FR-011, FR-018); a cada abertura com conta, a pendência do
  `deleteToken` e depois `syncDevice()`; depois de entrar, `syncDevice()` (no Android 12 ou
  mais antigo e com a permissão já dada, o celular fica pronto sem oferta, FR-015).
  `cliente/push/push_di.dart` e o bloco no DI raiz (`apps/cliente/lib/app/di/injector.dart`).
  Testes do DI: cada plataforma e build escolhe a implementação certa

### US1 · receber no celular (mostrar)

- [ ] T045 [P] [US1] `PushMessageDto` (freezed) em `cliente/push/data/models/` e `PushMessageMapper`
  em `cliente/push/data/mappers/`: os valores em texto da mensagem viram a entidade; `v`
  diferente de `1` ou tipo desconhecido → descarta. Testes do mapeador com a mensagem do
  contrato
- [ ] T046 [P] [US1] `cliente/push/data/push_text.dart`: título e texto da tabela do FR-003
  pelo ARB (`lookupAppLocalizations` em pt-BR, mesmo com o celular em outro idioma); o dia em
  relação a hoje e a hora no fuso do salão, com o `Clock` injetado e o `horelia_core`
  (ADR-0016); a vaga como "sexta, 5/12, de manhã". Testes: hoje, amanhã, dia da semana com a
  data, virada da meia-noite entre a chegada e a exibição, celular noutro fuso, horário de
  verão (`America/Santiago`), "Você vem?" só com `ask_attendance`
- [ ] T047 [US1] `cliente/push/data/push_background.dart` (função de topo,
  `@pragma('vm:entry-point')`) e o `onMessage`, chamando o mesmo código: `device_id` diferente
  do guardado, ou nenhum, descarta (FR-021); `expires_at` passado descarta (FR-004); monta o
  texto; mostra com a categoria do tipo (FR-009), importância alta, identidade tirada do
  `appointment_id` nos avisos de horário e do `notification_id` na vaga (P2, research R18),
  `timeoutAfter` até o `expires_at` (P3), o ícone pequeno, a cor do token `raspberry`,
  visibilidade privada e o que o toque precisa. Testes em `cliente-test/push/push_handler_test.dart`:
  descarte por conta, sem conta e por prazo; o cancelamento troca o lembrete do mesmo horário
  e a repetição troca a primeira; a vaga não troca o lembrete; `timeoutAfter` certo; com o app
  aberto, mostra igual e o ponto do sino segue pelo sinal da spec 005 (FR-007)

### US4 · tocar abre a tela certa

- [ ] T048 [US4] Toques: `taps()` junta `getNotificationAppLaunchDetails` (lido no bootstrap
  antes da primeira rota) e o toque com o app aberto ou em segundo plano; o `PushTap` vira
  rota tipada com `from=push` no bloco da frente em `apps/cliente/lib/app/router/app_router.dart`:
  detalhe do horário (CLI-41) com `appointmentId` e saída para Agendamentos; o caminho do
  "Quero a vaga" da CLI-51 com `notificationId` e saída para Notificações (regra 15);
  `mark_notification_read` sem esperar (falha não segura a tela); `device_id` diferente →
  Início sem nada do aviso; sessão vencida → convite para entrar e volta à mesma rota, sem
  telas de login na pilha (regra 16); datas do link em UTC (FR-028); evento `push_opened`
  (`kind`). Testes de rota em `cliente-test/push/push_tap_routes_test.dart`: cada tipo; sem
  tela embaixo; aviso de outra conta; sessão vencida; horário cancelado depois do lembrete;
  horário passado; aviso apagado depois de 90 dias; vaga já preenchida → "Horário
  indisponível" (CLI-37); toque duplo abre uma tela só

### US2 · permitir as notificações

- [ ] T049 [US2] `LocalNotificationOfferRepository` (`push.offer.<conta>` no
  `shared_preferences`; a chave antiga da spec 002 é trocada e as respostas antigas não
  valem) e o caso de uso `ShouldOfferNotifications(moment)` (research R9): Android 13 ou mais
  novo, Firebase no build, canal push ligado, permissão `notAsked`; em `signUp` e `signIn`
  só com o fluxo de entrada aberto sem tela embaixo (`entryHasCaller` falso) e o estado
  `never`; em `booked`, `never` ou `laterAtSignUp`; "Agora não" em `signUp` e `signIn` grava
  `laterAtSignUp`, em `booked` grava `laterTwice`. Testes em
  `cliente-test/push/should_offer_notifications_test.dart`: cada linha da Q2 e da P1, fluxo
  aberto sobre outra tela, Android 12, permissão já dada (por outra conta), iPhone e web,
  canal desligado, build sem Firebase, `deniedBySystem` nunca oferece de novo
- [ ] T050 [US2] CLI-06 em `cliente/permissions/` (`permission_view.dart`,
  `permission_view_model.dart`, `notifications_ask.dart`): "Ativar notificações" chama
  `requestPermission`, trava a tela até a resposta (`PopScope`, botão desligado) e faz um
  pedido só; "Agora não" grava o estado sem chamar o sistema (FR-014); negado → `deniedBySystem`;
  permitido → `syncDevice()`; `PermissionKind.notifications` delega ao `PushRepository`. Em
  `apps/cliente/lib/app/router/entry_flow.dart` e nas rotas, a CLI-06 no fim do fluxo de
  entrada de uma conta antiga quando `ShouldOfferNotifications(signIn)` diz sim (P1), como já
  acontece no cadastro. Evento `notification_permission_answered` (`moment` `sign_up` ou
  `sign_in`, `answer`). `bloc_test` em todos os estados e widget tests: voltar durante, toque
  duplo, controles, falha do registro (a permissão fica, nota ¹ da tabela 4.5), fonte 2,0,
  leitor de tela, área de toque 48
- [ ] T051 [US2] CLI-35 em `cliente/booking/ui/views/booking_done_view.dart` (e o ViewModel dele):
  a oferta segue `ShouldOfferNotifications(booked)`, com o mesmo componente da CLI-06; evento
  com `moment` `booked`. Widget tests com e sem oferta, depois de "Agora não" no cadastro e
  depois de negar no Android

### US5 · preferências de verdade

- [ ] T052 [US5] Em `cliente/notifications/domain/entities/notification_preferences.dart`,
  ficam `reminderLead`, `waitlist`, `push` e `email` (padrão `true`, Q3); saem
  `careReminders`, `marketing` e `whatsapp` (research R8); DTO e mapeador acompanham;
  `NotificationsRepository.savePreferences` vira `setPreference(key, value)` chamando
  `set_notification_preference` (a antecedência continua por `save_notification_preferences`);
  `DemoNotificationsRepository` acompanha; caso de uso `GetActiveChannels` em
  `cliente/push/domain/use_cases/` (lista sempre; push se ligado pela Horélia, nas
  preferências e com a permissão deste celular; e-mail se ligado pela Horélia e nas
  preferências). Testes do repositório (cada chave, recusas, `account_deleted`) e do caso de
  uso (cada combinação)
- [ ] T053 [US5] ViewModel da CLI-62 (`notification_preferences_view_model.dart` e o estado):
  carrega preferências, canais e permissão; cada chave salva sozinha, travada enquanto salva,
  uma mudança só por toque duplo, volta ao valor anterior com o aviso de erro do DS-06 se
  falhar (FR-034); permissão `denied` → aviso e "Abrir ajustes"; relê a permissão ao voltar
  ao primeiro plano (FR-016); convidada → convite e recarga depois de entrar (regra 16);
  carregando e erro com "Tentar de novo"; evento `push_preference_changed` (`key`, `value`).
  `bloc_test` em todos os estados
- [ ] T054 [US5] View da CLI-62 (`notification_preferences_view.dart`): "Confirmações e
  lembretes" com o cadeado, a antecedência, "Vagas da lista de espera", "Notificação do app"
  só no Android com o canal ligado e o Firebase no build, "E-mail" só com o e-mail ligado, a
  frase do silêncio; somem WhatsApp, "Hora de voltar" e "Novidades e ofertas" (Q5, FR-030).
  Widget tests: com e sem push, com e sem e-mail, permissão negada, volta dos ajustes,
  carregando (esqueleto), erro, convidada, aberta por link sozinha (saída, regra 15), fonte
  2,0, leitor de tela e área de toque 48
- [ ] T055 [P] [US5] CLI-36 e CLI-46: o texto dos canais vem de `GetActiveChannels`
  (`cliente/notifications/ui/channels_text.dart`, `cliente/booking/ui/views/waitlist_view.dart`,
  `cliente/notifications/ui/views/reminder_lead_view.dart`), com as frases do ARB por
  combinação (FR-037). Widget tests de cada combinação
- [ ] T056 [P] [US3] CLI-64 (`cliente/profile/ui/views/delete_account_view.dart` e o DTO do
  resumo): a linha "As notificações param em todos os seus aparelhos" quando
  `push_devices > 0`. Widget tests com zero e com aparelhos

### Contrato e ponta a ponta

- [ ] T057 **Espera T024.** Somar ao `apps/cliente/test/contract/rpc_fixtures_test.dart` as
  respostas novas (`register_push_device`, as duas de `set_notification_preference`,
  `get_notification_preferences` na forma nova, `get_account_deletion_summary`), lidas pelos
  DTOs e mapeadores de verdade
- [ ] T058 [US3] **Espera a frente A no banco local da frente** (rebase na `main` depois de T071,
  ou a branch da A trazida pelo orquestrador). Em `tools/e2e/bridge.dart`, só para a pilha
  local: um comando que lê `platform`, `app_flavor` e `last_seen_at` de `push_devices` de uma
  conta de teste (nunca o `token`) e um que entrega ao handler do app uma mensagem montada
  pelo teste
- [ ] T059 **Espera T058.** Cenários Patrol em `apps/cliente/integration_test/push/`:
  `e30_permission_sign_up_test.dart` (conta nova, CLI-06, permitir, aparelho registrado),
  `e31_permission_later_test.dart` ("Agora não", oferta no primeiro "Horário marcado", negar,
  nenhuma oferta depois; conta antiga com os dados do app limpos vê a oferta logo depois de
  entrar, P1), `e32_tap_closed_app_test.dart` (com o app fechado, o lembrete abre o detalhe e
  a vaga abre o "Quero a vaga") e `e33_switch_account_test.dart` (sair, entrar com outra conta:
  o aparelho muda de conta e a mensagem da primeira é descartada); somar a
  `tools/e2e/run.sh` e ao `apps/cliente/integration_test/README.md`
- [ ] T060 Validar (`melos run gen`, `melos analyze`, `melos run format:check`,
  `melos run test:coverage`; `flutter build apk --flavor stg` sem as chaves do Firebase abre
  e roda sem push) e fazer os commits por peça (`feat(cliente): ...`; Refs dos US e FR de
  cada uma)

**Checkpoint (frente C pronta)**: a feature `push`, as telas e os textos com testes verdes e
cobertura de 80%; o app sem as chaves roda como hoje; E30 a E33 escritos (rodam na fase 5).

---

## Phase 4: Frente D · documentos e CI (fase 5 do plano, parte de documentos)

**Purpose**: os ADRs das dependências novas, onde vai cada chave, o canal push no
`supabase/README.md`, a arquitetura e a checagem do manifesto no CI. Começa já; os ADRs são
as primeiras tarefas porque as frentes B e C esperam por eles para somar os pacotes.

**Mexe só em**: `docs/architecture/adr/`, `docs/architecture/ARCHITECTURE.md`,
`docs/engineering/chaves-e-segredos.md`, `supabase/README.md`, `tools/quality/` e
`.github/workflows/main.yml`. `CLAUDE.md`, `docs/engineering/WORKFLOW.md`,
`docs/product/decisions.md`, `docs/ROADMAP.md` e os `tasks.md` são do orquestrador: a frente
manda o texto pronto no relatório (T070).

- [x] T061 [P] Escrever `docs/architecture/adr/0033-push-android-firebase.md` a partir do
  rascunho do [research.md](research.md#rascunho-do-adr-0033-push-no-android-pelo-firebase-mostrado-pelo-app),
  com status "aceito" (plano aprovado em 01/12/2026), o resultado da prova da fase 0 (T003;
  se ainda não saiu, o ADR entra com a decisão do R1 e a saída descrita, e ganha a nota do
  resultado depois), a bandeja do research R18 (P2 e P3) e os três pacotes do app
  (`docs(adr): add adr-0033 for android push through firebase`)
- [x] T062 [P] Escrever `docs/architecture/adr/0034-sentry-nas-edge-functions.md` a partir do
  rascunho do research, com status "aceito" (`docs(adr): add adr-0034 for sentry in edge functions`)
- [x] T063 [P] Nota em `docs/architecture/adr/0023-*.md` apontando para o ADR-0033: dois apps
  agora (`dev` e `stg`, Q8), valores no `config/<flavor>.json`, sem o plugin do Gradle (R1 ou
  a saída de T003)
- [x] T064 [P] Atualizar `docs/engineering/chaves-e-segredos.md`: a linha do Firebase vira os
  quatro valores no `config/<flavor>.json` e as quatro variáveis do Environment `staging`, com
  o `google-services.json` fora do git (no gerenciador de senhas do dono); `FCM_SERVICE_ACCOUNT`,
  `SENTRY_DSN` e `SENTRY_ENVIRONMENT` nos segredos das Edge Functions; o token do CI com "Edge
  Functions: Read-write"; o segredo do arquivo do `stg` só se T003 escolher a saída
- [x] T065 [P] Atualizar `supabase/README.md`: ligar e desligar o canal push
  (`private.set_notification_channel('push', true|false)`), conferir aparelhos e envios pelo
  SQL Editor sem ler o `token` (as consultas do quickstart, 7.5), e rodar a
  `dispatch-notifications` local com o `.env.local` fora do git
- [x] T066 [P] Atualizar `docs/architecture/ARCHITECTURE.md`, seção 8 e modelo de dados: push no
  Android como canal ligado da fila de avisos (mensagem só de dados, mostrada pelo app),
  `push_devices` sem `establishment_id` e sem acesso direto, Sentry nas functions
- [x] T067 [P] Criar `tools/quality/check_android_permissions.sh` (research R16, SC-008): lê o
  manifesto final do build `stg` (o que o Gradle junta em `apps/cliente/build/app/intermediates/merged_manifests/`),
  compara com uma lista do que pode haver (as permissões de hoje, a localização da spec 004,
  `POST_NOTIFICATIONS` e as permissões normais que o Firebase soma) e falha em
  `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `com.google.android.gms.permission.AD_ID` ou
  qualquer permissão fora da lista. Teste com dois manifestos de exemplo em
  `tools/quality/fixtures/` (um que passa, um com `AD_ID` e alarme exato que falha). A lista
  final é conferida contra o build real depois de T039 integrado
- [x] T068 Em `.github/workflows/main.yml`: as quatro variáveis `FIREBASE_*` do Environment
  `staging` entram no `config/stg.json` (vazias quando faltam, e o APK sai sem push); depois do
  `flutter build apk --flavor stg`, roda `tools/quality/check_android_permissions.sh`; ações
  fixadas pelo hash (ADR-0022) (`ci(ci): add the firebase values and the manifest check to the stg build`)
- [ ] T069 **Só se T003 escolher a saída.** Em `.github/workflows/main.yml`, montar
  `apps/cliente/android/app/src/stg/google-services.json` a partir do segredo do Environment
  `staging` (o nome fica no `chaves-e-segredos.md`, T064); sem o segredo, o build segue sem
  push
- [ ] T070 Texto pronto para o orquestrador aplicar nos arquivos dele (no relatório da frente):
  `CLAUDE.md` (seção 2, estado; seção 3, `flutter_local_notifications` ao lado do FCM e Sentry
  nas functions; seção 5, a checagem do manifesto e os cenários E30 a E33; seção 12, a
  checagem no `main.yml`); `docs/engineering/WORKFLOW.md` 5.1 (a checagem no build `stg`);
  `docs/product/decisions.md` 6.1 e 6.2 (Q2 "no máximo duas", P1 a P4); `docs/ROADMAP.md`
  (EP-07, silêncio fixo nesta fatia); a nota na spec 002 (campos sem uso de
  `NotificationPreferences`); a nota no contrato de avisos da spec 005 (push vira canal de
  verdade, códigos `fcm_*`); e o pedido de ajuste da prancha CLI-06 (exemplo sem o serviço)

**Checkpoint (frente D pronta)**: ADR-0033 e ADR-0034 aceitos; chaves, README e arquitetura
em dia; a checagem do manifesto no CI com teste; o texto dos arquivos do orquestrador
entregue.

---

## Phase 5: Integração, segurança, nuvem e celular (fases 5 e 6 do plano)

**Purpose**: levar as frentes para a `main` numa ordem segura, revisar a segurança antes do
banco ir para a nuvem e provar no celular com o dono. Tarefas do orquestrador e do dono.

- [ ] T071 Orquestrador: integrar uma frente por vez, com a verificação completa local antes de
  cada push (WORKFLOW 2.7): primeiro T061 a T063 (os ADRs, para os pacotes de B e C), depois B
  e C (sem a frente A, nada muda na nuvem além das functions e do app: o canal começa
  desligado e sem `FCM_SERVICE_ACCOUNT` nada sai), depois o resto de D. A frente A fica na
  branch dela até T072 e T073. Antes da A chegar à `main`, o B e o C testam contra a branch da
  A trazida pelo orquestrador
- [ ] T072 **Revisão de segurança independente** (uma frente nova, só de leitura, sem ver as
  conclusões das frentes): `/security-review` e `anthropic-skills:supabase-security` sobre as
  migrations M1 a M4, as functions e o que o app guarda e manda: `push_devices` sem política e
  sem GRANT, o `token` saindo só para a `service_role`, `search_path` e `revoke` em cada
  função, a recusa `account_deleted`, a lista branca do Sentry, nenhum dado pessoal no push, o
  manifesto. Cada achado volta para a frente dona do arquivo e é corrigido antes de T073
- [ ] T073 **Espera o dono.** O orquestrador manda ao dono o resumo da frente A e da revisão
  T072 e espera o "pode enviar": o push da frente A na `main` aplica as migrations na nuvem, e
  migration aplicada não se edita
- [ ] T074 Depois do push na `main`: CI verde, com as migrations aplicadas e as functions
  publicadas (publicar as functions espera o token do dono, T004); conferir pelos logs do
  `main.yml`
- [ ] T075 Orquestrador: rodar o `e2e.yml` (E30 a E33 e a regressão E1 a E25) contra a pilha
  local do runner
- [ ] T076 **Espera o dono** (T004 completo). Instalar o `stg` pelo link do CI, entrar e permitir;
  conferir o aparelho no SQL Editor (quickstart, 7.5, passos 1 e 2); ligar o canal:
  `select private.set_notification_channel('push', true);`
- [ ] T077 **Espera o dono.** Roteiro de 12 passos no celular (quickstart, seção 5), em dois
  aparelhos de marcas diferentes, anotando o tempo de cada notificação (SC-001) e do toque com
  o app fechado (SC-004); o que falhar volta como tarefa nova
- [ ] T078 **Espera o dono.** Teste do Sentry (quickstart, 7.6): o problema
  `dispatch-notifications · push · fcm_auth` aparece em até 5 minutos, sem dado pessoal
  (SC-006); o segredo certo volta
- [ ] T079 Orquestrador: aplicar o texto de T070 nos arquivos dele, marcar as tarefas feitas
  neste arquivo e atualizar o `docs/engineering/ORQUESTRADOR.md`
- [ ] T080 Quatro semanas depois de o beta abrir: medir o SC-005 (eventos
  `notification_permission_answered`) e conferir por amostra que os eventos do Sentry não
  trazem dado pessoal (SC-006); revisar a meta de 60% com o dono

**Checkpoint**: push ligado na nuvem, provado no celular com o dono, e o Sentry das functions
recebendo erros sem dado pessoal.

---

## Frentes de implementação

As quatro frentes correm ao mesmo tempo, cada uma na sua branch e worktree, sem arquivo em
comum (WORKFLOW 2.7). O orquestrador integra na ordem de T071.

| Frente | Tarefas | Mexe em | Precisa antes de começar | Pronta quando |
|---|---|---|---|---|
| **A · banco** | T005 a T024 | `supabase/migrations/`, `supabase/tests/database/`, `supabase/tests/fixtures/` | nada (spec 005 já na `main`) | M1 a M4 com pgTAP verdes no local (`db reset`, `test db`, `db lint`), respostas de exemplo geradas; fica na branch até T072 e T073 |
| **B · funções** | T025 a T033 | `supabase/functions/` | nada para começar; T062 para o pacote do Sentry (T025); T024 para o teste de contrato (T032) | `deno fmt`, `lint`, `check` e `test` verdes, com o push e o Sentry; nenhum segredo no repositório |
| **C · app da cliente** | T034 a T060 | `apps/cliente/`, `packages/horelia_core/`, `tools/design/build_brand.cjs`, `tools/e2e/`, `pubspec.lock` | nada para o domínio, os textos e as telas; T061 e T003 para os pacotes e o bootstrap (T037, T044); T024 para o contrato (T057); a frente A no banco local para o E2E (T058, T059) | análise, formato e testes com 80% verdes; build sem as chaves roda como hoje; E30 a E33 escritos |
| **D · documentos e CI** | T061 a T070 | `docs/architecture/`, `docs/engineering/chaves-e-segredos.md`, `supabase/README.md`, `tools/quality/`, `.github/workflows/main.yml` | nada; T039 integrado para conferir a lista do manifesto contra o build real (T067) | ADRs aceitos; documentos em dia; checagem do manifesto com teste e no `main.yml`; texto de T070 entregue |

A fase 0 (T001 a T004) e a fase 5 (T071 a T080) são do orquestrador e do dono.

## O que precisa do dono, e quando

1. **Antes da prova no celular** (T001): criar o projeto do Firebase com o app `dev`, pôr os
   quatro valores no `config/dev.json` dele, baixar a chave de envio para um arquivo fora do
   repositório e ligar o celular no cabo. A prova (T002) roda no computador dele, com o
   celular. As frentes A, B e D não esperam isso.
2. **Antes da nuvem** (T004): o app `stg` e as quatro variáveis no GitHub, a chave de envio
   nos segredos do Supabase, o projeto do Sentry das funções e o token do CI que publica as
   functions.
3. **Para o banco ir para a nuvem** (T073): o "pode enviar", depois de ler o resumo da frente
   A e da revisão de segurança independente (T072).
4. **Para ligar o push** (T076): instalar o `stg`, conferir o aparelho e ligar o canal com um
   comando.
5. **Roteiro no celular** (T077) e **teste do Sentry** (T078): com o dono, nos aparelhos dele.
6. **Depois de quatro semanas de beta** (T080): rever a meta de 60% de notificações
   permitidas.

## Onde cada história fica pronta

| História | Banco | Funções | App | Fase 5 | Teste independente |
|---|---|---|---|---|---|
| US1 (US-060) receber | T013 a T019 | T027 a T029, T032 | T039, T045 a T047 | T076, T077 | `142`; `deno test`; roteiro, passos 2, 4, 5, 11 |
| US2 (US-061) permitir | | | T049 a T051 | T075, T077 | E30, E31; roteiro, passos 1, 7, 12 |
| US3 (US-062) conta certa | T005 a T009, T020 a T023 | T029 | T041 a T044, T056, T058, T059 | T075, T077 | `140`, `143`; E33; roteiro, passos 8, 9, 10 |
| US4 (US-063) tocar | | | T048 | T075, T077 | E32; roteiro, passo 3 |
| US5 (US-064) preferências | T010 a T012, T018 | | T052 a T055 | T077 | `141`, `142`; roteiro, passo 6 |
| US6 (US-065) Sentry | | T025, T026, T030, T031 | | T078 | `deno test`; quickstart 7.6 |

---

## Dependencies & Execution Order

### Entre fases e frentes

- **Fase 0**: T001 espera o dono; T002 espera T001; T003 espera T002; T004 espera o dono
  e só trava a fase 5.
- **Frente A** começa já. M1 → M2 → M3 → M4, nessa ordem (M3 lê aparelhos e preferências;
  M4 lê aparelhos e a forma nova das preferências); T024 depois de M4.
- **Frente B** começa já. T025 espera T062; T029 e T030 mexem no mesmo `handler.ts` e não são
  paralelas entre si; T032 espera T024.
- **Frente C** começa já por T034 a T036, T038, T045, T046, T049, T052 a T056 (domínio,
  textos e telas, com o repositório de demonstração ou falsos). T037 espera T061 e T003;
  T044 espera T037; T047 e T048 esperam T044 para rodar no aparelho (os testes com falsos
  não esperam); T057 espera T024; T058 e T059 esperam a frente A no banco local.
- **Frente D** começa já; T061 e T062 primeiro. T067 confere a lista contra o build real
  depois de T039 integrado; T068 depois de T067.
- **Fase 5**: T071 integra D (ADRs) → B → C → resto de D; T072 depois das frentes A, B e C
  prontas; T073 depois de T072; T074 depois do push da A; T075 depois de T074; T076 a T078
  depois de T074 e de T004; T079 no fim; T080 quatro semanas depois de o beta abrir.

### Dentro de cada migration

- A migration e o pgTAP dela entram no mesmo commit; os testes [P] podem ser escritos ao
  mesmo tempo que o SQL, mas o commit espera todos.
- As tarefas de uma mesma migration (por exemplo T013 a T016) mexem no mesmo arquivo: não são
  paralelas entre si.

## Parallel Opportunities

- No começo, quatro frentes ao mesmo tempo: A (T005), B (T026 a T028), C (T034 a T036, T038,
  T045, T046, T049, T052) e D (T061 a T067).
- Na frente A, os testes [P] de cada migration ao lado do SQL.
- Na frente B, T027 e T028 juntos; T031 ao lado de T029 e T030.
- Na frente C, T045 e T046 juntos; T055 e T056 juntos.
- Na frente D, T061 a T067 juntos.

## Parallel Example: começo da spec

```bash
# Frente A (branch feat/006-banco):
Task: "T005 T006 M1 push_devices", "T007 140_push_devices", "T008 000_foundation"

# Frente B (branch feat/006-funcoes):
Task: "T026 _shared/sentry.ts", "T027 push/fcm.ts", "T028 push/message.ts"

# Frente C (branch feat/006-app-cliente):
Task: "T034 ConflictCodes", "T035 domínio push", "T036 ARB", "T046 push_text.dart"

# Frente D (branch docs/006-docs-ci):
Task: "T061 ADR-0033", "T062 ADR-0034", "T064 chaves-e-segredos", "T067 check_android_permissions.sh"
```

---

## Implementation Strategy

### Primeira entrega: o lembrete no celular do dono

1. Fase 0: a prova do Firebase ligado pelo Dart no celular do dono.
2. Frentes A, B, C e D ao mesmo tempo.
3. T071 a T074: as frentes na `main`, o banco na nuvem depois do "pode enviar".
4. T076: o canal ligado; o roteiro, passo 2 (o lembrete com o app fechado). **Parar e
   validar** com o dono.

### Depois

5. T077 e T078: o roteiro inteiro em dois aparelhos e o teste do Sentry.
6. T079: documentos do orquestrador; T080: a medição no beta.

O canal push começa desligado: até T076, nada muda para ninguém, mesmo com tudo na `main`.

---

## Casos da WORKFLOW 4.5 por ação

"tarefa" = onde o teste está; "n/a" = não se aplica (motivo nas notas do
[research.md](research.md#casos-de-borda-de-fluxo-workflow-45-por-ação)).

| Ação (tela) | Voltar durante | Toque duplo | Controles | Falha | Trocar escolha | Por link | Parâmetro ruim | Convidada | Disputa | Fuso |
|---|---|---|---|---|---|---|---|---|---|---|
| "Ativar notificações" (CLI-06) | T050 | T050 | T050 | T050¹ | n/a² | n/a³ | n/a³ | n/a⁴ | n/a⁵ | n/a⁶ |
| chave da CLI-62 | T053 | T053 | T053 | T053 | n/a² | T054 | n/a⁷ | T053, T054 | n/a⁵ | n/a⁶ |
| "Abrir ajustes" (CLI-62) | n/a⁸ | T053 | n/a⁸ | T053 | n/a² | T054 | n/a⁷ | T054 | n/a⁵ | n/a⁶ |
| tocar na notificação | n/a⁸ | T048 | n/a⁸ | T048 | n/a² | T048, T059 | T048 | T048 | T048⁹ | T046, T017 |
| sair da conta (perfil) | T043 | T043 | T043 | T043 | n/a² | n/a³ | n/a³ | n/a⁴ | n/a⁵ | n/a⁶ |

A antecedência do lembrete ("Trocar uma escolha anterior" da spec) já tem o teste da spec
005 e não muda.

## Cobertura dos requisitos

Cada FR e cada SC da spec tem pelo menos uma tarefa.

| Requisito | Tarefas |
|---|---|
| FR-001 | T014, T029, T077 |
| FR-002 | T013, T014, T017 |
| FR-003 | T013, T028, T036, T046 |
| FR-004 | T013, T015, T028, T029, T047 |
| FR-005 | T015, T017 |
| FR-006 | T016, T027, T029, T030 |
| FR-007 | T047 |
| FR-008 | T028 |
| FR-009 | T036, T044, T047 |
| FR-010 | T014, T015, T042, T049, T076 |
| FR-011 | T029, T038, T044, T060, T068 |
| FR-012 | T039, T067, T068 |
| FR-013 | T049, T050, T051 |
| FR-014 | T050 |
| FR-015 | T044, T049 |
| FR-016 | T039, T053, T054 |
| FR-017 | T050 |
| FR-018 | T042, T044, T049 |
| FR-019 | T006, T007, T042 |
| FR-020 | T043, T059 |
| FR-021 | T047, T059 |
| FR-022 | T006, T020, T021, T029, T042 |
| FR-023 | T005, T007 |
| FR-024 | T006, T007 |
| FR-025 | T048 |
| FR-026 | T048 |
| FR-027 | T048 |
| FR-028 | T013, T046, T048 |
| FR-029 | T010, T052 |
| FR-030 | T054 |
| FR-031 | T010, T011, T052 |
| FR-032 | T014, T017, T018 |
| FR-033 | T014, T017 |
| FR-034 | T010, T011, T053 |
| FR-035 | T015, T017 |
| FR-036 | T014, T017, T054 |
| FR-037 | T052, T055 |
| FR-038 | T053, T054 |
| FR-039 | T021 |
| FR-040 | T020, T021, T022, T043, T056 |
| FR-041 | T026, T030, T031 |
| FR-042 | T026 |
| FR-043 | T026 |
| FR-044 | T048, T050, T051, T053 |
| FR-045 | T020, T021, T026, T029, T072 |
| FR-046 | T005, T007, T011 |
| SC-001 | T077, T080 |
| SC-002 | T017, T021, T043, T047, T059, T077 |
| SC-003 | T011, T017, T077 |
| SC-004 | T048, T077 |
| SC-005 | T050, T051, T080 |
| SC-006 | T026, T078, T080 |
| SC-007 | T021, T029, T077 |
| SC-008 | T039, T067, T068 |

## Achados do analyze

Saída do `/speckit-analyze` sobre spec, plano, contratos e tarefas (01/12/2026). O que cabia
dentro de `specs/006-push-e-preferencias/` já foi corrigido; o resto vai ao orquestrador.
Cobertura: os 46 FR e os 8 SC têm pelo menos uma tarefa; toda tarefa serve a uma história, a
uma regra da constitution ou a um portão do dono; nenhum conflito com a constitution
(princípios I a IX conferidos contra as tarefas); nenhum marcador pendente.

| ID | Gravidade | Onde | Achado | Como ficou | O que muda fora daqui |
|---|---|---|---|---|---|
| F1 | média | `data-model.md` (conferências do `claim`) | o research R15 diz que o canal desligado no meio do caminho recusa o que está na fila (`not_configured`), mas a tabela das conferências não tinha a linha | linha acrescentada no data-model; T015 confere no banco (regra no banco, constitution II) | nenhum |
| F2 | baixa | spec, casos de borda | "Conta excluída durante o envio" dizia que o envio termina com "sem aparelho"; o `claim` confere a conta antes e devolve `account_deleted` | texto da spec corrigido, sem mudar regra | nenhum |
| F3 | baixa | plano, Summary | "5 funções novas": são 9 (4 para a API e 5 internas) | número corrigido no plano | nenhum |
| F4 | média | spec, FR-020 e caso "Sair sem internet", contra o research R5 | a spec pede que o servidor esqueça o aparelho "assim que houver internet, antes de qualquer outra conta registrar o mesmo aparelho"; no R5, quem sai sem internet não tem mais sessão para desregistrar depois: o `deleteToken` pendente mata o código antes de qualquer registro, e a linha velha só some no primeiro envio (`fcm_unregistered`) ou na tarefa dos 90 dias. Para a cliente o efeito é o mesmo (nada aparece, SC-002) | T043 testa o comportamento do R5; T029 esquece o aparelho no primeiro envio; T021 prova a tarefa dos 90 dias | **em aberto**: o orquestrador aceita a leitura do R5 (e ajusta o texto da FR-020) ou pede uma tarefa a mais |
| F5 | baixa | P1 e o fluxo de entrada aberto sobre outra tela | a P1 diz "logo depois de entrar"; o fluxo de entrada aberto sobre outra tela (regra 16) não mostra telas de permissão (decisão "Conta criada no meio do caminho", `entry_flow.dart`) | as tarefas seguem a regra que já existe: nesse caso a oferta espera o "Horário marcado" (spec FR-013 e US-061, cenário 10; research R9; T049, T050) | confirmar com o dono, se o orquestrador achar preciso |
| F6 | baixa | P1, "Agora não" logo depois de entrar | nada dizia se esse "Agora não" vale como o do cadastro | vale como o do cadastro: no máximo duas ofertas por conta em cada celular, como a Q2 (spec FR-013; research R9; T049) | idem F5 |
| F7 | baixa | plano, "Ordem de entrega", fase 0 | os códigos novos do `horelia_core` e os ADRs estão na fase 0 do plano | os códigos ficam na frente C (T034) e os ADRs na frente D (T061, T062), com B e C esperando os ADRs para somar os pacotes (T025, T037), para cada pasta ter uma frente só | nenhum |
| F8 | baixa | P2 e P3 | as respostas só mudam a bandeja do celular; nenhum documento dizia como | research R18 novo (identidade do horário e `timeoutAfter`), contrato do app e ADR-0033 (T061); T047 testa | nenhum |
| F9 | baixa | `docs/engineering/WORKFLOW.md` 2.7 | `specs/**/tasks.md` é arquivo do orquestrador | escrito pela frente F11 a pedido do orquestrador | nenhum |
| F10 | info | spec, FR-040 e regra 12 da seção 7 | a regra 12 fala em `private.erase_account`; o plano usa um trigger em `profiles` | T020 exige o trigger na mesma transação do `erase_account`, e T021 prova chamando o `erase_account` (não um `update` solto) | nenhum |

Não conferido nesta passada: nada foi rodado (só documentos). As APIs do
`flutter_local_notifications` (`tag`, `timeoutAfter`, `getNotificationAppLaunchDetails`) e o
caminho do manifesto final do Gradle são conferidos na implementação (T047, T048, T067).
