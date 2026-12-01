# Implementation Plan: Notificações no celular Android e preferências de verdade

**Branch**: `006-push-e-preferencias` (sem branch do Spec Kit: trunk-based) | **Date**: 01/12/2026 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/006-push-e-preferencias/spec.md` (aprovada pelo
dono em 01/12/2026)

**Status**: aprovado pelo dono em 01/12/2026 ("plano 006 aprovado, como recomendado"). As
quatro perguntas (P1 a P4) ficaram na opção A; o registro está em
[Respostas do dono](#respostas-do-dono-01122026), e a spec já traz os requisitos que elas
mudam (FR-004, FR-013, FR-044 e "Fora do escopo").

## Resumo para o dono

- **O celular toca de verdade.** O lembrete, o cancelamento pelo salão e a vaga da lista de
  espera chegam no Android com o app fechado, na mesma hora em que hoje entram na lista do
  app. Nenhuma regra nova de quando cada aviso sai: é um canal a mais da fila da spec 005.
- **Texto curto, como você escolheu.** "Lembrete: amanhã às 9:00 no Studio Bela Flor". O
  serviço só aparece quando ela abre o app. O próprio celular escreve "hoje" ou "amanhã" na
  hora em que a notificação aparece, para nunca errar o dia.
- **Só a conta certa recebe.** Cada notificação leva um número do aparelho; o celular só
  mostra se o número for o da conta logada. Sair da conta para tudo na hora, mesmo sem
  internet, e limpa a bandeja.
- **As preferências passam a valer** em todos os aparelhos: vagas da lista de espera,
  notificação do app e e-mail. Lembretes não desligam.
- **Os erros das funções do servidor chegam ao Sentry**, agrupados e sem dado pessoal.
- **O que muda no código:** 4 migrations, 1 tabela nova (os aparelhos), 3 colunas nas
  preferências, 1 função do servidor ampliada (sem função nova), uma parte nova no app da
  cliente e 4 pacotes novos (3 no app, 1 nas funções), cada um com ADR.
- **Seu trabalho fora do código:** criar o projeto no Firebase com os apps `dev` e `stg`,
  guardar a chave de envio no Supabase, criar o projeto do Sentry das funções e trocar o
  token do CI que não publica funções (passo a passo na seção
  [O que o dono faz fora do código](#o-que-o-dono-faz-fora-do-código)).
- **Tamanho:** cerca de 2,5 a 3 semanas, em fases. As quatro perguntas foram respondidas
  com a recomendação: oferta logo depois de entrar num celular novo, cancelamento no lugar do
  lembrete, notificação que some quando o horário começa e nenhum botão de teste.

## Summary

Requisito principal: levar os avisos da spec 005 ao celular Android pelo Firebase Cloud
Messaging, com a permissão nos momentos da Q2, os aparelhos ligados a uma conta por vez, o
toque que abre a tela certa, as preferências da CLI-62 valendo no servidor e o Sentry nas
Edge Functions.

Abordagem técnica (decisões em [research.md](research.md)):

- **Banco decide** (constitution II, ADR-0030): 1 tabela nova (`push_devices`), 3 colunas
  em `profile_notification_preferences`, 9 funções novas (4 para a API e 5 internas) e 6
  recriadas, 1 tarefa diária do
  `pg_cron`, em **4 migrations** depois de `20261126121200` ([data-model.md](data-model.md)).
- **Envio** pela `dispatch-notifications` que já existe: API HTTP v1 do FCM, sem SDK, com
  JWT assinado pela WebCrypto; mensagens só de dados
  ([contracts/envio-push-e-sentry.md](contracts/envio-push-e-sentry.md)).
- **App da cliente**: feature nova `push`, o Firebase ligado pelo Dart com valores do
  `config/<flavor>.json`, a notificação montada e mostrada pelo próprio app
  (`flutter_local_notifications`), rotas tipadas para o toque e as telas CLI-06, CLI-35,
  CLI-36, CLI-46, CLI-62 e CLI-64 ajustadas, sem redesenho ([contracts/app.md](contracts/app.md)).
- **Sentry nas functions** com `@sentry/deno`, lista branca de campos e agrupamento por
  função, passo e código.

## Technical Context

**Language/Version**: SQL e PL/pgSQL no Postgres 17 do Supabase; TypeScript no Deno 2
(Edge Functions); Dart 3 e Flutter 3.47.9 (`.fvmrc`) no `apps/cliente`; Kotlin só no
`MainActivity.kt` (abrir os ajustes).

**Primary Dependencies**: Supabase (Postgres, Auth, Edge Functions, `pg_cron`, `pg_net`,
Vault), já em uso; novas: `firebase_core`, `firebase_messaging`,
`flutter_local_notifications` (ADR-0033) e `@sentry/deno` (ADR-0034). Nenhum serviço novo
além do Firebase, já escolhido no ADR-0023.

**Storage**: `public.push_devices` (nova), `public.profile_notification_preferences`
(ampliada), `public.notification_deliveries` (canal `push`); no celular, o `device_id` e o
estado da oferta no `shared_preferences`.

**Testing**: pgTAP (`140` a `143` e ampliações de `000`, `128` e `131`), `deno test`, `test` +
`mocktail`, `bloc_test`, `flutter_test`, Patrol (E30 a E33) e o roteiro em celular de
verdade.

**Target Platform**: Android 8 ou mais novo (o `minSdk` atual), flavors `dev` e `stg`; o
iPhone e a prévia web seguem sem push (FR-018); o projeto único do Supabase (ADR-0021).

**Project Type**: app móvel + backend gerenciado.

**Performance Goals**: 95% das notificações até 2 minutos depois da hora prevista (SC-001);
toque abre a tela em até 3 s com o app fechado (SC-004); erro de teste no Sentry em até
5 minutos (SC-006).

**Constraints**: a regra fica no banco; o código do aparelho nunca sai do banco a não ser
para a `service_role`; nenhum dado pessoal em log, Sentry ou análise de uso; o push leva só
o mínimo da Q7; o app só com a chave publicável; build sem Firebase roda normalmente; o
Claude nunca aplica migration nem publica function na nuvem.

**Scale/Scope**: volume do beta (25 salões, 1.500 agendamentos por mês, uns 3 avisos por
agendamento); 4 migrations, 4 arquivos pgTAP novos e 3 ampliados; 1 function ampliada e 1
módulo compartilhado; 1 feature nova e 6 telas tocadas no app.

Nada ficou como NEEDS CLARIFICATION: as decisões técnicas estão em
[Decisões técnicas tomadas](#decisões-técnicas-tomadas) e as de produto viraram as perguntas
P1 a P4, respondidas pelo dono em 01/12/2026.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano cumpre | Situação |
|---|---|---|
| I. Isolamento | As tabelas novas e ampliadas são da conta, sem `establishment_id` (FR-046). `push_devices` nasce com RLS ligada, sem política e sem GRANT na mesma migration; o pgTAP prova que uma conta não lê nem muda os aparelhos e as preferências de outra e que nenhum papel da API lê o código ([policies.md](contracts/policies.md)). | ok |
| II. Regra crítica no banco | Quais avisos vão por push, as preferências, o prazo e a conferência antes de mandar são decididos no banco (`deliver_notification`, `claim_notification_deliveries`). A função só envia; o app só mostra o que chegou para a conta logada. | ok |
| III. Teste junto | Cada migration com o seu pgTAP no mesmo commit; `deno test` para o envio e o Sentry; ViewModel, widget e E2E no app; casos do WORKFLOW 4.5 por ação ([research.md](research.md#casos-de-borda-de-fluxo-workflow-45-por-ação)). | ok |
| IV. Spec antes do código | Spec e plano aprovados em 01/12/2026; as lacunas de produto (P1 a P4) foram respondidas e entraram na spec; as diferenças com outros documentos estão listadas. | ok |
| V. Dinheiro, tempo e idioma | Instantes em UTC no banco e no push (FR-028); dia e hora no fuso do salão, montados no celular com o fuso do salão, nunca o do aparelho; textos no ARB; código em inglês. | ok |
| VI. Experiência completa e acessível | Telas sem redesenho; estados de carregando, erro e convidada na CLI-62; aviso do DS-06 para "desligadas no celular"; fonte 2,0 e leitor de tela nos testes de widget; área de toque 48. | ok |
| VII. Segurança e privacidade | Nenhum segredo no app (os valores do Firebase são públicos por natureza); chave de envio só nos segredos das functions; código do aparelho fora de log, Sentry, análise e cópia dos dados; push sem serviço, profissional ou recado; exclusão apaga os aparelhos na mesma transação; `/security-review` e `supabase-security` antes da `main`. | ok |
| VIII. Mudança controlada | 4 migrations versionadas; ADR-0033 e ADR-0034; o canal `push` começa desligado e o dono liga depois da prova no celular. | ok |
| IX. Simplicidade | Nenhuma função nova no servidor (canal novo na que existe); envio sem SDK; ajustes do Android sem pacote; campos sem uso das preferências saem; uma linha de envio por aviso, não por aparelho. | ok |

Reavaliado depois do desenho: continua tudo ok. Nada a justificar em Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/006-push-e-preferencias/
├── spec.md
├── plan.md                    # este arquivo
├── research.md                # decisões R1 a R18, casos de borda, dependências e rascunhos dos ADRs 0033 e 0034
├── data-model.md              # tabela, colunas, envios, conferências, tarefa e exclusão
├── quickstart.md              # como provar no banco, nas functions, no app, no celular e na nuvem
├── contracts/
│   ├── rpc-push.md            # funções do banco e códigos de recusa
│   ├── envio-push-e-sentry.md # FCM na dispatch-notifications e o Sentry das functions
│   ├── policies.md            # RLS, GRANT e o que o pgTAP prova
│   └── app.md                 # feature push, telas tocadas, Android e testes do app
├── checklists/
│   └── requirements.md
└── tasks.md                   # /speckit-tasks, com as fases, as frentes e a cobertura
```

