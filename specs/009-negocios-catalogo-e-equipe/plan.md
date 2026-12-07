# Implementation Plan: Horélia Negócios, serviços, equipe e horários pelo salão

**Branch**: `009-negocios-catalogo-e-equipe` (sem branch do Spec Kit: trunk-based; o plano sobe no ramo `docs/009-plan`) | **Date**: 02/12/2026 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/009-negocios-catalogo-e-equipe/spec.md` (aprovada
pelo dono em 02/12/2026, "como recomendado": escolhas 1A, 2A, 3B, 4A, 5A, 6B, 7A e 8A)

**Status**: rascunho, para o dono aprovar. Uma escolha do plano (P1) em
[`checklists/escolhas-do-plano.md`](checklists/escolhas-do-plano.md); o plano está escrito
com a recomendação dela (B) e marca o que só existe com essa resposta.

## Resumo para o dono

- **A dona passa a cuidar sozinha da vitrine** no Horélia Negócios, na web: serviços e preços,
  equipe, horário do salão e jornadas, folgas, regras de agendamento, identidade e fotos. Cada
  mudança vale para a cliente assim que é salva, em até 60 segundos.
- **Quase tudo já está no banco.** As regras do catálogo (spec 004) e da agenda (spec 005)
  continuam as mesmas; o plano usa as funções que existem e acrescenta só o que faltava.
- **Antes de confirmar, a dona vê o que a mudança atinge**: os horários marcados (que nunca
  mudam sozinhos), as folgas que somem, as jornadas que mudam, os serviços que ficam sem
  ninguém. Folga ou recesso por cima de horário marcado continua recusado, com a lista.
- **Diminuir o horário do salão ajusta as jornadas** numa confirmação só (sua escolha 3B), e
  isso fica no histórico.
- **Quem saiu da equipe pode ter os dados apagados** pela dona (foto, apresentação,
  especialidades, portfólio); o nome fica nos horários passados.
- **A importação do admin não desfaz o trabalho da dona**: num salão que já editou pelo
  Negócios, só grava com a confirmação explícita do admin, e conta as folgas que deixaram de
  valer.
- **O que muda no código:** 6 migrations (7 com a P1-B), nenhuma tabela de negócio nova (uma
  privada para a trava e, com a P1-B, uma para "Manter"), 13 funções novas, 5 recriadas,
  4 códigos de recusa novos; 6 features novas no Negócios e 12 telas (NGW-06 a NGW-17);
  nenhuma Edge Function; o app da cliente não muda.
- **Seu trabalho fora do código:** responder a P1, aprovar as pranchas (NGW-06 a NGW-17) antes
  das telas e chamar três donas do beta para o roteiro do SC-001. Nenhuma chave nova.
- **Tamanho:** cerca de 3 semanas e meia de trabalho, em fases; o banco não espera as pranchas,
  as telas esperam.

## Summary

Requisito principal: o salão edita no Horélia Negócios o que a cliente vê (serviços, equipe,
horários, folgas, regras, identidade e fotos), dentro do papel de cada pessoa, sempre
vendo antes o que uma mudança atinge, sem nunca mudar um horário já marcado.

Abordagem técnica (decisões em [research.md](research.md)):

- **Banco decide** (constitution II): reuso das funções da 004 e da 005 (R1); leituras por
  tela com os avisos calculados (R2); uma prévia única por `kind` (R3); a marca
  `staff_service_removed` na agenda (R4); `update_business_hours` com o ajuste das jornadas
  (R5); quem faz o serviço, ordem da equipe e "Eu também atendo" atômicos (R6, R7); apagar
  dados de quem saiu (R8); a trava da importação por gatilho e uma função curta, sem recriar a
  importação da 004 (R9, R10). **6 migrations** depois de `20261202130100` (F30), mais uma com
  a P1-B ([data-model.md](data-model.md)).
- **Horélia Negócios**: seis features novas no padrão do ADR-0024 e a casca de navegação do
  salão, com as telas NGW-06 a NGW-17 ([contracts/app.md](contracts/app.md)); fotos pelo
  navegador com `image_picker` e `image`, nas versões do ADR-0035, registradas no ADR-0037
  (R11).
- **Ferramenta do admin**: a trava, a opção `--replace-salon-edits` e o resumo novo.

## Technical Context

**Language/Version**: SQL e PL/pgSQL no Postgres 17 do Supabase; Dart 3 e Flutter 3.47.9
(`.fvmrc`) no `apps/negocios` (web) e no `tools/catalog_import`.

**Primary Dependencies**: Supabase (Postgres, Auth, Storage), já em uso. Novas **no
`apps/negocios`**: `image_picker` 1.2.4 (com `image_picker_for_web` 3.1.1) e `image` 4.13.1,
as versões conferidas no ADR-0035. Só o `image` já está no lockfile do workspace (transitivo);
o Negócios pode ser o primeiro a trazer o `image_picker`, com versão exata publicada há pelo
menos 14 dias; ADR-0037 a escrever na
fase 0 ([research.md](research.md#r11-fotos-pelo-negócios-na-web)). Nenhuma nas functions e no
app da cliente.

**Storage**: tabelas da 004 e da 005 sem mudança de estrutura, mais `staff_members.data_erased_at`,
`private.salon_catalog_edits` e, com a P1-B, `appointment_flag_reviews`; o bucket
`catalog-media` da 004.

**Testing**: pgTAP (`160` a `167`, `168` com a P1-B, e ampliações de `070`, `116` e `131`),
respostas de exemplo em `supabase/tests/fixtures/rpc`, três cenários novos de concorrência
(16 a 18), `test` + `mocktail`, `bloc_test`, `flutter_test` e o Negócios no Chrome (E50 a
E53).

**Target Platform**: Horélia Negócios na web, no computador e no navegador do celular
(ADR-0013, ADR-0031); o projeto único do Supabase (ADR-0021).

**Project Type**: app Flutter web + backend gerenciado + ferramenta de linha de comando.

**Performance Goals**: mudança salva visível para a cliente em até 60 s (SC-006, leitura nova
ao abrir, sem sinal ao vivo); prévia em menos de 300 ms no volume do beta; versão pequena da
foto em menos de 2 s num notebook de entrada (prova da fase 0).

**Constraints**: regra no banco; nenhum horário marcado muda; a cor do salão só em detalhes
(DS-02) e sempre com o código escrito; tudo no fuso do salão, escrito na tela; o app só com a
chave publicável; nenhum dado pessoal em log, Sentry ou análise de uso; o Claude nunca aplica
migration na nuvem.

**Scale/Scope**: 25 salões no beta, até ~80 serviços, ~10 profissionais e ~60 fotos por salão;
6 migrations (+1), 8 arquivos pgTAP novos (+1) e 3 ampliados; 6 features e 12 telas no
Negócios; 1 comando ampliado na ferramenta.

Nada ficou como NEEDS CLARIFICATION: as decisões técnicas estão em [research.md](research.md);
a única lacuna de produto é a P1.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano cumpre | Situação |
|---|---|---|
| I. Isolamento | Nenhuma tabela de negócio nova sem `establishment_id`; a de "Manter" (P1-B) nasce com ele, RLS e pgTAP. Toda função nova confere o vínculo e responde `not_found` a outro salão; a prévia nunca lista horário de outro salão, nem da profissional que atende nos dois. Varredura do `070` ampliada ([policies.md](contracts/policies.md)). | ok |
| II. Regra crítica no banco | O que é aceito, o limite do plano, o que uma mudança atinge, o ajuste das jornadas, apagar dados e a trava da importação ficam no banco; o app mostra a prévia e a recusa que o banco devolve (regra 17). Nenhuma escrita direta nova em tabela de agenda. | ok |
| III. Teste junto | Cada migration com o seu pgTAP no mesmo commit; respostas de exemplo para os mappers; ViewModel, widget e E2E em cada tela; casos do WORKFLOW 4.5 por ação ([research.md](research.md#casos-de-borda-de-fluxo-workflow-45-por-ação)). | ok |
| IV. Spec antes do código | Spec aprovada em 02/12/2026; este plano espera a aprovação e a P1; as diferenças com outros documentos estão listadas abaixo. | ok |
| V. Dinheiro, tempo e idioma | Preço em centavos; horas do salão como hora local no fuso IANA do salão; instantes em UTC; nada pelo fuso do navegador; textos no ARB; código em inglês. | ok |
| VI. Experiência completa e acessível | Toda tela com carregando, vazio, sem internet e erro; ordem mudável pelo teclado e pelo leitor; zoom de 200%; toque de 48; contraste AA; a cor com o código; pranchas antes do código. | ok |
| VII. Segurança e privacidade | Nenhum segredo; apagar dados de quem saiu sem deixar texto no banco nem no histórico; a cópia dos dados e o resumo da exclusão ganham o perfil de profissional (regra 7.12); foto só com declaração; eventos sem nome; `/security-review` e `supabase-security` antes da `main`. | ok |
| VIII. Mudança controlada | Migrations novas, nenhuma aplicada editada; a importação da 004 não é recriada; ADR-0037 para os pacotes no Negócios; telas incompletas atrás do item de menu desligado no config até a fase 7. | ok |
| IX. Simplicidade | Uma prévia só; nenhuma Edge Function nova; limpeza de arquivos pelo `reconcile` que existe; sem sinal ao vivo; sem rascunho de catálogo (escolha 4A). | ok |

Reavaliado depois do desenho: continua tudo ok. Nada a justificar em Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/009-negocios-catalogo-e-equipe/
├── spec.md
├── plan.md                       # este arquivo
├── research.md                   # passagem do clarify, decisões R1 a R17, casos de borda
├── data-model.md                 # o que existe, o que muda, funções, histórico, privacidade
├── quickstart.md                 # como provar no banco, no Chrome, na ferramenta e na nuvem
├── contracts/
│   ├── rpc.md                    # funções que o Negócios e a ferramenta chamam, respostas e recusas
│   ├── policies.md               # quem faz o quê, situações do salão, GRANT e o que o pgTAP prova
│   └── app.md                    # telas NGW-06 a NGW-17, features, rotas, estados, textos, medição
├── checklists/
│   ├── requirements.md
│   ├── escolhas-do-dono.md       # respondidas em 02/12/2026
│   └── escolhas-do-plano.md      # P1, para o dono
└── tasks.md                      # /speckit-tasks, depois da aprovação do plano
```

