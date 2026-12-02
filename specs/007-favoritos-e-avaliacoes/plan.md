# Implementation Plan: Favoritos e avaliações de verdade

**Branch**: `007-favoritos-e-avaliacoes` (sem branch do Spec Kit: trunk-based) | **Date**: 01/12/2026 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/007-favoritos-e-avaliacoes/spec.md` (aprovada pelo
dono em 01/12/2026, as 8 respostas na opção A)

**Status**: aprovado pelo dono em 01/12/2026, "como recomendado": as três perguntas (P1 a P3)
ficaram na opção A. O registro está no fim, em [Respostas do dono ao plano](#respostas-do-dono-ao-plano-01122026),
e as tarefas em [tasks.md](tasks.md).

## Resumo para o dono

- **O coração passa a guardar de verdade.** O lugar favoritado fica na conta, aparece no
  celular e na web, e o coração concorda nas quatro telas. Tocar duas vezes vale o último
  toque; sem internet, o coração volta e avisa.
- **Avaliar só quem foi atendida, em até 30 dias.** O botão "Avaliar" aparece em Anteriores
  quando o salão conclui o atendimento (ou o sistema conclui sozinho). A avaliação aparece na
  hora, com "Juliana M.", e a nova visita substitui a anterior.
- **A nota do salão é de verdade e justa.** Só aparece a partir de 3 avaliações. "Melhor
  avaliados" passa a ordenar pela nota, e a relevância ganha um pouco de peso da nota, sem
  afundar salão novo. Plano pago nunca muda nada disso.
- **O salão responde pelo Horélia Negócios** (dona e gerência) e pode pedir análise. Você
  decide pela linha de comando, como já faz com as fotos do salão.
- **"Como foi?"** chega umas duas horas depois do fim, na lista do app, por e-mail e, com o
  push da spec 006 ligado, no celular. Uma chave nova nas preferências desliga o celular e o
  e-mail.
- **O pedido de nota no Google Play** só depois de 4 ou 5 estrelas, no máximo a cada 3 meses
  por conta.
- **O que muda no código:** 8 migrations, 8 tabelas novas (todas fechadas, só funções leem e
  escrevem), 2 tipos de aviso novos, 2 funções do servidor ampliadas (nenhuma nova), uma
  feature nova em cada app e 2 pacotes novos no app da cliente (fotos e quadro da loja), com o
  ADR-0035.
- **Seu trabalho fora do código:** três pranchas (NGW-05 e os ajustes da CLI-44 e da CLI-24),
  o texto das regras de conteúdo, quem analisa os pedidos e o app no teste interno do Play.
  Nenhuma chave nova.
- **Tamanho:** cerca de 3 semanas, em fases. As três perguntas foram respondidas em 01/12/2026
  (todas na opção A): a linha "Nota" nos filtros, o "Como foi?" só depois de concluído e a
  avaliação que volta ao ar quando a falta é corrigida.

## Summary

Requisito principal: favoritos guardados na conta e avaliações de atendimentos concluídos
(nota do lugar, destaques, texto e até 3 fotos), com a nota no perfil, nos cartões e na
busca, a resposta do salão no Negócios, o pedido de análise decidido pelo admin, o aviso "Como
foi?" e o pedido de avaliação na loja.

Abordagem técnica (decisões em [research.md](research.md)):

- **Banco decide** (constitution II): 8 tabelas novas sem GRANT para os papéis da API, lidas e
  escritas só por funções `security definer`; elegibilidade, prazo, substituição, nota e a
  correção para "faltou" no banco; **8 migrations** depois de `20261201120300` (última da spec
  006) ([data-model.md](data-model.md)).
- **Fotos** sobem do celular para o bucket público `review-media` com nome sorteado, em duas
  versões; o banco confere os arquivos no envio; a fila de limpeza sai pela `account-cleanup`
  que já existe.
- **Avisos** na fila da spec 005 e no push da spec 006, sem regra nova de entrega
  ([contracts/avisos.md](contracts/avisos.md)).
- **App da cliente**: feature nova `reviews`, `favorites` de verdade e as telas CLI-13, 24, 40,
  44, 50, 51, 62 e 64 ajustadas, sem redesenho; **Horélia Negócios**: feature nova `reviews`
  com a NGW-05 ([contracts/app.md](contracts/app.md)).

## Technical Context

**Language/Version**: SQL e PL/pgSQL no Postgres 17 do Supabase; TypeScript no Deno 2 (Edge
Functions); Dart 3 e Flutter 3.47.9 (`.fvmrc`) em `apps/cliente` e `apps/negocios`.

**Primary Dependencies**: Supabase (Postgres, Auth, Storage, Edge Functions, `pg_cron`,
`pg_net`), já em uso; novas no app da cliente: `image_picker` e `in_app_review`, mais o `image`
que já está no workspace (ADR-0035, rascunho no [research.md](research.md#dependências-novas-e-o-rascunho-do-adr-0035)).
Nenhuma nas functions e no Negócios.

**Storage**: tabelas `favorites`, `reviews`, `review_photos`, `review_photo_authorizations`,
`establishment_ratings`, `review_replies`, `review_reports`, `store_review_prompts` e a fila
`private.review_media_purges`; buckets `review-media` (público, nome sorteado) e `review-held`
(privado); uma coluna nova em `profile_notification_preferences`.

**Testing**: pgTAP (`150` a `159` e ampliações de `000`, `070`, `093`, `128` e `131`), respostas
de exemplo em `supabase/tests/fixtures/rpc`, um cenário novo de concorrência, `deno test`,
`test` + `mocktail`, `bloc_test`, `flutter_test`, Patrol (E40 a E43) e o Negócios no Chrome
(E44).

**Target Platform**: Android (flavors `dev` e `stg`) e a prévia web do app da cliente;
Horélia Negócios na web (ADR-0013, ADR-0031); o projeto único do Supabase (ADR-0021).

**Project Type**: dois apps Flutter + backend gerenciado.

**Performance Goals**: avaliação publicada, tirada do ar ou devolvida no perfil e na nota em
até 1 minuto (SC-006, por leitura nova); avaliar só com nota e destaques em até 30 s (SC-005);
página de 20 avaliações; versão pequena da foto em menos de 1 s num Android de entrada.

**Constraints**: regra no banco; nenhuma leitura pública traz o id da autora; foto só com a
declaração; cor do salão só em detalhes; o app só com a chave publicável; nenhum dado pessoal
em log, Sentry ou análise de uso; o Claude nunca aplica migration nem publica function na
nuvem.

**Scale/Scope**: volume do beta (25 salões, 1.500 agendamentos por mês, algumas centenas de
avaliações por mês, fotos no plano gratuito do Storage); 8 migrations, 10 arquivos pgTAP novos
e 5 ampliados; 2 functions ampliadas; 2 features novas e 1 de verdade; 9 telas tocadas na
cliente e 1 nova no Negócios.

Nada ficou como NEEDS CLARIFICATION: as decisões técnicas estão em [research.md](research.md),
e as três lacunas de produto (P1 a P3) foram respondidas pelo dono em 01/12/2026.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano cumpre | Situação |
|---|---|---|
| I. Isolamento | Toda tabela de negócio nova tem `establishment_id` com FK composta; favoritos e o pedido da loja são da conta, sem `establishment_id` (FR-040). Tudo sem GRANT para a API; o salão só lê pelas funções que conferem o papel; id de outro salão responde `not_found`. pgTAP de isolamento em `150`, `154`, `156`, `157` e no `070` ampliado ([policies.md](contracts/policies.md)). | ok |
| II. Regra crítica no banco | Quem avalia e até quando, uma por atendimento e uma no ar por salão, substituição, nota, correção para "faltou", quem responde, quem pede análise, o convite e o pedido da loja: tudo em funções e gatilhos do banco. O app mostra o `state` e o `can_review` que o banco devolve (regra 17). | ok |
| III. Teste junto | Cada migration com o seu pgTAP no mesmo commit; respostas de exemplo para os mappers; `deno test` dos dois passos; ViewModel, widget e E2E nos dois apps; os casos do WORKFLOW 4.5 por ação ([research.md](research.md#casos-de-borda-de-fluxo-workflow-45-por-ação)). | ok |
| IV. Spec antes do código | Spec aprovada em 01/12/2026; plano aprovado em 01/12/2026 com P1 a P3 na opção A; as diferenças com outros documentos estão listadas. | ok |
| V. Dinheiro, tempo e idioma | Instantes em UTC; prazo para avaliar e data da avaliação no fuso do salão, com o relógio de teste e o horário de verão no pgTAP; textos no ARB; código em inglês. | ok |
| VI. Experiência completa e acessível | Telas da spec 002 sem redesenho; carregando, vazio e erro em todas; estrelas com o nome da nota, destaques com estado, fotos com descrição; fonte 2,0; toque de 48; regras 13 a 17 em cada ação. | ok |
| VII. Segurança e privacidade | Leitura pública sem o id da autora e sem e-mail ou celular; nome congelado "Juliana M."; endereço da foto sem id; declaração guardada sem mudança; exclusão tira o nome e as fotos na mesma transação e os arquivos em até 24 h; eventos sem texto; `/security-review` e `supabase-security` antes da `main`. | ok |
| VIII. Mudança controlada | 8 migrations versionadas; ADR-0035 para os pacotes; assinatura nova da busca com padrão para o app antigo; nenhuma mudança na regra de entrega da fila. | ok |
| IX. Simplicidade | Nenhuma function nova (dois passos nas que existem); sem sinal ao vivo; sem painel de admin; recontagem simples da nota; nenhuma coluna para o que a resposta 7 deixou para depois. | ok |

Reavaliado depois do desenho: continua tudo ok. Nada a justificar em Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/007-favoritos-e-avaliacoes/
├── spec.md
├── plan.md                       # este arquivo
├── research.md                   # decisões R1 a R18, casos de borda, dependências e o rascunho do ADR-0035
├── data-model.md                 # tabelas, tipos, gatilhos, buckets, tarefas e exclusão
├── quickstart.md                 # como provar no banco, nas functions, no app, no celular e na nuvem
├── contracts/
│   ├── rpc-cliente.md            # funções para o app da cliente e códigos de recusa
│   ├── rpc-salao-e-admin.md      # funções para o Negócios, o admin e a limpeza de fotos
│   ├── avisos.md                 # "Como foi?" e "O salão respondeu" na fila e no push
│   ├── policies.md               # RLS, GRANT, Storage e o que o pgTAP prova
│   └── app.md                    # features, telas, textos, medição e testes dos dois apps
└── tasks.md                      # /speckit-tasks (plano aprovado em 01/12/2026)
```

