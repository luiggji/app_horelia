# Revisão de segurança: lote de ajustes do banco (spec 007 e trava do salão)

- **O que foi revisado:** a branch `fix/007-db-follow-ups` (head `43526d3`) contra a `main`:
  migrations `20261202140000_review_follow_ups.sql` e `20261202140100_lock_salon_when_booking.sql`,
  pgTAP 160 e 136, cenário de concorrência 16, respostas de exemplo e documentos das specs 005 e 007.
- **Data:** 02/12/2026. Revisão independente, sem ler os outros relatórios de `checklists/`.

## Veredito

**Pode enviar.**

Nenhum achado bloqueia. As cinco promessas do lote se confirmam no banco local. Os três achados
abaixo (1 a 3) já existiam antes do lote ou são limites do desenho novo. Ficam para o próximo lote,
com a correção mínima de cada um.

## O que o lote promete, conferido

| # | Promessa | Resultado |
|---|---|---|
| 1 | `report.created_at` em `list_salon_reviews`; a entrada do sistema continua invisível ao salão | **Confere.** `review_report_json` só lê pedidos com `requested_by is not null`. A data é a do pedido do próprio salão. A entrada do sistema não aparece para dona, gerência nem profissional, e outra dona recebe `forbidden`. A função mudou só em um campo (comparei o corpo com a versão anterior). |
| 2 | `reason_too_long` acima de 300, conferido logo depois de `reason_too_short` | **Confere.** As três funções do admin trocam só a linha do motivo. A ordem é: admin (`forbidden`), depois motivo, depois id. Quem não é admin recebe `forbidden` antes de qualquer conferência do motivo, então a recusa não revela nada. `char_length` conta como o `CHECK` conta (o emoji entra no teste). O catálogo da 004 continua sem teto. |
| 3 | Fila de fotos com fim (`failed_at`) | **Confere.** A linha não trava no meio do caminho: toda linha termina em feita ou desistida. Linha desistida não é entregue de novo, não acorda a função e não sai na limpeza de 30 dias. Um "apagou" que chega depois ainda a marca como feita. O `check (done_at is null or failed_at is null)` vale também no reenfileiramento (`on conflict` só mexe em `done_at`). A tabela continua sem `GRANT` para os papéis da API, sem política e com RLS. Ver o achado 3. |
| 4 | `author_account_deleted` antes da primeira resposta; `save_review_reply` sem mudança | **Confere.** O campo é `author_profile_id is null`, só nos formatos `salon` e `professional`. Não aparece na leitura pública nem na da autora (teste 160). A resposta é salva como não pública e sem aviso. |
| 5 | Trava `FOR SHARE` do salão só em `book_appointment_at` | **Confere.** Mudou uma linha (comparei o corpo com a versão anterior). É a primeira trava de linha do agendamento, logo depois da trava da conta. Não houve deadlock entre agendamento, bloqueio e encerramento (cenário 16, 5 de 5). Ver os achados 1 e 2 sobre o que ficou de fora. |

Catálogo (banco montado da `main` contra o da branch): dono, `SECURITY DEFINER`, `search_path`
vazio e ACL **idênticos** em todas as funções recriadas. Só aparecem três funções novas, todas só
com `EXECUTE` para `postgres`, e a coluna `failed_at` (nula, sem default). A ACL da tabela e as
políticas não mudaram.

## Achados

### 1. BAIXO (não bloqueia; já existia): remarcar ou cancelar enquanto o salão é encerrado dá deadlock

- **Evidência:** reproduzi com duas sessões reais no banco local. A sessão da cliente trava o
  agendamento e chama `reschedule_appointment` (depois `cancel_appointment`), enquanto a dona chama
  `close_establishment`. Nos dois casos deu `40P01 deadlock detected`. O Postgres derrubou a cliente
  e o encerramento passou, cancelando o agendamento.
- **Causa:** a cliente trava o agendamento e só depois grava em `audit_log` e `agenda_blocks`. A FK
  dessas tabelas pede `KEY SHARE` na linha do salão, que conflita com o `FOR UPDATE` do
  encerramento. O encerramento faz o inverso: trava o salão e depois os agendamentos. Isso já
  acontecia antes deste lote, por causa da FK do `audit_log`.
- **Efeito:** nenhum dado errado e nenhum agendamento vivo em salão fechado. A cliente recebe um
  erro cru (falha genérica no app) em vez de `invalid_appointment_status`. É raro: o salão é
  encerrado uma vez na vida.
- **O texto do lote está errado neste ponto:** o cabeçalho da migration `140100` e o
  `data-model.md` da 005 dizem que remarcar não trava o salão e que, por isso, não há ciclo. Na
  prática, remarcar já trava o salão (pela FK), só que depois do agendamento.
