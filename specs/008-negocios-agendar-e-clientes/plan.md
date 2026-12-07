# Implementation Plan: Horélia Negócios: marcar para a cliente e ficha da cliente

**Branch**: `008-negocios-agendar-e-clientes` (sem branch do Spec Kit: trunk-based; o plano sobe em `docs/008-plan`) | **Date**: 02/12/2026 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/008-negocios-agendar-e-clientes/spec.md` (aprovada
pelo dono em 02/12/2026, as 8 escolhas na opção A)

**Status**: rascunho para o dono. Três escolhas do plano (P1 a P3) estão em
[`checklists/escolhas-do-plano.md`](checklists/escolhas-do-plano.md); o texto segue a
recomendação de cada uma, marcada "resposta P1", "P2" ou "P3". Sem `tasks.md` até a aprovação.

## Resumo para o dono

- **A agenda da Horélia vira a única do salão.** A recepção marca para quem liga, manda
  WhatsApp ou chega no balcão: acha a cliente pelo nome ou pelo celular, ou cria a ficha de quem
  não usa o app só com nome e celular. O horário entra na agenda ao vivo e, se a cliente tem
  conta, no app dela, com o aviso "Horário marcado pelo salão".
- **Encaixe sem bagunça.** O salão escolhe qualquer minuto livre, fora do passo, em cima da hora
  ou além do horizonte. Fora da jornada, a tela pede uma confirmação e o horário fica marcado.
  Por cima de outra cliente, nunca: quem decide é o banco, como hoje.
- **Remarcar pelo salão.** Trocar dia, hora e profissional de cada serviço (os serviços ficam). A
  cliente com conta recebe "Seu horário mudou"; o salão não recebe aviso do que ele mesmo fez.
- **A ficha que o caderno tinha.** Lista com busca sem acento, histórico no salão, números
  (veio, faltou, cancelou) e uma observação privada, com o aviso de que a cliente pode pedir uma
  cópia. A profissional vê só as clientes dela.
- **Quando a cliente baixa o app.** O salão vê "Pode ser a mesma cliente" e pede para juntar; a
  cliente aceita no app (tela nova CLI-47) e o histórico vira um só. O Negócios nunca diz quem
  tem conta na Horélia.
- **LGPD.** A dona apaga os dados de quem pede; a exclusão da conta apaga a observação e o recado
  interno; a cópia dos dados traz as fichas por salão com a observação.
- **O que muda no código:** 9 migrations, 2 tabelas novas (fechadas, só funções leem e
  escrevem), a ficha e o agendamento passam a aceitar cliente sem conta, 3 tipos de aviso novos,
  1 function ampliada (nenhuma nova), 2 features novas no Negócios, 1 pequena no app da cliente.
  Nenhum pacote novo.
- **Seu trabalho fora do código:** responder P1 a P3; aprovar 8 pranchas do Negócios (NGW-20 a
  27) e 1 do app (CLI-47); aprovar os textos dos avisos; levar ao advogado a base legal da ficha
  sem conta e a observação na cópia dos dados. Nenhuma chave nova.
- **Tamanho:** cerca de 3 semanas, com o banco primeiro e as telas em paralelo depois. Primeira
  entrega usável: marcar pelo salão para quem já é cliente, logo depois das migrations 1 a 5.

## Summary

Requisito principal: o salão marca, encaixa e remarca na agenda da Horélia para clientes com e
sem conta, cuida da ficha da cliente (lista, busca, histórico, observação, junção com a conta,
apagamento), e a cliente com conta vê e recebe o que o salão marcou.

Abordagem técnica (decisões em [research.md](research.md)):

- **A menor mudança segura para a cliente sem conta**: `clients.profile_id` e
  `appointments.client_profile_id` passam a aceitar nulo; nome e celular de quem não tem conta
  ficam na ficha. Toda peça que lia a conta foi inventariada (23 linhas, [R3](research.md#r3-tudo-o-que-lê-a-conta-da-cliente-e-o-que-muda)),
  e as que quebrariam com nulo (os dois gatilhos de congelamento, as leituras da agenda, o sinal
  e os três gatilhos de aviso) são recriadas nas M2 e M3, antes de qualquer ficha sem conta
  existir.
- **Banco decide** (constitution II): marcar, encaixar e remarcar por funções que conferem o
  papel no salão do registro; o encaixe pula passo, antecedência, horizonte e limite por cliente,
  pede confirmação fora da jornada e nunca pula a exclusão de `agenda_blocks` (ADR-0006), que
  continua a única juíza de conflito ([R6](research.md#r6-o-que-o-encaixe-pula-e-o-que-nunca-pula)).
- **Avisos** na fila da 005 e no push da 006, com a regra "quem faz não recebe"
  ([contracts/avisos.md](contracts/avisos.md)).
- **Negócios**: features novas `clients` e `salon_booking`, telas NGW-20 a 27, ajustes na
  agenda; **app da cliente**: etiqueta "Marcado pelo salão", três avisos e a CLI-47
  ([contracts/app.md](contracts/app.md)).

## Technical Context

**Language/Version**: SQL e PL/pgSQL no Postgres 17 do Supabase; TypeScript no Deno 2 (Edge
Functions); Dart 3 e Flutter 3.47.9 (`.fvmrc`) em `apps/negocios` e `apps/cliente`.

**Primary Dependencies**: as que já existem (Supabase, `flutter_bloc`, `get_it`, `go_router`,
`freezed`, `horelia_ui`, `horelia_core`, `horelia_data`, `horelia_auth`). Nenhuma nova
([R18](research.md#r18-nenhuma-dependência-nova)); sem ADR.

**Storage**: `clients` e `appointments` ampliadas; tabelas novas `client_notes` e
`client_merge_requests`; 3 valores em `notification_kind`, 1 em `appointment_source`, 1 tipo
novo `client_merge_status` ([data-model.md](data-model.md)).

**Testing**: pgTAP (`170` a `178` e ampliações de `000`, `070`, `121`, `126`, `128`, `129`, `131`
e `158`), respostas de exemplo em `supabase/tests/fixtures/rpc`, dez cenários de concorrência
(`19` a `28`), medição em `supabase/tests/bench/`, `deno test`, `test` + `mocktail`,
`bloc_test`, `flutter_test`, Patrol e o Negócios no Chrome (E60 a E63).

**Target Platform**: Horélia Negócios na web (ADR-0013, ADR-0031), no computador e no navegador
do celular; app da cliente no Android (`dev`, `stg`) e na prévia web; o projeto único do
Supabase (ADR-0021).

**Project Type**: dois apps Flutter + backend gerenciado.

**Performance Goals**: busca de fichas abaixo de 1 s (p95) com 5.000 fichas; ficha com 200
agendamentos abaixo de 1,5 s (SC-003); marcar, encaixar e remarcar abaixo de 2 s (SC-004); o que
o salão marca no app da cliente e nas outras agendas em até 5 s (SC-005, sinais da 005).

**Constraints**: regra no banco; nenhum caminho do Negócios revela se alguém tem conta; o recado
interno e a observação nunca em aviso, sinal, log, Sentry ou análise de uso; hora digitada no
fuso do salão; o app só com a chave publicável; o Claude nunca aplica migration nem publica
function na nuvem.

**Scale/Scope**: meta de 6 meses com folga de 10 vezes; 9 migrations, 9 arquivos pgTAP novos e 8
ampliados, 10 cenários de concorrência; 1 function ampliada; 2 features novas e 1 mudada no
Negócios, 1 nova e 3 mudadas no app da cliente; 8 telas novas e 2 mudadas no Negócios, 1 nova e 4
ajustadas no app.

Nada ficou como NEEDS CLARIFICATION: as decisões técnicas estão no [research.md](research.md), e
as três lacunas de produto (P1 a P3) estão com o dono.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano cumpre | Situação |
|---|---|---|
| I. Isolamento | As tabelas novas têm `establishment_id` com FK composta, RLS ligada e nenhum GRANT; `clients` e `appointments` mantêm as políticas da 005. Ficha, observação, pedido e agendamento de outro salão respondem `not_found` por função e não aparecem pela Data API. pgTAP de isolamento em `171`, `172`, `178` e no `070` ampliado ([policies.md](contracts/policies.md)). | ok |
| II. Regra crítica no banco | Marcar, encaixar, remarcar, criar e mudar ficha, observação, juntar e apagar: tudo em funções `security definer`; o conflito de agenda continua decidido pela exclusão de `agenda_blocks`; o app mostra as `actions` que o banco devolve (regra 17). Nenhuma escrita direta para os papéis da API; o recado interno sai do `select` da cliente por GRANT de colunas. | ok |
| III. Teste junto | Cada migration com o seu pgTAP no mesmo commit; respostas de exemplo para os mappers; dez cenários de concorrência para o SC-002; medição para SC-003 e SC-004; ViewModel, widget e E2E nos dois apps; casos do WORKFLOW 4.5 por ação ([R20](research.md#r20-testes-e-casos-de-borda-de-fluxo-workflow-45-por-ação)). | ok |
| IV. Spec antes do código | Spec aprovada em 02/12/2026; o plano espera a aprovação e as respostas P1 a P3; as passagens da 005 que mudam estão citadas com o texto novo ([abaixo](#passagens-da-spec-005-que-esta-spec-substitui)). | ok |
| V. Dinheiro, tempo e idioma | O encaixe recebe dia e hora locais e o banco converte com o fuso do salão (hora inexistente recusada, repetida pega a primeira, ADR-0016), com o relógio de teste no pgTAP; preços congelados como na 005; textos no ARB; código em inglês. | ok |
| VI. Experiência completa e acessível | Toda tela nova com carregando, vazio e erro; teclado, leitor de tela, zoom de 200%, toque de 48; regras 13 a 17 em cada ação; telas da cliente sem redesenho (só a CLI-47 nova, no padrão do DS-06). | ok |
| VII. Segurança e privacidade | Nada revela conta (escolha 5, SC-006); observação e recado fora de aviso, sinal, histórico, log e análise; o histórico da ficha guarda só os nomes dos campos; exclusão e apagamento na mesma transação; cópia dos dados com as fichas; `/security-review` e `supabase-security` antes da `main`. | ok |
| VIII. Mudança controlada | 9 migrations versionadas, nenhuma editada; funções recriadas com `create or replace` (dono e GRANT mantidos); nenhuma assinatura pública da 005 muda (só chaves novas nas respostas); nenhuma dependência nova. | ok |
| IX. Simplicidade | Sem tabela nova para cliente sem conta (a mesma `clients`), sem contagem gravada, sem tarefa para vencer pedido, sem função nova de horários livres para o salão (usa as públicas), sem function nova. | ok |

Reavaliado depois do desenho: continua tudo ok. Nada a justificar em Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/008-negocios-agendar-e-clientes/
├── spec.md
├── plan.md                       # este arquivo
├── research.md                   # decisões R1 a R20, o inventário do que lê a conta e os casos de borda
├── data-model.md                 # tabelas, colunas, restrições, gatilhos, contextos e exclusão
├── quickstart.md                 # como provar no banco, na disputa, no app, à mão e na nuvem
├── contracts/
│   ├── rpc-salao.md              # funções para o Negócios e códigos de recusa
│   ├── rpc-cliente.md            # o que muda para o app da cliente, junção e cópia dos dados
│   ├── avisos.md                 # quem recebe o quê, tipos novos e textos
│   ├── policies.md               # RLS, GRANT e o que o pgTAP prova
│   └── app.md                    # telas, rotas, features, estados, textos e testes dos dois apps
├── checklists/
│   ├── requirements.md
│   ├── escolhas-do-dono.md       # respondidas em 02/12/2026
│   └── escolhas-do-plano.md      # P1 a P3, para o dono
└── tasks.md                      # /speckit-tasks, depois da aprovação deste plano
```

