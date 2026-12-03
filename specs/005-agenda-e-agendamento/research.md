# Research: Agenda e agendamento de verdade, iguais nos dois lados

Decisões técnicas do plano da spec 005. Cada uma tem a decisão, o motivo e o que foi
descartado. O que a spec e os documentos não resolvem virou pergunta ao dono no
[plan.md](plan.md#perguntas-para-o-dono) (P1 a P11); este arquivo segue com a recomendação
de cada uma. Itens marcados **conferir na implementação** dependem de um comportamento do
Supabase que só se prova rodando; cada um tem o plano B escrito.

Base: spec 001 (tenancy) na `main` e a caminho da nuvem; plano da spec 003 na `main`
(conta real, exclusão por anonimização, `pg_net` e Vault, Edge Functions com `zod`, Patrol);
spec 004 aprovada, com o plano em escrita em paralelo. Tudo o que esta spec lê da 004 está
listado em [contracts/entradas-da-004.md](contracts/entradas-da-004.md), item por item, para
a frente da 004 confirmar ou recusar.

## R1. Dono da agenda: a conta, quando ligada, senão o registro

- **Decision**:
  - `agenda_blocks.agenda_owner_id` guarda `coalesce(staff_members.profile_id,
    staff_members.id)` (ADR-0006). Uma profissional com login tem uma agenda só em todos
    os salões (PER-03); sem login, a agenda é do registro dela naquele salão.
  - A coluna é preenchida por trigger ao criar o bloco e **re-chaveada** por um trigger em
    `staff_members` quando a conta ligada muda (ligar, desligar, religar; spec 004, Q5).
    Só os blocos ativos que ainda não terminaram mudam de dono; os passados ficam com o
    dono antigo.
  - Se o re-chaveamento bater num bloco da mesma conta em outro salão, a exclusão do
    `agenda_blocks` recusa, o trigger traduz para `agenda_conflict` (com a lista do que
    atrapalha) e a ligação da conta é recusada até o salão resolver (caso de borda da
    spec e entrada 3 da 004).
- **Rationale**: a regra de conflito fica numa constraint só, válida para qualquer canal e
  qualquer salão. Re-chavear só o futuro evita recusar uma ligação por causa de dois
  atendimentos antigos que já aconteceram em salões diferentes.
- **Alternatives considered**:
  - Tabela `agenda_owners` à parte: mais uma tabela e uma junção em toda consulta, sem
    ganho no beta.
  - Coluna `agenda_owner_id` em `staff_members` (a arquitetura cita): é tabela da 004; o
    valor sai de duas colunas que a 004 já tem, então basta calcular.
  - Re-chavear também o passado: a ligação de uma profissional com histórico em dois
    salões nunca passaria.

## R2. O que vira bloco na agenda

- **Decision**: quatro tipos em `agenda_block_kind`:

  | Tipo | De onde vem | Quem cria | Some quando |
  |---|---|---|---|
  | `appointment` | cada serviço de um agendamento | `book_appointment`, `reschedule_appointment` | cancelado, faltou, remarcado (o antigo) |
  | `buffer` | intervalo de limpeza depois do último serviço de cada profissional no agendamento (Q8) | os mesmos | idem |
  | `time_off` | folga, férias e ausência da spec 004 | trigger na tabela de ausências da 004 | a ausência é apagada ou encurtada |
  | `block` | "Bloquear horário" da agenda do salão, com recado | `block_agenda_time` | `release_agenda_block` |

  - Fechamentos do salão e feriados **não** viram bloco: fecham o dia inteiro no cálculo
    (R4) e valem para todas as profissionais.
  - Tempo de pausa (`processing`) e recursos físicos ficam fora (spec, Fora do escopo); o
    tipo entra por `alter type ... add value` quando vier, sem migração destrutiva.
  - Bloco nunca é apagado: `active = false`, com `released_at` (exclusão lógica).
  - O trigger das ausências da 004 confere antes se há agendamento no intervalo e recusa
    com `agenda_conflict` e a lista do que atrapalha (Q5); a constraint é a garantia final.
- **Rationale**: o ADR-0006 diz que a disponibilidade lê só jornadas e blocos; as ausências
  da 004 precisam ocupar a agenda para a regra "nunca por cima de um horário marcado"
  valer por construção. O recado do bloqueio é dado da agenda (quem marcou por fora), não
  uma ausência da profissional.
- **Alternatives considered**: o "Bloquear horário" gravar uma ausência da 004 do tipo
  "bloqueio" (pergunta **P2**); fechamentos como blocos de cada profissional (multiplica
  linhas e precisa refazer quando a equipe muda).

## R3. Situações sem aprovação e a máquina de transições

- **Decision**:
  - `appointment_status`: `confirmed`, `attendance_confirmed`, `completed`, `no_show`,
    `cancelled_by_client`, `cancelled_by_establishment`. Sem `awaiting_deposit`,
    `expired` nem `in_service` (spec, Diferenças): entram depois por `add value`.
  - "A confirmar pelo salão" **não** é situação gravada: é `confirmed` ou
    `attendance_confirmed` com o fim no passado. As leituras da cliente devolvem um
    `display_status` já calculado no servidor (R21), para o aparelho nunca decidir pelo
    relógio dele.
  - Um trigger `before update` recusa com `invalid_status_transition` qualquer par fora da
    tabela do FR-052 e qualquer mudança nas colunas congeladas (cliente, salão, regras do
    momento, chave do pedido). A hora e o papel de quem age são conferidos nas funções
    (R7, R8), porque dependem de `now()` e de quem chama.
  - A correção `completed` ⇄ `no_show` fica na mesma tabela, só para dona e gerência e só
    até 7 dias depois do início (Q4).
- **Rationale**: a arquitetura (seção 6) pede "as transições numa função e um trigger que
  rejeita as outras"; separar a lista de pares (trigger) das condições de tempo e papel
  (função) mantém o trigger simples e testável por tabela de casos.
- **Alternatives considered**: gravar "a confirmar" como situação (precisaria de uma
  tarefa só para mudar a situação na hora certa, e o salão veria duas situações para a
  mesma coisa).

## R4. Cálculo dos horários livres

- **Decision**:
  - **Entrada** comum a todas as funções de agenda: a lista de serviços em ordem
    (`p_lines jsonb`: `service_id`, `variant_id`, `addon_ids`, `staff_member_id` ou nulo
    para "sem preferência"), no máximo 5. `private.resolve_booking_lines` confere cada
    linha contra o catálogo da 004 (serviço ativo e visível, opção obrigatória escolhida
    e do próprio serviço, adicionais do serviço, profissional ativa que faz o serviço) e
    devolve duração, preço, modo de preço, intervalo de limpeza e as profissionais
    elegíveis de cada linha. Erro de linha: `service_unavailable`,
    `professional_unavailable` ou `invalid_service_choice`.
  - **Sequência**: o serviço *i* começa no fim do serviço *i − 1* (sem somar intervalo de
    limpeza), igual ao `BookingDraft.lineStarts` do app. O intervalo de limpeza de uma
    profissional fica depois do **último** serviço dela no agendamento, ocupa só ela e
    precisa caber na jornada (Q8, CHK001).
  - **Dia aberto** (CHK002), no fuso do salão: há faixa no horário de funcionamento para o
    dia da semana, o dia não está num fechamento, e, se for feriado nacional, o salão
    escolheu abrir. O dia aparece "fechado" também quando nenhuma profissional elegível
    tem jornada nele.
  - **Candidatos**: para a profissional da primeira linha (ou cada elegível, em "sem
    preferência"), cada faixa da jornada gera horários no passo do salão a partir do
    início da faixa, em hora local (Q8: 09:00, 09:30...). Cada candidato vale se todas as
    linhas e os intervalos cabem inteiros na jornada **e** no horário de funcionamento do
    dia (interseção defensiva, caso a dona tenha diminuído o horário do salão depois), e
    se nenhum bloco ativo do dono da agenda de cada profissional se sobrepõe.
  - **Limites**: começo ≥ agora + antecedência mínima; dia local ≤ hoje + horizonte; salão
    `approved` (FR-011, Q6). Um intervalo que termina depois da meia-noite só existe se a
    faixa daquele dia vai até lá (a 004 não deixa faixa passar da meia-noite).
  - **Horário de verão** (FR-067, ADR-0016): o candidato nasce em hora local e vira
    instante por `private.local_instant(dia, hora, fuso)`, que devolve nulo para hora que
    não existe (o candidato some) e a **primeira** ocorrência para hora repetida. Os
    limites do dia saem da conversão do Postgres. Os testes usam
    `America/Santiago` (troca à meia-noite, como o Brasil fazia) e `America/New_York`
    (troca às 2h) em datas de 2026.
  - **Tempo como parâmetro**: o cálculo fica em `private.*` com `p_now timestamptz`; as
    funções públicas passam `now()`. Os testes fixam o relógio chamando as privadas, sem
    nenhum ajuste de relógio que um cliente da API pudesse ligar.
  - **Forma**: PL/pgSQL só para orquestrar; o miolo é SQL em conjunto
    (`generate_series` dos candidatos, `not exists` contra o índice GiST do
    `agenda_blocks`), para caber no SC-003 (dia < 1 s, mês < 1,5 s).
  - **Calendário do mês** (FR-006): por dia, `closed`, `full` (0 livres), `few` (1 ou 2,
    Q8) ou `available` (3 ou mais); a contagem para no terceiro horário.
  - **Mais próximos** (FR-008): até 3 horários livres por distância ao horário pedido, de
    3 dias antes a 7 dias depois, dentro da janela marcável, nunca o próprio horário.
- **Rationale**: é o algoritmo da arquitetura (7.2), com as regras da Q8 e o fuso do salão
  sempre explícito.
- **Alternatives considered**: calcular no app (contra a regra 17 e o princípio II);
  materializar os horários livres numa tabela (precisa de recálculo a cada mudança e a
  cada minuto que passa; fica como plano B só para o próximo horário, R19).
- **Conferir na implementação**: o tempo do mês com "sem preferência" e dois serviços no
  volume do SC-003 ([quickstart.md](quickstart.md#5-desempenho)). Plano B: o mês conta só
  até o primeiro horário livre de cada dia para `available`/`full` e roda a contagem
  completa só nos dias com até 2 livres.

## R5. "Sem preferência": quem atende

- **Decision** (CHK011):
  - Entre as elegíveis livres naquele horário, a de **menos minutos ocupados no dia**
    (blocos ativos de atendimento e limpeza na agenda dela, no dia local do salão, em
    todos os salões, porque a agenda é uma só); empate pela ordem da equipe da 004, e
    depois pelo `id`.
  - Linhas em sequência são resolvidas em ordem, uma a uma (escolha gulosa).
  - Na confirmação, se a escolhida perder o horário no meio (a exclusão recusa), a função
    tenta a próxima da lista numa subtransação, até 5 tentativas, antes de responder
    `slot_unavailable`.
  - Com `no_preference_enabled = false` no salão, a linha sem profissional é recusada com
    `no_preference_disabled`, e a leitura do lugar avisa o app para esconder a opção.
- **Rationale**: é o padrão da arquitetura (7.2) e da Q8. Contar o dia inteiro da agenda
  dela, e não só o salão, espalha melhor quem atende em dois lugares, sem mostrar nada do
  outro salão a ninguém.
- **Alternatives considered**: busca de todas as combinações (com 3 serviços e 10
  profissionais são mil combinações por candidato, sem ganho real); a ordem da equipe só
  (a demonstração; a spec segue a arquitetura).

## R6. Confirmar: um passo só, sem pedido em dobro

- **Decision**:
  - `book_appointment` faz tudo numa transação: confere a conta (logada, cadastro
    completo), o salão (`approved`), as linhas (R4), o horário de novo (R4), o limite de
    horários futuros no salão (Q8, `booking_limit_reached`), a sobreposição com outro
    horário dela em qualquer salão (`client_overlap`) e o recado (até 300 caracteres,
    `note_too_long`); cria a ficha no primeiro agendamento (R10); grava o agendamento, os
    serviços e os blocos.
  - **Trava por cliente**: `pg_advisory_xact_lock` pela conta, no começo. Duas
    confirmações dela ao mesmo tempo (dois aparelhos, toque duplo que escapou) passam uma
    depois da outra, e a segunda já vê a primeira no limite e na sobreposição.
  - **Pedido repetido** (FR-018, CHK026): a função recebe `p_request_id uuid`; há um
    `unique (client_profile_id, request_id)`. Se o pedido já existe, devolve o mesmo
    agendamento, sem gravar nada nem gerar histórico. O repositório do app gera o
    `request_id` na primeira tentativa de um `BookingDraft` e reusa enquanto a resposta não
    chega (falha de rede); descarta depois de um sucesso ou de uma recusa de regra. Assim a
    interface `book(draft)` da spec 002 não muda.
  - **Disputa** (US-042): a exclusão do `agenda_blocks` decide. Quem chega depois espera o
    `commit` de quem chegou antes e recebe `23P01`, que a função traduz para
    `slot_unavailable` (o `horelia_data` já mapeia os dois).
  - **Congelado** (FR-016): cada serviço guarda nome, opção, adicionais, modo de preço,
    preço, duração, intervalo de limpeza, quem atende, início e fim; o agendamento guarda o
    prazo de cancelamento e a tolerância do salão naquele momento.
  - **Lista de espera**: a mesma transação marca como atendida a entrada dela naquele
    salão naquele dia (FR-043), viesse ou não do aviso.
- **Rationale**: regra crítica no banco (princípio II), sem janela entre conferir e gravar.
  A trava por cliente cobre a regra que a exclusão não cobre (a própria cliente).
- **Alternatives considered**: segunda exclusão por cliente numa tabela de "blocos da
  cliente" (mais uma tabela e mais escrita por agendamento); chave do pedido gerada pela
  tela e guardada no `BookingDraft` (muda a entidade da spec 002 sem ganho no beta).

## R7. Remarcar

- **Decision**:
  - Mesmos serviços e as mesmas profissionais (Q8); quem marcou "sem preferência" fica com
    quem recebeu. Os horários para remarcar (`get_reschedule_month`,
    `get_reschedule_slots`) calculam com a agenda sem os blocos do próprio agendamento.
  - `reschedule_appointment` desativa os blocos antigos e grava os novos na mesma
    transação: se o horário novo foi pego, nada muda (FR-037). A trava por cliente e a
    sobreposição valem como no R6.
  - **Fora do prazo** (decisão de 23/11/2026): vale uma vez; marca `late_reschedule_used`
    e `rescheduled_late_at`. Uma segunda vez fora do prazo: `late_reschedule_used`.
  - **Aviso antes** (US-046, cenário 2): a função recebe `p_accept_late`. Se o prazo já
    passou e ela não viu o aviso (o prazo venceu com a tela aberta), recusa com
    `reschedule_notice_passed`, igual ao cancelar (`cancel_notice_passed`). Por isso
    `AppointmentsRepository.reschedule` ganha o parâmetro opcional `acceptLate` (mudança
    compatível, [contracts/app.md](contracts/app.md)).
  - Depois de remarcar: situação `confirmed`, presença a pedir de novo (Q3), prazo contado
    do horário novo com as horas congeladas, lembrete refeito, horário antigo para a lista
    de espera (FR-039).
  - Idempotente: repetir o pedido para o mesmo início, com o agendamento já nele, devolve o
    agendamento sem mudar nada.
- **Rationale**: o mesmo par de regra e aviso do cancelar, para a cliente nunca remarcar
  fora do prazo sem ter visto o aviso.

## R8. Cancelar, presença e fechamento: quem pode e quando

- **Decision**:

  | Ação | Função | Quem | Quando | Recusa |
  |---|---|---|---|---|
  | cancelar (cliente) | `cancel_appointment` | a cliente | antes do início; fora do prazo só com `p_accept_late` (sem punição) | `cancel_notice_passed`, `invalid_appointment_status` |
  | cancelar (salão) | `cancel_appointment_by_establishment` | dona, gerência, profissional do horário | antes do início; motivo obrigatório | `reason_required`, `invalid_appointment_status` |
  | presença | `confirm_attendance` | a cliente | situação `confirmed`, de 24 h antes até o início | `attendance_not_open`, `invalid_appointment_status` |
  | concluído | `close_appointment(..., 'completed')` | dona, gerência, profissional do horário; o sistema (Q4) | a partir do início | `appointment_not_started` |
  | faltou | `close_appointment(..., 'no_show')` | os mesmos, menos o sistema | depois do início mais a tolerância congelada | `no_show_too_early` |
  | corrigir | `close_appointment` sobre um fechado | dona e gerência | até 7 dias depois do início | `correction_window_passed` |

  - "Profissional do horário" = a que atende pelo menos um dos serviços do agendamento
    (pergunta **P10**).
  - Cancelar (cliente ou salão) e faltou desativam os blocos (FR-053): a parte que já
    passou não serve a ninguém, porque nenhum horário novo começa antes de agora. Concluído
    mantém os blocos.
  - Idempotência: cancelar de novo um agendamento já cancelado pela mesma pessoa e
    confirmar presença de novo devolvem o estado atual sem erro (US-049, cenário 5); a
    tela não mostra falha numa repetição de rede.
  - Motivo do salão: obrigatório, até 300 caracteres, gravado **só no histórico**
    (`audit_log.reason`), que a cliente não lê. A cliente recebe o aviso neutro (spec,
    Assumptions). O motivo opcional da cliente (CLI-42) fica no agendamento e o salão vê.
- **Rationale**: tabela do FR-052 e regras da Q8; o motivo interno longe da linha que a
  cliente lê, sem depender de permissão por coluna.

## R9. Fechamento automático e o resumo do dia (Q4)

- **Decision** (CHK015):
  - Uma tarefa de hora em hora fecha como `completed`, com `closed_automatically = true` e
    condição `system` no histórico, o que está `confirmed` ou `attendance_confirmed` e
    cujo **fim** caiu num dia local que já acabou há um dia inteiro (fecha à meia-noite do
    segundo dia depois do fim, no fuso do salão). Um horário que termina depois da
    meia-noite conta pelo dia em que termina.
  - Às 21:00 no fuso de cada salão, a mesma tarefa grava o aviso "ficou sem fechar" para o
    salão, se houver (e-mail quando o canal existir, Q2). A agenda do salão mostra a mesma
    lista o tempo todo (`unclosed` em `get_salon_agenda`).
  - A dona ou a gerência corrige para "faltou" até 7 dias depois do início (R8).
- **Rationale**: "até o fim do dia seguinte, no fuso do salão" da Q4, contado pelo fim para
  não fechar cedo um atendimento da madrugada.

## R10. Ficha da cliente no salão (Q7)

- **Decision**:
  - `clients` (ficha) liga o salão à conta (`profile_id`), criada pelo primeiro
    `book_appointment` naquele salão. Não copia nome nem WhatsApp: as leituras do salão
    juntam com `profiles` na hora (função `security definer`). O salão vê o nome e o
    WhatsApp atuais da conta, os agendamentos dela ali e os recados; nunca o e-mail,
    outros salões, favoritos ou avaliações.
  - A conta nunca é ligada a uma ficha pelo celular (spec 003, FR-020). Fichas feitas à
    mão pelo salão (Fase 4) ganham as colunas próprias de nome e celular quando vierem.
  - **Conta excluída** (CHK006): a ficha fica, ligada ao perfil anônimo; a junção devolve
    nome e WhatsApp nulos, e a agenda mostra "conta excluída". Os atendimentos feitos
    ficam pelo prazo legal, sem nome e sem contato (FR-064).
- **Rationale**: dado mínimo, sem cópia para manter em dia; a exclusão anonimiza sozinha.
- **Alternatives considered**: copiar nome e celular na ficha e sincronizar por trigger
  em `profiles` (mais escrita entre salões, e a exclusão precisa apagar as cópias).

## R11. Como os apps leem: funções do banco, com RLS por baixo

- **Decision**:
  - As telas leem por funções que já devolvem o formato da tela (`jsonb`), com o fuso e o
    `display_status` calculados no servidor: `list_my_appointments`, `get_my_appointment`,
    `get_salon_agenda`, `get_salon_appointment`. Elas juntam dados que a cliente não lê
    direto (nome da profissional, endereço completo de quem atende em casa depois de
    agendar, FR-047 da 004) e escondem o que cada um não pode ver (colegas, outro salão).
  - As tabelas também têm RLS e `GRANT select` (princípio I), como segunda barreira e para
    os testes de isolamento: a cliente lê as próprias linhas; dona e gerência, as do
    salão; a profissional, as dela. Nenhuma tem `insert`, `update` nem `delete` para
    `authenticated` (`CLAUDE.md`, seção 7, regra 3).
  - Admin e suporte **não** leem a agenda nesta spec: não há tela do admin, e o recado pode
    ter dado de saúde. O admin lê o histórico (spec 001). A leitura auditada da agenda pelo
    admin (matriz da arquitetura) entra com o painel do admin, pelo padrão do ADR-0025.
- **Rationale**: uma política de linha não esconde colunas nem junta tabelas; a função
  devolve exatamente o que cada papel pode ver.

## R12. Histórico: um registro por ação

- **Decision**:
  - Triggers em `appointments`, `agenda_blocks` (só `block`) e `establishment_booking_rules`
    chamam `private.write_audit` (ADR-0025). Ações: `appointment.created`,
    `appointment.rescheduled`, `appointment.status_changed`,
    `appointment.reminder_changed`, `agenda_block.created`, `agenda_block.released`,
    `booking_rules.updated`.
  - Remarcar muda início e situação numa linha só e grava **um** registro
    (`appointment.rescheduled`, com a situação no antes e no depois). Pedido repetido (R6)
    não grava nada.
  - A condição de quem age ganha o valor `client` (FR-056 lista "cliente"): uma migration
    nova troca a `check` de `audit_log.actor_capacity` da spec 001, sem mexer nas linhas
    antigas. As funções definem a condição por `private.set_audit_context`; as tarefas
    agendadas gravam `system`.
  - Os blocos `time_off` (espelho das ausências da 004) não entram no histórico desta spec:
    a 004 decide o histórico das ausências (FR-056 dela).
- **Rationale**: o padrão já aceito (ADR-0025): nenhum caminho de escrita escapa do
  histórico, e a contagem "exatamente um" se prova por teste (SC-009).

## R13. Sincronia ao vivo: sinais pelo Broadcast do banco

- **Decision** (rascunho do **ADR-0029**):
  - Triggers chamam `realtime.send(payload, evento, tópico, private => true)` depois de
    cada mudança em agendamento, bloco, lista de espera e aviso entregue ou lido.
  - **Tópicos**: `client:<profile_id>` (todos os aparelhos da cliente),
    `agenda:<establishment_id>` (dona e gerência) e
    `agenda:<establishment_id>:<staff_member_id>` (a profissional). Mudança num bloco de
    quem atende em dois salões avisa também o tópico do outro salão, só com o dia e o id
    da profissional ("ocupado", FR-028).
  - **Só sinal, sem dado**: o payload leva o tipo, os ids e o dia local; nenhum nome,
    serviço ou recado. Quem recebe busca de novo pela função de leitura, que aplica as
    regras de acesso (FR-034). Combina com `watchChanges()` da spec 002, que já é
    `Stream<void>`.
  - **Quem ouve**: canais privados; uma política `select` em `realtime.messages` chama
    `private.can_listen_topic(realtime.topic())`, que confere a conta (não excluída,
    porque o `guard_request` da spec 003 não cobre o Realtime), o papel no salão e a
    profissional ligada. Ninguém tem política de `insert`: o app não transmite.
  - **Sem internet e de volta** (FR-031 a FR-033): o app busca de novo ao abrir a tela, ao
    voltar para o primeiro plano e quando o canal reconecta. Horários livres não são
    transmitidos: buscados de novo a cada abertura e conferidos ao confirmar.
  - **Meta de 5 s** (SC-005, CHK024): com as duas telas abertas e rede boa (Wi-Fi ou 4G),
    sinal em menos de 1 s mais a leitura (< 1 s); medido no E2E e no roteiro do dono.
  - O dono desliga "Allow public access" nas configurações do Realtime do projeto, para só
    os canais privados funcionarem (lista do dono).
- **Rationale**: Postgres Changes manda a linha inteira e não esconde coluna; o Broadcast
  com canal privado é o caminho que o Supabase recomenda para escala e autorização, e não
  pede pacote novo (`supabase_flutter` já assina canais privados).
- **Alternatives considered**: Postgres Changes direto em `appointments` (mandaria o
  recado e o motivo a quem lê a linha); consulta periódica a cada 5 s (gasto de API sem
  necessidade, bateria).
- **Conferir na implementação**: `realtime.send` e as políticas em `realtime.messages` na
  pilha local da CLI 3.2.0 e no projeto da nuvem. Plano B: tabela
  `public.realtime_signals` (tópico e hora, sem dado), na publicação `supabase_realtime`,
  com RLS pelo tópico, e Postgres Changes nela; uma limpeza de hora em hora apaga as
  linhas antigas.

## R14. Avisos: a agenda de envios fica no banco

- **Decision** (rascunho do **ADR-0030**):
  - `notifications` guarda cada aviso uma vez, sem depender do canal (Q2): para quem
    (cliente ou salão), de que tipo, sobre qual agendamento ou entrada, **quando deve
    sair** (`deliver_at`) e a situação (`scheduled`, `delivered`, `cancelled`). A chave
    `dedupe_key` única impede aviso repetido.
  - Os avisos nascem de triggers em `appointments` e `waitlist_entries`; as funções não
    sabem de aviso nenhum. Cancelar ou remarcar cancela o que estava agendado e agenda o
    novo na mesma transação (FR-047).
  - **Canal 1, a lista do app** (CLI-51): o aviso que já pode sair (o "Horário
    confirmado") é entregue na mesma transação; o agendado para depois (lembrete, vaga no
    silêncio), uma tarefa a cada minuto marca como entregue quando vence. Nos dois casos,
    título e texto em pt-BR e o sinal para o tópico da cliente. Não precisa de Edge
    Function nem de chave.
  - **Canais de fora** (e-mail agora; WhatsApp e push depois): para cada aviso entregue e
    cada canal ligado, uma linha em `notification_deliveries` (situação, tentativas,
    próxima tentativa, id do provedor, código curto do erro; sem endereço nem texto). A
    Edge Function `dispatch-notifications` pega as pendentes por
    `claim_notification_deliveries` (só `service_role`, `for update skip locked`),
    monta o e-mail e grava o resultado por `finish_notification_delivery`.
  - **Quem acorda a function**: a tarefa do minuto chama por `pg_net` só quando há envio
    pendente, com o endereço e o segredo no Vault, o mesmo padrão do `account-cleanup` da
    spec 003 (ADR-0027). Falha de um envio volta com espera crescente (1, 2, 4, 8 e 16
    minutos) e vira `failed` na sexta tentativa, sem segurar os outros canais (FR-050).
  - **E-mail pela API HTTP do Resend**, sem SDK, com o id do envio como chave de
    idempotência do Resend: uma repetição nunca manda dois e-mails.
  - **Teto diário**: `private.notification_channels.daily_cap` (padrão 80 e-mails por
    dia) guarda folga para os códigos de entrada, que dividem os 100 por dia do plano
    gratuito (Q2). Passou do teto, o envio fica `skipped` com `daily_cap`; o aviso continua
    na lista do app.
  - Registro de envio guardado por 90 dias (CHK036), depois apagado por uma tarefa diária.
- **Por que não `pgmq` aqui**: o FR-050 pede o registro de cada envio, então a tabela de
  envios existe de qualquer jeito; uma fila ao lado guardaria o mesmo estado duas vezes. É
  o mesmo raciocínio do R7 da spec 003. A fila entra onde ela é a peça certa: as vagas
  abertas da lista de espera (R16).
- **Alternatives considered**: um `pg_cron` por lembrete (milhares de tarefas, difícil
  cancelar); a Edge Function decidir quando cada lembrete sai (a regra sairia do banco);
  lembrete agendado no aparelho (pergunta da Q2, recusada: dependência nova e erra quando
  o salão cancela com o app fechado).

## R15. Lembrete: quando sai

- **Decision** (Q8, FR-045 a FR-047):
  - Antecedência inicial: a da preferência da conta (`profile_notification_preferences`,
    CLI-62), 24 h se ela nunca escolheu; trocável por agendamento (CLI-46).
  - Alvo = início − antecedência. Se o alvo já passou ao marcar, vale a próxima opção
    menor ainda no futuro (6 h, 2 h, 30 min); nenhuma se faltar menos de 30 min.
  - **Silêncio** (21h às 8h no fuso do salão, CHK016): alvo dentro dele vai para as 8h, se
    ainda faltar ao menos 30 min para o início; senão, para as 20h da véspera. Se as duas
    saídas já passaram (marcou às 22h para as 8h15), não há lembrete: o "Horário
    confirmado" acabou de chegar. Decisão sem fonte na spec; trocar custa uma linha.
  - **Presença junto** (Q3, CHK014): o pedido abre em início − 24 h (ou logo ao marcar,
    se faltar menos) e, como toda antecedência é ≤ 24 h, vai sempre no lembrete enquanto
    ela não confirmou.
  - **Remarcou depois de o lembrete sair** (CHK031): o antigo fica na lista; um novo é
    agendado para o horário novo, e o pedido de presença vale de novo.
  - O lembrete leva o endereço completo também de quem atende em casa (CHK008): ela já
    agendou (decisão de 23/11/2026).
- **Rationale**: a Q8 inteira, com a única lacuna (as duas saídas no passado) resolvida
  pelo menor incômodo.

## R16. Lista de espera: avisar todas, reservar para ninguém

- **Decision**:
  - `join_waitlist` grava uma entrada por dia escolhido (dentro do horizonte), com as
    linhas do pedido (mesmo formato do R4) e os períodos; entrar de novo no mesmo dia do
    mesmo salão troca o pedido e os períodos da entrada que já existe (idempotente).
  - **Vaga aberta** (CHK003): triggers põem uma mensagem na fila `pgmq`
    `agenda_openings` (salão, dia local ou "todos os dias", motivo) quando um bloco deixa
    de valer (cancelamento, remarcação, falta, bloqueio liberado, ausência retirada ou
    encurtada) e quando a 004 muda algo que pode abrir tempo (jornada ou horário do salão
    aumentados, fechamento retirado, feriado aberto, profissional ou serviço reativados,
    serviço ligado a mais uma profissional).
  - **A rodada** (tarefa a cada minuto, SC-007): lê a fila, agrupa por salão e dia e, para
    cada entrada ativa que serve (FR-042), calcula os horários livres do pedido nos
    períodos dela. Há aviso quando aparece um início que não estava no último aviso
    (`last_offered_slots`) e já passaram 5 minutos do último aviso dela (vagas juntas viram
    um, Q8, CHK013). Todas as entradas da rodada recebem o aviso com o mesmo `deliver_at`,
    e os envios de fora saem em ordem sorteada: ninguém é favorecida.
  - **Silêncio**: vaga do mesmo dia local sai na hora; de outro dia, às 8h (FR-044).
  - **Entrar com vaga já aberta**: um trigger na entrada nova roda a mesma conferência na
    hora (FR-044).
  - **"Quero a vaga"**: abre o agendamento com os serviços, a profissional e o dia da
    entrada (rota da spec 002 com o dia, [contracts/app.md](contracts/app.md)); a
    confirmação é o `book_appointment` de sempre, e quem confirma primeiro fica (FR-041).
  - **Vence** sozinha no fim do dia local (situação calculada na leitura, como o
    `effective_status` dos convites da spec 001), sem tarefa. Sai quando ela marca naquele
    salão naquele dia (R6), quando toca em "Sair", quando o salão é encerrado e quando a
    conta é excluída.
  - Entrada de serviço tirado do ar ou de profissional desativada (CHK032): fica, nunca
    serve e vence no fim do dia.
- **Rationale**: a fila tira o cálculo pesado da transação de quem cancelou (SC-004),
  repete sozinha se a tarefa falhar (tempo de invisibilidade da mensagem) e guarda o
  arquivo das vagas abertas para conferir um caso no beta.
- **Alternatives considered**: conferir a lista dentro do cancelar (deixa o cancelar lento
  e sem agrupamento); avisar uma por vez com prazo de resposta (contra o texto da V2,
  CLI-36 e CLI-51).

## R17. Texto dos avisos

- **Decision**:
  - O texto da lista do app é escrito pelo servidor, em pt-BR, na entrega
    (`private.notification_text`), como a spec 002 já previa ("os textos vêm prontos do
    servidor", `NotificationItem`). Hora sempre no fuso do salão, com nomes de dia e mês
    escritos na função (sem depender do idioma do banco).
  - O e-mail usa modelos HTML em `supabase/functions/dispatch-notifications/templates/`,
    revisados com a skill `design:ux-copy`.
  - Nenhum aviso leva o recado, dado de outra cliente ou o motivo interno do salão
    (FR-049). O e-mail ao salão leva serviço, dia, hora e profissional, sem o nome da
    cliente (pergunta **P9**); o salão vê quem é na agenda.
  - **Sem link para o app** nos e-mails desta spec: link que abre o app pede domínio e a
    chave fixa do APK `stg` da spec 003 (Android App Links). O e-mail diz "abra o app
    Horélia"; o e-mail ao salão leva o endereço da agenda na web, que não depende disso.
- **Rationale**: uma fonte só para o texto da lista e dos canais; nada pessoal fora do
  necessário.

## R18. Canais ligados e os textos da V2

- **Decision**:
  - `private.notification_channels` diz quais canais estão ligados (`in_app` sempre;
    `email` quando o dono ligar depois do domínio; `whatsapp` e `push` desligados). O dono
    liga com um comando no SQL Editor ([quickstart.md](quickstart.md#8-na-nuvem)).
  - `get_notification_channels()` devolve a lista ao app, que troca os textos da CLI-36 e
    da CLI-46 ("pela lista de notificações do app", "pelo app e por e-mail") sem prancha
    nova (Q2, CHK021).
  - As chaves de canal da CLI-62 (push, WhatsApp, e-mail desligado por padrão) esperam a
    spec de notificações (EP-07): nesta spec viram uma linha informativa com os canais
    ligados (pergunta **P8**). Só a antecedência padrão do lembrete é gravada de verdade.
- **Rationale**: a tela nunca promete um canal que não existe; ligar o e-mail não pede
  versão nova do app.

## R19. Próximo horário livre e os filtros por disponibilidade

- **Decision**:
  - `private.next_free_slot_for_staff(staff, p_now)`: o primeiro horário em que ela está
    livre para o **serviço mais curto que faz** (serviço ativo e visível; com opções, a
    opção mais curta; sem adicionais; com o intervalo de limpeza daquele serviço, CHK012),
    procurando dia a dia até o horizonte e parando no primeiro.
  - O do salão é o mais cedo da equipe visível. `private.has_free_slot_on(salão, dia)`
    responde "tem horário livre" para o filtro "Horário hoje" e para "Quando: amanhã" da
    CLI-13 (o app já tem `SearchWhen.today` e `tomorrow`; a 004 diz que os dois são desta
    spec, e o FR-009 só cita o primeiro, ajuste em [plan.md](plan.md#contradições-e-ajustes)),
    e para as sugestões "Com horário hoje por aqui" (CLI-15b).
  - Uma migration nova recria as funções de leitura pública da 004 (cartão do lugar, perfil,
    equipe, profissional e busca) com a **mesma forma**, preenchendo `next_free_slot`, os
    combinados do salão (`free_cancel_hours`, `late_tolerance_minutes`) e
    `accepts_no_preference`, e aplicando os dois filtros só na página de resultados
    (arquitetura, seção 10).
- **Rationale**: é a interface que a 004 deixa (campo vazio na leitura).
- **Conferir na implementação**: os 20 cartões em < 1,5 s (SC-003). Plano B:
  `private.next_free_slots` (um valor por profissional), recalculado por trigger quando um
  bloco da agenda dela muda e de 15 em 15 minutos para o tempo que passa.

## R20. Salão suspenso ou encerrado, e conta excluída

- **Decision**:
  - **Suspenso** (Q6): sem horário livre, sem agendamento novo, sem entrada na lista de
    espera (`establishment_unavailable`); os marcados continuam, a cliente ainda cancela,
    e a equipe continua vendo, cancelando e fechando. Sem aviso à cliente (CHK009): o
    detalhe do agendamento continua igual, "Remarcar" some (`place.accepts_bookings =
    false` na leitura, `Appointment.placeAcceptsBookings` no app) e o perfil do lugar mostra o estado de não encontrado.
  - **Encerrado** (Q6, NEG-08): uma migration nova recria `close_establishment` da spec 001
    para, antes de mudar a situação: cancelar pelo salão os horários que não começaram
    (condição `owner`, motivo `establishment_closed`), fechar pela regra da Q4 o que já
    começou e está aberto (condição `system`), tirar as entradas da lista de espera e
    deixar os avisos às clientes agendados. Depois disso o salão fica somente leitura. A
    tabela `notifications` não tem a guarda de "somente leitura", para os avisos de um salão
    encerrado ainda saírem.
  - **Conta excluída** (spec 003, FR-064): um trigger `after update` em `profiles`, quando
    `deleted_at` passa a ter valor (passo 12 da `private.erase_account` da spec 003), roda
    na mesma transação: cancela os horários futuros dela (condição `system`, motivo
    `account_deleted`), avisa cada salão, tira as entradas da lista de espera, apaga os
    avisos dela, apaga o recado de **todos** os agendamentos dela (pode ter dado de saúde,
    CHK035) e apaga a preferência de lembrete. Os atendimentos feitos ficam, sem nome e
    sem contato (R10).
  - **Coordenação com a spec 003** (pedido ao orquestrador): que `get_account_deletion_summary`
    e `private.account_data_export` chamem duas funções privadas que a 003 cria devolvendo
    zero e `{}` (`private.count_upcoming_appointments`, `private.export_agenda_data`), e que
    esta spec recria. Que a guarda de salão encerrado honre a marca `horelia.erasure` da
    exclusão também nas tabelas da agenda (apagar o recado num salão encerrado).
- **Rationale**: a exclusão continua tudo ou nada (FR-029 da 003) sem esta spec reescrever
  a função da 003.

## R21. App da cliente: o real atrás das mesmas interfaces

- **Decision**:
  - Implementações reais de `AvailabilityRepository`, `BookingRepository`,
    `AppointmentsRepository` e `NotificationsRepository`, cada uma com um serviço que só
    embrulha as funções do banco e o Realtime (ADR-0024, ADR-0019). Lista completa em
    [contracts/app.md](contracts/app.md).
  - Mudanças nas entidades, todas pequenas e listadas no contrato: `AppointmentStatus`
    ganha `noShow`, `cancelledByEstablishment` e `awaitingClose`; `Appointment` ganha
    `placeAcceptsBookings`; `NotificationKind` ganha `appointmentCancelledByEstablishment`;
    `NotificationItem` ganha o pedido da vaga (serviços, profissional e dia);
    `reschedule` ganha `acceptLate`; `BookingRoute` ganha o dia opcional.
  - O Início ganha o próximo horário e o "agendar de novo" reais por um use case
    `GetHomeFeed`, que junta o `HomeRepository` da 004 com o `AppointmentsRepository`
    (ADR-0024: use case quando junta dois repositórios).
  - **Demonstração até o fim**: a chave da Q12 da spec 004 escolhe, na subida do app, os
    repositórios reais de catálogo **e** de agenda juntos (os ids de um não existem no
    outro). Enquanto a 005 não estiver pronta, "Agendar" num salão real mostra "Em breve"
    (004). Com a 005 pronta, a chave liga para todos, e saem `DemoAvailability`,
    `DemoAppointments`, `DemoNotifications` e os três repositórios de demonstração. O
    `tools/quality/check_no_demo.sh` continua barrando o build de loja enquanto sobrar
    demonstração de outras specs (favoritos, avaliações).
  - **Avaliar** (EP-08) com dados reais: o botão leva ao "Em breve" de hoje até a spec de
    avaliações; o `review()` real responde `ConflictFailure(reviews_unavailable)`.
- **Rationale**: as telas da spec 002 ficam sem redesenho, como a spec pede.

## R22. Horélia Negócios na web: o mínimo da Q1

- **Decision**:
  - `apps/negocios` nasce agora: Flutter com o alvo web, MVVM (ADR-0024), rotas tipadas,
    ARB pt-BR, tokens e componentes do `horelia_ui`, `main_dev.dart` e `main_stg.dart`
    com `--dart-define-from-file` (só URL e chave publicável, ADR-0019). Android e iPhone
    depois do beta (ADR-0013).
  - **Regra de extração** (`CLAUDE.md`, seção 4): a conta da spec 003 (domínio e dados do
    `AuthRepository`, sessão) sai de `apps/cliente` para um pacote novo
    `packages/horelia_auth`, usado pelos dois apps. As telas de entrar não são divididas:
    o Negócios tem as dele, mínimas. O Realtime ganha um ajudante no `horelia_data`
    (`HoreliaRealtime.watch(tópico)`), também usado pelos dois.
  - **Entrar**: só código por e-mail no beta (pergunta **P5**): o Google na web precisa de
    endereço de volta cadastrado no Supabase e no Google, que a spec 003 decidiu não ter
    (R23 dela). A mesma conta da cliente entra (spec 001: conta global).
  - **2FA da dona** (`CLAUDE.md`, seção 13): pergunta **P4**.
  - **Três telas** (Q1): entrar e escolher o salão (com os convites pendentes para o e-mail
    dela, pergunta **P7**), a agenda do dia e da semana por profissional, ao vivo, e o
    detalhe do horário com as ações. Rotas e ViewModels em
    [contracts/app.md](contracts/app.md#horélia-negócios-na-web).
  - **Publicação**: pergunta **P6** (rascunho do **ADR-0031**). HTTPS, CSP com `self`,
    `wasm-unsafe-eval` e o endereço do Supabase (`https` e `wss`), recursos do Flutter
    servidos pelo próprio site (`--no-web-resources-cdn`), manifesto para instalar na tela
    inicial.
- **Rationale**: o mínimo que deixa a agenda igual nos dois lados (FR-029), no mesmo código
  que vai para as lojas depois.

## R23. Desenho das telas do salão antes do código

- **Decision**: uma rodada curta no Claude Design, numa página nova do canvas
  ("V2 · Negócios beta"), com o design system atual:
  - (Nota de 03/12/2026, achado F6: estas telas foram desenhadas como NGW-01 a NGW-04;
    NEG-01 a NEG-09 são decisões no `docs/product/decisions.md`.)
  - **NEG-01 Entrar** (e-mail, código) e **NEG-02 Escolher o salão** (lista de salões e
    convites pendentes): reaproveitam `HTextField`, `HCodeField`, `HButton`, `HListRow` e
    `HNotice`.
  - **NEG-03 Agenda**: dia em colunas por profissional na tela larga (a partir de 1024 px)
    e em lista por profissional no celular (390 px); semana em grade de 7 dias com os
    horários de cada um; escolha da profissional (dona e gerência), dia anterior e
    seguinte, "hoje", lista "ficou sem fechar".
  - **NEG-04 Detalhe do horário**: painel ao lado na tela larga, folha de baixo no
    celular; cliente (nome, WhatsApp discreto), serviços, quem atende, recado, situação,
    presença, marcas (fora do prazo, fora da jornada, profissional desativada, serviço fora
    do ar, fechado sozinho) e as ações permitidas; folhas de "Bloquear horário" (início,
    fim, recado), "Cancelar" (motivo) e a confirmação de "Faltou".
  - Estados de todas: carregando (DS-01), vazio, sem internet, erro e sem permissão
    (DS-06); foco pelo teclado (`focusRing`); leitor de tela (cada horário lido como
    "15:00 a 16:00, Maria, escova com Ana Paula, confirmado").
  - **Componentes novos** no `horelia_ui`, com golden: linha do tempo do dia
    (`HAgendaTimeline`), peça do horário (`HAgendaEntry`, com as variantes atendimento,
    limpeza, bloqueio, ausência, ocupado em outro lugar e sem fechar), célula da semana
    (`HAgendaWeekCell`) e o painel lateral responsivo (`HSidePanel`).
  - O dono aprova as quatro pranchas antes do código; o `design-system.md` (arquivo do
    orquestrador) ganha a seção dos componentes.
- **Rationale**: Q1 aprovada com "uma rodada curta de desenho", e a regra de DoR
  ("design ou componente definido").

## R24. Testes

- **Decision**:
  - **pgTAP** por migration, na faixa 120 a 139 (conferir com a numeração da 004), mais
    uma seção por tabela com `establishment_id` em `070_isolation`. Tabelas de casos para
    o cálculo (SC-002): jornada, pausa, compromissos, sequência, "sem preferência",
    antecedência, horizonte, feriado, fechamento, intervalo de limpeza, outro salão da mesma
    profissional, horário de verão e meia-noite.
  - **Concorrência** (SC-001, WORKFLOW 4.2): o pgTAP não abre duas conexões. Um roteiro em
    `supabase/tests/concurrency/` abre 10 sessões `psql` ao mesmo tempo contra a pilha
    local, cada uma agindo como uma pessoa (papel e claims como a API), em cada combinação
    da spec (duas clientes; cliente e bloqueio do salão; dois salões da mesma
    profissional; remarcar e marcar; aviso da lista e cliente comum), e confere que
    exatamente uma passou. Roda no job Supabase do CI, depois do pgTAP.
  - **Desempenho** (SC-003, SC-004, CHK023): `supabase/tests/bench/` gera 25 salões, 10
    profissionais cada, jornadas de 9h às 19h com almoço e 60 dias com 60% da agenda ocupada,
    e mede com `explain analyze` o dia, o mês, 20 cartões, a confirmação, a remarcação e o
    cancelamento. Roda sob demanda, não em todo push.
  - **App**: unitário dos mapeadores e repositórios (servidor falso), ViewModel com
    `bloc_test` em todos os estados, widget de cada tela tocada (estados novos), golden dos
    componentes novos; os casos do WORKFLOW 4.5 por ação no [plan.md](plan.md#testes).
  - **Ponta a ponta** (Patrol, ADR-0026, contra a pilha local): agendar, cancelar,
    remarcar, lista de espera e sem internet no Android; e o caso cruzado "a cliente marca
    no app e o salão vê na agenda da web em até 5 s", com o teste da web em
    `integration_test` no Chrome (`flutter drive`, só o SDK e o Chrome que o runner já tem).
    Plano B, se os dois juntos ficarem instáveis no CI: cada lado com o outro feito por
    chamada direta às funções do banco.
- **Rationale**: o `WORKFLOW.md` (4.2 e 4.5) e o SC-001 pedem a disputa real, que só
  várias conexões provam.

## R25. Métricas do beta

- **Decision**:
  - **SC-011**: `get_attendance_metrics(salão, ano, mês)` para a dona e o admin: marcados,
    concluídos, faltas, cancelados pela cliente (dentro e fora do prazo), cancelados pelo
    salão, taxa de faltas e de cancelamento tardio. O admin vê todos os salões por
    `private.attendance_metrics_all(ano, mês)` no SQL Editor.
  - **SC-012**: `private.agenda_consistency_report(semana)` roda as duas leituras (a do
    salão e a da cliente) para cada agendamento da semana e lista as diferenças de
    situação, dia, hora ou profissional; o esperado é zero, por construção. O dono roda
    toda semana do beta e confere um salão na tela.
- **Rationale**: o CHK022 pede de onde vem cada número e quem mede.

## Respostas aos itens do checklist da spec

| Item | Onde fica resolvido |
|---|---|
| CHK001 | R4 (limpeza só depois do último serviço da profissional) |
| CHK002 | R4 (dia aberto) |
| CHK003 | R16 (lista fechada de motivos de vaga) |
| CHK004 | [data-model.md](data-model.md#avisos-tipo-quem-recebe-e-quando) (tabela dos avisos) |
| CHK005 | [contracts/rpc-salao.md](contracts/rpc-salao.md) (`get_salon_agenda`) e R10 |
| CHK006 | R10 |
| CHK007 | pergunta **P3** |
| CHK008 | R15 |
| CHK009 | R20 |
| CHK010 | "na hora" = no mesmo `commit`; a próxima leitura já não oferece o horário. Os 5 s são a tela do outro lado (R13) |
| CHK011 | R5 |
| CHK012 | R19 |
| CHK013 | R16 |
| CHK014 | R15 |
| CHK015 | R9 |
| CHK016 | R15 e R16 (fuso do salão; "mesmo dia" é o dia local do horário igual ao dia local do envio) |
| CHK017 | [data-model.md](data-model.md#máquina-de-situações) (tabela completa, com exclusão da conta e encerramento) |
| CHK018 | R6 e R7 (sempre o prazo congelado; a revisão mostra o do salão, que é o que será congelado) |
| CHK019 | R8 e pergunta **P10** |
| CHK020 | o fechamento automático e o encerramento são transições da tabela, feitas pelo sistema ou pela dona; nada muda por mudança de catálogo (R20) |
| CHK021 | R18 |
| CHK022 | R25 |
| CHK023 | R24 (bench) |
| CHK024 | R13 |
| CHK025 | R6 e R24 (o aviso não reserva; quem confirma primeiro fica) |
| CHK026 | R6 |
| CHK027 | R7 (os dois precisam caber; senão o horário não aparece) |
| CHK028 | R16 (a entrada sai só no mesmo salão e dia) |
| CHK029 | ela marca como cliente, com a conta dela; o horário de cliente não bloqueia a agenda dela como profissional, e escolher a si mesma como profissional é permitido (sem regra a mais) |
| CHK030 | o instante guardado não muda; a hora mostrada segue a base de fusos do Postgres e do app (ADR-0016) |
| CHK031 | R15 |
| CHK032 | R16 |
| CHK033 | R8 e R16 (falta libera e gera vaga) |
| CHK034 | R13 e [contracts/policies.md](contracts/policies.md) |
| CHK035 | R8, R10 e R20 (recado: cliente e equipe com acesso ao horário; guardado com o agendamento; apagado na exclusão da conta) |
| CHK036 | R14 |
| CHK037 | [plan.md](plan.md#testes) (as etiquetas novas seguem o DS-06 e entram nos testes de fonte ampliada e leitor de tela) |
| CHK038 | [contracts/entradas-da-004.md](contracts/entradas-da-004.md) |
| CHK039 | sem domínio: só a lista do app; sem as telas do salão: o banco e as funções funcionam e se provam por pgTAP |
| CHK040 | já está na spec (cada Qn aponta os requisitos) |

## Dependências novas (cada uma com ADR)

| Dependência | Onde | Para quê | Alternativa descartada | ADR |
|---|---|---|---|---|
| extensão `pg_net` e Vault | banco | a tarefa do minuto acordar a `dispatch-notifications` (R14) | workflow agendado no GitHub | ADR-0027 (spec 003, reaproveitado) |
| `npm:zod`, `jsr:@supabase/supabase-js`, ação do Deno no CI | `supabase/functions` | validar a entrada e chamar as funções `service_role` | validação à mão; `fetch` no PostgREST | ADR-0027 (reaproveitado) |
| `patrol`, `patrol_cli`, ação do emulador | `apps/cliente` (dev) e CI | ponta a ponta no Android | só `integration_test` | ADR-0026 (reaproveitado) |
| Broadcast do Realtime com canais privados | banco e apps | sincronia ao vivo só com sinais (R13) | Postgres Changes; consulta periódica | **ADR-0029** (decisão sem pacote novo) |
| API HTTP do Resend (sem SDK) e a agenda de envios | `dispatch-notifications` | e-mail dos avisos (R14) | SDK do Resend; Edge Function decidir o horário | **ADR-0030** (sem pacote novo; o Resend já é da pilha) |
| hospedagem da web do Negócios e a ferramenta de publicação | CI e conta do dono | publicar a agenda do salão (R22) | Firebase Hosting; Netlify | **ADR-0031** (pergunta P6) |

Nenhum pacote Dart novo nos apps: o Negócios usa os mesmos do app da cliente (ADR-0020) e o
`timezone` do `horelia_core` (ADR-0016). `packages/horelia_auth` é código nosso, não
dependência (muda o `CLAUDE.md`, seção 4). Se a P11 (Sentry nas functions) for "incluir
agora", entra o ADR-0032 para `npm:@sentry/deno`.

## Rascunho do ADR-0029: sincronia ao vivo por sinais do banco

> **Status**: proposto (plano da spec 005) · **Data**: 23/11/2026
>
> **Contexto.** A spec 005 pede que uma mudança num agendamento apareça no outro lado em
> até 5 s (FR-030), que ninguém receba mudança que não poderia ler (FR-034) e que o app
> nunca guarde ação para depois. O recado pode ter dado de saúde, e o motivo do salão é
> interno. O Supabase tem dois jeitos: Postgres Changes (manda a linha) e Broadcast
> (mensagem livre num tópico), este com canais privados autorizados por RLS em
> `realtime.messages`.
>
> **Decisão.**
> - Triggers mandam `realtime.send` com **sinais**: tipo, ids e dia local, nunca dado
>   pessoal.
> - Tópicos `client:<profile>`, `agenda:<salão>` e `agenda:<salão>:<profissional>`, só
>   privados, autorizados por `private.can_listen_topic` numa política de `realtime.messages`.
> - Quem recebe o sinal busca de novo pela função de leitura, que aplica as regras de
>   acesso. O app também busca ao abrir, ao voltar ao primeiro plano e ao reconectar.
> - Horários livres não são transmitidos.
> - O projeto desliga o acesso público do Realtime.
>
> **Alternativas.** Postgres Changes em `appointments` (manda colunas que nem todos podem
> ver); consulta periódica (gasto de API e bateria); tabela de sinais com Postgres Changes
> (plano B, se o Broadcast do banco não estiver disponível).
>
> **Consequências.** Uma busca a mais por mudança, barata no volume do beta. Toda tabela
> nova que muda a agenda manda o sinal no trigger dela. O Realtime não passa pelo
> `guard_request` da spec 003, por isso a política confere a conta excluída.

## Rascunho do ADR-0030: avisos agendados no banco, canais em ordem

> **Status**: proposto (plano da spec 005) · **Data**: 23/11/2026
>
> **Contexto.** Lembretes, confirmações, vagas da lista de espera e avisos ao salão
> precisam sair uma vez, na hora certa, sem depender do canal, com registro de cada envio
> (FR-046 a FR-050). Hoje só existe a lista do app; o e-mail depende do domínio; WhatsApp e
> push vêm depois (Q2). O plano gratuito do Resend tem 100 e-mails por dia, divididos com
> os códigos de entrada.
>
> **Decisão.**
> - `notifications` guarda cada aviso com a hora de sair; triggers da agenda criam,
>   cancelam e refazem.
> - Uma tarefa do `pg_cron` a cada minuto entrega na lista do app e cria um envio por
>   canal ligado em `notification_deliveries`.
> - A Edge Function `dispatch-notifications`, acordada por `pg_net` só quando há envio
>   (ADR-0027), manda o e-mail pela API HTTP do Resend com chave de idempotência, repete
>   com espera crescente e grava o resultado.
> - Canais ligados numa tabela privada que o dono muda; teto diário de e-mails.
> - Fila `pgmq` só para as vagas abertas da lista de espera.
>
> **Alternativas.** Uma tarefa do `pg_cron` por lembrete; a Edge Function decidir o
> horário; `pgmq` também para os envios (estado em dobro); lembrete agendado no aparelho.
>
> **Consequências.** WhatsApp e push entram como canais novos na mesma tabela, sem mudar
> a agenda. Os textos da lista do app ficam numa função do banco e mudam por migration.
> O dono acompanha o volume diário do Resend e sobe de plano perto de 25 agendamentos por
> dia.

## Rascunho do ADR-0031: Horélia Negócios publicado na web no beta

> **Status**: proposto (plano da spec 005; depende da resposta da P6) · **Data**: 23/11/2026
>
> **Contexto.** O ADR-0013 põe o Negócios só na web no beta e deixa a hospedagem para a
> Fase 4. A spec 005 (Q1) antecipa a agenda do salão, que precisa de HTTPS, cabeçalhos de
> segurança (CSP) e publicação sem passo manual.
>
> **Decisão** (recomendada).
> - **Cloudflare Pages**, plano gratuito: HTTPS e endereço `*.pages.dev` antes do domínio,
>   cabeçalhos pelo arquivo `_headers`, domínio próprio depois.
> - O `main.yml` ganha o job `negocios-web`: `flutter build web --no-web-resources-cdn`
>   com o `config/stg.json` do Environment `staging` e a publicação pelo `wrangler`,
>   fixado no `package.json` da raiz (ADR-0014), com o token do Cloudflare como segredo do
>   Environment.
> - CSP: `default-src 'self'`; `script-src 'self' 'wasm-unsafe-eval'`; `connect-src
>   'self'` mais o endereço do Supabase em `https` e `wss`; `img-src 'self'` mais o
>   Storage; `frame-ancestors 'none'`.
>
> **Alternativas.** Firebase Hosting (adianta a conta do Firebase, que o ADR-0023 deixou
> para o push); Netlify (parecido, com menos minutos de build grátis); GitHub Pages (sem
> cabeçalhos próprios, sem CSP).
>
> **Consequências.** Uma conta e um token a mais para o dono. A publicação de produção
> espera o projeto de produção do Supabase (ADR-0021).
