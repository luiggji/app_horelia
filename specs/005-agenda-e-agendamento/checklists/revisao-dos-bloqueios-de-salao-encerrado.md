# Revisão independente: bloqueios e folgas de salão encerrado e de cadastro desativado

- **Objeto:** commit `87cc5ff` da branch `fix/005-release-stale-blocks` (`git diff 8e09a5e..87cc5ff`):
  `supabase/migrations/20261202130000_release_blocks_of_closed_salons_and_inactive_staff.sql` e
  `supabase/tests/database/134_release_stale_blocks.test.sql`.
- **Decisão que a mudança cumpre:** dono, 02/12/2026, opção A (`docs/product/decisions.md` na `main`,
  seção 6.5, "Bloqueios e folgas de um salão encerrado ou de um cadastro desativado").
- **Data:** 02/12/2026. Revisor independente (frente F31), sem ter escrito a mudança e sem alterá-la.

## Veredito

**Pode enviar.** A migration faz o que promete, é segura e não piora nada; o achado médio
(folga ou bloqueio novo num cadastro já desativado) já existia antes, não fica pior com esta
mudança e pode ir numa migration seguinte, quando o dono decidir.

## Achados

| # | Gravidade | Achado | Evidência | Quem explora e como | Correção sugerida | Teste que deveria existir | Bloqueia? |
|---|---|---|---|---|---|---|---|
| 1 | **médio** | Dona ou gerente do salão C ainda pode lançar **folga (até 366 dias) ou bloqueio** num cadastro **desativado**, e isso volta a esconder os horários da profissional no salão B. Ela não consegue tirar (o cadastro inativo some de `my_staff_member_ids`), e a dona do salão B também não. É a mesma situação que esta mudança resolve, só que criada depois. | `create_time_off` → `private.acting_time_off_staff` (`20261124190500_add_hours_and_time_off.sql:615-644`) e `block_agenda_time` (`20261126120600_add_salon_agenda_rpcs.sql:473-510`) não conferem `staff_members.active`. **Sonda P2** (pilha local, dentro de uma transação desfeita depois): dona de A desativa Bia em A e, logo depois, `create_time_off(bia_a, 'vacation', +1 dia, +300 dias)` → `t`; `block_agenda_time(...)` → `t`; 2 blocos ativos num cadastro inativo; os horários livres de Bia no salão B no dia +10 caem de **14 para 0**. Bia chamando `cancel_time_off` → `forbidden`; dona de B → `forbidden`; só a dona de A consegue cancelar. | A dona (ou gerente) de um salão onde a profissional **trabalhava**, depois de desativá-la (numa briga, por exemplo), trava a agenda dela no outro salão por até um ano, sem que ela ou o outro salão possam desfazer. Precisa ter sido dona ou gerente de um salão onde a pessoa tem cadastro: não serve a qualquer pessoa. | A menor: em `private.agenda_blocks_prepare`, no `INSERT` de `kind in ('block','time_off')`, recusar com `staff_inactive` quando o cadastro não está ativo. Pega todos os caminhos de uma vez (`block_agenda_time`, `create_time_off` pelo espelho, importação), porque o espelho roda na mesma transação e desfaz a folga. Alternativa: conferir `active` em `acting_time_off_staff` e em `block_agenda_time`. | pgTAP: com o cadastro desativado, `create_time_off` e `block_agenda_time` recusam com `staff_inactive`, e os horários dela no outro salão continuam livres. | Não (já existia; recomendo a correção antes de abrir o beta para mais salões) |
| 2 | baixo | Folga **já começada** e ainda não terminada é **cancelada inteira** (`deleted_at`), e não só o pedaço que falta. Some da lista do salão também a parte que já passou, e numa desativação seguida de reativação (por engano, ou numa importação que esqueceu a linha) o resto das férias se perde: os horários dela naquele salão abrem para agendamento no meio das férias. O bloco já começado é liberado inteiro, o que é inofensivo (o período fica guardado na linha). | `release_future_agenda`, linhas 64-69 da migration (`t.ends_at > v_now`, sem olhar `starts_at`). **Sonda P1:** férias de -2 dias a +5 dias; dona desativa o cadastro → `started=t, deleted=t, not_ended=t`. O 134 não tem caso de folga já começada. | Ninguém tira proveito; é perda de dado por engano. | Para folga já começada, cortar no presente (`ends_at = now()`, o espelho encurta o bloco) em vez de cancelar; manter `deleted_at` só para a que ainda não começou. | pgTAP: folga começada antes da desativação fica com a parte passada e termina no presente; a futura é cancelada. | Não |
| 3 | baixo | Desativar um cadastro apaga **para sempre** as folgas e bloqueios futuros dele (decisão do dono: reativar não traz nada de volta). Um toque errado em "desativar", ou uma importação refeita sem a linha da profissional (`20261124191000_add_catalog_import.sql:436`, que desativa quem saiu da planilha), apaga férias já lançadas, sem aviso. | Leitura do código e teste 134, linhas 483-489 ("reactivated: … stay released"). | Ninguém tira proveito; é perda de dado por engano. | No app Negócios, avisar antes de desativar ("as folgas e bloqueios futuros dela aqui serão apagados"); no resumo da importação, contar o que foi liberado. Fica na mão do dono. | Teste de widget no app quando o aviso existir. | Não |
| 4 | nota | `horelia.erasure`: a marca que deixa passar a guarda de salão encerrado. **Nenhuma cliente consegue ligá-la pela API**: o PostgREST só expõe `public` e `graphql_public` (`supabase/config.toml:14`), `set_config` mora em `pg_catalog` (fora da API) e todas as chamadas a `set_config` nas migrations usam nome fixo, nunca vindo de quem chama. Mas qualquer papel com conexão SQL direta consegue ligá-la (é uma variável própria, e `authenticated` tem EXECUTE em `set_config`): a proteção depende de nenhuma cliente ter SQL direto, como já era. Também confiam nela: `guard_establishment_open`, `invitations_guard_open`, `assert_profile_active` e o guard de `profiles` (spec 003), e na branch da 007 o guard e a auditoria de `reviews`. A mudança **não amplia** isso: liga só com `is_local = true`, só dentro de `release_stale_agenda`, devolve o valor anterior no fim, e um erro desfaz a transação inteira (o valor local some junto). **Sonda P6:** depois de `release_stale_agenda()`, `current_setting('horelia.erasure')` = `''`, e um `UPDATE` no salão encerrado na mesma transação continua recusado (`establishment_closed`). | Ninguém (pela API). | Nada nesta mudança. Para o futuro, se algum dia houver SQL direto para clientes: trocar a marca por um papel próprio ou por uma checagem de `current_user`. | Já existe (134, linha 547). | Não |
| 5 | nota | A spec 005 (`spec.md` FR-058 e FR-060, `data-model.md`) não diz o que acontece com bloqueios e folgas ao encerrar ou desativar. A decisão está no `decisions.md` da `main`, mas o comportamento mudou e o protocolo (CLAUDE.md, seção 16, item 5) pede a spec atualizada. O comentário da migration cita "decisions.md, 6.5", que está certo na `main` (a decisão ficou dentro da seção 6.5). | `specs/005-agenda-e-agendamento/spec.md:906-915`. | Ninguém. | Uma frase em FR-058 e FR-060 e no `data-model.md` (`agenda_blocks`, `staff_time_off`). | Não se aplica. | Não |
| 6 | nota | Ao encerrar, a liberação roda **antes** de o status virar `closed`, e por isso `enqueue_block_opening` também põe na fila uma abertura para o próprio salão que está encerrando (ele ainda está `approved` naquele instante). É só ruído: a lista de espera dele já foi tirada por `settle_agenda_before_closing`, e a rodada só lê salões `approved` (`20261126120800_add_waitlist_offers.sql:286`). | Leitura do código; 134 e 127 passam. | Ninguém. | Nada (opcional: na liberação, pular o próprio salão quando o motivo é o encerramento). | Não se aplica. | Não |
| 7 | nota | Teste antigo que falha conforme a data: `122_availability`, teste 18, sob `Pacific/Kiritimati`. **Confirmado que já existia:** falha também na base `8e09a5e` sem esta migration, e não toca em nada dela. Causa: o dia-base sai de `current_date` da sessão (`tests.agenda_day(2)`); em Kiritimati (UTC+14) hoje já é 03/12, o dia-base vira 23/12, e o teste procura o dia +9 (01/01/2027) nas tabelas do mês de +7 e de +8 (dezembro): não acha e recebe `NULL`. Falharia também em São Paulo num dia em que +8 caísse no último dia do mês. | Rodada da suíte com o fuso do banco forçado (abaixo). | Ninguém. | Só no teste: ler o dia +9 do mês dele, por exemplo `select level from private.day_levels(…, extract(year from pg_temp.day(9))::int, extract(month from pg_temp.day(9))::int, pg_temp.now0()) where day = pg_temp.day(9)`. | É o próprio. | Não |

