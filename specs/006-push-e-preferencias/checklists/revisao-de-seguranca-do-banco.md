# Revisão de segurança do banco da spec 006 (push e preferências)

Revisão independente, feita em 01/12/2026 sobre `feat/006-db-push` em `dd5c7bf` (a `main`
com os documentos aprovados da spec 006 e os cinco commits do banco). Cobre as quatro
migrations `20261201120000` a `20261201120300`, os testes pgTAP 140 a 143, as mudanças em
000, 090, 091, 128 e 131, e os fixtures. Também li, sem mudar nada, a função
`dispatch-notifications` de `feat/006-functions-push`, para ver o que ela faz com o que o
banco entrega. Esta revisão não corrige nada: cada achado traz a correção proposta.

## Veredito

**Pode enviar.** Nenhum achado alto: nenhuma conta lê, muda ou descobre aparelho de outra,
o código do aparelho só sai do banco para a `service_role` dentro do `claim`, e nada que
os apps já chamam deixou de funcionar.

Um achado médio, que não é de segurança: o `claim` não confere o silêncio das 21h às 8h,
então um push que ficou na fila (nova tentativa, função parada) pode sair de madrugada.
Como o canal push nasce desligado (`private.notification_channels`), dá para corrigir numa
migration nova antes de ligar o push, sem segurar este envio. O resto é baixo ou nota.

