# Contrato: funções do banco (RPC) e gatilhos

As funções novas desta spec. Seguem as regras comuns da spec 001
(`specs/001-tenancy/contracts/rpc.md`, na branch `feat/001-tenancy`):

- `SECURITY DEFINER`, `SET search_path = ''` e nomes sempre qualificados;
- parâmetros com `p_`;
- recusa de regra com `RAISE EXCEPTION '<codigo>'` (`P0001`), falta de permissão com
  `42501` (`forbidden`) e registro inexistente com `P0002` (`not_found`);
- `GRANT EXECUTE` explícito por papel (ADR-0021).
- as quatro funções para o app devolvem um objeto JSON (`jsonb`), que o `supabase.rpc`
  entrega como `Map`.

## Para o app (`authenticated`)

### `public.accept_legal_terms()`

- **Quem**: a pessoa logada, com o perfil não excluído.
- **Faz**: grava no perfil dela a versão vigente dos Termos e da Política
  (`private.legal_document_versions`) e a hora (FR-007). Chamar de novo com as mesmas
  versões não muda nada.
- **Devolve**: `{ terms_version, privacy_version }`.
- **Quando o app chama**: logo depois de cada entrada pelo Entrar (código, Google ou
  Apple), antes de seguir para o cadastro ou o destino. Uma falha aqui não segura a
  entrada: o app tenta de novo na próxima abertura com sessão.
- **Erros**: `account_deleted`.

### `public.request_data_copy()`

- **Quem**: a pessoa logada, com o cadastro completo.
- **Faz**: cria o pedido de cópia dos dados ou devolve o que já está aberto (FR-037,
  research R21).
- **Devolve**: `{ requested_at, already_requested }`.
- **Erros**: `account_deleted`; `profile_incomplete` sem nome ou celular (o mesmo código
  da spec 005).
- **Inclui**: `private.export_agenda_data(profile_id)` entra na cópia (`agenda`), `{}`
  até a spec 005 recriar a função.

### `public.get_account_deletion_summary()`

- **Quem**: a pessoa logada.
- **Faz**: diz o que a exclusão desfaz, para a CLI-64 (FR-034).
- **Devolve**:
  - `first_name`: a primeira palavra de `full_name`;
  - `upcoming_appointments`: `private.count_upcoming_appointments(profile_id)`, que
    devolve 0 até a spec 005 recriar a função;
  - `blocking_establishments`: os nomes dos salões em análise, aprovados ou suspensos em
    que ela é a única dona ativa. Vazio quando nada impede;
  - `drafts_to_close`: os nomes dos rascunhos que serão encerrados (P1).
- **Erros**: `account_deleted`.

### `public.delete_my_account()`

- **Quem**: a pessoa logada, com um código por e-mail conferido há no máximo 10 minutos
  nesta sessão (`amr` do token com método `otp`, `magiclink` ou `email/signup`; research
  R2).