## O que conferi e achei correto, pelos dez pontos

1. **Arquivos e ordem.** `git diff --name-status 8e09a5e..87cc5ff` mostra só dois arquivos novos (`A`); nenhuma migration existente foi editada ou renomeada. `20261202130000` vem depois de `20261202120700`, a última da 007. A branch `origin/feat/007-db-reviews` não mexe em `agenda_blocks`, `staff_time_off`, nos gatilhos de `establishments` ou `staff_members`, em `enqueue_*` nem em `write_audit`. Ela recria funções de avisos, preferências e lista de espera (`deliver_notification`, `delivery_skip_reason`, `run_agenda_job`), nenhuma delas usada pela migration. **Montei um banco com as duas:** base `8e09a5e` (`db reset --version 20261201130000`), depois as 8 migrations da 007 e depois esta, na ordem, cada uma numa transação: tudo aplicou. A suíte inteira, com os testes da 007 por cima, passou: **64 arquivos, 2.391 testes**.
2. **Funções e gatilhos.** As quatro funções são `SECURITY DEFINER`, com `SET search_path = ''`, nomes qualificados e dono `postgres`; o ACL é só `postgres=X/postgres` (sem `anon`, `authenticated`, `service_role` nem `PUBLIC`), o que o próprio 134 confere (linhas 565-579). As duas funções de gatilho retornam `trigger` e o Postgres não deixa chamá-las direto. `release_future_agenda` e `release_stale_agenda` não podem ser chamadas pela API. Nenhuma função existente foi recriada.
3. **`horelia.erasure`.** Ver o achado 4: nenhuma cliente liga a marca pela API; a mudança só a liga dentro da própria chamada, com escopo local, e a devolve; um erro desfaz tudo. A migration não deixa a marca ligada para o resto da sessão (sonda P6: `''` depois da chamada).
4. **Correção.** Encerrar A libera só os bloqueios e folgas de A que ainda não terminaram; nada de outra profissional nem de outro salão (134, linhas 293-302; sonda P6: o bloqueio já terminado de outra profissional em A ficou como estava). Desativar libera só aquele cadastro. Os agendamentos seguem a spec: o encerramento cancela os futuros (`settle_agenda_before_closing`, inalterado), a desativação mantém os dela e os blocos deles continuam valendo (`kind in ('block','time_off')` exclui `appointment` e `buffer`). Todas as leituras que oferecem horário passam por `private.compute_slots`, que só lê blocos ativos, e a exclusão `agenda_blocks_no_overlap` só vale para blocos ativos; por isso dia, mês, horário mais próximo, "sem preferência", oferta da lista de espera, agendar e remarcar concordam logo depois (134, testes 18-35). Suspender não muda nada (134, linhas 378-380); reativar não traz nada de volta (483-489); salão encerrado continua encerrado (`establishments_guard` recusa qualquer `UPDATE` em salão encerrado, 134 linha 343 e sonda P6). Nenhum gatilho `BEFORE` de `establishments` que roda depois da liberação devolve `NULL` (`establishments_validate`, `establishments_validate_profile` e `set_updated_at` sempre devolvem `new` ou erguem erro), então não existe caminho em que a liberação aconteça e o status não mude. Ressalva: os achados 2 e 3 (o que já começou é cancelado inteiro).
5. **Lista de espera.** A abertura sai por `enqueue_block_opening`, o mesmo gatilho que já roda quando a dona libera um bloqueio ou cancela uma folga à mão; só vai para salões `approved` da mesma pessoa. A rodada só avisa entradas que **já estão esperando** e que um horário novo de fato atende, passa por `offer_waitlist_entry` (salão `approved`, `quiet_hours_adjust`) e pelas preferências da spec 006 na entrega. A dona não ganha nenhum poder novo: "desativar e reativar" só libera o que ela já podia liberar com `release_agenda_block` e `cancel_time_off`, e uma segunda desativação não acha nada para liberar. Ela não recebe nenhum retorno sobre a lista do outro salão.
6. **Caminhos que mudam as colunas.** `close_establishment` (trava o salão com `FOR UPDATE`, acerta a agenda, muda o status: o gatilho roda antes da guarda ver `closed`); a exclusão de conta fechando rascunhos (`erase_account`, sob a própria marca; 091, 093 e 131 passam); a importação (`UPDATE … SET active = false` de quem saiu da planilha: o gatilho `AFTER` libera por linha; 116 passa); `set_staff_member_active`. A RPC do admin não leva a `closed`. Não há recursão: a liberação mexe em `staff_time_off` e `agenda_blocks`, não em `establishments` nem em `staff_members`. **Disputas com duas sessões de verdade** (pilha local): (a) encerramento de A aberto e esperando 4 s; uma cliente agenda Bia em B no horário do bloqueio de A → recusa na hora com `slot_unavailable` (vale a foto que ela vê), sem espera e sem deadlock; depois do commit, o mesmo agendamento passa. (b) O mesmo com a desativação do cadastro de Bia em C: igual, e depois do commit o agendamento em B passa. `supabase/tests/concurrency/run.sh`: "every scenario has exactly one winner". Pela análise de travas: a desativação pega `FOR NO KEY UPDATE` em `staff_members`, que não conflita com o `FOR KEY SHARE` da chave estrangeira do agendamento, e a liberação não toca nos blocos ainda não confirmados de outra transação; não há ciclo de espera.
7. **Liberação única dos dados que já existem.** É idempotente (sonda P6: primeira chamada `{"blocks": 2, "time_off": 0}`, segunda `{"blocks": 0, "time_off": 0}`; 134, linha 551). É limitada: uma volta por salão encerrado e por cadastro inativo de salão não encerrado, com dois `UPDATE` filtrados por salão (e cadastro) que usam o índice `agenda_blocks_establishment_staff_starts_idx`; no tamanho do beta isso é instantâneo. Põe na fila uma abertura por dia liberado, só para salões `approved`.
8. **Auditoria.** `agenda.released` leva só contagens (`{"time_off": n, "blocks": m}`) e o motivo; `agenda_block.released` (gatilho que já existia) leva `active` e `released_at`, sem a nota do bloqueio. Nenhum nome, nota ou motivo da folga (sonda P6, linhas do `audit_log`). `released_by` grava `auth.uid()`, como `cancel_time_off` e `release_agenda_block` já fazem; é o mesmo tratamento de `audit_log.actor_id`, sem chave estrangeira.
9. **Testes.** Na base `8e09a5e` (sem a migration), o 134 falha em 23 dos 43 testes que chegam a rodar, todos os "depois" (dados, leituras de B, lista de espera, agendar e remarcar, auditoria), e para quando chama as funções que não existem. Com a mudança, passa inteiro (89). O isolamento está provado (linhas 293-302: Ana de B e o Studio D não mudam). Independe do fuso da sessão: a suíte inteira roda no fuso padrão, com `alter database postgres set timezone` em `Pacific/Kiritimati` e em `Pacific/Pago_Pago`, e o 134 passa nos três (a única falha, em Kiritimati, é o 122, ver achado 7). O dia-base fica 14 a 20 dias à frente no fuso do salão, longe da meia-noite e do horizonte.
10. **A porta apontada pelo autor.** Confirmada; é o achado 1, médio.

