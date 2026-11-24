# Data Model: Conta e acesso de verdade

O que muda no banco por cima da spec 001 e o que o aparelho guarda. Nomes em inglês e
`snake_case`, chave `uuid`, tempo em `timestamptz`, `created_at` e `updated_at` em toda
tabela (`CLAUDE.md`, seção 7). As funções estão em [contracts/rpc.md](contracts/rpc.md).

Nenhuma tabela desta spec tem `establishment_id`: são dados da conta da pessoa ou da
plataforma, como `profiles` na spec 001. Mesmo assim, cada uma tem RLS ligada e nenhum
`GRANT` para `anon` nem `authenticated`, e o pgTAP prova que a API não as alcança.

## Visão geral

```mermaid
erDiagram
  auth_users ||--o| profiles : "cria por trigger (spec 001); apaga por trigger: anonimiza (esta spec)"
  profiles ||--o{ memberships : "vínculos (spec 001)"
  profiles ||--o| account_deletions : "registro da exclusão"
  profiles ||--o{ deleted_account_access_logs : "6 meses depois da exclusão"
  profiles ||--o{ data_copy_requests : "pedidos de cópia"
  profiles ||--o| apple_credentials : "token da Apple, cifrado (fase Apple)"
  legal_document_versions ||--o{ profiles : "versão aceita"
```

O FK de `profiles.id` para `auth.users.id` deixa de existir (research R1): o perfil
sobrevive à conta de login, sem dado pessoal.

## Mudanças em tabelas da spec 001

### `public.profiles`

| Coluna | Tipo | Regra | Novo? |
|---|---|---|---|
| `id` | `uuid` PK | igual ao `auth.users.id` enquanto a conta existe; **sem FK** depois desta spec | muda |
| `full_name` | `text` nulo | de 2 a 120 caracteres no banco (spec 001); duas palavras e caracteres de nome só no app (`PersonName`, research R25) | |
| `phone_e164` | `text` nulo | celular do Brasil em E.164 (spec 001) | |
| `terms_version` | `text` nulo | versão dos Termos aceita | sim |
| `terms_accepted_at` | `timestamptz` nulo | quando aceitou os Termos | sim |
| `privacy_version` | `text` nulo | versão da Política aceita | sim |
| `privacy_accepted_at` | `timestamptz` nulo | quando aceitou a Política | sim |
| `deleted_at` | `timestamptz` nulo | preenchido na exclusão | sim |

Regras novas:

- **Anônimo depois da exclusão**: `check` garante que, com `deleted_at` preenchido,
  `full_name`, `phone_e164`, `terms_*` e `privacy_*` são nulos.
- **Nada escreve num perfil excluído**: o trigger de validação recusa `update` com
  `account_deleted` quando `old.deleted_at` não é nulo. A única exceção é a própria
  exclusão, que roda com a marca `horelia.erasure` da transação.
- **Aceite só pela função**: as colunas `terms_*` e `privacy_*` não recebem `GRANT` de
  `update`. Continuam editáveis pela pessoa só `full_name` e `phone_e164`, como na spec
  001.
- **Perfil excluído não recebe nada** (revisão de segurança, 24/11/2026): triggers em
  `memberships`, `organizations`, `establishments` e `invitations` recusam com
  `account_deleted` vínculo criado, reativado ou promovido, organização, salão e convite
  aceito por um perfil excluído, fora da transação da própria exclusão. A recusa da dona
  única e a regra "sempre uma dona ativa" só contam donas cuja conta existe. Uma conta
  nova nunca pega o `id` de um perfil excluído (`handle_new_user` recusa).
- **Cadastro completo** = `full_name` e `phone_e164` preenchidos e `deleted_at` nulo. É o
  que o app usa para mandar ao cadastro (FR-019). Não há coluna própria.

### `public.invitations`

- O `check` `invitations_one_channel` ("exatamente um entre `email` e `token_hash`")
  passa a aceitar os dois nulos **só** quando o convite já está fechado (`accepted`,
  `declined` ou `cancelled`). É o caso do convite cujo e-mail foi apagado na exclusão
  (research R5, P2).
- O trigger `invitations_guard_open` (salão encerrado é somente leitura) deixa passar só a
  escrita feita pela exclusão (`horelia.erasure`), e só nas colunas `email` e `status`.
- Nas outras tabelas do salão, a guarda de "somente leitura" (`guard_establishment_open`)
  também deixa passar o `update` feito pela exclusão, para a spec 005 apagar o recado dos
  agendamentos dela num salão encerrado. A marca vale da recusa da dona única até o fim
  de `private.erase_account`, inclusive no passo 12 (o perfil), onde a spec 005 liga o
  trigger dela.

### Histórico (`public.audit_log`)

- A estrutura não muda.
- O trigger de histórico dos convites passa a gravar o e-mail mascarado em
  `invitation.created` (research R5).
