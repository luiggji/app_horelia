# Reconferência das três regras do dono no banco da spec 007

Revisão independente, feita em 02/12/2026, só dos commits que vieram depois da revisão
anterior (`29f7eef`, veredito "pode enviar"; relatório em
`checklists/revisao-de-seguranca-do-banco.md` na `main`).

**Commit revisado: `0770857`** (cabeça de `feat/007-db-reviews`), ou seja
`git diff 29f7eef..0770857`: `055805a`, `0385611`, `1b12130`, `4632251` e `0770857`.

Esta revisão não corrige nada. Tudo foi testado de verdade na pilha local (Postgres,
PostgREST, Storage e Auth, imagens do Docker Hub), como `anon`, como duas clientes, como
dona, gerente e profissional de um salão, como dona de outro salão e como admin. Nada foi
feito na nuvem.

## Veredito

**Pode enviar depois de corrigir o achado 1:** a dona do salão consegue ver pelo
`audit_log` a entrada que o sistema abre para o admin quando ela marca "faltou" (e o texto
da decisão do admin sobre ela), e o dono decidiu que o salão nunca vê essa entrada.

As regras D1 (resposta sai do ar com a conta) e D3 (não pedir análise de novo depois de uma
recusa) estão certas e não deixam brecha. Na D2, o resto está certo: a entrada nasce uma
vez por falta, só para avaliação publicada, ninguém além do admin a lê pelas funções, e ela
fecha sozinha na correção.

## Achados

| # | Severidade | O que | Bloqueia? |
|---|---|---|---|
| 1 | Médio | a dona do salão lê no `audit_log` a entrada do sistema (`no_show_after_review`), quando ela fecha e o motivo escrito pelo admin; a entrada aparece no histórico como pedida pela dona | **sim**, pela condição do dono ("o salão nunca vê a entrada") |
| 2 | Baixo | spec, modelo de dados e contratos não acompanharam as três regras e hoje dizem o contrário em um ponto (a resposta "fica" na exclusão) | não para o banco; sim antes do app usar os campos novos |
| 3 | Nota | o ciclo "faltou" e "concluído" pode ser repetido sem limite nos 7 dias; não enche a fila aberta do admin, mas enche a lista de recusadas | não |
| 4 | Nota | o texto da decisão automática diz "a avaliação voltou" também quando ela volta como substituída | não |
| 5 | Nota | a independência do horário do teste 151 foi conferida lendo o código e rodando de dia; não foi possível rodar à noite | não |

### 1. Médio: a entrada do sistema aparece para a dona no `audit_log`

- **Onde:** `private.review_reports_audit`,
  `supabase/migrations/20261202120500_add_review_replies_and_reports.sql`, linhas 116 e 119,
  grava toda linha de `review_reports` com `establishment_id` do salão. A política
  `audit_log_select_owner` (`20261123192429_add_audit_log.sql`, linhas 55 a 57) deixa a dona
  ler tudo do `audit_log` que tem o `establishment_id` dela. A entrada do sistema nasce no
  gatilho `private.appointments_review_effects` (mesmo arquivo, linhas 722 a 725), dentro da
  chamada da dona a `close_appointment`, então `write_audit` grava como autora a própria dona
  (`actor_capacity = 'owner'`, `actor_id` dela).
- **Prova (sonda P1):** a dona marca "faltou" numa avaliação publicada e, com o token dela,
  lê `public.audit_log where table_name = 'review_reports'`:
  `review_report.requested | owner | {"reason": "no_show_after_review", "review_id": "…"}`.
  Depois o admin recusa a entrada com "Falta confirmada, sem sinal de abuso aqui", e a dona
  lê também `review_report.decided | platform_admin | {"status": "dismissed",
  "decision_reason": "Falta confirmada, sem sinal de abuso aqui"}`. A gerente e a dona do
  outro salão leem 0 linhas (a política é só da dona). Na sonda P2 (10 ciclos de "faltou" e
  "concluído"), a dona vê as 10 entradas e os 10 fechamentos automáticos.
