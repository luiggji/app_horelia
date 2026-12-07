# Revisão de segurança do banco da spec 008 (F89, T114)

**Alvo**: o que a 008 muda em `supabase/` depois de `0bf2a843` (`git diff 0bf2a843 HEAD -- supabase/`,
`HEAD` = `00c0fde`):

- as dez migrations `20261204120000` a `20261204120900` (M1 a M9 e a nova tentativa da marcação
  da cliente);
- o seed, os pgTAP 171 a 179 e os ampliados (000, 001, 070, 121, 125, 126, 128, 129, 131, 136,
  158);
- as respostas de exemplo e os cenários de disputa 22 a 32.

Também entram:

- as funções do servidor da 008: `620ad1f1` e `8142bbe2` em `origin/feat/010-functions`, lidas
  com `git show`;
- as chamadas do app da cliente (`apps/cliente` no `HEAD`: "Marcado pelo salão", avisos e
  "Juntar histórico");
- o Negócios da 008 como está em `origin/feat/008-negocios-salon-booking` (base, agenda, fichas
  e Marcar).

**Data**: 07/12/2026. **Revisão independente**: só leitura e testes, nada corrigido. As
conclusões da frente do banco não foram usadas.

**Ambiente**: pilha local (Docker; imagens do `mirror.gcr.io` reetiquetadas por causa do 429 do
Docker Hub, `pg_prove` também). Nenhum acesso à nuvem, nenhuma chave.

## O que rodou

| Verificação | Resultado |
|---|---|
| `npx supabase db reset` (todas as migrations + seed) | ok |
| `npx supabase test db` | 87 arquivos, **3076 testes, PASS** |
| `npx supabase db lint --schema public,private --fail-on error` | sem erro |
| `supabase/tests/concurrency/run.sh`, 3 rodadas | 3 × 160 checagens, 0 falhas |
| `supabase/tests/fixtures/generate.sh` depois de `db reset` | **com diferença** (B4) |
| Catálogo: `SECURITY DEFINER` sem `search_path=''` em `public`/`private` | nenhuma |
| Catálogo: funções da 008 executáveis por `anon` | nenhuma |
| Catálogo: `private.*` executáveis por `authenticated` | 14, todas anteriores à 008 (apoio de RLS) |
| Catálogo: GRANT em `client_notes` e `client_merge_requests` | nenhum, para nenhum papel da API |
| Catálogo: `staff_note`, `booked_by`, `fit_in` no GRANT por colunas de `appointments` | fora para `anon` e `authenticated` |
| Ataques com `psql` (`set local role` + `request.jwt.claims`, cada um em `begin/rollback`) | abaixo |

| Rodada da disputa | Checagens | Falhas | SKIP |
|---|---|---|---|
| 1 | 160 (33 dos cenários 22 a 32) | 0 | 0 |
| 2 | 160 | 0 | 0 |
| 3 | 160 | 0 | 0 |

As três rodadas terminaram com "every scenario has exactly one winner" e sem 40P01 cru. O único
"skipping" no log é o aviso do `create extension pgtap`.

Respostas de exemplo: **com diferença no git** (achado B4). O `generate.sh` refez 166 arquivos,
e 95 ficaram diferentes do commit:

- 89 só em ids aleatórios, datas e no que depende do dia de hoje (dias livres, níveis, ordem).
  O gerador não é estável de um dia para o outro.
- 6 com chaves que o banco devolve e o commit não tem. A diferença foi desfeita depois da
  conferência: nada fora do relatório mudou.

A primeira execução do `test db` teve um 40P01 no `050_platform_review`, ao criar a conta de
teste: `tests.create_user` disputou o índice de e-mail com outro arquivo rodando em paralelo. O
arquivo sozinho passou (29 testes), e a segunda execução inteira passou. É do arranjo dos
testes e anterior à 008 (nota N4).

Contas do seed usadas nos ataques:

- Studio Bela Flor (e1): dona Marina; cliente com conta Lívia Santos; fichas sem conta "Dona
  Cida" e "Lívia (caderno)".
- Espaço Dália (e2): dona Dália.
- Studio Lírio: dona Lívia Prado, profissional Paula (faz Manicure), profissional Ana sem
  login.
