# Revisão de segurança do banco da spec 009 (F76)

**Alvo**: o que o ramo `feat/009-db-salon-catalog` (commit `cc8e41d`) muda em `supabase/` em
relação à `main`: as migrations `20261203120000` a `20261203120600`, os pgTAP 160 a 168, os
4 antigos mexidos (031, 060, 091/131, 116), seed, respostas de exemplo e os cenários de
concorrência 17 a 19.
**Data**: 03/12/2026. **Revisão independente**: nada foi corrigido, só achado e provado.
**Ambiente**: pilha local (Docker, imagens do `mirror.gcr.io`), `npx supabase db reset`.
Nenhum acesso à nuvem, nenhuma chave.

## O que rodou

| Verificação | Resultado |
|---|---|
| `npx supabase db start` (todas as migrations + seed) | ok |
| `npx supabase test db` | 74 arquivos, 2680 testes, **PASS** |
| `supabase/tests/concurrency/run.sh` | todos os cenários com um vencedor (17, 18 e 19 incluídos) |
| `npx supabase db lint --schema public,private --fail-on error` | sem erro |
| Ataques manuais com `psql` (`set local role authenticated` + `request.jwt.claims`) | abaixo |
| Lote `origin/fix/007-db-follow-ups` (`20261202140000`, `20261202140100`) aplicado antes por cima | sem conflito; o achado M1 continua |

Contas do seed usadas: Salão B = Studio Lírio (dona Lívia, gerente Renata, profissional
Paula); Salão A = Espaço Hortênsia (dona Helena; Paula também atende lá).

---

## Achados

### M1. Médio (anterior à 009, agravado por ela): fechamento do salão e reserva ao mesmo tempo deixam um horário confirmado num dia fechado

**Onde**: `public.add_establishment_closure` → `private.apply_closure` (spec 004) e o gatilho
adiado `private.refuse_closure_over_appointments` (spec 005); do outro lado,
`book_appointment` (com `lock_bookable_establishment` do lote `fix/007`, que pega o salão
`FOR SHARE`).

**Prova** (duas sessões, intercaladas de propósito; com o lote `fix/007` já aplicado):

```
S1 cliente: begin; book_appointment(Lírio, Corte, '2026-12-19T12:00Z', ...) → confirmed; pg_sleep(4); commit
S2 dona (1,5 s depois): begin; add_establishment_closure(Lírio, '2026-12-19', '2026-12-19'); commit  → aceito, sem esperar
depois:  status = confirmed, is_closed_day(...) = true      -- horário confirmado num dia fechado
         establishment_closures: 2026-12-19 gravado
```

Na ordem contrária (o fechamento espera e a reserva grava antes) a verificação adiada pega
e recusa com `agenda_conflict`. O furo é só quando a reserva ainda não fez commit no
instante do commit do fechamento: a reserva pega o salão `FOR SHARE`, mas o fechamento não
pega o salão em modo nenhum, então nada os põe em fila. O cenário 18 passa porque as duas
transações são curtas demais para cruzar; não prova a garantia.

**Risco**: a cliente recebe um horário confirmado num dia em que o salão avisou que está
fechado, e nada na agenda marca isso (`appointment_flags` não tem marca de dia fechado).

**Correção sugerida**: em `private.apply_closure` (e no fechamento de feriado, que remove
`establishment_holiday_openings` com o mesmo gatilho adiado), pegar o salão
`for update` antes de gravar (`perform 1 from public.establishments where id = ... for
update`). A reserva já segura `FOR SHARE` até o commit, então o fechamento passa a esperar e
a verificação adiada a enxerga. Acrescentar ao cenário 18 uma rodada com `pg_sleep` dentro
da reserva, como a prova acima. O fechamento de feriado segue o mesmo padrão, mas não foi
testado (o seed não tem feriado futuro em que o Lírio abre).

### M2. Médio: semana sem limite de tamanho faz `update_business_hours` com ajuste demorar segundos ou minutos