- **Correção mínima (próximo lote):**
  - Em `reschedule_appointment_at`, ler o `establishment_id` do agendamento sem trava e chamar
    `private.lock_bookable_establishment` antes de `my_appointment(..., true)`. Fica a mesma ordem
    do encerramento (salão, depois agendamento).
  - Em `cancel_appointment_at`, fazer o mesmo com um `FOR SHARE` sem conferir a situação, porque
    cancelar precisa funcionar em salão suspenso.
  - Corrigir o texto da migration seguinte e do `data-model.md`.

### 2. BAIXO (não bloqueia; já existia): entrar na lista de espera enquanto o salão é encerrado deixa entrada ativa num salão fechado

- **Evidência:** reproduzi no banco local. O encerramento fica aberto por 2 s e, nesse meio tempo,
  a cliente chama `join_waitlist`. Ela espera, passa, e no fim o salão está `closed` com a entrada
  `active`.
- **Causa:** `join_waitlist_at` confere o salão com `assert_bookable_establishment` (sem trava). O
  `insert` só espera a FK e depois passa, porque `waitlist_entries` não tem a guarda de salão
  fechado. O encerramento já tinha removido as entradas ativas antes disso.
- **Efeito:** a cliente vê "na lista de espera" de um salão fechado. Não sai aviso (não há vaga) e
  qualquer agendamento a partir dela é recusado. Não é vazamento.
- **Correção mínima:** chamar `private.lock_bookable_establishment` em `join_waitlist_at` logo
  depois de `private.lock_client`, como no agendamento. Não cria ciclo: a função não trava nenhuma
  linha antes disso.

### 3. BAIXO (não bloqueia; limite do desenho novo): a fila desiste também quando a falha é geral e passageira

- **Evidência (leitura):** toda falha conta para o limite de 20 tentativas, inclusive
  `storage_auth`, `storage_429`, `storage_5xx` e o `finish` que não chegou. Isso dá cerca de 16
  dias. Uma chave errada do Storage ou a função quebrada por mais tempo que isso marca **todos** os
  arquivos vencidos como desistidos. Depois disso, não há caminho de volta além de SQL numa
  migration nova.
- **Efeito:** a foto de uma conta excluída fica no Storage para sempre (ADR-0027, regra 12 da
  seção 7). O texto diz "fica para o admin olhar", mas não existe função nem tela do admin que leia
  essas linhas. Hoje o que avisa é o Sentry, a cada falha.
- **Correção mínima:** não contar para o limite os códigos de falha geral do Storage (os mesmos de
  `STORAGE_WIDE_CODES` da função) e desistir só com `invalid_item` ou com uma falha do próprio
  arquivo. Outra saída: uma função do admin que devolva as linhas desistidas à fila, junto com um
  alerta quando surgir a primeira linha desistida.

### 4. NOTA: `author_account_deleted` e `created_at` não expõem nada novo

Na minha opinião, `author_account_deleted` antes da primeira resposta é **só um ajuste de
coerência** e não precisa de nova decisão do dono:

- A equipe já sabe disso desde a exclusão, porque o nome da autora vira "Cliente da Horélia".
  Depois da primeira resposta, sabe também por `reply.not_public_reason`.
- O campo sai do mesmo `author_profile_id is null`. Não diz quem é a autora, não traz id, e-mail
  nem celular, e não conta nada sobre outro salão.
- O profissional já via `reply` no mesmo formato.
- Não aparece na leitura pública nem na da autora.

`report.created_at` é a data do pedido do próprio salão. A entrada do sistema não aparece em nenhum
retorno do salão.

### 5. NOTA: o agendamento agora espera qualquer `UPDATE` da linha do salão

O `FOR SHARE` conflita com o `FOR NO KEY UPDATE`. Uma edição do salão (situação, `listed`, dados do
perfil) faz o agendamento esperar alguns milissegundos. Não achei caminho que trave outra linha
antes de atualizar o salão, então não há ciclo. A `service_role` pode marcar `failed_at` com
`invalid_item` em qualquer linha, mas é papel de confiança, e um "apagou" depois desfaz a marca.

## O que verifiquei

- Pilha local de pé: Docker, com as imagens pelo espelho `mirror.gcr.io` porque o Docker Hub
  respondeu 429.
- `db reset` da `main` e da branch, e comparação do catálogo (funções, donos, `SECURITY DEFINER`,
  `search_path`, ACL, ACL e colunas de `private.review_media_purges`, políticas).