- Conta sem ficha em e1: "Cliente S15 1" (`+5543980000001`).

---

## Achados

### B1. Baixo (decisão do dono): a profissional ganha acesso a qualquer ficha marcando um horário falso na própria agenda

**Onde**:

- `private.client_record_access` (M4, `20261204120300_add_client_records.sql:141-178`): o acesso
  da profissional vale com qualquer agendamento com serviço dela, em qualquer situação;
- `public.create_salon_client` (M4, linhas 652-699): pela resposta P3A, o celular devolve o id
  e o nome;
- `private.salon_book_at` (M5, `20261204120400_add_salon_booking.sql:306-312`): a profissional
  encaixa na própria agenda, em qualquer minuto, fora da jornada com confirmação.

**Prova** (Studio Lírio):

1. A dona cria "Cliente Secreta" (`+5543955554444`), grava uma observação e marca com a Ana.
2. Paula: `get_salon_client` e `save_client_note` respondem `not_found`; pela Data API, 0 linhas
   em `clients` e em `appointments`. Até aqui, como manda a escolha 4.
3. Paula: `create_salon_client(Lírio, 'qualquer', '+5543955554444')` responde
   `{"id": …, "name": "Cliente Secreta", "existing": true}`. É a P3A.
4. Paula: `fit_in_appointment(Lírio, <id>, [Manicure com Paula], dia + 4, '06:10', true, …)`
   passa.
5. Paula: `get_salon_client(<id>)` agora devolve a ficha inteira: celular, `has_app` e a
   observação da dona ("nota sigilosa da dona").
6. Se ela cancelar o horário depois, o acesso fica, porque a regra conta qualquer situação.

**Risco**: a escolha 4 limita a profissional às clientes que ela atendeu ou vai atender. Com
o celular de alguém já cliente do salão, ela abre a ficha e a observação de qualquer cliente,
sem atender ninguém. Fica rastro: o histórico registra a marcação e o cancelamento, e a cliente
com conta recebe "Horário marcado pelo salão" e "cancelado pelo salão". A brecha é só dentro do
mesmo salão e exige o celular. Cada peça é uma escolha aprovada (P3A, escolha 4, encaixe na
própria agenda): por isso é baixo e fica para o dono decidir.

**Correção sugerida** (frente do banco, se o dono quiser fechar):

- em `client_record_access` e nas cópias da mesma regra (`list_salon_clients`, o `v_sees` de
  `create_salon_client`, `private.my_client_ids_as_staff` da política `clients_select_staff`),
  ignorar o horário cancelado que a própria profissional marcou (`source = 'establishment'`,
  `booked_by = auth.uid()`, situação `cancelled_*`);
- ou não deixar a profissional marcar uma ficha que ela ainda não vê: `forbidden` em
  `salon_book_at` quando ela não vê a ficha, e só dona e gerência marcam a primeira vez.

Pelo menos, registrar a decisão em `checklists/escolhas-do-plano.md`.

### B2. Baixo (app da cliente): link `/merge-requests/<id>` sem conferir o formato do id

**Onde**: `apps/cliente/lib/app/router/app_router.dart:720-740` e o service de
`features/salon_merge`.

**Cenário**: um link com id que não é UUID vai direto para `get_merge_request`. O Postgres
responde `22P02`, que vira `ServerFailure`, e a tela mostra o erro genérico com "tentar de
novo" em vez de "não encontrado" (regra 15).

O texto cru do link fica no `cause` da falha. Se a falha for ao Sentry, vai junto. Isso é
inferido: depende do filtro do Sentry, que não foi testado aqui. O banco não vaza nada.

**Correção sugerida**: conferir o UUID na rota ou no repositório e devolver
`NotFoundFailure` antes de chamar o banco. Frente: app da cliente.

### B3. Baixo (Negócios): `has_app` ausente é lido como "tem o app"

**Onde**: `apps/negocios/lib/features/agenda/data/mappers/salon_agenda_mapper.dart:181` em
`origin/feat/008-negocios-salon-booking` (`hasApp: client['has_app'] != false`).