## Comandos que rodei

- `npx supabase db start` e `db reset` (CLI 3.2.0 do `package.json`; o Docker subiu só o Postgres, o que bastou): **54 arquivos, 1.939 testes, PASS**.
- `npx supabase db lint --schema public,private --fail-on error`: sem erros.
- Suíte com o fuso do banco em `Pacific/Kiritimati` (falha só o 122/18, que já existia) e `Pacific/Pago_Pago` (PASS).
- `db reset --version 20261201130000` + 000, 001 e 134: 23 falhas (base sem a correção).
- Banco com a 007 e esta migration, suíte com os testes da 007: **64 arquivos, 2.391 testes, PASS**.
- `supabase/tests/concurrency/run.sh`: PASS. Duas disputas próprias (encerramento × agendamento e desativação × agendamento): sem deadlock, resultado coerente.
- Sondas P1, P2 e P6 descritas acima, em transações desfeitas no fim.

## O que não consegui verificar

- **O que a liberação única faz hoje na nuvem:** não tenho acesso ao projeto, e o seed local tem 0 linhas. Antes de aplicar, o dono (ou o orquestrador) pode rodar no SQL Editor, só leitura:
  `select count(*) from public.agenda_blocks b join public.establishments e on e.id = b.establishment_id left join public.staff_members s on s.id = b.staff_member_id where b.active and b.kind in ('block','time_off') and upper(b.period) > now() and (e.status = 'closed' or not s.active);`
  e o mesmo para `staff_time_off` (`deleted_at is null and ends_at > now()`).
