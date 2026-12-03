# Implementation Plan: Agenda e agendamento de verdade, iguais nos dois lados

**Branch**: `005-agenda-e-agendamento` (sem branch do Spec Kit: trunk-based) | **Date**: 23/11/2026 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/005-agenda-e-agendamento/spec.md`

**Status**: aprovado pelo dono em 24/11/2026, com a recomendação de cada pergunta (P1 a P11).

## Resumo para o dono

- **O banco passa a ser a agenda.** Cada horário marcado, bloqueio do salão e folga vira um
  compromisso na agenda da profissional, e o banco não deixa existir dois ao mesmo tempo
  (ADR-0006). Os horários livres, o marcar, o remarcar, o cancelar, a presença e o fechar
  são funções do banco; o app só mostra (regra 17).
- **O app da cliente não muda de cara.** As telas da spec 002 trocam a demonstração pela
  agenda real, atrás das mesmas interfaces. Ganham só as etiquetas "Cancelado pelo salão",
  "Não compareceu" e "A confirmar pelo salão" e os avisos de recusa do design system.
- **O salão ganha uma agenda na web** (Q1), no Horélia Negócios: entrar, escolher o salão,
  ver o dia e a semana por profissional ao vivo, bloquear e liberar horário, cancelar com
  motivo, marcar "concluído" ou "faltou". Antes do código, uma rodada curta de desenho
  com quatro pranchas para você aprovar.
- **Ao vivo:** uma mudança de um lado aparece no outro em até 5 s, por um sinal sem dado
  pessoal; cada tela busca de novo o que pode ver.
- **Avisos:** o servidor agenda cada lembrete e aviso uma vez. Saem primeiro na lista do
  app; o e-mail liga quando o domínio estiver confirmado; WhatsApp e push depois (Q2).
- **Lista de espera:** quando abre uma vaga, todas as que servem são avisadas juntas, e
  quem confirmar primeiro fica.
- **Prova:** testes do banco para cada regra e cada papel, uma disputa real com 10
  pedidos ao mesmo tempo (passa um), testes de fuso com horário de verão, medição de
  tempo e testes de ponta a ponta no Android e na web.
- **Tamanho:** cerca de 4 a 5 semanas de trabalho, em fases que já entregam valor (a agenda
  real no app da cliente vem antes da web do salão). Onze perguntas, todas com
  recomendação.

## Summary

Requisito principal: trocar a agenda de demonstração da spec 002 pela agenda de verdade,
igual para a cliente e para o salão, com as regras no banco (constitution II), sem
redesenhar as telas da cliente, e dar ao salão a superfície mínima da Q1.

Abordagem técnica (decisões em [research.md](research.md)):

- **9 tabelas novas** em `public` e 1 em `private`, **13 tipos enumerados**, uma fila
  `pgmq` e 4 tarefas do `pg_cron`, em **13 migrations** depois das da spec 004
  ([data-model.md](data-model.md)).
- **33 funções** para os apps: 22 da cliente (3 também para convidada), 9 do salão e 2 só
  da `service_role` ([contracts/](contracts/)).
- **Exclusão `EXCLUDE USING gist`** em `agenda_blocks` por dono da agenda (a conta da
  profissional, ou o registro dela sem login), cobrindo todos os salões em que ela atende.
- **Histórico** por trigger no `audit_log` da spec 001 (ADR-0025), um registro por ação.
- **Tempo real** por sinais do Broadcast do banco em canais privados (ADR-0029).
- **Avisos** agendados no banco, entregues na lista do app por uma tarefa a cada minuto e
  por e-mail pela Edge Function `dispatch-notifications` (ADR-0030), reaproveitando o
  `pg_net`, o Vault e a pilha de functions do ADR-0027 (spec 003).
- **App da cliente**: implementações reais de 4 repositórios, com mudanças aditivas nas
  entidades ([contracts/app.md](contracts/app.md)).
- **Horélia Negócios**: app novo em Flutter web, com as 3 telas da Q1, a conta tirada para
  `packages/horelia_auth` (regra de extração) e publicação na web (ADR-0031, P6).

## Technical Context

**Language/Version**: SQL e PL/pgSQL no Postgres 17 do Supabase; TypeScript no Deno 2 (uma
Edge Function); Dart 3 e Flutter do `.fvmrc` (3.47.9) nos dois apps e nos pacotes.

**Primary Dependencies**: Supabase (Auth, Postgres, Realtime, Edge Functions, `pg_cron`,
`pgmq`, `btree_gist` já instalados, ADR-0021); `pg_net`, Vault, `zod` e `supabase-js` do
ADR-0027; Patrol do ADR-0026; no app, os pacotes já decididos (ADR-0020, ADR-0019,
ADR-0016). Nenhum pacote Dart novo. Hospedagem da web do Negócios e a ferramenta de
publicação: ADR-0031 (P6).

**Storage**: Postgres do Supabase: tabelas em `public` (API) e `private` (fora da API); fila
`agenda_openings` no schema do `pgmq`; segredos do `pg_cron` no Vault.

**Testing**: pgTAP (`npx supabase test db`), roteiro de concorrência com várias sessões
`psql`, medição com `explain analyze`, `deno test`, `test`/`mocktail`, `bloc_test`,
`flutter_test`, `alchemist` (goldens), Patrol no Android e `integration_test` no Chrome.

**Target Platform**: app da cliente no Android (`dev`, `stg`) e iPhone (quando a fase Apple
da spec 003 existir); Horélia Negócios no navegador (computador e celular, instalável),
ADR-0013; o projeto único do Supabase na nuvem, no papel de staging (ADR-0021).

**Project Type**: app móvel + app web + backend gerenciado (banco, funções, tempo real).

**Performance Goals**: horários de um dia < 1 s, mês < 1,5 s, próximo horário de 20 cartões
< 1,5 s (SC-003); marcar, remarcar e cancelar < 2 s (SC-004); mudança no outro lado em até
5 s (SC-005); avisos até 5 min depois da hora (SC-006); vaga avisada em até 2 min (SC-007);
no volume da meta de 6 meses com folga de 10 vezes (FR-070).

**Constraints**: toda regra de agenda e de acesso no banco; `SECURITY DEFINER` com
`search_path = ''`; GRANT explícito; recusa como código `snake_case` (ADR-0019); nenhum
dado pessoal em log, aviso, sinal ou análise de uso (FR-065); o app só com a chave
publicável; o Claude nunca aplica migration nem publica function na nuvem.

**Scale/Scope**: 25 salões, 10 profissionais cada, 1.500 agendamentos por mês, picos de 50
pessoas ao mesmo tempo; 13 migrations, 13 arquivos pgTAP novos e 5 ampliados (`000`,
`001`, `060`, `070` e o `115_public_shape` da 004, achado F5), 1 Edge
Function, 4 repositórios reais no app da cliente, 1 app novo com 3 telas e 4 componentes
novos no `horelia_ui`.

Nada ficou como NEEDS CLARIFICATION: o que os documentos não fecham virou pergunta (P1 a
P11), com a recomendação já usada no desenho.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano cumpre | Situação |
|---|---|---|
| I. Isolamento | Toda tabela com `establishment_id` nasce com RLS, políticas e GRANT na mesma migration e ganha a sua seção em `070_isolation` (A não lê nem escreve B; profissional não vê colega; cliente não vê outra). `profile_notification_preferences` é da conta (como `profiles`) e `private.notification_channels` é da plataforma: RLS e teste de acesso próprios ([policies.md](contracts/policies.md)). O tempo real é autorizado por RLS em `realtime.messages`. | ok |
| II. Regra crítica no banco | Horários livres, marcar, remarcar, cancelar, presença, fechar, bloquear, lista de espera e transições: só por função; nenhum `insert`/`update`/`delete` direto. Conflito impedido pela exclusão em `agenda_blocks`, provado por disputa real com 10 conexões. | ok |
| III. Teste junto | Cada migration entra com o seu pgTAP no mesmo commit; concorrência, fuso e desempenho com roteiro próprio; ViewModel, widget e golden no app; E2E dos fluxos críticos; casos do WORKFLOW 4.5 por ação ([Testes](#testes)). | ok |
| IV. Spec antes do código | Spec aprovada em 23/11/2026; este plano espera a aprovação; as lacunas são perguntas numeradas, e as diferenças com outros documentos estão listadas, sem suposição silenciosa. | ok |
| V. Dinheiro, tempo e idioma | Centavos em `bigint`; instantes em `timestamptz`; todo dia, período, prazo e silêncio no fuso IANA do salão; nenhum cálculo com o fuso ou o relógio do aparelho (o cálculo recebe `p_now`); código e banco em inglês; textos das telas no ARB; textos dos avisos em pt-BR no servidor (research R17). | ok |
| VI. Experiência completa e acessível | Telas da cliente sem redesenho; estados novos com os componentes DS-06; o Negócios só com tokens e componentes do `horelia_ui`, depois das pranchas aprovadas, com carregando, vazio, sem internet, erro e sem permissão, foco pelo teclado, leitor de tela e fonte ampliada. | ok |
| VII. Segurança e privacidade | Nenhum segredo no app ou no repositório; convidada só nas 3 funções de horários; recado (pode ter saúde) só para a cliente e a equipe com acesso, nunca em log, aviso ou sinal, apagado na exclusão; sinais sem dado; motivo interno do salão só no histórico; agendamentos e regras auditados; revisão de segurança antes da `main`. | ok |
| VIII. Mudança controlada | 13 migrations versionadas, cada uma no seu commit; ADR-0029 a ADR-0031 dos rascunhos; ADR-0006 vira aceito; o real atrás da chave da Q12 da spec 004 até ficar pronto. | ok |
| IX. Simplicidade | Nenhum serviço novo além do Supabase e da hospedagem da web que a Q1 exige (ADR-0031); `pgmq` só onde ele é a peça certa; sem API própria; sem cache de horários livres (só como plano B medido). | ok |

Reavaliado depois do desenho (data-model e contratos): continua tudo ok. Nada a justificar
em Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/005-agenda-e-agendamento/
├── spec.md
├── plan.md                    # este arquivo
├── research.md                # decisões R1 a R25, respostas do checklist e rascunhos dos ADRs 0029 a 0031
├── data-model.md              # tipos, tabelas, máquina de situações, avisos, triggers e tarefas
├── quickstart.md              # como provar no banco local, nos apps, na nuvem e de ponta a ponta
├── contracts/
│   ├── rpc-cliente.md         # funções do app da cliente e códigos de recusa
│   ├── rpc-salao.md           # funções da agenda do salão
│   ├── policies.md            # RLS, GRANT, helpers e autorização do tempo real
│   ├── avisos-e-tarefas.md    # avisos, Edge Function, pg_cron, fila e sinais
│   ├── app.md                 # o que muda nos apps e nos pacotes
│   └── entradas-da-004.md     # o que esta spec usa e acrescenta da spec 004
├── checklists/
│   ├── requirements.md
│   └── agenda-e-sincronia.md
└── tasks.md                   # /speckit-tasks (não faz parte deste plano)
```

