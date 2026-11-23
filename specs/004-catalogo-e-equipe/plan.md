# Implementation Plan: Catálogo, equipe e identidade do salão de verdade

**Branch**: `004-catalogo-e-equipe` (sem branch do Spec Kit: trunk-based) | **Date**: 23/11/2026 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/004-catalogo-e-equipe/spec.md`

**Status**: rascunho para o dono aprovar. A spec foi aprovada em 23/11/2026 com a
recomendação de cada pergunta (Q1 a Q12); este plano segue essas respostas e abre oito
perguntas novas (P1 a P8), cada uma com uma recomendação que vale até a resposta. O que o
plano da spec 005 assumiu desta spec foi conferido item por item
([contracts/spec-005.md](contracts/spec-005.md)): os nomes batem, e a única diferença de
fundo (a equipe com login no beta) virou a P8.

## Summary

A spec 004 torna real o que um salão oferece e faz o app da cliente ler isso, sem
redesenhar telas.

- **Banco** (Postgres do Supabase): 20 tabelas novas e 7 colunas em tabelas da spec 001,
  em 12 migrations. Nichos e tipos de serviço da Horélia; serviços com opções e
  adicionais; profissionais com ou sem login e quem faz o quê; horário do salão, jornadas,
  fechamentos, feriados e ausências; fotos, declarações de autorização e moderação;
  planos com o limite de profissionais; importações.
- **Toda tabela nasce protegida** na mesma migration (RLS, políticas, `GRANT` por papel),
  com teste de isolamento por tabela. Visitante e cliente **não leem tabela nenhuma**:
  leem por oito funções públicas, que decidem o que aparece (serviço sem profissional,
  profissional desativada, foto tirada do ar, endereço de quem atende em casa).
- **Toda escrita passa por funções do banco**, com as regras num lugar só: as mesmas que o
  app Negócios vai chamar na Fase 4 e que a importação chama agora (Q1).
- **Fotos** no Storage: um bucket público com endereços impossíveis de adivinhar, outro
  privado para o que o admin tira do ar, duas versões de cada foto, limites iguais em
  todos os planos, declaração de autorização na foto da profissional e do portfólio.
- **Busca** no Postgres: sem acento, com um erro de digitação, distância com PostGIS,
  filtros e ordens da spec, relevância escrita em fórmula, sem plano pago na ordem.
- **Entrada no beta**: uma ferramenta de importação em Dart que o dono roda na máquina
  dele, com a conta de admin, a partir de um modelo de planilha. Grava tudo ou nada e
  devolve todos os erros com aba e linha.
- **App da cliente**: os repositórios de Início, Descobrir e perfil do lugar ganham a
  versão real atrás das mesmas interfaces, atrás de uma chave ligada só em `dev` e `stg`.
  "Agendar" num salão real mostra "Em breve" até a spec 005. A localização passa a ser
  real, e o mapa do Google entra se a conta do Google Cloud estiver pronta (US-030).

Decisões técnicas em [research.md](research.md); tabelas em [data-model.md](data-model.md);
contratos em [contracts/](contracts/); como validar em [quickstart.md](quickstart.md).

## Technical Context

**Language/Version**: SQL e PL/pgSQL no Postgres 17 do Supabase; Dart 3 e Flutter do
`.fvmrc` (3.47.9) no app da cliente e na ferramenta de importação.

**Primary Dependencies**: Supabase CLI 3.2.0; extensões já instaladas (`postgis`,
`pg_trgm`, `unaccent`, `btree_gist`); no app, `supabase_flutter` (`horelia_data`),
`flutter_bloc`, `get_it`, `go_router`, `freezed`, mais `json_serializable` (pilha
decidida), `geolocator` e `google_maps_flutter` (ADR-0028) e, do plano da
spec 003, `shared_preferences` e `url_launcher` (ADR-0026); na ferramenta, `supabase`,
`image`, `excel` e `args` (também no ADR-0028). Lista completa e alternativas no
[research.md](research.md#dependências-novas-cada-uma-com-adr).

**Storage**: Postgres (`public` para tabelas e funções da API, `private` para helpers e
regras); Supabase Storage com os buckets `catalog-media` (público) e `catalog-held`
(privado); `shared_preferences` no aparelho só para as buscas recentes.

**Testing**: pgTAP (`npx supabase test db`) e `npx supabase db lint --schema
public,private`; `test`, `mocktail`, `bloc_test`, `flutter_test` e `alchemist` no app;
`test` na ferramenta; Patrol (ADR-0026) para a ponta a ponta contra a pilha local.

**Target Platform**: o projeto único do Supabase na nuvem (São Paulo, papel de staging,
ADR-0021); app da cliente em Android, iPhone e web de desenvolvimento; a ferramenta no
Windows do dono.

**Project Type**: banco + app mobile + ferramenta de linha de comando.

**Performance Goals**: lista do Descobrir e perfil do lugar em até 2 s em 95% das
aberturas, numa rede 4G e aparelho intermediário (SC-005), com 50 salões na cidade, 80
serviços e 20 profissionais por salão. No banco: busca até 150 ms e perfil até 80 ms
(p95, [contracts/public-read.md](contracts/public-read.md#metas-de-desempenho-sc-005)).
Mudança do salão visível na próxima abertura da tela (sem cache no servidor nem no
aparelho, SC-006).

**Constraints**:
- toda regra de acesso no banco (FR-051), com teste de isolamento por tabela;
- `SECURITY DEFINER` com `SET search_path = ''`; nenhuma função para `anon` fora das
  leituras públicas;
- nenhum `insert` ou `delete` direto para `authenticated` (guarda da spec 001);
- a localização da cliente nunca é guardada nem vai para log, Sentry ou PostHog (FR-046);
- o app só conhece a chave publicável; a ferramenta também;
- o Claude nunca aplica migration nem importa na nuvem.

**Scale/Scope**: 20 tabelas, 6 tipos enumerados, 2 buckets, 12 migrations, cerca de 45
funções para a API (8 de leitura pública), 17 arquivos pgTAP novos e 8 ampliados; no app,
3 repositórios reais, 3 serviços de dados, 14 mudanças de entidade; a ferramenta com 8
comandos.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano cumpre | Situação |
|---|---|---|
| I. Isolamento | Toda tabela nova com `establishment_id` tem RLS, políticas e GRANT na migration que a cria e uma seção em `070_isolation`; as tabelas filhas apontam para o pai pela chave composta (mesmo salão por construção, R2); os arquivos do Storage têm teste de isolamento próprio. `niches`, `service_types`, `holidays`, `cities` e `plans` são da plataforma, sem `establishment_id`, com teste de acesso próprio. | ok |
| II. Regra crítica no banco | Esta spec não agenda nem calcula horário livre. Limite do plano, jornada dentro do horário, ligação da conta e visibilidade pública ficam no banco, por trigger ou função; o app só mostra. | ok |
| III. Teste junto | Cada migration com o seu pgTAP no mesmo commit; cada ViewModel com `bloc_test`; cada tela com widget nos quatro estados e nos casos da 4.5; a ferramenta com testes Dart; ponta a ponta com Patrol. | ok |
| IV. Spec antes do código | Spec aprovada em 23/11/2026. Este plano espera a aprovação do dono. As quatro mudanças de forma nas entidades que a tabela da spec não lista ([contracts/app.md](contracts/app.md#o-que-muda-nas-entidades)) voltam para a tabela no mesmo PR. | ok |
| V. Dinheiro, tempo e idioma | Preços em `bigint` centavos e `Money` no app; ausências em `timestamptz`; horários em hora local (`time`) do fuso IANA do salão; "aberto agora" pelo fuso do salão, nunca do aparelho. Banco e código em inglês; textos do app no ARB. | ok |
| VI. Experiência completa e acessível | Toda tela nos estados de carregando, vazio, sem internet e erro (DS-06 para o que a V2 não desenhou); texto automático para foto sem descrição; textos reais no limite com fonte em 2×. | ok |
| VII. Segurança e privacidade | Conta da profissional, jornadas, ausências, motivos, declarações, moderação, plano e endereço de quem atende em casa nunca públicos; localização arredondada e descartada; declaração de autorização guardada. **Foto com pessoa publicada com autorização** é pública por finalidade (Q8a): o texto do princípio fala em "fotos de rosto em tabelas restritas". Ver Complexity Tracking e P5. | ok com ressalva |
| VIII. Mudança controlada | 12 migrations versionadas; seis dependências novas e o desenho das fotos num ADR (0028, rascunho no research), mais três reaproveitadas do ADR-0026; os dados reais entram atrás de uma chave só (a mesma que a spec 005 usa), desligada no `prod`. | ok |
| IX. Simplicidade | Busca no Postgres, sem motor à parte; sem Edge Function; sem tarefa agendada; moderação sem tabela própria; o plano do salão com só o que o limite precisa. As funções da dona sem tela nesta spec são o contrato que a importação usa agora e o Negócios depois (R1). | ok |

Reavaliado depois do desenho (data-model e contratos): continua como acima.

## Project Structure

### Documentation (this feature)

```text
specs/004-catalogo-e-equipe/
├── spec.md
├── plan.md              # este arquivo
├── research.md          # decisões R1 a R20, dependências e o rascunho do ADR-0028
├── data-model.md        # tipos, tabelas, taxonomia inicial, feriados, visibilidade, índices
├── quickstart.md        # como validar: banco, importação, app, volume, nuvem
├── contracts/
│   ├── rpc.md           # funções que gravam e os códigos de erro
│   ├── policies.md      # RLS, GRANT, helpers, triggers e Storage
│   ├── public-read.md   # leituras de visitante e cliente, metas de desempenho
│   ├── import.md        # planilha, ferramenta, funções do admin e a exceção à spec 001
│   ├── app.md           # repositórios, entidades, chave, demonstração e real, testes
│   └── spec-005.md      # o que a spec 005 recebe e os pontos de extensão
├── checklists/
└── tasks.md             # /speckit-tasks, depois da aprovação
```

### Source Code (repository root)

```text
supabase/
├── migrations/                      # C1 a C12, na ordem da seção "Ordem das migrations"
├── tests/database/
│   ├── 000_foundation.test.sql      # listas curtas: leituras públicas e helpers novos
│   ├── 001_helpers.test.sql         # helpers de cenário do catálogo
│   ├── 030_establishments.test.sql  # colunas novas, logo e capa por foto, chaves do envio
│   ├── 031_public_read.test.sql     # colunas novas classificadas; lista exige serviço visível
│   ├── 040_team.test.sql            # convite com registro
│   ├── 060_audit_log.test.sql       # ações novas
│   ├── 070_isolation.test.sql       # uma seção por tabela nova e uma para o Storage
│   ├── 100_taxonomy.test.sql a 116_import.test.sql   # 17 arquivos novos
│   └── perf/catalog_volume.sql      # volume do pior caso, fora do pgTAP (quickstart)
└── seed.sql                         # catálogo dos salões fictícios (sem fotos)