### Source Code (repository root)

```text
supabase/
├── migrations/                         # 8 migrations, na ordem abaixo
├── functions/
│   ├── account-cleanup/                # handler.ts: passo das fotos das avaliações
│   └── dispatch-notifications/
│       └── templates/review_invitation.ts   # novo; mod.ts registra
├── tests/database/
│   ├── 150_favorites.test.sql ... 159_review_account_effects.test.sql
│   └── 000_foundation, 070_isolation, 093_account_cleanup, 128_notifications, 131_account_and_closing   # ampliados
├── tests/fixtures/rpc/                 # respostas novas (rpc-cliente.md, rpc-salao-e-admin.md)
├── tests/concurrency/                  # cenário "10 envios do mesmo atendimento"
└── seed.sql                            # avaliações e atendimentos de exemplo, só local

apps/cliente/
├── lib/features/reviews/               # nova (contracts/app.md)
├── lib/features/favorites/             # de verdade
├── lib/features/appointments/          # CLI-40, CLI-44 pelo ReviewsRepository
├── lib/features/establishment/         # CLI-24 paginada; PlaceRepository sem getReviews
├── lib/features/discover/, home/       # nota nos cartões; "Melhor avaliados"
├── lib/features/notifications/         # tipos novos; chave da CLI-62
├── lib/features/profile/               # frase da CLI-64
├── lib/app/                            # DI, rotas (sem rota nova), config STORE_REVIEW_ENABLED
├── lib/l10n/                           # textos
├── android/app/src/main/AndroidManifest.xml   # CAMERA (só com o toque em "Tirar foto")
├── config/*.example.json               # STORE_REVIEW_ENABLED
└── integration_test/                   # E40 a E43

apps/negocios/
├── lib/features/reviews/               # nova: NGW-05, resposta, pedido de análise
├── lib/app/                            # rota /reviews, item no menu, DI
└── lib/l10n/

packages/horelia_core/                  # códigos de recusa novos
tools/catalog_import/                   # comandos reviews, takedown --review|--review-photo, restore, dismiss
tools/quality/check_android_permissions.sh   # (spec 006) CAMERA na lista permitida
```