### Source Code (repository root)

```text
supabase/
├── migrations/                        # 4 migrations, na ordem abaixo
├── functions/
│   ├── _shared/sentry.ts              # novo
│   ├── dispatch-notifications/push/   # novo: fcm.ts (token e envio), message.ts
│   ├── dispatch-notifications/        # handler.ts com o canal push e o Sentry
│   └── account-cleanup/               # handler.ts com o Sentry
└── tests/database/
    ├── 140_push_devices.test.sql ... 143_push_account_effects.test.sql
    └── 000_foundation, 128_notifications, 131_account_and_closing   # ampliados

apps/cliente/
├── lib/features/push/                 # nova (contracts/app.md)
├── lib/features/notifications/        # preferências de verdade, CLI-62
├── lib/features/permissions/          # CLI-06 delega ao push
├── lib/features/profile/              # sair da conta pelo caso de uso novo
├── lib/app/                           # bootstrap, router (toque), DI
├── lib/l10n/                          # textos da Q7, categorias, aviso
├── android/app/src/main/              # manifesto, MainActivity.kt, ícone pequeno
├── config/*.example.json              # quatro chaves do Firebase
└── integration_test/                  # E30 a E33

packages/horelia_core/                 # códigos de recusa novos
tools/quality/check_android_permissions.sh   # novo (SC-008)
tools/design/build_brand.cjs           # gera o ícone pequeno da notificação
.github/workflows/main.yml             # quatro variáveis do Firebase no config/stg.json; checagem do manifesto
```