**Onde**: `public.update_business_hours(..., p_trim_schedules => true)` (M4), via
`private.week_rows` (sem limite de itens; checa sobreposição em O(n²)) chamado dentro de
`private.trim_schedules_to_hours` uma vez por profissional, mais `check_schedules_now`.
Também `preview_salon_change` com `kind = work_schedule | business_hours`.

**Prova** (dona do Lírio, faixas de 1 minuto sem sobreposição):

```
set_business_hours (spec 004), 2000 faixas             → 2,1 s (recusa normal)
update_business_hours(..., true), 500 faixas           → 6,3 s
update_business_hours(..., true), 2000 faixas          → passou de 120 s (cancelado pelo timeout)
preview_salon_change(work_schedule), 4000 faixas       → 4,3 s
```

Na nuvem o papel `authenticated` tem `statement_timeout = 8s`, então cada chamada para em
8 s, mas gasta esses 8 s de CPU do único banco (plano gratuito), segurando as linhas de
`business_hours` e `work_schedules` do salão.

**Risco**: uma conta de dona (qualquer salão em rascunho serve) consegue, chamando em
série, deixar o banco lento para todos os salões e clientes.

**Correção sugerida**: limitar a semana em `private.week_rows` e em
`private.apply_week_hours` (por exemplo, no máximo 4 faixas por dia e 28 no total, recusa
com um código próprio como `too_many_ranges`); calcular o corte uma vez só, não por
profissional; e limitar o tamanho das listas do `p_change` da prévia (`variants`, `addons`,
`service_ids`) e de `set_service_staff`/`reorder_staff_members` (por exemplo, 200 ids).

### B1. Baixo: a prévia de folga deixa a dona de um salão ver quando a profissional está ocupada em outro salão

**Onde**: `preview_salon_change`, `kind = time_off` (`blocking` vem de
`private.agenda_conflicts` sobre a agenda da pessoa, que inclui os outros salões).

**Prova** (Helena, dona da Hortênsia, sobre o cadastro da Paula na Hortênsia; a Paula tem
um horário no Lírio em 05/12 das 13h às 14h UTC):

```
time_off 13:10–13:20 → {"blocking": true,  "appointments": [], "appointments_count": 0}
time_off 15:10–15:20 → {"blocking": false, "appointments": [], ...}
```

Sem gravar nada e sem limite, dá para varrer a semana em fatias de 10 minutos e montar a
agenda da profissional no outro salão. Não sai nome de cliente nem de salão.

**Risco**: a concorrente fica sabendo quando a profissional que divide atende do lado de
lá. É o comportamento escrito em FR-047/PER-03 (a `create_time_off` da spec 005 já recusa
com `agenda_conflict`), mas a prévia o torna gratuito e repetível.

**Correção sugerida**: decisão do dono. Se for aceito, registrar em `decisions.md`; se não,
devolver `blocking` só para o próprio intervalo pedido no momento de gravar (sem prévia) ou
limitar a frequência da prévia por pessoa.

### B2. Baixo: a trava da importação pula a marca por um texto que o usuário pode escrever

**Onde**: `private.mark_salon_edit` não marca quando `horelia.audit_reason =
'catalog_import'`. Esse valor também vem de parâmetros livres:
`public.deactivate_membership(p_membership_id, p_reason)` (spec 001) e
`public.cancel_appointment_by_establishment(p_appointment_id, p_reason)` (spec 005) passam o
texto da dona para `private.set_audit_context(..., p_reason)`.

**Prova**: hoje nenhum desses dois caminhos grava numa tabela que tem a marca (gatilhos de
`memberships` e `appointments` conferidos), então **não há como pular a marca agora**. Mas a
dona consegue gravar `reason = 'catalog_import'` no `audit_log` com `actor_capacity =
owner`, e qualquer função futura que receba um motivo e mexa no catálogo abre o furo.

**Risco**: hoje, só um histórico enganoso; amanhã, uma edição do salão que a importação
apaga sem avisar.

**Correção sugerida**: um sinal próprio que só `admin_import_catalog` liga (por exemplo,
`horelia.catalog_import = 'on'`), ou recusar o motivo reservado em
`set_audit_context` quando quem chama não é admin.

### B3. Baixo (não provado): edição e importação ao mesmo tempo podem perder a marca

