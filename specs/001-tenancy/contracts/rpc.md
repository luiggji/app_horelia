# Contrato: funções do banco (RPC)

As 27 funções que o app chama, todas no schema `public`. São a única forma de criar um
estabelecimento, mudar a situação dele e mexer em convites, vínculos, papéis da
plataforma e acessos do suporte, e a única forma de visitante e cliente lerem um
estabelecimento (Q2).

## Regras comuns

- `SECURITY DEFINER`, `SET search_path = ''`, nomes sempre qualificados.
- `GRANT EXECUTE` só para `authenticated`, com duas exceções:
  `list_public_establishments` e `get_public_establishment`, que também valem para
  `anon`.
- Toda função segue a mesma ordem:
  1. quem chama precisa estar logada (senão `42501`);
  2. o registro pedido precisa existir (senão `P0002`);
  3. quem chama precisa do papel **naquele estabelecimento** (senão `42501`);
  4. a regra de negócio (senão `P0001` com um código);
  5. a mudança, com o motivo e a condição de quem age anotados para o histórico.
- O papel é sempre conferido no estabelecimento do registro, nunca "em algum
  estabelecimento".
- Parâmetros com prefixo `p_`. Retorno mínimo: o `id` criado, ou nada.

## Erros

| SQLSTATE | Mensagem | O app recebe (ADR-0019) |
|---|---|---|
| `42501` | `forbidden` | `PermissionFailure` |
| `P0002` | `not_found` | `NotFoundFailure` |
| `P0001` | um dos códigos abaixo | `ConflictFailure(code)` |
| `23505` | endereço na web já usado | `ConflictFailure(already_exists)` |

Códigos de regra (`P0001`):

| Código | Quando |
|---|---|
| `establishment_incomplete` | falta dado obrigatório para enviar para análise; o `detail` lista as chaves, as mesmas de `establishment_missing_requirements` |
| `invalid_status_transition` | a mudança de situação não está na lista da spec |
| `establishment_closed` | o salão está encerrado: somente leitura |
| `reason_required` | devolver, suspender ou abrir acesso do suporte sem motivo |
| `invalid_name` | nome fora do tamanho |
| `slug_invalid`, `slug_reserved` | endereço na web fora do formato ou com palavra reservada |
| `slug_unavailable` | o nome e os sufixos de `-2` a `-50` já estão em uso |
| `too_many_drafts` | a conta já tem 3 estabelecimentos em rascunho |
| `invalid_document` | CPF ou CNPJ inválido, ou tipo sem número |
| `invalid_accent_color` | cor fora do formato ou sem contraste |
| `invalid_timezone` | fuso que não existe |
| `invalid_phone`, `invalid_email`, `invalid_address` | WhatsApp, telefone, e-mail, CEP, UF ou localização fora do formato |
| `invalid_tagline` | frase do salão com mais de 80 caracteres |
| `invalid_role` | convite com papel de dona |
| `invitation_expired` | convite com a validade passada |
| `invitation_not_pending` | convite já usado, cancelado ou fora da situação esperada |
| `invitation_email_mismatch` | a conta não entrou com o e-mail do convite, ou o e-mail não está confirmado |
| `invitation_revoked` | quem enviou o convite não é mais dona ativa do salão (o convite também é cancelado quando ela deixa de ser dona) |
| `already_member` | a pessoa já tem vínculo com o salão, ativo ou desativado |
| `last_owner` | a mudança deixaria o salão sem dona ativa |
| `invalid_membership_state` | desativar quem já está desativada, reativar quem já está ativa |
| `invalid_duration` | acesso do suporte fora de 1 a 60 minutos |
| `reason_too_short` | motivo do acesso do suporte com menos de 10 caracteres |
| `support_access_already_open` | o suporte já tem um acesso aberto àquele salão |
| `too_many_support_accesses` | o suporte já tem 5 acessos abertos |
| `role_already_granted`, `role_not_granted` | papel da plataforma repetido ou inexistente |
| `account_not_eligible` | papel da plataforma para uma conta com e-mail não confirmado ou de SSO |
| `account_ambiguous` | o e-mail bate com mais de uma conta |
| `audit_log_immutable` | qualquer tentativa de alterar, apagar ou truncar o histórico |
| `platform_admin_exists` | o comando do primeiro admin, quando já há um admin ativo |