- **Quem explora e como:** a dona do salão, chamando a API direto
  (`GET /rest/v1/audit_log?table_name=eq.review_reports`) com o próprio login. O app não
  mostra isso hoje, mas a leitura é aberta para ela. Ela fica sabendo que a Horélia foi
  avisada, quando o admin olhou e o que ele escreveu, que é justamente o que o dono decidiu
  esconder. O admin, por sua vez, vê no histórico a entrada como "pedida pela dona".
- **Correção sugerida:** em `private.review_reports_audit`, para as linhas do sistema
  (`requested_by is null`), gravar no `audit_log` com `establishment_id` nulo (só
  `audit_log_select_admin` lê) e com `actor_id` nulo e `actor_capacity = 'system'` na
  criação e no fechamento automático (o admin continua achando a entrada pelo `record_id`,
  e a ligação com o salão está em `review_reports`). A recusa feita pelo admin pode manter
  `platform_admin`, também sem `establishment_id`. Cabe na mesma M6, que ainda não foi
  aplicada. Não é preciso mexer na política da spec 001.
- **Teste que deve existir (157):** como dona, depois de marcar "faltou", depois da
  correção automática e depois da recusa do admin,
  `select count(*) from public.audit_log where table_name = 'review_reports' and record_id = <entrada>`
  dá 0; como admin, as três linhas existem, a primeira com `actor_capacity = 'system'`.
- **Bloqueia:** sim, porque contraria uma decisão explícita do dono e a condição do envio
  era não aparecer nada fora do combinado. Não há vazamento para outra conta, outro salão
  ou o público.

### 2. Baixo: documentos atrás do código

- `spec.md` (FR-043) e `data-model.md`, linhas 213 e 358, ainda dizem que a resposta do salão
  **fica** na exclusão da conta da autora; o banco agora a tira do ar (D1).
- `data-model.md`, linhas 40, 225 e 232: o enum não tem `no_show_after_review`,
  `requested_by` aparece como `not null` e o índice `review_reports_one_open` como
  `(review_id)`.
- `contracts/rpc-salao-e-admin.md`: `request_review_analysis` não tem a recusa
  `report_already_decided` (nem `invalid_request` para o motivo do sistema);
  `list_salon_reviews` e `save_review_reply` não têm `reply.public` e
  `reply.not_public_reason`; `admin_list_review_reports` não tem `source`.
  `contracts/policies.md`, linha 72, ainda diz "um aberto por avaliação".
- O código de recusa (`report_already_decided`) é coerente com o padrão `snake_case` do
  projeto, mas hoje não há contrato para conferir. Correção: atualizar os quatro documentos
  antes de o app ler os campos novos (CLAUDE.md, seção 16, item 5).

### 3. Nota: ciclo sem limite

Sonda P2: 10 ciclos de "faltou" e "concluído" na mesma visita deixam 10 entradas do sistema
recusadas automaticamente, 21 linhas de `review.status_changed` no `audit_log` e nenhuma
entrada aberta. A fila aberta do admin nunca passa de uma entrada por avaliação (índice
único), e a avaliação só fica fora do ar enquanto está em "faltou", que deixa a entrada
aberta. O rastro existe: `admin_list_review_reports('dismissed')` mostra cada ciclo com
`source = 'system'` e o histórico mostra cada troca de situação. O que falta é só um limite
ou um agrupamento se isso virar ruído; não é preciso para o beta.

### 4. Nota: texto da decisão automática

`decision_reason = 'O salão desfez a falta e a avaliação voltou'` (linha 752) é usado também
quando a avaliação volta como `replaced` (ela já tinha outra no ar no salão). Só texto do
admin; pode ficar.

### 5. Nota: horário do teste 151

O commit `055805a` apaga o "Como foi?" que a conclusão já agendou antes de criar o do teste,
então o teste não depende mais de esse convite ter sido entregue (de dia) ou segurado (no
silêncio da noite). Rodei às 15h30 de Brasília e com o fuso do banco forçado (abaixo); não
consegui rodar com o relógio à noite.

## O que foi conferido e está certo

### 1. Escopo do diff