### Source Code (repository root)

```text
supabase/
├── migrations/                         # 9 migrations, na ordem abaixo
├── functions/dispatch-notifications/
│   └── templates/                      # 3 moldes novos; mod.ts registra
├── tests/database/
│   ├── 170_clients_without_account.test.sql ... 178_client_merge.test.sql
│   └── 000, 070, 121, 126, 128, 129, 131, 158   # ampliados
├── tests/fixtures/rpc/                 # respostas novas (rpc-salao.md, rpc-cliente.md)
├── tests/concurrency/scenarios/        # 19 a 28
├── tests/bench/measure_clients.psql    # SC-003, SC-004
└── seed.sql                            # fichas e encaixes de exemplo, só local

apps/negocios/
├── lib/features/clients/               # nova: NGW-24, NGW-25, NGW-27
├── lib/features/salon_booking/         # nova: NGW-20 a NGW-23, NGW-26
├── lib/features/agenda/                # NGW-03 e NGW-04 ajustadas
├── lib/app/                            # rotas, seção "Clientes", DI, failure_messages
└── lib/l10n/

apps/cliente/
├── lib/features/salon_merge/           # nova: CLI-47
├── lib/features/appointments/          # etiqueta (CLI-40, CLI-41)
├── lib/features/notifications/         # 3 tipos (CLI-51); texto da CLI-62
├── lib/features/push/                  # destino dos 3 tipos
├── lib/app/                            # rota /merge-requests/:id, DI
└── lib/l10n/

packages/horelia_core/                  # códigos de recusa novos em AppFailure
tools/e2e/, apps/cliente/integration_test/ e apps/negocios/integration_test/   # E60 a E63
```

