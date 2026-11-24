# Supabase da Horélia

Banco, autenticação e funções. As regras estão no `CLAUDE.md` (seção 7), e a base e os
ambientes no ADR-0021.

## Pastas

| Pasta | Conteúdo |
|---|---|
| `migrations/` | a única forma de mudar o banco; migration aplicada não se edita |
| `tests/database/` | testes pgTAP; `000_foundation` guarda as regras de RLS, `search_path` e GRANT; `001_helpers` monta os helpers de teste |
| `functions/` | Edge Functions (Deno), a partir da primeira spec que precisar |
| `seed.sql` | dados fictícios para o banco local |

## Schemas

| Schema | O que tem | Na API |
|---|---|---|
| `public` | as tabelas e as funções que o app chama (RPC) | sim |
| `private` | helpers das políticas, funções de trigger, validadores, gravação do histórico e o comando do primeiro admin (spec 001, ADR-0005) | **não**: nunca colocar em "Exposed schemas" |
| `tests` | helpers dos testes pgTAP, criados por `001_helpers.test.sql` | só existe no banco local e no CI |

`authenticated` tem `USAGE` no `private` e `EXECUTE` só nos helpers que as políticas
chamam (`has_role`, `establishment_ids_for`, `has_support_access`, `is_platform_admin`,
`is_platform_support`, `current_user_confirmed_email`). `anon` não tem nada no `private`
nem privilégio em tabela do `public`, e `authenticated` não faz `insert`, `delete` nem
`truncate` direto em tabela nenhuma. As guardas de `000_foundation` conferem isso a cada
`supabase test db`.

## Comandos

A CLI vem do `package.json` da raiz (`npm install`). Os comandos abaixo rodam na raiz
do repositório.

Nova migration (o nome descreve a mudança, em inglês):

```bash
npx supabase migration new add_establishments
```

Banco local, testes e lint (precisam de Docker):

```bash
npx supabase db start
```

```bash
npx supabase db reset
```

```bash
npx supabase test db
```

```bash
npx supabase db lint --schema public,private --fail-on error
```

Sem Docker na máquina, os testes rodam no CI.

## Testes pgTAP

- Os arquivos rodam em ordem de nome. Cada um monta o próprio cenário entre `begin` e
  `rollback` e não depende do seed; os testes passam com e sem `seed.sql`.
- `001_helpers.test.sql` é o único que não desfaz: recria o schema `tests` a cada
  execução. Ele só roda na pilha local da CLI (e no CI, que usa a mesma pilha): fora
  dela, recusa com `tests_helpers_local_only` e não deixa nada. **Nunca rode
  `supabase test db --linked`**: os helpers são liberados para `anon` e
  `authenticated`, e um deles executa SQL qualquer. Helpers principais:
  - `tests.create_user(email, nome, id)`: conta confirmada (o perfil nasce pelo trigger);
  - `tests.act_as(id)`, `tests.act_as_anon()`, `tests.act_as_postgres()`: trocam o papel e
    as claims do token como a API faz;
  - `tests.affected(sql)`: quantas linhas uma escrita mudou (a RLS filtra sem erro);
  - `tests.error_detail(sql)`: o `DETAIL` do erro, para conferir o que falta;
  - `tests.create_establishment`, `tests.complete_establishment`,
    `tests.set_establishment_status`, `tests.add_member`, `tests.add_platform_role`,
    `tests.add_support_access`, `tests.add_invitation`: montam o cenário direto nas
    tabelas, como `postgres`.
- Toda tabela com `establishment_id` tem a sua seção em `070_isolation.test.sql`.

## Nuvem

Até o beta há um só projeto, em São Paulo, usado pelo app em `dev`. As migrations chegam
a ele **só pelo CI** (`main.yml`, job `migrations`), depois que o pgTAP passa. O seed não
vai para a nuvem. Para aplicar à mão (sem Docker), o dono faz login, liga o projeto e
envia:

```bash
npx supabase login
```

```bash
npx supabase link --project-ref <id-do-projeto>
```

```bash
npx supabase db push
```

Depois que as migrations da spec 001 chegarem à nuvem, confira no painel que
**Project Settings → Data API → Exposed schemas** não tem `private`. Depois da spec 003,
confira também que não tem `net` (do `pg_net`): o Supabase dá aos papéis da API acesso às
funções dele, e uma migration não consegue tirar (o comentário da migration 14 explica).