**Structure Decision**: o push fica dentro do `apps/cliente` (só ele usa); o banco em
`supabase/`, como o `CLAUDE.md`, seção 4. Os arquivos pgTAP seguem a faixa 140 a 149.

## Desenho em uma página

| Peça | Para que serve | Quem lê | Como se escreve |
|---|---|---|---|
| `push_devices` | cada celular que recebe push | só a `service_role` (pelo pegar) | `register_push_device`, `unregister_push_device`, `forget_push_device`, exclusão, tarefa dos 90 dias |
| `profile_notification_preferences` | antecedência e as três chaves novas | a própria conta | `save_notification_preferences`, `set_notification_preference` |
| `notification_deliveries` (canal `push`) | cada envio por push, sem código nem texto | ninguém pela API | `deliver_notification`, `claim`, `finish` |

```mermaid
sequenceDiagram
  autonumber
  participant App as App da cliente
  participant DB as Banco
  participant EF as dispatch-notifications
  participant G as Firebase
  App->>DB: register_push_device(código) ao entrar e a cada abertura
  DB-->>App: device_id (guardado no celular)
  Note over DB: aviso vence (spec 005): entregue na lista, envio push queued se tipo, canal e preferências permitem
  DB->>EF: pg_net (tarefa do minuto)
  EF->>DB: claim (confere conta, preferência, horário, prazo)
  DB-->>EF: aparelhos e dados curtos
  EF->>G: uma mensagem de dados por aparelho
  G-->>App: mensagem (app fechado ou aberto)
  App->>App: device_id igual? prazo ok? monta "Lembrete: amanhã às 9:00 no …" e mostra
  EF->>DB: finish (sent ou failed) e forget dos aparelhos que sumiram
```