**Cenário**: se uma resposta vier sem a chave, por exemplo de um banco antes da 008 ou de uma
leitura nova que esqueça o campo, a agenda diz que a cliente usa o app. Hoje o banco sempre
manda a chave, e o valor é só das fichas do salão, então não há vazamento. Mas a regra falha
para o lado aberto.

**Correção sugerida**: quando o banco da 008 estiver na nuvem, ausente = `false`, ou não
mostrar nada. Frente: Negócios.

### B4. Baixo (banco, contrato): respostas de exemplo da agenda e do detalhe sem as chaves da 008

**Onde**: em `supabase/tests/fixtures/rpc/`, depois de `db reset` e `generate.sh`.

- `get_salon_agenda.day.json` e `get_salon_agenda.week.json` ficam sem `entries[].client.has_app`,
  `entries[].client_id` e `entries[].source`.
- `get_salon_appointment.json` e `cancel_appointment_by_establishment.json` ficam sem
  `appointment.client.has_app`, `appointment.client_id` e `actions.can_open_record`.
- Fora da 008: `get_account_deletion_summary.reviews.json` sem `staff_profiles` (009) e
  `get_attendance_metrics.json` sem `no_show_rate`.

**Cenário**: os testes de contrato dos apps leem essas respostas. Uma resposta sem `has_app` é
justamente o caso em que o leitor do Negócios supõe "tem o app" (B3). O teste de contrato passa
com uma forma que o banco já não devolve, e o padrão aberto do leitor fica escondido. Não vaza
nada: é o contrato que não prova o que o banco manda.

**Correção sugerida**: `npx supabase db reset && supabase/tests/fixtures/generate.sh` e commit
só das seis respostas com chaves novas. As outras 89 diferenças são de data e id. Se o gerador
ficar com o relógio fixo, a checagem "sem diferença no git" passa a valer em qualquer dia.
Frente: banco.

### Notas (sem correção pedida)

- **N1. Push dos três avisos novos é descartado no app da cliente.**
  `apps/cliente/lib/features/push/data/mappers/push_message_mapper.dart:61-67` (`kindOf`) não
  conhece:
  - `appointment_booked_by_establishment`;
  - `appointment_rescheduled_by_establishment`;
  - `client_merge_request`.

  As funções mandam esses avisos, e a mensagem vira `null`. Não é segurança: é funcional, para
  a frente do app da cliente, provavelmente a segunda rodada. Ela ainda vê o aviso na lista e
  no e-mail.
- **N2. Duas contas podem ter o mesmo celular.** O seed tem "Cliente Avaliação" e "Juliana
  Martins" com `+5543900000098`. `client_by_phone` e `client_merge_pair` escolhem a ficha mais
  antiga do salão. Isso não revela conta: só entram contas que já têm ficha no salão. Se as duas
  tiverem ficha no mesmo salão, a sugestão de junção vai para a mais antiga. A outra só seria
  sugerida se a primeira trocar de celular.
- **N3. O salão sabe que a cliente recusou** (`merge.state = declined`). É do contrato
  (escolha 3); fica registrado para o dono.
- **N4. pgTAP em paralelo**: o 40P01 de `tests.create_user` no `050` (ver "O que rodou") é do
  arranjo dos testes, não do produto.

---

## A lista da T114, item a item

- **As duas tabelas novas sem política e sem GRANT**: **ok**.
  - `client_notes` e `client_merge_requests` estão com RLS ligado, nenhuma política e nenhum
    GRANT.
  - `anon` e `authenticated` recebem `permission denied` (A1, A2).
  - As duas têm a trava de salão encerrado e `updated_at`.
- **`staff_note` e `booked_by` fora do `select` da API**: **ok**.
  - M2 tira o `select` inteiro e devolve por colunas, sem `staff_note`, `booked_by` e
    `fit_in`.
  - A cliente com conta recebe `permission denied` nas três colunas (A2); `anon` não lê
    `appointments`.
  - Coluna nova fica fora até alguém dar o GRANT.
