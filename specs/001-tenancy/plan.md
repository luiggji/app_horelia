# Implementation Plan: Tenancy: estabelecimentos, equipe, papéis e auditoria

**Branch**: `001-tenancy` (sem branch do Spec Kit: trunk-based) | **Date**: 23/11/2026 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/001-tenancy/spec.md`

**Status**: aprovado pelo dono em 23/11/2026, com a recomendação de cada uma das nove perguntas (Q1 a Q9). A Q2 muda o plano: no tipo "atendimento em domicílio", a leitura pública mostra só bairro e cidade e um ponto aproximado no mapa (migration 4, que passa a levar as duas funções de leitura pública; R5 revisto).

## Summary

A spec 001 é só banco: cria as tabelas, as regras de acesso e o histórico que todas as
outras specs usam. Nenhuma tela e nenhum código de app entram aqui.

- **9 tabelas** no Postgres do Supabase: conta (`profiles`), organização
  (`organizations`), estabelecimento (`establishments`), dados privados
  (`establishments_private`), vínculo (`memberships`), convite (`invitations`), papéis da
  plataforma (`platform_roles`), acesso do suporte (`support_access_grants`) e histórico
  (`audit_log`).
- **Toda tabela nasce protegida** na mesma migration: RLS ligada, políticas e `GRANT`
  explícito por papel (R2).
- **O que muda permissão ou situação só acontece por função do banco** (RPC): criar
  salão, enviar para análise, aprovar, suspender, convidar, aceitar, trocar papel,
  desativar, abrir acesso do suporte. O app não grava direto nessas tabelas (R6).
- **Dados comuns do salão** (nome, endereço, WhatsApp, identidade, aparecer na busca) a
  dona edita direto, com validação por trigger. Só as colunas liberadas aceitam escrita.
- **Histórico por trigger**, que ninguém altera nem apaga, com CPF e CNPJ mascarados (R8).
- **Prova por teste**: um arquivo pgTAP por tabela e por grupo de funções, agindo como
  cada tipo de pessoa, e um teste de isolamento para cada tabela com `establishment_id`.
- **Entrega**: 9 migrations em ordem, validadas no banco local (Docker, no CI e na
  sessão do Claude) e aplicadas no projeto da nuvem só pelo CI (R12).

Decisões técnicas em [research.md](research.md); tabelas em [data-model.md](data-model.md);
funções, políticas e o que o app enxerga em [contracts/](contracts/); como validar em
[quickstart.md](quickstart.md).

## Technical Context

**Language/Version**: SQL e PL/pgSQL no Postgres 17 do Supabase. Nenhum código Dart nem
TypeScript nesta spec.

**Primary Dependencies**: Supabase CLI 3.2.0 (`package.json` da raiz, ADR-0021), pgTAP (já
vem com a CLI), extensões já instaladas (`postgis`, `unaccent`). Nenhuma extensão e nenhum
pacote novo (R11).

**Storage**: Postgres do Supabase, schema `public` para as tabelas e as funções que o app
chama; schema `private`, fora da API, para as funções internas (R1).

**Testing**: pgTAP com `npx supabase test db`; `npx supabase db lint` nos schemas `public`
e `private`. Os testes de guarda de `000_foundation` passam a cobrir também o `private`.

**Target Platform**: o projeto único do Supabase na nuvem (São Paulo), no papel de
staging (ADR-0021). Banco local com Docker no CI e nas sessões do Claude.

**Project Type**: banco de dados (migrations e testes). Sem app e sem Edge Function.

**Performance Goals**: as políticas resolvem "de quais salões esta pessoa é" uma vez por
consulta, não uma vez por linha (R3). Volume do beta: 25 estabelecimentos, poucas
centenas de vínculos; nenhuma meta de tempo específica além das NFRs da arquitetura.

**Constraints**:
- toda regra de acesso no banco (FR-025), nunca no app;
- `SECURITY DEFINER` sempre com `SET search_path = ''` e nomes qualificados;
- nenhuma tabela ou função acessível sem `GRANT` explícito (ADR-0021);
- regra recusada devolve um código em `snake_case` que o app já sabe traduzir (ADR-0019);
- banco só muda por migration; o Claude nunca aplica migration na nuvem.

**Scale/Scope**: 9 tabelas, 6 tipos enumerados, 27 funções para o app, cerca de 15
funções internas, 9 migrations, 13 arquivos pgTAP.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano cumpre | Situação |
|---|---|---|
| I. Isolamento | Toda tabela com `establishment_id` tem RLS, políticas e GRANT na mesma migration e um teste pgTAP de isolamento (A não lê nem escreve B). `profiles`, `organizations` e `platform_roles` não são dados de um estabelecimento (conta global, nível acima do tenant e plataforma, como no ADR-0005): têm RLS e teste de acesso próprio. | ok |
| II. Regra crítica no banco | Mudança de situação do estabelecimento, convites, vínculos, papéis e acesso do suporte só por RPC; um trigger recusa qualquer transição fora da lista; "sempre uma dona ativa" é garantido por trigger, não pela função. | ok |
| III. Teste junto | Cada migration entra com o seu arquivo pgTAP no mesmo commit. Cada função, política, trigger e validação tem pelo menos um caso que passa e um que é recusado. | ok |
| IV. Spec antes do código | Spec aprovada em 17/11/2026. Este plano espera a aprovação do dono; as perguntas abertas estão numeradas abaixo, cada uma com um padrão assumido. | ok |
| V. Dinheiro, tempo e idioma | Sem dinheiro nesta spec. Datas em `timestamptz`; fuso IANA por estabelecimento, validado. Tabelas, colunas, funções e códigos de erro em inglês. | ok |
| VI. Experiência completa e acessível | Sem telas. A cor do salão só é aceita com contraste AA (R10). | não se aplica |
| VII. Segurança e privacidade | CPF, CNPJ e contatos internos em tabela própria, sem política para visitante; leitura pela equipe Horélia registrada (Q1); permissões auditadas; nenhum segredo; o primeiro admin é definido fora do app. | ok |
| VIII. Mudança controlada | Só migrations versionadas, cada uma no seu commit. Nenhuma dependência nova. O ajuste no ADR-0005 entra junto com a implementação. | ok |
| IX. Simplicidade | Sem Edge Function, sem tarefa agendada, sem extensão nova, sem contexto de "salão ativo" no servidor. Leituras de apoio às telas ficam para as specs das telas. | ok |

Reavaliado depois do desenho (data-model e contratos): continua tudo ok.

## Project Structure

### Documentation (this feature)

```text
specs/001-tenancy/
├── plan.md              # este arquivo
├── research.md          # decisões R1 a R13
├── data-model.md        # tipos, tabelas, validações e ciclos de situação
├── quickstart.md        # como validar no banco local e na nuvem
├── contracts/
│   ├── rpc.md           # funções que o app chama e códigos de erro
│   ├── policies.md      # RLS e GRANT de cada tabela, e os helpers
│   └── data-api.md      # o que cada tipo de pessoa enxerga pela API
├── checklists/
│   └── requirements.md
└── tasks.md             # tarefas (/speckit-tasks), na ordem das migrations
```

### Source Code (repository root)

```text
supabase/
├── migrations/          # 9 migrations novas, na ordem da seção "Ordem das migrations"
├── tests/database/
│   ├── 000_foundation.test.sql    # guardas: passam a cobrir o schema private
│   ├── 001_helpers.test.sql       # funções de apoio dos testes (só local e CI)
│   ├── 010_validators.test.sql
│   ├── 020_profiles.test.sql
│   ├── 021_platform_roles.test.sql
│   ├── 030_establishments.test.sql
│   ├── 031_public_read.test.sql
│   ├── 032_establishments_private.test.sql
│   ├── 040_team.test.sql          # convites e vínculos
│   ├── 050_platform_review.test.sql
│   ├── 051_support_access.test.sql
│   ├── 060_audit_log.test.sql
│   └── 070_isolation.test.sql     # uma seção por tabela com establishment_id
└── seed.sql             # 3 salões fictícios, um em cada situação útil para o app