### Source Code (repository root)

```text
supabase/
├── migrations/                       # 13 migrations, na ordem abaixo
├── functions/
│   └── dispatch-notifications/       # index.ts, templates/, testes (deno test)
├── tests/
│   ├── database/
│   │   ├── 120_booking_rules.test.sql ... 132_jobs.test.sql
│   │   ├── 060_audit_log.test.sql    # ampliado: ações desta spec
│   │   ├── 070_isolation.test.sql    # ampliado: uma seção por tabela
│   │   └── 001_helpers.test.sql      # ampliado: salão com agenda, cliente, relógio por parâmetro
│   ├── concurrency/                  # run.sh e os cenários da disputa (SC-001)
│   └── bench/                        # run.sh e o gerador do volume do SC-003
├── seed.sql                          # regras, cliente e agendamentos de teste (só local)
└── config.toml                       # [functions.dispatch-notifications] verify_jwt = false

apps/cliente/lib/features/
├── booking/data/                     # SupabaseAvailabilityRepository, SupabaseBookingRepository, AgendaService, DTOs
├── appointments/data/                # SupabaseAppointmentsRepository, DTOs, mapeadores
├── notifications/data/               # SupabaseNotificationsRepository
└── home/domain/use_cases/            # GetHomeFeed

apps/negocios/                        # app novo (Flutter web): access/ e agenda/ (contracts/app.md)

packages/
├── horelia_auth/                     # novo: conta da spec 003, usada pelos dois apps
├── horelia_data/lib/src/realtime/    # HoreliaRealtime
├── horelia_core/                     # ConflictCodes novos
└── horelia_ui/lib/src/components/    # HAgendaTimeline, HAgendaEntry, HAgendaWeekCell, HSidePanel

.github/workflows/
├── checks.yml                        # job Supabase: roteiro de concorrência; Flutter inclui apps/negocios
├── main.yml                          # job negocios-web (P6)
└── e2e.yml                           # cenários E20 a E25
```

