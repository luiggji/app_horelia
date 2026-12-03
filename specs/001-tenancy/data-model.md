# Data Model: Tenancy

Tabelas, tipos e regras da spec 001. Nomes em inglês e `snake_case`, tabelas no plural,
chave `uuid` com `gen_random_uuid()`, tempo em `timestamptz` (`CLAUDE.md`, seção 7).
As políticas e os `GRANT` de cada tabela estão em [contracts/policies.md](contracts/policies.md).

Toda tabela tem `created_at` e `updated_at` (`updated_at` mantido por trigger), com uma
exceção: `audit_log` só tem `created_at`, porque nunca é alterado. Nenhuma tabela desta
spec tem `deleted_at`: nada aqui é apagado. Vínculo é desativado, convite é cancelado,
papel é retirado e salão é encerrado, sempre com a linha guardada.

## Visão geral

```mermaid
erDiagram
  auth_users ||--|| profiles : "cria por trigger"
  profiles ||--o{ platform_roles : "admin, suporte"
  profiles ||--o{ organizations : "dona"
  organizations ||--|{ establishments : "agrupa"
  establishments ||--|| establishments_private : "documento e contatos"
  establishments ||--|{ memberships : "equipe"
  profiles ||--o{ memberships : "pertence"
  establishments ||--o{ invitations : "convida"
  establishments ||--o{ support_access_grants : "acesso do suporte"
  establishments ||--o{ audit_log : "histórico"
```

## Tipos enumerados

| Tipo | Valores | Na spec |
|---|---|---|
| `membership_role` | `owner`, `manager`, `professional` | dona; gerência e recepção; profissional |
| `membership_status` | `active`, `inactive` | ativo, desativado |
| `establishment_kind` | `salon`, `studio`, `clinic`, `solo`, `home_service` | salão, studio, clínica, autônoma, atendimento em domicílio |
| `establishment_status` | `draft`, `pending_review`, `approved`, `suspended`, `closed` | rascunho, em análise, aprovado, suspenso, encerrado |
| `invitation_status` | `pending`, `awaiting_confirmation`, `accepted`, `declined`, `cancelled`, `expired` | pendente, aguardando a dona, aceito, recusado, cancelado, vencido |
| `platform_role` | `admin`, `support` | admin e suporte Horélia |

## Tabelas

### `profiles` (conta global)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | o mesmo `id` de `auth.users`. Excluir a conta **anonimiza** o perfil e guarda as linhas que apontam para ele (vínculos, organização, convites, papéis da plataforma, histórico), sem apagá-las (`CLAUDE.md`, seção 13; spec 003, FR-030 a FR-032). As chaves estrangeiras para isso ainda são uma tarefa de acompanhamento (tasks.md, F10) |
| `full_name` | `text` nulo | de 2 a 120 caracteres; nasce com o nome que o Google ou a Apple informarem, senão vazio |
| `phone_e164` | `text` nulo | celular do Brasil em E.164 (`+55`, DDD, 9 e oito dígitos); não é conferido por código (ADR-0011) |

- Criada por trigger quando a conta nasce (FR-001, R9). Não tem `establishment_id`: é a
  conta da pessoa, igual em todos os salões.
- Fora desta spec: CPF, data de nascimento, foto e índice de comparecimento, que a
  arquitetura lista para depois.

### `platform_roles` (papéis da plataforma)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `profile_id` | `uuid` | → `profiles` |
| `role` | `platform_role` | |
| `granted_by` | `uuid` nulo | → `profiles`; nulo só no primeiro admin |
| `revoked_at` | `timestamptz` nulo | preenchido quando o papel é retirado |
| `revoked_by` | `uuid` nulo | → `profiles` |

- Único: um papel ativo de cada tipo por pessoa (`profile_id`, `role` onde `revoked_at`
  é nulo). A mesma pessoa pode ser admin e suporte.
- Nunca se mistura com `memberships` (FR-019).