## Leitura pública

As duas funções devolvem as mesmas colunas, só as públicas, com o endereço reduzido no
atendimento em domicílio (lista e regra em
[data-model.md](../data-model.md#leitura-pública-q2)). São `stable` e aceitam os filtros
e a ordenação da API (`?city=eq...`, `?order=name`).

### `list_public_establishments()`

- **Quem**: qualquer pessoa, com ou sem conta.
- **Faz**: devolve os estabelecimentos `approved` e listados (FR-010). É a base da
  lista; a busca por distância e por texto entra com a spec do Descobrir, usando a mesma
  forma de leitura.
- **Desde a spec 004**: só entra o salão com pelo menos um serviço visível; colunas e
  assinatura iguais ([data-model](../data-model.md#o-que-a-spec-004-mudou)).
- **Retorno**: zero ou mais linhas.

### `get_public_establishment(p_slug text)`

- **Quem**: qualquer pessoa, com ou sem conta.
- **Faz**: devolve as colunas públicas do estabelecimento com aquele endereço na web,
  se ele está `approved`, listado ou não (FR-011).
- **Retorno**: zero ou uma linha. Rascunho, em análise, suspenso, encerrado e
  inexistente devolvem zero linhas, sem distinguir um do outro.

## Dona: estabelecimento

### `create_establishment(p_name text, p_kind establishment_kind) returns uuid`

> **Fechada desde a migration `20261205122600`** (spec 010 FR-001, auditoria antes do beta):
> nenhum papel da API executa mais; o salão novo nasce só pelo rascunho do admin
> (`admin_create_establishment_draft`). O texto abaixo fica como histórico.

- **Quem**: qualquer pessoa com conta (FR-003).
- **Faz**: cria a organização da pessoa, se ela ainda não tem; cria o estabelecimento em
  `draft`, com o endereço na web sugerido; cria a linha de dados privados, vazia; cria o
  vínculo `owner` ativo.
- **Limites**: no máximo 3 estabelecimentos em rascunho por conta; o endereço na web
  tenta o nome e depois `-2` até `-50`.
- **Histórico**: `establishment.created` e `membership.created`.
- **Erros**: `invalid_name`, `too_many_drafts`, `slug_unavailable`.

### `establishment_missing_requirements(p_establishment_id uuid) returns text[]`

- **Quem**: a dona e o admin.
- **Faz**: lista o que falta para enviar para análise, com as chaves `name`,
  `document`, `address`, `location`, `whatsapp`, `contact_email`, `timezone`. Lista
  vazia quer dizer pronto.
- **Desde a spec 004**: mais quatro chaves, `service`, `business_hours`, `cover` e
  `accent_color` (onze ao todo). Valem também para `submit_establishment_for_review` e
  `approve_establishment` ([data-model](../data-model.md#o-que-a-spec-004-mudou)).

### `submit_establishment_for_review(p_establishment_id uuid)`

- **Quem**: a dona.
- **Faz**: `draft` → `pending_review`.
- **Histórico**: `establishment.status_changed`.
- **Erros**: `establishment_incomplete`, `invalid_status_transition`.

### `close_establishment(p_establishment_id uuid)`

- **Quem**: a dona.
- **Faz**: qualquer situação, menos `closed` → `closed`. Não tem volta.
- **Histórico**: `establishment.status_changed`.
- **Erros**: `invalid_status_transition`.

Os outros dados do salão (nome, endereço, WhatsApp, identidade, aparecer na busca,
endereço na web, documento e contatos) a dona edita direto nas tabelas, com as
validações de [policies.md](policies.md).

## Dona: equipe

### `create_invitation(p_establishment_id uuid, p_role membership_role, p_email text default null)`

- **Quem**: a dona (FR-015).
- **Faz**: cria um convite `pending` com validade de 7 dias. Com `p_email`, é convite
  por e-mail. Sem, é convite por link.
- **Retorno**: `invitation_id` e `token`. O `token` só vem no convite por link e só
  nesta resposta: o banco guarda apenas o hash.
- **Histórico**: `invitation.created`.
- **Erros**: `invalid_role`, `invalid_email`, `already_member` (o e-mail é de alguém que
  já tem vínculo), `establishment_closed`.
- **Desde a spec 004**: a assinatura é `create_invitation(p_establishment_id uuid,
  p_role membership_role, p_email text default null, p_staff_member_id uuid default
  null)`; a de três parâmetros foi apagada. O convite de `professional` exige
  `p_staff_member_id` (`staff_member_required`); o de `manager` pode ter. O registro tem
  de ser do mesmo salão (`forbidden`), existir (`not_found`) e ainda não ter conta
  (`staff_member_already_linked`). Quando o convite vira `accepted`, o registro fica
  ligado a quem aceitou ([data-model](../data-model.md#o-que-a-spec-004-mudou)).

### `cancel_invitation(p_invitation_id uuid)`

- **Quem**: a dona. **Faz**: `pending` → `cancelled`.
- **Histórico**: `invitation.cancelled`. **Erros**: `invitation_not_pending`.

### `confirm_invitation(p_invitation_id uuid) returns uuid`

- **Quem**: a dona.
- **Faz**: `awaiting_confirmation` → `accepted` e cria o vínculo ativo de quem aceitou,
  com o papel do convite. Devolve o `id` do vínculo.
- **Histórico**: `invitation.confirmed` e `membership.created`.
- **Erros**: `invitation_not_pending`, `already_member`.

### `list_awaiting_confirmations(p_establishment_id uuid)`

- **Quem**: a dona.
- **Faz**: lista os convites por link aceitos e esperando a confirmação dela, com o nome
  e o e-mail mascarado (`a***@exemplo.com`) de quem aceitou, para que confirmar seja uma
  escolha informada (FR-016).
- **Retorno**: `invitation_id`, `role`, `accepted_at`, `acceptor_name`,
  `acceptor_email_masked`.

### `decline_invitation(p_invitation_id uuid)`

- **Quem**: a dona. **Faz**: `awaiting_confirmation` → `declined`, sem vínculo.
- **Histórico**: `invitation.declined`. **Erros**: `invitation_not_pending`.

### `change_membership_role(p_membership_id uuid, p_role membership_role)`

- **Quem**: a dona. **Faz**: troca o papel; é assim que nasce uma segunda dona.
- **Histórico**: `membership.role_changed`. **Erros**: `last_owner`.

### `deactivate_membership(p_membership_id uuid, p_reason text default null)`

- **Quem**: a dona. **Faz**: `active` → `inactive`. O acesso acaba na consulta seguinte
  (FR-018).
- **Histórico**: `membership.deactivated`.
- **Erros**: `last_owner`, `invalid_membership_state`.

### `reactivate_membership(p_membership_id uuid)`

- **Quem**: a dona. **Faz**: `inactive` → `active`, com o mesmo papel.
- **Histórico**: `membership.reactivated`. **Erros**: `invalid_membership_state`.

## Pessoa convidada e equipe

### `accept_invitation(p_invitation_id uuid) returns uuid`

- **Quem**: a pessoa logada com o e-mail do convite, com o e-mail confirmado.
- **Faz**: `pending` → `accepted` e cria o vínculo ativo, na hora. Devolve o `id` do
  vínculo.
- **Histórico**: `invitation.accepted` e `membership.created`.
- **Erros**: `invitation_email_mismatch`, `invitation_expired`, `invitation_not_pending`,
  `already_member`.

### `accept_invitation_link(p_token text) returns uuid`

- **Quem**: qualquer pessoa com conta que tenha o link.
- **Faz**: `pending` → `awaiting_confirmation`, guardando quem aceitou. O link deixa de
  valer para qualquer outra pessoa. Ainda não dá acesso. Devolve o `id` do convite.
- **Histórico**: `invitation.accepted`.
- **Erros**: `not_found` (token desconhecido), `invitation_expired`,
  `invitation_not_pending`, `already_member`.

### `leave_establishment(p_establishment_id uuid)` (Q4)

- **Quem**: qualquer pessoa com vínculo ativo naquele salão.
- **Faz**: desativa o próprio vínculo.
- **Histórico**: `membership.deactivated`, com a condição `self`.
- **Erros**: `last_owner`.

## Admin Horélia

Todas exigem o papel `admin` ativo em `platform_roles`. No histórico, a condição é
sempre `platform_admin`, mesmo que a pessoa também seja dona daquele salão.

| Função | Faz | Histórico | Erros |
|---|---|---|---|
| `approve_establishment(p_establishment_id uuid)` | `pending_review` → `approved`, conferindo de novo os dados obrigatórios (a dona pode ter editado durante a análise) | `establishment.status_changed` | `invalid_status_transition`, `establishment_incomplete` |
| `return_establishment_to_draft(p_establishment_id uuid, p_reason text)` | `pending_review` → `draft` | idem, com motivo | `reason_required`, `invalid_status_transition` |
| `suspend_establishment(p_establishment_id uuid, p_reason text)` | `approved` → `suspended` | idem, com motivo | `reason_required`, `invalid_status_transition` |
| `reactivate_establishment(p_establishment_id uuid)` | `suspended` → `approved` | idem | `invalid_status_transition` |
| `get_establishment_review(p_establishment_id uuid)` | devolve os nomes das donas e em quantos outros salões o mesmo documento aparece (aviso da análise) | nenhum | |
| `grant_platform_role(p_email text, p_role platform_role)` | dá `admin` ou `support` à única conta daquele e-mail, confirmado e sem SSO | `platform_role.granted` | `not_found`, `account_not_eligible`, `account_ambiguous`, `role_already_granted` |
| `revoke_platform_role(p_profile_id uuid, p_role platform_role)` | retira o papel | `platform_role.revoked` | `role_not_granted` |

## Admin e suporte

### `read_establishment_private(p_establishment_id uuid)` (Q1, ADR-0025)

- **Quem**: o admin, ou o suporte com acesso aberto àquele salão.
- **Faz**: devolve tipo e número do documento, e-mail e telefone de contato, e grava a
  leitura.
- **Histórico**: `establishment_private.read`, com a condição de quem leu.

## Suporte Horélia

### `open_support_access(p_establishment_id uuid, p_reason text, p_minutes int default 60) returns uuid`

- **Quem**: quem tem o papel `support` ativo.
- **Faz**: abre um acesso de leitura àquele salão, de 1 a 60 minutos (FR-021). Motivo
  de pelo menos 10 caracteres; um acesso aberto por salão; no máximo 5 abertos ao mesmo
  tempo por pessoa do suporte.
- **Histórico**: `support_access.opened`, com o motivo. A dona vê no histórico.
- **Erros**: `reason_required`, `reason_too_short`, `invalid_duration`,
  `support_access_already_open`, `too_many_support_accesses`.

### `close_support_access(p_grant_id uuid)`

- **Quem**: quem abriu o acesso, ou o admin. **Faz**: encerra antes do prazo.
- **Histórico**: `support_access.closed`.

## Fora da API

### `private.bootstrap_platform_admin(p_email text)`

- Sem `GRANT` para nenhum papel da API: só roda no SQL Editor do painel do Supabase.
- Dá o papel `admin` à única conta daquele e-mail, confirmado e sem SSO, se ainda não
  existe nenhum admin ativo (`platform_admin_exists`, `not_found`, `account_not_eligible`,
  `account_ambiguous`).
- **Histórico**: `platform_role.granted`, com a condição `system`.
- É o "primeiro admin definido pelo dono fora do app" do FR-019. Passo a passo no
  [quickstart.md](../quickstart.md).

## Leituras de apoio às telas (não entram neste plano)

Entram com as telas que as usam, cada uma na spec dela: lista da equipe com os nomes,
"convites para mim" com o nome do salão, e a prévia de um convite por link antes de
aceitar.