**Structure Decision**: as avaliações nascem em cada app (a cliente escreve e lê; o salão lê,
responde e pede análise), sem pacote compartilhado: as entidades e as telas são diferentes
(regra de extração do `CLAUDE.md`, seção 4). O banco em `supabase/`; os arquivos pgTAP na faixa
150 a 159.

## Desenho em uma página

| Peça | Para que serve | Quem lê | Como se escreve |
|---|---|---|---|
| `favorites` | lugares guardados da conta | a própria conta, por função | `set_favorite`, exclusão |
| `reviews` | a avaliação do atendimento | público (no ar, sem autora), a autora, o salão, por função | `submit_review`, `delete_my_review`, gatilhos, `admin_*`, exclusão |
| `review_photos` e a declaração | as fotos e a autorização | junto da avaliação | `submit_review`, `admin_*`, exclusão |
| `establishment_ratings` | a nota do lugar | perfil, cartões, busca, Negócios | gatilho de `reviews` |
| `review_replies` | a resposta do salão | público e salão | `save_review_reply`, `delete_review_reply` |
| `review_reports` | pedidos de análise | salão (dona e gerência), admin | `request_review_analysis`, `admin_*` |
| `store_review_prompts` | a última vez do quadro da loja | ninguém pela API | `claim_store_review_prompt` |
| `review_media_purges` | arquivos a apagar (nasce na migration 3) | `account-cleanup` | gatilhos e a tarefa diária |

