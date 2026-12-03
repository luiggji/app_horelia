# Contrato: RLS, GRANT, helpers e autorização do tempo real

O que cada tabela desta spec libera, para quem e por qual regra. Toda tabela nasce com
`ENABLE ROW LEVEL SECURITY`, as políticas e os `GRANT` na **mesma migration** (`CLAUDE.md`,
seção 7, regra 2). Convenções da spec 001 ([001 policies](../../001-tenancy/contracts/policies.md)):

- "a própria pessoa" = `(select auth.uid())`;
- "dona e gerência do salão" =
  `establishment_id in (select private.establishment_ids_for('{owner,manager}'))`;
- "profissional dela" = `staff_member_id in (select private.my_staff_member_ids())`;
- nenhuma tabela tem `insert`, `update` nem `delete` para `anon` ou `authenticated`:
  escrever é só pelas funções (`CLAUDE.md`, seção 7, regra 3);
- nenhum `GRANT` para `anon` em tabela; nenhuma política para admin ou suporte nas tabelas
  da agenda nesta spec (research R11).

## Helpers novos (schema `private`)

`stable`, `security definer`, `set search_path = ''`. `EXECUTE` só para `authenticated`
(os usados em políticas); os outros sem `EXECUTE` para a API.

| Função | Devolve | Usada por |
|---|---|---|
| `private.my_staff_member_ids()` | os registros ativos de `staff_members` (004) ligados à conta de quem chama, em salões onde o vínculo está ativo. Já criado pela 004 (migration C5, `add_staff_members`) e reaproveitado aqui, sem criar de novo (achado F2) | políticas |
| `private.my_appointment_ids_as_staff()` | os agendamentos com um serviço atendido por uma profissional dela | políticas |
| `private.my_client_ids_as_staff()` | as fichas de clientes com um serviço atendido por uma profissional dela | política de `clients` |
| `private.can_listen_topic(p_topic text)` | se quem chama pode ouvir o tópico do Realtime | política de `realtime.messages` |
| `private.agenda_owner_of(p_staff_member_id uuid)` | `coalesce(profile_id, id)` | triggers |
| `private.assert_staff_action(p_appointment_id uuid, p_roles membership_role[])` | recusa com `forbidden` quem não é dona, gerência ou profissional do horário | funções do salão |

## Tabela por tabela

### `establishment_booking_rules`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `booking_rules_select_team` | `authenticated` | `select` | equipe do salão, qualquer papel |

`GRANT`: `select` para `authenticated`. Escrita só por `update_booking_rules`. A leitura
pública dos combinados (prazo e tolerância) vem pelas funções de leitura da 004
recriadas por esta spec (research R19). Guarda de salão encerrado.

### `agenda_blocks`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `agenda_blocks_select_managers` | `authenticated` | `select` | dona e gerência do salão |
| `agenda_blocks_select_own_staff` | `authenticated` | `select` | profissional dela |

`GRANT`: `select` para `authenticated`. Nenhuma política lê bloco de **outro** salão,
nem da mesma profissional: o "ocupado em outro lugar" só sai por `get_salon_agenda`, sem
detalhe (FR-028). Cliente e visitante não leem blocos: os horários livres vêm das funções.

### `clients`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `clients_select_managers` | `authenticated` | `select` | dona e gerência do salão |
| `clients_select_staff` | `authenticated` | `select` | `id in (select private.my_client_ids_as_staff())` |

`GRANT`: `select` para `authenticated`. A cliente não lê a ficha (ela é do salão); o
nome e o WhatsApp só saem pelas funções do salão (research R10).

### `appointments`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `appointments_select_own` | `authenticated` | `select` | `client_profile_id` é a própria pessoa |
| `appointments_select_managers` | `authenticated` | `select` | dona e gerência do salão |
| `appointments_select_staff` | `authenticated` | `select` | `id in (select private.my_appointment_ids_as_staff())` |

`GRANT`: `select` para `authenticated`; **nenhum** `insert` nem `update` (regra 3). O
motivo interno do salão não está nesta tabela (research R8).

### `appointment_items`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `appointment_items_select_own` | `authenticated` | `select` | o agendamento é da própria pessoa |
| `appointment_items_select_managers` | `authenticated` | `select` | dona e gerência do salão |
| `appointment_items_select_staff` | `authenticated` | `select` | profissional dela |

