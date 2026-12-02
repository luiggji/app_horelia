# Revisão da correção dos horários que ignoravam bloqueios e folgas (spec 005)

Revisão independente, feita em 02/12/2026, do commit `6baf8ff` da branch
`fix/005-slots-respect-blocks` (a `main` mais um commit): a migration
`20261201130000_fix_slots_ignoring_blocks_without_appointment.sql` e o teste pgTAP
`133_slots_respect_blocks.test.sql`. Tudo rodou na pilha local (Docker, imagens do Docker
Hub), com um banco montado da `main` e outro desta branch. Nada foi aplicado na nuvem e
nenhum arquivo de `supabase/` foi mudado. Esta revisão não corrige nada: cada achado traz a
correção proposta.

## Veredito

**Pode enviar.** A migration só troca o predicado, não muda dono, permissões nem plano, e
os horários bloqueados deixam de aparecer em todas as leituras. Os dois achados médios
(bloqueios e folgas que continuam valendo depois que o salão fecha ou que a profissional é
desativada) **já existiam antes**: a correção só faz o horário sumir da lista em vez de ser
oferecido e recusado na confirmação. Eles pedem uma migration à parte, sem segurar esta.

## Achados (do mais grave ao menos grave)

| # | Severidade | O que | Bloqueia o envio? |
|---|---|---|---|
| 1 | Médio | salão encerrado deixa bloqueios e folgas futuros ativos, e ninguém consegue liberá-los: escondem os horários da mesma profissional (mesma conta) em outro salão | não (já existia) |
| 2 | Médio | folga ou bloqueio de um registro desativado continua escondendo os horários da mesma conta em outro salão | não (já existia) |
| 3 | Baixo | testes que faltam no 133 (lista abaixo) | não |
| 4 | Nota | dois testes do 133 não pegam a falha antiga (passam com a função antiga) | não |

### 1. Médio: salão encerrado deixa bloqueios e folgas ativos para sempre

- **Onde:** `supabase/migrations/20261126121100_add_account_and_closing_effects.sql`,
  linhas 124 a 164 (`private.settle_agenda_before_closing`): cancela e fecha agendamentos,
  tira a lista de espera e os avisos, mas não toca nos `agenda_blocks` de tipo `block` e
  `time_off`. Depois do encerramento, `private.guard_establishment_open`
  (`20261123191807…`, linhas 316 a 331) recusa qualquer `update` nesses blocos com
  `establishment_closed`, então nem a dona consegue liberar.
- **O que está errado:** o dono da agenda é a conta (research R1). Uma profissional com
  login nos salões A e B, quando B fecha, continua com os bloqueios e folgas futuros de B
  ativos, e eles escondem os horários dela em A. O FR-003 fala de compromisso "em qualquer
  salão em que ela atende"; num salão encerrado ela não atende mais.
- **Prova (sonda `900_probe`, na branch):** Ana ligada à mesma conta em A e B; em B, uma
  folga de 9h às 12h e um bloqueio de 13h às 18h no dia D+2; `close_establishment(B)`.
  Resultado: os 3 blocos futuros de B continuam `active`; `compute_slots` de Ana em A no
  dia D+2 devolve `{}` (com a função antiga devolvia os 14 horários);
  `release_agenda_block` pela dona de B levanta erro.
- **Por que não bloqueia:** com a função antiga o horário aparecia, mas
  `book_appointment` em A às 10h de D+2 já era recusado com `slot_unavailable` (a exclusão
  `agenda_blocks_no_overlap` por conta). Sonda `902`, rodada com o corpo antigo recolocado
  no banco local: passou. A correção troca "oferece e recusa" por "não oferece", o que é
  mais honesto, mas não cria a perda.
- **Correção proposta:** numa migration nova, em `settle_agenda_before_closing`, desativar
  (`active = false, released_at = now()`) os `block` e `time_off` de B que ainda não
  terminaram, antes de o status virar `closed`. Para salões já encerrados, a mesma
  migration desativa os que sobraram (com a marca de limpeza que o guard já aceita, como
  `horelia.erasure`). Avaliar também o salão suspenso (hoje continua valendo, o que parece
  certo por ser temporário).
- **Teste que deveria existir:** em 131, profissional com a mesma conta em A e B, folga e
  bloqueio futuros em B, `close_establishment(B)`: os blocos ficam inativos e os horários
  dela em A voltam.

### 2. Médio: registro desativado continua ocupando a agenda da conta