**Structure Decision**: o banco em `supabase/` e os apps em `apps/`, como o `CLAUDE.md`
(seção 4). A conta vai para `packages/` porque o segundo app precisa dela (regra de
extração). Os arquivos pgTAP seguem a faixa 120 a 139 (a numeração da 004 confirma).

## Desenho em uma página

| Tabela | Para que serve | Quem lê | Como se escreve |
|---|---|---|---|
| `establishment_booking_rules` | regras da agenda (EST-06), padrões da Q8 | equipe; público pelas leituras da 004 | nasce com o salão; `update_booking_rules` |
| `agenda_blocks` | tudo que ocupa a agenda da profissional | dona e gerência; a profissional, os dela | funções da agenda; trigger das ausências da 004 |
| `clients` | ficha da cliente no salão (Q7) | dona e gerência; profissional, as clientes dela | primeiro `book_appointment` |
| `appointments` | o agendamento, com as regras do momento | a cliente; dona e gerência; profissional do horário | funções da cliente e do salão |
| `appointment_items` | cada serviço, congelado, com quem atende | idem | idem |
| `waitlist_entries` | lista de espera, uma entrada por dia | a cliente | `join_waitlist`, `leave_waitlist`, marcar |
| `profile_notification_preferences` | antecedência padrão do lembrete | a cliente | `save_notification_preferences` |
| `notifications` | cada aviso, com a hora de sair | a cliente, os dela já entregues | triggers; tarefa do minuto |
| `notification_deliveries` | cada envio por canal de fora | ninguém pela API | tarefa do minuto; funções da `service_role` |

```mermaid
sequenceDiagram
  autonumber
  participant C as App da cliente
  participant DB as Postgres (funções e triggers)
  participant RT as Realtime (sinal)
  participant N as Agenda do salão (web)
  C->>DB: get_available_slots(salão, serviços, dia)
  DB-->>C: horários livres (fuso do salão)
  C->>DB: book_appointment(..., request_id)
  DB->>DB: confere tudo, trava a cliente, grava blocos (exclusão), congela regras
  DB-->>C: agendamento confirmado
  DB->>RT: sinais client:<cliente> e agenda:<salão>
  RT-->>N: agenda_changed (dia, profissional)
  N->>DB: get_salon_agenda(salão, dia)
  DB-->>N: o horário novo, com nome e WhatsApp da cliente
```

## Ordem das migrations

Depois das migrations das specs 001 (1 a 9), 003 (10 a 15) e 004. Cada migration é um
commit próprio (`feat(db): ...`), com o seu teste no mesmo commit; a ordem existe porque
as tabelas vêm antes das funções e as funções antes dos triggers que dependem delas.