- **`search_path`, `revoke` e papel em cada `SECURITY DEFINER`**: **ok**.
  - Pelo catálogo, nenhuma função de `public`/`private` sem `search_path=''`.
  - Toda `private.*` nova com `revoke` de `public, anon, authenticated, service_role`.
  - As 14 públicas novas com `revoke` de `public, anon, service_role` e `grant` só a
    `authenticated`.
  - O papel é conferido dentro de cada uma: `require_salon_member`, `client_record_access`,
    `assert_staff_action`, `salon_reschedule_role` e, na junção, `auth.uid()` com
    `assert_profile_active`.
  - Os ataques de outro salão, da cliente e de `anon` foram recusados (A1 a A3).
  - Os gatilhos novos também são `SECURITY DEFINER` com `search_path=''` e sem `EXECUTE` para
    a API.
- **Nenhum caminho do Negócios revela se alguém tem conta (SC-006)**: **ok** no banco.
  - `create_salon_client` com o celular de uma conta sem ficha no salão responde exatamente
    como um celular qualquer (`existing: false`, `has_app: false`) (D).
  - `update_salon_client` para esse celular passa sem `phone_in_use`, e a junção fica `none`.
  - A busca da lista pelo nome dessa conta devolve 0.
  - `client_by_phone` e `client_merge_pair` só olham fichas do próprio salão. Os códigos de
    recusa (`phone_in_use`, `client_has_account`, `merge_not_suggested`) só comparam com fichas
    do salão.
  - Os avisos da 008 vão só para a cliente, nunca para o salão (FR-029), então o texto não diz
    nada à equipe.
  - A consulta tem a mesma forma para qualquer celular, sem leitura de contas fora do salão,
    então o tempo não diferencia.
  - `has_app` e `account_deleted` aparecem só em fichas que o salão já tem (escolha 5, por
    contrato).
  - No app, `CreateOrFindClient` segue o mesmo fluxo para qualquer celular (B3 é só o padrão do
    leitor).
- **A profissional só vê o que a escolha 4 permite**: **ok**, com o caminho de B1.
  - Sem horário dela, `get_salon_client` e `save_client_note` respondem `not_found`, igual a
    ficha de outro salão; pela Data API, 0 linhas.
  - Com horário dela, só os atendimentos e números dos serviços dela, sem o bloco de junção e
    sem corrigir, pedir junção ou apagar.
  - `create_salon_client` lhe dá só id e nome (P3A).
  - A agenda e o detalhe seguem `assert_staff_action` da 005.
- **Contextos `horelia.salon_action` e `horelia.client_merge` só pelas funções**: **ok**.
  - Ligados só com `set_config(..., true)`, que vale até o fim da transação, em
    `salon_reschedule_at` e `answer_merge_request_at`, e desligados no fim e nas saídas de
    recusa.
  - A API não tem como ligá-los: `set_config` não está num esquema exposto, e `authenticated`
    não tem `UPDATE` em `appointments` nem em `appointment_items`, então o GUC só pesa dentro
    das funções.
  - Os gatilhos de guarda usam `is distinct from`. `booked_by` só vai para nulo com
    `horelia.erasure`; `staff_note` só vai para nulo.
- **Exclusão da conta e apagamento da ficha sem sobra (SC-008)**: **ok**.
  - Com `private.erase_account` (C3): 0 observações, 0 recados internos, 0 pedidos de junção, a
    ficha sem nome e sem celular (`account_deleted: true` para o salão), 0 avisos e 0 linhas do
    `audit_log` com o nome ou o celular.
  - `export_salon_records` entra em `private.account_data_export`, com a observação, sem ficha
    sem conta e sem recado interno.
  - `get_account_deletion_summary` conta os futuros pelo `client_profile_id`, o que inclui os
    marcados pelo salão (178 verde).
  - Apagar a ficha "Dona Cida" (C4) cancela 2 futuros e não deixa nome, celular, observação nem
    recado, nem nada no `audit_log` ou nos avisos. O histórico guarda só nomes de campos.
- **`account_deleted` na junção**: **ok**.
  - A conta excluída recebe `account_deleted` em `answer_merge_request` (pela
    `assert_profile_active`) e `not_found` em `get_merge_request`.
  - Os pedidos dela somem na exclusão (C2).