- O diff toca só `20261202120000` (M1, o valor novo do enum) e `20261202120500` (M6), os
  testes 000, 151, 157 e 159 e três fixtures. Nenhuma migration aplicada mudou; as oito da
  007 continuam as únicas novas em relação à `main`.
- O gatilho da M4 é recriado na M6 com `create or replace` (mantém as permissões) e a M6
  repete o `revoke`. Conferido no catálogo: `review_reply_json(reviews, text)`,
  `review_report_json` e `appointments_review_effects` sem `execute` para `anon`,
  `authenticated` e `service_role`; a assinatura antiga `review_reply_json(uuid, boolean)`
  não existe mais. `review_reports` e `review_replies` seguem sem grant e sem política.
  Bucket privado das fotos, a regra de leitura, as leituras públicas, a exclusão e a
  auditoria das avaliações não aparecem no diff.

### 2. D1: resposta do salão depois da exclusão da conta

- A visibilidade é calculada na leitura a partir de `reviews.author_profile_id`, que a
  exclusão zera na mesma transação de `private.erase_account`. Não existe janela em que a
  autora já está anônima e a resposta ainda é pública, e as duas ordens dão o mesmo
  resultado. `author_profile_id` só fica nulo pela exclusão (modelo de dados, linha 110), então o
  critério não esconde resposta de ninguém mais.
- Sonda P4: resposta publicada antes (a autora a vê em `get_review_context`; uma notificação
  `review_replied` entregue). Depois da exclusão: `get_public_place_reviews`,
  `get_public_place` e `search_public_places` como `anon`, e `get_public_place_reviews` e
  `list_my_favorites` como outra cliente, não trazem o texto; as duas avaliações aparecem
  como `"Cliente da Horélia"` com `reply: null`. A notificação some com a conta.
- Resposta nova numa avaliação de autora já excluída e edição de uma resposta antiga
  depois da exclusão: voltam com `public: false` e `not_public_reason:
  "author_account_deleted"`, não aparecem em nenhuma leitura pública e não criam
  `review_replied` (o `save_review_reply` da M7 só avisa com `author_profile_id`).
- Token antigo da autora: `get_review_context` recusa com `account_deleted`;
  `list_my_appointments` não traz a resposta.
- Equipe: dona, gerente e profissional do salão veem a resposta marcada como não pública;
  a dona do outro salão recebe `forbidden` em `list_salon_reviews` e `not_found` em
  `save_review_reply`.
- Resumo da exclusão e cópia dos dados: o diff não as toca, e os testes de 159 sobre elas
  passam. A cópia continua levando o texto da resposta enquanto a conta existe, como antes.

### 3. D2: "faltou" depois da avaliação publicada

- A entrada nasce só quando a avaliação estava `published` (linha 722): sondas e testes
  mostram nenhuma entrada para avaliação já tirada do ar, nenhuma para `replaced` (sonda P5:
  "faltou" em duas visitas com avaliação substituída, 0 entradas, situação continua
  `replaced`) e, para avaliação apagada, não há linha para o gatilho achar.
- Uma por falta: o índice parcial `(review_id, (requested_by is null)) where status = 'open'`
  e o `on conflict do nothing` impedem duas abertas; cada nova falta depois de uma correção
  abre uma nova, que é o caso novo. O índice deixa um pedido do salão e uma entrada do
  sistema abertos juntos e nada além disso; a restrição `review_reports_system_pair`
  amarra motivo do sistema, autor nulo e nota nula.
- Dados: a entrada não tem nota nem autor; o admin vê o mesmo que já via nos pedidos do
  salão (texto, nota, `author_name` congelado, fotos), mais `source: "system"`.
- Quem lê pelas funções: só o admin (`admin_list_review_reports`; outros recebem `forbidden`).
  `list_salon_reviews` (`review_report_json` filtra `requested_by is not null`),
  `request_review_analysis`, `list_my_appointments` e as leituras públicas não a mostram.
  Exceção: o `audit_log` da dona (achado 1).
- O salão não cria, não escolhe e não fecha a entrada: `request_review_analysis` recusa
  `no_show_after_review` com `invalid_request`; `uphold_open_report` e o caminho do pedido
  aberto ignoram linhas do sistema. O único jeito de o salão fechá-la é corrigir para
  "concluído", que é o que o dono decidiu, e isso deixa rastro (item 3).
