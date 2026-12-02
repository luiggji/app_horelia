# Research: marcar pelo salão e ficha da cliente

Decisões técnicas do plano, cada uma com o porquê e o que foi descartado. As decisões de
produto estão na spec (as 8 escolhas, respondidas em 02/12/2026 com a opção A); as três
lacunas que só o dono pode fechar estão em
[`checklists/escolhas-do-plano.md`](checklists/escolhas-do-plano.md) (P1 a P3), e o plano
segue a recomendação de cada uma até a resposta.

Notação: "M1" a "M9" são as migrations desta spec, na ordem de
[plan.md](plan.md#ordem-das-migrations); "005 M3" é a migration 3 da spec 005.

## R1. Cliente sem conta: a mesma tabela `clients`, com a conta opcional

- **Decision**: `public.clients.profile_id` passa a aceitar nulo (M2). A ficha sem conta guarda
  `full_name` e `phone_e164` na própria linha; a ficha com conta continua sem nome e sem
  celular (vêm da conta, como na 005, R10). Uma restrição `clients_kind` obriga um dos dois
  formatos, e o índice único parcial `clients_unlinked_phone_key (establishment_id,
  phone_e164) where profile_id is null and phone_e164 is not null` impede duas fichas sem
  conta com o mesmo celular no salão (escolha 2). Em `appointments`, `client_profile_id` também
  passa a aceitar nulo: é a cópia da conta da ficha, e um gatilho novo
  (`appointments_match_client`) garante que é sempre igual a `clients.profile_id` da ficha do
  agendamento.
- **Rationale**: é a menor mudança segura. Todas as leituras da cliente (`list_my_appointments`,
  `get_my_appointment`, cancelar, remarcar, lista de espera, avaliações) já filtram por
  `client_profile_id = auth.uid()`; com nulo, elas simplesmente não acham nada, que é o certo.
  O que quebra com nulo é finito e está listado em [R3](#r3-tudo-o-que-lê-a-conta-da-cliente-e-o-que-muda);
  cada peça ganha um teste. Migration aplicada não se edita (`CLAUDE.md`, 7.7): tudo entra
  por `alter` e `create or replace` em migrations novas.
- **Alternatives considered**: uma "conta fantasma" em `profiles` para cada ficha sem conta
  (`profiles.id` é a chave de `auth.users`: criaria usuários de mentira, entraria na exclusão,
  na cópia dos dados e na contagem de contas); uma tabela separada `walk_in_clients` com
  `appointments.walk_in_client_id` (dois caminhos em cada leitura do salão e uma junção com
  duas tabelas, para o mesmo conceito da spec, "ficha da cliente no salão"); tirar
  `client_profile_id` de `appointments` e ler sempre pela ficha (mexeria em todas as funções
  da cliente das specs 005 e 007, e nas políticas de `select`).

## R2. A origem, quem marcou, o encaixe e o recado interno ficam no agendamento

- **Decision**: `appointment_source` ganha `establishment` (M1, sozinha, porque um valor novo
  de enum não pode ser usado na mesma transação). `appointments` ganha `booked_by uuid`
  (a conta de quem marcou pelo salão, sem chave estrangeira, como `audit_log.actor_id`),
  `fit_in boolean` (marcado como encaixe) e `staff_note text` (o recado interno, até 300
  caracteres, o mesmo limite do recado da cliente, FR-004). A restrição
  `appointments_source_shape` exige: origem `app` com `client_profile_id` e sem `booked_by`;
  origem `establishment` com `booked_by`. O papel de quem marcou fica no histórico
  (`audit_log.actor_capacity`), que já guarda isso para toda ação.
- **Rationale**: FR-003 pede origem e quem marcou; a agenda e o detalhe mostram "pelo salão" e
  o encaixe sem consultar o histórico. O recado interno é separado do recado da cliente
  (premissa da spec), porque o da cliente vai para ela e pode ter dado de saúde dito por ela.
- **Alternatives considered**: guardar o papel numa coluna (duplicaria o histórico); uma marca
  "fora da jornada" gravada (ver [R7](#r7-fora-da-jornada-é-uma-marca-calculada-não-gravada));
  reaproveitar `note` para o recado do salão (misturaria quem escreveu e para quem vai).

## R3. Tudo o que lê a conta da cliente e o que muda

Inventário feito nas migrations das specs 003, 005, 006 e 007 (todas as funções, políticas,
gatilhos e índices que leem `appointments.client_profile_id` ou `clients.profile_id`). Cada
linha tem o teste que prova que continua certa com a ficha sem conta.

| Peça (migration de origem) | O que faz com a conta | Com ficha sem conta | Mudança | Teste |
|---|---|---|---|---|
| `clients` e `clients_establishment_profile_key` (005 M3) | `profile_id not null`, uma ficha por conta por salão | não cabe | `profile_id` nulo; a chave única continua (nulos não colidem); `clients_kind`; índice do celular (M2) | `160` |
| `appointments.client_profile_id` e `appointments_request_key (client_profile_id, request_id)` (005 M3) | `not null`; o mesmo pedido de novo responde o mesmo agendamento | nulo não deduplica | nulo permitido; chave nova `appointments_salon_request_key (establishment_id, booked_by, request_id) where source = 'establishment'` (M2) | `160`, `163` |
| `appointments_guard_change` (005 M3) | congela `client_id`, `client_profile_id`, `source`, `cancel_notice_hours` com `<>` | `null <> x` não dispara: a coluna nula deixaria de estar congelada | recriada com `is distinct from`; só a junção (`horelia.client_merge`) muda ficha e conta, e só a remarcação do salão muda `cancel_notice_hours` (resposta P2) (M2) | `160`, `125` |
| `appointment_items_guard_change` (005 M3) | só `starts_at` e `ends_at` mudam | a remarcação do salão troca a profissional | recriada: `staff_member_id` e `assigned_by_system` mudam só com `horelia.salon_action = 'reschedule'` (M2) | `165` |
| políticas `appointments_select_own`, `appointment_items_select_own` (005 M3) | `client_profile_id = auth.uid()` | nunca casa com nulo | nenhuma | `070` ampliado |
| `clients_select_managers`, `clients_select_staff`, `my_client_ids_as_staff` (005 M3) | por salão e por atendimento | servem igual (as colunas novas ficam visíveis para quem já vê a linha, que é a escolha 4) | nenhuma | `070`, `161` |
| `client_overlap` (005 M6) | outro horário da conta em qualquer salão | não se aplica | nenhuma; o salão usa uma conferência nova por ficha, só no próprio salão (escolha 1, [R9](#r9-a-cliente-com-outro-horário-no-mesmo-salão)) | `164` |
| `book_appointment_at`, `my_appointment`, `list_my_appointments_at`, `cancel_appointment_at`, `reschedule_appointment_at`, `confirm_attendance_at`, `set_appointment_reminder`, lista de espera (005 M6) | filtram por `auth.uid()` | não acham, que é o certo | nenhuma; a ficha que a cliente cria pelo app continua nascendo com a conta | `123`, `124`, `127` sem mudança |
| `appointment_json` (007 M4) | forma do cartão da cliente | só a cliente lê | recriada com `booked_by_establishment` ([contracts/rpc-cliente.md](contracts/rpc-cliente.md)) (M3) | `166` |
| `appointment_flags` (005 M7) | `join profiles` para a marca `account_deleted` | o `join` interno some com o horário inteiro das marcas | recriada com `left join`; `outside_schedule` também em dia fechado ([R7](#r7-fora-da-jornada-é-uma-marca-calculada-não-gravada)) (M3) | `126` ampliado |
| `salon_agenda_at` (005 M7) | `join profiles` para o nome e o WhatsApp; `unclosed` com o nome | **o horário sem conta sumiria da agenda** | recriada lendo `private.client_contact(client_id)`; entra `client_id`, `source`, `fit_in`, `has_app` (M3) | `126` ampliado, `160` |
| `salon_appointment_at` (005 M7) | cliente pelo `profiles` | nome e WhatsApp nulos | recriada: contato pela ficha, `client_id`, origem, quem marcou, recado interno, `can_reschedule`, `can_open_record` (M3, ações completadas na M6) | `126`, `165` |
| `agenda_conflicts` (005 M2) | nome da cliente pelo `profiles` | nome nulo na recusa | recriada com `private.client_contact` (M3) | `121` ampliado |
| `signal_appointment` (005 M10) | sinal em `client:<profile_id>` | tópico nulo: `realtime.send` falharia e derrubaria a marcação | recriada: sem conta, só o sinal da agenda (M3) | `129` ampliado |
| `schedule_reminder`, `notify_appointment_change`, `notify_appointment_created` (005 M8) | `notify(..., client_profile_id, ...)` | **com nulo, `notify` grava o aviso como `establishment`**: o lembrete e o "cancelado pelo salão" iriam por e-mail para o próprio salão | recriadas: sem conta, nenhum aviso de cliente; com origem `establishment`, os avisos novos ([R12](#r12-avisos-quem-faz-não-recebe)) (M3 e M7) | `128` ampliado, `166` |
| `review_invitation_valid`, `schedule_review_invitation` (007 M7) | `join profiles` | devolve falso: nenhum convite | nenhuma | `158` ampliado (um caso) |
| `review_eligibility` (007 M3) | compara a conta | nunca elegível | nenhuma | `151` sem mudança |
| `erase_agenda_of_profile` (005 M12) | cancela os futuros e apaga o recado da cliente por conta | já pega os marcados pelo salão para ela (têm a conta) | nenhuma; o gatilho novo da M9 cuida da observação, do recado interno e dos pedidos | `131`, `167` |
| `count_upcoming_appointments` e `get_account_deletion_summary` (005 M12, 007 M8) | conta os futuros da conta | já conta os marcados pelo salão | nenhuma (FR-038 coberto pela contagem que existe) | `167` |
| `export_agenda_data` (006 M4) e `account_data_export` (007 M8) | cópia por conta | não entra ficha sem conta (FR-039) | recriadas: origem de cada agendamento e as fichas por salão com a observação (M9) | `167` |
| `settle_agenda_before_closing` (005 M12) | cancela os futuros do salão | serve igual; o aviso é protegido pela M3 | nenhuma | `131` ampliado |
| `attendance_metrics`, `agenda_consistency_report` (005 M7, M12) | não leem a conta | servem igual | nenhuma | `126` |
| `realtime.messages` e `can_listen_topic` (005 M10) | `client:<conta>` | nada a ouvir | nenhuma | `129` |

## R4. Um só ponto de contato da ficha: `private.client_contact`

- **Decision**: uma função `private.client_contact(p_client_id) returns jsonb`
  (`{ "name", "whatsapp_e164", "has_app", "account_deleted" }`): com conta, o nome e o celular
  da conta (nulos depois da exclusão, que anonimiza `profiles`); sem conta, os da ficha. Toda
  leitura do salão (agenda, detalhe, conflitos, ficha, lista) passa por ela.
- **Rationale**: o nome de quem não tem conta aparece em cinco funções; um lugar só evita que
  uma esqueça o caso sem conta, e a exclusão da conta continua sem precisar tocar nas fichas
  (FR-038: "a ficha fica sem nome e sem contato").
- **Alternatives considered**: copiar nome e celular da conta para a ficha (duas fontes do
  mesmo dado; a exclusão teria de limpar as duas); uma `view` (as leituras são funções
  `security definer`, e a view precisaria de GRANT próprio).

## R5. O salão marca pelos horários livres de sempre; o encaixe é outra entrada

- **Decision**: dois caminhos no banco, com o mesmo núcleo privado
  (`private.salon_book_at`):
  - `book_appointment_by_establishment`: um horário da lista de livres. Confere com
    `private.compute_slots` (o mesmo cálculo do app, FR-002), sem o limite de horários por
    cliente (US-082, cenário 6). A tela lê os livres com as funções públicas que o app já usa
    (`get_availability_month`, `get_available_slots`, `get_nearest_slots`), com as mesmas
    linhas de serviço; "sem preferência" escolhe a profissional pela regra da 005 (R5 de lá).
  - `fit_in_appointment`: o encaixe. Recebe **dia e hora locais do salão**
    (`p_local_date`, `p_local_time`), não um instante; o banco converte com o fuso do salão,
    recusa a hora que não existe no horário de verão e pega a primeira da hora repetida
    (ADR-0016). Cada serviço precisa de uma profissional escolhida (`professional_required`):
    fora das regras públicas não há "sem preferência", porque não há jornada para escolher
    por ela.
- **Rationale**: a tela não converte hora (o computador da recepção pode estar em outro fuso,
  Edge Case "Fuso"); o caminho normal continua idêntico ao do app, e o encaixe é explícito no
  pedido e no histórico. Duas funções deixam as recusas claras para a tela.
- **Alternatives considered**: um parâmetro `p_fit_in` numa função só (misturaria dois
  formatos de entrada); calcular os livres do salão numa função nova (duplicaria o cálculo e
  arriscaria divergir do app, contra o FR-002); "sem preferência" no encaixe pela profissional
  menos ocupada do dia (escolheria alguém fora da jornada sem a dona saber).

## R6. O que o encaixe pula e o que nunca pula

O encaixe (e a remarcação pelo salão, FR-012) é conferido nesta ordem, num só lugar
(`private.salon_book_at` e `private.salon_reschedule_at`):

| Regra | Encaixe | Recusa |
|---|---|---|
| passo dos horários | **pula** | n/a |
| antecedência mínima | **pula** | n/a |
| horizonte | **pula**; fica só um teto técnico de 366 dias contra erro de digitação, igual ao das folgas da 004 | `invalid_period` |
| limite de horários futuros por cliente | **pula** (também fora do encaixe, quando quem marca é o salão) | n/a |
| jornada da profissional e dia em que o salão não abre (folga semanal, fechamento, feriado) | **pede confirmação**: sem `p_confirm_outside_hours = true`, recusa e diz quem fica fora | `outside_hours` (`detail`: as profissionais) |
| início no passado (com 1 minuto de folga, como o bloqueio) | nunca pula | `start_in_past` |
| hora que não existe no fuso do salão | nunca pula | `invalid_local_time` |
| salão aprovado (não suspenso, não encerrado, painel não bloqueado) | nunca pula | `establishment_unavailable` |
| serviço no ar, opção e adicionais válidos | nunca pula (`resolve_booking_lines` da 005) | `service_unavailable`, `invalid_service_choice` |
| profissional ativa e que faz o serviço | nunca pula | `professional_unavailable` |
| profissional = a de quem marca, quando é profissional | nunca pula | `forbidden` |
| a cliente com outro horário **no mesmo salão** no intervalo | nunca pula | `client_overlap` (`detail`: o horário dela no salão) |
| atendimento, intervalo de limpeza, bloqueio, folga ou tempo em outro salão da profissional | nunca pula: **é a exclusão de `agenda_blocks` que decide** (ADR-0006) | `agenda_conflict` (`detail`: o que atrapalha; de outro salão só "ocupado") |

- **Rationale**: escolha 1 e FR-007 a FR-010. A ordem põe primeiro o que a tela pode corrigir
  sem perder nada (confirmação, campos) e por último a exclusão, que é a única juíza de
  conflito: a função não confere conflito antes; ela grava os blocos e, se a exclusão recusar,
  lê `private.agenda_conflicts` só para explicar o que atrapalha.
- **Alternatives considered**: conferir conflitos antes de gravar (duas fontes de verdade, e
  ainda precisaria da exclusão para a corrida); deixar o encaixe passar por cima de bloqueio
  com recado (contra a constitution, princípio II).

## R7. "Fora da jornada" é uma marca calculada, não gravada

- **Decision**: a agenda já calcula a marca `outside_schedule` (005, Q5) para todo serviço fora
  da jornada da profissional. A M3 estende o cálculo para o dia em que o salão não abre
  (`private.is_closed_day`). A coluna gravada é só `fit_in` (o salão marcou fora das regras
  públicas), que a agenda mostra como "Encaixe".
- **Rationale**: a mesma marca serve ao horário que ficou fora da jornada depois (Q5 da 005) e
  ao encaixe; gravar a marca faria as duas divergirem quando a 009 mudar a jornada.
- **Alternatives considered**: `outside_hours boolean` gravado na marcação (ficaria errado
  quando a jornada mudasse).

## R8. Pedido repetido e corrida de quem marca

- **Decision**: cada marcação do salão leva `p_request_id` (gerado pelo Negócios a cada
  revisão, como o app faz); o mesmo pedido de novo devolve o mesmo agendamento pela chave
  `appointments_salon_request_key` (FR-005). Antes de gravar, a função tranca a cliente:
  com conta, a mesma trava da 005 (`lock_client(profile_id)`), para enfileirar com o que ela
  marca pelo app; sem conta, uma trava pela ficha (`agenda:client-record:<id>`). A junção
  tranca as duas.
  Depois, como a correção `20261202130100` fez para bloqueios e folgas, a função lê o salão e
  as profissionais das linhas com `for share`: um encerramento ou uma desativação em andamento
  espera a marcação terminar (e então a cancela, ou a deixa marcada com a marca da 005, Q5), ou
  a marcação espera e é recusada (`establishment_unavailable`, `professional_unavailable`).
- **Rationale**: a trava faz a conferência "outro horário no mesmo salão" valer também quando
  a cliente marca pelo app no mesmo instante; a exclusão continua decidindo a profissional. O
  `for share` fecha a corrida em que um horário entraria num salão já encerrado, que
  `guard_establishment_open` (leitura sem trava) não pega. A marcação pelo app da 005 tem a
  mesma brecha; o plano a registra como ponto para o orquestrador, sem mexer nela aqui.
- **Alternatives considered**: deduplicar pelo par (ficha, início) (recusaria marcar dois
  serviços seguidos de propósito); nenhuma trava (a conferência da cliente teria corrida).

## R9. A cliente com outro horário no mesmo salão

- **Decision**: `private.client_overlap_in_salon(p_client_id, p_starts, p_ends, p_except)`:
  outro agendamento aberto da mesma ficha no mesmo salão que cruza o intervalo; com conta,
  também os agendamentos da conta em outras fichas do mesmo salão (não existem hoje, mas a
  junção aceita pode deixar dois). Horários em outros salões nunca são lidos (escolha 1).
- **Rationale**: FR-009 e a escolha 1 (não contar ao salão onde mais ela vai). A recusa traz o
  id do horário dela **no mesmo salão**, que o salão já vê.
- **Alternatives considered**: reusar `client_overlap` (olha todos os salões e vazaria pelo
  código de recusa).

## R10. Remarcar pelo salão num só lugar

- **Decision**: `reschedule_appointment_by_establishment(p_appointment_id, p_moves, p_starts_at
  | p_local_date + p_local_time, p_confirm_outside_hours)`. `p_moves` traz, para cada serviço,
  a profissional nova (ou a mesma); os serviços, as opções, os preços e a ordem não mudam
  (escolha 7), e os serviços andam juntos, mantendo os intervalos entre eles. Sem
  `p_local_date`, o início vem da lista de livres da remarcação
  (`get_salon_reschedule_month` e `get_salon_reschedule_slots`, que calculam com as
  profissionais novas e ignoram o próprio agendamento); com `p_local_date`, valem as regras do
  encaixe ([R6](#r6-o-que-o-encaixe-pula-e-o-que-nunca-pula)). A função, na mesma transação:
  libera os blocos antigos, muda os serviços e o agendamento, grava os blocos novos (a
  exclusão decide), volta a situação a "confirmado", refaz o lembrete, grava **um** registro
  `appointment.rescheduled_by_establishment` com o antes e o depois (início e profissional de
  cada serviço) e cria o aviso da cliente. Os gatilhos reconhecem o contexto
  `horelia.salon_action = 'reschedule'` e não duplicam o histórico nem o aviso ao salão.
- **Rationale**: trocar só a profissional não muda `starts_at`, e o gatilho de histórico e de
  aviso da 005 só olha o início; com a função fazendo tudo, cada caso gera exatamente um
  registro (FR-031, SC-007) e um aviso. A remarcação não gasta nem devolve a "remarcação fora
  do prazo" da cliente (`late_reschedule_used` fica como está, FR-012). A linha nova da tabela
  de situações (FR-014) já é aceita pelo gatilho da 005 (`attendance_confirmed > confirmed`);
  quem pode e quando fica na função.
- **Alternatives considered**: relaxar o gatilho de histórico para olhar `appointment_items`
  (dois gatilhos escrevendo para a mesma ação); cancelar e marcar de novo por baixo (perderia o
  histórico e o id que a cliente tem no app).

## R11. A ficha: lista, busca, números e observação

- **Decision**:
  - **Lista e busca** por `list_salon_clients`, com cursor (última visita e id), 30 por
    página; a busca compara `private.search_fold` (a mesma da busca do catálogo, sem acento e
    sem maiúscula) do nome, e os dígitos do texto com os dígitos do celular, a partir de 2
    caracteres. Fichas juntadas, apagadas e de conta excluída não aparecem.
  - **Última visita** = início do último agendamento concluído; os números (concluídos,
    faltas, cancelados pela cliente, cancelados pelo salão) são contados na leitura, com o
    índice novo `appointments_client_starts_idx (establishment_id, client_id, starts_at desc)`.
    Sem coluna de contagem: com 5.000 fichas e o volume do beta, a leitura cabe no SC-003, que a
    medição em `supabase/tests/bench/` confere.
  - **Observação** numa tabela própria, `client_notes` (uma por ficha), sem GRANT, até **500
    caracteres** (o limite da resposta do salão na 007), com quem mudou e quando. Salvar leva
    o `updated_at` que a tela leu: se outra pessoa mudou antes, recusa com `note_changed` e a
    tela mantém o texto digitado (regra 13). Salvar vazio apaga.
  - **Histórico da ficha**: criar, corrigir nome ou celular, mudar a observação, pedir a junção,
    juntar e apagar geram um registro cada, só com **quais campos** mudaram, nunca o nome, o
    celular ou o texto (FR-031; o histórico não se apaga, e guardar o celular ali impediria
    apagá-lo depois, US-087).
- **Rationale**: SC-003 e FR-015 a FR-019; a observação separada fica fora da leitura direta
  de `clients` (que a 005 abriu para `select`), e só as funções a entregam a quem pode.
- **Alternatives considered**: busca por `tsvector` (nome curto e pedaço do celular pedem
  `ilike`/trigrama, não palavra); coluna `last_visit_at` mantida por gatilho (mais um gatilho em
  `appointments` sem necessidade medida); observação como coluna de `clients` (ficaria legível
  pela política de `select` da 005).

## R12. Avisos: quem faz não recebe

- **Decision**: três tipos novos em `notification_kind` (M1): `appointment_booked_by_establishment`,
  `appointment_rescheduled_by_establishment` e `client_merge_request`. Regras (M7):
  - marcação com origem `establishment`: a cliente com conta recebe "marcado pelo salão" (em
    vez do "Horário confirmado", que é para o que ela mesma marca); o salão **não** recebe
    `establishment_new_appointment` (FR-029, e a spec 010 conta com isso para não avisar no
    navegador quem marcou);
  - remarcação pelo salão: a cliente recebe "mudou o seu horário"; o salão não recebe
    `establishment_appointment_rescheduled`;
  - cancelamento pelo salão: igual à 005 (a cliente recebe, o salão não);
  - sem conta: nenhum aviso de cliente nasce (FR-028);
  - todos seguem o silêncio das 21h às 8h com a exceção do mesmo dia (005, Q8), entram em
    "Confirmações e lembretes" (sempre ligado, 006 FR-030), e vão pela lista do app, pelo
    e-mail e pelo push conforme as chaves de canal dela. O pedido de junção também.
- **Rationale**: FR-026 a FR-029 e a regra do pedido "quem fez não é avisado da própria ação".
  A origem do agendamento decide a marcação; o contexto `horelia.salon_action` decide a
  remarcação (a origem diz quem criou, não quem mudou).
- **Alternatives considered**: reaproveitar "Horário confirmado" para o que o salão marca (a
  cliente não entenderia de onde veio o horário, escolha 6); avisar o salão por e-mail do que
  outra pessoa da equipe fez (a agenda ao vivo basta, FR-029).

## R13. Junção: pedido, aceite e o que muda de lugar

- **Decision**: tabela `client_merge_requests` (M4), sem GRANT. Regras (M8):
  - só a dona e a gerência pedem (`request_client_merge`), só para o par sugerido: as duas
    fichas no mesmo salão, uma sem conta e uma com conta, e o celular da ficha sem conta igual
    ao celular atual da conta (escolha 3; spec 003, FR-020). Um pedido aberto por ficha sem
    conta; recusado ou vencido, o mesmo par só de novo 30 dias depois (`merge_request_too_soon`,
    com a data);
  - o pedido vale 7 dias: "vencido" é calculado na leitura (`expires_at`), sem tarefa;
  - a cliente responde no app (`answer_merge_request`). Aceito, numa transação: os
    agendamentos da ficha sem conta passam para a ficha da conta (`client_id` e
    `client_profile_id`, sob o contexto `horelia.client_merge`, o único que o gatilho de
    congelamento deixa), os futuros ganham a antecedência de lembrete dela e o lembrete, as
    duas observações viram uma (a da conta primeiro, separadas por uma linha), a ficha sem
    conta perde nome e celular e aponta para a da conta (`merged_into_client_id`), e o
    histórico registra a junção. Um link para a ficha antiga leva à nova (regra 15);
  - a exclusão da conta apaga os pedidos dela ([R15](#r15-exclusão-da-conta-apagamento-pela-dona-e-cópia-dos-dados)); apagar
    a ficha sem conta cancela o pedido aberto.
- **Rationale**: o aceite da cliente é a única forma segura de ligar uma conta a um histórico
  digitado pelo salão. O pedido só mostra números, sem detalhe, até ela aceitar. A conferência
  do celular no momento do pedido e de novo no aceite impede ligar a conta a uma ficha cujo
  celular mudou no meio.
- **Alternatives considered**: tarefa diária para vencer pedidos (mais uma tarefa, sem ganho);
  apagar a ficha sem conta (o histórico de quem fez o quê aponta para o id dela); juntar as
  observações cortando no limite (perderia o que o salão escreveu).

## R14. Nunca revelar ao salão quem tem conta

- **Decision**: nenhuma função do Negócios recebe celular, nome ou e-mail para procurar
  contas; a busca só lê `clients` do salão (escolha 5). "Cliente nova" com um celular que já
  está numa ficha do salão (com ou sem conta) leva à ficha existente: a ficha com conta já é
  conhecida do salão, porque nasceu de um agendamento dela ali. As respostas e os códigos de
  recusa são os mesmos para um celular de conta que nunca marcou no salão e para um celular
  qualquer. A junção só é sugerida entre fichas que o salão já tem.
- **Rationale**: SC-006 ("nenhum caminho do Negócios revela se uma pessoa tem conta"), testado
  com um celular de conta e um sem conta dando respostas iguais.
- **Alternatives considered**: sugerir a junção por qualquer conta com o mesmo celular (contaria
  ao salão quem usa a Horélia).

## R15. Exclusão da conta, apagamento pela dona e cópia dos dados

- **Decision**:
  - **Exclusão da conta** (M9): gatilho novo `profiles_erase_client_records`, na mesma
    transação do passo 12 de `private.erase_account`, ao lado dos da 005 e da 007: apaga a
    observação de cada ficha ligada à conta, apaga o recado interno dos agendamentos dela
    (futuros, que o gatilho da 005 já cancela, e feitos) e apaga os pedidos de junção dela. A
    ficha fica ligada à conta anonimizada, logo sem nome e sem contato; sai da lista e da
    busca. O resumo (`get_account_deletion_summary`) não muda: a contagem de futuros já inclui
    os marcados pelo salão (prova em `167`).
  - **Apagar dados da cliente** (US-087, só a dona, só ficha sem conta):
    `erase_salon_client` cancela os futuros pelo salão (motivo `client_data_erased`), apaga
    nome, celular, observação e o recado interno dos agendamentos da ficha, marca
    `erased_at` e cancela o pedido de junção aberto. Os atendimentos ficam, sem nome. Numa
    ficha com conta, a dona só apaga a observação (salvar vazio).
  - **Cópia dos dados** (M9): `export_agenda_data` ganha a origem de cada agendamento (sem o
    recado interno, registro do salão); `account_data_export` ganha `salon_records`: por
    salão, o nome e o celular que o salão vê (os da conta), desde quando, a observação e quando
    mudou (escolha 8). Fichas sem conta não entram na cópia de ninguém.
- **Rationale**: `CLAUDE.md`, 7.12, e a tabela "O que a exclusão da conta faz com cada dado
  novo" da spec, linha por linha.
- **Alternatives considered**: apagar a ficha ligada à conta (os atendimentos ficariam sem
  ficha, e os números do salão mudariam); guardar a observação depois da exclusão (dado da
  cliente que sobraria).

## R16. Papéis e acesso decididos no banco

- **Decision**: um ajudante `private.client_record_access(p_client_id)` devolve o papel de quem
  chama no salão da ficha e se ela vê a ficha: dona e gerência, todas as fichas; profissional,
  as fichas com pelo menos um agendamento com um serviço dela, em qualquer situação (a mesma
  regra de `my_client_ids_as_staff` da 005, para ter uma regra só). Ficha de outro salão, ou
  fora do alcance da profissional, responde `not_found`, igual à inexistente. As ações de cada
  tela vêm calculadas na resposta (`actions`), como no detalhe do horário da 005 (regra 17).
  Gerência e recepção são um papel só (spec 010, escolha 2).
- **Rationale**: escolha 4, FR-019, FR-034 e FR-035. Ler a regra da profissional pelo mesmo
  ajudante da política de `select` da 005 evita duas regras para "as clientes dela".
- **Alternatives considered**: só os atendimentos que não foram cancelados (uma segunda regra,
  diferente da que a política já aplica a `clients`).

## R17. Negócios: duas features novas, sem pacote compartilhado

- **Decision**: `apps/negocios/lib/features/clients/` (lista, ficha, observação, corrigir,
  juntar, apagar) e `apps/negocios/lib/features/salon_booking/` (marcar, encaixe e remarcar),
  mais ajustes em `agenda/` (detalhe e marcas). A escolha de serviços e profissionais usa a
  leitura do catálogo do salão que a spec 009 criar no Negócios; se a 008 for antes da 009,
  usa `get_public_place`, que já traz serviços, opções, adicionais e equipe do salão aprovado.
  Calendário e horários usam `HMonthCalendar` e `HTimeSlotGroup` do `horelia_ui`, que o app
  da cliente já usa. O `request_id` segue o mesmo gerador do app (um por revisão).
- **Rationale**: regra de extração do `CLAUDE.md`, seção 4: as entidades e as telas do salão são
  outras (ficha, papel, encaixe). Nenhum domínio do app da cliente é necessário no Negócios.
- **Alternatives considered**: extrair o fluxo de agendamento da cliente para um pacote (os dois
  fluxos têm passos e regras diferentes; a extração custaria mais do que a repetição pequena
  dos mapeadores).

## R18. Nenhuma dependência nova

- **Decision**: nenhum pacote novo no Flutter, no Deno ou no npm. O celular é conferido no banco
  (`private.is_valid_client_phone`: celular brasileiro como em `is_valid_br_phone(p, true)`, ou
  outro país em E.164, `^\+[1-9][0-9]{7,14}$`, sem `+55`) e no app pelo
  `BrazilianMobilePhone` do `horelia_core`, com uma entrada "outro país" que só confere o
  formato E.164. Sem ADR.
- **Rationale**: constitution IX; o Edge Case "Celular de outro país" pede só o formato.
- **Alternatives considered**: `libphonenumber` (pacote grande para um formato que o banco já
  confere).

## R19. Plano em atraso, suspensão e encerramento

- **Decision**: marcar e remarcar pelo salão passam por `private.assert_bookable_establishment`
  (salão aprovado), a mesma porta do app: suspenso e encerrado são recusados com
  `establishment_unavailable`. O bloqueio do painel por atraso do plano (`planos.md`, seção 5)
  ainda não existe no banco (é da spec de assinatura); quando vier, entra nessa mesma porta e
  vale para as duas funções sem mudar esta spec. Fichas e observação seguem
  `guard_establishment_open` (encerrado: só leitura; suspenso: edita).
- **Rationale**: FR-036 com uma porta só.
- **Alternatives considered**: uma conferência própria do plano nesta spec (anteciparia a spec de
  assinatura sem a regra definida).

## R20. Testes e casos de borda de fluxo (WORKFLOW 4.5) por ação

| Ação | Voltar e toque duplo | Controles travados | Falha | Trocar escolha | Por link | Disputa | Fuso |
|---|---|---|---|---|---|---|---|
| Marcar (NGW-23) | voltar desligado; o `request_id` repete a resposta | cliente, serviços, profissional, dia, hora e recado | escolhas e recado ficam | trocar serviço ou profissional limpa o horário e recarrega; trocar o dia recarrega; trocar a cliente mantém o resto | `?client=&date=&staff=` conferidos | `16` a `19`, `22` | hora local do salão; horário de verão no pgTAP |
| Encaixe (NGW-22) | idem | idem, e a confirmação de fora da jornada | idem | idem | idem | `18`, `20`, `21`, `23` | `invalid_local_time`, hora repetida |
| Cliente nova (NGW-20) | idem | nome e celular | campos ficam; erro no campo | n/a | n/a | `25` | n/a |
| Remarcar (NGW-26) | idem | profissionais, dia e hora | idem | trocar a profissional de um serviço limpa o horário | horário cancelado ou fechado mostra o estado e sai para a agenda | `19` | idem |
| Observação (NGW-25) | idem | o campo | texto fica; `note_changed` mostra a versão nova ao lado | n/a | ficha juntada leva à nova; apagada ou de outro salão mostra "não encontrada" | n/a | n/a |
| Juntar e Apagar (NGW-27) | idem | o diálogo | o diálogo fica aberto com o erro | n/a | n/a | `24` | n/a |
| Pedido de junção (CLI-47) | idem | os dois botões | a escolha não se perde | n/a | sem login convida a entrar e volta (regra 16); vencido ou já respondido mostra o estado | `24` | prazo no fuso do salão |