- **Onde:** `staff_members.active = false` (`20261124190400_add_staff_members.sql`) não
  dispara nada em `agenda_blocks`; a Q5 da spec só fala dos agendamentos marcados. As
  folgas e bloqueios futuros desse registro seguem ativos com o mesmo `agenda_owner_id`.
- **Prova (sonda `900_probe`, P4):** Ana ligada à mesma conta em A e C; folga de 9h às 18h
  em C no dia D+3; `update staff_members set active = false` no registro de C.
  `compute_slots` de Ana em A no dia D+3 devolve `{}`.
- **Por que não bloqueia:** o mesmo do achado 1 (a exclusão já recusava a reserva).
- **Correção proposta:** o dono decidir a regra. Proposta: ao desativar um registro,
  desativar os `block` e `time_off` futuros dele (os agendamentos seguem a Q5); ou, se a
  folga deve continuar valendo, deixar isso escrito na spec. Uma alternativa só de
  leitura seria filtrar, em `compute_slots`, os blocos sem agendamento cujo registro está
  inativo ou cujo salão está encerrado, mas isso deixaria a exclusão recusando a reserva,
  ou seja, horário oferecido e recusado de novo. Melhor corrigir o dado.
- **Teste que deveria existir:** desativar um registro com folga futura e conferir os
  horários da mesma conta no outro salão.

### 3. Baixo: testes que faltam no 133

O 133 cobre bem o caso principal. Faltam, e eu sondei cada um (todos passam na branch):

- **Oferta da lista de espera** (`private.offer_waitlist_entry`): dia inteiro bloqueado,
  entrada da lista com aquela profissional. Na branch, nenhum aviso `waitlist_opening` e a
  oferta devolve `null`; depois de liberar o bloqueio, a oferta sai. **Com a função antiga
  a cliente recebia o aviso de vaga num dia bloqueado** (sonda P2: 1 aviso). É o caso mais
  visível para a cliente e merece teste próprio.
- **Bloqueio no salão B numa profissional cuja conta também atende em A** (FR-003, FR-028):
  bloqueio de 14h às 15h feito pela dona de B esconde 13h30 e 14h de Ana em A, inclusive
  em `get_available_slots` como visitante; Juliana em A e em B não muda (sonda P1). Com a
  função antiga falhava.
- **Folga apagada devolve o dia** (`deleted_at` na folga): os 14 horários voltam (sonda
  P5). Bloqueio liberado também devolve (P2).
- **"Sem preferência" na hora de marcar**: `book_appointment` às 14h com Ana bloqueada
  marca com Juliana (sonda P6). O 133 só confere as opções, não a reserva.
- **Remarcar para dentro de um bloqueio** é recusado com `slot_unavailable`, e para um
  horário livre funciona (sonda P7). O 133 confere só a lista de horários da remarcação.
- **Mês da remarcação** (`get_reschedule_month`) com bloqueio: não testado em nenhum
  arquivo com bloqueio sem agendamento.

### 4. Nota: dois testes do 133 passam com a função antiga

- O teste 8 (`book_appointment` às 14h dentro do bloqueio dá `slot_unavailable`) passa na
  `main`, porque a exclusão já recusava. Vale como regressão, mas não prova a correção.
- O teste 31 procura o texto do predicado em `pg_get_functiondef`. É frágil (uma
  reescrita equivalente quebra o teste) e já está coberto pelos testes de comportamento.
  Pode sair.

## O que conferi e está certo

### 1. Corpo, assinatura e permissões

- Extraí `pg_get_functiondef('private.compute_slots')` do banco da `main` e do banco da
  branch: o `diff -w` mostra **uma linha só**, o predicado (linha 107 da migration nova).
  Os comentários do corpo são os mesmos.
- Iguais nos dois bancos: dono `postgres`, ACL `{postgres=X/postgres}`, `STABLE`,
  `SECURITY DEFINER`, `search_path=""`, argumentos, tipo de retorno, `PARALLEL UNSAFE`,
  custo 100, linhas 1000, não estrita. `has_function_privilege`: `anon`, `authenticated`
  e `service_role` sem `EXECUTE`, `postgres` com. Não havia `comment on function` antes
  nem depois.

### 2. Migrations

- `git diff --name-status origin/main...HEAD`: só dois arquivos novos (`A`); nenhuma
  migration existente foi editada ou renomeada.
- `20261201130000` fica depois de `20261201120300` (última da `main`) e antes de qualquer
  `20261202…`.

### 3. O predicado faz o que a spec pede, e só isso

- Consulta normal (`p_ignore_appointment_id` nulo): todo bloco ativo que cruza o horário
  esconde o horário. Remarcação: só os blocos do agendamento que está sendo movido são
  ignorados (133, testes 26 a 28; sonda P7).