- `npx supabase test db`: **67 arquivos, 2491 testes, PASS**.
- `db lint --schema public,private --fail-on error`: sem erros.
- `supabase/tests/concurrency/run.sh` cinco vezes: **5 de 5 verdes**, cenário 16 incluído.
- **Os testes novos falham sem as migrations:** rodei o 136 e o 160 sobre o banco da `main`, e os
  dois falharam nos pontos do lote. O cenário 16 espera `establishment_unavailable`, que a `main`
  não devolve (lá a recusa era `establishment_closed`).
- O 136, o 160, o 157 e o 159 passam com a sessão em `UTC`, `Pacific/Kiritimati` e
  `Pacific/Pago_Pago`.
- Comparei o corpo de cada função recriada com a versão anterior. A mudança é só a anunciada em
  cada uma.
- Provas com papéis reais:
  - `anon` e cliente recebem `permission denied` em `claim`, `finish`, na tabela da fila e nas
    funções auxiliares novas.
  - Quem não é admin recebe `forbidden` com motivo de 301 caracteres.
  - Outra dona recebe `forbidden` em `list_salon_reviews`, e `anon` recebe `permission denied`.
  - A `service_role` chama `finish`.
  - A dona, a gerência e o profissional estão cobertos pelo pgTAP 160.
- Deadlock de remarcar e cancelar contra o encerramento, e lista de espera contra o encerramento:
  reproduzidos (achados 1 e 2).
- Leitura da Edge Function `account-cleanup` para conferir quando ela manda `invalid_item`.

## O que não verifiquei

- Nada na nuvem e nada no CI. A aplicação na nuvem continua com o dono.
- Se o teste depende da hora do dia: não consegui adiantar o relógio do banco. Pela leitura, as
  datas são relativas (dois dias atrás, `now()` mais ou menos um intervalo).
- A política de leitura do bucket `review-media` para um arquivo cuja linha foi desistida (se
  alguém além da `service_role` ainda o lê).
- O lado do app: `reason_too_long` em `ConflictCodes` e o uso de `author_account_deleted` no painel.
- A Edge Function publicada e o E2E.
- As skills `/security-review` e `supabase-security` não rodaram como ferramenta. Usei os critérios
  delas (RLS, GRANT, `SECURITY DEFINER`, `search_path`, papéis da API) à mão.

## Reconferência dos três achados

- **O que foi reconferido:** só o que mudou entre `43526d3` e `18ffb17` em
  `fix/007-db-follow-ups`. São três commits: `4903652` (fila de fotos), `53e8cf0` (trava do salão em
  todos os caminhos) e `18ffb17` (documentos). Ficou de fora `31f1d92`, que só traz respostas de
  exemplo.
- **Data:** 02/12/2026.

### Veredito

**Pode enviar, depois do rebase sobre a `main`.** Os achados 1, 2 e 3 estão resolvidos. Nada novo
bloqueia. O rebase é necessário porque a correção do achado 3 depende da Edge Function que está na
`main` (veja a nota R2).

### Resultado de cada achado

| Achado | Resultado |
|---|---|
| 1. Remarcar ou cancelar contra o encerramento | **Resolvido.** `private.lock_salon_share` trava o salão (`FOR SHARE`, sem conferir a situação) antes do agendamento em `my_appointment(p_lock => true)`, `cancel_by_establishment_at` e `close_appointment_at`. Em `auto_close_appointments` (`FOR SHARE OF e SKIP LOCKED`) e em `erase_agenda_of_profile`, o salão também vem antes do agendamento. O cenário 16 passa nas duas ordens e nos casos de espera longa que reproduziam o meu `40P01`. Com o banco de `43526d3`, esses mesmos casos dão deadlock. |
| 2. Lista de espera contra o encerramento | **Resolvido.** `join_waitlist_at` chama `lock_bookable_establishment` logo depois de `lock_client`. Refiz a minha prova: a entrada espera, é recusada com `establishment_unavailable` e o salão fechado fica sem entrada ativa. |
| 3. Fila de fotos desistindo por falha geral | **Resolvido no banco.** Só conta falha do próprio arquivo (`file_failures`): `invalid_item` e `storage_4xx`, menos 401, 403, 404 e 429. `storage_auth`, `storage_429`, `storage_5xx`, `storage_network`, códigos desconhecidos e tentativas sem resposta não contam. O `claim` não marca mais nenhuma linha como desistida. O admin agora lista as linhas desistidas e devolve uma delas à fila (motivo de 10 a 300 caracteres; recusas `purge_not_failed` e `not_found`; ação registrada no histórico). |

### Conferido

