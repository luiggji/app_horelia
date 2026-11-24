# ADR-0027: Exclusão de conta por anonimização e limpeza fora do banco

- Status: aceito
- Data: 24/11/2026
- Origem: plano da spec 003 (conta e acesso), research R1, R2, R5 a R9 e a tabela
  "Dependências novas", aprovado pelo dono em 24/11/2026; resolve o achado F10 da revisão
  de segurança da spec 001

## Contexto

- As lojas exigem excluir a conta dentro do app, e a spec 003 pede que a exclusão seja
  imediata e de uma vez só (FR-028 a FR-033).
- A spec 001 liga o perfil ao Auth com apagamento em cascata
  (`profiles.id → auth.users on delete cascade`), e as tabelas de equipe (vínculos,
  organizações, convites, papéis, histórico) barram apagar o perfil (F10).
- O PostHog e a Apple precisam ser avisados por HTTP, com chaves secretas, e o pedido
  precisa ser repetido até dar certo, sem segurar a exclusão (FR-029).

## Decisão

**No banco:**

- O FK `profiles.id → auth.users` sai e, na mesma migration, entra um trigger
  `before delete on auth.users` que chama `private.erase_account(id, origem)`. Ele recusa a
  única dona ativa de salão em análise, aprovado ou suspenso (`sole_owner`), encerra os
  rascunhos em que ela é a única dona (P1), desativa vínculos, retira papéis, encerra
  acessos do suporte, apaga o e-mail dos convites (P2), guarda os registros de acesso por 6
  meses (Q4), anonimiza o perfil e grava a exclusão em `private.account_deletions`.
- Qualquer caminho (app, painel do Supabase, API de administração) passa pelo mesmo
  trigger e pela mesma regra.
- O app chama `public.delete_my_account()`, que exige um código por e-mail conferido há no
  máximo 10 minutos (o `amr` do token) e apaga a linha de `auth.users`. Tudo na mesma
  transação: ou tudo, ou nada.

**Na API:** `public.guard_request()` como pré-requisição do PostgREST
(`pgrst.db_pre_request`) recusa toda chamada de uma conta excluída com `account_deleted`,
na janela de até 1 hora em que o token de acesso de outro aparelho ainda vale.

**Fora do banco:**

- Um trabalho do `pg_cron` a cada 10 minutos chama a Edge Function `account-cleanup` pela
  extensão `pg_net`, só quando há passo pendente, com o endereço e um segredo compartilhado
  guardados no Vault do Supabase.
- A function apaga a pessoa no PostHog e, na fase Apple, revoga o token da Apple, com
  espera crescente (10 min, 30 min, 2 h, 6 h, depois 24 h) e registro de cada tentativa;
  depois de 20 tentativas a linha fica marcada para o dono olhar.
- O token da Apple fica cifrado (AES-GCM, chave nos segredos das functions).
- Um trabalho diário apaga os registros de acesso vencidos e o histórico do Auth com mais
  de 6 meses (P6).

**Functions:**

- Deno com `npm:zod` e `jsr:@supabase/supabase-js`, versões fixadas no
  `supabase/functions/deno.json`;
- `deno fmt`, `deno lint` e `deno test` no CI quando `supabase/functions/` muda, com a ação
  do Deno fixada pelo hash (ADR-0022);
- publicadas pelo `main.yml` com as credenciais do Environment `staging`;
- nenhuma registra dado pessoal.

## Alternativas

- Exclusão "suave" do Auth pela API de administração: Edge Function com a chave secreta no
  caminho crítico, sem transação única com o resto.
- Limpar coluna por coluna de `auth.users`: tabelas internas do Auth, que mudam de versão.
- Manter o FK em cascata e apagar o perfil: a spec 001 barra, e o FR-030 pede anonimizar.
- Conferir a conta em cada função em vez da pré-requisição: cada spec nova precisa lembrar.
- Workflow agendado no GitHub para repetir: cerca de 700 minutos de CI por mês.
- Pedir a janela da Apple de novo na exclusão: só no iPhone e na hora, sem repetição.

## Consequências

- O perfil de uma conta excluída continua existindo, só com `id`, datas e `deleted_at`.
- Toda spec que cria dado ligado ao perfil diz o que a exclusão faz com ele e acrescenta
  isso a `private.erase_account`, ao resumo (`get_account_deletion_summary`) e à cópia dos
  dados (`private.account_data_export`).
- Storage e Realtime não passam pela pré-requisição: as specs que os usarem conferem lá.
- O dono cadastra dois segredos no Vault (`account_cleanup_url`, `account_cleanup_secret`)
  e os segredos das functions. Sem eles, a exclusão funciona e só os passos externos
  esperam.
- Dois pontos dependem do projeto da nuvem aceitar: o trigger em `auth.users` e o
  `alter role authenticator`. Cada um tem plano B (research R1 e R9), aplicado num commit
  novo se a migration for recusada.
- O Sentry nas Edge Functions fica para a spec de notificações (research R24); a falha de
  cada passo externo fica gravada na própria linha da exclusão.