- Linhas sem agendamento em `agenda_blocks`: só os tipos `block` e `time_off` (o enum tem
  `appointment`, `buffer`, `time_off`, `block`; `appointment` e `buffer` exigem
  `appointment_id` por constraint). Não há "reserva temporária" (hold) nem outro tipo.
  Bloqueio liberado e folga apagada viram `active = false`, e a função já filtra
  `ab.active`. Agendamento cancelado libera seus blocos (`release_appointment_blocks`).
  O único risco de esconder horário de verdade livre são os achados 1 e 2.

### 4. Todas as leituras que oferecem horário

- Todas passam por `private.compute_slots` (grep em todas as migrations): dia
  (`get_available_slots`), mês (`availability_month` / `day_levels`), mais próximos
  (`nearest_slots`), primeiro livre (`first_free_slot`, que alimenta
  `next_free_slot_for_staff` e `next_free_slot_for_establishment` nos cartões e perfis),
  "Horário hoje" (`has_free_slot_on`), conferência de `book_appointment` e de
  `reschedule_appointment`, horários e mês da remarcação, e oferta da lista de espera.
  Nenhuma outra função repete o predicado com o mesmo defeito (`grep "is distinct from
  p_"`: os outros dois casos comparam ids que nunca são nulos do lado da tabela).
- Isolamento: bloqueio de outra profissional ou de outro salão não muda nada (133 e sonda
  P1, Juliana em A e em B). Bloqueio em B de uma conta que também atende em A esconde o
  horário em A, como pedem o FR-003 e o R1.

### 5. Testes

- O 133 contra o banco da `main`: **18 de 31 falham** (2, 4, 5, 7, 10 a 14, 16 a 19, 21 a
  23, 26 e 31). Na branch: 31 de 31 passam.
- Suíte inteira na branch: `npx supabase test db`, 53 arquivos, 1.841 testes, todos
  passam. `npx supabase db lint --schema public,private --fail-on error`: nenhum erro.
  `supabase/tests/concurrency/run.sh`: cada cenário com exatamente um vencedor.
- Fuso: o 133 passa com o fuso do banco forçado para `Pacific/Kiritimati` e para
  `Pacific/Pago_Pago` (conferi com um teste à parte que a sessão do `pg_prove` pegou o
  fuso). Os dias são montados no fuso do salão (`now() at time zone 'America/Sao_Paulo'`
  e `tests.at`), nunca com `current_date`.
- Hora do dia: o dia base fica de 14 a 20 dias à frente e o mais distante usado é o dia
  base + 14 (até 34 dias), dentro do horizonte padrão de 60; a antecedência de 30 minutos
  e o `block_in_past` não chegam perto. Não depende da hora em que roda.
- Respostas de exemplo do contrato (`supabase/tests/fixtures/generate.sh`): regeneradas na
  branch, as de horários (`get_available_slots`, `get_availability_month`,
  `get_nearest_slots`) não mudam; as outras mudam só ids, datas e ordem, como em qualquer
  dia. Desfiz a regeneração (nada mudou no repositório).

### 6. Desempenho

- Com `auto_explain` numa chamada de um mês inteiro, "sem preferência", duas profissionais
  e 234 bloqueios: o plano é o mesmo antes e depois. A busca dos bloqueios usa o índice
  `agenda_blocks_no_overlap` com `agenda_owner_id = st.owner AND period && …` na condição
  do índice; o predicado novo entra só como `Filter: (($6 IS NULL) OR (appointment_id IS
  DISTINCT FROM $6))`. Tempo: 51 a 54 ms com a função antiga, 52 a 59 ms com a nova
  (3 execuções de cada), ou seja, ruído. Com o parâmetro nulo, o filtro é decidido sem
  ler a coluna.

## O que não consegui verificar

- **Hora do dia de verdade:** não rodei o 133 com o relógio do banco adiantado (não há
  como falsear `now()` na pilha local sem trocar a imagem); a independência da hora foi
  conferida lendo o teste (ponto 5).
- **Banco da nuvem:** não comparei o ACL nem o corpo com o projeto da nuvem (regra do
  projeto). Comparei com um banco montado da `main`, que tem as mesmas migrations
  aplicadas.
- **Apps:** não rodei os testes Flutter nem o E2E. A correção não muda o formato de
  nenhuma resposta, só quais horários vêm.
- As sondas (`900_probe`, `901_probe`, `902`) ficaram fora do repositório, no rascunho da
  sessão; o que cada uma faz está descrito nos achados para virar teste.