- **A API de verdade (PostgREST e GraphQL) tentando ligar `horelia.erasure`:** só o Postgres subiu nesta sessão. A conclusão do achado 4 vem da configuração (`schemas` expostos), dos privilégios e da leitura de todas as chamadas a `set_config`, não de uma requisição HTTP.
- **A suíte rodando em outra hora do dia:** rodei numa hora só (por volta das 18h UTC); a independência da hora vem da leitura de como o teste escolhe os dias.
- **A pilha da 007 aplicada pelo CLI:** apliquei as migrations dela com `psql`, na ordem, em cima do `db reset --version`, e não por `db reset` numa branch que tenha as duas.

## Reconferência do complemento

- **Objeto:** `87cc5ff..751c3d3` em `origin/fix/005-release-stale-blocks`: `14f09c5`
  (migration `20261202130100_refuse_blocks_on_inactive_staff.sql` e teste 135) e `751c3d3`
  (spec 005: `spec.md` FR-058 e FR-060, `data-model.md`, `contracts/rpc-salao.md`,
  `contracts/entradas-da-004.md`). Data: 02/12/2026.
- **Veredito: pode enviar.** Os achados 1, 2 e 5 estão resolvidos. Sobram dois pontos baixos
  que não bloqueiam: uma disputa de horário que ainda deixa passar um bloqueio num cadastro
  desativado (R1) e a liberação única de `20261202130000`, que roda com a versão antiga da
  função (R2).

### Achados da reconferência