## Primeiro admin (uma vez, o dono roda)

O papel de admin da Horélia não é dado pelo app. Depois de criar a própria conta (pelo
app, ou em **Authentication → Users → Add user**), o dono roda uma vez no **SQL Editor**
do painel, trocando o e-mail:

```sql
select private.bootstrap_platform_admin('voce@exemplo.com');
```

A função cria a linha `admin` em `platform_roles` e o registro `platform_role.granted` no
histórico, como `system`. Ela recusa (`platform_admin_exists`) se já houver um admin
ativo e não tem `GRANT` para nenhum papel da API. Os próximos admins e o suporte são
dados por um admin, com `grant_platform_role`.

## Exclusão de conta e limpeza fora do banco (spec 003, ADR-0027)

A exclusão acontece toda no banco: `delete_my_account()` (pelo app, com o código do
e-mail de até 10 minutos) ou **Authentication → Users → Delete** no painel passam pelo
mesmo trigger em `auth.users`, que anonimiza o perfil e grava `private.account_deletions`.
Os passos fora da Horélia (PostHog e, na fase Apple, a Apple) ficam pendentes até a Edge
Function `account-cleanup` rodar.

Depois da primeira publicação da function (o `main.yml` publica), o dono cadastra, uma
vez:

1. em **Edge Functions → Secrets**: `ACCOUNT_CLEANUP_SECRET` com um valor aleatório de pelo
   menos 32 caracteres (gerado com `openssl rand -base64 32`; mais curto, a function recusa
   toda chamada com `server_misconfigured`) e, se
   o PostHog estiver ligado, `POSTHOG_PERSONAL_API_KEY`, `POSTHOG_PROJECT_ID` e
   `POSTHOG_API_HOST`;
2. no **SQL Editor**, o mesmo segredo e o endereço da function no Vault (trocando os
   valores; nada disso entra no repositório):

```sql
select vault.create_secret('<o mesmo valor do ACCOUNT_CLEANUP_SECRET>', 'account_cleanup_secret');
select vault.create_secret('https://<id-do-projeto>.supabase.co/functions/v1/account-cleanup', 'account_cleanup_url');
```

Sem os dois do Vault, o trabalho `account-cleanup` do `pg_cron` (a cada 10 minutos) não
chama nada e a exclusão continua funcionando. Exclusões com tentativas demais aparecem
com `needs_attention`:

```sql
select id, deleted_at, analytics_status, apple_status, attempts, last_error_code
from private.account_deletions
where needs_attention and (analytics_status = 'pending' or apple_status = 'pending');
```

O trabalho diário `purge-access-logs` (03:17 UTC) apaga os registros de acesso de contas
excluídas com mais de 6 meses e o histórico do Auth com mais de 6 meses.

Para rodar a function na pilha local, com um `supabase/functions/.env.local` (fora do
git) que tem só um `ACCOUNT_CLEANUP_SECRET` de teste:

```bash
npx supabase functions serve account-cleanup --env-file supabase/functions/.env.local
```

Testes da function (Deno 2, o mesmo do CI): `deno fmt --check`, `deno lint` e
`deno test --allow-env`, dentro de `supabase/functions`.

## Pedidos de cópia dos dados (spec 003, P5)

Sem aviso automático no beta. Uma consulta salva no SQL Editor mostra os pedidos abertos;
o prazo é de 15 dias a partir de `requested_at`:

```sql
select r.id, r.profile_id, r.requested_at, r.requested_at + interval '15 days' as answer_by
from private.data_copy_requests r
where r.status = 'pending'
order by r.requested_at;
```

Para montar a cópia de uma conta e mandar para o e-mail dela, e depois fechar o pedido:

```sql
select private.account_data_export('<profile_id>');
update private.data_copy_requests set status = 'fulfilled', fulfilled_at = now() where id = '<id do pedido>';
```

## Toda tabela nova

Na mesma migration: `enable row level security`, as políticas, e `grant` para cada
papel que usa a tabela (`anon`, `authenticated`, `service_role`). Sem o GRANT a tabela
não aparece na API; sem RLS ela vaza. Para cada tabela com `establishment_id`, um teste
pgTAP prova que um estabelecimento não lê nem escreve os dados de outro. Tabelas de
permissão, agendamento, pagamento e política entram no histórico com um trigger que
chama `private.write_audit` (ADR-0025).