- **Nada pessoal em PostHog, Sentry, aviso ou sinal ao vivo**: **ok**, com B2 inferido.
  - `appointment_payload` e o aviso de junção levam só o nome do salão, serviços,
    profissionais, horário, contagens e prazo.
  - `signal_agenda` leva datas e ids de profissionais; o sinal da cliente leva só o id do
    agendamento.
  - Nas funções do servidor: o push só de dados, por lista branca de campos, e o log e o Sentry
    só com códigos e ids.
  - Nos apps: o PostHog só com marcas, contagens e códigos (`merge_request_answered` só com
    `accepted`).
- **Isolamento entre salões em cada tabela com `establishment_id`**: **ok**.
  - `client_notes` e `client_merge_requests` estão no `070_isolation` ampliado, que passou.
  - Nos ataques (A3), a dona de outro salão recebe `not_found` ou `forbidden` em todas as
    funções da ficha, da marcação e da junção, e lê 0 linhas de `clients` e `appointments` do
    salão alheio.
  - Marcar com a ficha de outro salão no próprio salão responde `not_found`.
- **Travas e corridas** (um horário nunca marcado duas vezes, ordem das travas, nova tentativa
  limitada): **ok**.
  - A ordem é sempre esta: a cliente (advisory da conta ou da ficha) → o salão `FOR SHARE` → as
    profissionais `FOR SHARE` na ordem dos ids → as linhas.
  - A junção pega as duas fichas na ordem dos ids.
  - `save_client_note` e `update_salon_client` não pegam advisory: só o salão e a linha da
    ficha, sem ciclo com a marcação, que só toca a ficha pela chave estrangeira.
  - A exclusão de `agenda_blocks` decide o conflito.
  - A nova tentativa em 40P01 tem no máximo 5 voltas em todos os caminhos (M5, M6 e M10). Cada
    volta começa num savepoint, e a última responde `slot_unavailable` ou `agenda_conflict`,
    nunca o erro cru.
  - Disputa nas 3 rodadas: ver a tabela acima.

## Veredito final

**Pode enviar.** B1 é uma decisão do dono sobre a escolha 4 e a P3A, e não exige mudar as
migrations antes do envio. Se o dono quiser fechar o caminho, a correção cabe numa migration
nova. B2 e B3 são dos apps e não tocam o banco. B4 muda só as respostas de exemplo, não
as migrations.

---

## Reconferência de 07/12/2026

**Alvo**: os cinco commits de `00c0fde3..d65d8298` em `origin/feat/008-db-salon-booking`, rodados
numa cópia separada (`git worktree`) contra a pilha local. Só leitura, nada na nuvem.

| Commit | Corrige |
|---|---|
| `97d391d6` | B1: migration `20261204121000`, atendimento cancelado não abre ficha, pgTAP 172 |
| `de67908d` | B4: as seis respostas de exemplo refeitas |
| `39b9a330` | B2: link `/merge-requests/<id>` que não é UUID |
| `14396a6e` | N1: push dos três avisos da 008 no app da cliente |
| `d65d8298` | migration `20261204121100`, `service_id` nos itens de `private.salon_appointment_at` |

### O que rodou

| Verificação | Resultado |
|---|---|
| `db reset` (até `20261204121100`) | ok |
| `test db` | 87 arquivos, **3080 testes, PASS**, na primeira execução |
| `db lint --schema public,private --fail-on error` | sem erro |
| Disputa, 3 rodadas | 3 × 160 checagens, 0 falhas, um vencedor em cada cenário |
| `generate.sh` depois de `db reset` | diferença só de datas e ids, **mais 4 respostas sem `service_id`** (B5) |
| Ataques A1 a A4, B (com o passo de cancelar), C1 a C4 e D, de novo | ver abaixo |

### As duas migrations novas

- **`20261204121000`** recria quatro funções e só acrescenta
  `a.status not in ('cancelled_by_client', 'cancelled_by_establishment')` à regra da profissional:
  - `private.client_record_access`;
  - `public.list_salon_clients`;
  - `public.create_salon_client` (o `v_sees`);
  - `private.my_client_ids_as_staff`, usada pela política `clients_select_staff` e por
    `can_open_record`.

  Pelo catálogo, as quatro continuam `SECURITY DEFINER`, com `search_path=""`, com a mesma
  assinatura e com o GRANT de antes:
  - `anon` sem `EXECUTE` em nenhuma;
  - `authenticated` só nas duas públicas e em `my_client_ids_as_staff`, como antes (apoio de
    RLS da 005).