**Onde**: `mark_salon_edit` grava `last_edited_at = now()` (o início da transação da edição)
e não pega o salão; `catalog_imports_check_salon_edits` pega o salão `FOR UPDATE` e compara
com `max(catalog_imports.created_at)`.

**Raciocínio**: uma edição que começa antes da importação e faz commit depois não é vista
(sem trava em comum) e, depois do commit, fica com data anterior à da importação, então a
próxima importação também a considera "antes". A janela é a duração de uma chamada (ms).
Não rodei a intercalação.

**Correção sugerida**: no gatilho da marca, pegar o salão `for share` (a importação já pega
`for update`, então as duas entram em fila) e gravar `clock_timestamp()`.

### N1. Nota: alguns tipos errados voltam como erro cru do Postgres

`preview_salon_change` com `"all_day": "xx"` → `invalid input syntax for type boolean`
(22P02), em vez de `invalid_change`. Não vaza dado; o app recebe um erro genérico. Datas
infinitas, faixa invertida, JSON que não é objeto e uuid inválido já voltam
`invalid_change`.

### N2. Nota: depois da exclusão da conta, o perfil da profissional continua público até a dona agir

Provado com `delete_my_account()` da Paula: os dois cadastros ficam `active = true`, sem
`profile_id`, com nome e apresentação ("Atendo no Lírio e no Hortênsia.") e a foto, até a
dona desativar e chamar `erase_staff_member_data`. É a escolha 6B (o cadastro é do salão;
Horélia como operadora) e o resumo da exclusão avisa (`staff_profiles`), mas fica em
tensão com a regra 7.12 ("conta excluída não deixa rastro pessoal"). Sugestão: o dono
confirmar com o advogado (o item já é provisório em `CLAUDE.md`, seção 13).

### N3. Nota: dois ponteiros para a conta sobram depois da exclusão

`private.salon_catalog_edits.last_edited_by` e `public.appointment_flag_reviews.kept_by`
guardam o id do perfil (o perfil não é apagado, só anonimizado, então o `on delete set null`
nunca dispara). É pseudônimo e não tem conteúdo, mas não está em `private.erase_account`
nem na cópia dos dados. Sugestão: zerar os dois em `erase_account`.

### N4. Nota (anterior, spec 004): pela Data API a profissional lê a apresentação das colegas

`get_salon_team` esconde `bio` das colegas para a profissional, mas a política
`staff_members_select_team` deixa ela ler a tabela direto (`select bio from
staff_members` como Paula devolveu as três). A apresentação não é sensível; é só
incoerência entre a leitura nova e a tabela.

---

## Testado sem achado

1. **Tabelas novas**: `private.salon_catalog_edits` e `public.appointment_flag_reviews` com
   RLS ligada, nenhuma política e nenhum privilégio para `anon`, `authenticated` e
   `service_role` (`has_table_privilege` = false nos três). `staff_members.data_erased_at`
   sem `update` para `authenticated`; leitura só pela política de equipe já existente.
2. **Funções**: as 46 criadas ou recriadas são `SECURITY DEFINER` (exceto as auxiliares
   puras) com `search_path=""`; `private.*` sem `EXECUTE` para nenhum papel da API;
   `public.*` só para `authenticated` (anon e service_role revogados). Nomes qualificados.
3. **Isolamento entre salões**: como dona da Hortênsia, cada função nova com ids do Lírio
   (salão, serviço, profissional, agendamento) e com ids do Lírio dentro do próprio salão
   (`get_salon_services(A, serviço de B)`, `get_salon_team(A, profissional de B)`,
   `preview(A, serviço/profissional de B)`) → sempre `not_found`, igual a id inexistente;
   listas com id de outro salão → `staff_service_mismatch` ou `invalid_order`, sem gravar.
4. **Escalada de papel**: profissional e gerente recebem `forbidden` em
   `set_service_staff`, `reorder_staff_members`, `add_me_as_staff_member`,
   `erase_staff_member_data`, `update_business_hours` e na prévia de serviço; a profissional
   recebe `forbidden` em `list_flagged_appointments`, `keep_flagged_appointment`, na prévia
   de folga de outra pessoa e em `get_salon_schedule` de colega; a gerente pode a lista "Para
   decidir" e "Manter" (escolha P1-B). Admin e suporte: `forbidden` nas escritas.