- Correção para "concluído": a avaliação volta como antes (publicada, substituída ou tirada
  do ar) e a entrada aberta fecha como `dismissed`, `decided_by` nulo, com motivo. O pedido
  aberto do salão sobre a mesma avaliação continua aberto.
- Admin: pode só recusar a entrada (`admin_dismiss_review_report`). `admin_take_down_review`
  pede `published` (a avaliação está em `cancelled_no_show`), e `admin_take_down_review_photo`
  não fecha a entrada. Nenhum aviso é criado (contagem de `notifications` igual).

### 4. D3: pedir análise de novo

- Sonda P3: depois da recusa, `report_already_decided` para a dona com outro motivo, para a
  gerente, depois de apagar e refazer a resposta e depois de um ciclo "faltou" e
  "concluído" com entrada do sistema no meio. A profissional continua recebendo `forbidden`.
- Casos legítimos: entrada do sistema recusada não bloqueia (teste 157); avaliação nova que
  substituiu a antiga pode ser denunciada (teste 157); pedido aceito, avaliação tirada do ar
  e depois devolvida pelo admin pode ser pedido de novo (sonda P3: `open`). A decisão do dono
  fala só em "depois de uma recusa", então isso está de acordo.
- Pedidos ao mesmo tempo continuam em fila pela trava da avaliação em
  `require_review_member`.

### 5. Transições antigas

- O gatilho novo faz o mesmo que o da M4 nas transições (avaliação por visita é única,
  `reviews_appointment_key`), mais a trava da linha e a entrada. Os testes antigos de falta,
  correção, retirada, substituição, exclusão pela autora e exclusão da conta passam.
- `supabase/tests/concurrency/run.sh`: todos os cenários com exatamente um vencedor,
  incluindo "envio contra faltou" (5 rodadas) e "avaliação contra exclusão da conta"
  (5 rodadas).

### 6. Formatos

- Comparei a estrutura de todas as respostas de exemplo: as da cabeça são iguais às que
  `supabase/tests/fixtures/generate.sh` gera de novo (nenhum arquivo com campo a mais ou a
  menos; depois restaurei os arquivos). Contra `29f7eef`, só mudaram
  `list_salon_reviews.json`, `list_salon_reviews.professional.json` e
  `save_review_reply.json`, e só com `reply.public` e `reply.not_public_reason`. Nenhuma
  resposta pública ganhou campo (`get_public_place*`, `search_public_places` sem mudança).
  `admin_list_review_reports` não tem resposta de exemplo; `source` foi conferido pela sonda.

### 7. Testes

- Cabeça: `npx supabase test db` com 62 arquivos e 2.262 testes, todos passam;
  `npx supabase db lint --schema public,private --fail-on error` sem erro.
- Os testes da cabeça contra o banco do `29f7eef`: 159 falha em 8 dos 9 novos (o que passa
  é "ninguém é avisado", que já valia antes); 157 falha nos 2 primeiros de D3 e para no
  teste 39 ("Bad plan", 39 de 58), porque o valor `no_show_after_review` não existe, então
  nenhum dos 19 de D2 passa; 000 falha no teste do enum (1). O 151 passa nos dois, como
  esperado de uma correção de horário.