.github/workflows/checks.yml       # lint passa a incluir o schema private
```

Nada muda em `apps/` nem em `packages/`. Os códigos de erro novos entram em
`ConflictCodes` (`horelia_core`) quando a primeira tela os usar, na spec dela.

**Structure Decision**: tudo em `supabase/`, como o `CLAUDE.md` (seção 4) define. Os
nomes dos arquivos de teste seguem o `000_foundation.test.sql` que já existe.

## Desenho em uma página

| Tabela | Para que serve | Quem lê | Como se escreve |
|---|---|---|---|
| `profiles` | conta global (nome, celular) | a própria pessoa | nasce por trigger quando a conta é criada; a pessoa edita nome e celular |
| `platform_roles` | admin e suporte Horélia | a própria pessoa e o admin | RPC do admin; o primeiro admin, por comando do dono fora do app |
| `organizations` | agrupa os salões de uma dona | a dona da organização e o admin | criada junto com o primeiro salão |
| `establishments` | o salão: o que a equipe vê | a equipe; admin; suporte com acesso aberto. Visitante e cliente só pelas funções de leitura pública, com o endereço reduzido no atendimento em domicílio (Q2) | criação e situação por RPC; dados comuns por edição direta da dona |
| `establishments_private` | CPF ou CNPJ e contatos com a Horélia | a dona; admin e suporte por função que registra a leitura | edição direta da dona, validada |
| `memberships` | pessoa × salão × papel | a própria pessoa, a dona, admin, suporte com acesso | só RPC |
| `invitations` | convite por e-mail ou por link | a dona, a convidada, admin, suporte com acesso | só RPC |
| `support_access_grants` | acesso do suporte, com motivo e prazo | a dona, quem abriu, admin | só RPC |
| `audit_log` | histórico | a dona (do salão dela) e o admin | só trigger; ninguém altera nem apaga |

Papéis de estabelecimento (R4): `owner` (dona), `manager` (gerência e recepção, um papel
só) e `professional`. Papéis da plataforma: `admin` e `support`, em tabela à parte.

Ciclo do estabelecimento: `draft` → `pending_review` → `approved`, com `suspended` e
`closed`. Só estas transições existem:

| De | Para | Quem | Exige |
|---|---|---|---|
| `draft` | `pending_review` | dona | dados obrigatórios completos (FR-005) |
| `pending_review` | `approved` | admin | |
| `pending_review` | `draft` | admin | motivo |
| `approved` | `suspended` | admin | motivo |
| `suspended` | `approved` | admin | |
| qualquer, menos `closed` | `closed` | dona | não tem volta; o salão fica somente leitura |

## Ordem das migrations

Cada migration é um commit próprio (`feat(db): ...`), com o seu teste. A ordem existe
porque as políticas de uma tabela usam funções que leem outra.

| # | Nome | Conteúdo | Teste | Cobre |
|---|---|---|---|---|
| 1 | `add_private_schema_and_tenancy_types` | schema `private` (uso só para `authenticated`, nada exposto na API); os 6 tipos enumerados; `private.set_updated_at()` | `000` (guardas ampliadas), `001` | base |
| 2 | `add_tenancy_validators` | funções puras: CPF, CNPJ (inclusive alfanumérico), sugestão e formato do endereço na web, palavras reservadas, contraste da cor | `010` | FR-006, FR-009, casos de borda |
| 3 | `add_profiles_and_platform_roles` | `profiles` + trigger em `auth.users`; `platform_roles`; `private.is_platform_admin()` e `is_platform_support()`; RLS, políticas e GRANT das duas | `020`, `021` | FR-001, FR-019 |
| 4 | `add_establishments_and_memberships` | `organizations`, `establishments`, `establishments_private`, `memberships`, `support_access_grants`; helpers `private.has_role()`, `establishment_ids_for()` e `has_support_access()`; triggers de validação, de transição de situação, de "somente leitura quando encerrado" e de "sempre uma dona ativa"; `location` gerada do ponto público (Q2); RLS, políticas e GRANT das cinco, sem política pública em `establishments`; `list_public_establishments` e `get_public_establishment` (leitura pública reduzida no atendimento em domicílio, Q2) | `030`, `031`, `032`, `070` | FR-002 a FR-013, FR-017, FR-018, FR-021, FR-025 |
| 5 | `add_invitations` | `invitations` com RLS, políticas e GRANT; coluna calculada `effective_status` | `040`, `070` | FR-016 |
| 6 | `add_audit_log` | `audit_log` com RLS e GRANT só de leitura; triggers que recusam alterar, apagar e truncar; função que grava o registro (com máscara de CPF e CNPJ); triggers de histórico em todas as tabelas acima | `060`, `070` | FR-022 a FR-024 |
| 7 | `add_establishment_rpcs` | `create_establishment`, `establishment_missing_requirements`, `submit_establishment_for_review`, `close_establishment` | `030`, `060`, `070` | US-001 |
| 8 | `add_team_rpcs` | `create_invitation`, `cancel_invitation`, `accept_invitation`, `accept_invitation_link`, `confirm_invitation`, `decline_invitation`, `list_awaiting_confirmations`, `change_membership_role`, `deactivate_membership`, `reactivate_membership`, `leave_establishment` (Q4) | `040` | US-003 |
| 9 | `add_platform_rpcs` | `approve_establishment`, `return_establishment_to_draft`, `suspend_establishment`, `reactivate_establishment`, `get_establishment_review`, `read_establishment_private` (Q1), `grant_platform_role`, `revoke_platform_role`, `open_support_access`, `close_support_access`; `private.bootstrap_platform_admin` (não exposta) | `050`, `051`, `021` | US-005 |

Depois das migrations: `seed.sql` (commit `chore(db)`), ajuste do lint no CI
(`ci(ci)`) e os documentos da seção "Documentos a atualizar".

Regra de cada migration que cria tabela, conferida pelas guardas de `000_foundation`:
`enable row level security`, as políticas, e `grant` por papel. Nenhuma tabela desta spec
recebe `GRANT` para `service_role`: nenhuma Edge Function usa estas tabelas ainda.

## Como as migrations chegam à nuvem

1. As 9 migrations são escritas e testadas no banco local: `npx supabase db reset`,
   `npx supabase test db` e `npx supabase db lint`, na sessão do Claude (Docker com
   `dockerd`) ou, se o Docker não subir, só pelo CI, e isso é avisado.
2. A frente do banco trabalha na worktree dela. O orquestrador só leva para a `main`
   quando a cadeia inteira passa no local. Motivo: migration aplicada não se edita, e
   todo push na `main` aplica na nuvem.
3. No push, o `checks.yml` sobe o Postgres, aplica migrations e seed, roda o pgTAP e o
   lint. Só se passar, o job `migrations` do `main.yml` lista o que vai aplicar
   (`--dry-run`) e aplica no projeto da nuvem com as credenciais do Environment `staging`.
4. O Claude não roda `supabase db push`. Se o job falhar numa migration, ela não fica
   registrada na nuvem: corrige-se o arquivo num commit novo e as anteriores ficam como
   estão.
5. O seed não vai para a nuvem (o `db push` do CI não usa `--include-seed`).
6. Depois de aplicado, o dono confere no painel do Supabase que o schema `private` não
   está nos "Exposed schemas" e roda o comando único do primeiro admin
   ([quickstart.md](quickstart.md)).

## Testes

- **Isolamento por tabela** (`070_isolation`): para `establishments`,
  `establishments_private`, `memberships`, `invitations`, `support_access_grants` e
  `audit_log`, com Salão A e Salão B e uma pessoa de cada papel: quem é do A não lê
  linha do B, a escrita direta no B altera zero linhas, e toda RPC chamada com um id do
  B é recusada. Inclui a pessoa com vínculo nos dois (cada papel vale só no salão dele) e
  a pessoa com vínculo desativado.
- **Visitante** (`031_public_read`): com um salão em cada situação, o visitante só vê o
  aprovado e listado, o aprovado não listado abre pelo endereço na web, o visitante não
  lê a tabela direto, o atendimento em domicílio sai só com bairro, cidade e ponto
  aproximado (Q2), e as colunas da tabela e da leitura pública batem com as listas do
  contrato (o teste falha se aparecer uma nova sem classificação).
- **Histórico** (`060_audit_log`): cada ação do FR-022 gera exatamente um registro do
  tipo dela; `update`, `delete` e `truncate` falham para os papéis da API, e os
  triggers recusam a escrita comum do `postgres`; CPF e CNPJ aparecem mascarados.
- **Tabelas de casos** para as validações (CPF, CNPJ, endereço na web, cor) com os mesmos
  exemplos dos testes do `horelia_core`.
- **Guardas** (`000_foundation`): toda função `SECURITY DEFINER` de `public` e `private`
  fixa `search_path` vazio; nenhuma função é executável por `anon` fora de uma lista
  curta (`list_public_establishments` e `get_public_establishment`).
- **Revisão de segurança** antes de fechar: `/security-review` e a skill
  `supabase-security` (`CLAUDE.md`, seção 14).

Limite conhecido: o pgTAP não abre duas conexões ao mesmo tempo. As duas regras que
dependem de concorrência (a última dona e o link de uso único) são garantidas por trava
de linha e por `UPDATE` com condição, e testadas em sequência.

## Perguntas para o dono

O plano segue com a recomendação de cada item até você responder. Trocar a resposta
depois da implementação custa uma migration nova.

| # | Pergunta | Recomendação | Custo de cada opção |
|---|---|---|---|
| Q1 | Quando alguém da Horélia (admin ou suporte) lê o CPF, o CNPJ ou os contatos internos de um salão, isso fica no histórico? A constitution pede "registro de acesso" para documentos; a spec só lista o que é alterado. | **Sim.** Admin e suporte leem por uma função que grava a leitura; a dona vê quem olhou. A dona lê os próprios dados sem registro. | Sim: uma função e os testes dela (meio dia). Não: mais simples, mas a dona não sabe quando alguém viu o CPF dela. |
| Q2 | No tipo "atendimento em domicílio", o endereço completo aparece para as clientes? A spec trata o endereço como público para todos os tipos, e nesse tipo ele é a casa da profissional. | **Mostrar só bairro e cidade** nesse tipo. | Recomendado: uma coluna e uma regra na leitura pública (meio dia). Tudo público: zero, e expõe o endereço de casa. **Escolhido o recomendado:** a leitura pública passa por duas funções e `location` nasce do ponto público (migrations 4 e 7; R5 revisto). |
| Q3 | A dona pode editar os dados depois de enviar para análise e depois de aprovada? Trocar nome, CPF ou CNPJ depois de aprovada pede nova análise? Trocar o endereço na web quebra os links antigos? | **Pode editar sempre** (menos com o salão encerrado). Mudança de CPF ou CNPJ fica no histórico, sem tirar o salão do ar. Link antigo deixa de funcionar (sem redirecionamento no MVP). | Recomendado: zero. Nova análise a cada mudança: uma situação a mais e regras novas (1 a 2 dias), e o salão sai do ar por uma correção. Redirecionamento: uma tabela a mais (meio dia), sem uso até a página pública existir. |
| Q4 | Uma pessoa pode sair do salão por conta própria? O caso de borda fala em "a última dona não pode sair", mas o FR-015 diz que só a dona desativa vínculos. | **Sim**, qualquer pessoa sai sozinha, menos a última dona. | Sim: uma função pequena. Não: quem quiser sair depende de a dona tirar. |
| Q5 | O que gerência e recepção e a profissional enxergam nesta spec? | **Só o próprio salão (dados e situação) e o próprio vínculo.** Lista de vínculos, convites, dados privados e histórico ficam com a dona. A lista da equipe que a recepção usa na agenda vem da spec de Equipe. | Recomendado: zero. Recepção ver vínculos: uma regra de leitura e um teste. |
| Q6 | Avisos fora do banco: o e-mail do convite e o aviso à dona quando o suporte abre um acesso entram nesta spec? A história 5 diz "a dona é avisada"; o FR-021 pede que ela veja no histórico. | **Não agora.** Aqui o convite por e-mail aparece para quem entra com aquele e-mail, e o acesso do suporte aparece no histórico. O envio do e-mail entra com a tela de convidar (app Negócios); o aviso por push, com a spec de notificações. | Incluir agora: uma Edge Function, modelo de e-mail no Resend e testes (1 a 2 dias), sem tela que use. |
| Q7 | Convite por link já aceito, esperando a dona confirmar: tem prazo? | **Não.** Os 7 dias valem para aceitar; depois fica esperando até a dona confirmar ou recusar. | Com prazo: uma regra a mais, pequena. |
| Q8 | "Aparecer na busca" começa ligado ou desligado num salão novo? | **Ligado.** Só tem efeito depois da aprovação, e a descoberta é o produto. | Zero nas duas. |
| Q9 | 2FA do admin (e da dona no painel web, `CLAUDE.md` seção 13): o banco já exige agora? | **Não agora.** Entra com o painel do admin e o login na web; os helpers são o único lugar a mudar. | Exigir agora: o admin não consegue aprovar nada até existir a tela de 2FA. |

Leituras da spec que o plano adota sem perguntar, por já estarem escritas nela:
convite só para gerência e recepção ou profissional (uma segunda dona nasce de troca de
papel); a dona encerra o salão em qualquer situação; aceitar convite com vínculo
desativado no mesmo salão é recusado (a dona reativa); suporte abre quantos acessos
precisar, cada um de até 60 minutos; o admin não edita os dados do salão (devolve com
motivo).

## Fora deste plano

- Telas, repositórios Dart e códigos em `ConflictCodes` (specs dos apps).
- Leituras de apoio às telas: lista da equipe com nomes, "convites para mim" com o nome
  do salão, prévia do convite por link. Entram com as telas que as usam.
- Bucket `public-media` e regras de upload de logo e capa: aqui só as colunas com o
  caminho do arquivo (R11).
- Envio de e-mail e push (Q6); 2FA (Q9); exclusão de conta (EP-01).
- Profissionais sem login, serviços, jornadas, agenda, planos e cobrança (specs próprias).
- Índice de busca por distância e por texto (spec do Descobrir).

## Documentos a atualizar na implementação

Não fazem parte deste plano, mas mudam com ele (princípio IV):

- `docs/architecture/adr/0005-multi-tenant-rls.md`: de "proposto" para "aceito", com três
  papéis, helpers no schema `private` e a forma em conjunto do helper (R1, R3, R4).
- `docs/architecture/ARCHITECTURE.md`, seções 5 e 6: papéis, matriz (coluna "Recepção"
  vira "Gerência e recepção"; admin não edita o perfil), colunas de `profiles`,
  `establishments_private`.
- ADR-0025 para o histórico por trigger e a leitura registrada (R8, Q1): escrito junto com as tarefas.
- `supabase/README.md`: schema `private`, helpers de teste e o comando do primeiro admin.
- `docs/ROADMAP.md`: item Tenancy da Fase 2.

## Rastreio dos requisitos

| Requisitos | Onde |
|---|---|
| FR-001 | migration 3 (`profiles`, trigger em `auth.users`) |
| FR-002 | migrations 4 e 7 (`organizations`, `create_establishment`) |
| FR-003 a FR-009 | migrations 2, 4 e 7 (`establishments`, validações, ciclo, RPCs da dona) |
| FR-010, FR-011 | migration 4 (`list_public_establishments`, `get_public_establishment`) |
| FR-012 | migrations 4 e 9 (`establishments_private`, `read_establishment_private`) |
| FR-013 a FR-018 | migrations 4, 5 e 8 (`memberships`, `invitations`, RPCs da equipe) |
| FR-019 a FR-021 | migrations 3, 4 e 9 (`platform_roles`, `support_access_grants`, RPCs da plataforma) |
| FR-022 a FR-024 | migration 6 (`audit_log`) |
| FR-025, SC-001 | testes `070_isolation` e guardas |
| SC-002 | teste `031_public_read` |
| SC-003 | teste `060_audit_log` |
| SC-004 | teste `040_team` |
| SC-005 | teste `070_isolation` (pessoa com vínculo em dois salões) |
| SC-006 | teste `050_platform_review` |

## Complexity Tracking

Nenhuma violação da constitution a justificar.