### Source Code (repository root)

```text
supabase/
├── migrations/                         # 6 migrations (+1 com P1-B), na ordem abaixo
├── tests/database/
│   ├── 160_salon_catalog_reads ... 167_salon_states_and_roles (+168 com P1-B)
│   └── 070_isolation, 116_import, 131_account_and_closing   # ampliados
├── tests/fixtures/rpc/                 # respostas novas (contracts/rpc.md)
├── tests/concurrency/scenarios/        # 16_activate_vs_activate, 17_closure_vs_booking, 18_trim_vs_booking
└── seed.sql                            # salões A e B, suspenso, encerrado, horários marcados

apps/negocios/
├── lib/features/services/              # NGW-07, NGW-08
├── lib/features/team/                  # NGW-09, NGW-10
├── lib/features/schedule/              # NGW-11, NGW-12
├── lib/features/booking_rules/         # NGW-13
├── lib/features/identity/              # NGW-14, NGW-15, CatalogPhotoUploader
├── lib/features/salon_changes/         # NGW-16 (prévia), NGW-17 (Para decidir, P1-B)
├── lib/features/agenda/                # texto da marca staff_service_removed
├── lib/app/                            # SalonShell (NGW-06), UnsavedChangesGuard, rotas, DI, menu
├── lib/l10n/                           # textos
├── pubspec.yaml                        # image_picker 1.2.4, image 4.13.1 (ADR-0037)
└── integration_test/                   # E50 a E53

packages/horelia_core/                  # 4 códigos de recusa; WallClockTime
tools/catalog_import/                   # admin_import_salon_catalog, --replace-salon-edits, resumo, check
tools/e2e/, .github/workflows/e2e.yml   # E50 a E53 no lado do Chrome
docs/architecture/adr/0037-*.md         # fotos do catálogo pelo Negócios na web
```

