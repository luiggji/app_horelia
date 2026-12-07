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
    tabelas, como `postgres`;
  - do catálogo (spec 004): `tests.set_plan`, `tests.type_id`, `tests.add_service`,
    `tests.add_staff`, `tests.add_staff_service` e `tests.complete_catalog` (o mínimo de
    catálogo para o salão ser público e ir para análise: horário, um serviço feito por
    uma profissional ativa, capa e cor).
- Toda tabela com `establishment_id` tem a sua seção em `070_isolation.test.sql`.
- Faixas: `000` a `070` da spec 001, `090` a `094` da spec 003, `100` a `116` da spec 004
  (`100_taxonomy` a `117_media_reconcile`), `120` a `132` da spec 005.
- As políticas do Storage são provadas em `111_storage_policies` inserindo e apagando em
  `storage.objects` com o papel da pessoa; o apagamento liga `storage.allow_delete_query`
  na transação, a chave da proteção do Supabase contra apagar arquivo por SQL.

## Catálogo (spec 004)

- **Buckets**, criados pela migration `add_catalog_media`: `catalog-media` (público pelo
  endereço, sem listagem para o visitante, sem sobrescrever) e `catalog-held` (privado,
  só o admin), ambos com JPEG, PNG e WebP até 5 MB por arquivo, só as versões publicadas
  (ADR-0028). Cota por dona, em arquivos e bytes, somando todos os salões dela, inclusive
  os encerrados (`private.catalog_media_quota`).
- **Escrita só por funções**: nenhuma tabela do catálogo aceita `insert`, `update` ou
  `delete` direto; as regras ficam nas `private.apply_*`, chamadas pelas funções da dona e
  pela importação. Visitante e cliente leem só pelas oito leituras públicas
  (`list_public_taxonomy`, `search_public_places`, `suggest_public_search`,
  `get_public_place`, `list_public_services`, `get_public_service`, `list_public_team`,
  `get_public_staff_member`).