5. **Dados pessoais**: `client_label` = nome da conta só para dona e gerência (o mesmo que a
   agenda da spec 005 mostra, Q7); profissional recebe "Cliente" até nos próprios
   horários. Motivo de folga só para dona, gerência e a própria. Mensagens de erro e
   `detail` sem dado pessoal (só ids, nomes de exibição da equipe e datas).
   `erase_staff_member_data` só em cadastro desativado, só a dona, histórico só com o id.
   `export_staff_data` e `staff_profiles` no resumo entram na cópia e no resumo da exclusão.
6. **Trava da importação**: `admin_import_catalog` sem `EXECUTE` para `authenticated`
   (`permission denied`) e nenhuma outra função a chama além de
   `admin_import_salon_catalog`; esta e `admin_get_import_state` recusam quem não é admin
   (`forbidden`); o único `insert` em `catalog_imports` é o da importação. Os GUCs
   `horelia.replace_salon_edits` e `horelia.released_tally` só são ligados por funções do
   admin, e a Data API não deixa o cliente mudar GUC. A exclusão da conta de uma
   profissional não cria marca (as filiações são desativadas antes de soltar o cadastro).
7. **Entradas**: `add_me_as_staff_member` ignora `profile_id`, `establishment_id`,
   `data_erased_at` e `import_key` vindos no JSON; textos longos recusados
   (`text_too_long`); ids repetidos ou nulos recusados; datas infinitas, faixa invertida,
   JSON que não é objeto → `invalid_change`/`invalid_time_range`. Nenhum `EXECUTE format`
   nas migrations novas.
8. **Corridas**: cenários 17 (ativações), 18 (fechamento e folga × reserva) e 19 (corte ×
   reserva) passaram; folga × reserva é garantida pelo `EXCLUDE` de `agenda_blocks`; a
   prévia não grava e a confirmação refaz tudo.
9. **Os 4 pgTAP antigos mexidos**: 031 só deixa de completar salões encerrados no preparo
   (o seed novo tem um); 060 só filtra o salão do próprio teste; 091 e 131 ganham a chave
   `staff_profiles`; 116 passa a importar pela função nova e ganha a prova de que a antiga
   não é chamável. Nenhuma prova foi retirada ou afrouxada.
10. **Exclusão de conta**: `delete_my_account` da profissional solta os dois cadastros
    (`profile_id` nulo), desativa as filiações dos salões abertos, e nenhuma escrita nova
    devolve acesso a conta excluída (`add_me_as_staff_member` exige filiação ativa, que some
    na exclusão).
11. **Ordem com `fix/007-db-follow-ups`**: as duas migrations aplicadas antes não recriam
    nenhuma função que a 009 recria (e vice-versa); suíte e lint seguem limpos.

## Não testado

- Fechamento de feriado × reserva (mesmo padrão do M1; sem feriado futuro aberto no seed).
- B3 (edição × importação) em intercalação real.
- Storage: se a dona consegue apagar os arquivos devolvidos por `erase_staff_member_data`
  (políticas do bucket são da spec 004, fora deste diff).
- Comportamento atrás do PostgREST (as chamadas foram por `psql` com o mesmo papel e JWT).

## Veredito

**Pode enviar depois de corrigir M2** (limite de tamanho da semana e das listas); M1 é
anterior à 009, mas deve entrar no mesmo lote ou no seguinte, porque a 009 põe o fechamento
na mão da dona pelo Negócios.

---

## Segunda rodada (03/12/2026, ramo `feat/009-db-salon-catalog` em `dd06be62`)

Conferidos só os seis commits da correção (`8f596c2` M2, `0a2c047` B2, `b21423c` B3,
`b67fe5c` M1, `c888daf` N1, `dd06be6` N3) e o que eles tocam, numa cópia limpa do ramo
(`db reset` do zero).

### O que rodou