```mermaid
sequenceDiagram
  autonumber
  participant S as Negócios (salão)
  participant DB as Banco
  participant Q as Fila de avisos
  participant C as App da cliente
  participant ST as Storage
  S->>DB: close_appointment(completed)
  DB->>Q: review_invitation para fim + 2 h (silêncio)
  Q-->>C: "Como foi?" (lista, e-mail, push da 006)
  C->>DB: get_review_context(id)
  DB-->>C: state = can_review
  C->>ST: sobe <uuid>.jpg e <uuid>.sm.jpg
  C->>DB: submit_review(nota, destaques, texto, fotos, declaração, request_id)
  DB->>DB: confere, grava, substitui a anterior, recalcula a nota, cancela o convite
  DB-->>C: avaliação + store_prompt_eligible
  C->>DB: claim_store_review_prompt (só 4 ou 5, Android)
  S->>DB: save_review_reply
  DB->>Q: review_replied (só lista, uma vez)
```

## Ordem das migrations

Depois de `20261201120300_add_push_account_effects_and_jobs` (spec 006). Cada migration é um
commit próprio (`feat(db): ...`), com o seu teste no mesmo commit.

| # | Arquivo | Conteúdo | Teste | Cobre | Depende de |
|---|---|---|---|---|---|
| 1 | `20261202120000_add_review_types.sql` | tipos `review_status`, `review_highlight`, `review_report_reason`, `review_report_status`; `notification_kind` + `review_invitation`, `review_replied` | `000` | base | 005 M1 |
| 2 | `20261202120100_add_favorites.sql` | `favorites` (RLS, sem GRANT); `set_favorite`, `list_my_favorites`; `place_summary`, `get_public_place`, `suggest_public_search` com `is_favorite` | `150` | FR-001 a FR-009, FR-040 | 003, 004, 005 M13 |
| 3 | `20261202120200_add_reviews_and_photos.sql` | `reviews`, `review_photos`, `review_photo_authorizations`, `establishment_ratings`; a fila `private.review_media_purges` e os gatilhos que a alimentam; buckets e política do Storage; gatilhos de guarda, nota e histórico; `review_eligibility`, `review_author_name`, `get_review_context`, `submit_review`, `delete_my_review` | `151`, `153` | FR-010 a FR-012, FR-014 a FR-019, FR-021, FR-041, FR-044 | 1; 004 (fotos); 005 |
| 4 | `20261202120300_add_review_lifecycle.sql` | gatilho `appointments_review_effects` (falta e volta da avaliação; a falta também cancela o convite); `appointment_json` com a avaliação, `can_review` e `review_deadline` | `152` | FR-013, FR-020, FR-021 | 3; 005 M3 e M6 |
| 5 | `20261202120400_add_public_review_reads.sql` | `public_rating`; `get_public_place_reviews`; nota em `place_summary` e `get_public_place`; busca com `best_rated`, `p_min_rating` e o termo de nota (`drop` e `create` de `search_public_places`) | `154`, `155` | FR-022 a FR-028, FR-026a, FR-039 | 2, 3 |
| 6 | `20261202120500_add_review_replies_and_reports.sql` | `review_replies`, `review_reports`; gatilho `reviews_close_open_report` (a autora apaga e o pedido aberto fecha); `list_salon_reviews`, `save_review_reply`, `delete_review_reply`, `request_review_analysis`; `admin_*` de avaliações | `156`, `157` | FR-029 a FR-031, FR-033 a FR-035 | 3; 001 (admin, `audit_log`); 004 (`moderation_reason`) |
| 7 | `20261202120600_add_review_notices.sql` | coluna `review_invitation`; `in_app_only_kinds`; `notification_text`, `deliver_notification`, `push_kinds`, `push_data`, `claim_notification_deliveries`, `get_notification_preferences`, `set_notification_preference` recriadas; `schedule_review_invitation` e o gatilho `appointments_schedule_review_invitation` (todo `* → completed`); aviso de resposta em `save_review_reply` | `158`, `128` | FR-032, FR-036 | 1, 4, 6; 006 M2 e M3 |
| 8 | `20261202120700_add_review_account_effects_and_jobs.sql` | `store_review_prompts`, `claim_store_review_prompt`; `claim_review_media_purges`, `finish_review_media_purge`; gatilho `profiles_erase_reviews`; `get_account_deletion_summary` e `account_data_export` recriadas; `kick_account_cleanup` recriada; tarefa `reviews-purge-media` | `159`, `131`, `093` | FR-037, FR-043, FR-044 | 2, 3, 6; 003; 006 M4 |