- A exclusão grava, pelas regras que já existem:
  - `membership.deactivated` com motivo `account_deleted`, uma por vínculo;
  - `invitation.cancelled` com motivo `account_deleted` (convites pendentes para ela) ou
    `inviter_no_longer_owner` (convites que ela enviou como dona);
  - `platform_role.revoked`;
  - `support_access.closed`;
  - `establishment.status_changed` com motivo `owner_account_deleted`, quando um rascunho
    é encerrado (P1).
- `actor_capacity` é `self` quando ela exclui pelo app e `system` quando o dono exclui pelo
  painel.

## Tabelas novas (schema `private`, fora da API)

### `private.legal_document_versions`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `kind` | `text` | `terms` ou `privacy` |
| `version` | `text` | identificador curto, por exemplo `2026-11-rascunho` |
| `published_at` | `timestamptz` | a partir de quando vale |

- Único em (`kind`, `version`). Vigente = a de `published_at` mais recente que já passou.
- Linhas entram por migration. A primeira migration desta spec grava a versão de rascunho
  dos dois documentos, até o advogado aprovar (Fase 5 do `ROADMAP.md`).

### `private.data_copy_requests`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `profile_id` | `uuid` | → `profiles` |
| `status` | `text` | `pending`, `fulfilled` ou `cancelled` |
| `requested_at` | `timestamptz` | padrão agora |
| `fulfilled_at` | `timestamptz` nulo | o dono preenche quando envia |

- Único parcial em (`profile_id`) onde `status = 'pending'`: um pedido aberto por conta.
- Prazo de resposta: 15 dias a partir de `requested_at` (LGPD, art. 19).
- Na exclusão, o pendente vira `cancelled`.

### `private.account_deletions`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | é o identificador que aparece nos logs das functions |
| `profile_id` | `uuid` único | → `profiles` |
| `origin` | `text` | `app` (pela função do app) ou `admin` (painel ou API de administração) |
| `deleted_at` | `timestamptz` | |
| `analytics_status` | `text` | `pending` ou `done`; sem os segredos do PostHog fica `pending` e é tentado de novo |
| `apple_status` | `text` | `not_needed`, `pending`, `done` ou `no_token` |
| `attempts` | `int` | padrão 0 |
| `next_attempt_at` | `timestamptz` | padrão agora; espera crescente até 1 dia |
| `last_error_code` | `text` nulo | código curto da última falha, sem dado pessoal |
| `needs_attention` | `boolean` | `true` depois de 20 tentativas |
| `access_logs_moved_at` | `timestamptz` nulo | nulo até o trabalho diário mover os registros de acesso dela (passo 11) |

- É o registro "uma conta foi excluída e quando" do FR-031 e a fila dos passos externos
  (research R7). Sem prazo no beta.
- `apple_status` nasce `pending` quando a conta tinha a forma de entrar Apple, senão
  `not_needed`.

### `private.deleted_account_access_logs`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `profile_id` | `uuid` | → `profiles` (perfil anônimo) |
| `occurred_at` | `timestamptz` | data e hora do acesso |
| `ip_address` | `inet` nulo | |
| `action` | `text` | ação do Auth (`login`, `token_refreshed`, `logout`…) |
| `purge_after` | `timestamptz` | `deleted_at` + 6 meses |

- Preenchida na exclusão a partir de `auth.audit_log_entries` (research R6). Apagada pelo
  trabalho diário quando passa de `purge_after`.
- Índice em `purge_after`.

### `private.apple_credentials` (fase Apple)

| Coluna | Tipo | Regra |
|---|---|---|
| `profile_id` | `uuid` PK | → `profiles` |
| `refresh_token_ciphertext` | `text` | token de renovação da Apple, cifrado com AES-GCM (vetor junto), base64 |
| `key_version` | `smallint` | qual chave cifrou, para trocar a chave sem perder os antigos |

- Escrita e lida só pela `service_role`, por funções (research R8). Apagada depois da
  revogação.

## O que a exclusão faz com cada dado

Ordem dentro de `private.erase_account(profile_id, origin, email)`, numa transação só
(FR-029). O trigger `before delete on auth.users` chama a função; a função do app só
confere a reautenticação e apaga a linha de `auth.users` (research R1). A exclusão
"suave" da API de administração do Auth (`should_soft_delete`, que preenche
`auth.users.deleted_at` e embaralha o e-mail) chama a mesma função por um trigger
`after update of deleted_at`, com o e-mail de antes da troca.