| Verificação | Só o ramo | Com o lote `fix/007-db-follow-ups` por baixo |
|---|---|---|
| `npx supabase db reset` | ok | ok |
| `npx supabase test db` | 75 arquivos, 2698 testes, PASS | 77 arquivos, 2774 testes, PASS |
| `npx supabase db lint --schema public,private --fail-on error` | sem erro | sem erro |
| `supabase/tests/concurrency/run.sh` | (não rodado sozinho) | 2 vezes, 119 checagens cada, nenhuma falha, nenhum SKIP (cenários 16 a 21 incluídos) |

Com o lote por baixo, entraram as duas migrations, os pgTAP 136 e 160 dele e o cenário 16
(com a lista de limpeza ajustada só na cópia local).

### Cada achado, de novo

- **M1, fechado.** As mesmas duas sessões, com o lote fix/007:
  - reserva aberta e fechamento no meio: o fechamento **esperou** o commit da reserva e
    foi recusado com `agenda_conflict`; nenhum dia fechado ficou gravado;
  - fechamento aberto e reserva no meio: a reserva esperou e foi recusada com
    `slot_unavailable`; o fechamento ficou gravado.

  `apply_closure` e `set_holiday_opening` são iguais aos da spec 004, mais a trava
  (comparei os corpos). Feriado × reserva entra no cenário 20, que rodou sem SKIP.
- **M2, fechado.** `update_business_hours(trim)` com 500 e 2000 faixas,
  `set_business_hours` com 4000 e a prévia (`work_schedule` e `business_hours`) com 4000:
  todos recusados em 4 a 11 ms (`too_many_items`/`invalid_change`). Uma semana de 28 faixas
  com corte passa em 33 ms. Listas de 5000 ids: `set_service_staff` → `too_many_items`,
  `reorder_staff_members` → `invalid_order`, `staff_services` na prévia → `invalid_change`.
  `save_service` com 3000 opções já recusava (`too_many_items`, da 004). As 5 funções da 004
  recriadas só ganharam o limite (comparei os corpos).
- **B2, fechado.** A marca agora olha `horelia.catalog_import`, e só
  `admin_import_salon_catalog` liga esse sinal (procurei em todo `prosrc`). Por fora,
  `authenticated` tem `EXECUTE` em `pg_catalog.set_config`, mas a API só expõe as funções de
  `public` e `graphql_public` (`config.toml`), e nenhuma função exposta repassa nome ou valor
  de GUC vindo de quem chama. O motivo livre (`p_reason`) não pula mais a marca.
- **B3, fechado no desenho.** A marca pega o salão `for share` e grava `clock_timestamp()`;
  o cenário 21 passou. Não refiz a intercalação à mão.
- **N1, fechado.** `"all_day": "xx"` e `"all_day": {"a":1}` → `invalid_change`.
- **N3, fechado.** `private.forget_salon_pointers_of_profile`: dono `postgres`,
  `SECURITY DEFINER`, `search_path=""`, sem `EXECUTE` para os papéis da API; só dispara
  quando `deleted_at` passa de nulo a preenchido. Prova com a gerente do Lírio, que tinha
  "Manter" e marca de edição, num salão **encerrado** depois: `delete_my_account` passou, as
  duas linhas ficaram e só `kept_by` e `last_edited_by` viraram nulos.

### As correções abriram algo?

- **Travas e deadlock.** A reserva pega o salão `FOR SHARE` primeiro; o fechamento pega
  `FOR UPDATE` primeiro; a marca pega `FOR SHARE` depois das linhas que a edição grava.
  Procurei uma chamada que pegue o salão `FOR SHARE` pela marca e depois precise de
  `FOR UPDATE` (a troca de trava que dá deadlock entre duas pessoas):
  - `save_staff_member`, `set_staff_member_active` e `add_me_as_staff_member` não fazem isso:
    o limite da equipe trava antes da marca, no mesmo comando;
  - `add_photo` (pelo app) também não: o limite de fotos trava antes da marca.
  - Só o caminho de substituir foto por código da importação faz, e a importação não marca.

  A importação trava o salão logo na primeira escrita (`update public.establishments`),
  então a reserva espera por ela em vez de formar um ciclo. O único 40P01 previsto é o que
  a F68 declarou: edição da dona e importação do admin na mesma linha, com uma das duas
  voltando sem nada pela metade. Um ciclo de três (reserva, fechamento e desativação da
  mesma profissional no mesmo milissegundo) não consegui montar com as funções reais. Se
  acontecer, uma delas volta 40P01 e pode repetir: **nota**, sem correção pedida.