`GRANT`: `select` para `authenticated`.

### `waitlist_entries`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `waitlist_entries_select_own` | `authenticated` | `select` | `client_profile_id` é a própria pessoa |

`GRANT`: `select` para `authenticated`. O salão não vê a lista nesta spec (Fora do
escopo).

### `profile_notification_preferences`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `notification_preferences_select_own` | `authenticated` | `select` | `profile_id` é a própria pessoa |

`GRANT`: `select` para `authenticated`. Escrita por `save_notification_preferences`.
Sem `establishment_id` (é da conta, como `profiles`): o teste prova que uma conta não lê a
de outra.

### `notifications`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `notifications_select_own` | `authenticated` | `select` | `audience = 'client'`, `recipient_profile_id` é a própria pessoa e `status = 'delivered'` |

`GRANT`: `select` para `authenticated`. Os avisos para o salão não têm leitura pela API
(só e-mail). Marcar como lido por função.

### `notification_deliveries`

Sem política para `authenticated` nem `anon`, e sem `GRANT` para eles. A `service_role`
não lê a tabela direto: só por `claim_notification_deliveries` e
`finish_notification_delivery` (`GRANT EXECUTE` só para `service_role`). O teste de
isolamento prova que nenhuma conta lê nada.

### `private.notification_channels`

RLS ligada sem política (padrão das tabelas do `private` da spec 003). Lida pelas funções.

## Funções: quem executa

| Grupo | `anon` | `authenticated` | `service_role` |
|---|---|---|---|
| horários livres (`get_availability_month`, `get_available_slots`, `get_nearest_slots`) | sim | sim | não |
| demais funções da cliente e do salão | não | sim | não |
| `claim_notification_deliveries`, `finish_notification_delivery` | não | não | sim |
| `private.*` | não | só os helpers das políticas | não |

As guardas de `000_foundation` ganham: as três de horários livres na lista curta do `anon`;
as duas de envio na lista da `service_role`; `search_path` vazio em todas.

## Autorização do tempo real (`realtime.messages`)

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `agenda_topics_select` | `authenticated` | `select` | `(select private.can_listen_topic((select realtime.topic())))` |

Nenhuma política de `insert`: só os triggers do banco transmitem. `can_listen_topic`:

| Tópico | Quem ouve |
|---|---|
| `client:<profile_id>` | a própria conta, se não estiver excluída |
| `agenda:<establishment_id>` | dona e gerência daquele salão, com vínculo ativo |
| `agenda:<establishment_id>:<staff_member_id>` | dona e gerência daquele salão, e a pessoa ligada àquela profissional, com vínculo ativo |

Qualquer outro formato: recusado. O projeto desliga "Allow public access" do Realtime
(lista do dono), para nenhum canal público funcionar.

## O que os testes de isolamento provam (seções novas de `070_isolation`)

Com Salão A e Salão B, uma pessoa de cada papel em cada um, duas clientes e a Ana com
login nos dois:

| Quem | Tenta | Esperado |
|---|---|---|
| dona, gerência, profissional do A | ler regras, blocos, fichas, agendamentos, serviços do agendamento do B | zero linhas |
| dona do A | chamar qualquer função do salão com um id do B | `forbidden` |
| profissional do A | ler blocos e agendamentos de uma colega do A | zero linhas |
| profissional do A | `get_salon_agenda` com a profissional de uma colega | `forbidden` |
| a Ana, no A | ver o compromisso dela no B | só `busy_elsewhere`, sem detalhe |
| cliente 1 | ler agendamento, entrada, aviso ou preferência da cliente 2; abrir pelo id | zero linhas; `not_found` nas funções |
| convidada (`anon`) | ler qualquer tabela desta spec | erro de permissão |
| qualquer conta | ler `notification_deliveries` | erro de permissão |
| qualquer conta | `insert`, `update` ou `delete` direto em qualquer tabela desta spec | erro de permissão |
| pessoa com vínculo desativado no A | ler ou agir no A | como quem não tem vínculo |
| qualquer conta | ouvir `agenda:<B>` sendo do A, ou `client:<outra>` | recusado (teste de `can_listen_topic` e da política) |
| conta excluída | ouvir o próprio `client:` | recusado |
