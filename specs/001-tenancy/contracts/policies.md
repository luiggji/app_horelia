# Contrato: RLS, GRANT e helpers

O que cada tabela libera, para quem e por qual regra. Toda tabela tem
`ENABLE ROW LEVEL SECURITY`, as políticas e os `GRANT` na mesma migration que a cria.

Convenções:

- "a própria pessoa" = `(select auth.uid())`;
- "dona do salão" = `establishment_id in (select private.establishment_ids_for('{owner}'))`;
- "equipe do salão" = o mesmo, com os três papéis;
- "admin" = `(select private.is_platform_admin())`;
- "suporte com acesso" = `(select private.has_support_access(establishment_id))`;
- vínculo desativado não conta em nenhum helper;
- nenhuma tabela tem `insert` nem `delete` liberados: criar e remover é só por função;
- nenhum `GRANT` para `service_role` nesta spec.

## Helpers (schema `private`)

Todos `stable`, `security definer`, `set search_path = ''`. `EXECUTE` só para
`authenticated`.

| Função | Devolve |
|---|---|
| `private.has_role(p_establishment_id uuid, p_roles membership_role[])` | se quem chama tem vínculo ativo naquele salão com um dos papéis |
| `private.establishment_ids_for(p_roles membership_role[])` | os salões em que quem chama tem vínculo ativo com um dos papéis |
| `private.is_platform_admin()` | se quem chama tem o papel `admin` ativo |
| `private.is_platform_support()` | se quem chama tem o papel `support` ativo |
| `private.has_support_access(p_establishment_id uuid)` | se quem chama é suporte ativo com acesso aberto e dentro do prazo àquele salão |
| `private.current_user_confirmed_email()` | o e-mail da conta de quem chama, lido de `auth.users`, só se estiver confirmado |

Funções de trigger, validadores e a gravação do histórico também ficam no `private`,
sem `EXECUTE` para nenhum papel da API.

## Tabela por tabela

### `profiles`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `profiles_select_own` | `authenticated` | `select` | `id` é a própria pessoa |
| `profiles_update_own` | `authenticated` | `update` | idem, antes e depois |

`GRANT`: `select`; `update (full_name, phone_e164)` para `authenticated`. Nada para `anon`.

### `platform_roles`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `platform_roles_select_own` | `authenticated` | `select` | `profile_id` é a própria pessoa |
| `platform_roles_select_admin` | `authenticated` | `select` | admin |

`GRANT`: `select` para `authenticated`.

### `organizations`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `organizations_select_owner` | `authenticated` | `select` | `owner_profile_id` é a própria pessoa |
| `organizations_select_admin` | `authenticated` | `select` | admin |

`GRANT`: `select` para `authenticated`.

### `establishments`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `establishments_select_team` | `authenticated` | `select` | equipe do salão, em qualquer situação |
| `establishments_select_admin` | `authenticated` | `select` | admin |
| `establishments_select_support` | `authenticated` | `select` | suporte com acesso |
| `establishments_update_owner` | `authenticated` | `update` | dona do salão, antes e depois |

Não há política para visitante nem para cliente (Q2): uma política de linha não esconde
colunas, e no atendimento em domicílio a rua e o ponto exato não podem sair. Visitante e
cliente leem por `list_public_establishments` e `get_public_establishment`
([rpc.md](rpc.md)), que devolvem só as colunas públicas.

`GRANT`:

- `select` para `authenticated`; nada para `anon`;
- `update` só nestas colunas, para `authenticated`: `slug`, `name`, `kind`, `listed`,
  `timezone`, `postal_code`, `street`, `street_number`, `address_complement`,
  `district`, `city`, `state`, `latitude`, `longitude`, `whatsapp_e164`, `accent_color`,
  `tagline`, `logo_path`, `cover_path`.