| # | Dado | O que acontece | Fica até |
|---|---|---|---|
| 0 | perfil | trava a linha; se já está excluído, não faz nada (idempotente) | |
| 1 | salão em análise, aprovado ou suspenso em que ela é a única dona ativa | **recusa tudo** com `sole_owner` | |
| 2 | rascunho em que ela é a única dona (P1) | encerrado, com histórico | sem prazo (spec 001) |
| 3 | vínculos ativos em salões não encerrados | desativados, com histórico | sem prazo |
| 4 | vínculos em salões encerrados | ficam como estão (somente leitura) | sem prazo |
| 5 | convites que ela enviou como dona | cancelados pela regra da spec 001, com histórico | sem prazo |
| 6 | convites que ela aceitou | e-mail apagado (P2) | linha sem prazo |
| 7 | convites pendentes para o e-mail dela | cancelados e com o e-mail apagado (P2) | linha sem prazo |
| 7a | convites por link que ela aceitou e ainda esperam a dona | cancelados, para nenhum vínculo nascer para o perfil anônimo | linha sem prazo |
| 8 | acessos do suporte abertos por ela | encerrados, com histórico | sem prazo |
| 9 | papéis da plataforma ativos | retirados, com histórico | sem prazo |
| 10 | pedido de cópia pendente | cancelado | sem prazo |
| 11 | registros do Auth com o e-mail dela | marcados como pendentes; o trabalho diário copia data, hora, IP e ação e apaga os originais, em até 24 horas (research R6) | 6 meses (Q4) |
| 12 | perfil | nome, celular e aceites apagados; `deleted_at` preenchido | sem prazo, anônimo |
| 13 | registro da exclusão | criado, com os passos externos pendentes | sem prazo no beta |
| 14 | conta de login, formas de entrar, sessões, tokens, códigos pendentes | apagados pela cascata do Auth | |
| 15 | histórico (`audit_log`) | não muda; tem só o `id` dela (e o e-mail mascarado, R5) | sem prazo (spec 001) |
| 16 | organização que ela criou | fica, apontando para o perfil anônimo | sem prazo |
| depois | pessoa e eventos no PostHog | apagados pela `account-cleanup` | |
| depois | autorização do ID Apple | revogada pela `account-cleanup` (fase Apple) | |

Dados que **não são da conta** e ficam como o salão registrou, porque são do salão:
WhatsApp e e-mail de contato do salão (`establishments`, `establishments_private`), mesmo
quando eram os dela. A outra dona troca quando quiser.

Fora desta tabela (cada spec diz o seu, FR-034): agendamentos, lista de espera, favoritos,
avaliações (nota e texto ficam sem o nome; fotos apagadas, Q3a), notificações e
preferências.

## Ciclos

### Sessão no aparelho (`AuthSession`)

```mermaid
stateDiagram-v2
  [*] --> none: primeira abertura (ou depois de excluir)
  none --> guest: Continuar como convidada
  none --> needsProfile: entrou (conta nova ou sem cadastro)
  none --> signedIn: entrou (cadastro completo)
  guest --> needsProfile: entrou (conta nova ou sem cadastro)
  guest --> signedIn: entrou (cadastro completo)
  needsProfile --> signedIn: Concluir no cadastro
  needsProfile --> none: voltar do cadastro (encerra a sessão)
  signedIn --> none: Sair da conta
  signedIn --> guest: servidor encerrou a sessão (aviso uma vez)
  needsProfile --> guest: servidor encerrou a sessão (aviso uma vez)
  signedIn --> none: conta excluída neste aparelho
```

`needsProfile` é novo. Nos dados de demonstração dos salões, conta como convidada.

### Exclusão (`private.account_deletions`)

```mermaid
stateDiagram-v2
  [*] --> pending: exclusão feita (analytics pending; apple pending ou not_needed)
  pending --> pending: tentativa falhou (attempts + 1, espera crescente)
  pending --> done: todos os passos done, not_needed ou no_token
  pending --> attention: 20 tentativas (needs_attention, continua tentando)
  attention --> done: deu certo
```

## Trabalhos agendados (`pg_cron`)

| Nome | Quando | O que faz |
|---|---|---|
| `account-cleanup` | a cada 10 minutos | se há exclusão com passo pendente e `next_attempt_at` vencido, e o Vault tem o endereço e o segredo, chama a Edge Function `account-cleanup` por `pg_net`; sem pendência ou sem segredo, não faz nada |
| `purge-access-logs` | todo dia, 03:17 UTC | move os registros de acesso das exclusões pendentes (passo 11); apaga `deleted_account_access_logs` vencidos; limpa o registro `user_deleted` do Auth (fica data, hora e ação); com a P6, apaga linhas do histórico do Auth com mais de 6 meses |

## O que o aparelho guarda

A tabela de cada dado, onde fica e quando é apagado está no
[research.md](research.md#r16-o-que-o-aparelho-guarda-chk014). As chaves do
`shared_preferences` estão em [contracts/app.md](contracts/app.md#o-que-fica-no-aparelho).
Nenhum dado pessoal fica fora do armazenamento seguro. O nome da Apple antes do cadastro
fica só na memória.