- **Importação**: `admin_import_catalog` grava o documento da planilha tudo ou nada e
  devolve todos os erros com aba e linha (`import_invalid`, com a lista no `detail`); desde
  a spec 009 ela só é chamada por `admin_import_salon_catalog`, com a trava descrita em
  [Negócios: catálogo e equipe pelo salão](#negócios-catálogo-e-equipe-pelo-salão-spec-009);
  `admin_get_import_state` dá os ids e os SHA-256 do que já foi importado;
  `admin_set_listed` liga "aparecer na busca" depois que a dona confirma. A ferramenta que
  chama essas funções fica em `tools/catalog_import` (contracts/import.md da spec 004).
- **Conferência** (`reconcile`, da ferramenta): o banco não move nem apaga arquivo do
  Storage. Ao apagar, tirar do ar ou substituir uma foto, a função devolve os caminhos, e
  a ferramenta apaga ou move os arquivos (cópia e apagamento: sem política de `update`, o
  `move` do Storage não passa); `list_replaced_media` lista o que sobrou para limpar.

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

## Agenda e agendamento (spec 005)

Treze migrations (`20261126120000` a `20261126121200`), na ordem do plano (M1 a M13), e os
testes `120` a `132`. Regras em `specs/005-agenda-e-agendamento/` (contratos em `contracts/`).

- **Sem horário em dobro por construção:** `agenda_blocks` tem `exclude using gist` por dono
  da agenda (a conta da profissional, ou o registro dela sem login) e período (ADR-0006).
  Folgas da mesma pessoa em dois salões podem se cruzar (cada folga tem a sua "faixa").
- **Tudo por função:** nenhuma tabela da agenda tem `insert`, `update` ou `delete` para a API.
  O cálculo fica em `private.*` com `p_now`; as funções públicas passam `now()`.
- **Avisos:** nascem de triggers, entram na lista do app quando vencem (tarefa do minuto) e,
  com o canal ligado, viram envios que a Edge Function `dispatch-notifications` manda.

### Tarefas agendadas

Criadas pela migration `add_agenda_jobs`. Cada uma passa por `private.run_agenda_job`, que
pega um `pg_try_advisory_xact_lock` próprio e sai se outra execução ainda está rodando.

| Nome | Quando (UTC) | O que faz |
|---|---|---|
| `agenda-deliver-notifications` | todo minuto | devolve à fila envios presos em `sending` há 15 min, entrega os avisos vencidos na lista do app e, se há envio pendente, acorda a function |
| `agenda-waitlist-openings` | todo minuto | lê a fila `pgmq` `agenda_openings`, avisa a lista de espera e apaga as mensagens lidas (sem arquivo) |
| `agenda-auto-close` | minuto 7 de cada hora | conclui sozinho o que ficou aberto (Q4) e, nos salões em que são 21h, manda o resumo do que ficou sem fechar |
| `agenda-purge-deliveries` | 04:23 | apaga envios com mais de 90 dias, avisos lidos, cancelados ou do salão há mais de 90 dias e entradas da lista de espera 90 dias depois do dia delas |

Para conferir no SQL Editor que elas existem e estão rodando:

```sql
select jobname, schedule, active from cron.job where jobname like 'agenda-%' order by jobname;
```

```sql
select j.jobname, d.status, d.start_time, d.return_message
from cron.job_run_details d join cron.job j on j.jobid = d.jobid
where j.jobname like 'agenda-%'
order by d.start_time desc
limit 20;
```

O esperado é `succeeded`. Uma execução que encontra a anterior ainda rodando sai sem fazer
nada e também aparece como `succeeded`; `failed` traz o erro em `return_message`.

### Ligar o e-mail dos avisos

Sem nada disso, os avisos chegam só na lista do app, e nada falha. Depois que o `main.yml`
publicar a function e o domínio estiver confirmado no Resend, o dono faz, uma vez:

A ordem importa pouco: se o canal for ligado antes das chaves do Resend, a function
responde 503 `email_not_configured` sem pegar nenhum envio, e os avisos esperam na fila
até as chaves entrarem (o log de cada minuto mostra `dispatch_email_not_configured`).

1. em **Edge Functions → Secrets**: `RESEND_API_KEY`, `NOTIFICATIONS_FROM` e
   `NOTIFICATIONS_DISPATCH_SECRET` (valor aleatório de pelo menos 32 caracteres, gerado com
   `openssl rand -base64 32`) e, quando a web do Negócios existir, `NEGOCIOS_WEB_URL`. O que
   é cada um: `docs/engineering/chaves-e-segredos.md`, "Spec 005";
2. no **SQL Editor**, o mesmo segredo e o endereço da function no Vault (trocando os
   valores; nada disso entra no repositório):

```sql
select vault.create_secret('<o mesmo valor do NOTIFICATIONS_DISPATCH_SECRET>', 'notifications_dispatch_secret');
select vault.create_secret('https://<id-do-projeto>.supabase.co/functions/v1/dispatch-notifications', 'notifications_dispatch_url');
```

3. ainda no SQL Editor, ligar o canal:

```sql
select private.set_notification_channel('email', true, 80);   -- teto de 80 e-mails por dia
select private.set_notification_channel('email', false);      -- desligar
select channel, enabled, daily_cap, enabled_at from private.notification_channels;   -- conferir
```

Trocar o segredo depois: mudar nos dois lugares, nos Secrets e no Vault; enquanto estiverem
diferentes, a function responde 401 e os envios esperam na fila.

```sql
select vault.update_secret(
  (select id from vault.secrets where name = 'notifications_dispatch_secret'),
  '<o novo valor>'
);
```

A lista do app (`in_app`) não desliga (`channel_always_on`). O WhatsApp só liga com a spec
dele: até lá, ligar esse canal só gera envios `skipped`. O push no Android entra com a spec
006 (seção "Push no Android", abaixo).

Para acompanhar os envios dos últimos 7 dias (só códigos, nenhum dado pessoal); o Resend
mostra o volume do dia, e o plano sobe perto de 25 agendamentos por dia:

```sql
select channel, status, last_error_code, count(*)
from public.notification_deliveries
where created_at > now() - interval '7 days'
group by 1, 2, 3
order by 1, 2, 3;
```

`daily_cap` é o teto do dia; `no_address`, conta sem e-mail confirmado ou salão sem e-mail
de contato; `resend_4xx`, endereço ou pedido recusado (final); `resend_auth` (chave
errada, revogada ou trocada, ou domínio não confirmado), `resend_conflict`, `resend_429`,
`resend_5xx` e `resend_network` tentam de novo depois de 1, 2, 4, 8 e 16 minutos e viram
`failed` na sexta vez. Num erro do provedor inteiro (`resend_auth`, `resend_429`,
`resend_5xx`, `resend_network`) a execução para no primeiro envio, e os outros esperam o
minuto seguinte sem gastar tentativa. Trocar a chave do Resend: pôr a nova nos Secrets
antes de revogar a antiga. Fora de ordem, cada minuto sem chave válida gasta uma
tentativa de um envio só, e um envio que falhar seis vezes vira `failed`.

### Push no Android (spec 006, ADR-0033)

A partir da spec 006 (migrations e testes `140` a `143` da frente do banco). Regras em
`specs/006-push-e-preferencias/` (contratos em `contracts/`); o passo a passo completo do
dono está no `quickstart.md`, seção 7.

- **Aparelhos em `public.push_devices`:** uma linha por instalação com conta logada e
  notificações permitidas. Sem `establishment_id` (o aparelho é da conta, não do salão), com
  RLS ligada e **sem política nem GRANT**: o app só registra e desregistra por função
  (`register_push_device`, `unregister_push_device`), e a function esquece o código que o
  Firebase diz não existir (`forget_push_device`, só `service_role`).
- **O `token` é segredo:** é o código que o Firebase dá ao aparelho. Nunca selecione a coluna
  no SQL Editor, nem para conferir, e nunca copie para log, chat ou planilha.
- **Envios:** um envio de push por aviso, para todos os aparelhos da conta. Sem aparelho, o
  envio já nasce `skipped` com `no_device`. O push não tem teto diário (o de 80 é só do
  e-mail).
- **Tarefa `push-purge-devices`** (`41 4 * * *`, UTC): apaga aparelhos que não abrem o app há
  mais de 90 dias. Confira com a consulta das tarefas agendadas, trocando o filtro por
  `jobname like 'push-%'`.

**Ligar e desligar o canal.** O canal `push` nasce desligado. Antes de ligar, o dono põe a
chave de envio (`FCM_SERVICE_ACCOUNT`) e, se quiser, o Sentry das functions (`SENTRY_DSN` e
`SENTRY_ENVIRONMENT`) em **Edge Functions → Secrets** (`docs/engineering/chaves-e-segredos.md`,
"Spec 006"), e confere num celular que o aparelho entrou. Sem a chave, cada envio termina
`skipped` com `not_configured`, e nada falha.

```sql
select private.set_notification_channel('push', true);    -- ligar
select private.set_notification_channel('push', false);   -- desligar na hora: nenhum envio novo nasce e a function recusa o que está na fila
select channel, enabled, enabled_at from private.notification_channels where channel = 'push';   -- conferir
```

**Conferir pelo SQL Editor, sem ler o `token`.** Só as colunas abaixo; nenhuma delas é dado
pessoal.

```sql
-- os aparelhos que entraram por último
select platform, app_flavor, last_seen_at from public.push_devices order by created_at desc limit 5;

-- quantos aparelhos há por app
select app_flavor, count(*) from public.push_devices group by 1 order by 1;

-- os últimos envios de push
select status, last_error_code, attempts from public.notification_deliveries
where channel = 'push' order by created_at desc limit 5;
```

Os códigos do push: `no_device` (a conta não tem aparelho); `not_configured` (canal ou chave
faltando); `fcm_unregistered` (o código não existe mais: a function já esqueceu o aparelho, e
o envio conta como `sent` se outro aparelho recebeu) e `fcm_invalid` são finais;
`fcm_auth` (chave errada ou vencida, vai ao Sentry), `fcm_429`, `fcm_5xx` e `timeout`
tentam de novo com a espera crescente.

**Rodar a `dispatch-notifications` na máquina** (pilha local e um celular de verdade):

```bash
npx supabase functions serve dispatch-notifications --env-file supabase/functions/.env.local
```

O `supabase/functions/.env.local` fica **fora do git** e leva `NOTIFICATIONS_DISPATCH_SECRET`,
`FCM_SERVICE_ACCOUNT` e, se quiser, `SENTRY_DSN` e `SENTRY_ENVIRONMENT`. Use uma conta de
serviço do projeto do Firebase de teste, nunca a de produção.

### Realtime

Depois das migrations da spec 005 na nuvem, o dono desliga **Realtime → Settings → Allow
public access**. Os sinais da agenda já vão só em canais privados, que passam pela política
de `realtime.messages` (`private.can_listen_topic`); desligado, os canais públicos, que não
passam por política nenhuma, deixam de existir para quem tem a chave publicável.

### Roteiros de disputa e de desempenho

Os dois só rodam na pilha local (recusam outro host) e precisam do banco com as migrations
(`npx supabase db reset`). Na máquina sem Docker, a disputa roda no CI (job Supabase do
`checks.yml`, depois do pgTAP) e o desempenho fica para uma sessão com Docker.

```bash
supabase/tests/concurrency/run.sh   # disputa: 10 sessões ao mesmo tempo, exatamente um vencedor (SC-001)
supabase/tests/bench/run.sh         # desempenho no volume da meta x10 (SC-003, SC-004)
supabase/tests/bench/run.sh availability   # só horários livres, mês e próximo horário
supabase/tests/bench/run.sh booking        # só marcar, remarcar e cancelar
supabase/tests/bench/run.sh clients        # só fichas e marcar pelo salão (spec 008)
```

- **Disputa** (`concurrency/`): cria salões e pessoas com ids novos, abre 10 sessões `psql`
  com o papel e as claims de cada pessoa, solta todas ao mesmo tempo e confere o
  resultado de cada cenário (`scenarios/`): 10 clientes no mesmo horário, cliente contra
  bloqueio do salão, a mesma profissional em dois salões, remarcar contra marcar, aviso da
  lista de espera contra cliente comum, a mesma cliente em dois aparelhos e o mesmo pedido
  10 vezes. No fim apaga tudo o que criou, mesmo se um cenário falhar
  (`concurrency/cleanup.psql`), então pode rodar antes ou depois do pgTAP.
- **Desempenho** (`bench/`): gera 25 salões com 10 profissionais, jornadas das 9h às 19h
  com almoço e 60 dias com cerca de 60% da agenda ocupada, mede cada função 100 vezes e
  compara o p95 com as metas (horários de um dia < 1 s, mês e próximo horário de 20
  cartões < 1,5 s, marcar, remarcar e cancelar < 2 s). Roda tudo numa transação desfeita
  no fim: não deixa nada no banco. Também recusa um banco sem o segredo JWT de
  desenvolvimento. Fora da meta: plano B do research da spec 005 (R4 e R19) e nova medição.

### Fixtures do contrato

A resposta JSON real de cada função que os apps chamam, em
`supabase/tests/fixtures/rpc/<função>.json` (recusas em `<função>.refusal.<código>.json`, com
`code`, `message` e `detail`). O Horélia Negócios lê as do salão com os mappers de verdade
(`apps/negocios/test/contract/`); o app da cliente lê as dele. Mudou a forma de uma resposta:
gere de novo, rode os testes dos dois apps e faça o commit das fixtures junto com a migration.

```bash
npx supabase db reset && supabase/tests/fixtures/generate.sh   # uma transação desfeita; só na pilha local
```

Os valores mudam com o dia do reset; as chaves, não.

Para `suggest_public_search.json` sair com a lista "Com horário hoje por aqui" preenchida a
qualquer hora, o gerador abre, num `savepoint` desfeito logo depois dessa chamada, o dia
inteiro de hoje para uma profissional do Studio Bela Flor (só nos últimos 5 minutos antes
da meia-noite do salão a lista ainda sai vazia).

### Relatórios semanais do beta

Toda semana, no SQL Editor (cada um devolve um JSON numa linha só):

```sql
select private.agenda_consistency_report('2026-12-07');   -- SC-012: a segunda-feira da semana
select private.attendance_metrics_all(2026, 12);           -- SC-011: presença por salão no mês
```

- `agenda_consistency_report` lista o que a agenda e os agendamentos discordam na semana
  (só ids e o tipo do problema). O esperado é `"issues": []`. Os tipos: `missing_block`
  (serviço aberto sem bloco), `stale_block` (bloco ativo de horário cancelado ou falta),
  `block_mismatch` e `item_mismatch` (horários que não batem) e `time_off_unmirrored`
  (ausência da 004 sem o bloco). Qualquer um é um bug: abrir uma tarefa.
- `attendance_metrics_all` dá, por salão (aprovado, suspenso ou encerrado), os números de
  presença do mês no fuso de cada salão; a dona vê os do salão dela por
  `get_attendance_metrics`.
- Junto, a consulta dos envios acima (falhas do e-mail; sem Sentry nas functions, P11) e
  um salão conferido na tela do Negócios.

## Favoritos e avaliações (spec 007)

A partir da spec 007 (migrations e testes `150` a `159` da frente do banco). Regras em
`specs/007-favoritos-e-avaliacoes/` (modelo em `data-model.md`, acesso em
`contracts/policies.md`); o passo a passo do dono está no `quickstart.md`, seção 7.

- **Nenhuma tabela nova tem GRANT** para `anon` ou `authenticated`: favoritos, avaliações,
  fotos, nota, respostas e pedidos de análise só passam por funções. A leitura pública nunca
  traz o id da conta da autora.
- **Texto de avaliação é da cliente.** No SQL Editor, não selecione `body`, `author_name` nem
  `author_profile_id` de `public.reviews`, nem `note` de `public.review_reports`, nem para
  conferir; e nunca copie para log, chat ou planilha. As consultas abaixo leem só situação,
  contagens, motivos e datas.
- **Fotos:** bucket público `review-media` (nome sorteado, sem conta nem salão no caminho) e
  bucket privado `review-held` (as tiradas do ar). O Storage não se apaga pelo SQL: o banco
  põe os caminhos na fila `private.review_media_purges`, e a Edge Function `account-cleanup`
  apaga a cada 10 minutos, com nova tentativa e espera crescente. Nenhum segredo novo: ela
  usa os da spec 003.
- **Tarefa `reviews-purge-media`** (`41 4 * * *`, UTC): põe na fila os arquivos sem avaliação
  há mais de 24 horas e as fotos de avaliações canceladas pela falta depois dos 7 dias de
  correção, e limpa a fila feita há mais de 30 dias. Confira com a consulta das tarefas
  agendadas, trocando o filtro por `jobname like 'reviews-%'`.

**Depois do deploy** (o `main.yml` aplica as migrations; o Claude nunca aplica na nuvem):

```sql
select count(*) from public.reviews;                                 -- 0 nos salões reais
select * from private.notification_channels;                         -- canais como estavam
select id, public from storage.buckets where id like 'review-%';     -- review-media (true), review-held (false)
```

**A fila de fotos.** O esperado é nada parado: tudo com `done_at` ou com poucas tentativas.

```sql
-- pendentes por motivo e por balde
select bucket, reason, count(*), max(attempts) as max_attempts, min(next_attempt_at) as next_try
from private.review_media_purges
where done_at is null
group by 1, 2 order by 1, 2;

-- as que já tentaram demais (o nome do arquivo não leva conta nem salão)
select id, bucket, reason, attempts, next_attempt_at, created_at
from private.review_media_purges
where done_at is null and attempts >= 5
order by created_at limit 20;
```

Uma exclusão de conta com foto precisa ver os arquivos dela (`account_deleted`) com `done_at`
em até 24 horas (SC-008). Linha presa com muitas tentativas: confira os segredos da
`account-cleanup` e os logs dela (só códigos e ids).

**Os pedidos de análise abertos.** Quem decide é o admin, pela ferramenta de catálogo
(`tools/catalog_import/README.md`: `reviews`, `takedown`, `restore` e `dismiss`), que mostra a
avaliação. No SQL Editor, só a fila:

```sql
-- quantos pedidos abertos e desde quando, por motivo
select reason, count(*), min(created_at) as oldest
from public.review_reports
where status = 'open'
group by 1 order by 3;

-- os abertos, sem texto: o salão, a avaliação e a data
select r.id as report_id, r.establishment_id, r.review_id, r.reason, r.created_at
from public.review_reports r
where r.status = 'open'
order by r.created_at;
```

**A nota de um salão**, para conferir o que a cliente vê (a média só aparece com 3 ou mais
avaliações no ar):

```sql
select establishment_id, live_count, average, star_counts
from public.establishment_ratings
where establishment_id = '<id do salão>';
```

Nenhuma chave nova é necessária. O quadro da loja só aparece com o app no teste interno do
Google Play (`STORE_REVIEW_ENABLED`, `docs/engineering/chaves-e-segredos.md`).

## Negócios: catálogo e equipe pelo salão (spec 009)

- **Leituras por tela**: `get_salon_services`, `get_salon_team`, `get_salon_schedule`,
  `get_salon_identity`, `get_booking_rules` e `suggest_accent_color`, só para quem está
  logada. Cada uma confere o vínculo antes de ler (sem vínculo, salão inexistente ou de outro:
  `not_found`) e devolve `can_edit` e `can_manage_time_off` calculados pelo banco; suporte com
  acesso aberto e admin leem com `can_edit = false`; salão encerrado é lido e nunca gravado.
- **Prévia**: `preview_salon_change` calcula, sem guardar, o que uma mudança atinge (dez
  `kind`), com as mesmas peças internas da gravação; a gravação continua sendo a função de
  sempre, que confere tudo de novo. Nunca lista horário de outro salão.
- **Ações novas**: `set_service_staff`, `reorder_staff_members`, `add_me_as_staff_member`,
  `erase_staff_member_data` (apaga especialidades, apresentação, foto e portfólio de um
  cadastro desativado; o histórico guarda só o id), `update_business_hours` (com
  `p_trim_schedules`, corta as jornadas no mesmo passo, com `work_schedule.trimmed` no
  histórico) e a lista "Para decidir" (`list_flagged_appointments`,
  `keep_flagged_appointment`). A agenda ganha a marca `staff_service_removed`.
- **Marca de edição do salão**: `private.salon_catalog_edits` guarda, por salão, quando e quem
  do salão (dona, gerência ou profissional com vínculo ativo) mudou por último algo que a
  importação também grava (perfil e identidade, categorias, serviços, opções, adicionais,
  equipe, quem faz o quê, horários, jornadas, fechamentos, feriados e fotos). Não guarda o
  que mudou. Admin, suporte, tarefas e a própria importação não marcam; folgas e regras de
  agendamento também não. Sem política e sem GRANT: só funções leem.
- **Trava da importação**: um gatilho na linha de `catalog_imports` (a última que a importação
  grava) recusa `salon_edited_since_import`, com `{"salon_edited_at": ...}` no `detail`,
  quando o salão foi editado depois da importação anterior, e a transação volta inteira. Para
  substituir mesmo assim, a ferramenta chama `admin_import_salon_catalog(..., p_replace_salon_edits
  => true)` (`--replace-salon-edits`). O resumo ganha `time_off_released`,
  `blocks_released` e, quando substituiu, `replaced_salon_edits` e `salon_edited_at`, que vão
  também para o histórico `catalog_import.applied`. `admin_get_import_state` devolve
  `salon_edited_at` (ou `null`) para o `check` avisar antes de subir fotos.
- **Seed**: os salões fictícios da spec 009 ficam fora da busca (`listed = false`): Studio
  Lírio (A) e Espaço Hortênsia (B), com a Paula nos dois, um suspenso, um encerrado e um em
  Manaus. Os papéis de admin e suporte não vêm no seed (ver o bloco da spec 009 em
  `seed.sql`).

Depois do deploy, o dono confere no SQL Editor (nenhuma consulta lê nome, texto ou dado de
cliente):

```sql
select count(*) from private.salon_catalog_edits;                       -- 0 antes de qualquer salão editar
select proname from pg_proc where proname in
  ('get_salon_services', 'preview_salon_change', 'update_business_hours', 'erase_staff_member_data');  -- 4 linhas
select pg_get_function_arguments('public.admin_import_salon_catalog'::regproc);  -- com p_replace_salon_edits
```

Nenhuma chave nova é necessária.

## Negócios: marcar para a cliente e ficha da cliente (spec 008)

- **Ficha sem conta**: `clients.profile_id` aceita nulo. A ficha sem conta guarda o próprio
  `full_name` e `phone_e164` (brasileiro ou de outro país em E.164,
  `private.is_valid_client_phone`), único por salão entre as fichas sem conta; a ficha com
  conta continua sem nome e celular (vêm da conta). `appointments.client_profile_id` é sempre
  a conta da ficha (gatilho `appointments_match_client`), e nulo sem conta. Toda leitura do
  salão pega nome, WhatsApp e `has_app` por `private.client_contact`. Sem conta: nenhum aviso,
  lembrete nem sinal da cliente; só o sinal da agenda.
- **Agendamento pelo salão**: origem `establishment`, `booked_by` (quem marcou; vai a nulo
  com a exclusão daquela conta), `fit_in` (encaixe) e `staff_note` (recado interno, até 300).
  `staff_note`, `booked_by` e `fit_in` ficam **fora do `select` da Data API** (GRANT por
  colunas em `appointments`): coluna nova em `appointments` só aparece para a API se uma
  migration der o GRANT dela.
- **Contextos de transação** (valores locais, ligados e desligados só pelas funções da
  spec): `horelia.salon_action = 'reschedule'` (a remarcação pelo salão troca a profissional
  dos serviços, `cancel_notice_hours` e `fit_in`, e cala o histórico e o aviso ao salão do
  gatilho da 005) e `horelia.client_merge = 'on'` (o aceite da junção muda `client_id` e
  `client_profile_id`). Fora deles o gatilho de congelamento recusa com `frozen_column`.
- **Travas**: marcar, encaixar, remarcar, juntar e apagar pegam a trava da cliente
  (advisory: a da conta da 005 ou uma por ficha sem conta), depois o salão `FOR SHARE`,
  depois as linhas. Duas gravações simultâneas do mesmo instante podem dar `deadlock` na
  exclusão de `agenda_blocks`; as funções do salão cedem e tentam de novo (até cinco vezes).
- **Tabelas novas** `client_notes` (observação, até 500 na edição) e `client_merge_requests`
  (pedido de junção, 7 dias, "vencido" calculado): RLS ligada, sem política e sem GRANT.
- **Exclusão da conta**: o gatilho `profiles_erase_client_records` apaga as observações das
  fichas da conta, o recado interno dos agendamentos dela e os pedidos de junção, e zera os
  ponteiros da spec para aquela pessoa (`created_by`, `erased_by`, `booked_by`, `updated_by`,
  `requested_by`). A cópia dos dados ganha `salon_records` e a origem de cada agendamento.
- **Avisos na lista da cliente**: `list_my_notifications` devolve `payload.merge_request_id`
  no aviso `client_merge_request` (T123, migration `20261205120900`, numerada depois da 010
  porque vai para a `main` junto com ela); os outros tipos seguem sem `payload`.
- **Seed**: no Studio Bela Flor, a Dona Cida sem conta (seis visitas, um horário marcado pelo
  salão, um encaixe depois da jornada, uma observação), a Lívia com conta
  (`livia.local@horelia.test`) e a ficha "de caderno" com o mesmo celular (o par da junção).
- **Disputa**: cenários 22 a 31 (salão contra app no mesmo horário, duas recepções, encaixe
  contra bloqueio, remarcar pelo salão contra o app, encaixe contra encerramento e contra
  desativação, o mesmo pedido 10 vezes, dois salões e a mesma profissional, junção contra
  marcação, 10 fichas com o mesmo celular). **Medição**: `bench/measure_clients.psql`
  (5.000 fichas, uma com 200 agendamentos; lista e busca < 1 s, ficha < 1,5 s, marcar,
  encaixar e remarcar < 2 s).

Depois do deploy, o dono confere no SQL Editor (nenhuma consulta lê nome, texto ou dado de
cliente):

```sql
select count(*) from public.client_notes;                     -- 0 antes de qualquer salão anotar
select has_column_privilege('authenticated', 'public.appointments', 'staff_note', 'select');  -- false
select proname from pg_proc where proname in
  ('book_appointment_by_establishment', 'fit_in_appointment', 'list_salon_clients', 'answer_merge_request');  -- 4 linhas
```

Nenhuma chave nova é necessária.

## Acesso e publicação do Negócios (spec 010)

Regras em `specs/010-negocios-acesso-e-publicacao/` (contratos em `contracts/`, o passo a
passo do dono no `quickstart.md` e a tabela "Cada peça nasce desligada" no `plan.md`). As
migrations M1 a M9 (`20261205120000` a `20261205120800`, pgTAP `181` a `190`) e a function
`second-step` entram com as frentes do banco e das functions da spec 010; esta seção diz como
ligar cada peça depois que elas estiverem na nuvem. Cada peça nasce desligada, e ligar não
muda código.

- **Pilha local:** o seed traz o rascunho "Studio Primavera" sem dona, com o convite de dona
  para `dona.nova@horelia.test` (entra pelo código no Mailpit e aceita); no Salão Jasmim, a
  Júlia na gerência (`julia.acesso@horelia.test`) e a Carla ligada ao cadastro da Pri
  (`carla.acesso@horelia.test`), e um convite vencido; e uma versão de teste dos termos do
  estabelecimento, só local (na nuvem, sem versão publicada nada é pedido).
- **Tarefas agendadas novas:** `invitations-erase-emails` (05:17 UTC; apaga o e-mail de
  convite vencido, cancelado ou recusado há 30 dias, fica o mascarado) e
  `subscriptions-trial-notices` (11:37 UTC; `trial_ending` 7 dias antes do fim do teste e
  `trial_ended` no dia seguinte, uma vez cada, para `HORELIA_OPS_EMAIL`) e
  `second-step-sessions-purge` (05:41 UTC; apaga a marca do segundo passo de sessão que o Auth
  já não tem).
- **Versão mínima do painel:** `private.app_compatibility` (`negocios`, nasce `0`). Só uma
  migration a sobe, quando o servidor muda de um jeito que o painel antigo quebra; o painel
  manda o próprio número em `x-horelia-build`.
- **Limite de profissionais:** só vale com o plano ativado pela Horélia
  (`subscriptions.activated_at`; dono, 07/12/2026). Rascunho, teste grátis e teste acabado
  sem plano ativado não têm limite, e o resumo só diz `over_limit` com o plano ativado
  (migration `20261205121000`). A importação segue a mesma regra, porque o limite é o gatilho
  `enforce_staff_limit`.
- **Dona que exclui a conta, com outra dona ativa:** os convites que ela fez continuam valendo
  em nome do salão (`invited_by` vai a nulo e o e-mail do convite, na fila e na lista, perde o
  nome dela); o resumo da exclusão ganha `kept_invitations`. Quem perde o vínculo sem excluir a
  conta continua com os convites cancelados, como na spec 001 (migration `20261205121100`).
- **Revisão de segurança (F94), correções do banco** (migrations `20261205121200` a
  `20261205121800`, pgTAP `191`):
  - o segundo passo de uma sessão é a marca que a function `second-step` grava com
    `record_second_step_session` (só `service_role`) depois de cada código certo; um `aal2`
    tirado direto do Auth não abre o salão. A marca sai com "sair de todos os lugares", com o
    reset do fator e com a conta;
  - "sair de todos os lugares" vale na consulta seguinte também no admin, nos códigos de
    recuperação (que pedem o segundo passo da sessão), no computador do salão, no aceite de
    convite e no registro de navegador, e apaga as inscrições de aviso. O app da cliente segue
    com até 1 hora (dono, 07/12/2026);
  - o registro de navegador só aceita os serviços de push conhecidos (`invalid_push_endpoint`),
    até 10 por pessoa, e um endereço de outra pessoa só troca de dona com as mesmas chaves
    (`push_subscription_taken`);
  - o histórico dos dados privados do salão guarda o e-mail mascarado e o celular com os dois
    últimos dígitos (as linhas antigas foram mascaradas uma vez);
  - `latitude`, `longitude` e `listed` não se editam mais direto pela Data API;
  - as fotos de avaliação retiradas só abrem para a equipe pela porta do salão.
- **Ponto no mapa (escolha P1-A):** não trava mais o envio para a análise; a Horélia põe o ponto
  na análise (`admin_set_establishment_location` ou `salon set-location`) e a aprovação recusa
  salão sem ponto com `location_required`. O `get_onboarding_state` tem 10 itens e
  `has_location` como informação.
- **Disputa:** o cenário 33 de `supabase/tests/concurrency/run.sh` aceita o mesmo convite
  em dez sessões (por e-mail e por link) e confirma o link dez vezes: um vínculo só.

### Segundo fator (ADR-0038)

- **TOTP do Auth:** `[auth.mfa.totp] enroll_enabled = true` e `verify_enabled = true` no
  `config.toml` (pilha local); na nuvem, Authentication → Multi-Factor → TOTP ligado. A prova
  curta (T006) confirmou na pilha local: depois do `verify`, o token traz `aal2` e uma entrada
  `totp` no `amr`, e um novo `verify` na mesma sessão renova o horário dessa entrada (o
  `refresh` não). O banco procura a entrada pelo `method`, nunca pela posição.
- **Function `second-step`** (`verify_jwt = true`, chamada pela pessoa com o próprio token):
  `POST /verify` (trava de 5 erros por 15 minutos e o `verify` do Auth), `POST /recover`
  (código de recuperação: apaga os fatores pelo Auth admin) e `POST /admin-reset` (o pedido de
  `admin_reset_second_factor`). Nenhum segredo novo: usa o `SUPABASE_SERVICE_ROLE_KEY` que o
  Supabase entrega a toda function. Não registra código, e-mail nem id de pessoa em log ou no
  Sentry (ADR-0034). Sem ela publicada, o Negócios mostra "Segundo passo indisponível", e a
  chave `salon_second_step` não deve ser ligada.
- **Chaves de segurança** (`private.security_switches`), ligadas no SQL Editor, nesta ordem:
  1. `admin_second_step`: depois de o dono criar o próprio fator pela ferramenta
     (`catalog.dart mfa enroll`) e antes do primeiro convite de dona na nuvem;
  2. `salon_second_step`: depois do Negócios novo publicado e da `second-step` no ar; as donas
     e a gerência criam o fator no próximo acesso.

  ```sql
  update private.security_switches set enabled = true where key = 'admin_second_step';   -- 1
  update private.security_switches set enabled = true where key = 'salon_second_step';   -- 2
  select key, enabled, updated_at from private.security_switches;                       -- conferir
  ```

  Desligar é o mesmo `update` com `false`, e vale na consulta seguinte.

### Verificação de entrada (CAPTCHA, ADR-0039)

- O CAPTCHA é do Auth e vale para o projeto inteiro. Pela prova curta (T006, pilha local com a
  chave de teste e um `siteverify` simulado), ligado ele recusa sem token (`400
  captcha_failed`) o pedido do código (`/otp`) e também `/signup`, `/magiclink`, `/recover`,
  `/resend` e a entrada por senha; **não** pede token para conferir o código (`/verify`),
  renovar a sessão (`refresh_token`) nem para o TOTP (`/factors/…`). O login pelo Google
  (`id_token`) não foi provado.
- **Na pilha local**, o bloco `[auth.captcha]` entra com a chave secreta de teste e
  `enabled = false` (T112 liga, depois de os três clientes mandarem o token). Nunca ponha uma
  chave de verdade no `config.toml`.
- **Na nuvem, ligar é o último passo:** Authentication → Attack Protection → CAPTCHA, provedor
  Turnstile, com a chave secreta; só depois de o Negócios publicado, o app da cliente com o
  widget com quem testa e a ferramenta do admin atualizada
  (`docs/engineering/chaves-e-segredos.md`, "Spec 010"). Desligar ali volta tudo ao que era.

### Avisos no navegador (canal `web_push`, ADR-0040)

O canal nasce desligado. Antes de ligar, o dono põe `WEB_PUSH_VAPID_PRIVATE_KEY` e
`WEB_PUSH_SUBJECT` em **Edge Functions → Secrets**, a parte pública no Environment `staging`
(o próximo build do Negócios mostra "Ligar avisos") e confere num celular que o aviso chega.
Sem a chave privada, cada envio termina `skipped` com `not_configured`, e nada falha.

```sql
select private.set_notification_channel('web_push', true);    -- ligar
select private.set_notification_channel('web_push', false);   -- desligar na hora
select channel, enabled, enabled_at from private.notification_channels where channel = 'web_push';   -- conferir
```

- O `endpoint`, o `p256dh` e o `auth` de cada inscrição são segredo como o `token` do push no
  Android: nunca selecione essas colunas no SQL Editor, nem para conferir.
- Respostas do serviço de push: `201` enviado; `404` e `410` apagam a inscrição; `429` e `5xx`
  tentam de novo; o resto termina `failed`.

### Publicação do Negócios

O job `negocios-web` do `main.yml` publica o painel no Cloudflare Pages
(`docs/engineering/chaves-e-segredos.md`, "Horélia Negócios na web"). Ele não mexe no banco
nem nas functions; o endereço publicado vai em `NEGOCIOS_WEB_URL` (segredo das functions), que
os e-mails ao salão usam.