| # | Gravidade | Achado | Evidência | Quem explora e como | Correção sugerida | Teste que deveria existir | Bloqueia? |
|---|---|---|---|---|---|---|---|
| R1 | baixo | **Disputa:** a nova checagem lê `staff_members.active` sem trava. Um bloqueio (ou folga) gravado **ao mesmo tempo** que a desativação passa pela checagem, porque ainda vê o cadastro ativo, e não é liberado, porque a liberação da desativação não vê a linha ainda não confirmada. Resultado: bloqueio ativo e futuro num cadastro inativo, que de novo esconde os horários dela no outro salão. | `20261202130100…sql`, checagem `not exists (select 1 from public.staff_members s where s.id = new.staff_member_id and s.active)`. **Sonda P7**, duas sessões reais: sessão 1 desativa Bia em A e espera 4 s antes do commit; sessão 2 chama `block_agenda_time` em A nesse meio-tempo → `t`. Depois dos dois commits: `staff_active = f`, bloco `block` com `active = t` e período futuro. | A dona ou gerente que manda as duas ações ao mesmo tempo (dois toques, duas abas, um script). A janela é a duração da transação de desativação (milissegundos), então por acaso é raro, mas de propósito é possível. | `... and s.active for share` na mesma subconsulta. O `FOR SHARE` conflita com o `FOR NO KEY UPDATE` da desativação. **Testei localmente** (só no banco local, sem mexer em arquivo): com a desativação esperando, o bloqueio espera e então recusa `staff_inactive`; na ordem inversa (bloqueio esperando), a desativação espera e depois libera o bloqueio. A suíte inteira com a variante: 65 arquivos, 2.423 testes, PASS. | Disputa em `supabase/tests/concurrency/` (desativação × `block_agenda_time` e × `create_time_off`): nunca fica bloco ativo e futuro em cadastro inativo. | Não |
| R2 | baixo | A liberação única dos dados que já existem (`select private.release_stale_agenda();` no fim de `20261202130000`) roda **antes** de `20261202130100` recriar `release_future_agenda`. Para salões já encerrados e cadastros já inativos, uma folga ou bloqueio **já começado** ainda é cancelado inteiro (o achado 2 continua valendo para esses dados). O `data-model.md` diz que esses dados "foram acertados uma vez pela migration", sem essa ressalva. | Ordem das migrations; `20261202130100` não chama `release_stale_agenda` de novo (e chamar de novo não adiantaria, porque o que foi cancelado não volta). | Ninguém tira proveito; é perda da parte passada nos dados antigos. | Como `20261202130000` ainda não foi aplicada na nuvem, ela pode ser corrigida: tirar o `select private.release_stale_agenda();` do fim dela e pô-lo no fim de `20261202130100`. Ou então rodar antes a consulta de contagem (seção "O que não consegui verificar") e, se der zero na nuvem, só registrar. | Já coberto pelo 134 (seção 3), se a chamada mudar de arquivo. | Não |

### O que conferi e achei correto

1. **Nenhum caminho aberto para `INSERT`.** A checagem fica em `private.agenda_blocks_prepare`, que é por onde passa todo `INSERT` em `agenda_blocks`: `block_agenda_time`; `create_time_off` e qualquer escrita em `staff_time_off`, pelo espelho (`mirror_staff_time_off`, `AFTER INSERT OR UPDATE`, na mesma transação, então a folga é desfeita). Conferi no banco: `anon`, `authenticated` e `service_role` não têm `INSERT` nem `UPDATE` em `agenda_blocks` e `staff_time_off` (só `SELECT` em `agenda_blocks`). A importação (`20261124191000`) não grava folga nem bloqueio. **`UPDATE`:** nenhuma função troca `staff_member_id` de um bloco (o espelho só faz isso quando a folga troca de cadastro, e nenhuma RPC faz essa troca), e nenhuma reativa um bloco liberado (todos os `UPDATE … agenda_blocks` só liberam ou encurtam). Uma folga editada sem bloco ativo cairia no `INSERT` do espelho e seria recusada. Blocos de `appointment` e `buffer` continuam entrando (135). Cadastro reativado volta a aceitar (135).
2. **Atributos e permissões iguais.** `agenda_blocks_prepare` e `release_future_agenda` continuam com dono `postgres`, `SECURITY DEFINER`, `search_path=""` e ACL `{postgres=X/postgres}` (consultado em `pg_proc`; o 135 confere também).
3. **Corte coerente.** Folga começada: `ends_at = now()` e `all_day = false`; respeita `staff_time_off_range` (`ends_at > starts_at`, porque `starts_at < now()`); o espelho encurta o bloco. Bloco começado: `[início, now())`, não vazio, dentro de 24 h, e encurtar nunca cria conflito com a exclusão `agenda_blocks_no_overlap`. Não conta duas vezes: o bloco da folga já cortada termina em `now()` e sai do filtro `upper > now()`. O que não começou é liberado como antes. Idempotente: numa segunda chamada nada mais cruza `now()`. O gatilho `after update of active, period` põe a vaga na fila também no corte. Auditoria: `agenda.released` continua só com as contagens; `staff_time_off` não tem gatilho de auditoria, então o corte não grava nota nem motivo da folga. **Sonda P7** (antes da disputa): férias de dia inteiro começadas ontem e desativação → `all_day = f`, `ends_at <= now()`, `deleted_at` nulo, bloco `time_off` ativo terminando no momento da desativação.
4. **Agendamento × desativação e encerramento.** `supabase/tests/concurrency/run.sh` passa ("every scenario has exactly one winner"); as disputas de agendamento da primeira rodada não dependem das funções mudadas. A única disputa nova é a R1.
5. **Pilha inteira na ordem pedida:** `db reset --version 20261201130000` (base `8e09a5e`), depois as 8 migrations de `origin/feat/007-db-reviews`, `20261202130000` e `20261202130100`, cada uma numa transação, tudo aplicado. Suíte com os testes da 007 e o 135: **65 arquivos, 2.423 testes, PASS**. `db lint --schema public,private --fail-on error`: sem erros.
6. **Hora, fuso e calendário.** A suíte inteira com o fuso do banco em `Pacific/Kiritimati` (só falha o `122`/18, que já existia, achado 7) e em `Pacific/Pago_Pago` (PASS). O 135 escolhe os dias pelo fuso do salão a partir de `now()` (14 a 20 dias à frente), compara cortes com `now()`, que é fixo dentro da transação, e usa um bloco começado há 30 s (o limite de `block_in_past` só vale no `INSERT`, e o bloco é inserido antes). Não depende da hora do dia nem da virada do mês.
7. **Documentos.** FR-058 e FR-060 da `spec.md`, o `data-model.md` e os dois contratos agora descrevem a liberação, o corte, `staff_inactive` e que reativar não traz nada de volta (o achado 5 está resolvido). Ressalva da R2 no `data-model.md`.