- **`20261204121100`** recria `private.salon_appointment_at` igual à versão da M6/M7, com
  `service_id` a mais nos itens. O resto do corpo não muda (`diff`). Continua `SECURITY
  DEFINER`, com `search_path=""` e sem `EXECUTE` para `anon` nem `authenticated`. O papel
  continua conferido por `assert_staff_action`, e a profissional segue vendo só os itens dela.
  `service_id` é um id do catálogo do próprio salão, não um dado pessoal.
- Nenhuma `SECURITY DEFINER` de `public`/`private` ficou sem `search_path=""`.

### B1: corrigido

Repeti a prova do B1 no Studio Lírio:

1. Paula descobre pelo celular (P3A) e só recebe id e nome.
2. Encaixa a cliente na própria agenda e vê a ficha e a observação: é a escolha 4, "vai
   atender".
3. A dona cancela o encaixe com um motivo.
4. Depois disso:
   - `get_salon_client` responde `not_found`;
   - pela Data API, 0 linhas em `clients`;
   - a busca da lista devolve 0;
   - `create_salon_client` volta a dar só id e nome, sem celular.

Fica o que a escolha 4 permite: com um horário aberto (ou feito, ou falta), ela vê a ficha.
Um encaixe em data distante, deixado aberto, mantém o acesso enquanto existir. Isso fica
visível na agenda da dona, no histórico e, se a cliente tiver conta, no aviso "Horário marcado
pelo salão". Não peço mudança.

### B2, B4 e N1: corrigidos

- **B2**: o repositório confere o UUID antes de chamar o banco e devolve `NotFoundFailure`. A
  `ServerFailure` passa a levar só o código: o texto do servidor sai do `cause`.
- **B4**: as seis respostas têm as chaves que o banco devolve (`has_app`, `client_id`, `source`,
  `can_open_record`, `staff_profiles`, `no_show_rate`).
- **N1**: `kindOf` e `kindName` conhecem os três avisos; o de junção exige `merge_request_id`.
  Um id fora do formato cai na conferência do B2. O PostHog recebe só o tipo do aviso.

### Os ataques, de novo

Mesmo resultado de antes:

- `anon`, a cliente com conta, a dona de outro salão e a conta excluída são recusados
  (`permission denied`, `not_found`, `forbidden`, `account_deleted`).
- O celular de uma conta sem ficha responde como um celular qualquer (SC-006).
- A exclusão da conta e o apagamento da ficha não deixam nome, celular, observação, recado,
  aviso nem linha no histórico (SC-008).
- O prazo de 30 dias da junção não se contorna trocando o celular: a ficha com conta do salão
  recebe o celular, e o pedido responde `merge_not_suggested`.

Nada reabre acesso.

### B5. Baixo (banco, contrato): quatro respostas de exemplo sem `service_id`

`d65d8298` refez só `get_salon_appointment` e `get_salon_appointment.booked_by_establishment`.
Outras quatro respostas também saem de `private.salon_appointment_at` e ficaram sem
`items[].service_id`:

- `book_appointment_by_establishment.json`;
- `fit_in_appointment.json`;
- `reschedule_appointment_by_establishment.json`;
- `cancel_appointment_by_establishment.json`.

A chave é só acrescentada e não vaza nada. É o mesmo tipo do B4: o contrato não prova o que o
banco manda.

**Correção**: refazer e commitar as quatro. Frente: banco.

### 40P01 do `050`

Concordo com a F82. O `031_public_read` e o `050_platform_review` criam, com
`tests.create_user` (`001_helpers`), contas com os mesmos e-mails:

- `adm@horelia.test`;
- `cli@example.com`.

Cada arquivo grava numa transação que não termina até o fim. Rodando em paralelo, cada um
espera pelo e-mail que o outro gravou primeiro, em ordem contrária, e o Postgres derruba um com
40P01 (`users_email_partial_key`). É do arranjo dos testes, não do produto. Nesta rodada não
aconteceu. E-mails únicos por arquivo resolveriam, sem pressa.

### Veredito da reconferência

**Pode enviar.** B5 muda só as respostas de exemplo, não as migrations, e pode ir junto ou
logo depois.