| # | Nome | Conteúdo | Teste | Cobre | Depende de |
|---|---|---|---|---|---|
| 1 | `add_agenda_types_and_booking_rules` | os 13 tipos; `establishment_booking_rules` com os padrões da Q8, trigger em `establishments` e linhas dos salões existentes; `client` na `check` do `audit_log`; `private.local_instant` e ajudantes de fuso; RLS, políticas, GRANT, histórico | `120`, `000` | FR-001, FR-002, FR-066 | spec 001 |
| 2 | `add_agenda_blocks` | `agenda_blocks` com a exclusão; `agenda_owner_of` (`my_staff_member_ids` já vem da 004, migration C5, e é reaproveitado: achado F2); triggers de dono, guarda e regras do bloco; espelho das ausências da 004 (com cópia das existentes e recusa da Q5); recusa da P1 (fechamento e retirada da abertura no feriado por cima de horário marcado, achado F4); re-chaveamento em `staff_members`; histórico dos bloqueios | `121`, `070` | FR-022, FR-028, FR-058 | 004 (`staff_members`, ausências) |
| 3 | `add_appointments_and_clients` | `clients`, `appointments`, `appointment_items`; máquina de situações e colunas congeladas; ajudantes das políticas; histórico; RLS, políticas, GRANT | `125`, `060`, `070` | FR-016, FR-020, FR-052, FR-053, FR-056 | 2; 004 (`services`) |
| 4 | `add_waitlist_and_notification_tables` | `waitlist_entries`, `profile_notification_preferences`, `notifications`, `notification_deliveries`, `private.notification_channels`; fila `agenda_openings`; RLS, políticas, GRANT | `127`, `128` (base), `070` | FR-040, FR-045, FR-049, FR-050 | 3 |
| 5 | `add_availability` | `resolve_booking_lines`, faixas do salão e da jornada, `compute_slots`, `day_levels`, `nearest_slots`, `assign_staff`, próximo horário e "tem horário no dia"; as 3 funções públicas (também `anon`) | `122`, `130`, `000` | FR-003 a FR-011, FR-015, FR-067, FR-070 | 2, 3; 004 (horários, jornadas, fechamentos, feriados) |
| 6 | `add_client_booking_rpcs` | marcar, ler, cancelar, remarcar (e os horários para remarcar), presença, lembrete, lista de espera, avisos, preferência e canais | `123`, `124`, `127`, `128`, `070`; concorrência | FR-012 a FR-021, FR-035 a FR-040, FR-043, FR-045, FR-051, FR-055, FR-062 | 5 |
| 7 | `add_salon_agenda_rpcs` | `list_my_establishments`, `get_salon_agenda`, `get_salon_appointment`, bloquear, liberar, cancelar pelo salão, `close_appointment`, `update_booking_rules`, `get_attendance_metrics` | `126`, `060`, `070` | FR-023 a FR-028, FR-054 (à mão), FR-056, SC-011 | 6 |
| 8 | `add_notification_scheduling` | `notify`, lembrete pela Q8, silêncio, texto em pt-BR; triggers em `appointments`; entrega na lista do app; `claim` e `finish` da `service_role`; `kick` por `pg_net` e Vault | `128`, `000` | FR-036, FR-045 a FR-050 | 4, 6; 003 (`pg_net`, Vault) |
| 9 | `add_waitlist_offers` | triggers que põem a vaga na fila (blocos e tabelas da 004); rodada; conferência na hora da entrada nova | `127` | FR-041, FR-042, FR-044 | 8 |
| 10 | `add_agenda_realtime` | `can_listen_topic`, política em `realtime.messages`, triggers com `realtime.send` | `129` | FR-030, FR-033, FR-034 | 3, 4 |
| 11 | `add_agenda_jobs` | fechamento automático e aviso das 21h; limpeza dos envios; as 4 tarefas do `pg_cron` | `132` | FR-048, FR-054, SC-006 | 8, 9 |
| 12 | `add_account_and_closing_effects` | trigger da exclusão da conta em `profiles`; `close_establishment` recriada (Q6); `count_upcoming_appointments` e `export_agenda_data`; relatórios do SC-011 e do SC-012 | `131`, `060` | FR-059, FR-060, FR-064, SC-012 | 003 (`erase_account` e os dois stubs); 001 |
| 13 | `fill_availability_in_public_reads` | as funções de leitura pública da 004 recriadas com o próximo horário, os combinados, `accepts_no_preference` e os filtros "hoje" e "amanhã" | `122` (cartões) | FR-009, FR-010 | 5; 004 (funções de leitura) |

Regras de toda migration que cria tabela, conferidas pelas guardas de `000_foundation`:
`enable row level security`, as políticas com `to authenticated` e `(select auth.uid())`,
`grant` por papel, nada para `anon` em tabela, nenhum `insert`/`delete` direto.

## Como as migrations e a function chegam à nuvem

Igual às specs 001 e 003:

1. Tudo é escrito e testado no banco local (Docker com `dockerd` na sessão do Claude; sem
   Docker, a prova fica com o CI, e isso é avisado).
2. A frente trabalha na worktree dela; o orquestrador leva para a `main` só quando a
   cadeia inteira passa no local, porque todo push na `main` aplica migrations na nuvem e
   migration aplicada não se edita.
3. No push, o `checks.yml` roda pgTAP, lint, o roteiro de concorrência e o `deno test`; só
   então o `main.yml` aplica as migrations (`--dry-run` antes) e publica a
   `dispatch-notifications`, com as credenciais do Environment `staging`.
4. As migrations 12 e 13 só entram depois das specs 003 e 004 na nuvem (dependem de
   funções delas).
5. Sem os segredos do Vault e da function, a lista do app funciona e o e-mail espera;
   nada falha.

## Testes

### Por nível