### O que não consegui verificar

- O 135 rodando em cima de `20261202130000` sem o complemento (para ver as falhas do "antes"): não rodei. A leitura mostra que ele testa `staff_inactive` e o corte, que não existem lá.
- O que a liberação única faz na nuvem (vale a consulta de contagem da primeira rodada, agora também para o que já começou).
- A suíte em outra hora do dia; a API de verdade (só o Postgres estava de pé).
- Por causa dos meus testes de disputa, ficaram dados gravados no banco local e duas contagens de auditoria do `060_audit_log` falharam. Refiz a pilha do zero antes das rodadas que valem (as duas com PASS acima).

## Reconferência de R1 e R2

- **Objeto:** `751c3d3..a3fd2f7` em `origin/fix/005-release-stale-blocks`: `3f696e2` (`for share`
  na checagem de `staff_inactive` + cenário `supabase/tests/concurrency/scenarios/11_deactivate_vs_block.sh`)
  e `a3fd2f7` (a chamada única de `release_stale_agenda()` passa do fim de `20261202130000` para o
  fim de `20261202130100`, mais um caso no 135 e o `data-model.md`). Data: 02/12/2026.
- **Veredito: pode enviar depois de corrigir R3.** R1 e R2 estão resolvidos como pedido. Mas o
  cenário novo de concorrência, que veio na própria branch, **falha em 2 de 6 execuções**. A causa
  é uma disputa real do mesmo tipo que a R1, agora com o **encerramento**: um bloqueio gravado
  durante o encerramento fica ativo, no futuro, num salão encerrado, onde ninguém mais consegue
  tirá-lo.

### Achado da reconferência

| # | Gravidade | Achado | Evidência | Quem explora e como | Correção sugerida | Teste que deveria existir | Bloqueia? |
|---|---|---|---|---|---|---|---|
| R3 | **médio** | O `for share` trava só o cadastro (`staff_members`), e o encerramento não mexe no cadastro: ele trava e atualiza só `establishments`. A guarda `guard_establishment_open` lê o status do salão **sem trava**. Por isso um bloqueio gravado enquanto o encerramento ainda não confirmou passa nas duas checagens (cadastro ativo, salão ainda `approved` na foto que ele vê) e não é liberado (a liberação do encerramento já rodou e não vê a linha nova). Depois dos dois commits, o salão está encerrado e tem um bloqueio ativo e futuro. Como o salão encerrado é só leitura, **ninguém pelo app consegue tirá-lo** (`release_agenda_block` → `establishment_closed`), e ele esconde para sempre os horários da mesma conta no outro salão. É o problema original de volta, por uma disputa. | **Cenário da branch:** `run.sh` rodado 6 vezes sobre base + 007 (`b286a4b`) + os cinco commits: 2 falhas em `not ok - booking, block, deactivation and closing at once: nothing ahead of B counts (got 1, want 0)`; nas outras 4, PASS. **Sonda determinística, duas sessões:** sessão 1 `close_establishment(A)` e espera 4 s antes do commit; sessão 2 `block_agenda_time(A, Bia, …)` nesse meio-tempo → `t`. Depois: `closed \| block \| active = t \| futuro`; `release_agenda_block` pela dona → `establishment_closed`; horários de Bia no salão B que cruzam o bloqueio: **0**. | A dona (ou gerente) que encerra o salão e, ao mesmo tempo, lança um bloqueio (duas abas, dois toques, um script). Por acaso é raro (a janela é a transação do encerramento), mas de propósito é possível, e o efeito não tem volta pelo app. | Na mesma checagem de `agenda_blocks_prepare`, no `INSERT` de `block`/`time_off`, travar também o salão: `if not exists (select 1 from public.establishments e where e.id = new.establishment_id and e.status <> 'closed' for share) then raise exception 'establishment_closed'; end if;`. O `FOR SHARE` conflita com o `FOR UPDATE`/`UPDATE` de `close_establishment`: o bloqueio espera e, depois do commit, vê `closed` e é recusado; na ordem inversa, o encerramento espera o bloqueio e então o libera. **Testei localmente** (só no banco local, sem mexer em arquivo): a sonda acima passou a esperar cerca de 3 s e recusar `establishment_closed`, com 0 blocos vivos no salão encerrado; `run.sh` 3 de 3 vezes PASS; pgTAP completo PASS (65 arquivos, 2.433 testes). | O cenário 11 já cobre (é ele que falha). Vale um caso determinístico nele, como o 1 e o 2: encerramento segurando o commit, depois o bloqueio → recusado. | **Sim:** o próprio teste novo da branch falha às vezes, e o efeito é permanente |