## Ordem das migrations

Depois de `20261126121200_fill_availability_in_public_reads`. Cada migration é um commit
próprio (`feat(db): ...`), com o seu teste no mesmo commit.

| # | Arquivo | Conteúdo | Teste | Cobre | Depende de |
|---|---|---|---|---|---|
| 1 | `20261201120000_add_push_devices.sql` | `push_devices` com RLS (sem política e sem GRANT); `register_push_device`, `unregister_push_device` (`authenticated`); `forget_push_device` (`service_role`); `private.purge_stale_push_devices` | `140`, `000` | FR-019, FR-022 a FR-024, FR-046 | 003 (`assert_profile_active`) |
| 2 | `20261201120100_extend_notification_preferences.sql` | três colunas com os padrões da Q3; `private.notification_preferences_of`; `get_notification_preferences` recriada; `set_notification_preference` | `141` | FR-029 a FR-033 | 005 M4 e M6 |
| 3 | `20261201120200_add_push_deliveries.sql` | `private.push_kinds`, `private.push_data`; `deliver_notification`, `claim_notification_deliveries` e `finish_notification_delivery` recriadas (tipo, canal, preferências, `no_device`, conferências, `attempts`, códigos `fcm_*`) | `142`, `128` | FR-001 a FR-006, FR-010, FR-032, FR-033, FR-035 | 1, 2; 005 M8 |
| 4 | `20261201120300_add_push_account_effects_and_jobs.sql` | trigger `profiles_erase_push_devices`; `get_account_deletion_summary` e `private.export_agenda_data` recriadas; tarefa `push-purge-devices` | `143`, `131` | FR-022, FR-039, FR-040, FR-045 | 1, 2; 003; 005 M12 |

Regras de toda migration, conferidas pelas guardas de `000_foundation`: RLS na mesma
migration, `revoke` de `public` e `anon` e `grant` explícito em cada função, `search_path = ''`
nas `security definer`, nenhum `insert`, `update` ou `delete` direto para os papéis da API.

## Como as migrations e a function chegam à nuvem

Igual às specs 003 e 005:

1. Tudo escrito e testado no banco local (Docker com `dockerd` na sessão do Claude; sem
   Docker, a prova fica com o CI, e isso é avisado).
2. A frente trabalha na branch dela; o orquestrador leva para a `main` só com a cadeia
   inteira verde no local, porque todo push na `main` aplica migrations na nuvem.
3. No push, o `checks.yml` roda pgTAP, lint e `deno test`; o `main.yml` aplica as migrations
   e publica as functions com as credenciais do Environment `staging` (depois do token
   trocado pelo dono, passo 4 da lista abaixo).
4. Sem `FCM_SERVICE_ACCOUNT` e com o canal desligado, nada muda para ninguém: a lista do app
   e o e-mail seguem como hoje.

## Testes