tools/catalog_import/                # pacote Dart do workspace (ADR-0028)
├── bin/catalog.dart
├── lib/                             # planilha, fotos, documento, cliente do Supabase
└── test/                            # inclusive a planilha de exemplo dos três salões

apps/cliente/
├── config/*.example.json            # HORELIA_REAL_DATA e as chaves do mapa (vazias)
├── android/, ios/, web/             # chave do mapa pelos dart-defines; textos de permissão
└── lib/
    ├── app/features.dart            # AppFeatures
    └── features/{establishment,discover,home,permissions,booking}/  # ver contracts/app.md

packages/horelia_ui/                 # estilo do mapa e pinos (tokens), aviso "Em breve"
packages/horelia_core/               # ConflictCodes novos da busca
```

**Structure Decision**: banco em `supabase/` (`CLAUDE.md`, seção 4); a ferramenta em
`tools/`, ao lado das outras, mas como pacote do workspace para entrar no `melos analyze`
e nos testes; o app segue o MVVM do ADR-0024. A regra de extração continua: nada vai para
`packages/` antes de o app Negócios precisar (exceto o que é design system).

## Desenho em uma página

| Tabela | Para que serve | Quem lê | Como se escreve |
|---|---|---|---|
| `niches`, `service_types` | taxonomia da Horélia | qualquer conta; visitante pela leitura pública | admin, por função |
| `plans`, `subscriptions` | limite de profissionais e plano do salão | planos: qualquer conta; plano do salão: a dona | admin, por função |
| `establishments` (colunas novas) | descrição, Instagram, comodidades, pagamentos, "vai até a cliente", iniciais | equipe; público pela leitura pública | a dona, edição direta validada |
| `establishment_niches`, `cities` | ordem das categorias; cidade de referência da busca | equipe; plataforma | a dona; admin |
| `services`, `service_variants`, `service_addons` | o que o salão oferece | equipe; público pelas leituras | a dona, por função; admin tira do ar |
| `staff_members`, `staff_services` | quem atende e o que faz | equipe; público pelas leituras | a dona; a profissional, o próprio perfil |
| `business_hours`, `work_schedules`, `establishment_closures`, `holidays`, `establishment_holiday_openings` | quando o salão e cada profissional atendem | equipe (jornada: a profissional só a dela); público só o horário do salão e os dias fechados | a dona; admin nos feriados |
| `staff_time_off` | folgas, férias, bloqueios | dona, gerência, a própria profissional | dona, gerência, a própria profissional |
| `catalog_photos`, `photo_authorizations` | fotos e declarações | equipe (declarações: a dona); público só as fotos vivas | dona; profissional as dela; admin tira do ar |
| `catalog_imports` | rastro de cada importação | a dona e o admin | só a importação |

## Ordem das migrations

Cada migration é um commit próprio (`feat(db): ...`), com o seu pgTAP, criada com
`npx supabase migration new <nome>`. Vêm depois das 9 da spec 001; não dependem das da
spec 003, exceto a C12. Numeração "C" para não colidir com a da spec 003 (10 a 15).

| # | Nome | Conteúdo | Teste | Cobre |
|---|---|---|---|---|
| C1 | `add_catalog_types_and_taxonomy` | os 6 tipos; `private.search_fold`; `niches` e `service_types` com a carga inicial aprovada; funções do admin para a taxonomia | `100`, `000` | FR-001 a FR-003, US-029 |
| C2 | `add_plans_and_subscriptions` | `plans` com os 4 planos; `subscriptions`; `admin_update_plan`, `admin_set_establishment_plan`; histórico `subscription.plan_set` | `101`, `060`, `070` | FR-019, Q4 |
| C3 | `add_establishment_public_profile` | 6 colunas em `establishments`, validação e grant por coluna; `establishment_niches` e `reorder_niches`; `cities` com as duas cidades | `102`, `031`, `070` | FR-011, FR-030, FR-031, FR-045 |
| C4 | `add_services` | `services`, `service_variants`, `service_addons`; `private.apply_service`; `save_service`, `set_service_status`, `reorder_services` | `103`, `070` | FR-004 a FR-012, US-021 |
| C5 | `add_staff_members` | `staff_members`, `staff_services`; limite do plano com trava; histórico da equipe; `private.my_staff_member_ids`; `invitations.staff_member_id`, ligação no aceite e `create_invitation` com o registro; `save_staff_member`, `update_staff_profile`, `set_staff_member_active`, `set_staff_services`, `link_staff_member`, `unlink_staff_member` | `104`, `105`, `106`, `040`, `060`, `070` | FR-013 a FR-022, US-022 |
| C6 | `add_hours_and_time_off` | `business_hours`, `work_schedules` (nasce do horário do salão; cabe nele, por constraint adiada), `establishment_closures`, `holidays` (2026 a 2030), `establishment_holiday_openings`, `staff_time_off`; `private.is_open_at`, `private.closed_days`; as funções de horário e ausência | `107`, `108`, `109`, `070` | FR-023 a FR-029, US-023 |
| C7 | `add_catalog_media` | buckets e políticas do Storage; `catalog_photos`, `photo_authorizations`; limites; logo e capa por trigger (sai o grant direto); `add_photo`, `update_photo`, `reorder_photos`, `delete_photo`, `list_replaced_media` | `110`, `111`, `030`, `070` | FR-031 a FR-038, FR-055, US-028 |
| C8 | `add_catalog_moderation` | tirar do ar e devolver foto e serviço; histórico `moderation.*` | `112`, `060` | FR-036, US-028 |
| C9 | `add_public_catalog_reads` | helpers de visibilidade; as 8 leituras públicas; `list_public_establishments` exige serviço visível; índices GIST e de trigramas | `113`, `114`, `115`, `031`, `000` | FR-039 a FR-049, FR-052, FR-053, US-024, US-026, US-027 |
| C10 | `extend_review_requirements` | `private.missing_requirements` com as chaves `service`, `business_hours`, `cover`, `accent_color` | `030`, `050` | FR-060, Q9a |
| C11 | `add_catalog_import` | `catalog_imports`; `admin_get_import_state`, `admin_import_catalog` (com os convites da equipe, P8), `admin_set_listed`; histórico | `116`, `060`, `070` | FR-057 a FR-059, US-025 |
| C12 | `add_staff_unlink_on_account_deletion` | trigger em `profiles` quando `deleted_at` é preenchido: desliga os registros (Q5d). **Espera a migration 10 da spec 003** | `106` | FR-017 |

Depois das migrations: `seed.sql` com o catálogo dos salões fictícios
(`chore(db): seed the demo catalog`).

Regras de cada migration (conferidas pelas guardas de `000_foundation`): tabela nova com
`enable row level security`, políticas e `grant` explícito; nada para `anon`; nada para
`service_role`; função nova `security definer` com `search_path` vazio e `grant execute`
só para quem chama; helper novo do `private` na lista curta das guardas.

## Como as migrations chegam à nuvem

Igual à spec 001 (plano dela, "Como as migrations chegam à nuvem"):

1. As 11 primeiras migrations são escritas e testadas no banco local, na worktree da
   frente do banco (`db reset`, `test db`, `db lint`), com o Docker da sessão do Claude
   ou, se ele não subir, só pelo CI, e isso é avisado.
2. O orquestrador leva a cadeia inteira para a `main` de uma vez, depois de tudo passar
   no local: todo push com migration aplica na nuvem, e migration aplicada não se edita.
3. O `main.yml` aplica, depois do pgTAP, com as credenciais do Environment `staging`. Os
   buckets nascem pela própria migration.
4. A C12 vai numa integração própria, depois da migration 10 da spec 003 estar na `main`.
5. O seed não vai para a nuvem. Os salões de teste da nuvem entram pela importação, que
   só o dono roda (Q12b).

## O app da cliente

Resumo; o contrato completo está em [contracts/app.md](contracts/app.md).

- **Chave** `HORELIA_REAL_DATA` no `config/<env>.json`, com padrão por flavor (ligada
  em `dev` e `stg`, desligada em `prod`). Desligada, o app é o da spec 002. É a mesma
  chave que a spec 005 usa para a agenda real (uma só para os dados reais).
- **Repositórios reais** atrás das mesmas interfaces: `SupabasePlaceRepository` (com um
  repositório na frente que manda os três salões de demonstração para a demonstração),
  `SupabaseSearchRepository` e `CatalogHomeRepository`. Agendamentos, favoritos e
  notificações continuam de demonstração.
- **"Em breve"**: o agendamento e a lista de espera de um salão real mostram o aviso do
  DS-06, por botão ou por link (FR-050), até a implementação da spec 005 tirar o estado.
- **Entidades**: as dez mudanças da tabela da spec, mais quatro que o plano acrescenta:
  `DayHours` com faixas (o almoço, US-023 cenário 2), `Place.hasServices` ("sem serviços
  no momento", Q9d), `SearchResults.locationKnown` e `SearchFilters.area` (mapa). As quatro
  voltam para a tabela da spec no mesmo PR.
- **Localização** real com `geolocator`, arredondada a três casas; **buscas recentes** no
  aparelho com `shared_preferences`; **mapa** com `google_maps_flutter` quando houver a
  chave.
- **Demonstração e lojas**: `lib/demo/` e `assets/demo/` continuam, e o
  `tools/quality/check_no_demo.sh` continua barrando o build de loja.

## Testes

Banco (pgTAP), cada arquivo com o próprio cenário entre `begin` e `rollback`:

| Arquivo | Prova |
|---|---|
| `100_taxonomy` | 15 nichos na ordem da VIS-04, nenhum termo vetado; tipos e "Outro" por nicho; só o admin muda; tipo desativado barra serviço novo e mantém os antigos |
| `101_plans` | os quatro planos e limites; admin muda limite sem desativar ninguém; plano do salão só pelo admin; ninguém mais lê o plano do salão |
| `102_establishment_profile` | validação de descrição, Instagram, iniciais, listas; só a dona edita; ordem das categorias |
| `103_services` | cada modo de preço; opções (menos de duas, incompleta, sob avaliação com opções); adicionais; nome repetido no nicho e em nichos diferentes; pausar, reativar no mesmo lugar, excluir sem volta; gerência e profissional recusadas; gravar de novo com o mesmo `id` não duplica |
| `104_staff` | cadastro sem login; quem faz o quê; profissional edita só o próprio perfil; desativada some; registro em dois salões sem ver um ao outro |
| `105_staff_limit` | limite do Flor (a quarta recusada com o plano seguinte no `detail`); a dona que atende ocupa a vaga do Botão; plano menor não desativa ninguém e só deixa ativar abaixo do limite; reativar no limite recusado; sem plano vale o Botão |
| `106_staff_link` | convite de profissional exige registro; aceite por e-mail e confirmação por link ligam; registro ou conta já ligados recusam o aceite inteiro; vínculo desativado tira o acesso e reativar devolve; dona liga a si e à gerência; exclusão da conta desliga (C12) |
| `107_hours` | faixas sobrepostas, invertidas e além da meia-noite recusadas com código (nunca `slot_unavailable`); jornada nasce igual ao horário; jornada fora recusada; reduzir o salão com jornada fora recusado (P1); fechamentos; feriados com e sem abertura |
| `108_time_off` | dona, gerência e a própria lançam; profissional para outra recusada; dia inteiro de meia-noite a meia-noite local; cruzadas recusadas; motivo invisível para a profissional colega e para o público |
| `109_open_now` | tabela de casos de "aberto agora", "fecha às" e "abre às" (faixas, almoço, fechamento, feriado, virada do dia, salão em outro fuso e um fuso com horário de verão): a mesma tabela do teste Dart |
| `110_photos` | limites por tipo; declaração obrigatória; portfólio com serviço que ela faz; logo e capa atualizam `establishments`; apagar devolve os caminhos; dona não edita mais `logo_path` direto |
| `111_storage_policies` | dona envia no próprio prefixo e não no de outro; profissional só em `staff/<dela>/`; visitante não lista; ninguém sobrescreve; `catalog-held` só admin |
| `112_moderation` | tirar do ar e devolver foto e serviço, com motivo; a dona vê o motivo e não desfaz; histórico |
| `113_public_read` | cada leitura com salões em cada situação; serviço sem profissional, profissional sem serviço, salão sem serviço visível (fora das listas, abre pelo endereço com `has_visible_services` falso); portfólio com serviço fora do ar sai sem serviço; `home_service` sem rua e com o ponto arredondado também na distância; nada do FR-052 em resposta nenhuma |
| `114_search` | as 30 buscas do SC-007 ([quickstart.md](quickstart.md#4-busca-sc-007)); filtros; ordens; relevância pela fórmula; sem localização; alternativas da busca vazia; sugestões com contagem por tipo; códigos de filtro inválido |
| `115_public_shape` | as chaves de cada resposta iguais às listas de [contracts/public-read.md](contracts/public-read.md) |
| `116_import` | os casos de [contracts/import.md](contracts/import.md#testes), inclusive os convites da equipe (P8) |

Ampliados: `000_foundation` (listas curtas e a guarda de grants continuam sem exceção),
`030_establishments`, `031_public_read`, `040_team`, `050_platform_review` (aprovação
confere as chaves novas), `060_audit_log` (cada ação nova gera exatamente um registro) e
`070_isolation` (uma seção por tabela nova e a do Storage, com a tabela de
[contracts/policies.md](contracts/policies.md#o-que-os-testes-de-isolamento-provam)).

App e ferramenta: [contracts/app.md](contracts/app.md#testes-do-app) e
[contracts/import.md](contracts/import.md#testes). Casos da 4.5: tabela em
[contracts/app.md](contracts/app.md#casos-do-workflowmd-45), com os que não se aplicam e
o motivo (CHK030).

Revisão de segurança antes de levar para a `main`: `/security-review` e
`anthropic-skills:supabase-security` (`CLAUDE.md`, seção 14), com foco nas leituras
públicas, nas políticas do Storage e na importação.

Limites conhecidos: o pgTAP não abre duas conexões (o limite do plano com duas ativações
ao mesmo tempo é garantido pela trava e testado em sequência); "deixa de abrir pelo
endereço em até 24 horas" e o desempenho no aparelho são provados no roteiro manual do
quickstart, não no pgTAP.

## Ordem de entrega

| Fase | Conteúdo | Depende de | Libera |
|---|---|---|---|
| 0 | ADR-0028 (do rascunho); pedido da frase da constitution (P5); `ConflictCodes` da busca | aprovação deste plano e da lista de tipos | tudo |
| 1 | C1 a C8 com pgTAP | spec 001 na `main` | as regras de US-021 a US-024, US-028, US-029 |
| 2 | C9 e C10 com pgTAP; seed | fase 1 | leituras públicas |
| 3 | C11, a ferramenta e a planilha de exemplo; importação local de ponta a ponta | fase 2 | US-025 no banco local |
| 4 | app: `AppFeatures`, cliente do Supabase no DI, `PublicCatalogService`, DTOs, perfil do lugar real, "Em breve" | fase 2 | US-027 |
| 5 | app: Início e Descobrir reais, localização, buscas recentes, filtros | fase 4 | US-026 |
| 6 | mapa real | fase 5 e o Google Cloud do dono (item 11) | US-030; sem a conta, fica para depois e a troca Lista e Mapa some (Q11) |
| 7 | C12 | migration 10 da spec 003 na `main` | FR-017 completo |
| 8 | documentos, revisão de segurança, pedidos ao orquestrador | fases 1 a 5 | integração na `main` |

A primeira coisa que o dono vê no celular: depois das fases 1 a 4 integradas e de ele
importar um salão de teste na nuvem, o perfil desse salão abre pelo endereço com os dados
reais.

## O que o dono faz fora do código

Nenhum valor de chave entra no repositório, no chat ou nos documentos: cada um vai direto
no painel ou no arquivo indicado.

1. **Aprovar a lista de tipos de serviço** de cada nicho
   ([data-model.md](data-model.md#lista-inicial-q2b-para-o-dono-aprovar)). Bloqueia a C1.
2. **Responder P1 a P8** (abaixo), ou deixar valer as recomendações.
3. **Conferir os centros das cidades** de `cities` (Santo Antônio da Platina e
   Jacarezinho).
4. **Imagens dos 15 nichos**, com licença de uso, uma por nicho, nomeadas pelo código
   (`cabelo.jpg`...). O admin envia com `niche-images`. Sem elas, o app mostra o fundo
   neutro.
5. **Texto das regras de conteúdo das fotos** (Q8c) e **validação da declaração de
   autorização com o advogado** (texto em [contracts/import.md](contracts/import.md#aba-fotos)).
   Bloqueia salões reais, não os de teste.
6. **Papel de admin na nuvem**: rodar uma vez o comando do primeiro admin (quickstart da
   spec 001), com a própria conta.
7. **Código por e-mail no Auth** (lista do dono do plano da spec 003): a ferramenta e as
   donas entram por ele. Bloqueia a importação na nuvem.
8. **Revisar o modelo de planilha** (`template`), antes de mandar para a primeira dona.
9. **Salões de teste na nuvem**: nomes começando com "Teste ·", plano escolhido, e
   encerrados antes da primeira cliente de fora (Q12b). Nunca no projeto de produção.
10. **Para cada salão-piloto**: a dona cria a conta no app (spec 003); você define o plano
    (Q4) com `plan`; recebe a planilha (com o e-mail de quem atende, P8) e as fotos com a
    declaração; roda `check`, depois `import --submit` e `approve`; manda o endereço para a
    dona conferir; depois da confirmação dela, roda `publish`. Quem tem e-mail na planilha
    entra no Negócios com ele e aceita o convite.
11. **Google Cloud** (só para a US-030): criar a conta de faturamento com alerta de
    orçamento; ligar Maps SDK for Android, Maps SDK for iOS e Maps JavaScript API; criar
    três chaves, cada uma restrita (Android: os pacotes de cada flavor e a impressão das
    chaves de assinatura, inclusive a chave fixa do `stg` da spec 003; iPhone: os bundles;
    web: `localhost` e, depois, o domínio); colar cada uma no `config/<env>.json` da sua
    máquina e como variável do Environment `staging` do GitHub (os nomes estão no
    `*.example.json`).
12. **No painel do Supabase**, depois que o CI aplicar: em Storage, os buckets
    `catalog-media` (público) e `catalog-held` (privado); em Data API, "Exposed schemas"
    continua sem `private`; em Advisors → Security, nenhum erro novo; o uso do Storage
    perto do limite de 1 GB do plano gratuito.

## Perguntas para o dono

O plano segue com a recomendação de cada item até você responder. As estimativas contam o
trabalho de uma pessoa com o Claude Code.

| # | Pergunta | Recomendação | Custo de cada opção |
|---|---|---|---|
| P1 | A dona reduz o horário do salão (fechar às 18h em vez das 19h) e uma profissional tem jornada até as 19h. O que acontece? A spec diz que a jornada cabe no horário do salão (Q6b), mas não diz o que fazer quando é o salão que muda. | **Recusar**, dizendo quem e em que dia fica de fora; a dona ajusta as jornadas antes (no beta, a planilha grava as duas coisas juntas). | Recomendado: zero além do previsto. Cortar as jornadas sozinho: meio dia, mas muda a jornada de alguém sem a dona ver uma por uma. Aceitar a jornada fora: contradiz a Q6b. |
| P2 | Com o catálogo real e a agenda ainda de demonstração, o chip "Horário hoje" e a seção "Quando" dos filtros ficam como? A busca real não sabe horário livre até a spec 005. | **Esconder** o chip e a seção quando o catálogo é real; voltam com a spec 005. | Recomendado: meio dia. Mostrar desligados com "Em breve": mais um estado e texto. Ignorar o filtro: a cliente pede "hoje" e vê salão sem horário. |
| P3 | Favoritar um salão real antes da spec de favoritos. Hoje o coração guarda em memória, e a aba Favoritos só conhece os salões de demonstração. | O coração **funciona em memória** como hoje, e a aba Favoritos **também mostra os salões reais**, lidos pela busca com a lista de ids. | Recomendado: meio dia (o parâmetro já está no contrato). Esconder o coração nos salões reais: zero, e o cartão muda. Deixar como está: o coração acende e a aba não mostra. |
| P4 | Quais feriados nacionais entram na carga automática (Q6c)? | **Os da lei federal e a Sexta-feira Santa**; Carnaval e Corpus Christi (ponto facultativo) ficam fora, e a dona lança como fechamento se fechar. | Zero nas três. Com Carnaval e Corpus Christi: o salão que abre precisa marcar "abrir" em cada um. Só os da lei: a Sexta-feira Santa vira fechamento lançado por cada dona. |
| P5 | Foto com pessoa (portfólio, foto da profissional) publicada com a autorização declarada é pública (Q8a). A constitution (VII) põe "fotos de rosto" em tabelas restritas com registro de acesso. E o termo que a cliente assina para o salão, a Horélia guarda? | **ADR-0028 (parte 4) e uma frase no princípio VII** (versão 0.1.4): "foto publicada com autorização declarada é pública por finalidade; foto de rosto sem essa autorização segue a regra restrita". **Não guardar o termo** no MVP: o salão guarda o dele, a Horélia guarda a declaração. Validar as duas coisas com o advogado. | Recomendado: o texto do ADR e da frase. Guardar o termo assinado: bucket privado, leitura registrada e mais um documento sensível sob guarda (1 a 2 dias). Sem a frase: a spec contradiz a constitution e o `/speckit-analyze` recusa. |
| P6 | HEIC na importação. A Q8d aceita HEIC, mas abrir HEIC no Windows exige um programa à parte. | A importação aceita **JPEG, PNG e WebP**; para HEIC, a ferramenta diz qual arquivo e como resolver (foto mandada pelo WhatsApp já chega em JPEG; no iPhone, Câmera → Formatos → "Mais compatível"). O app Negócios, depois, converte no próprio aparelho. | Recomendado: zero. HEIC na ferramenta: instalar e manter o ImageMagick na sua máquina (meio dia). |
| P7 | Na importação de novo, "o que saiu da planilha fica pausado, não excluído" (FR-058). Serviço fica pausado e profissional desativada. Mas foto não tem "pausada". | **Foto que saiu da planilha é apagada** (linha excluída logicamente e arquivo apagado); opção e adicional que saem do serviço também são excluídos logicamente, porque são parte dele. | Recomendado: zero. Foto "escondida pelo salão": mais uma situação, com o arquivo movido para fora do público e de volta (meio dia a 1 dia). |
| P8 | A agenda do salão da spec 005 (no Negócios, na web, já no beta) precisa que a dona e, de preferência, quem atende entrem. A Q1 desta spec dizia "no beta, todas as profissionais entram sem login", porque ninguém usaria o Negócios. A P7 do plano da 005 pede que a importação crie o convite. | A aba "Equipe" ganha **`email`, `papel` e `e_a_dona`**: a importação **cria o convite por e-mail da spec 001** apontando para o registro, em nome da dona, e **liga direto o registro da dona**. Sem e-mail, a profissional entra sem login, como antes. Quem entra no Negócios com aquele e-mail vê o convite e aceita. | Recomendado: meio dia (convites, testes, colunas da planilha), mais uma linha na exceção da spec 001 (o admin convida em nome da dona). Só a dona entra no beta: o registro dela ligado e nenhum convite (uma hora), e as profissionais dependem dela para ver a agenda. Sem login nenhum: a agenda da 005 fica sem quem a use. |

Leituras que o plano adota sem perguntar, por estarem na spec, no `CLAUDE.md` ou nas
specs 001 e 003:

- profissional com login vê só a própria jornada e as próprias ausências (PER-07);
- serviço "sob avaliação" não tem opções nem adicionais;
- duas ausências vivas da mesma profissional não se cruzam;
- a declaração de autorização vale sempre para foto da profissional e do portfólio, sem
  perguntar se aparece alguém (CHK015);
- na planilha, a profissional sem e-mail entra sem login (Q1); com e-mail, ganha o convite
  (P8);
- salão importado nasce fora da busca, até a dona confirmar (US-025, cenário 5);
- convite de profissional antigo, sem registro, continua valendo; a dona liga depois
  (CHK007);
- "na próxima vez que a tela abre" = tela nova ou "tentar de novo"; voltar para uma tela
  que ficou na pilha não lê de novo (CHK014);
- erro de digitação = uma letra trocada, faltando, sobrando ou duas trocadas de lugar,
  em palavra de cinco letras ou mais (CHK011);
- o título da busca mostra a cidade ativa mais perto da cliente (FR-045);
- fotos e catálogo de salão encerrado ficam guardados; o prazo de 90 dias depois do
  cancelamento é da spec de assinatura (CHK005);
- declarações ficam enquanto a foto existir, apagada ou não, e sobrevivem à exclusão da
  conta de quem declarou com o perfil anônimo (CHK033);
- "Como chegar", WhatsApp e Instagram abrem fora do app quando o `url_launcher` da spec
  003 já estiver no app; até lá, o aviso da spec 002.

## Contradições e ajustes encontrados

| Onde | O quê | Como o plano resolve |
|---|---|---|
| spec 004 × constitution VII | foto com pessoa publicada (Q8a) × "fotos de rosto em tabelas restritas" | P5: ADR-0028 (parte 4) e frase nova no princípio (orquestrador, com ADR, como a constitution pede) |
| spec 004 (interfaces da spec 002) | a tabela não lista `DayHours` com faixas, mas o FR-023 e a US-023 (cenário 2) exigem; o estado "sem serviços no momento" (Q9d) pede `Place.hasServices`; o mapa e a localização pedem `SearchResults.locationKnown` e `SearchFilters.area` | o plano acrescenta as quatro; pedido ao orquestrador para pôr na tabela da spec |
| spec 004, Q1 × plano da spec 005 (Q1 e P7 dele) | "no beta, ninguém da equipe tem login" × a agenda do salão na web já no beta | P8: a importação cria os convites e liga o registro da dona |
| plano da spec 005 (`entradas-da-004.md`) | nomes de colunas e uma chave só | o plano segue os nomes que a 005 assumiu (`business_hours.starts_at` e `ends_at` em `time`, `service_addons.duration_minutes` e `price_cents`, `staff_members.active`) e a chave única `HORELIA_REAL_DATA`; pgTAP da 004 em 100 a 116, fora da faixa 120 a 132 da 005 |
| spec 005, premissas 2 e 4 | duração e preço por profissional e escala A e B "se a 004 trouxer" | a 004 não traz (Q3, Q6a); registrado em [contracts/spec-005.md](contracts/spec-005.md#diferenças-com-o-texto-da-spec-005) |
| spec 001 | `create_invitation` ganha `p_staff_member_id`; `list_public_establishments` passa a exigir serviço visível; a dona deixa de editar `logo_path` e `cover_path` direto; o envio para análise ganha quatro chaves | migrations C5, C9, C7 e C10; pedido ao orquestrador para atualizar `data-model.md` e `contracts/` da spec 001 |
| spec 001 × Q1 | o admin cria e publica salão (exceção da importação) | só pela importação, com rastro, até a Fase 4 ([contracts/import.md](contracts/import.md#a-exceção-à-spec-001-fr-059)) |
| ADR-0019 | `23P01` vira `slot_unavailable`, que é da agenda | as funções desta spec nunca deixam a violação de exclusão sair crua (R17) |
| arquitetura, seções 6, 10 e 11 | `staff_services` com preço e duração, `work_schedules` com escala A e B, `establishment_niches` como "atende", `agenda_owner_id` em `staff_members`, assinatura de `search_establishments`, "limites por plano" na mídia | atualizar na implementação: Q3, Q6a, Q2a, ADR-0006 pela 005, `search_public_places` e Q8d |
| spec 002 (FR-005, SC-005) | "nada sai do aparelho" deixa de valer para o catálogo com a chave ligada | pedido ao orquestrador: nota na spec 002, como a spec 003 pediu para a conta |
| `CLAUDE.md`, seção 3 | "Google Maps + Places" | o Places não é usado nesta spec; entra com a tela de endereço do Negócios |
| `chaves-e-segredos.md` | a chave do Maps está prevista para "a spec do Descobrir", com um só nome | são três chaves, uma por plataforma; atualizar na implementação |

## Fora deste plano

- Tudo o que a spec põe fora do escopo: agenda e agendamento (spec 005), avaliações,
  favoritos de verdade, telas do Negócios e do painel do admin, preço por profissional,
  escala A e B, recursos físicos, área atendida e taxa de deslocamento, pacotes, vídeos,
  fotos privadas de antes e depois, cobrança, página pública na web.
- Compartilhar o perfil (depende do domínio e da página pública).
- Moderação automática dos arquivos por Edge Function (fica para quando o Negócios moderar
  pela tela, R11).
- Places API e autocompletar endereço.
- Prazo de guarda do catálogo de salão encerrado (spec de assinatura).

## Documentos a atualizar na implementação

Não fazem parte deste plano, mas mudam com ele (princípio IV):

- ADR-0028, do rascunho do [research.md](research.md); ADR-0026 junto, se a
  spec 004 chegar antes da 003.
- `.specify/memory/constitution.md`: a frase do princípio VII (P5), pelo orquestrador.
- `docs/architecture/ARCHITECTURE.md`: seções 6 (tabelas e colunas desta spec), 10 (as
  funções de busca) e 11 (buckets e limites iguais).
- `CLAUDE.md`: a ferramenta em `tools/` (seção 4) e os comandos dela (seção 5), pelo
  orquestrador.
- `supabase/README.md`: buckets, testes 100 a 116, a importação e o `reconcile`.
- `docs/engineering/chaves-e-segredos.md`: as três chaves do Maps.
- Spec 001 (`data-model.md`, `contracts/`), spec 002 (contrato dos repositórios, nota do
  FR-005) e a tabela "O que muda nas interfaces" desta spec: pedidos ao orquestrador.
- `docs/ROADMAP.md`: itens de Catálogo e Equipe (Fase 2) e EP-03 e EP-04 (Fase 3),
  pelo orquestrador.
- `docs/product/decisions.md`: as respostas de P1 a P8, pelo orquestrador.

## Rastreio dos requisitos

| Requisitos | Onde |
|---|---|
| FR-001 a FR-003 | C1; `100` |
| FR-004 a FR-012 | C4 (C7 para a foto, C9 para a imagem do nicho); `103` |
| FR-013 a FR-017 | C5 e C12; `104`, `106` |
| FR-018, FR-019 | C2 e C5; `101`, `105` |
| FR-020 a FR-022 | C5 e C9; `104`, `070` |
| FR-023 a FR-029 | C6; `107`, `108`, `109` |
| FR-030 a FR-038 | C3, C7, C8; `102`, `110`, `111`, `112` |
| FR-039, FR-061 a FR-064 | app ([contracts/app.md](contracts/app.md)) |
| FR-040 a FR-049 | C9 e app; `113`, `114`, `115` |
| FR-050 | app (`AppFeatures`, "Em breve") |
| FR-051 a FR-055 | todas as migrations; `070`, `111`, `113` |
| FR-056 | C2, C5, C8, C11; `060` |
| FR-057 a FR-059 | C11 e a ferramenta; `116` |
| FR-060 | C10; `030`, `050` |
| SC-001, SC-002 | `070`, `111`, `113`, `115` |
| SC-003 | `105` |
| SC-004, SC-006 | quickstart, seção 6 (nuvem) |
| SC-005 | quickstart, seção 5 (volume) e seção 6 (aparelho) |
| SC-007 | `114` e o teste Dart do repositório com a mesma lista |
| SC-008 | `116` e quickstart, seção 3 |
| SC-009 | `110`, `111` e quickstart, seção 6 |
| SC-010 | widget e a tabela da 4.5 |
| SC-011 | testes do `DeviceLocationService` e dos eventos do PostHog; quickstart, seção 6 |

## Complexity Tracking

| Violação | Por que é preciso | Alternativa mais simples recusada porque |
|---|---|---|
| Foto com pessoa pública, com autorização declarada, contra a letra do princípio VII ("fotos de rosto em tabelas restritas") | o portfólio e a foto da profissional são o produto (Q8a, decisão do dono) | manter toda foto de rosto restrita esvazia o portfólio e a equipe do perfil; a ressalva vira frase da constitution pela P5, com o ADR-0028 (parte 4) |