Regras de toda migration, conferidas pelas guardas de `000_foundation`: RLS na mesma migration,
`revoke` de `public` e `anon` e GRANT explícito em cada função, `search_path = ''` nas
`security definer`, nenhum `insert`, `update` ou `delete` direto para os papéis da API.

## Functions

| Function | Mudança | Teste |
|---|---|---|
| `account-cleanup` | passo novo: `claim_review_media_purges` → apaga no Storage pela `service_role` (as duas versões) → `finish_review_media_purge`; "não existe" conta como apagado; nenhum caminho de arquivo no log, só o id da fila e o código | `deno test` |
| `dispatch-notifications` | molde `review_invitation` (e-mail com "Avaliar"); nenhum envio de fora para `review_replied` (o banco já não cria, e o handler ignora um tipo sem molde com `skipped`) | `deno test` |

## Dependências de design

As telas da cliente seguem as pranchas V2 da spec 002; três pranchas precisam de você (ou de
um designer) antes das tarefas de tela. O código não inventa layout.

| Prancha | O que precisa mostrar | Bloqueia |
|---|---|---|
| **NGW-05 Avaliações do salão** (nova, no padrão das NGW-01 a 04) | nota e número do salão com a frase "As clientes veem a nota a partir de 3 avaliações"; filtro "Todas" e "Sem resposta" com o número; cartão com iniciais, "Juliana M.", data, serviços, estrelas, destaques, texto, fotos pequenas, marca "Sem resposta"; resposta embaixo com "Editar" e "Apagar"; folha "Responder" com contador de 500; diálogo "Pedir análise" com os seis motivos e a nota em "Outro"; o pedido aberto e a decisão no cartão; avaliação tirada do ar com o motivo; visão da profissional sem os botões; carregando, vazio e erro | fase 5 |
| **CLI-44 ajustada** | a frase "A avaliação aparece com o seu primeiro nome e a inicial do sobrenome"; as fotos com progresso, "Tentar de novo" e "Tirar"; a declaração "Tenho autorização de quem aparece nestas fotos" embaixo das fotos, só com foto, com o motivo do botão desligado; o estado "Você já avaliou" com "Apagar avaliação"; os estados por link ("Você poderá avaliar depois do atendimento", "O prazo para avaliar este atendimento terminou", "Não encontramos este atendimento") | fase 4 |
| **CLI-24 ajustada** | a linha "As clientes destacam: Pontualidade (32) · Resultado (28) · Atendimento (25)" embaixo da nota; a aba com 1 ou 2 avaliações (lista sem média, sem barras e sem destaques); o filtro sem resultado com "Ver todas" | fase 4 |
| **CLI-13 ajustada** (resposta P1) | a linha "Nota" com os chips "4 ou mais" e "4,5 ou mais", junto da ordem "Melhor avaliados" | só a tarefa da tela de filtros, na fase 4 |

Ajustes pequenos que o orquestrador leva às pranchas sem bloquear: a chave "Como foi o
atendimento" na CLI-62, os dois tipos novos na CLI-51, os cartões de Anteriores "Substituída…"
e "Tirada do ar" na CLI-40 e a frase da CLI-64.

## Testes