| Nível | O que prova | Onde |
|---|---|---|
| pgTAP | regras, papéis, isolamento, transições, constraints, fuso, avisos, tarefas, autorização do tempo real | arquivos 120 a 132, 060 e 070 ([quickstart.md](quickstart.md#3-o-que-cada-arquivo-pgtap-prova)) |
| concorrência | SC-001 em cada combinação, com 10 conexões ao mesmo tempo | `supabase/tests/concurrency/`, no CI |
| desempenho | SC-003 e SC-004 no volume do beta com folga de 10 vezes | `supabase/tests/bench/`, sob demanda |
| function | `dispatch-notifications`: segredo, `zod`, idempotência, repetição, teto, nenhum dado pessoal no console | `deno test` |
| unitário | mapeadores, repositórios reais (servidor falso), `GetHomeFeed`, `HoreliaRealtime`, `horelia_auth` | `test` + `mocktail` |
| ViewModel | todo Cubit tocado ou novo, em todos os estados (inclui recusas novas e sinais) | `bloc_test` |
| widget | telas tocadas da cliente (estados novos) e as 3 do Negócios (carregando, vazio, sem internet, erro, sem permissão, sucesso), fonte 2,0 e leitor de tela | `flutter_test` |
| golden | os 4 componentes novos do `horelia_ui`, fonte 1,0 e 2,0 | `alchemist` |
| E2E | E20 a E25 ([quickstart.md](quickstart.md#9-ponta-a-ponta-ci-e2eyml-da-spec-003)) | Patrol (Android) e `integration_test` (Chrome), contra a pilha local |

Cobertura mínima de 80% em `domain` e `ui` dos dois apps e nas regras do banco.

### Os testes de banco do WORKFLOW 4.2

| Teste | Onde |
|---|---|
| A não lê nem altera linhas do B, por tabela | `070_isolation` |
| `anon` só lê o que é público | `000_foundation`, `122` (as 3 funções), `070` |
| duas reservas simultâneas, uma passa | roteiro de concorrência |
| profissional em dois salões: ocupado num some no outro | `122`, `126`, concorrência |
| transição inválida é rejeitada | `125` |
| hold de sinal expirado | não se aplica no MVP sem sinal (spec, Diferenças) |
| política aceita fica congelada | `123`, `124` (prazo e tolerância do momento) |

### Casos de borda de fluxo (WORKFLOW 4.5), por ação

"sim" = tem teste; "n/a" = não se aplica (motivo na nota).

| Ação (tela) | Voltar durante | Toque duplo | Controles | Falha | Trocar escolha | Por link | Parâmetro ruim | Convidada | Disputa | Fuso |
|---|---|---|---|---|---|---|---|---|---|---|
| marcar (CLI-33) | sim | sim | sim | sim | sim | sim | sim | sim | sim | sim |
| entrar na lista (CLI-36) | sim | sim | sim | sim | sim | sim | sim | sim | n/a¹ | sim |
| cancelar (CLI-42) | sim | sim | sim | sim | n/a² | sim | sim | sim | sim³ | sim |
| remarcar (CLI-43) | sim | sim | sim | sim | sim | sim | sim | sim | sim | sim |
| presença (CLI-41) | sim | sim | sim | sim | n/a² | sim | sim | sim | n/a¹ | sim |
| lembrete (CLI-46) | sim | sim | sim | sim | n/a² | sim | sim | sim | n/a¹ | sim |
| sair da lista (CLI-40) | sim | sim | sim | sim | n/a² | n/a⁴ | n/a⁴ | sim | n/a¹ | n/a⁵ |
| "Quero a vaga" (CLI-51) | sim | sim | sim | sim | n/a² | sim | sim | sim | sim | sim |
| entrar no Negócios (NEG-01) | sim | sim | sim | sim | n/a² | sim | n/a⁶ | n/a⁷ | n/a¹ | n/a⁵ |
| escolher o salão e aceitar convite (NEG-02) | sim | sim | sim | sim | n/a² | sim | sim | sim⁸ | n/a¹ | n/a⁵ |
| ver a agenda (NEG-03) | n/a⁹ | n/a⁹ | n/a⁹ | sim | sim | sim | sim | sim⁸ | n/a¹ | sim |
| bloquear e liberar (NEG-03) | sim | sim | sim | sim | sim | sim | sim | sim⁸ | sim | sim |
| cancelar pelo salão (NEG-04) | sim | sim | sim | sim | n/a² | sim | sim | sim⁸ | sim³ | sim |
| concluir e faltou (NEG-04) | sim | sim | sim | sim | n/a² | sim | sim | sim⁸ | sim³ | sim |

Notas: ¹ não ocupa a agenda; ² nenhuma escolha anterior depende de outra; ³ duas pessoas
agindo no mesmo horário (caso de borda "vale a primeira"); ⁴ ação no cartão da lista, sem
rota própria; ⁵ não lê nem grava data; ⁶ a rota de entrada não tem parâmetro; ⁷ é a
própria entrada; ⁸ no Negócios, "convidada" é quem abre sem sessão: vai para a entrada e
volta à mesma rota (regra 16); ⁹ só leitura, sem ação em andamento.

**Nota sobre os nomes das telas** (03/12/2026, achado F6): neste plano e no research,
NEG-01 a NEG-04 são as telas do Horélia Negócios. As pranchas e o app usam **NGW-01 a
NGW-04** (Negócios web), porque NEG-01 a NEG-09 são decisões no
`docs/product/decisions.md`, e a spec cita NEG-07 e NEG-08 nesse sentido. Tela NEG-0N
deste plano = NGW-0N.

## Ordem de entrega

| Fase | Entrega | Depende de | Estimativa |
|---|---|---|---|
| 0 | ADR-0029 a ADR-0031 dos rascunhos; ADR-0006 para aceito; códigos novos no `horelia_core`; rodada de desenho NEG-01 a NEG-04 (desenhadas como NGW-01 a NGW-04, ver a nota da tabela de casos de borda) (em paralelo) | aprovação deste plano | 1 a 2 dias, mais a sua revisão das pranchas |
| 1 | migrations 1 a 5 com pgTAP e a medição | specs 001, 003 e 004 na base | 4 a 5 dias |
| 2 | migrations 6 e 7 com pgTAP e o roteiro de concorrência | fase 1 | 3 dias |
| 3 | migrations 8 a 11, a `dispatch-notifications` (e-mail desligado até o domínio) | fase 2 | 3 dias |
| 4 | migrations 12 e 13 | fase 3; 003 e 004 na nuvem | 1 dia |
| 5 | app da cliente: repositórios reais atrás da chave, entidades, telas tocadas, Início; testes | fase 2 (lê a 3 a 4 quando chegarem); a conta real da 003 e a fase 4 do app da 004 no app (achado F13) | 4 dias; **primeira entrega usável: agendar de verdade no Android** |
| 6 | pacotes: `horelia_auth`, `HoreliaRealtime`, componentes da agenda (depois das pranchas) | fase 0 | 2 dias |
| 7 | Horélia Negócios na web: app, 3 telas, publicação (P6) | fases 2, 6 e P4 a P7 | 5 a 6 dias |
| 8 | E2E, revisão de segurança (`/security-review` e `supabase-security`), documentos, saída da demonstração e chave ligada para todos | fases 1 a 7 | 2 a 3 dias |

## O que o dono faz fora do código

Nenhuma chave entra no plano, no repositório nem no chat; cada valor é digitado direto no
painel do serviço. Onde cada um fica entra no `docs/engineering/chaves-e-segredos.md` na
implementação.

1. Aprovar este plano e responder P1 a P11 (ou seguir com as recomendações).
2. Revisar e aprovar as pranchas NEG-01 a NEG-04 (NGW-01 a NGW-04) no canvas do Claude Design.
3. **Hospedagem da web** (P6): criar a conta e o projeto, gerar o token de publicação e
   guardá-lo como segredo do Environment `staging` no GitHub; o id da conta como variável.
4. **Realtime**: no painel do projeto, Realtime → Settings, desligar "Allow public access".
5. **E-mail dos avisos**, depois do domínio confirmado no Resend (já pedido pela spec 003):
   criar uma chave de envio restrita ao domínio e guardá-la nos segredos das Edge
   Functions (`RESEND_API_KEY`), com o remetente (`NOTIFICATIONS_FROM`); gerar um segredo
   aleatório e guardá-lo em dois lugares, nos segredos das functions
   (`NOTIFICATIONS_DISPATCH_SECRET`) e no Vault (`notifications_dispatch_secret`), mais o
   endereço da function no Vault (`notifications_dispatch_url`); ligar o canal com o
   comando do [quickstart.md](quickstart.md#8-na-nuvem). Acompanhar o volume diário no
   Resend e subir de plano perto de 25 agendamentos por dia.
6. **E-mail de contato de cada salão-piloto** preenchido (recebe os avisos do salão; já
   pedido pelas specs 001 e 004).
7. **Quem da equipe de cada salão-piloto usa a agenda** (e-mail e papel), para os convites
   (P7).
8. **Regras de cada salão-piloto** que fogem do padrão da Q8 (prazo, tolerância, limite),
   para o admin ajustar (P3).
9. **Toda semana do beta**: rodar os dois relatórios no SQL Editor (SC-011 e SC-012) e
   conferir um salão na tela.
10. **Validar com o advogado** a base legal da ficha da cliente no salão (Q7) e a guarda dos
    atendimentos feitos (junto com a lista da spec 003).
11. **Depois**, sem mudança nesta spec: conta da Meta (WhatsApp, Q14) e Firebase e Apple
    (push), com a spec de notificações.

## Perguntas para o dono

O plano segue com a recomendação de cada item até você responder. Trocar a resposta
depois da implementação custa uma migration nova ou uma mudança de tela.

| # | Pergunta | Recomendação | Custo de cada opção |
|---|---|---|---|
| P1 | **Fechamento do salão por cima de horário marcado.** A Q5 recusa folga e bloqueio por cima e aceita jornada menor, mas não diz nada de recesso, feriado municipal ou feriado que o salão passa de aberto para fechado. | **Recusar como a folga**, mostrando os horários que atrapalham: com o salão fechado, a cliente chegaria a uma porta fechada. | Recomendado: um trigger nos fechamentos da 004 (meio dia). Aceitar e marcar "salão fechado" na agenda: zero aqui, e o salão precisa lembrar de cancelar cada um. |
| P2 | **"Bloquear horário" da agenda do salão** é um bloco da agenda (desta spec) ou uma ausência da 004 do tipo "bloqueio"? As duas specs falam de bloqueio. | **Bloco da agenda**, com o recado (inclusive "quem marcou por fora"); a ausência da 004 fica para folga, férias e ausência da profissional. | Recomendado: zero a mais. Ausência da 004: um tipo e o recado na tabela da 004, e liberar passa a ser apagar a ausência (meio dia entre as duas frentes). |
| P3 | **Quem muda as regras da agenda no beta**, sem tela para a dona (CHK007)? | **O admin, a pedido do salão**, pela mesma função da dona, com o histórico marcando "admin"; a mesma exceção temporária da importação da 004. | Recomendado: zero a mais. Só a dona: ela não tem como mudar até a Fase 4. Uma tela de regras no Negócios: 1 a 2 dias e uma prancha a mais. |
| P4 | **2FA da dona no painel web** (`CLAUDE.md`, seção 13). A Q1 aprovada diz "somar 1 a 2 dias, ou deixar para antes do beta com salões de fora". | **Deixar para antes de abrir o beta a salões além dos pilotos**, com o banco já preparado (um único ponto que passa a exigir o segundo fator para a dona e a gerência). | Recomendado: zero agora; 1 a 2 dias e duas telas (cadastrar o app autenticador e pedir o código) depois. Agora: os mesmos 1 a 2 dias antes da agenda do salão sair. |
| P5 | **Entrar no Negócios na web**: Google também ou só o código por e-mail? | **Só o código por e-mail no beta.** A mesma conta da cliente entra (se ela usa Google no app, o código vai para o mesmo e-mail). | Recomendado: zero. Google na web: endereço de volta no Supabase e no Google para cada endereço da web (meio dia), contra a decisão da spec 003 de não ter nenhum. |
| P6 | **Onde publicar a web do Negócios** (o ADR-0013 deixou para a Fase 4)? | **Cloudflare Pages** (gratuito, HTTPS e endereço antes do domínio, cabeçalhos de segurança por arquivo), publicado pelo CI. | Recomendado: uma conta e um token, meio dia de configuração. Firebase Hosting: o mesmo trabalho e já adianta a conta do Firebase do push. Netlify: parecido. |
| P7 | **Como a equipe ganha acesso à agenda no beta**, sem tela de convite? A spec 004 diz que no beta ninguém da equipe tem login; a agenda da Q1 precisa da dona e, de preferência, de quem atende. | **A importação da 004 aceita o e-mail e o papel de cada pessoa e cria o convite da spec 001**; a tela "escolher o salão" mostra o convite para quem entra com aquele e-mail, com "Aceitar". | Recomendado: meio dia aqui e uma coluna na planilha da 004. Só a dona no beta: zero, e as profissionais dependem dela para ver a agenda. |
| P8 | **Chaves de canal da CLI-62** (push, WhatsApp, e-mail desligado por padrão) enquanto a spec de notificações não vem. Se o e-mail seguir a chave, quase ninguém recebe. | **Trocar as chaves por uma linha informativa** com os canais ligados ("Avisamos pelo app e por e-mail"); lembretes e confirmações não desligam (já é a regra da spec 002). | Recomendado: uma troca de texto e de estado numa tela. Respeitar as chaves: zero, e o e-mail começa desligado para todas. |
| P9 | **E-mail ao salão leva o nome da cliente?** | **Não**: serviço, dia, hora e profissional; o nome está na agenda. Dado pessoal fora da Horélia só quando precisa. | Zero nas duas. Com o primeiro nome: mais útil no e-mail, e o nome passa a ficar na caixa de e-mail do salão. |
| P10 | **Agendamento com duas profissionais**: qualquer uma delas pode cancelar, concluir ou marcar "faltou" o agendamento inteiro? A spec diz "a profissional do horário". | **Sim, qualquer uma que atende um dos serviços**; o histórico mostra quem fez. | Recomendado: zero. Só se todos os serviços forem dela: as outras dependem da dona ou da gerência. Fechar serviço por serviço: situação por serviço, fora do MVP (2 a 3 dias). |
| P11 | **Sentry nas Edge Functions** (`CLAUDE.md`, seção 3). A spec 003 deixou para "a spec de notificações", e a `dispatch-notifications` é a primeira function de avisos. | **Continuar sem Sentry até a spec de notificações (EP-07)**: cada falha fica no registro do envio, e o relatório semanal mostra as falhas. | Recomendado: zero. Agora: um pacote novo (ADR-0032) e o projeto no Sentry (meio dia). |

Leituras da spec que o plano adota sem perguntar, por já estarem escritas nela ou nas
decisões: sem aprovação do salão; sem punição por cancelamento tardio e falta; o salão não
remarca no MVP; "em atendimento" e "estou chegando" fora; um aviso só para vagas juntas
em 5 minutos; remarcar mantém serviços e profissionais.

## Contradições e ajustes

Pontos em que o plano segue a decisão mais nova; quem ajusta os documentos é o
orquestrador, depois da aprovação.

| Documento | O que diz | O que o plano faz |
|---|---|---|
| `CLAUDE.md`, seção 4 | três pacotes; `apps/negocios` "Fase 4" | `packages/horelia_auth` novo (regra de extração); o Negócios nasce agora, só a agenda |
| `CLAUDE.md`, seção 3 | Sentry no app e nas functions | adiado nas functions (P11), como a spec 003 já apontou |
| `CLAUDE.md`, seção 13 | 2FA obrigatório no painel da dona | adiado (P4), com o banco pronto |
| ADR-0006 | "proposto"; dono da agenda; tipos `appointment`, `processing`, `buffer`, `time_off` | vira "aceito", com o tipo `block`, o re-chaveamento só do futuro e sem `processing` no MVP (research R1, R2) |
| ADR-0013 | hospedagem na Fase 4 | escolhida agora (ADR-0031, P6) |
| `ARCHITECTURE.md`, seção 6 | `establishment_settings`, `appointment_events`, `notification_jobs`, `staff_members.agenda_owner_id`, estados com sinal e "em atendimento" | `establishment_booking_rules`; histórico no `audit_log` (ADR-0025); `notifications` e `notification_deliveries`; o dono da agenda é calculado; seis situações (spec, Diferenças) |
| `ARCHITECTURE.md`, seções 5 e 7 | `create_appointment`, `transition_appointment_status`, `get_available_slots(items[], staff?, de, até)` | `book_appointment`, `cancel_appointment_by_establishment`, `close_appointment`, e as funções de horários por mês, dia e mais próximos |
| `WORKFLOW.md`, 4.2 | "hold de sinal expirado" | não se aplica (spec, Diferenças) |
| `WORKFLOW.md`, 5.1 e 5.3 | job Supabase com pgTAP e lint | ganha o roteiro de concorrência; o `main.yml` ganha o job `negocios-web` |
| spec 001 | `close_establishment` só muda a situação; condições do histórico sem `client` | recriada para cancelar antes (Q6); `client` entra na `check` (research R12) |
| spec 002 | `AppointmentStatus` com 4 valores; "Quero a vaga" abre o perfil do lugar | 7 valores (a spec já previa); abre o agendamento no dia ([contracts/app.md](contracts/app.md)) |
| spec 003 | `get_account_deletion_summary` conta 0; `account_data_export` sem agenda; guarda de salão encerrado com a marca da exclusão só nos convites | pedido à frente da 003: as duas funções chamam stubs privados que esta spec recria, e a guarda honra a marca também nas tabelas da agenda (research R20); alinhar o código `profile_incomplete` |
| spec 004, Q1 | "no beta, todas as profissionais entram sem login (ninguém usa o Negócios ainda)" | com a agenda da Q1 da 005, a equipe pode entrar no beta (P7) |
| spec 004, FR-044 e "Fronteira" | "Horário hoje", "Quando" e as sugestões "com horário hoje" são da 005 | o plano entrega os três (research R19); a spec 005 (FR-009) cita só o primeiro e ganha os outros dois |
| spec 005, Q8 | lembrete no silêncio sem regra quando as duas saídas já passaram | sem lembrete nesse caso (research R15); a tabela da Q8 ganha a linha |
| spec 005, US-046 | aviso antes de remarcar fora do prazo | o servidor também recusa com `reschedule_notice_passed` quando o prazo vence com a tela aberta (research R7) |

## Documentos a atualizar na implementação

Não fazem parte deste plano, mas mudam com ele (princípio IV):

- `docs/architecture/adr/0006-agenda-blocks-exclusion.md` para "aceito"; ADR-0029, ADR-0030
  e ADR-0031 a partir dos rascunhos do [research.md](research.md).
- `docs/architecture/ARCHITECTURE.md`, seções 3 (Negócios na web), 5 (funções da agenda),
  6 (tabelas e situações), 7 (cálculo e "sem preferência") e 8 (avisos e canais).
- `docs/engineering/chaves-e-segredos.md`: os segredos e variáveis novos (hospedagem,
  Resend dos avisos, segredo do envio, Vault).
- `supabase/README.md`: tarefas agendadas, comando para ligar um canal, roteiros de
  concorrência e de desempenho, relatórios semanais.
- Pedidos ao orquestrador (arquivos dele): `CLAUDE.md` (seções 2, 4 e 5),
  `docs/ROADMAP.md`, `docs/design/design-system.md` (componentes da agenda),
  `docs/engineering/WORKFLOW.md` (5.1 e 5.3), a nota na spec 002 e os ajustes da spec 005
  da tabela acima.

## Rastreio dos requisitos

| Requisitos | Onde |
|---|---|
| FR-001, FR-002 | migration 1 (`establishment_booking_rules`); `update_booking_rules` (7) |
| FR-003 a FR-011 | migration 5 (cálculo e funções públicas); 13 (próximo horário nas leituras) |
| FR-012 a FR-021 | migration 6 (`book_appointment`); 3 (ficha, congelado) |
| FR-022 | migration 2 (exclusão); roteiro de concorrência |
| FR-023 a FR-029 | migration 7 (funções do salão); Negócios web (fase 7) |
| FR-030 a FR-034 | migration 10 (sinais e autorização); `HoreliaRealtime`; repositórios reais |
| FR-035, FR-036 | migration 6 (`cancel_appointment`); 8 e 9 (lembrete, aviso, vaga) |
| FR-037 a FR-039 | migration 6 (`reschedule_appointment`) |
| FR-040 a FR-044 | migrations 4, 6 e 9 (lista de espera e rodada) |
| FR-045 a FR-050 | migrations 4 e 8; `dispatch-notifications`; tarefa do minuto (11) |
| FR-051 | migration 6 (`confirm_attendance`); aviso junto do lembrete (8) |
| FR-052 a FR-056 | migration 3 (máquina e histórico); 7 (`close_appointment`); 11 (Q4) |
| FR-057, FR-058 | migration 2 (recusa da Q5); marcas calculadas em `get_salon_agenda` (7) |
| FR-059, FR-060 | migration 5 (salão `approved`); 12 (`close_establishment`) |
| FR-061 a FR-063 | políticas de cada migration; `070_isolation` |
| FR-064, FR-065 | migration 12 (exclusão da conta); regras de log da function e do app |
| FR-066, FR-067 | migration 1 (ajudantes de fuso); `130_time_zones` |
| FR-068, FR-069 | códigos de recusa ([rpc-cliente.md](contracts/rpc-cliente.md), [rpc-salao.md](contracts/rpc-salao.md)); tabela do WORKFLOW 4.5 |
| FR-070, SC-003, SC-004 | medição (`supabase/tests/bench/`) |
| SC-001 | roteiro de concorrência |
| SC-002 | `122_availability`, `130_time_zones` |
| SC-005 | E24, E25 e o roteiro do dono |
| SC-006, SC-007 | `128`, `127`, `132` (horários das tarefas) |
| SC-008 | `070_isolation`, `126`, `129` |
| SC-009 | `125`, `060_audit_log` |
| SC-010 | E20 e o roteiro do dono |
| SC-011, SC-012 | `get_attendance_metrics`, relatórios privados (migrations 7 e 12) |

## Complexity Tracking

Nenhuma violação da constitution a justificar.