- Fuso do banco: com `America/Sao_Paulo` e `Pacific/Pago_Pago`, 2.262 de 2.262 passam. Com
  `Pacific/Kiritimati`, a única falha é a antiga `122_availability` 18 ("a day with 3 or
  more is available"), fora deste diff.

## O que não foi verificado

- Rodar a suíte com o relógio à noite (silêncio dos avisos): o teste 151 foi conferido
  lendo o código (achado 5).
- O app: nenhum código de app lê `source`, `reply.public` nem `report_already_decided`
  ainda, então não há o que conferir lá.
- Nada foi aplicado nem lido na nuvem.

## Reconferência do achado 1

Feita em 02/12/2026 sobre `0770857..5ed5895` de `feat/007-db-reviews`: `a3a06d2` (correção
em `private.review_reports_audit` e no texto do fechamento automático, mais 8 testes no 157)
e `5ed5895` (documentos). **Commit revisado: `5ed5895`.**

**Veredito: pode enviar.** O achado 1 está corrigido, o achado 2 e a nota 4 também, e nada
mais abriu.

### O que mudou

- `private.review_reports_audit` (M6): linhas com `requested_by` nulo vão para o
  `audit_log` com `establishment_id` nulo. Criação e fechamento automático saem como
  `system` sem `actor_id`, e a recusa do admin sai como `platform_admin` com o id dele. Os
  pedidos do salão seguem pelo caminho antigo, sem nenhuma mudança.
- O fechamento automático agora diz como a avaliação voltou ("ao ar", "como substituída por
  outra mais nova" ou "como tirada do ar").
- Nenhum grant, política, função pública ou formato mudou. O diff de migration é só esse
  trecho da M6.

### Provas (pilha local, sonda P6)

Ciclo completo de uma entrada do sistema: aberta, fechada pela correção, reaberta, recusada
pelo admin, reaberta de novo e fechada porque a autora apagou a avaliação. Em cada passo, com
o token de cada pessoa, contei as linhas de `audit_log` com `table_name = 'review_reports'` e
qualquer linha cujo texto cite `no_show_after_review`, o motivo automático ou o motivo do
admin:

| Passo | Dona | Gerente | Profissional | Dona de outro salão | Admin |
|---|---|---|---|---|---|
| aberta | 0 | 0 | 0 | 0 | 1 |
| fechada pela correção | 0 | 0 | 0 | 0 | 2 |
| reaberta | 0 | 0 | 0 | 0 | 3 |
| recusada pelo admin | 0 | 0 | 0 | 0 | 4 |
| reaberta de novo | 0 | 0 | 0 | 0 | 5 |
| apagada pela autora | 0 | 0 | 0 | 0 | 6 |

As seis linhas que o admin lê estão todas sem `establishment_id`: cinco como `system`
(três aberturas, "O salão desfez a falta e a avaliação voltou ao ar" e "A autora apagou a
avaliação") e uma como `platform_admin` (a recusa). Um pedido do salão feito em seguida pela
gerente é gravado como antes (`manager`, com o `establishment_id` do salão, só o motivo e o
id da avaliação), e a dona o vê como antes.

Pelas funções, a entrada também continua invisível para o salão (`list_salon_reviews`,
`request_review_analysis`) e para a cliente, como já estava provado na revisão anterior e
coberto pelos testes do 157. O que o salão ainda vê no próprio histórico é a troca de
situação da avaliação (`review.status_changed` para `cancelled_no_show`), que é ação dele
mesmo e não mostra a entrada.

### Testes

- Na cabeça `5ed5895`: `npx supabase test db` com 62 arquivos e 2.270 testes, todos passam.
  `db lint --schema public,private --fail-on error` sem erro.
- O 157 novo contra o banco do `0770857` falha em 3 dos 8 testes novos: 60 (a dona não lê
  nenhuma linha), 64 (o admin lê todas, sem salão) e 66 (texto do fechamento). Os outros 5
  (gerente, profissional, outro salão, três entradas abertas, pedidos do salão como antes)
  já passavam antes e ficam como guarda, o que é esperado.
- Documentos (`5ed5895`): `spec.md`, `data-model.md`, `contracts/rpc-salao-e-admin.md` e
  `contracts/policies.md` agora descrevem as três regras como o banco faz: resposta fora do
  ar com a conta, `reply.public`/`not_public_reason`, `source`, `report_already_decided`,
  `requested_by` nulo, o índice novo e o histórico da entrada só para o admin. Resolve o
  achado 2.

### O que não foi verificado

- Não rodei de novo a concorrência nem os fusos forçados nesta reconferência. O diff não toca
  trava, horário nem transição, e na rodada anterior tudo passou.
- A pilha subiu com as imagens já baixadas na sessão (o Docker Hub recusou novos downloads
  com 429). As versões são as mesmas da rodada anterior.
- Nada foi feito na nuvem.