- **Catálogo** (`main`, `43526d3` e `18ffb17`): as funções recriadas mantêm o mesmo dono,
  `SECURITY DEFINER`, `search_path` vazio e ACL. As funções novas são:
  - só para `postgres`: `lock_salon_share`, `review_media_purge_file_failure` e
    `review_media_purge_max_file_failures`;
  - para `authenticated`, com conferência de admin dentro: `admin_list_failed_review_media_purges`
    e `admin_requeue_review_media_purge`.

  A coluna nova `file_failures` é `smallint not null default 0`. A tabela continua sem `GRANT` para
  os papéis da API e sem política.
- **Corpos das funções:** comparei o corpo de cada função recriada com a versão anterior. A única
  mudança é a trava anunciada. Em `auto_close_appointments`, inverteu-se a ordem do `join`.
- **Funções novas do admin:**
  - Quem não é admin recebe `forbidden` (pgTAP 160).
  - A lista devolve id, bucket, nome, motivo, contadores, último código e datas. O nome é um uuid
    aleatório, e não há id de pessoa, e-mail nem celular.
  - O histórico da devolução fica com `establishment_id` nulo, e só o admin lê essas linhas
    (política `audit_log_select_admin`). Nenhum salão as vê.
- **Cancelar em salão suspenso** continua funcionando (provei com a cliente). O pedido de um
  agendamento que não é dela não trava nenhum salão e recebe `not_found`.
- **`SKIP LOCKED` no fechamento automático:** um agendamento só é pulado enquanto a linha do salão
  está sendo atualizada ou encerrada (`FOR UPDATE` ou `FOR NO KEY UPDATE`). O `FOR SHARE` de outras
  ações é compatível e não faz pular nada. A rodada seguinte o pega. Um salão encerrado fecha os
  atendimentos já iniciados no próprio encerramento. Não achei como um agendamento ficaria pulado
  para sempre, a não ser com a linha do salão travada para escrita o tempo todo.
- **Suítes:** `test db` com **67 arquivos e 2510 testes, PASS**. `db lint` sem erros. Concorrência
  **10 de 10 verdes** (93 conferências por rodada).
- **Os testes novos falham sem a mudança.** Rodei a versão nova dos testes sobre o banco de
  `43526d3`:
  - no 136, falham 7 conferências da ordem das travas;
  - o 160 para em `file_failures`;
  - o cenário de concorrência falha 9 conferências (deadlock em remarcar ou cancelar contra o
    encerramento, deadlock na corrida mista e a entrada na lista de espera num salão fechado).

### Notas da reconferência (nenhuma bloqueia)

- **R1. BAIXO, já existia antes do lote: excluir a conta enquanto o salão é encerrado ainda dá
  deadlock.**
  - **Evidência:** reproduzi com duas sessões. `erase_account` trava o perfil (`FOR UPDATE`) no
    passo 0. Em seguida o encerramento cancela o agendamento dela e grava o aviso, cuja FK
    `recipient_profile_id` pede `KEY SHARE` nesse perfil. Enquanto isso, a exclusão espera o salão
    (`FOR SHARE`). Resultado: `40P01`, e quem cai é o encerramento (a dona tenta de novo).
  - **Já existia:** na `main`, a exclusão esperava o agendamento em vez do salão, com o mesmo ciclo.
  - **Efeito:** nenhum dado errado. Só acontece se as duas ações caírem no mesmo segundo.
  - **Correção mínima:** em `erase_account`, travar os salões dos agendamentos futuros dela
    (`FOR SHARE`, ordenados por id) antes do `FOR UPDATE` do perfil. Pode ficar para depois.
- **R2. NOTA: a branch precisa do rebase sobre a `main`.** O banco deixa de contar
  `storage_401`/`403`, mas a Edge Function desta branch ainda devolve `storage_400` quando o Storage
  responde 400 com `statusCode` 403 no corpo (chave errada). Isso contaria como falha do arquivo. A
  `main` já tem a correção (`88e98ae`, que trata esse 400 como falha geral). Sem o rebase, uma chave
  errada voltaria a fazer arquivos desistirem depois de 20 falhas.
- **R3. NOTA: a linha do salão ficou mais disputada.** Toda ação que trava um agendamento passa a
  gravar uma trava compartilhada na linha do salão. Não há ciclo e, no tamanho do beta, isso não
  pesa. Vale observar quando houver salões com muito movimento.
- **R4. NOTA: falha geral do Storage volta a ser tentada sem limite** (de 24 em 24 horas, com aviso
  no Sentry). É o comportamento pedido pelo achado 3.

### Não reconferido

- Nada na nuvem e nada no CI.
- A Edge Function depois do rebase.
- O lado do app (os códigos `purge_not_failed` e a tela do admin).