Detalhe por nível em [research.md](research.md#r17-testes); casos do WORKFLOW 4.5 por ação
em [research.md](research.md#casos-de-borda-de-fluxo-workflow-45-por-ação).

| Nível | O que prova |
|---|---|
| pgTAP | aparelhos (registrar, mover, limite, desregistrar só o próprio, acesso de cada papel); preferências (padrões, uma chave por vez, isolamento); envios (cada combinação de tipo, canal e preferência, `no_device`, cada conferência, códigos finais, dados curtos sem serviço nem recado, `expires_at` com horário de verão); exclusão, resumo e cópia; tarefa dos 90 dias |
| function | mensagem só de dados com `ttl` e sem campo proibido; token de acesso e renovação; cada resposta do FCM com vários aparelhos; Sentry com lista branca e sem DSN |
| unitário | oferta (Q2 e P1), sair da conta (ordem e sem internet), canais ativos, texto curto (hoje, amanhã, dia da semana, meia-noite, fuso do celular diferente do salão), descarte por conta e por prazo |
| ViewModel e widget | CLI-06, CLI-35, CLI-62 (cada chave em cada estado, permissão negada, volta dos ajustes, convidada, erro, fonte 2,0, leitor de tela), CLI-64 |
| E2E | E30 a E33 ([quickstart.md](quickstart.md#6-ponta-a-ponta)) |
| celular de verdade | o roteiro de 12 passos em dois aparelhos ([quickstart.md](quickstart.md#5-no-celular-android)) |
| CI | checagem das permissões do manifesto final (SC-008) |

Cobertura mínima de 80% em `domain` e `ui` e nas regras do banco.

## Ordem de entrega

| Fase | Entrega | Depende de | Estimativa |
|---|---|---|---|
| 0 | ADR-0033 e ADR-0034 dos rascunhos; prova curta do Firebase ligado só pelo Dart num celular (R1); códigos novos no `horelia_core` | plano aprovado (01/12/2026); projeto no Firebase (passo 2 do dono) | 1 dia |
| 1 | migrations 1 a 4 com pgTAP | fase 0 | 2 a 3 dias |
| 2 | `dispatch-notifications` com o push e o Sentry; Sentry no `account-cleanup`; `deno test` | fase 1 | 2 dias |
| 3 | app: feature `push`, bootstrap, manifesto, ícone, handler, sair da conta, toque | fase 1 | 3 a 4 dias; **primeira entrega usável: lembrete no celular do dono** |
| 4 | telas CLI-06, CLI-35, CLI-36, CLI-46, CLI-62 e CLI-64; textos; testes de ViewModel e widget | fase 3 | 2 dias |
| 5 | E2E E30 a E33, checagem do manifesto no CI, revisão de segurança (`/security-review` e `supabase-security`), documentos | fases 1 a 4 | 2 dias |
| 6 | roteiro no celular com o dono e o canal ligado na nuvem | fase 5; passos 1 a 4 do dono | 1 dia, com você |

## Decisões técnicas tomadas

Decididas pelo plano, sem pergunta ao dono (o porquê e as alternativas em
[research.md](research.md)).

1. **Firebase ligado pelo Dart** com quatro valores do `config/<flavor>.json`, sem o plugin
   `google-services` do Gradle; o `google-services.json` fica fora do git, só como fonte dos
   valores (R1). Saída, se a prova da fase 0 falhar: o plugin aplicado só quando o arquivo
   existe.
2. **Mensagens só de dados**, montadas e mostradas pelo próprio app com o
   `flutter_local_notifications` (R2).
3. **Texto curto montado no celular** a partir de dados do banco, para o "hoje" e o "amanhã"
   ficarem certos na hora em que aparece; textos no ARB (R3).
4. **Aparelhos em `public.push_devices`**, sem política nem GRANT; esquecer é apagar; limite
   de 10 por conta (R4).
5. **O `device_id` vai no push** e o celular só mostra se for o da conta logada; sair da
   conta apaga o `device_id` na hora, limpa a bandeja, desregistra com até 2 s de espera e
   apaga o código no Firebase (ou deixa pendente para a próxima abertura) (R5).
   Na bandeja, os avisos de horário usam a identidade do horário (`appointment_id`), para o
   cancelamento tomar o lugar do lembrete (P2), e toda notificação some sozinha no
   `expires_at` (`timeoutAfter`, P3); a de vaga usa a identidade do aviso.
6. **Uma linha de envio por aviso**, para todos os aparelhos da conta; `sent` se um recebeu;
   sem aparelho, o envio já nasce `skipped` com `no_device`; o banco confere conta,
   preferência, situação do horário, vaga e prazo antes de devolver (R6).
7. **FCM pela API HTTP v1, sem SDK**, com JWT RS256 pela WebCrypto e token guardado 55 min;
   `ttl` até o início do horário; prioridade alta; a repetição não duplica na tela (R7).
8. **Preferências em três colunas**, uma chave por chamada (`set_notification_preference`);
   `careReminders`, `marketing` e `whatsapp` saem da entidade do app (R8).
9. **Estado da oferta no celular**, por conta; respostas antigas da spec 002 descartadas;
   três momentos (cadastro, logo depois de entrar numa conta antiga e "Horário marcado"),
   no máximo duas ofertas por conta em cada celular (R9, Q2 e P1).
10. **Toque por rotas tipadas** com `from=push`; com o app fechado, pelo
    `getNotificationAppLaunchDetails` (R10).
11. **Ajustes do Android por um canal de plataforma** de um método, sem pacote (R11).
12. **Sentry nas functions com `@sentry/deno`**, lista branca de campos, agrupamento por
    função, passo e código, `flush` antes de responder, projeto próprio
    ("horelia-functions") (R12).
13. **Aparelho esquecido** depois de 90 dias sem abrir o app (tarefa diária) e na hora em
    que o Firebase diz que não existe (R13).
14. **Exclusão** por um trigger próprio em `profiles`, com resumo e cópia recriados (R14).
15. **Canal `push` começa desligado** e o app esconde a oferta e a chave enquanto o canal
    estiver desligado ou o build não tiver Firebase (R15).
16. **Manifesto vigiado no CI**: só `POST_NOTIFICATIONS` como permissão nova, sem `AD_ID` e
    sem alarme exato (R16).
17. **A vaga expira no fim do dia dela** no fuso do salão (`expires_at`); dentro do dia, uma
    vaga que já foi preenchida mostra "Horário indisponível" no toque (CLI-37).

## O que o dono faz fora do código

Nenhuma chave entra no plano, no repositório nem no chat. O passo a passo com cada clique
está no [quickstart.md](quickstart.md#7-na-nuvem-passo-a-passo-do-dono); aqui, a lista.

1. ~~Aprovar este plano e responder P1 a P4~~: feito em 01/12/2026, com as recomendações.
2. **Projeto no Firebase** "horelia-staging", sem Google Analytics, com dois apps Android:
   `br.com.horelia.cliente.dev` e `br.com.horelia.cliente.stg`. Baixar o
   `google-services.json` de cada um, guardar fora do repositório, copiar os quatro valores
   para o `config/dev.json` e o `config/stg.json`, e criar as quatro variáveis do `stg` no
   Environment `staging` do GitHub (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`,
   `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`).
3. **Chave de envio**: gerar a chave privada da conta de serviço no Firebase, colar o JSON
   inteiro no segredo `FCM_SERVICE_ACCOUNT` das Edge Functions do Supabase e apagar o
   arquivo baixado.
4. **Token do CI**: trocar o `SUPABASE_ACCESS_TOKEN` do Environment `staging` por um com
   "Edge Functions: Read-write". Hoje a etapa que publica as functions falha, e sem ela
   nenhum push sai da nuvem.
5. **Sentry das funções**: criar o projeto "horelia-functions" (Deno), guardar o DSN em
   `SENTRY_DSN` e `staging` em `SENTRY_ENVIRONMENT` nos segredos das Edge Functions, e criar
   um alerta por e-mail.
6. **Primeira prova e ligar o canal**: instalar o `stg`, entrar, permitir, conferir o
   aparelho no SQL Editor e rodar `select private.set_notification_channel('push', true);`.
   Depois, o teste do Sentry (quickstart, 7.6).
7. **Celulares de teste**: o seu, com Android 13 ou mais novo, e, se der, um com Android 12
   ou mais antigo de outra marca, para o roteiro de 12 passos.
8. **Quando o app for para a loja**: declarar no formulário de segurança de dados do Google
   Play o identificador do aparelho para notificações.

## Respostas do dono (01/12/2026)

O dono respondeu "plano 006 aprovado, como recomendado": as quatro ficaram na opção **A**.
O texto de cada pergunta fica abaixo como registro; o que vale está na linha **Decidido**.

**P1. Celular novo, conta antiga.**
A Lívia troca de celular. Instala a Horélia no aparelho novo e entra na conta dela, que já
tem um horário marcado para sábado. Pela regra de hoje, o convite "Nunca perca um horário"
só aparece no cadastro de uma conta nova ou depois de marcar um horário. Então, no celular
novo, o lembrete de sábado não toca, a não ser que ela vá sozinha nas preferências.

- **A.** Mostrar o convite uma vez, logo depois de entrar, num celular que ainda não
  respondeu.
- **B.** Deixar como está: o convite só volta no próximo "Horário marcado".

Recomendo: **A**, porque quem troca de celular quase sempre já tem horário marcado, e o
lembrete é o que evita a falta. Custo: quase nenhum (a mesma tela, num momento a mais).

**Decidido: A.** A CLI-06 aparece uma vez logo depois de entrar pelo Entrar numa conta antiga,
num celular que ainda não respondeu para essa conta; "Agora não" ali vale como o do cadastro
(mais uma oferta, no primeiro "Horário marcado"). Quem entra no meio de outra tela (regra 16)
segue a regra da conta criada no meio do caminho: a oferta espera o "Horário marcado"
(spec, FR-013; US-061, cenário 10).

**P2. Lembrete e cancelamento do mesmo horário.**
Ontem à noite a Lívia recebeu o lembrete do horário de hoje às 9:00. Hoje cedo o salão
cancelou esse horário. Na bandeja do celular podem ficar as duas notificações, uma em cima da
outra ("Lembrete…" e "Horário cancelado…"), ou só a última.

- **A.** O aviso de cancelamento toma o lugar do lembrete daquele horário.
- **B.** As duas ficam na bandeja.

Recomendo: **A**, para ela não ler o lembrete antigo e ir ao salão à toa. Custo: nenhum.

**Decidido: A** (spec, FR-004; US-060, cenário 11).

**P3. Notificação de um horário que já passou.**
A Lívia não tocou no lembrete das 9:00. Já são 15:00, o horário passou e a notificação
continua na bandeja do celular.

- **A.** A notificação some sozinha quando o horário começa (a de vaga, quando o dia dela
  acaba). O aviso continua na lista do app.
- **B.** Fica na bandeja até ela tirar.

Recomendo: **A**, porque depois do início ela não serve para mais nada e só confunde.
Custo: nenhum.

**Decidido: A** (spec, FR-004; US-060, cenário 12).

**P4. Botão "Enviar uma notificação de teste".**
A Lívia ligou as notificações, mas não tem certeza se estão funcionando. Na tela de
preferências, ela poderia tocar em "Enviar uma notificação de teste" e ver uma chegar na
hora.

- **A.** Sem botão nesta fatia. Você confere o envio pelo roteiro de teste.
- **B.** Botão de teste na tela de preferências.

Recomendo: **A**, porque a tela aprovada não tem esse botão e o roteiro já prova o envio.
Custo de B: meio dia, um texto novo e um ajuste na prancha.

**Decidido: A** (spec, "Fora do escopo").

## Contradições e ajustes

Pontos em que o plano segue a decisão mais nova; quem ajusta os documentos é o
orquestrador, depois da aprovação.

| Documento | O que diz | O que o plano faz |
|---|---|---|
| ADR-0023 | Firebase com três apps Android e o `google-services.json` por flavor | dois apps agora (Q8); valores no `config/<flavor>.json`, sem o plugin do Gradle (R1); ADR-0033 atualiza |
| `docs/engineering/chaves-e-segredos.md` (linha do Firebase) | arquivos por flavor, no CI como segredo do Environment | quatro variáveis do Environment `staging`; `FCM_SERVICE_ACCOUNT`, `SENTRY_DSN` e `SENTRY_ENVIRONMENT` nos segredos das functions |
| `CLAUDE.md`, seção 3 (Push) | "Firebase Cloud Messaging (só push)" | sem mudança; soma `flutter_local_notifications` para mostrar (ADR-0033) |
| spec 005, `contracts/avisos-e-tarefas.md` | push "`skipped` com `not_configured`" | o push vira canal de verdade; `claim` devolve `attempts`, aparelhos e dados curtos; códigos `fcm_*` |
| spec 002 (`NotificationPreferences`) | campos de "Hora de voltar", novidades e WhatsApp | saem da entidade (R8); voltam com as specs deles |
| spec 006, FR-013 | a oferta só no cadastro e no "Horário marcado" | com a P1 em A, soma "logo depois de entrar num celular que ainda não respondeu"; a spec já tem a linha (FR-013, 01/12/2026) |
| `decisions.md`, 6.1 "Pedido de notificações" | "uma vez" | "no máximo duas" (Q2); com a P1, também logo depois de entrar num celular novo (P1 a P4 entram no `decisions.md` pelo orquestrador) |
| `docs/architecture/ARCHITECTURE.md`, seção 8 | canais dos avisos | push no Android como canal 4 ligado; Sentry nas functions |
| `docs/engineering/WORKFLOW.md`, 5.1 | job Flutter sem checagem de manifesto | soma `tools/quality/check_android_permissions.sh` no build `stg` |

## Documentos a atualizar na implementação

Não fazem parte deste plano, mas mudam com ele (princípio IV):

- ADR-0033 e ADR-0034 a partir dos rascunhos do [research.md](research.md); nota no ADR-0023
  apontando para o ADR-0033.
- `docs/engineering/chaves-e-segredos.md`: as chaves do Firebase, os segredos das functions e
  onde guardar os `google-services.json`.
- `supabase/README.md`: ligar e desligar o canal push, conferir aparelhos e envios.
- `apps/cliente/integration_test/README.md`: cenários E30 a E33.
- Pedidos ao orquestrador (arquivos dele): `CLAUDE.md` (seções 2 e 5),
  `docs/ROADMAP.md`, `docs/product/decisions.md`, `docs/architecture/ARCHITECTURE.md`, a nota
  na spec 002, o ajuste do contrato de avisos da spec 005 e a prancha CLI-06 (exemplo de
  notificação sem o serviço).

## Rastreio dos requisitos

| Requisitos | Onde |
|---|---|
| FR-001, FR-002 | migration 3 (`deliver_notification`, `push_kinds`); `dispatch-notifications` |
| FR-003 | migration 3 (`push_data`); app (`push_text.dart`, ARB) |
| FR-004, FR-005 | migration 3 (conferências do `claim`, `expires_at`); `ttl` na função; descarte no app; `timeoutAfter` e identidade do horário na bandeja (P2, P3) |
| FR-006 | migration 3 (`finish`, `attempts`); `dispatch-notifications` (códigos `fcm_*`) |
| FR-007 a FR-009 | app (handler, `onMessage`, categorias, prioridade alta na mensagem) |
| FR-010, FR-011 | canal em `private.notification_channels`; `DisabledPushRepository`; `config/<flavor>.json` |
| FR-012 | manifesto; checagem do CI |
| FR-013 a FR-018 | `ShouldOfferNotifications`; CLI-06, CLI-35, CLI-62; canal de ajustes |
| FR-019 a FR-024 | migration 1; `SignOutAndForgetDevice`; descarte pelo `device_id`; tarefa dos 90 dias (migration 4) |
| FR-025 a FR-028 | rotas tipadas com `from=push`; telas da spec 005 |
| FR-029 a FR-038 | migration 2; migration 3 (preferências no envio); CLI-62, CLI-36, CLI-46; `GetActiveChannels` |
| FR-039 | rotina de 90 dias da spec 005 (sem mudança); tarefa dos aparelhos (migration 4) |
| FR-040 | migration 4; CLI-64 |
| FR-041 a FR-043 | `_shared/sentry.ts`; `dispatch-notifications`; `account-cleanup` |
| FR-044 | eventos do app (`contracts/app.md`, Medição) |
| FR-045, FR-046 | migrations 1 e 4; `140`, `143`; lista branca do Sentry |
| SC-001, SC-004 | roteiro no celular; registro de envios no beta |
| SC-002 | `142`, `143`, testes do descarte; passo 8 do roteiro |
| SC-003 | `141`, `142`; passo 6 do roteiro |
| SC-005 | evento `notification_permission_answered` |
| SC-006 | quickstart 7.6; `deno test` da lista branca |
| SC-007 | `143`; passo 10 do roteiro |
| SC-008 | checagem do manifesto no CI |

## Complexity Tracking

Nenhuma violação da constitution a justificar.