- **Faz**:
  1. sem código recente: `reauthentication_required`;
  2. marca a origem `app` na transação;
  3. apaga a linha dela em `auth.users`;
  4. o trigger faz o resto ([data-model.md](../data-model.md#o-que-a-exclusão-faz-com-cada-dado)).

  Tudo ou nada (FR-029).
- **Devolve**: `{ deleted_at }`.
- **Erros**: `reauthentication_required`, `sole_owner` (o `detail` traz os ids dos salões,
  separados por vírgula), `account_deleted`.

## Para as Edge Functions (`service_role` só)

Nenhuma destas tem `EXECUTE` para `anon` nem `authenticated`. O pgTAP prova.

### `public.claim_account_cleanups(p_limit int default 10)`

- **Faz**:
  - pega até `p_limit` exclusões com passo pendente e `next_attempt_at` vencido
    (`for update skip locked`);
  - soma uma tentativa e empurra `next_attempt_at` para a espera seguinte: 10 min, 30 min,
    2 h, 6 h, depois 24 h. Assim uma function que caia no meio não repete na hora.
- **Devolve**, por linha:
  - `deletion_id`;
  - `profile_id`: o identificador que o PostHog conhece;
  - `analytics_pending` e `apple_pending`;
  - `apple_refresh_token_ciphertext` e `apple_key_version` (fase Apple; nulos sem token).

### `public.finish_account_cleanup(p_deletion_id uuid, p_step text, p_outcome text, p_error_code text default null)`

- **Faz**: grava o resultado de um passo.
  - `p_step`: `analytics` ou `apple`.
  - `p_outcome`: `done`, `not_configured`, `no_token` ou `failed`.
  - Com `done` no passo `apple`, apaga a linha de `private.apple_credentials`.
  - Com `failed`, guarda `p_error_code` (até 64 caracteres, só `[a-z0-9_]`) e liga
    `needs_attention` a partir da 20.ª tentativa.
  - Saídas por passo: `analytics` aceita `done`, `not_configured` (fica pendente, com
    `posthog_not_configured`, e é tentado de novo) e `failed`; `apple`
    aceita `done`, `no_token` e `failed`. Fora disso, ou código fora do formato:
    `invalid_request`. Exclusão que não existe: `not_found`.
- **Idempotência**: um passo que já está `done` não volta para `failed`; repetir a mesma
  chamada não muda nada.

### `public.save_apple_credential(p_profile_id uuid, p_ciphertext text, p_key_version smallint)` (fase Apple)

- **Faz**: grava ou troca o token cifrado daquela conta (`upsert`). Recusa
  `account_deleted` para perfil excluído e `not_found` para perfil que não existe.

## Pré-requisição da API

### `public.guard_request()`

- **Ligada por**: `alter role authenticator set pgrst.db_pre_request = 'public.guard_request'`
  na mesma migration, seguido de `notify pgrst, 'reload config'` (research R9).
- **Faz**: antes de toda chamada ao PostgREST, recusa com `account_deleted` se o `auth.uid()`
  da chamada é de um perfil excluído. Sem usuário (`anon`, `service_role`), não faz nada.
- **GRANT**: `EXECUTE` para `anon`, `authenticated` e `service_role`, porque o PostgREST
  a chama com o papel da requisição. Entra na lista curta de funções que o `anon` executa,
  conferida pelo `000_foundation` (hoje só `list_public_establishments` e
  `get_public_establishment`).
- **Custo**: uma busca pela chave primária de `profiles` por chamada.

## Funções internas (sem acesso pela API)

| Função | Para quê |
|---|---|
| `private.erase_account(p_profile_id uuid, p_origin text, p_email text default null)` | a exclusão inteira, na ordem do data-model; chamada pelos triggers; `p_email` é o e-mail de antes da troca (exclusão suave do Auth); origem fora de `app` e `admin`: `invalid_origin` |
| `private.handle_soft_deleted_user()` | trigger `after update of deleted_at on auth.users` (exclusão suave da API de administração): a mesma exclusão, com a mesma recusa `sole_owner` |
| `private.assert_profile_active(p_profile_id uuid)` | recusa `account_deleted` para perfil excluído, com a linha do perfil travada em modo compartilhado; usada pelos triggers de `memberships` (`memberships_guard_deleted_profile`: só vínculo novo, reativado ou com papel trocado; desativar e outras escritas passam; dispara antes de `memberships_keep_owner`, para travar perfil e salão na mesma ordem da exclusão), `organizations`, `establishments` e `invitations` |
| `private.mask_invitation_emails_in_audit_log()` | roda uma vez na migration 12, que a apaga logo depois: mascara o e-mail dos `invitation.created` gravados antes dela pela spec 001 |
| `private.sole_owner_establishments(p_profile_id uuid)` | os salões não encerrados em que ela é a única dona ativa, com a situação; a mesma lista para o resumo e para a recusa |
| `private.has_recent_email_code()` | se o `amr` do token (uma lista) tem `otp`, `magiclink` ou `email/signup` com horário numérico de até 10 minutos, e no máximo 1 minuto no futuro; `recovery` e `email_change` não contam |
| `private.count_upcoming_appointments(p_profile_id uuid)` | **stub para a spec 005**: devolve 0; a spec 005 recria (research R20 dela) |
| `private.export_agenda_data(p_profile_id uuid)` | **stub para a spec 005**: devolve `{}`; a spec 005 recria |
| `private.invitations_guard_open()` e `private.guard_establishment_open()` | salão encerrado é somente leitura; a escrita da própria exclusão (marca `horelia.erasure`) passa: nos convites só em `email` e `status`, nas outras tabelas em `update` (a spec 005 apaga o recado dos agendamentos ali) |
| `private.cleanup_backoff(p_attempts int)` | a espera de cada tentativa: 10 min, 30 min, 2 h, 6 h, depois 24 h |
| `private.handle_deleted_user()` | trigger `before delete on auth.users`: lê a origem da transação (`app` ou, sem marca, `admin`) e chama `erase_account` |
| `private.current_legal_versions()` | as versões vigentes de cada documento |
| `private.account_data_export(p_profile_id uuid)` | JSON com o que a Horélia guarda da conta, para o dono responder ao pedido de cópia no SQL Editor (research R21). Desde a migration `20261205122720` (auditoria antes do beta) traz também `client_merge_requests`, `review_reports`, `review_photo_authorizations`, `store_review_prompt` e `onboarding_skips`, só com campos da própria pessoa e, do salão, só o nome |
| `private.kick_account_cleanup()` | o trabalho de 10 em 10 minutos: confere se há pendência e chama a function por `pg_net`, com endereço e segredo do Vault |
| `private.purge_expired_access_logs()` | o trabalho diário (data-model, "Trabalhos agendados") |

## Códigos novos (`P0001`)

| Código | Quando | O app (ADR-0019) |
|---|---|---|
| `account_deleted` | qualquer chamada de um perfil excluído (pré-requisição, trigger do perfil, funções desta spec) | `ConflictFailure(account_deleted)`: sessão terminada (contracts/app.md) |
| `reauthentication_required` | `delete_my_account` sem código recente | `ConflictFailure(reauthentication_required)`: a folha pede o código de novo |
| `sole_owner` | `delete_my_account` com salão em análise, aprovado ou suspenso em que ela é a única dona ativa | `ConflictFailure(sole_owner)`: a tela recarrega o resumo e mostra o aviso com os nomes |

Os códigos da spec 001 continuam valendo: `invalid_name` e `invalid_phone` no cadastro e em
Meus dados, e `last_owner`, que a exclusão nunca deixa acontecer porque recusa antes com
`sole_owner`.

## Testes pgTAP

| Arquivo | Prova |
|---|---|
| `000_foundation` (ampliado) | RLS também nas tabelas do `private`; `guard_request` na lista do `anon`; `claim_account_cleanups`, `finish_account_cleanup` e `save_apple_credential` só para `service_role` |
| `020_profiles` (ampliado) | colunas novas; a pessoa não edita `terms_*` nem `deleted_at` direto; perfil excluído recusa `update` com `account_deleted` |
| `060_audit_log` (ampliado) | `invitation.created` com e-mail mascarado; a exclusão gera exatamente os registros da lista do data-model, com `self` ou `system` |
| `090_legal_and_data_copy` | aceite grava a versão vigente; versão nova publicada é gravada na próxima chamada; pedido de cópia único por conta; repetir devolve o mesmo; convidada (`anon`) recusada |
| `091_account_deletion` | sem código recente (sem `amr`, `amr` de Google, `amr` de 11 minutos) é recusado e nada muda; com código: perfil anônimo, linha de `auth.users` e as de `auth.identities`, `auth.sessions`, `auth.refresh_tokens` e `auth.one_time_tokens` apagadas; vínculos desativados; papéis retirados; acessos do suporte encerrados; convites aceitos e pendentes sem e-mail; pedido de cópia cancelado; registros de acesso copiados sem e-mail; nova conta com o mesmo e-mail nasce vazia (FR-033) |
| `091_account_deletion` (dona) | única dona ativa de salão aprovado, em análise e suspenso: `sole_owner` e nada muda; com outra dona ativa: passa, e o salão continua legível pela outra dona com o histórico inteiro (SC-010); rascunho encerrado (P1); salão encerrado não impede e não muda; o resumo lista os mesmos salões que a recusa |
| `091_account_deletion` (painel) | `delete from auth.users` sem a marca do app (como o painel faz) aplica as mesmas regras com origem `admin` e `system` no histórico; idempotente se rodar duas vezes |
| `091_account_deletion` (isolamento) | excluir uma pessoa da equipe do Salão A não muda nenhuma linha do Salão B (contagem antes e depois em cada tabela da spec 001) |
| `092_request_guard` | `guard_request` recusa `account_deleted` para o perfil excluído e passa para conta ativa, `anon` e `service_role` |
| `093_account_cleanup` | `claim` pega só o que venceu, não pega a mesma linha duas vezes, empurra a espera; `finish` grava cada saída, liga `needs_attention` na 20.ª, apaga o token da Apple só com `done`; `kick` sem segredo no Vault não chama nada e, com segredo, enfileira uma chamada (`net.http_request_queue`); `purge` apaga só o vencido |
| `094_apple_credentials` (fase Apple) | só `service_role` grava; perfil excluído recusado; troca de token por `upsert` |

Os testes que agem como uma pessoa com código recente usam um helper novo em
`001_helpers` (`tests.act_as(user_id, amr)`), que põe o `amr` nas claims, como o Auth faz.