**Structure Decision**: as telas nascem no `apps/negocios`, sem pacote compartilhado (só o
Negócios edita catálogo; regra de extração do `CLAUDE.md`, seção 4). O banco em `supabase/`,
com os arquivos pgTAP na faixa 160 a 169.

## Desenho em uma página

| Peça | Para que serve | Quem lê | Como se escreve |
|---|---|---|---|
| leituras `get_salon_*`, `get_booking_rules` | o que cada tela mostra, com avisos e `can_edit` | equipe, suporte, admin | n/a |
| `preview_salon_change` | o que uma mudança atinge, antes de confirmar | dona (folga: também gerência e a própria) | n/a (nunca guardada) |
| funções da 004 e da 005 | gravar | n/a | como hoje |
| `update_business_hours` | horário do salão com ajuste das jornadas | n/a | dona |
| `set_service_staff`, `reorder_staff_members`, `add_me_as_staff_member` | ações da equipe que faltavam, atômicas | n/a | dona |
| `erase_staff_member_data` e `data_erased_at` | apagar dados de quem saiu | n/a | dona |
| `appointment_flags` + `staff_service_removed` | a agenda marca o horário de quem deixou o serviço | agenda | n/a |
| `private.salon_catalog_edits` | a marca "o salão editou" | a trava da importação | gatilhos |
| `admin_import_salon_catalog` + gatilho de `catalog_imports` | importar com a trava e o resumo novo | n/a | admin |
| `appointment_flag_reviews` (P1-B) | "Manter" na lista Para decidir | Para decidir | dona e gerência |