**Structure Decision**: as features nascem em cada app (o salão marca e cuida de fichas; a
cliente vê o horário e responde à junção), sem pacote compartilhado: entidades e telas são
outras (regra de extração do `CLAUDE.md`, seção 4; [R17](research.md#r17-negócios-duas-features-novas-sem-pacote-compartilhado)).
O banco em `supabase/`; os arquivos pgTAP na faixa 170 a 178.

## Desenho em uma página

| Peça | Para que serve | Quem lê | Como se escreve |
|---|---|---|---|
| `clients` (com e sem conta) | a cliente no salão | salão (funções e `select` da 005) | `book_appointment` (app, com conta), `create_salon_client`, `update_salon_client`, junção, apagamento |
| `client_notes` | a observação do salão | dona, gerência, profissional das clientes dela, por função; a cliente na cópia dos dados | `save_client_note`, exclusão, apagamento, junção |
| `appointments` (+ origem, quem marcou, encaixe, recado) | o horário | como na 005; o recado só pela equipe | funções da 005, `book_appointment_by_establishment`, `fit_in_appointment`, `reschedule_appointment_by_establishment`, junção |
| `client_merge_requests` | o pedido de junção | a conta do pedido e o salão, por função | `request_client_merge`, `answer_merge_request`, exclusão, apagamento |
| `agenda_blocks` (005) | a única juíza de conflito | como na 005 | as funções novas gravam os blocos; a exclusão decide |

```mermaid
sequenceDiagram
  autonumber
  participant R as Negócios (recepção)
  participant DB as Banco
  participant Q as Fila de avisos
  participant C as App da cliente
  R->>DB: list_salon_clients("cida") ou create_salon_client(nome, celular)
  DB-->>R: a ficha (existente ou nova), sem revelar conta
  R->>DB: get_available_slots (005) ou encaixe com dia e hora locais
  R->>DB: fit_in_appointment(ficha, linhas, data, hora, confirmar=false, request_id)
  DB-->>R: outside_hours [Juliana]
  R->>DB: fit_in_appointment(..., confirmar=true, mesmo request_id)
  DB->>DB: trava a cliente, for share no salão e nas profissionais, grava blocos (exclusão decide)
  DB->>Q: com conta: "Horário marcado pelo salão" + lembrete; salão: nada
  DB-->>R: o horário (agenda ao vivo pelos sinais da 005)
  Q-->>C: lista, e-mail, push (006)
```

## Ordem das migrations

Depois das migrations da spec 009 (ordem sugerida: 009, depois 008, depois 010). O carimbo de
data é dado na implementação, depois do último da 009; os nomes ficam. Cada migration é um
commit próprio (`feat(db): ...`), com o seu teste no mesmo commit.

| # | Arquivo | Conteúdo | Teste | Cobre | Depende de |
|---|---|---|---|---|---|
| 1 | `<ts>_add_salon_booking_types.sql` | `appointment_source + establishment`; `notification_kind` + 3; `client_merge_status` | `000` | base | 005 M1 |
| 2 | `<ts>_allow_clients_without_account.sql` | `clients` e `appointments` (colunas, restrições, índices, GRANT por colunas); `is_valid_client_phone`; `appointments_match_client`; `appointments_guard_change` e `appointment_items_guard_change` recriados; `clients_guard_change`, `clients_audit` | `170`, `000`, `125` | FR-003, FR-006, FR-010, FR-035 | 1; 005 M3 |
| 3 | `<ts>_make_agenda_safe_for_clients_without_account.sql` | `client_contact`; `appointment_flags`, `salon_agenda_at`, `salon_appointment_at`, `agenda_conflicts`, `signal_appointment`, `schedule_reminder`, `notify_appointment_change`, `notify_appointment_created`, `appointment_json` recriadas | `170`, `121`, `126`, `128`, `129`, `158` | FR-028, FR-030, R3 | 2; 005 M2, M7, M8, M10; 007 M4 |
| 4 | `<ts>_add_client_records.sql` | `client_notes`, `client_merge_requests`; `client_record_access`; `list_salon_clients`, `get_salon_client`, `create_salon_client`, `update_salon_client`, `save_client_note` | `171`, `172`, `070` | FR-015 a FR-020, FR-022, FR-034 | 3 |
| 5 | `<ts>_add_salon_booking.sql` | `lock_client_record`, `client_overlap_in_salon`, `salon_local_start`, `outside_hours`, `salon_cancel_notice_hours`, `salon_book_at`; `book_appointment_by_establishment`, `fit_in_appointment`; `audit_appointments` recriada | `173`, `174` | FR-001 a FR-010, FR-036 | 4; 005 M5, M6 |
| 6 | `<ts>_add_salon_reschedule.sql` | `salon_reschedule_at`; `get_salon_reschedule_month`, `get_salon_reschedule_slots`, `reschedule_appointment_by_establishment`; `salon_appointment_at` com `can_reschedule` | `175` | FR-011 a FR-014 | 5 |
| 7 | `<ts>_add_salon_booking_notices.sql` | `notification_text`, `push_kinds`, `push_data` recriadas com os 3 tipos; os avisos da origem `establishment` e da remarcação pelo salão nos gatilhos e funções | `176`, `128` | FR-025 a FR-029 | 1, 5, 6; 006 M3; 007 M7 |
| 8 | `<ts>_add_client_merge_requests.sql` | `request_client_merge`, `get_merge_request`, `answer_merge_request`, `merge_request_state` | `178` | FR-023, FR-024 | 4, 7 |
| 9 | `<ts>_add_client_record_erasure_and_account_effects.sql` | `erase_salon_client`; gatilho `profiles_erase_client_records`; `export_salon_records`; `export_agenda_data` e `account_data_export` recriadas | `177`, `131` | FR-021, FR-038, FR-039 | 4, 8; 003; 007 M8 |

Regras de toda migration, conferidas pelas guardas de `000_foundation`: RLS na mesma migration,
`revoke` de `public` e `anon` e GRANT explícito em cada função, `search_path = ''` nas
`security definer`, nenhum `insert`, `update` ou `delete` direto para os papéis da API.

## Functions

| Function | Mudança | Teste |
|---|---|---|
| `dispatch-notifications` | moldes `appointment_booked_by_establishment`, `appointment_rescheduled_by_establishment` e `client_merge_request` (e-mail com "Ver no app" ou "Responder no app" e o WhatsApp discreto do salão); `mod.ts` registra; o push já vem pronto do banco (`push_data`) | `deno test` (moldes e handler) |

Nenhuma function nova; a `account-cleanup` não muda (a exclusão das fichas é toda no banco).

## Frentes de trabalho

Frentes sem arquivos em comum, para worktrees paralelas (`WORKFLOW.md`, 2.7). A fase 0 é curta
e vem antes de todas.

| Frente | Arquivos (só ela mexe) | Entrega | Tamanho |
|---|---|---|---|
| 0. Contratos | `packages/horelia_core/` (códigos de recusa), `supabase/tests/fixtures/rpc/` dos contratos (escritas à mão a partir de [contracts/](contracts/), refeitas pela frente A depois) | os apps podem começar contra respostas de exemplo | 0,5 dia |
| A. Banco | `supabase/migrations/`, `supabase/tests/database/`, `supabase/tests/concurrency/`, `supabase/tests/bench/`, `supabase/seed.sql`, `supabase/tests/fixtures/` | M1 a M9 com pgTAP, concorrência, medição e respostas de exemplo | 7 dias |
| B. Functions | `supabase/functions/dispatch-notifications/` | 3 moldes e testes | 0,5 dia |
| C. Negócios | `apps/negocios/` (inclusive `integration_test/`, onde ficam E60, E61 e o lado do salão de E62 e E63) | `clients`, `salon_booking`, agenda, rotas, seção, ARB, testes | 6 dias |
| D. App da cliente | `apps/cliente/lib/`, `apps/cliente/test/` | etiqueta, avisos, push, CLI-47, ARB, testes | 2 dias |
| E. Ponta a ponta e documentos | `apps/cliente/integration_test/`, `tools/e2e/`, `specs/008-*/` (o `supabase/README.md` fica com a frente A) | lado da cliente de E62 e E63, roteiros, pedidos ao orquestrador | 1,5 dia |

As frentes C e D começam contra as respostas de exemplo da fase 0 e trocam para o banco local
quando a frente A entregar a M5 (C) e a M8 (D).

## Dependências de design

As telas do Negócios seguem o padrão das NGW-01 a 05; as da cliente, as pranchas V2. O código
não inventa layout. Lista completa, com estados, em [contracts/app.md](contracts/app.md#telas-novas-e-mudadas).

| Prancha | O que precisa mostrar | Bloqueia |
|---|---|---|
| **NGW-20 Marcar: cliente** | busca nas fichas, "Cliente nova" com nome, celular e "outro país", celular existente com "Usar esta ficha" | frente C, fluxo de marcar |
| **NGW-21 Marcar: serviços e profissional** | até 5 serviços, opção, adicionais, profissional ou "Sem preferência"; a profissional só se vê | idem |
| **NGW-22 Marcar: dia e horário** | livres como no app, "Encaixe" com hora livre, confirmação de fora da jornada, conflito com o que atrapalha ("Ocupado" para outro salão), mais próximos | idem |
| **NGW-23 Marcar: revisão** | resumo no fuso do salão, marcas de encaixe e fora da jornada, recado interno, recusas | idem |
| **NGW-24 Clientes** | lista, busca, "Tem o app" ou "Sem app", "Pode ser a mesma cliente", estados | frente C, fichas |
| **NGW-25 Ficha da cliente** | dados, números, histórico, observação com o aviso, ações por papel, conflito da observação, conta excluída | idem |
| **NGW-26 Remarcar** | serviços fixos, profissional por serviço, livres e encaixe | frente C, remarcar |
| **NGW-27 Diálogos da ficha** | "Juntar" e "Apagar dados da cliente" com os estados | frente C, junção e apagamento |
| **CLI-47 Juntar histórico** (nova) | o pedido com o salão, os números e o prazo; aceito, recusado, vencido | frente D, CLI-47 |

Ajustes pequenos que o orquestrador leva às pranchas sem bloquear: na NGW-03, o botão "Marcar",
"sem app" e as marcas "Pelo salão" e "Encaixe" na legenda; na NGW-04, "Remarcar", o link para a
ficha, origem, quem marcou e o recado interno; a etiqueta "Marcado pelo salão" na CLI-40 e na
CLI-41; os três tipos na CLI-51; o texto da CLI-62.

## Testes

Detalhe por nível em [policies.md](contracts/policies.md#o-que-o-pgtap-prova) e
[contracts/app.md](contracts/app.md#testes-do-app); casos do WORKFLOW 4.5 por ação em
[research.md](research.md#r20-testes-e-casos-de-borda-de-fluxo-workflow-45-por-ação).

| Nível | O que prova |
|---|---|
| pgTAP | cada peça do inventário do R3 com a ficha sem conta; fichas, observação, papéis e "nada revela conta" (SC-006); marcar, encaixar e remarcar com cada regra do R6; horário de verão; avisos por origem; exclusão, resumo, cópia e apagamento (SC-008); junção; um registro por ação (SC-007); isolamento |
| contrato | uma resposta de exemplo por função e por recusa, lida pelos mappers |
| concorrência | os dez cenários do [quickstart](quickstart.md#4-disputa-de-horário-sc-002) (SC-002) |
| medição | lista, ficha, marcar e encaixar com 5.000 fichas (SC-003, SC-004) |
| functions | os três moldes; nada de recado, observação ou motivo no e-mail |
| unitário, ViewModel, widget | [contracts/app.md](contracts/app.md#testes-do-app) |
| E2E | E60 a E63 |
| no celular e na nuvem | [quickstart.md](quickstart.md#7-na-nuvem-staging) |
| QA com pessoas | SC-001 (45 s e 75 s) com a recepção de um salão do beta; SC-009 e SC-010 na conferência semanal |

Cobertura mínima de 80% em `domain` e `ui` e nas regras do banco.

## Ordem de entrega

| Fase | Entrega | Depende de | Estimativa |
|---|---|---|---|
| 0 | contratos no `horelia_core` e respostas de exemplo à mão | aprovação deste plano e P1 a P3 | 0,5 dia |
| 1 | M1 a M3 com pgTAP: cliente sem conta segura em todo o banco | fase 0; migrations da 009 na base | 2 dias |
| 2 | M4 e M5 com pgTAP: fichas, observação, marcar e encaixe; cenários 19 a 21, 23 a 26, 28; medição | fase 1 | 2,5 dias |
| 3 | M6 a M9 com pgTAP: remarcar, avisos, junção, apagamento, exclusão e cópia; cenários 22 e 27; `dispatch-notifications` | fase 2 | 2,5 dias |
| 4 | Negócios: `salon_booking` (NGW-20 a 23), agenda; **primeira entrega usável** | fase 2; pranchas NGW-20 a 23 | 3 dias |
| 5 | Negócios: `clients` (NGW-24, 25, 27) e remarcar (NGW-26) | fase 3; pranchas NGW-24 a 27 | 3 dias |
| 6 | app da cliente: etiqueta, avisos, push, CLI-47 | fase 3; prancha CLI-47 | 2 dias |
| 7 | E2E E60 a E63; revisão de segurança (`/security-review` e `supabase-security`); documentos | fases 1 a 6 | 1,5 dia |
| 8 | roteiro na nuvem com você | fase 7; "pode enviar" | 1 dia, com você |

A ida para a `main` segue a ordem de sempre: o banco da 008 sobe para a nuvem primeiro (depois do
da 009 e do "pode enviar"), e só então a function e os dois apps, porque chamam funções que ainda
não existem na nuvem.

## Decisões técnicas tomadas

Decididas pelo plano, sem pergunta ao dono (o porquê e as alternativas no [research.md](research.md)).

1. **Cliente sem conta na mesma `clients`**, com `profile_id` e `client_profile_id` opcionais e
   um gatilho que mantém os dois iguais (R1).
2. **Origem, quem marcou, encaixe e recado** gravados no agendamento; o papel fica no histórico
   (R2).
3. **Inventário de tudo o que lê a conta**, com o teste de cada peça; as que quebrariam são
   recriadas nas M2 e M3, antes de existir ficha sem conta (R3).
4. **Um ponto de contato** (`client_contact`) para nome e WhatsApp nas leituras do salão (R4).
5. **Livres iguais aos do app** pelas funções públicas da 005; o encaixe é outra entrada, com dia
   e hora locais e profissional obrigatória (R5).
6. **O que o encaixe pula e o que nunca pula**, num lugar só; a exclusão é a única juíza (R6).
7. **"Fora da jornada" calculado**, estendido ao dia fechado; só `fit_in` é gravado (R7).
8. **Pedido repetido** pela chave do salão; **trava da cliente** pela conta ou pela ficha;
   `for share` no salão e nas profissionais contra encerramento e desativação (R8).
9. **Outro horário da cliente** conferido só no mesmo salão (R9).
10. **Remarcar pelo salão num só lugar**, com um registro no histórico e um aviso (R10).
11. **Ficha**: busca com `search_fold` e dígitos, números contados na leitura, observação em
    tabela própria com 500 caracteres e conflito por `updated_at`, histórico só com os nomes dos
    campos (R11).
12. **Quem faz não recebe** aviso; a origem decide a marcação e o contexto decide a remarcação
    (R12).
13. **Junção** por pedido com prazo calculado, aceite que move os agendamentos e junta as
    observações, e o celular conferido no pedido e no aceite (R13).
14. **Nada revela conta**: o Negócios só lê as fichas do salão (R14).
15. **Exclusão e apagamento** por gatilho e função, com a cópia dos dados ampliada (R15).
16. **Papéis no banco**, com a mesma regra da 005 para "as clientes da profissional" (R16).
17. **Duas features novas no Negócios**, sem pacote compartilhado (R17).
18. **Nenhuma dependência nova** (R18).
19. **Plano em atraso** entra pela mesma porta da 005 quando a spec de assinatura existir (R19).
20. **Resposta P1 (A) sem mudança de código**: o limite de horários futuros que a cliente marca
    pelo app (`book_appointment_at`, em `20261126120500_add_client_booking_rpcs.sql`, spec 005) já
    conta os horários da conta naquele salão sem olhar a origem, então o que o salão marca entra
    na conta; a prova fica no pgTAP `173` (T030).

## O que esta spec divide com as specs 009 e 010

As regras da seção "Entre as specs 008, 009 e 010" do `specs/010-negocios-acesso-e-publicacao/plan.md`
valem para este plano (porta do salão, casca e menu, `AccessWatch`, `UnsavedChangesGuard`).

### Ordem sugerida: 009, depois 008, depois 010

- **009 antes da 008**: a 008 usa a leitura do catálogo do salão que a 009 cria no Negócios (para
  escolher serviços e profissionais) e as jornadas, folgas e desativações que a 009 deixa a dona
  mudar; as migrations da 008 vêm depois das da 009.
- **010 depois da 008**: a tabela de papéis da 010 (FR-016) repete a regra das fichas da 008, e o
  aviso no navegador da 010 conta com a 008 não gerar aviso ao salão do que ele mesmo marca; a
  navegação final do Negócios (que passa de duas para seis ou sete seções) é da 010.
- **O banco da 008 pode começar em paralelo com as telas da 009**: os arquivos são outros. O que
  não pode é a 008 e a 009 recriarem a mesma função ao mesmo tempo (lista abaixo).

### O que é compartilhado e quem é dono

| Peça | Dono | O que a 008 faz | O que a outra não deve duplicar |
|---|---|---|---|
| leitura do catálogo do salão no Negócios (serviços, opções, adicionais, equipe) | 009 | usa | a 008 não cria outra; se vier antes da 009, usa `get_public_place` |
| jornadas, folgas, desativação e regras da agenda | 009 | lê pelo cálculo da 005 | a 009 não muda o encaixe; o encaixe vale com qualquer regra |
| lista de horários atingidos ao mudar jornada ou desativar (009) | 009 | depois que as duas estiverem na `main`, ganha "Remarcar" levando à NGW-26 (tarefa da 008) | a 009 não cria uma remarcação própria |
| papéis e o que cada um vê (010, FR-016) | 008 para as fichas; 010 para o resto | decide a linha das fichas | a 010 só repete a regra |
| segundo fator da dona e da gerência (010) | 010 | todas as funções da 008 passam por `private.require_salon_member`, onde a 010 põe a conferência (005: "P4: the second factor ... enters here") | a 008 não confere segundo fator por conta própria |
| aviso ao salão no navegador (010, US-107) | 010 | não gera `establishment_new_appointment` nem `establishment_appointment_rescheduled` para o que a equipe faz | a 010 não filtra de novo por quem marcou |
| barra do topo do Negócios (`NegociosTopBar`, `NegociosSection`) e `app_router.dart` | 010 (navegação final) | acrescenta "Clientes" e as rotas da [contracts/app.md](contracts/app.md#rotas-novas-appsnegocioslibapprouterapp_routerdart) | cada spec acrescenta as suas rotas; quem vier depois resolve o conflito de arquivo por rebase |
| funções recriadas pela 008 (`appointments_guard_change`, `appointment_items_guard_change`, `audit_appointments`, `appointment_flags`, `salon_agenda_at`, `salon_appointment_at`, `agenda_conflicts`, `signal_appointment`, `schedule_reminder`, `notify_appointment_change`, `notify_appointment_created`, `appointment_json`, `notification_text`, `push_kinds`, `push_data`, `export_agenda_data`, `account_data_export`) | quem vier depois | recria a partir do corpo que estiver na `main` | se a 009 ou a 010 precisar recriar uma delas (por exemplo, `account_data_export` para os dados de quem saiu da equipe), parte do corpo da última migration aplicada; o orquestrador confere na integração |
| `notification_kind` e os canais | 005/006 | 3 valores novos | a 010 acrescenta o canal do navegador sem mudar os tipos |
| tela de primeiros passos (010) | 010 | nenhum item da 008 é obrigatório para a análise | n/a |

### Passagens da spec 005 que esta spec substitui

Texto exato de hoje e o texto novo, para o orquestrador aplicar depois da aprovação.

1. **Premissa** (`specs/005-agenda-e-agendamento/spec.md`, seção "Assumptions"):
   - Hoje: `- **O salão não remarca no MVP:** se precisar mudar, cancela com motivo e a cliente marca
     de novo (Q1).`
   - Novo: `- **O salão remarca pela spec 008:** troca dia, hora e profissional de cada serviço, e a
     cliente com conta recebe "Seu horário mudou" (spec 008, US-083).`
2. **Fora do escopo**:
   - Hoje: `- Encaixar cliente com ficha pelo salão, remarcar pelo salão, passar o horário para outra
     profissional, arrastar horários, cadastrar cliente sem app e juntar fichas (spec do
     Negócios, Q1 e Q7).`
   - Novo: `- Arrastar horários na agenda. Encaixar com ficha, remarcar pelo salão, passar o horário
     para outra profissional, cadastrar cliente sem app e juntar fichas passaram para a spec 008.`
3. **FR-020**:
   - Hoje: `- **FR-020**: O primeiro agendamento da cliente num salão DEVE criar a ficha dela naquele
     salão, ligada à conta (Q7). O sistema NÃO DEVE ligar a conta, pelo celular, a uma ficha
     que o salão criou (spec 003, FR-020).`
   - Novo: `- **FR-020**: O primeiro agendamento da cliente pelo app num salão DEVE criar a ficha dela
     naquele salão, ligada à conta (Q7), se ela ainda não tiver uma. O salão também cria fichas,
     sem conta (spec 008, US-081). O sistema NÃO DEVE ligar a conta, pelo celular, a uma ficha
     que o salão criou (spec 003, FR-020): a ficha sem conta só passa para a conta com o aceite
     da cliente no app (spec 008, US-086).`
4. **FR-052**, tabela de situações: duas mudanças.
   - Na linha `| (novo) | confirmado | cliente | horário livre (FR-013) |`, a coluna "Quem" passa a
     `cliente; dona, gerência ou profissional (na própria agenda), pelo salão (spec 008, FR-001 e
     FR-007)` e a coluna "Quando" a `horário livre (FR-013), ou encaixe pelo salão (spec 008)`.
   - Linha nova, logo depois da remarcação pela cliente:
     `| confirmado, presença confirmada | confirmado (no horário novo, com a mesma ou outra profissional) | dona, gerência, profissional do horário (só para a própria agenda) | remarcar pelo salão, antes do início (spec 008, FR-011 e FR-014) |`
5. **Q7**, depois da linha "**Custo:** recomendado: baixo...", uma nota:
   `**Atualização (spec 008, 02/12/2026):** o salão também cria ficha sem conta (nome e celular), e
   a ficha sem conta só passa para a conta com o aceite da cliente no app (escolhas 2, 3 e 5 da
   spec 008).`
6. **Q1**, no fim da recomendação ("Ficam para a spec do Negócios: encaixar uma cliente com ficha,
   remarcar pelo salão, editar regras, jornadas e catálogo, comanda e caixa."), uma nota:
   `**Atualização (02/12/2026):** encaixar e remarcar pelo salão estão na spec 008; regras,
   jornadas e catálogo, na spec 009.`

### Outros documentos que mudam (pedidos ao orquestrador)

| Documento | O que diz | O que passa a dizer |
|---|---|---|
| `docs/product/decisions.md`, linha AGP | "encaixe por cima só para dona e profissional, com alerta" | encaixe é marcar fora das regras públicas, nunca por cima (spec 008, escolha 1); a mesma correção que a 005 já apontou |
| `docs/product/decisions.md` | sem as escolhas da 008 | as 8 respostas de 02/12/2026 e as respostas P1 a P3 deste plano |
| `docs/architecture/ARCHITECTURE.md`, matriz da seção 5 | profissional vê nome e WhatsApp; "encaixe depois" | profissional vê as fichas das clientes dela com histórico e observação; encaixe e remarcar pelo salão na spec 008 |
| `docs/architecture/ARCHITECTURE.md`, modelo de dados | `clients` sempre com conta | ficha com ou sem conta, `client_notes`, `client_merge_requests`, colunas novas de `appointments` |
| `docs/ROADMAP.md`, Fase 4 | itens de encaixe e ficha sem dono | apontam para a spec 008 |
| spec 009, "Dependências" | "Spec 008: se trouxer a remarcação pelo salão, a lista de horários atingidos ganha remarcar" | trouxe: a lista ganha "Remarcar" levando à NGW-26, como tarefa da 008 depois das duas na `main` |
| spec 010, premissas | "se a 010 separar recepção de gerência..." (na spec 008) | resolvido: não separa; a 008 já está escrita assim |
| spec 005, `contracts/avisos-e-tarefas.md` | oito tipos de aviso (mais os da 007) | três tipos novos e a regra "quem faz não recebe" ([avisos.md](contracts/avisos.md)) |
| spec 005, `contracts/rpc-salao.md` | detalhe e agenda sem origem | chaves novas ([rpc-salao.md](contracts/rpc-salao.md#leituras-da-005-que-mudam-m3-m6)) |
| spec 006, CLI-62 | descrição de "Confirmações e lembretes" | cita os horários marcados ou mudados pelo salão |
| `CLAUDE.md`, seção 2 | spec 008 em rascunho | estado da 008; seção 5 com os cenários de concorrência novos e o arquivo de medição |
| `docs/engineering/WORKFLOW.md`, 4.5 | casos da 005 a 007 | os casos da 008 ([R20](research.md#r20-testes-e-casos-de-borda-de-fluxo-workflow-45-por-ação)) |
| marcação pelo app (005, `book_appointment_at`) | lê o salão sem trava | ponto para avaliar: a mesma brecha do encerramento que o R8 fecha para o salão |

## O que o dono faz fora do código

Nenhuma chave entra no plano, no repositório nem no chat. Nenhuma chave nova é necessária.

1. **Aprovar este plano e responder P1 a P3** ([escolhas-do-plano.md](checklists/escolhas-do-plano.md)).
2. **Pranchas** NGW-20 a NGW-27 e CLI-47 ([Dependências de design](#dependências-de-design)),
   aprovadas antes das tarefas de tela das fases 4 a 6.
3. **Textos dos avisos** ([avisos.md](contracts/avisos.md#textos-pt-br-hora-no-fuso-do-salão-rascunho-para-o-dono-aprovar))
   e do aviso da observação.
4. **Advogado**: base legal da ficha sem conta, observação na cópia dos dados (escolha 8) e o papel
   de operadora da Horélia, junto com os outros pontos do `CLAUDE.md`, seção 13.
5. **Uma recepção do beta** para medir o SC-001 (45 s e 75 s) e a conferência semanal do SC-009 e do
   SC-010.

## Rastreio dos requisitos

| Requisitos | Onde |
|---|---|
| FR-001, FR-002 | M5 (`book_appointment_by_establishment`, livres da 005); NGW-20 a 23 |
| FR-003, FR-004 | M2 (colunas); M5 (gravação); NGW-23 (recado) |
| FR-005 | M2 (`appointments_salon_request_key`); M5; cenário 25 |
| FR-006 | M2 (`clients_unlinked_phone_key`); M4 (`create_salon_client`); NGW-20; cenário 28 |
| FR-007 a FR-010 | M5 (`fit_in_appointment`, R6); M3 (`outside_schedule` em dia fechado); `174`; cenários 19 a 26 |
| FR-011, FR-012 | M6; NGW-26; `175` |
| FR-013, FR-014 | funções da 005 sem mudança; M6; `125`, `175` |
| FR-015, FR-016 | M4 (`list_salon_clients`, `get_salon_client`); NGW-24, NGW-25; `171` |
| FR-017 | M4 (`client_notes`, `save_client_note`); NGW-25; `172` |
| FR-018, FR-019 | M4 (`update_salon_client`, `client_record_access`); `171` |
| FR-020 | M2 e M4 (sem colunas de saúde); NGW-25 (aviso) |
| FR-021 | M9 (`erase_salon_client`); NGW-27; `177` |
| FR-022 | M4 (só fichas do salão, R14); `171` (SC-006) |
| FR-023, FR-024 | M4 (`possible_duplicate`, tabela); M8; NGW-27; CLI-47; `178` |
| FR-025 | M3 (`appointment_json`); CLI-40, CLI-41 |
| FR-026 a FR-029 | M3 (sem conta, nada); M7 (tipos, textos, regras); `dispatch-notifications`; `176` |
| FR-030 | sinais da 005 (M3 protege o sem conta); `129` |
| FR-031 | M2 (`clients_audit`), M4 (`client_notes_audit`), M5 (`audit_appointments`), M6 (registro da remarcação); `060`, `175` (SC-007) |
| FR-032 | códigos de [rpc-salao.md](contracts/rpc-salao.md#códigos-de-recusa-novos-p0001); `failure_messages.dart` |
| FR-033 | [contracts/app.md](contracts/app.md); R20 |
| FR-034, FR-035 | RLS e GRANT ([policies.md](contracts/policies.md)); `070`, `000` |
| FR-036 | M5 e M6 (`assert_bookable_establishment`, R19) |
| FR-037 | eventos sem dado pessoal ([app.md](contracts/app.md#medição-posthog-adr-0023)); nada nos sinais e avisos |
| FR-038, FR-039 | M9; `177` (SC-008) |
| FR-040 | textos do Negócios (aviso da observação e do recado) |
| FR-041 | testes de widget e a revisão de acessibilidade das NGW-20 a 27 |
| FR-042, SC-003, SC-004 | `supabase/tests/bench/measure_clients.psql` |
| SC-001 | evento `salon_booking_done` (`duration_ms`) e QA com uma recepção do beta |
| SC-002 | cenários 19 a 28 |
| SC-005 | sinais da 005; E62 |
| SC-006 | `171`, `070` |
| SC-007 | `060`, `125`, `175` |
| SC-008 | `177` |
| SC-009, SC-010 | conferência semanal do beta (`agenda_consistency_report` da 005 continua) |

## Complexity Tracking

Nenhuma violação da constitution a justificar.