### O que conferi e achei correto

1. **R1 (cadastro).** A única mudança em `agenda_blocks_prepare` é o `for share` na subconsulta, igual ao que testei na rodada anterior; nada mais mudou na função. Dono `postgres`, `SECURITY DEFINER`, `search_path=""` e ACL `{postgres=X/postgres}` continuam iguais em `agenda_blocks_prepare`, `release_future_agenda` e `release_stale_agenda` (consultado em `pg_proc`). No cenário 11 passam os casos 1, 2 e 3: desativação segurando o commit → bloqueio e folga esperam e são recusados com `staff_inactive`; bloqueio segurando o commit → a desativação espera e o libera.
2. **R2 (liberação única).** `20261202130000` não chama mais `release_stale_agenda()`; `20261202130100` chama no fim, já com a função nova. Aplicando as duas em ordem, a saída aparece uma vez só (`{"blocks": 0, "time_off": 0}` no seed). **Sonda:** salão já encerrado (gatilho desligado só para montar o dado, numa transação desfeita depois) com férias de dia inteiro começadas ontem e uma folga daqui a 3 dias; `release_stale_agenda()` → `{"blocks": 0, "time_off": 2}`; as férias foram **cortadas** (`ends_at = now()`, `all_day = f`, sem `deleted_at`, bloco `time_off` ativo terminando agora) e a folga futura foi cancelada (bloco inativo). O `data-model.md` está coerente.
3. **Pilha inteira:** `db reset --version 20261201130000`, depois as 8 migrations de `origin/feat/007-db-reviews` em `b286a4b` (uma delas mudou desde a rodada anterior), `20261202130000` e `20261202130100` da branch, cada uma numa transação: tudo aplicado. pgTAP com os testes da 007 e o 135 novo: **65 arquivos, 2.433 testes, PASS**. `db lint`: sem erros.
4. **Deadlock:** nenhum em 9 execuções do `run.sh` (6 com a branch como está, 3 com a correção da R3), incluindo o caso 4 do cenário 11 (agendamento, bloqueio, desativação e encerramento ao mesmo tempo, duas vezes cada). Os gatilhos da 007 não tocam em `agenda_blocks`, `staff_members` nem `establishments`. Agendamento não passa pelas travas novas (só `block` e `time_off` travam).

### O que não consegui verificar

- A correção da R3 só foi testada no banco local, recriando a função à mão; não está em nenhum arquivo.
- A taxa de falha do cenário 11 (2 em 6) depende da máquina; no CI ela pode ser outra. O resultado da sonda determinística não depende disso.
- O que a liberação única faz na nuvem: continua valendo a consulta de contagem da primeira rodada.

## Reconferência de R3

- **Objeto:** `a3fd2f7..297c574` em `origin/fix/005-release-stale-blocks`: em `agenda_blocks_prepare`,
  checagem de salão não encerrado com `for share`, antes da checagem do cadastro; o cenário 11 ganha
  um salão C e os casos determinísticos (encerramento segurando o commit, depois bloqueio ou
  folga); `fixture.psql`, `cleanup.psql` e `data-model.md`. Data: 02/12/2026.
- **Veredito: pode enviar.** R3 está resolvido. Não achei nada novo que bloqueie.

### O que conferi

1. **A mudança é só a esperada.** Na migration entrou um bloco com a checagem
   `exists (select 1 from public.establishments e where e.id = new.establishment_id and e.status <> 'closed' for share)`,
   que recusa com `establishment_closed`, mais comentários; nada mais mudou na função. Dono
   `postgres`, `SECURITY DEFINER`, `search_path=""` e ACL `{postgres=X/postgres}` continuam iguais em
   `agenda_blocks_prepare`, `release_future_agenda` e `release_stale_agenda` (consultado em `pg_proc`).