Desde a spec 004, `logo_path` e `cover_path` saíram dessa lista: seguem o logo e a capa
publicados em `catalog_photos`, por trigger ([data-model](../data-model.md#o-que-a-spec-004-mudou)).

Ficam de fora da escrita direta: `id`, `organization_id`, `status`, `location` (gerada),
`created_at`, `updated_at`.

Triggers:

- validação (`slug_invalid`, `slug_reserved`, `invalid_name`, `invalid_timezone`,
  `invalid_accent_color`, `invalid_phone`, `invalid_address`);
- transição de situação (`invalid_status_transition`);
- somente leitura quando encerrado (`establishment_closed`);
- histórico: criação e mudança de `status`.

### `establishments_private`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `establishments_private_select_owner` | `authenticated` | `select` | dona do salão |
| `establishments_private_update_owner` | `authenticated` | `update` | dona do salão, antes e depois |

`GRANT`: `select`; `update (document_type, document_number, contact_email,
contact_phone_e164)` para `authenticated`. Nada para `anon`.

Admin e suporte com acesso leem por `read_establishment_private`, que grava a leitura
(Q1). Gerência e recepção e profissional não leem.

Triggers: validação (`invalid_document`, `invalid_email`, `invalid_phone`); somente
leitura quando encerrado; histórico com o documento mascarado.

### `memberships`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `memberships_select_own` | `authenticated` | `select` | `profile_id` é a própria pessoa |
| `memberships_select_owner` | `authenticated` | `select` | dona do salão |
| `memberships_select_admin` | `authenticated` | `select` | admin |
| `memberships_select_support` | `authenticated` | `select` | suporte com acesso |

`GRANT`: `select` para `authenticated`. Escrita só pelas funções da equipe.

Triggers: sempre uma dona ativa (`last_owner`); somente leitura quando encerrado;
histórico de criação, papel e situação.

### `invitations`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `invitations_select_owner` | `authenticated` | `select` | dona do salão |
| `invitations_select_invitee` | `authenticated` | `select` | `accepted_by` é a própria pessoa, ou `email` é o e-mail confirmado da conta dela (`private.current_user_confirmed_email()`, nunca só a claim do token) |
| `invitations_select_admin` | `authenticated` | `select` | admin |
| `invitations_select_support` | `authenticated` | `select` | suporte com acesso |

`GRANT`: `select` para `authenticated`; `execute` na coluna calculada
`effective_status`. Escrita só pelas funções de convite.

`token_hash` é legível por quem lê a linha. Não é segredo: sem o token original, o hash
não aceita convite nenhum.

Triggers: somente leitura quando encerrado; histórico de criação e de mudança de
situação.

### `support_access_grants`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `support_access_grants_select_owner` | `authenticated` | `select` | dona do salão |
| `support_access_grants_select_own` | `authenticated` | `select` | `support_profile_id` é a própria pessoa |
| `support_access_grants_select_admin` | `authenticated` | `select` | admin |

`GRANT`: `select` para `authenticated`. Escrita só pelas funções do suporte.

### `audit_log`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `audit_log_select_owner` | `authenticated` | `select` | dona do salão do registro |
| `audit_log_select_admin` | `authenticated` | `select` | admin |

`GRANT`: `select` para `authenticated`. Nenhum `GRANT` de escrita para ninguém.

Triggers `before update`, `before delete` e `before truncate` recusam a escrita de
qualquer papel da API e a escrita comum do `postgres` (o dono do banco pode desligá-los,
ADR-0025). Registros sem estabelecimento (papéis da plataforma) só o admin lê. O
suporte não lê o histórico (FR-024).

## O que os testes de isolamento provam (por tabela com `establishment_id`)

Com Salão A e Salão B:

| Quem | Tenta | Esperado |
|---|---|---|
| dona, gerência e recepção, profissional do A | ler linhas do B | zero linhas (o B só aparece pelas funções de leitura pública, se aprovado) |
| dona do A | `update` direto numa linha do B | zero linhas alteradas, nada muda no B |
| dona do A | chamar qualquer função com um `id` do B | `42501` |
| dona do A e profissional do B (mesma pessoa) | gerir a equipe do B | `42501` |
| pessoa com vínculo desativado no A | ler ou alterar o A | como quem não tem vínculo |
| visitante | ler qualquer tabela desta spec | erro de permissão (lê só pelas funções de leitura pública) |
| qualquer papel | `insert` ou `delete` direto | erro de permissão |