### `organizations`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `name` | `text` | nasce com o nome do primeiro estabelecimento |
| `owner_profile_id` | `uuid` | → `profiles`; quem criou o primeiro estabelecimento |

- Uma por dona no MVP, sem telas (FR-002, PER-09). O segundo estabelecimento da mesma
  pessoa entra na mesma organização.
- Fica acima do tenant, por isso não tem `establishment_id` (ADR-0005).

### `establishments` (o tenant)

Guarda o que a equipe do salão vê. Documento e contatos internos ficam em
`establishments_private` (R5). Visitante e cliente não leem a tabela: leem pelas funções
de leitura pública, que devolvem só as colunas públicas e, no atendimento em domicílio,
o endereço reduzido (Q2, ver "Leitura pública" abaixo).

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | é o `establishment_id` das outras tabelas |
| `organization_id` | `uuid` | → `organizations`; não muda |
| `slug` | `text` único | endereço na web; ver "Endereço na web" |
| `name` | `text` | nome fantasia, de 2 a 80 caracteres |
| `kind` | `establishment_kind` | |
| `status` | `establishment_status` | padrão `draft`; só muda por RPC |
| `listed` | `boolean` | aparecer na busca; padrão `true` (Q8); só tem efeito com `approved` |
| `timezone` | `text` | fuso IANA existente; padrão `America/Sao_Paulo` |
| `postal_code` | `text` nulo | CEP, 8 dígitos |
| `street`, `street_number`, `address_complement`, `district`, `city` | `text` nulos | `street_number` aceita "s/n" |
| `state` | `text` nulo | UF, 2 letras maiúsculas |
| `latitude`, `longitude` | `double precision` nulos | os dois juntos ou nenhum; dentro dos limites do globo |
| `location` | `geography(Point, 4326)` | gerada a partir do **ponto público**: `latitude` e `longitude` exatos, ou arredondados a duas casas no `home_service` (Q2); o app não escreve nela |
| `whatsapp_e164` | `text` nulo | WhatsApp de atendimento, E.164 do Brasil |
| `accent_color` | `text` nulo | `#RRGGBB` em maiúsculas, com contraste de pelo menos 4,5:1 contra `#F8F5F2` (R10) |
| `tagline` | `text` nulo | frase do salão, até 80 caracteres (conferir o limite com a folha DS-02 na implementação) |
| `logo_path`, `cover_path` | `text` nulos | caminho do arquivo; o bucket entra com a tela de upload (R11). Desde a spec 004, seguem as fotos e a dona não escreve direto ([O que a spec 004 mudou](#o-que-a-spec-004-mudou)) |

Regras:

- **Dados obrigatórios para enviar para análise** (FR-005), devolvidos por
  `establishment_missing_requirements` com estas chaves:
  `name`, `document`, `address` (CEP, rua, número, bairro, cidade e UF), `location`,
  `whatsapp`, `contact_email`, `timezone`. A spec 004 acrescentou `service`,
  `business_hours`, `cover` e `accent_color` ([O que a spec 004 mudou](#o-que-a-spec-004-mudou)).
- **Ciclo de situação**: só as transições da tabela do [plan.md](plan.md). Um trigger
  recusa qualquer outra com `invalid_status_transition`.
- **Encerrado** (`closed`): nenhuma escrita no salão nem nas tabelas dele
  (`establishment_closed`).
- **Suspenso**: some para clientes; a equipe continua lendo.
- Motivo de devolução e de suspensão ficam no histórico, não aqui.

#### Leitura pública (Q2)

Visitante e cliente leem por `list_public_establishments()` (aprovados e listados; desde a spec 004, só com um serviço visível) e
`get_public_establishment(p_slug)` (aprovado, listado ou não). As duas devolvem as mesmas
colunas, e nenhuma outra:

`id`, `slug`, `name`, `kind`, `timezone`, `postal_code`, `street`, `street_number`,
`address_complement`, `district`, `city`, `state`, `latitude`, `longitude`,
`whatsapp_e164`, `accent_color`, `tagline`, `logo_path`, `cover_path`.

No tipo `home_service` o endereço é a casa da profissional:

| Coluna | Salão, studio, clínica, autônoma | Atendimento em domicílio |
|---|---|---|
| `district`, `city`, `state` | como gravado | como gravado |
| `postal_code`, `street`, `street_number`, `address_complement` | como gravado | nulo |
| `latitude`, `longitude` | exatos | arredondados a duas casas (cerca de 1 km): o ponto aproximado do mapa |

- O arredondamento é fixo, não sorteado: consultar muitas vezes não aproxima do ponto
  exato.
- `location`, usada nas consultas de distância, já nasce do ponto público. A busca do
  Descobrir mede a distância até o ponto aproximado, e a distância não revela a casa.
- O endereço completo chega à cliente depois que ela agenda, por uma função da spec de
  agenda. A equipe do salão lê tudo direto na tabela.
- Trocar o tipo do salão muda a leitura pública na consulta seguinte; nada é copiado
  entre tabelas.

#### Endereço na web (`slug`)

- Formato: letras minúsculas sem acento, números e hífens, sem hífen no começo, no fim
  ou repetido; de 3 a 60 caracteres (`slug_invalid`).
- Sugerido a partir do nome na criação (até 56 caracteres, para caber o sufixo). Se já
  existir, ganha `-2`, `-3` e assim por diante até `-50`; depois disso,
  `slug_unavailable`. Uma conta tem no máximo 3 estabelecimentos em rascunho
  (`too_many_drafts`).
- A dona pode editar (FR-006). Endereço já usado: `already_exists`. Palavra reservada:
  `slug_reserved`.
- Lista inicial de palavras reservadas (o dono pode ajustar na aprovação): `admin`,
  `api`, `app`, `ajuda`, `entrar`, `sair`, `login`, `cadastro`, `conta`, `perfil`,
  `inicio`, `descobrir`, `busca`, `buscar`, `favoritos`, `agendar`, `agendamento`,
  `agendamentos`, `convite`, `convites`, `negocios`, `cliente`, `clientes`, `salao`,
  `saloes`, `planos`, `precos`, `suporte`, `contato`, `sobre`, `termos`, `privacidade`,
  `blog`, `horelia`, `www`, `static`, `assets`, `public`.

### `establishments_private` (dados privados)

| Coluna | Tipo | Regra |
|---|---|---|
| `establishment_id` | `uuid` PK | → `establishments`; 1 para 1, criada junto com o salão |
| `document_type` | `text` nulo | `cpf` ou `cnpj` |
| `document_number` | `text` nulo | sem pontuação, em maiúsculas; válido para o tipo (`invalid_document`); tipo e número juntos ou nenhum |
| `contact_email` | `text` nulo | e-mail de contato com a Horélia, em minúsculas |
| `contact_phone_e164` | `text` nulo | telefone de contato com a Horélia; opcional |

- Sem política para visitante nem para cliente (FR-012).
- O mesmo documento em dois salões é aceito; o admin vê o aviso em
  `get_establishment_review` (caso de borda da spec).
- No histórico, o número aparece mascarado (FR-023).

### `memberships` (vínculos)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | → `establishments` |
| `profile_id` | `uuid` | → `profiles`; quando a conta é excluída, o vínculo fica, desativado, apontando para o perfil anônimo (spec 003) |
| `role` | `membership_role` | |
| `status` | `membership_status` | padrão `active` |

- Único: (`establishment_id`, `profile_id`). Uma pessoa, um papel por salão (FR-013).
- **Sempre uma dona ativa** (FR-017): um trigger recusa com `last_owner` qualquer mudança
  que deixe o salão sem `owner` ativo. O trigger trava a linha do estabelecimento antes
  de contar, para duas mudanças ao mesmo tempo não passarem juntas.
- Reativar devolve o mesmo papel (FR-018): desativar só muda `status`.

### `invitations` (convites)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | → `establishments` |
| `role` | `membership_role` | só `manager` ou `professional` |
| `email` | `text` nulo | em minúsculas; preenchido no convite por e-mail |
| `token_hash` | `text` nulo, único | SHA-256 do token; preenchido no convite por link |
| `status` | `invitation_status` | padrão `pending`; nunca guarda `expired` |
| `expires_at` | `timestamptz` | criação + 7 dias |
| `invited_by` | `uuid` | → `profiles` |
| `accepted_by` | `uuid` nulo | → `profiles`; quem aceitou |
| `accepted_at` | `timestamptz` nulo | |
| `staff_member_id` | `uuid` nulo | → `staff_members` do mesmo salão; acrescentada pela spec 004 ([O que a spec 004 mudou](#o-que-a-spec-004-mudou)) |

- Exatamente um entre `email` e `token_hash`.
- Quando quem convidou deixa de ser dona ativa (desativada ou com outro papel), os
  convites dela `pending` e `awaiting_confirmation` viram `cancelled`, com o motivo
  `inviter_no_longer_owner` no histórico; aceitar e confirmar conferem de novo
  (`invitation_revoked`).
- `effective_status` (coluna calculada, só leitura): igual a `status`, menos quando está
  `pending` com a validade passada, que vira `expired`.

Ciclo:

```mermaid
stateDiagram-v2
  [*] --> pending: dona cria
  pending --> accepted: aceita por e-mail (vínculo ativo na hora)
  pending --> awaiting_confirmation: aceita por link
  pending --> cancelled: dona cancela
  awaiting_confirmation --> accepted: dona confirma (vínculo ativo)
  awaiting_confirmation --> declined: dona recusa
  pending --> expired: 7 dias (calculado, não gravado)
```

### `support_access_grants` (acessos do suporte)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | → `establishments` |
| `support_profile_id` | `uuid` | → `profiles`; quem abriu |
| `reason` | `text` | obrigatório, pelo menos 10 caracteres |
| `starts_at` | `timestamptz` | padrão agora |
| `expires_at` | `timestamptz` | no máximo `starts_at` + 60 minutos |
| `ended_at` | `timestamptz` nulo | preenchido se o suporte encerrar antes do prazo |

- O acesso vale enquanto: a pessoa ainda tem o papel `support`, `ended_at` é nulo e agora
  está entre `starts_at` e `expires_at`. Só leitura (FR-021).
- Um acesso aberto por pessoa do suporte e salão; no máximo 5 abertos ao mesmo tempo
  por pessoa do suporte.

### `audit_log` (histórico)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `created_at` | `timestamptz` | quando aconteceu |
| `establishment_id` | `uuid` nulo | → `establishments`; nulo nas ações da plataforma |
| `actor_id` | `uuid` nulo | quem fez; sem chave estrangeira, para o registro sobreviver à conta; nulo quando é o sistema |
| `actor_capacity` | `text` | `owner`, `manager`, `professional`, `platform_admin`, `platform_support`, `self` ou `system` |
| `action` | `text` | ver a lista abaixo |
| `table_name` | `text` | |
| `record_id` | `uuid` | |
| `old_data`, `new_data` | `jsonb` nulos | só as colunas que contam para aquela ação |
| `reason` | `text` nulo | obrigatório onde a spec pede motivo |

- Nenhum papel da API altera, apaga ou trunca (FR-023). Os triggers recusam também a
  escrita comum do `postgres`, mas o dono do banco pode desligá-los (ADR-0025).
- Sem prazo de exclusão no MVP (premissa da spec).

Ações gravadas (FR-022):

| Ação | Quando |
|---|---|
| `establishment.created` | `create_establishment` |
| `establishment.status_changed` | enviar para análise, aprovar, devolver, suspender, reativar, encerrar |
| `establishment.updated` | a dona muda nome, endereço na web, tipo, aparecer na busca, WhatsApp, endereço ou localização (só as colunas que mudaram; cor, frase, logo e capa não entram) |
| `establishment_private.updated` | a dona muda documento ou contatos (documento mascarado) |
| `establishment_private.read` | admin ou suporte lê os dados privados (Q1) |
| `invitation.created`, `invitation.cancelled`, `invitation.accepted`, `invitation.confirmed`, `invitation.declined` | funções de convite |
| `membership.created`, `membership.role_changed`, `membership.deactivated`, `membership.reactivated` | criação do salão, aceite de convite e funções de vínculo |
| `platform_role.granted`, `platform_role.revoked` | funções do admin e o comando do primeiro admin |
| `support_access.opened`, `support_access.closed` | funções do suporte |

Aceitar um convite por e-mail grava duas ações da lista: `invitation.accepted` e
`membership.created`. No convite por link, `invitation.accepted` é gravado quando a
pessoa aceita, e `invitation.confirmed` com `membership.created` quando a dona confirma.

## Índices

| Tabela | Índice | Para |
|---|---|---|
| `establishments` | único em `slug`; (`status`, `listed`) | abrir pelo endereço; listagem pública |
| `establishments_private` | `document_number` | aviso de documento repetido |
| `memberships` | único em (`establishment_id`, `profile_id`); (`profile_id`, `status`) | helpers das políticas |
| `invitations` | (`establishment_id`, `status`); `lower(email)` onde `pending`; único em `token_hash` | lista da dona; convites da pessoa; aceite por link |
| `support_access_grants` | (`support_profile_id`, `establishment_id`, `expires_at`) | helper do suporte |
| `audit_log` | (`establishment_id`, `created_at` decrescente); (`table_name`, `record_id`) | histórico do salão; histórico de um registro |
| `organizations` | `owner_profile_id` | reaproveitar a organização da dona |
| `platform_roles` | único parcial em (`profile_id`, `role`) | helpers da plataforma |

O índice espacial de `location` e o de busca por texto entram com a spec do Descobrir.

## O que a spec 004 mudou

A spec 004 (catálogo e equipe) mudou quatro coisas desta spec, nas migrations dela
(`supabase/migrations/20261124190*`). O texto acima continua valendo, com estas
diferenças:

- **`invitations` ganha `staff_member_id`** (`uuid` nulo, → `staff_members` do mesmo
  salão). O convite aponta para o registro da profissional; quando o convite vira
  `accepted`, um trigger liga o registro a quem aceitou (`staff_member_already_linked`
  se o registro já tem conta, `account_already_linked` se a conta já está em outro
  registro do salão). Migration `20261124190400_add_staff_members.sql`.
- **`list_public_establishments()` exige um serviço visível**: além de `approved` e
  listado, o salão só aparece com pelo menos um serviço que a cliente pode ver. As colunas
  e a assinatura não mudam; `get_public_establishment` não muda. Migration
  `20261124190800_add_public_catalog_reads.sql`.
- **`logo_path` e `cover_path` deixam de ser escritos pela dona.** Os dois passam a
  seguir o logo e a capa publicados em `catalog_photos` (o mais recente, não apagado e não
  retirado), por trigger; o `update` direto nas duas colunas foi retirado de
  `authenticated`. Migration `20261124190600_add_catalog_media.sql`.
- **Enviar para análise pede mais quatro chaves**: `service` (um serviço ativo feito por
  uma profissional ativa), `business_hours` (o horário do salão), `cover` (uma capa
  publicada) e `accent_color` (a cor do salão). São onze chaves ao todo, na mesma
  função e com a mesma forma. Migration `20261124190900_extend_review_requirements.sql`.

## Seed (só banco local)

Quatro estabelecimentos fictícios, com os nomes já usados nas telas de demonstração, em
Santo Antônio da Platina (a cidade do beta): um aprovado e listado, um aprovado e não
listado, um em análise e um atendimento em domicílio aprovado e listado (para ver a
leitura pública reduzida). Cada um com uma dona fictícia. As contas do seed não servem para entrar no app; os
testes não dependem do seed.