2. **Ordem das travas e deadlock.** O `INSERT` de `block`/`time_off` trava primeiro o salão
   (`FOR SHARE`) e depois o cadastro (`FOR SHARE`).
   - O encerramento trava só o salão (`FOR UPDATE` em `close_establishment` e o `UPDATE`); a
     liberação mexe em `agenda_blocks` e `staff_time_off`, e nunca no cadastro.
   - A desativação trava só o cadastro (`FOR NO KEY UPDATE`) e nunca o salão.
   - Nenhum dos dois espera uma trava que o `INSERT` segura enquanto espera a outra, então não há
     ciclo.
   - A exclusão de conta fecha os rascunhos (salão) **antes** de desvincular os cadastros, a mesma
     ordem salão → cadastro.
   - O agendamento não passa pelas travas novas (só `block`/`time_off` travam); a chave estrangeira
     dele pega `KEY SHARE` no salão, que convive com `FOR SHARE`.
   - Os gatilhos da 007 não tocam em `agenda_blocks`, `staff_members` nem `establishments`.
   - Na prática, **10 de 10** execuções do `run.sh` passaram, sem nenhum deadlock, incluindo o caso
     "tudo ao mesmo tempo" (agendamento, bloqueio, desativação e encerramento, duas vezes cada).
3. **Os casos determinísticos falham sem a correção.** Recriei à mão, no banco local,
   `agenda_blocks_prepare` como estava em `a3fd2f7` (sem a trava do salão) e rodei o `run.sh` 3
   vezes; as 3 falharam do mesmo jeito: `not ok - closing then block: the block waits and is refused (got 0, want 1)`,
   `not ok - closing then time off: … (got 0, want 1)` e
   `not ok - closing then block: nothing ahead of the closed salon counts (got 2, want 0)`. Com a
   função da branch de volta, passam.
4. **Pilha inteira:** `db reset --version 20261201130000`, depois as 8 migrations de
   `origin/feat/007-db-reviews` em `b286a4b`, `20261202130000` e `20261202130100` de `297c574`, cada
   uma numa transação. pgTAP com os testes da 007: **65 arquivos, 2.433 testes, PASS**. `db lint`:
   sem erros. `run.sh`: 10 de 10.

### Pergunta do orquestrador: agendamento × encerramento só pela chave estrangeira

**Resposta: aceitável como está.** Não é um furo que peça correção separada; uma trava explícita é
um reforço opcional, não um conserto.

- **O que acontece de fato.** `book_appointment_at` confere o salão em
  `assert_bookable_establishment` sem trava. Se o encerramento já segura o salão (`FOR UPDATE`), o
  primeiro `INSERT` com chave estrangeira para o salão (`clients` ou `appointments`) **espera**.
  Depois do commit do encerramento, o comando seguinte lê o status de novo, com foto nova (READ
  COMMITTED), e a guarda `guard_establishment_open` recusa. **Sonda, duas sessões:** encerramento
  segurando o commit 4 s; duas clientes agendando no mesmo salão nesse meio-tempo, uma sem ficha no
  salão e outra com ficha (sem novo `INSERT` em `clients`). As duas esperaram e receberam
  `establishment_closed` (`guard_establishment_open`), e nenhum agendamento ficou no salão
  encerrado; só o agendamento feito antes, cancelado pelo salão. Na ordem inversa (agendamento
  segurando), o encerramento espera a `KEY SHARE` do agendamento e então o cancela em
  `settle_agenda_before_closing`. O caso 4 do cenário 11 confere que nenhum agendamento futuro do
  salão encerrado fica marcado.
- **Por que não é furo.** As duas ordens terminam certas: ou o agendamento é recusado, ou é
  cancelado pelo encerramento com aviso à cliente. Não sobra horário marcado em salão encerrado, e
  a cliente recebe um erro com nome próprio (`establishment_closed`), não um erro cru do banco.
- **Por que é frágil.** O resultado depende de dois detalhes que ninguém escreveu de propósito: a
  ordem dos `INSERT` dentro de `book_appointment_at` (sempre há um comando depois da espera que lê o
  status de novo, no mínimo os `agenda_blocks` do agendamento) e o conflito entre `KEY SHARE` e
  `FOR UPDATE`. Uma refatoração futura que mude essa ordem pode abrir a porta sem que ninguém
  perceba.
- **Reforço opcional (fica com o dono).** Em `private.assert_bookable_establishment`, ler o salão
  com `for share`. A espera e a recusa passam a acontecer no começo e de propósito, com o mesmo
  código de erro, e o caso 4 do cenário 11 já serve de teste. Se for feito, vale ir na próxima
  migration da spec 005, não nesta.

### O que não consegui verificar

- A taxa de falha no CI (aqui foram 10 de 10 com a correção e 3 de 3 falhas sem ela).
- O que a liberação única faz na nuvem (continua valendo a consulta de contagem da primeira
  rodada).