Detalhe por nível em [research.md](research.md#r18-testes) e
[policies.md](contracts/policies.md#o-que-o-pgtap-prova); casos do WORKFLOW 4.5 por ação em
[research.md](research.md#casos-de-borda-de-fluxo-workflow-45-por-ação).

| Nível | O que prova |
|---|---|
| pgTAP | elegibilidade e prazo (SC-001); isolamento entre contas e entre salões; leitura pública sem a autora; regra das 3; busca; substituição, falta e volta; resposta e aviso único; pedido e decisão; convite e preferências; exclusão, resumo e cópia (SC-008) |
| contrato | uma resposta de exemplo por função e por recusa em `supabase/tests/fixtures/rpc`, lida pelos mappers |
| concorrência | 10 envios do mesmo atendimento: uma avaliação; envio contra a correção para "faltou" |
| functions | passo das fotos na `account-cleanup`; molde do convite e nenhum envio de fora da resposta |
| unitário | mappers; junção do coração; `SubmitReview`; `MaybeAskStoreReview` com o relógio de teste (SC-007); nome e iniciais |
| ViewModel e widget | CLI-44, CLI-24, CLI-50, CLI-40, CLI-62, NGW-05 em todos os estados, regra 13, fonte 2,0, leitor de tela |
| E2E | E40 a E44 ([quickstart.md](quickstart.md#5-ponta-a-ponta)) |
| celular de verdade | o roteiro de 6 passos ([quickstart.md](quickstart.md#6-no-celular-android)) |
| QA com pessoas | SC-005 (avaliar em até 30 s) com três pessoas |

Cobertura mínima de 80% em `domain` e `ui` e nas regras do banco.

## Ordem de entrega

| Fase | Entrega | Depende de | Estimativa |
|---|---|---|---|
| 0 | ADR-0035 do rascunho; prova curta do `image_picker` e da versão pequena num Android (R11); códigos novos no `horelia_core` | aprovação deste plano | 1 dia |
| 1 | migrations 1 a 3 com pgTAP (favoritos, avaliações, fotos) | fase 0; migrations da 006 na base | 3 dias |
| 2 | migrations 4 a 6 com pgTAP (ciclo, leituras públicas, busca, resposta, moderação); respostas de exemplo; concorrência | fase 1 | 3 dias |
| 3 | migrations 7 e 8 com pgTAP (avisos, exclusão, quadro da loja, limpeza); `account-cleanup` e `dispatch-notifications` | fase 2 | 2 dias |
| 4 | app da cliente: favoritos de verdade, `reviews`, CLI-44, CLI-40, CLI-24, cartões, busca, CLI-51, CLI-62, CLI-64; testes | fase 2 (favoritos já na fase 1); pranchas CLI-44 e CLI-24 | 4 a 5 dias; **primeira entrega usável: favoritos na conta (logo depois da fase 1)** |
| 5 | Negócios: NGW-05, resposta, pedido; testes | fase 2; prancha NGW-05 | 2 dias |
| 6 | ferramenta de catálogo (comandos de avaliação); E2E E40 a E44; revisão de segurança (`/security-review` e `supabase-security`); documentos | fases 1 a 5 | 2 dias |
| 7 | roteiro no celular com você (teste interno do Play) | fase 6; passos do dono | 1 dia, com você |

As fases são o trabalho; a ida para a `main` segue outra ordem ([tasks.md](tasks.md), T110 a
T114): o banco da 007 sobe para a nuvem primeiro (depois do banco da 006 e dos dois "pode
enviar"), e só então as functions, o app da cliente, o Negócios e a ferramenta, porque eles
chamam funções que ainda não existem na nuvem. As tarefas dividem o trabalho em seis frentes
paralelas (banco, funções, app da cliente, Negócios, ferramenta de catálogo, documentos e CI).

## Decisões técnicas tomadas

Decididas pelo plano, sem pergunta ao dono (o porquê e as alternativas em
[research.md](research.md)).

1. **Favoritos** em tabela da conta, escrita por `set` idempotente; no app, junção de toques de
   300 ms com mudança otimista e volta na falha (R1).
2. **Uma no ar por conta e salão** por índice único parcial; sem edição; apagar pela autora
   apaga a linha, e o histórico guarda o evento sem o texto (R2).
3. **Prazo** até o fim do 30º dia depois do dia do atendimento, no fuso do salão; a tela pede o
   estado ao banco e se vira sozinha por link (R3).
4. **Nome congelado** "Juliana M." no envio; "Cliente da Horélia" na exclusão (R4).
5. **Falta e volta**: a falta tira a avaliação do ar e da nota na mesma transação; a volta
   para "concluído" a devolve sozinha (resposta P3) (R5).
6. **Nota** numa tabela própria, recontada por gatilho; regra das 3 num lugar só; barras e
   destaques também escondidos abaixo de 3 (R6).
7. **Busca**: "Melhor avaliados" pela média (sem nota no fim), nota mínima no banco,
   relevância `0,5 × texto + 0,3 × distância + 0,2 × nota`, com salão sem nota no meio da
   escala (R7).
8. **Leituras só por função**, páginas por cursor (R8).
9. **Resposta** com aviso único por avaliação pela chave de deduplicação da fila (R9).
10. **Moderação** pela ferramenta de catálogo, com bucket privado para foto tirada do ar (R10).
11. **Fotos** reduzidas no celular, em bucket público com nome sorteado sem id; o banco confere
    o dono do arquivo no envio (R11).
12. **Limpeza de arquivos** por fila e um passo na `account-cleanup` (R12).
13. **Convite** agendado só quando o atendimento fica concluído (resposta P2), com o silêncio, e
    conferido na entrega e no envio; resposta só na lista (R13).
14. **Quadro da loja** decidido e marcado no banco, chamado com `in_app_review` só no Android
    com a loja ligada no config (R14).
15. **Exclusão** por gatilho próprio, com resumo e cópia recriados (R15).
16. **Corridas** resolvidas pela trava do atendimento, `appointment_id` único e `request_id`
    (R16).
17. **Sem sinal ao vivo** nas avaliações (R17).

## O que o dono faz fora do código

Nenhuma chave entra no plano, no repositório nem no chat. Nenhuma chave nova é necessária.

1. ~~Aprovar este plano e responder P1 a P3~~: feito em 01/12/2026 ("como recomendado").
2. **Pranchas** NGW-05, CLI-44, CLI-24 e CLI-13 ajustadas ([Dependências de design](#dependências-de-design)),
   aprovadas antes das tarefas de tela das fases 4 e 5.
3. **Regras de conteúdo das avaliações** (o que tira uma avaliação do ar), no mesmo texto das
   regras de foto do salão, para os termos de uso; validar com o advogado junto com os outros
   pontos de LGPD. A ferramenta usa os seis motivos da US-076.
4. **Quem analisa os pedidos** no beta e em quanto tempo (sugestão da spec: você, em até 2 dias
   úteis). A ferramenta lista os pedidos abertos com `reviews --status open`.
5. **App no teste interno do Google Play** para provar o quadro da loja; `STORE_REVIEW_ENABLED`
   fica ligado só no `stg` até o app estar publicado.
6. **Celular de teste** com câmera, para o roteiro de 6 passos.

## Respostas do dono ao plano (01/12/2026)

O dono respondeu "plano 007 aprovado, como recomendado": as três perguntas ficaram na opção A.
O plano, a spec, o research e os contratos já estão escritos com estas respostas.

| # | Pergunta | Resposta | Onde vale |
|---|---|---|---|
| P1 | O filtro de nota mínima não estava na tela de filtros (CLI-13) | **A.** A CLI-13 ganha uma linha "Nota" com os chips "4 ou mais" e "4,5 ou mais", ao lado de "Melhor avaliados". Lugar ainda sem nota não aparece quando um deles está escolhido. A prancha da CLI-13 ganha esse ajuste. | spec FR-027 e US-074, cenário 7; R7; migration 5 (`p_min_rating`); [app.md](contracts/app.md) (CLI-13) |
| P2 | O "Como foi?" quando o salão não marca "concluído" | **A.** O convite só sai quando o atendimento fica concluído: duas horas depois do fim, se o salão marcar a tempo; senão, quando o sistema conclui sozinho (spec 005, Q4), sempre respeitando o silêncio das 21h às 8h. O convite nunca leva a uma tela que não deixa avaliar. | spec FR-036; R13; migration 7 (`schedule_review_invitation`); [avisos.md](contracts/avisos.md) |
| P3 | O salão corrige uma falta marcada por engano | **A.** Quando o salão corrige de "faltou" para "concluído", a avaliação que saiu do ar volta sozinha ao ar e à nota; se nesse meio-tempo ela já tiver outra avaliação no ar no mesmo salão, a que volta fica como substituída. | spec FR-013 e US-072, cenário 15; R5; migration 4 (`appointments_review_effects`); `152` |

## Contradições e ajustes

Pontos em que o plano segue a decisão mais nova; quem ajusta os documentos de fora desta pasta
é o orquestrador (plano aprovado em 01/12/2026).

| Documento | O que diz | O que o plano faz |
|---|---|---|
| CLI-13 (V2) | sem filtro de nota mínima | linha "Nota" com "4 ou mais" e "4,5 ou mais" (resposta P1; prancha ajustada) |
| CLI-44 (V2) | "A avaliação aparece com o seu primeiro nome"; sem declaração das fotos | frase da resposta 4 e a declaração (prancha ajustada) |
| CLI-24 (V2) | nota e barras sempre; sem "As clientes destacam" | regra das 3 e a linha de destaques (respostas 5 e 8) |
| CLI-64 (V2) | "As suas avaliações continuam no ar, sem o seu nome" | ganha o número e a frase das fotos (FR-043) |
| `docs/architecture/ARCHITECTURE.md` (tabela `favorites`) | `target_type` para lugar, profissional e serviço | só lugar, sem a coluna (resposta 7; R1) |
| spec 002 (`FavoritesRepository.toggle`, `PlaceRepository.getReviews`, `AppointmentsRepository.review`, `Review`, `PlaceReviews`, `ReviewPraise`) | contratos da demonstração | `choose`, `ReviewsRepository`, `PublicReview`, `PlaceReviewsPage`, `ReviewHighlight` ([app.md](contracts/app.md#entidades-que-mudam)) |
| spec 004 (FR-044, Q10c e Q10d) | relevância com texto e distância; "Melhor avaliados" como "Mais perto" | termo de nota e ordem pela nota (R7) |
| spec 005, `contracts/avisos-e-tarefas.md` | oito tipos de aviso | dois tipos novos e a lista só no app ([avisos.md](contracts/avisos.md)) |
| spec 006, `data-model.md` e a checagem do manifesto | três chaves na CLI-62; `POST_NOTIFICATIONS` como única permissão nova | a chave `review_invitation`; `CAMERA` na lista permitida (ADR-0035) |
| `docs/research/appbarber/06-rea-para-horelia.md` (backlog do EP-08) | "Favoritar salão e profissional" | só salão (resposta 7) |

## Documentos a atualizar na implementação

Não fazem parte deste plano, mas mudam com ele (princípio IV):

- ADR-0035 a partir do rascunho do [research.md](research.md#dependências-novas-e-o-rascunho-do-adr-0035).
- `supabase/README.md`: conferir a fila de fotos e os pedidos de análise.
- `tools/catalog_import/README.md`: comandos de avaliação.
- `apps/cliente/integration_test/README.md`: cenários E40 a E44.
- `docs/engineering/chaves-e-segredos.md`: `STORE_REVIEW_ENABLED` no `config/<flavor>.json`
  (não é segredo).
- Pedidos ao orquestrador (arquivos dele): `CLAUDE.md` (seções 2 e 5),
  `docs/ROADMAP.md`, `docs/product/decisions.md` (respostas P1 a P3 do plano, todas na opção A),
  `docs/architecture/ARCHITECTURE.md`, as notas nas specs 002, 004, 005 e 006 e as pranchas da
  tabela acima.

## Rastreio dos requisitos

| Requisitos | Onde |
|---|---|
| FR-001 a FR-006 | migration 2 (`favorites`, `set_favorite`, `list_my_favorites`, `is_favorite`); `SupabaseFavoritesRepository`, `FavoritesViewModel`, CLI-50 |
| FR-007, FR-008 | `PendingFavorite` e o fluxo de entrada da spec 003; `profile_incomplete` em `set_favorite` |
| FR-009 | migration 2 (sem GRANT; nenhuma leitura do salão junta `favorites`); `150` |
| FR-010 a FR-012 | migration 3 (`review_eligibility`, `get_review_context`, `submit_review`); `appointment_json` (migration 4); CLI-40, CLI-44 |
| FR-013 | migration 4 (`appointments_review_effects`, com a volta da resposta P3); `152` |
| FR-014 | migration 3 (aceita em salão suspenso); migration 5 (leitura só de salão público) |
| FR-015, FR-016 | migration 3 (`submit_review`); `ReviewViewModel`, CLI-44 |
| FR-017 a FR-019 | migration 3 (buckets, política, `review_photos`, declaração); `ReviewPhotoService`, `SubmitReview` |
| FR-020 | migration 4 (`appointment_json`); CLI-40 |
| FR-021 | migration 3 (`delete_my_review`); gatilho da nota |
| FR-022 a FR-025 | migration 5 (`get_public_place_reviews`); `ReviewsViewModel`, CLI-24 |
| FR-026, FR-026a | migration 3 (`establishment_ratings`); migration 5 (`public_rating`); cartões e CLI-24 |
| FR-027 | migration 5 (busca, `place_summary`); CLI-13 com a linha "Nota" (resposta P1) |
| FR-028 | gatilho da nota na mesma transação; leitura nova ao abrir (R17) |
| FR-029 a FR-031 | migration 6 (`list_salon_reviews`, `save_review_reply`, `delete_review_reply`); Negócios `reviews`, NGW-05 |
| FR-032 | migrations 6 e 7 (`review_replied`, `in_app_only_kinds`); CLI-51 |
| FR-033 a FR-035 | migration 6 (`review_reports`, `request_review_analysis`, `admin_*`, histórico); ferramenta de catálogo |
| FR-036 | migration 7 (`schedule_review_invitation`, entrega, push, e-mail, chave); `dispatch-notifications`; CLI-62 |
| FR-037, FR-038 | migration 8 (`claim_store_review_prompt`); `MaybeAskStoreReview`, `in_app_review` (ADR-0035) |
| FR-039 | migrations 3 e 5 (sem GRANT; `review_json` público sem a autora; endereço sem id); `154` |
| FR-040, FR-041 | migrations 2, 3 e 6 (RLS sem GRANT, escrita só por função); `000`, `150` |
| FR-042 | eventos do app ([app.md](contracts/app.md#medição-fr-042-adr-0023)) |
| FR-043, FR-044 | migration 8 (`profiles_erase_reviews`, resumo, cópia, fila); `account-cleanup`; CLI-64; `159` |
| SC-001 | `151` |
| SC-002 | E40; testes do coração |
| SC-003, SC-004 | eventos `review_submitted` e `review_opened` no PostHog (medição no beta) |
| SC-005 | QA com três pessoas |
| SC-006 | gatilho da nota; leitura nova; passo 2 do roteiro |
| SC-007 | teste de `MaybeAskStoreReview` com o relógio de teste; `159` |
| SC-008 | `159`; passo da `account-cleanup`; passo 6 do roteiro |

## Complexity Tracking

Nenhuma violação da constitution a justificar.