```mermaid
sequenceDiagram
  autonumber
  participant D as Negócios (dona)
  participant DB as Banco
  participant C as App da cliente
  D->>DB: get_salon_team(salão)
  DB-->>D: equipe, plano 3 de 3, can_edit
  D->>DB: preview_salon_change(staff_deactivate, Paula)
  DB-->>D: 4 horários, 1 folga e 2 bloqueios que somem, 1 serviço sem ninguém
  D->>DB: set_staff_member_active(Paula, false)
  DB->>DB: confere de novo, desativa, libera folga e bloqueios (F30), histórico
  DB-->>D: ok
  D->>DB: cancel_appointment_by_establishment (um dos 4, opcional)
  C->>DB: get_public_place (próxima abertura)
  DB-->>C: salão sem a Paula
```

## Ordem das migrations

Depois de `20261202130100_refuse_blocks_on_inactive_staff` (F30). Cada migration é um commit
próprio (`feat(db): ...`), com o seu teste no mesmo commit. A data no nome é a do dia da
tarefa.

| # | Arquivo | Conteúdo | Teste | Cobre | Depende de |
|---|---|---|---|---|---|
| 1 | `20261203120000_add_salon_catalog_reads.sql` | `private.plan_usage`; `get_salon_services`, `get_salon_team`, `get_salon_schedule`, `get_salon_identity`, `get_booking_rules`, `suggest_accent_color` | `160` | FR-005 a FR-009, FR-018, FR-019, FR-031, FR-033, FR-035, FR-040, FR-041 | 004, 005 |
| 2 | `..._add_team_actions.sql` | `staff_members.data_erased_at`; `set_service_staff`, `reorder_staff_members`, `add_me_as_staff_member`, `erase_staff_member_data` | `164`, `166` | FR-010, FR-016, FR-017, FR-024, FR-042, FR-043 | 1 |
| 3 | `..._add_change_preview.sql` | `private.affected_appointments`, `private.trim_schedules_to_hours`; `preview_salon_change`; `private.appointment_flags` recriada com `staff_service_removed` | `161`, `162` | FR-003, FR-012, FR-013, FR-020, FR-023, FR-027, FR-030, FR-049 | 1; 005 M7; F30 |
| 4 | `..._add_business_hours_trim.sql` | `update_business_hours` com o ajuste e o histórico `work_schedule.trimmed` | `163` | FR-025 a FR-027, FR-048 | 3 (interseção) |
| 5 | `..._add_import_lock.sql` | `private.salon_catalog_edits` e os gatilhos `mark_salon_edit`; `release_future_agenda` recriada com o contador; gatilho `catalog_imports_check_salon_edits`; `admin_import_salon_catalog`; `revoke` da `admin_import_catalog`; `admin_get_import_state` recriada | `165`, `116` | FR-045, FR-046 | F30; 004 C11 |
| 6 | `..._add_staff_account_effects.sql` | `private.export_staff_data`; `private.account_data_export` e `get_account_deletion_summary` recriadas com `staff_profiles` | `131`, `167`, `070` | FR-044, FR-047, regra 7.12 | 2; 007 M8 |
| 7 (P1-B) | `..._add_flagged_appointments.sql` | `appointment_flag_reviews`; `list_flagged_appointments`, `keep_flagged_appointment` | `168` | FR-013 (lista para decidir) | 3 |

Regras de toda migration, conferidas pelas guardas de `000_foundation`: RLS na mesma
migration, `revoke` de `public` e `anon` e GRANT explícito em cada função, `search_path = ''`
nas `security definer`, nenhum `insert`, `update` ou `delete` direto novo para os papéis da
API.

## Frentes de trabalho (sem arquivo em comum)

| Frente | Arquivos | Tamanho | Começa quando |
|---|---|---|---|
| **Banco** | `supabase/**` (migrations, pgTAP, fixtures, concorrência, seed) | grande: 6 migrations (+1), ~5 dias | plano aprovado (não espera prancha) |
| **Horélia Negócios** | `apps/negocios/**` (incluindo `integration_test/`), `packages/horelia_core/**` | muito grande: 6 features, 12 telas, ~9 a 10 dias | domain e data com o banco da fase 1 no local; telas com as pranchas aprovadas |
| **Ferramenta do admin** | `tools/catalog_import/**` | pequena: ~1 dia | migration 5 no local |
| **Documentos e CI** | `docs/**` (ADR-0037, READMEs de fora das pastas acima), `tools/e2e/**`, `.github/workflows/e2e.yml` | pequena: ~1 dia | fase 0 (ADR) e fase 6 (E2E) |
| **App da cliente** | nenhum | nenhuma mudança: só confere nos E2E e no roteiro | n/a |