- **GUC**: ver B2. **Gatilho de N3**: ver acima, não apaga nada além dos dois ponteiros.
- **Migrations da 009 editadas** (120100 a 120600) em vez de migration nova: certo só
  porque elas ainda não foram aplicadas na nuvem. A 120700 é nova.

### Ficou aberto

- **B1** (prévia de folga mostra quando a profissional compartilhada está ocupada no outro
  salão): sem mudança, depende de decisão do dono.
- **N2** (perfil da profissional público depois da exclusão da conta, escolha 6B): advogado.
- **N4** (pela Data API a profissional lê a apresentação das colegas; spec 004): sem mudança.
- Não testado nesta rodada: a intercalação manual de B3, políticas do Storage, chamadas
  pelo PostgREST.

### Complemento: `6e5d14f` (`cancel_time_off` encerra só o restante de uma folga em curso)

Migration nova `20261203120800_cut_started_time_off.sql`, que recria `public.cancel_time_off`
da spec 004.

| Verificação | Ramo em `6e5d14f` | Com o lote fix/007 por baixo |
|---|---|---|
| `db reset` + `test db` | 76 arquivos, 2712 testes, PASS | 78 arquivos, 2788 testes, PASS |
| `db lint` | sem erro | sem erro |
| disputa | (não rodada sozinha) | 2 vezes, 119 checagens cada, nenhuma falha, nenhum SKIP |

- **Corpo**: é o da 004 mais o corte. Quem pode cancelar continua decidido por
  `private.acting_time_off_staff`, que não mudou. A linha é travada (`for update`) antes de
  decidir. `SECURITY DEFINER`, `search_path=""`, `EXECUTE` só para `authenticated`. O
  `revoke` de `public` e `service_role` só aperta o que existia.
- **Papéis**: uma folga em curso da Ana (Lírio), com motivo `MOTIVO-SECRETO`, cancelada por
  cada pessoa:
  - colega profissional, dona de outro salão, admin e conta sem vínculo → `forbidden`;
  - gerente → passou;
  - a própria profissional (Paula, na folga dela) → passou;
  - suporte segue o mesmo caminho do admin (`has_role` falso), não testado à parte.
- **Agenda**: depois do cancelamento pela dona,
  - a folga termina em `now()`, com `all_day = false`;
  - o bloco espelho ficou `[início, agora)` e nenhum bloco de folga da Ana ficou ativo dali
    para a frente;
  - um bloco novo no trecho liberado entra;
  - no trecho já vivido continua impossível marcar (`block_in_past`, e o pedaço vivido segue
    ocupado).

  Chamar de novo não faz nada (a folga já terminou); uma folga já passada não muda.
- **Auditoria**: uma linha `time_off.cut` só com `{"ends_at": antigo}` e
  `{"ends_at": novo}`, `actor_capacity = owner`, motivo vazio. Nenhuma linha do `audit_log`
  contém o motivo da folga, e `staff_time_off` não tem gatilho de auditoria que o copie.
- **Teste 108**: só as datas mudaram, de 01/12/2026 (que já passou e agora cairia no novo
  "folga terminada não muda") para 03/12/2030. As asserções são as mesmas; não enfraqueceu.
- **Nota anterior, sem mudança**: para id de folga de outro salão, `cancel_time_off` responde
  `forbidden`; para id inexistente, `not_found`. Isso mostra que o id existe, mas não diz de
  qual salão nem de quem é (vem de `acting_time_off_staff`, spec 004; o id é aleatório).

### Veredito final

**Pode enviar** (inclui `6e5d14f`; B1 e N2 são decisões do dono e não bloqueiam o banco).