> **Atualização de 01/12/2026:** os achados 1, 2, 5, 6 e 7 foram corrigidos em
> `feat/006-db-push` (`b55ebc9`) e reconferidos; o veredito continua **pode enviar**. Ver a
> seção [Reconferência de 01/12/2026](#reconferência-de-01122026) no fim.

## Achados (do mais grave ao menos grave)

| # | Severidade | O que | Bloqueia o envio? |
|---|---|---|---|
| 1 | Médio | o `claim` não confere o silêncio (FR-036): push na fila sai de madrugada | não (corrigir antes de ligar o push) |
| 2 | Baixo | o código do aparelho e a versão do app aceitam qualquer texto | não |
| 3 | Baixo | quem souber o código do aparelho de outra pessoa pode tomá-lo | não |
| 4 | Baixo | push já entregue à função ainda sai depois de "Sair da conta" ou da exclusão | não |
| 5 | Baixo | testes que faltam (lista abaixo) | não |
| 6 | Nota | `reap_stuck_deliveries` promete idempotência que o Firebase não tem | não |
| 7 | Nota | `contracts/policies.md` diz que a `service_role` lê `push_devices`; não lê | não |

### 1. Médio: o `claim` não confere o silêncio das 21h às 8h

- **Onde:** `supabase/migrations/20261201120200_add_push_deliveries.sql`, linhas 165 a 235
  (`private.delivery_skip_reason`): as conferências são canal, conta excluída,
  preferência, `stale`, `expired` e aparelho. Não há conferência de horário.
- **O que está errado:** o silêncio só é aplicado quando o aviso nasce (spec 005,
  `quiet_hours_adjust` e `schedule_reminder`). O envio de push fica na fila e pode ser
  pego bem depois: nas novas tentativas (`fcm_5xx`, `fcm_429`, `fcm_auth`, `timeout`
  esperam 1, 2, 4, 8 e 16 minutos, ou seja, até 31 minutos), quando a função de envio
  ficou parada, ou quando o `reap_stuck_deliveries` devolve à fila um envio preso há 15
  minutos. O FR-036 diz "para todos os canais", e o push vai com prioridade alta (FR-008):
  o celular toca.
- **Prova:** aviso de cancelamento entregue às 20h50 de Brasília para um horário de dias
  depois, envio de push na fila, e `private.claim_notification_deliveries_at(50,
  '2026-12-03 23:40 America/Sao_Paulo')`: devolveu **1** push (sondagem `quiet.sql`).
- **Quem é afetado:** qualquer cliente; não é exploração, é o sistema mandando fora de
  hora.
- **Correção proposta:** em `delivery_skip_reason` (ou no laço do `claim`), para o canal
  push, se a hora local do salão estiver no silêncio e o aviso não for do mesmo dia do
  horário (a mesma exceção da spec 005), não marcar `skipped`: devolver o envio à fila com
  `next_attempt_at` às 8h do salão (`private.local_bound`). O `expired` continua valendo
  depois disso. Vale o mesmo para o e-mail, se o dono quiser.
- **Teste que deveria existir:** em 142, um push na fila pego às 22h (outro dia) volta à
  fila para as 8h; um do mesmo dia sai; uma nova tentativa que cai às 21h05 espera as 8h.

### 2. Baixo: o código do aparelho e a versão do app aceitam qualquer texto

- **Onde:** `20261201120000_add_push_devices.sql`, linhas 27, 30, 67 e 71 a 73.
- **O que está errado:** só há conferência de tamanho (1 a 4096). Passam espaços nas
  pontas, quebra de linha e marcação. A versão do app é cortada em 32 caracteres, mas
  também aceita qualquer coisa.
- **Prova:** como conta logada, `register_push_device(E'line1\nline2 <script>', 'stg')` e
  `register_push_device(' padded ', 'stg')` foram aceitos, e o `claim` devolveu os dois
  como estão no campo `token` (sondagens P7 e P11).
- **Quem poderia explorar e como:** uma conta logada grava lixo nos próprios aparelhos.
  O estrago é pequeno: o limite de 10 por conta segura a tabela, o JSON da função escapa o
  texto e o Firebase responde 400 no campo `token`, que a função trata como
  `fcm_unregistered` e esquece o aparelho (`push/fcm.ts`). Mas é texto livre que vai parar
  numa resposta da `service_role` e numa chamada ao Google.
- **Correção proposta:** recusar com `invalid_push_token` o que não casar com
  `^[A-Za-z0-9_:\-]{20,4096}$` (o formato dos códigos do Firebase; se preferir folga, ao
  menos recusar espaço e caractere de controle) e guardar a versão só se casar com
  `^[0-9A-Za-z.+\-]{1,32}$`.
- **Teste que deveria existir:** em 140, código com espaço, quebra de linha e caractere de
  controle recusado; versão com caractere estranho guardada como nula ou recusada.

### 3. Baixo: quem souber o código de outra pessoa pode tomar o aparelho dela

- **Onde:** `20261201120000_add_push_devices.sql`, linhas 81 a 90 (o `on conflict (token)
  do update` move a linha para quem chamou).
- **O que acontece:** é o desenho do FR-019 (um aparelho, uma conta por vez). Uma conta B
  que conheça o código da conta A registra esse código e o aparelho passa para B, com `id`
  novo, sem aviso nenhum a A.
- **Prova:** B chamou `register_push_device('TOKEN_A1_SECRET', 'stg')`; a linha ficou com
  o `profile_id` de B e `id` diferente do de A (sondagem P12).
- **Efeito:** A para de receber push até a próxima abertura do app (que registra de novo
  e devolve o aparelho para ela). Os avisos de B passam a ir para o celular de A, que só os
  descarta se o filtro por `device_id` do app (FR-021) funcionar. B não lê nada de A.
- **Por que é baixo:** o código é segredo e longo; só sai do celular, da `service_role` e
  do Firebase. Conferi que o banco não o expõe em lugar nenhum (achados "conferido", ponto
  4).
- **Correção proposta:** nenhuma no banco agora. Garantir no app o teste do FR-021 (aviso
  com `device_id` diferente do guardado é descartado) e nunca logar o código no app.
- **Teste que deveria existir:** no app, o descarte por `device_id` (já está no contrato
  `contracts/app.md`).

### 4. Baixo: push já entregue à função ainda sai depois de sair da conta ou excluí-la

- **Onde:** `private.claim_notification_deliveries_at`, linhas 252 a 296, e o trigger
  `profiles_erase_push_devices`.
- **O que acontece:** o `claim` confere a conta e lê os aparelhos em instruções separadas,
  sem travar `profiles` nem `push_devices`. Se "Sair da conta" (`unregister_push_device`)
  ou a exclusão confirmar depois que o `claim` leu os aparelhos, o push já foi entregue à
  função com o código e sai assim mesmo. Na exclusão, o `finish` depois recebe
  `not_found` (o envio foi apagado em cascata com os avisos), e a função só registra
  `dispatch_finish_failed`.
- **Efeito:** a janela é de milissegundos e o celular descarta o aviso de quem não está
  logado (FR-021). O FR-020 já conta com isso.
- **Correção proposta:** nenhuma no banco. Na função, tratar `not_found` do `finish` como
  "nada a fazer", sem ir ao Sentry.
- **Teste que deveria existir:** na função, `finish` com `not_found` não gera erro.

### 5. Baixo: testes que faltam

Os testes 140 a 143 são bons: provam isolamento entre contas nas duas tabelas, recusas de
`anon` e `authenticated`, troca de conta, limite de 10, exclusão (tudo ou nada), cópia sem
código, as conferências do `claim` e os campos exatos do push. Faltam:

- `forget_push_device` com o `id` antigo, depois que o código passou para outra conta,
  **não** apaga a linha da conta nova (o desenho garante, mas nada prova).
- Concorrência: dois `claim` ao mesmo tempo, duas contas registrando o mesmo código ao
  mesmo tempo e o limite de 10 com registros simultâneos. Rodei os três à mão (ver
  "conferido", ponto 8) e passaram, mas não estão em `supabase/tests/concurrency/`.
- Conta excluída tentando registrar um código que hoje é de outra conta: recusada antes de
  mover (conferi à mão, P15).
- Formato do código (achado 2) e silêncio no `claim` (achado 1).
- Em 000, a guarda de permissões cobre `register`, `unregister`, `forget` e a limpeza, mas
  não `set_notification_preference` nem `get_notification_preferences` (anon e
  `service_role`). O 141 cobre o anon por comportamento; falta a guarda por permissão.

### 6. Nota: o comentário do `reap_stuck_deliveries` não vale para o push

- **Onde:** `20261126121000_add_agenda_jobs.sql`, linhas 141 a 145 (spec
  005): "a chave de idempotência do provedor é o id do envio, então um envio que saiu não
  sai duas vezes".
- **O que acontece:** o Firebase não tem chave de idempotência. Se a função morrer depois
  de mandar e antes do `finish`, o envio volta à fila em 15 minutos e o push sai de novo.
  A spec já trata isso no celular (identidade da notificação pelo id do aviso, research R7 e R18
  e `contracts/envio-push-e-sentry.md`), então não aparece em dobro na tela.
- **Correção proposta:** só atualizar o comentário numa próxima migration que recriar a
  função, ou registrar no `research.md`.

### 7. Nota: o contrato diz que a `service_role` lê `push_devices`

- **Onde:** `contracts/policies.md`, tabela "Tabelas": "`service_role` pela regra do
  Supabase".
- **O que acontece:** por causa de `20261116222628_require_explicit_grants.sql`, a
  `service_role` não tem `GRANT` na tabela: `select count(*) from public.push_devices`
  como `service_role` deu `permission denied` (P10). É melhor do que o contrato diz: o
  único caminho até o código é o `claim`.
- **Correção proposta:** corrigir o texto do contrato.

## Conferido e certo (pelos 12 pontos)

1. **Migrations aplicadas intocadas:** `git diff --name-status base/006-impl...HEAD --
   supabase/migrations` mostra só quatro arquivos `A` (adicionados); nenhum editado nem
   renomeado.
2. **Tabela nova:** `push_devices` tem RLS ligada, nenhuma política e ACL só
   `postgres=arwdDxtm`. Como `authenticated` e `anon`: `select`, `count(*)`, `insert`,
   `update` e `delete` deram `permission denied` (P2, P3, P8). As colunas novas de
   `profile_notification_preferences` seguem a política `select_own`: A não vê a linha de B
   (0 linhas) e `insert`/`update` diretos são recusados (P5).
3. **Funções:** todas as criadas ou recriadas são `security definer` com
   `search_path=""` (só `utc_text` não é `security definer`, e não precisa), nomes
   qualificados, chamador conferido (`require_signed_in`, `assert_profile_active`). ACL
   real: `register`, `unregister`, `get_`/`set_notification_preference(s)` e
   `get_account_deletion_summary` só `authenticated`; `claim`, `finish` e
   `forget_push_device` só `service_role`; as `private.*` só `postgres`. Comparei com as
   migrations de antes: `get_notification_preferences` e `get_account_deletion_summary`
   continuam com `authenticated`, `claim` e `finish` com `service_role`,
   `deliver_notification` e `export_agenda_data` sem nenhum papel da API. Nada ficou
   aberto a mais, nada que os apps chamam foi fechado. O `anon` recebe `permission denied`
   em todas (P8).
4. **Códigos de aparelho:** só saem no `claim` (`service_role`). `register` devolve só
   `device_id`; `unregister` não diz nada; o resumo devolve só a contagem da própria conta;
   a cópia dos dados não tem código nem `id` (P13); `audit_log`, `realtime.messages` e
   `notification_deliveries` não contêm código nenhum depois de registrar, pegar e excluir
   (P14); os fixtures usam códigos falsos (`falso-1`, `falso-2`); as mensagens de erro são
   só códigos (`invalid_push_token`). A função de envio só loga `deliveryId`. Ao mudar de
   conta, a linha troca de dono na mesma instrução: o próximo `claim` da conta anterior não
   vê mais o aparelho.
5. **Isolamento:** B chamando `unregister_push_device` com o `id` de A não dá erro e não
   apaga nada (P9); o resumo de B conta 0. O push só leva dados do aviso da própria
   destinatária; aviso do salão nunca nasce como push e, se existisse, sairia sem aparelho.
6. **O que vai ao Firebase** (lido em `push/message.ts` e no `claim` real, P11): `token`
   (endereço), `notification_id` (marcar lido e `collapse_key`), `kind` (texto e
   categoria), `establishment_name` e `timezone` (o texto do FR-003), `starts_at` e
   `expires_at` (a hora e o sumiço na hora, FR-004), `appointment_id` (abrir o horário e
   substituir o lembrete pelo cancelamento), `ask_attendance` ("Você vem?"), `local_date` e
   `period_label` (a vaga), `device_id` (FR-021) e `v` (versão do formato). Todos são
   usados. Não vão serviço, profissional, endereço, recado, e-mail nem nome da cliente: o
   `claim` real do lembrete com recado "RECADO_ISCA" e endereço não trouxe nenhum deles.
7. **Preferências:** uma chave por chamada; `reminder_lead`, `PUSH`, `push_enabled` e
   chave nula recusadas com `invalid_preference_key`, valor nulo com
   `invalid_preference_value` (P6); padrões todos ligados; tipo desligado não gera push nem
   e-mail e o aviso continua na lista do app (teste 142); canal desligado não é usado para
   nenhum tipo, e o e-mail ao salão não muda.
8. **Decisões no `claim` e concorrência:** a ordem segue o `data-model.md`. Com 62 envios
   na fila, 4 `claim` simultâneos devolveram 62 envios distintos, nenhum repetido. Vinte
   rodadas de duas contas registrando o mesmo código ao mesmo tempo deixaram uma linha por
   código. Trinta registros simultâneos de códigos novos da mesma conta deixaram
   exatamente 10. A trava consultiva é por conta e por transação: uma conta não segura a
   outra, e a trava some no fim de cada chamada.
9. **Exclusão da conta:** a exclusão apaga todos os aparelhos e a linha de preferências na
   mesma transação (P15, e o teste 143 prova o tudo ou nada); depois disso `register` e
   `set_notification_preference` dão `account_deleted`, inclusive com um código que é de
   outra conta (não move nada); `unregister` continua aceito, sem efeito. O resumo e a
   cópia trazem os dados novos.
10. **Abuso e limites:** máximo de 10 aparelhos por conta, código até 4096, versão até 32;
    a limpeza diária (`push-purge-devices`, `41 4 * * *`, como `postgres`) apaga só o que
    está há mais de 90 dias sem abrir e não pode ser chamada pela API. Chamar `register`
    em laço só regrava as 10 linhas da própria conta.
11. **Auditoria e registros:** o envio guarda só situação, tentativas e código curto
    (`finish` aceita só `^[a-z0-9_]{1,40}$`); nenhuma linha de auditoria nova com código ou
    texto.
12. **pgTAP:** cobre isolamento entre contas nas duas tabelas e nas funções, e não só o
    caminho feliz. As lacunas estão no achado 5.

Além disso: os 52 arquivos de pgTAP passam (140: 28, 141: 22, 142: 55, 143: 19, e todos os
antigos), `supabase db lint --schema public,private --fail-on error` não acha erro, e
`supabase/tests/concurrency/run.sh` termina com "every scenario has exactly one winner".

## O que não deu para conferir

- **A pilha completa do Supabase não subiu.** O Docker Hub respondeu 429 e o ambiente não
  alcança os registros da AWS e do GitHub, então só havia a imagem do Postgres
  (`supabase/postgres:17.12.0.000`). Rodei nela as migrations em ordem, com um esquema
  mínimo no lugar de `auth` (GoTrue), `storage` e `realtime`, que imita as colunas e as
  funções que as migrations e os testes usam. O comportamento das tabelas reais desses
  serviços pode diferir.
- **Data API por HTTP:** sem PostgREST, as sondagens foram por SQL, trocando o papel
  (`anon`, `authenticated` com `request.jwt.claims`, `service_role`). É o mesmo controle
  de permissão que a Data API usa, mas não fiz chamada HTTP.
- **`npx supabase test db`:** não rodou pelo CLI. Rodei os mesmos arquivos, na mesma
  ordem, com `psql`, conferindo `not ok`, plano e erros. O `db lint` rodou com `--db-url`
  e o teste de concorrência com um repasse de porta para `54322`.
- **A nuvem:** não toquei. Não vi as permissões padrão do projeto real; a revisão confia
  nas migrations e na guarda `require_explicit_grants`.
- **O app e a função:** li a função de envio, mas não rodei; não conferi o filtro por
  `device_id` do app (FR-021), de que dependem os achados 3 e 4.
- **Skills:** `anthropic-skills:supabase-security` precisa de token de acesso a um projeto
  na nuvem, o que esta revisão não pode usar; segui o roteiro dela à mão. Não usei
  `/security-review`.

## Reconferência de 01/12/2026

Reconferência só de `git diff dd5c7bf..origin/feat/006-db-push` (quatro commits, head
`b55ebc9`), com a mesma independência e no mesmo ambiente (imagem do Postgres com
`auth`, `storage` e `realtime` simulados). As duas migrations mudadas (`20261201120000` e
`20261201120200`) são desta spec e ainda não foram aplicadas na nuvem; nenhuma migration
já aplicada foi tocada.

**Veredito: continua "pode enviar".** Os achados 1, 2, 5, 6 e 7 estão corrigidos; o 3 e o
4 ficaram aceitos como desenho. Sobrou um ponto baixo novo (a exceção do mesmo dia no
lembrete, abaixo) e uma nota de teste, nenhum bloqueia.

Rodado: os 52 arquivos de pgTAP passam (000: 38, 140: 39, 141: 22, 142: 66, 143: 19, e os
antigos); `db lint --schema public,private --fail-on error` sem erro;
`supabase/tests/concurrency/run.sh` com os cenários novos 08, 09 e 10 termina com "every
scenario has exactly one winner".

### 1. Silêncio no `claim` (achado 1): corrigido

- `private.push_quiet_until` + o laço do `claim` (`20261201120200`, linhas 238 a 275 e 310
  a 318): o push na fila dentro do silêncio volta à fila com `next_attempt_at` às 8h do
  salão, **sem gastar tentativa** e sem mudar a situação. O e-mail não passa por aí.
- Sondagem `quiet2.sql`, salão em São Paulo, aviso para três dias depois:
  20h59 entregue; 21h00 segurado até 04/12 08:00; 7h59 segurado até 08:00; 8h00 entregue.
  Segurado às 22h, os `claim` das 3h e das 7h59 não devolvem nada, o das 8h00 devolve uma
  vez, o das 8h01 nada; `attempts` continua 0. O e-mail saiu nos quatro horários, como na
  spec 005.
- Outros fusos: Manaus 21h30 local segura (e 20h30 local, que é 21h30 em Brasília, sai,
  então vale o fuso do salão); Nova York na volta do horário de verão (31/10, 21h30) solta
  em 01/11 08:00 local; na ida (13/03/2027, 23h) solta em 14/03 08:00 local; Santiago na
  véspera da mudança (05/09, 22h) solta em 06/09 08:00 local. `local_bound` acerta a hora
  local nos três casos.
- Abuso e fila presa: ninguém da API mexe no relógio do `claim` nem em `next_attempt_at`;
  o envio segurado sai da seleção até as 8h, então não volta a ocupar vagas do `claim`
  (só ocupa uma vaga no `claim` em que foi segurado). As conferências de pular (conta
  excluída, preferência, `stale`, `expired`) rodam antes de segurar e de novo às 8h.
- **A exceção do mesmo dia está na spec** (FR-036: "com a exceção dos avisos do mesmo dia,
  como na spec 005"; spec 005, FR-044: "menos os do mesmo dia"). Mas, no `claim`, ela vale
  também para o lembrete, e o lembrete na spec 005 não tem essa exceção (research R15: no
  silêncio, vai às 8h se ainda faltam 30 minutos, senão às 20h da véspera). Sondagem: um
  push de horário às 10h00, ainda na fila (nova tentativa ou função parada) e pego às
  00h30 do mesmo dia, **sai às 00h30**. Só acontece com fila atrasada que atravessa a
  meia-noite. **Baixo, não bloqueia.** Correção sugerida: no `push_quiet_until`, não
  aplicar a exceção do mesmo dia ao `appointment_reminder` (segurar até as 8h; se às 8h já
  tiver passado o início, o `expired` pula). Teste: lembrete de horário às 10h pego às
  00h30 do mesmo dia volta à fila para as 8h.

### 2. Testes com o relógio fixo: certo

- `public.claim_notification_deliveries(p_limit)` continua sendo só
  `select private.claim_notification_deliveries_at(p_limit, now())`.
- ACL real: o público só `service_role`; `private.claim_notification_deliveries_at` e
  `private.push_quiet_until` só `postgres`. O 000 guarda as permissões do público e o 142
  prova que conta logada e visitante recebem `42501` e que a `service_role` chama o
  público.
- Nota: nenhum teste prova que `authenticated` não executa
  `private.claim_notification_deliveries_at` (a guarda geral do 000 só cobre `anon`).
  Hoje está fechado; vale uma linha a mais no 000 para não abrir sem querer.

### 3. Formato do código e da versão (achado 2): corrigido

- Função e `CHECK` da tabela usam a mesma regra: `^[A-Za-z0-9_:-]+$` com 20 a 4096
  caracteres (`push_devices_token_format`). A versão só fica se casar com
  `^[0-9A-Za-z.+-]{1,32}$`; senão é guardada como nula, e o `CHECK`
  `push_devices_app_version_format` aceita nulo.
- Sondagens: um código no formato do Firebase (`…:APA91b…`, com `:`, `_` e `-`, 136
  caracteres) entra; 20 e 4096 caracteres entram; 19, 4097, e `.`, `/`, `=`, `+`, espaço,
  quebra de linha, caractere de controle e marcação são recusados com `invalid_push_token`.
  Versão `E'1.0\n<b>'` fica nula e não volta em lugar nenhum (o `register` só devolve
  `device_id`). `insert` direto que fure o formato é barrado pelo `CHECK`.
- Os códigos legítimos do Firebase usam só letras, números, `:`, `_` e `-`, e têm bem mais
  que 20 caracteres: nada legítimo deve ser recusado.

### 4. `reap_stuck_deliveries` recriada (achado 6): certo

- Corpo idêntico ao de `20261126121000_add_agenda_jobs.sql` (`diff` sem diferença), com
  `security definer` e `search_path` vazio; ACL continua só `postgres`, como antes, e
  agora o `revoke` é explícito. A tarefa do `pg_cron` que a chama não mudou. Só o
  comentário e o `comment on function` são novos.

### 5. Nada reaberto: certo

- `push_devices` com RLS e ACL só `postgres`; ACL de todas as funções criadas ou recriadas
  igual à da primeira revisão (comparada linha a linha); cópia dos dados, resumo e
  exclusão passam nos testes 090, 091 e 143.
- O achado 7 (texto do `contracts/policies.md`) foi corrigido como sugerido. Os testes que
  faltavam (achado 5) entraram: `forget` com o `id` antigo, conta excluída com código de
  outra conta, formato do código, guarda de permissão das preferências e os cenários de
  concorrência 08 a 10.

### 6. Segunda reconferência: `b55ebc9..563a5c0`

Um commit (`563a5c0`): a exceção do mesmo dia deixa de valer para o `appointment_reminder`
em `private.push_quiet_until` (uma condição a mais na linha 269), mais testes em 142 e uma
guarda em 000. Nada mais mudou no banco.

- **Lembrete segurado e solto uma vez às 8h:** lembrete de um horário às 10h, na fila
  desde as 20h50 da véspera. O `claim` das 00h30 do mesmo dia não entrega e põe
  `next_attempt_at` às 8h00, com `attempts` em 0. O das 7h59 não entrega, o das 8h00
  entrega uma vez e o das 8h01 não entrega mais (sondagem `rem.sql`). O ponto baixo da
  reconferência anterior está resolvido.
- **Pulado se o horário já começou ou mudou:** um lembrete de horário às 8h00 segurado às
  23h é pulado com `expired` no `claim` das 8h00. Um lembrete segurado cujo horário foi
  cancelado depois é pulado com `stale` às 8h.
- **Cancelamento do mesmo dia continua saindo na hora:** cancelamento pelo salão às 00h20
  para um horário às 10h do mesmo dia é entregue no `claim` das 00h30. Cancelamento de
  outro dia pego às 23h continua segurado até as 8h.
- **Guarda nova em 000:** prova que `anon`, `authenticated` e `service_role` não executam
  `private.claim_notification_deliveries_at` e que a `service_role` executa o público. A
  nota da reconferência anterior está resolvida.
- Rodado: os 52 arquivos de pgTAP passam (000: 39, 142: 73), com as migrations aplicadas
  do zero.

**Veredito final: pode enviar.** Nada fica aberto do lado do banco. Os achados 3 e 4
dependem do filtro por `device_id` no app (FR-021), que esta revisão não cobriu.

### O que não deu para rodar desta vez

O mesmo de antes: sem a pilha completa do Supabase (Docker Hub limitado, outros registros
bloqueados), sem Data API por HTTP, pgTAP pelo `psql` e não pelo `supabase test db`, nuvem
não tocada.