Os textos novos de recusa entram no `horelia_core` pela frente do Negócios (o único app que os
usa). Os READMEs que vivem dentro das pastas das frentes (`supabase/README.md`,
`tools/catalog_import/README.md`) são de cada frente.

## Dependências de design

Todas as telas novas precisam de prancha aprovada pelo dono antes das tarefas de tela (FR-054),
no padrão das NGW-01 a NGW-05, no computador e no celular. Lista completa, com o propósito e os
estados que cada prancha mostra, em [contracts/app.md](contracts/app.md#1-telas-novas-e-mudadas).

| Prancha | Bloqueia |
|---|---|
| **NGW-06** Casca do salão (menu, suspenso, encerrado, só consulta) | todas as telas |
| **NGW-16** Folha "O que muda" (prévia e horários atingidos) | NGW-08, 10, 11, 12 |
| **NGW-07** Serviços e **NGW-08** Serviço | fase 4 (serviços) |
| **NGW-09** Equipe e **NGW-10** Profissional | fase 4 (equipe) |
| **NGW-11** Horários do salão e **NGW-12** Folgas | fase 5 |
| **NGW-13** Regras (simples; pode ir na mesma rodada da NGW-11) | fase 5 |
| **NGW-14** Identidade e **NGW-15** Fotos | fase 5 |
| **NGW-17** Para decidir (só com a P1-B) | fase 5 |

Ajuste pequeno, sem bloquear: o texto "Não faz mais este serviço" nas marcas da NGW-03 e da
NGW-04.

Ordem sugerida para desenhar: NGW-06 e NGW-16 primeiro (a casca e a folha valem para todas),
depois serviços e equipe (P1), depois horários, folgas e regras, depois identidade e fotos.

## Testes

Detalhe por nível em [research.md](research.md#r17-testes) e
[policies.md](contracts/policies.md#4-o-que-o-pgtap-prova).

| Nível | O que prova |
|---|---|
| pgTAP | leituras por papel e situação; a prévia de cada `kind` com o número igual ao efeito (SC-005); nenhum horário marcado muda (SC-004); isolamento, inclusive a profissional em dois salões (SC-003); limite do plano (SC-007); ajuste das jornadas; apagar dados sem texto restante (SC-009); a trava (SC-010); resumo e cópia da conta |
| contrato | uma resposta de exemplo por função nova, por `kind` da prévia e por recusa nova |
| concorrência | duas ativações com uma vaga; fechamento contra agendamento; ajuste contra agendamento |
| unitário, ViewModel e widget | as doze telas em todos os estados (SC-008), regras 13 a 17, fuso trocado, teclado, leitor de tela, zoom de 200% |
| E2E no Chrome | E50 a E53 |
| ferramenta | recusa da trava, confirmação, resumo novo, parada antes das fotos |
| pessoas | SC-001 com três donas; SC-002 e SC-006 medidos no beta pelos eventos |

Cobertura mínima de 80% em `domain` e `ui` e nas regras do banco.

## Ordem de entrega

| Fase | Entrega | Depende de | Estimativa |
|---|---|---|---|
| 0 | ADR-0037; prova curta da foto no Chrome (R11); `WallClockTime` e os códigos no `horelia_core`; o seed dos salões de teste | aprovação deste plano e da P1 | 1 dia |
| 1 | migrations 1 e 2 com pgTAP (leituras e ações da equipe) | fase 0 | 2 dias |
| 2 | migrations 3 e 4 com pgTAP (prévia, marca nova, ajuste das jornadas); respostas de exemplo; cenários 16 a 18 | fase 1 | 2 dias |
| 3 | migrations 5, 6 (e 7 com P1-B) com pgTAP (trava, conta, matriz de papéis); ferramenta do admin | fase 2 | 1,5 dia + 1 dia da ferramenta, em paralelo |
| 4 | Negócios: casca (NGW-06), folha de prévia (NGW-16), serviços (NGW-07, 08), equipe (NGW-09, 10); testes | fase 2; pranchas NGW-06, 16, 07 a 10 | 4 a 5 dias; **primeira entrega usável: a dona muda preço e equipe** |
| 5 | Negócios: horários, folgas e regras (NGW-11 a 13), identidade e fotos (NGW-14, 15), Para decidir (NGW-17, P1-B); testes | fase 4; pranchas restantes | 4 a 5 dias |
| 6 | E2E E50 a E53; revisão de segurança (`/security-review`, `supabase-security`); revisão de acessibilidade (`design:accessibility-review`); documentos | fases 1 a 5 | 1,5 dia |
| 7 | roteiro do SC-001 com três donas do beta; item de menu ligado no config | fase 6, Negócios publicado (spec 010) | 1 dia, com você |

A ida para a `main` segue a ordem das specs anteriores: o banco da 009 sobe primeiro, com
revisão independente e o seu "pode enviar"; só depois a ferramenta (que chama
`admin_import_salon_catalog`) e o Negócios, porque chamam funções que ainda não existem na
nuvem. As telas entram com o item de menu desligado no `config/<flavor>.json` até a fase 7
(princípio VIII).

## Entre specs: o que a 009 divide com a 008 e a 010

As regras da seção "Entre as specs 008, 009 e 010" do `specs/010-negocios-acesso-e-publicacao/plan.md`
valem para este plano (porta do salão, casca e menu, `AccessWatch`, `UnsavedChangesGuard`).

As três specs do Negócios do beta foram escritas no mesmo dia. Este é o combinado sugerido
para elas não se pisarem; o orquestrador leva às outras duas o que for delas.

| Peça | Dona da peça | A 008 | A 010 |
|---|---|---|---|
| Casca do salão (menu, só consulta, aviso de suspenso e encerrado: NGW-06, `SalonShell`) | **009** cria | acrescenta "Clientes" no menu | acrescenta "Resumo", "Primeiros passos", "Dados do salão" e "Acessos"; usa o mesmo aviso de situação |
| Rotas `/e/:id/services`, `/team`, `/team/new`, `/hours`, `/time-off`, `/rules`, `/identity`, `/photos` | **009** | n/a | a lista de primeiros passos abre estas rotas; não cria telas próprias de catálogo |
| Cadastro da profissional (criar, editar, desativar, apagar dados) | **009** (NGW-10, `save_staff_member`) | n/a | "Dar acesso" e o convite ligado ao cadastro (US-109) entram na NGW-10 como uma seção da 010; o "criar no mesmo passo" do convite reusa o formulário da NGW-10, sem segundo formulário |
| Colunas de `establishments` | **009**: identidade e perfil público (`accent_color`, `tagline`, `logo_path` e `cover_path` pelo `add_photo` com a declaração, `initials`, `description`, `instagram_handle`, `amenities`, `payment_methods`) | n/a | dados de cadastro (`name`, `slug`, `kind`, endereço, `whatsapp_e164`, `timezone`, `listed`, `goes_to_client`, documento e contato em `establishments_private`) |
| Marca "o salão editou" (`private.salon_catalog_edits`) | **009** | n/a | os dados de cadastro passam pelo mesmo gatilho de `establishments`; a 010 não cria marca própria |
| Plano e limite de profissionais (`private.plan_usage`) | **009** cria | n/a | o resumo do salão (US-105) reusa a mesma função |
| Regras de agendamento (NGW-13) | **009** | não edita (a própria 008 deixou com a 009 ou a 010) | o item "conferir as regras" da lista abre a NGW-13 |
| Folgas e ausências (NGW-12) | **009** | não edita; a ficha e o encaixe leem os horários livres como hoje | o papel de quem lança vem dos convites da 010 |
| Nome da cliente nas listas de horários atingidos | regra da agenda (005, Q7), usada pela prévia da **009** | a ficha sem conta muda a regra num lugar só; a prévia acompanha sem mudança | n/a |
| Horários atingidos: "Cancelar com aviso" e "Manter" | **009** (NGW-16, NGW-17) | acrescenta "Remarcar" pelo detalhe do horário (NGW-04), que as listas da 009 já abrem | n/a |
| Tabela de papéis | **009** (escolha 1A) | n/a | o FR-016 da 010 repete a mesma tabela; não pode divergir |
| Códigos de tela | **009**: NGW-06 a NGW-17 | continua depois da última da 009 | continua depois da última da 008 |

**Ordem sugerida**: 009, depois 008, depois 010, como o orquestrador supõe. A 009 cria a casca,
as rotas e as leituras que as outras usam; a 008 depende das jornadas e folgas editáveis para
o encaixe fazer sentido; a 010 só fecha o ciclo (primeiros passos abrem telas que já existem;
a profissional com login usa as telas da 009 e da 008). As fases de banco das três podem
correr em paralelo se cada uma ficar nos seus arquivos, mas as migrations sobem na ordem 009,
008, 010.

## Decisões técnicas tomadas

Decididas pelo plano, sem pergunta ao dono (o porquê e as alternativas em
[research.md](research.md)).

1. **Reuso** das funções da 004 e da 005 para toda gravação; nada de camada "do Negócios" (R1).
2. **Leituras por tela** com os avisos calculados no banco e `can_edit` (R2).
3. **Uma prévia** por `kind`, nunca guardada; a confirmação confere de novo e, em
   `agenda_conflict`, o app refaz a prévia (R3).
4. **Marca nova** `staff_service_removed`; "Manter" é não fazer nada, e a marca fica (R4).
5. **Ajuste das jornadas** pela interseção com o horário novo, numa função nova com parâmetro
   explícito, com histórico; ampliar nunca amplia (R5).
6. **Quem faz o serviço, ordem da equipe e "Eu também atendo"** em funções atômicas (R6, R7).
7. **Apagar dados** de cadastro desativado: textos e fotos (inclusive tiradas do ar), arquivos
   pelo app e pelo `reconcile`; declarações de autorização ficam (R8).
8. **Trava da importação** por marca privada escrita por gatilho e um gatilho em
   `catalog_imports`, com uma função curta para a confirmação; a importação da 004 não é
   recriada (R9).
9. **Folgas perdidas no resumo** por contador da transação (R10).
10. **Fotos na web** com `image_picker` 1.2.4 e `image` 4.13.1, ADR-0037 (R11).
11. **Situações e papéis** sem mudança no banco; escolha 7A já está lá (R12).
12. **Seis features** e duas peças comuns no Negócios (R13); guarda de formulário mudado sem
    pacote (R14); fuso do salão sempre escrito (R15); disputas provadas (R16).

## O que o dono faz fora do código

Nenhuma chave entra no plano, no repositório nem no chat. Nenhuma chave nova é necessária.

1. **Aprovar este plano e responder a P1** ([escolhas-do-plano.md](checklists/escolhas-do-plano.md)).
2. **Pranchas** NGW-06 a NGW-16 (e NGW-17 com a P1-B), aprovadas antes das tarefas de tela das
   fases 4 e 5 ([Dependências de design](#dependências-de-design)).
3. **Três donas do beta** para o roteiro do SC-001, com o Negócios publicado (spec 010).
4. **Ponto para o advogado**, junto com os outros de LGPD: as declarações de autorização das
   fotos ficam depois de apagar os dados de quem saiu (R8).
5. **`reconcile` todo dia** pela ferramenta do admin (já combinado na spec 004): é ele que
   garante as 24 horas dos arquivos apagados.

## Contradições e ajustes

Pontos em que o plano segue a decisão mais nova; quem ajusta os documentos de fora desta pasta
é o orquestrador.

| Documento | O que diz | O que o plano faz |
|---|---|---|
| spec 009 ("O que já existe", Dependências, "O que o dono providencia", item 2) | a frente F30 "pronta num ramo, esperando o pode enviar" | a F30 está na nuvem desde 02/12/2026 (`20261202130000` e `20261202130100`); o plano a usa como base. A spec não foi mudada aqui (só as respostas); o orquestrador atualiza as três linhas |
| spec 004, contrato da importação (`admin_import_catalog`) | a ferramenta chama `admin_import_catalog` | a ferramenta passa a chamar `admin_import_salon_catalog`; a antiga perde o `execute` de `authenticated` |
| spec 005, `contracts` da agenda (marcas do horário) | `outside_schedule`, `staff_inactive`, `service_unavailable`... | mais `staff_service_removed` |
| spec 005, Q5 ("o salão vê a lista para decidir") | não diz onde fica a lista | P1 (recomendação: NGW-17 "Para decidir") |
| spec 008 (divisa) | regras da agenda "com a 009 ou a 010" | ficam com a 009 (NGW-13) |
| spec 010 (divisa, US-109, FR-016) | o convite da profissional "cria o cadastro no mesmo passo" | reusa o formulário da NGW-10; a tabela de papéis do FR-016 tem de bater com a escolha 1A |
| `docs/architecture/ARCHITECTURE.md` | importação como único caminho de entrada do catálogo no beta | o salão edita pelo Negócios; a importação vira primeira carga e recarga combinada |
| ADR-0035 | `image_picker` e `image` só no app da cliente | ADR-0037 estende ao Negócios, nas mesmas versões |

## Documentos a atualizar na implementação

Não fazem parte deste plano, mas mudam com ele (princípio IV):

- ADR-0037 a partir de [research.md](research.md#r11-fotos-pelo-negócios-na-web).
- `supabase/README.md`: a marca de edição e a trava.
- `tools/catalog_import/README.md`: `--replace-salon-edits` e o resumo novo.
- `apps/negocios/integration_test/` (README ou cabeçalho): E50 a E53.
- Pedidos ao orquestrador (arquivos dele): `CLAUDE.md` (seção 2, estado; seção 5, se o comando
  da ferramenta mudar), `docs/ROADMAP.md` (Fase 4), `docs/product/decisions.md` (respostas da
  009 e da P1), `docs/architecture/ARCHITECTURE.md`, as notas nas specs 004, 005, 008 e 010 da
  tabela acima e o `docs/engineering/ORQUESTRADOR.md`.

## Riscos

| Risco | Efeito | O que o plano faz |
|---|---|---|
| Pranchas demoram | as telas (60% do trabalho) esperam | o banco e a ferramenta seguem sem prancha; ordem de desenho sugerida |
| Redução da foto lenta no navegador | botão "Enviar" demora em notebook fraco | prova da fase 0; plano B pelo canvas do navegador (R11) |
| `reconcile` não roda todo dia | arquivo de dado apagado passa das 24 horas | item 5 do dono; a fila automática da 007 é o plano B (R8) |
| Prévia diverge do efeito | a dona vê um número e acontece outro | prévia e gravação usam as mesmas funções internas; pgTAP compara número e efeito (SC-005) |
| Spec 010 atrasa | gerência e profissional não entram, e o Negócios não é publicado | as telas valem para a dona sozinha; o roteiro da fase 7 espera a publicação |
| Gatilho de marca em muitas tabelas | custo em cada gravação do catálogo | um `insert ... on conflict` por linha, só com vínculo; medido no pgTAP com a importação de um salão grande |

## Rastreio dos requisitos

| Requisitos | Onde |
|---|---|
| FR-001, FR-002 | R1; funções da 004 e da 005; `162` (nenhum horário muda) |
| FR-003 | migration 3 (`preview_salon_change`); NGW-16; `161` |
| FR-004 | leituras públicas da 004 (até 60 s); sem rascunho (escolha 4A) |
| FR-005 a FR-008 | leituras com `can_edit` (migration 1); funções da 004; `167`; NGW-06 só consulta |
| FR-009 | `get_salon_services` (avisos); NGW-07 |
| FR-010, FR-011 | `save_service`, `set_service_staff` (migration 2); NGW-08 |
| FR-012, FR-013 | prévia `service_update`, `service_pause`, `service_delete`; marcas da agenda; NGW-16, NGW-17 (P1-B) |
| FR-014, FR-015 | `set_service_status`, `reorder_services`, `reorder_niches`; NGW-07 |
| FR-016, FR-017 | `save_staff_member`, `add_me_as_staff_member`; NGW-09, NGW-10 |
| FR-018, FR-019 | `get_salon_team` (plano), `enforce_staff_limit`; `166`, cenário 16 |
| FR-020 a FR-022 | prévia `staff_deactivate`; F30; NGW-10 |
| FR-023 | prévia `staff_services`; `staff_service_removed`; `162` |
| FR-024 | `reorder_staff_members`; NGW-09 |
| FR-025 a FR-027 | `update_business_hours`, prévia `business_hours` e `work_schedule`; NGW-11; `163` |
| FR-028 | funções da 004 e da 005; prévia `closure`, `holiday_close`; NGW-11 |
| FR-029 a FR-031 | `create_time_off`, `cancel_time_off`; prévia `time_off`; `get_salon_schedule` (motivo por papel); NGW-12 |
| FR-032 a FR-034 | `get_booking_rules`, `update_booking_rules`; histórico da 005; NGW-13 |
| FR-035, FR-036 | colunas de identidade, `suggest_accent_color`; NGW-14 |
| FR-037 a FR-039 | funções de foto da 004; `CatalogPhotoUploader`; NGW-15 |
| FR-040, FR-041 | R12; `167`; aviso da NGW-06 |
| FR-042, FR-043 | `erase_staff_member_data` (migration 2); `164`; NGW-10 |
| FR-044 | migration 6; `131` |
| FR-045, FR-046 | migration 5; ferramenta; `165`, `116` |
| FR-047 | `070`, `160` a `167` |
| FR-048 | histórico ([data-model.md](data-model.md#5-histórico-fr-048)) |
| FR-049 | regra de nome da agenda; eventos sem nome ([app.md](contracts/app.md#6-medição-adr-0023)) |
| FR-050 a FR-053 | estados, acessibilidade, rotas por link, `UnsavedChangesGuard`, casos do 4.5 ([research.md](research.md#casos-de-borda-de-fluxo-workflow-45-por-ação)) |
| FR-054 | [Dependências de design](#dependências-de-design) |
| SC-001 | fase 7 com três donas |
| SC-002, SC-006 | eventos no PostHog e pedidos ao admin, no beta |
| SC-003 | `070`, `160` a `167` |
| SC-004 | `162` |
| SC-005 | `161` (número da prévia igual ao efeito) |
| SC-007 | `166`, cenário 16 |
| SC-008 | testes de widget e revisão de acessibilidade |
| SC-009 | `164`; `reconcile` |
| SC-010 | `165` |

## Complexity Tracking

Nenhuma violação da constitution a justificar.
