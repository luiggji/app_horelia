# Feature Specification: Horélia Negócios: marcar para a cliente e ficha da cliente

**Feature Branch**: `008-negocios-agendar-e-clientes` (sem branch do Spec Kit: trunk-based, `CLAUDE.md` seção 10; o rascunho sobe em `docs/008-negocios-agendar-e-clientes`)

**Created**: 02/12/2026

**Status**: aprovada pelo dono em 02/12/2026 ("como recomendado"). As 8 escolhas de
[`checklists/escolhas-do-dono.md`](checklists/escolhas-do-dono.md) foram respondidas com a
opção A, e o texto já traz a regra decidida de cada uma, citada como "(escolha N)".

**Input**: User description: "Spec 008: Horélia Negócios, marcar para a cliente e ficha da
cliente. O salão põe um horário na agenda sozinho, para uma cliente que tem conta na Horélia
ou para uma que não usa o app (só nome e celular), inclusive como encaixe num horário que as
regras públicas não ofereceriam, dentro de limites. O salão remarca e cancela o que marcou e
fecha o atendimento. A ficha da cliente no salão: lista e busca, nome, celular, histórico
naquele salão e uma observação privada; como a ficha sem conta se liga à conta quando ela se
cadastra; quem no salão vê e edita. O que a cliente vê no app quando o salão marca para ela,
e os avisos. É a fatia que faz da agenda da Horélia a única agenda do salão."

**Fase**: Fase 4 do `docs/ROADMAP.md` ("Agenda do dia e da semana em tempo real, encaixe,
bloqueios" e "Ficha da cliente e cadastro de cliente sem app") · **Feature**: FT-08 Marcar
pelo salão e ficha da cliente

**Fontes**: `CLAUDE.md` (seções 1, 6 com as regras de fluxo 13 a 17, 7 com as regras 3, 4,
11 e 12, 8, 13, 15, 16 e 17), constitution (princípios I, II, IV, V, VI, VII e IX), ADR-0006
(blocos de agenda), ADR-0010 (sem pagamento no app), ADR-0011 (login e celular sem
conferência), ADR-0013 (Negócios na web), ADR-0019 (erros), ADR-0027 (exclusão por
anonimização), ADR-0030 (avisos), `docs/architecture/ARCHITECTURE.md` (seção 3.1 e a matriz
de papéis da seção 5), `docs/product/decisions.md` (PER-01, PER-06, PER-07, PER-08, linha
AGP e linha CRM da seção 6), `docs/product/planos.md` (seção 5), `docs/research/appbarber/`
(`04-feature-map.md` e `06-rea-para-horelia.md`, backlog "Negócios"), specs 001 (papéis,
suspensão e encerramento), 003 (FR-020, FR-034, cópia dos dados), 005 (Q1, Q5, Q6, Q7, Q8,
FR-016, FR-020, FR-022 a FR-029, FR-052, FR-056, FR-061 a FR-065, "Fora do escopo"), 006
(push e preferências) e 007 (estrutura e tom), e o que já existe no banco e no Horélia
Negócios (seção [O que já existe](#o-que-já-existe-e-o-que-falta)).

## Contexto

Hoje o Horélia Negócios, na web, deixa a equipe entrar, escolher o salão e ver a agenda do
dia e da semana ao vivo (telas NGW-01 a 04, spec 005). No detalhe de um horário, a equipe
cancela com motivo, marca "concluído" ou "faltou" e bloqueia ou libera um intervalo com um
recado. O que o salão **não** consegue:

- **Pôr uma cliente na agenda.** Quem liga, manda WhatsApp ou chega no balcão vira um
  "bloqueio com recado" ("Maria, escova, pelo WhatsApp"): sem cliente de verdade, sem
  histórico, sem lembrete e sem aparecer no app da cliente que tem conta.
- **Mudar um horário.** Para trocar o dia ou a profissional, o salão cancela e pede para a
  cliente marcar de novo (spec 005, premissa "O salão não remarca no MVP").
- **Saber quem é a cliente.** A ficha existe no banco desde a spec 005, mas só nasce quando
  a cliente marca pelo app, só guarda a ligação com a conta e não tem tela. Não há lista,
  busca, histórico nem observação, e não existe ficha de quem não usa o app.

Sem isso, o salão mantém o caderno ou o sistema antigo ao lado da Horélia, e as duas agendas
divergem. A meta desta spec é que **a agenda da Horélia seja a única agenda do salão**: tudo
que o salão marca, de qualquer jeito, entra nela, e a regra de nunca marcar duas vezes o
mesmo horário vale para tudo (constitution, princípio II; ADR-0006).

A pesquisa do AppBarber mostrou que salões da cidade do beta já usam um sistema com
cadastro de clientes, e que trocar de sistema não pode custar a lista de clientes
(`06-rea-para-horelia.md`, backlog "Negócios"). Esta spec cria a ficha e o cadastro sem
app; a importação por planilha fica para a spec seguinte (ver [Fora do escopo](#fora-do-escopo)).

### O que já existe e o que falta

| Parte | No banco (spec 005) | No Horélia Negócios | Nesta spec |
|---|---|---|---|
| Ver a agenda do dia e da semana, ao vivo, por papel | existe | usa | mostra a origem "pelo salão" e o encaixe |
| Detalhe do horário com histórico e ações liberadas pelo servidor | existe | usa | ganha "Remarcar" e o link para a ficha; as listas da 009 (prévia e "Para decidir") abrem o detalhe da NGW-04, e o "Remarcar" aparece ali sem tela nova |
| Bloquear e liberar intervalo com recado | existe | usa | continua igual; o recado deixa de ser o jeito de registrar cliente |
| Cancelar pelo salão, com motivo | existe | usa | vale também para o que o salão marcou |
| Concluído, faltou e correção em 7 dias | existe | usa (corrigir: só o que o servidor libera) | vale também para o que o salão marcou |
| Folga, férias e ausência | existe | não usa | fica com a spec 009 |
| Regras da agenda do salão | existe (hoje só o admin muda, a pedido) | não usa | fica com a spec 009 (NGW-13) |
| Faltas e cancelamentos do mês | existe | não usa | a ficha mostra os números **da cliente**; o painel do salão fica para depois |
| Marcar pelo salão | **falta**: o agendamento só nasce pelo app, a origem só tem "app" | falta | US-080 a US-082 |
| Remarcar pelo salão | **falta** | falta | US-083 |
| Ficha sem conta (nome e celular digitados pelo salão) | **falta**: toda ficha exige uma conta | falta | US-081 e US-084 |
| Lista, busca, histórico e observação da ficha | **falta** | falta | US-084 |
| Ficha sem conta que passa a ser da conta | **falta** | falta | US-086 |
| O que a cliente vê quando o salão marca para ela | **falta** (o aviso de "confirmado" existe, para o que ela marca) | n/a | US-085 |

### Divisa com as specs 005, 009 e 010

| A spec | cuida de | Esta spec cuida de |
|---|---|---|
| 005 (agenda e agendamento) | horários livres pelas regras públicas, marcar pelo app, situações e transições, bloqueio, cancelar e fechar pelo salão, avisos e lembretes, ao vivo | marcar e remarcar **pelo salão**, o encaixe, a ficha com e sem conta, a origem do agendamento, o aviso de "horário marcado pelo salão" e de "horário mudado pelo salão" |
| 009 (serviços, equipe e horários pelo salão, escrita em paralelo) | o salão editar serviços, equipe, jornadas, folgas e (se a 009 levar) as regras da agenda | usa o que a 009 entregar como entrada; não edita nada disso |
| 010 (primeiros passos, acesso da equipe e publicação na web) | convidar a equipe, dar e tirar papéis, a publicação do Negócios na web (HTTPS, instalação, aviso no navegador), o segundo fator da dona e da gerência | usa os papéis que existem hoje (dona, gerência, profissional) |

## Clarifications

### Session 2026-12-02

Respostas do dono às 8 escolhas (todas "como recomendado", opção A), já escritas no texto. A
passada do `/speckit-clarify` foi feita sem perguntas novas ao dono: o que ainda era aberto
virou decisão técnica no `research.md` ou escolha do plano em
[`checklists/escolhas-do-plano.md`](checklists/escolhas-do-plano.md), nunca regra nova aqui.

- Q: Até onde vai o encaixe? → A: qualquer minuto livre, sem passo, antecedência, horizonte
  nem limite por cliente; fora da jornada ou em dia fechado, com confirmação a mais e a marca
  "fora da jornada"; recusado no passado, com profissional desativada ou que não faz o
  serviço, serviço fora do ar ou a cliente com outro horário no mesmo salão (escolha 1).
- Q: O que é preciso para criar a ficha de quem não usa o app? → A: nome e celular
  obrigatórios; um celular só em uma ficha sem conta por salão (escolha 2).
- Q: Como a ficha sem conta passa a ser da conta? → A: o salão pede, a cliente aceita no app;
  7 dias para responder, novo pedido só depois de 30 dias (escolha 3).
- Q: Quem vê e mexe na ficha? → A: dona e gerência, todas; profissional, só as das clientes
  dela, com o histórico dela, lendo e editando a observação (escolha 4). A spec 010 confirmou
  em 02/12/2026 que não há papel de recepção separado: a recepção usa o papel de gerência.
- Q: Como o salão acha uma cliente com conta? → A: só entre as fichas que já tem; o Negócios
  nunca diz se alguém tem conta (escolha 5).
- Q: O que a cliente com conta vê quando o salão marca? → A: o horário direto em Próximos, com
  "Marcado pelo salão", e o aviso em "Confirmações e lembretes" (escolha 6).
- Q: O que o salão muda ao remarcar? → A: dia, hora e profissional de cada serviço; os
  serviços ficam (escolha 7).
- Q: A observação entra na cópia dos dados? → A: sim, com o aviso no Negócios (escolha 8).

## User Scenarios & Testing *(mandatory)*

As histórias valem para o Horélia Negócios na web (telas novas, sem prancha ainda: ver
[O que o dono configura fora do código](#o-que-o-dono-configura-fora-do-código)) e, na US-085
e na US-086, para o app da cliente (telas da spec 002, sem redesenho, com os avisos do DS-06).
Cada uma é provada pelos testes do banco, de ViewModel, de tela e de fluxo da `WORKFLOW.md`
(4.5) que se aplicam.

Os exemplos usam o Studio Bela Flor (fuso `America/Sao_Paulo`, passo de 30 min, jornada das
9h às 19h, fechado no domingo) e estas pessoas:

- **Marta**, dona do Studio Bela Flor, que também atende;
- **Carla**, da recepção, com o papel de gerência (no banco, "gerência e recepção" são o
  mesmo papel: PER-01, `ARCHITECTURE.md` seção 5);
- **Juliana**, profissional de unhas, com login;
- **Lívia**, cliente com conta, que já marcou pelo app no Studio Bela Flor;
- **Dona Cida**, cliente que não usa o app e marca por telefone.

### User Story 1 - Marcar para uma cliente que já é do salão (Priority: P1) · US-080

A Lívia manda um WhatsApp para o salão pedindo uma manicure na quinta às 14h. A Carla abre
o Horélia Negócios, escolhe "Marcar", acha a Lívia pelo nome, escolhe o serviço, a Juliana e
o horário, e confirma. O horário aparece na agenda da Juliana e no app da Lívia.

**Why this priority**: é a ação que falta para o salão parar de usar o caderno. Sem ela, todo
pedido que chega por fora do app vira um bloqueio sem cliente.

**Independent Test**: com a Lívia e a Dona Cida já com ficha no salão, a Carla, a Marta e a
Juliana marcam cada uma um horário, conferindo a agenda, o app da Lívia e o histórico; depois
tentam marcar por cima de um horário ocupado.

**Acceptance Scenarios**:

1. **Dado** a Carla no Horélia Negócios, **Quando** ela escolhe "Marcar", **Então** começa
   pela cliente: busca pelo nome ou pelo celular entre as fichas do salão, ou "Cliente nova"
   (US-081).
2. **Dado** a Lívia escolhida, **Quando** a Carla escolhe um ou mais serviços, a profissional
   de cada um (ou "sem preferência") e o dia, **Então** vê os horários livres do dia, calculados
   como no app (spec 005, FR-003 a FR-005), e a opção de encaixe (US-082).
3. **Dado** um horário livre escolhido, **Quando** a Carla confirma, **Então** o agendamento
   nasce confirmado, com a origem "pelo salão" e quem marcou, o horário sai dos horários
   livres de todo mundo no mesmo instante e aparece na agenda em até 5 s.
4. **Dado** que a Lívia tem conta, **Então** o horário aparece nos Agendamentos dela e ela
   recebe o aviso "horário marcado pelo salão" (US-085).
5. **Dado** a Carla na revisão, **Quando** escreve um recado interno ("prefere esmalte
   claro"), **Então** o recado fica no horário para a equipe e nunca vai para o aviso nem para
   o app da cliente.
6. **Dado** que outra pessoa pegou o horário enquanto a Carla escolhia, **Quando** ela
   confirma, **Então** recebe "horário indisponível" com até três horários livres mais
   próximos, e nada fica marcado (spec 005, FR-021).
7. **Dado** a Juliana (profissional), **Quando** ela marca, **Então** só consegue pôr
   horários na própria agenda, e só vê as fichas a que tem acesso (escolha 4).
8. **Dado** a confirmação tocada duas vezes, ou a rede que cai e volta, **Então** nasce um
   agendamento só (spec 005, FR-018).
9. **Dado** um salão suspenso ou encerrado, **Quando** alguém tenta marcar, **Então** é
   recusado com o motivo (spec 005, FR-059 e FR-060).

---

### User Story 2 - Marcar para uma cliente nova que não usa o app (Priority: P1) · US-081

A Dona Cida liga pela primeira vez. A Carla escolhe "Cliente nova", digita o nome e o
celular, e segue para marcar. A ficha da Dona Cida nasce ali, sem conta na Horélia.

**Why this priority**: boa parte das clientes de um salão de cidade pequena não vai baixar o
app no começo. Sem ficha para elas, a agenda da Horélia nunca é a única.

**Independent Test**: criar a ficha da Dona Cida marcando um horário; criar de novo com o
mesmo celular; criar com celular inválido; conferir que nada disso cria conta nem manda
mensagem.

**Acceptance Scenarios**:

1. **Dado** "Cliente nova", **Quando** a Carla digita o nome e o celular (escolha 2) e
   segue, **Então** a ficha nasce no Studio Bela Flor, marcada "sem app", e o agendamento é
   feito como na US-080.
2. **Dado** um celular que já está numa ficha do salão, **Quando** a Carla digita, **Então**
   vê "Já existe uma ficha com este celular: Dona Cida" e usa a ficha existente; o salão não
   ganha duas fichas sem conta com o mesmo celular.
3. **Dado** um celular que é de uma conta da Horélia que nunca marcou no salão, **Então** o
   Negócios não revela que a conta existe: a ficha nasce sem conta, como qualquer outra
   (escolha 5; spec 003, FR-020).
4. **Dado** um celular em formato inválido ou um nome vazio, **Então** a tela mostra o erro no
   campo, sem perder o que foi digitado.
5. **Dado** a ficha criada, **Então** a Dona Cida não recebe nenhuma mensagem da Horélia
   (não há WhatsApp nem e-mail para quem não tem conta no MVP); o detalhe do horário mostra o
   link para a equipe abrir a conversa com ela no WhatsApp do próprio salão.
6. **Dado** que a criação da ficha deu certo e o horário foi pego por outra pessoa, **Então**
   a ficha continua criada, o que foi escolhido continua na tela, e a Carla escolhe outro
   horário.

---

### User Story 3 - Encaixe fora das regras públicas (Priority: P1) · US-082

A Dona Cida pede para vir às 8h30 de sábado, antes de o salão abrir, e a Marta topa. Ou a
Lívia pede para vir daqui a 10 minutos, quando o app só oferece horários com 30 min de
antecedência. O salão encaixa, sem nunca pôr dois atendimentos ao mesmo tempo na mesma
profissional.

**Why this priority**: o salão aceita pedidos que o app recusaria (horário quebrado, cliente
de última hora, dia especial) e, se a Horélia não deixar, eles voltam para o caderno.

**Independent Test**: para cada limite da escolha 1, tentar o encaixe com cada papel,
conferindo o que passa, o que pede confirmação e o que é recusado; e tentar encaixar por
cima de um horário ocupado.

**Acceptance Scenarios**:

1. **Dado** a escolha do horário, **Quando** a Carla escolhe "Encaixe", **Então** pode
   digitar qualquer hora de início, fora do passo do salão, e o fim sai da duração dos
   serviços (escolha 1).
2. **Dado** um início dentro da antecedência mínima ou além do horizonte das regras do salão,
   **Então** o encaixe é aceito (escolha 1).
3. **Dado** um início fora da jornada da profissional ou num dia em que o salão não abre,
   **Então** a tela pede uma confirmação a mais ("Fora da jornada da Juliana. Marcar mesmo
   assim?"), e o horário aparece na agenda com a marca "fora da jornada" (escolha 1).
4. **Dado** um intervalo que cruza um atendimento, um bloqueio, uma folga ou o tempo da
   profissional em outro salão, **Quando** a Carla confirma, **Então** é recusado, mostrando o
   que atrapalha (o de outro salão só como "ocupado"), e nada é marcado. Encaixe por cima não
   existe (constitution, princípio II; ADR-0006).
5. **Dado** um início no passado, **Então** é recusado (escolha 1).
6. **Dado** a Lívia, que já tem três horários futuros no salão, **Quando** a Carla encaixa
   mais um, **Então** o limite de horários por cliente das regras do salão não se aplica ao
   que o salão marca (escolha 1).
7. **Dado** a Lívia com outro horário no Studio Bela Flor no mesmo intervalo, **Então** o
   encaixe é recusado, mostrando o horário dela; um horário dela em outro salão não é
   conferido nem revelado (escolha 1).
8. **Dado** uma profissional desativada, ou que não faz o serviço, ou um serviço tirado do ar,
   **Então** o encaixe é recusado com o motivo.

---

### User Story 4 - Ficha da cliente: lista, busca, histórico e observação (Priority: P1) · US-084

A Marta abre "Clientes", procura "cida", abre a ficha da Dona Cida e vê o celular, quantas
vezes ela veio, a última visita, as faltas, a lista dos atendimentos e a observação "alérgica
a perfume forte, prefere a Juliana". Dali ela marca um novo horário.

**Why this priority**: o histórico e a observação são o que o caderno tem e a Horélia ainda
não. É o segundo motivo para o salão largar o caderno.

**Independent Test**: com 300 fichas (com e sem conta) num salão e outras 300 em outro, cada
papel lista, busca por nome com e sem acento e por pedaço do celular, abre fichas a que tem e
não tem acesso, e edita a observação.

**Acceptance Scenarios**:

1. **Dado** a lista de clientes, **Então** cada linha mostra o nome, o celular, se tem o app
   ou não, e a última visita, com a mais recente primeiro; carregando, o esqueleto de lista;
   sem nenhuma ficha, um estado vazio com "Marcar para uma cliente"; sem internet, o erro com
   "Tentar de novo".
2. **Dado** a busca, **Quando** a Marta digita "cida", "Cída" ou "9876", **Então** vê as fichas
   do salão cujo nome ou celular contém o texto, sem diferença de acento e de maiúscula.
3. **Dado** a ficha aberta, **Então** mostra nome, celular com o link para abrir a conversa no
   WhatsApp do salão, "tem o app" ou "sem app", desde quando é cliente, os números (atendimentos
   concluídos, faltas, cancelamentos pela cliente e pelo salão) e a lista dos agendamentos no
   salão, do mais novo para o mais antigo, com dia, serviços, profissional e situação; cada
   item abre o detalhe do horário.
4. **Dado** a ficha, **Quando** a Marta escreve ou muda a observação, **Então** ela fica
   guardada com quem mudou e quando, é vista só por quem tem acesso à ficha (escolha 4) e
   tem um limite de tamanho, com o aviso de que a cliente pode pedir uma cópia do que está
   escrito ali (escolha 8).
5. **Dado** a ficha da Dona Cida (sem app), **Quando** a Marta corrige o nome ou o celular,
   **Então** a ficha muda, e o histórico registra a mudança; **Dado** a ficha da Lívia (com o
   app), **Então** o nome e o celular são os da conta dela e o salão não os muda.
6. **Dado** a Juliana (profissional), **Então** vê só as fichas das clientes que ela atendeu
   ou vai atender, e, no histórico, só os atendimentos dela (escolha 4).
7. **Dado** a ficha, **Quando** a Marta toca em "Marcar", **Então** o fluxo da US-080 começa com
   a cliente já escolhida.
8. **Dado** uma pessoa de outro salão, **Quando** tenta ler ou mudar a ficha por qualquer
   caminho, **Então** é recusada, sem saber se a ficha existe.
9. **Dado** a ficha, **Então** não há campo para saúde, alergia como dado clínico, documento
   ou foto: a observação é texto livre do salão, e a tela lembra que ficha de saúde (anamnese)
   não é ali.

---

### User Story 5 - Remarcar e cuidar do que o salão marcou (Priority: P2) · US-083

A Juliana vai faltar na quinta. A Carla abre o horário da Lívia e remarca para sexta às 10h
com a Marta. A Lívia recebe o aviso "seu horário mudou". Depois do atendimento, a Marta marca
"concluído".

**Why this priority**: sem remarcar, o salão cancela e pede para a cliente marcar de novo,
que é exatamente o vai e vem que a Horélia quer acabar. Vem depois de marcar porque cancelar
e marcar de novo já resolve no começo.

**Independent Test**: remarcar horários marcados pelo app e pelo salão, com e sem troca de
profissional, dentro e fora das regras públicas, com cada papel; tentar remarcar o que já
começou ou já foi fechado.

**Acceptance Scenarios**:

1. **Dado** um horário confirmado que ainda não começou, **Quando** a Carla escolhe
   "Remarcar", **Então** pode trocar o dia, a hora e a profissional de cada serviço; os
   serviços não mudam (escolha 7).
2. **Dado** o novo horário, **Então** valem as mesmas regras do encaixe (US-082) e a mesma
   conferência de conflito; ocupar o novo e liberar o antigo acontece junto: os dois ou nada.
3. **Dado** a remarcação feita, **Então** a situação volta a "confirmado", o pedido de
   presença e o lembrete são refeitos para o novo horário, o horário antigo vai para a lista
   de espera (spec 005, FR-041), e a cliente com conta recebe o aviso "horário mudado pelo
   salão" (US-085).
4. **Dado** um horário que a cliente marcou pelo app, **Quando** o salão remarca, **Então**
   não conta como a remarcação fora do prazo dela (spec 005, FR-038) e o prazo de cancelamento
   dela passa a contar do novo horário.
5. **Dado** a Juliana (profissional), **Quando** remarca, **Então** só move horários dela e só
   para a própria agenda.
6. **Dado** um horário que já começou, foi concluído, faltou ou foi cancelado, **Então**
   "Remarcar" não aparece, e um pedido antigo (outra aba aberta) é recusado com a situação
   atual.
7. **Dado** um horário marcado pelo salão, **Então** cancelar com motivo, concluído, faltou e a
   correção em 7 dias funcionam como já funcionam para o que veio do app (spec 005, FR-025,
   FR-026 e FR-052), e o histórico mostra quem fez cada coisa.
8. **Dado** uma profissional desativada com horários à frente, **Então** o salão vê esses
   horários marcados (spec 005, Q5) e pode remarcar cada um para outra profissional que faz o
   serviço.

---

### User Story 6 - A cliente com conta vê o que o salão marcou (Priority: P2) · US-085

A Lívia recebe "O Studio Bela Flor marcou um horário para você: quinta, 14h, manicure com a
Juliana". O horário está em Próximos, igual aos que ela mesma marca, e ela pode cancelar ou
remarcar pelas regras de sempre.

**Why this priority**: é o que faz a agenda ser a mesma dos dois lados também quando quem
marca é o salão. Vem depois de marcar, porque o horário já ocupa a agenda mesmo sem o aviso.

**Independent Test**: com a Lívia logada em dois aparelhos, o salão marca, remarca e cancela;
conferir avisos, lista e detalhe em cada passo, com o app aberto e fechado, e com as chaves de
aviso da CLI-62 ligadas e desligadas.

**Acceptance Scenarios**:

1. **Dado** que o salão marcou para a Lívia, **Então** o horário aparece em Próximos em até 5 s
   com o app aberto (ou na próxima abertura), com a etiqueta discreta "Marcado pelo salão", e
   ela recebe o aviso pelos canais ligados (lista de notificações, e-mail e, no Android, push:
   specs 005 e 006), seguindo as preferências dela (escolha 6).
2. **Dado** o horário marcado pelo salão, **Então** o detalhe é o mesmo de qualquer horário:
   serviços, profissional, endereço, prazo de cancelamento, link discreto de WhatsApp,
   "Pôr no calendário do celular", e ela pode cancelar e remarcar pelas regras públicas (o
   que o salão encaixou fora delas não muda as regras dela).
3. **Dado** o horário remarcado pelo salão, **Então** ela recebe "O Studio Bela Flor mudou o
   seu horário para sexta, 10h, com a Marta", e o detalhe mostra o novo horário.
4. **Dado** o horário marcado pelo salão, **Então** o lembrete sai com a antecedência padrão
   dela (CLI-62), o pedido de presença abre como em qualquer horário (spec 005, Q3), e ela pode
   trocar a antecedência no detalhe.
5. **Dado** os avisos, **Então** nenhum leva o recado interno do salão, a observação da ficha,
   o motivo escrito pelo salão nem dado de outra cliente (spec 005, FR-049).
6. **Dado** um horário que o salão marcou com menos de 30 min de antecedência, **Então** o
   lembrete não sai, e o aviso de "marcado" sai na hora, mesmo no silêncio das 21h às 8h, como
   os outros avisos do mesmo dia (spec 005, Q8).

---

### User Story 7 - A ficha sem conta passa a ser da conta (Priority: P2) · US-086

A Dona Cida baixa o app, cria a conta e marca pelo app no Studio Bela Flor. O salão passa a ter
duas fichas com o mesmo celular. A Carla vê "Pode ser a mesma cliente" e pede para juntar. A
Dona Cida recebe no app o pedido e aceita; o histórico da ficha antiga passa para a ficha da
conta, e os horários futuros que o salão tinha marcado aparecem no app dela.

**Why this priority**: sem isso, a cliente que adota o app fica com o histórico partido em
duas fichas. Vem depois porque, no começo do beta, as duas fichas convivem sem quebrar nada.

**Independent Test**: fichas sem conta e com conta com o mesmo celular, com celular diferente
e com nome diferente; pedir a junção com cada papel; aceitar, recusar e deixar vencer o pedido;
excluir a conta no meio.

**Acceptance Scenarios**:

1. **Dado** uma ficha sem conta e uma ficha com conta no mesmo salão com o mesmo celular,
   **Então** as duas aparecem para a dona e a gerência com "Pode ser a mesma cliente"; nada é
   juntado sozinho (spec 003, FR-020).
2. **Dado** "Juntar", **Quando** a Carla confirma, **Então** a cliente com conta recebe no app
   um pedido ("O Studio Bela Flor quer juntar o seu histórico de lá à sua conta") com o que vai
   passar a aparecer para ela (número de atendimentos e horários futuros, sem detalhe), e o
   salão vê "aguardando a cliente" (escolha 3).
3. **Dado** que ela aceita, **Então** os agendamentos da ficha sem conta passam para a ficha
   da conta, a observação do salão continua, a ficha sem conta deixa de existir, os horários
   futuros aparecem em Próximos com lembrete, e o histórico registra a junção.
4. **Dado** que ela recusa, ou não responde em 7 dias, **Então** nada muda, as duas fichas
   continuam, e o salão vê "a cliente não aceitou"; o salão pode pedir de novo só depois de 30
   dias (escolha 3).
5. **Dado** que a Juliana (profissional) vê as duas fichas, **Então** não tem "Juntar".
6. **Dado** que a cliente exclui a conta com um pedido aberto, **Então** o pedido some e a
   ficha sem conta continua do salão, como antes.
7. **Dado** duas fichas com celulares diferentes, **Então** não há sugestão; juntar só existe
   para o par sugerido, para não ligar a conta de uma pessoa ao histórico de outra.

---

### User Story 8 - Apagar a ficha e o que a exclusão da conta faz (Priority: P3) · US-087

A Dona Cida pede ao salão que apague os dados dela. A Marta abre a ficha e escolhe "Apagar
dados da cliente". O nome, o celular e a observação somem; os atendimentos feitos continuam
nos números do salão, sem identificar ninguém.

**Why this priority**: é um direito da cliente (LGPD) e precisa existir antes de o beta abrir
para salões reais, mas acontece pouco.

**Independent Test**: apagar fichas sem conta com e sem horários futuros; tentar apagar uma
ficha com conta; excluir a conta de uma cliente com ficha, observação e horários marcados pelo
salão, conferindo o resumo da exclusão e a cópia dos dados.

**Acceptance Scenarios**:

1. **Dado** uma ficha sem conta sem horários futuros, **Quando** a dona apaga, **Então** o
   nome, o celular e a observação são apagados na hora, os atendimentos ficam sem nome e sem
   contato pelo prazo legal, e a ficha sai da lista e da busca.
2. **Dado** uma ficha sem conta com horários futuros, **Então** a tela mostra quantos são e
   eles são cancelados pelo salão junto com o apagamento (escolha de manter não existe: um
   horário sem cliente não faz sentido).
3. **Dado** uma ficha com conta, **Então** o salão não apaga a conta; pode apagar a observação,
   e a tela explica que a cliente apaga a própria conta pelo app.
4. **Dado** a gerência ou a profissional, **Então** "Apagar dados da cliente" não aparece; só a
   dona apaga.
5. **Dado** que a Lívia exclui a conta (spec 003, FR-034), **Então** os horários futuros que o
   salão marcou para ela são cancelados como os outros (spec 005, FR-064), a observação do
   salão sobre ela é apagada, a ficha fica sem nome e sem contato, e o resumo da exclusão conta
   esses horários junto com os outros.
6. **Dado** que a Lívia pede a cópia dos dados, **Então** a cópia traz, por salão, a ficha
   (nome e celular que o salão vê), os agendamentos, inclusive os marcados pelo salão, e a
   observação (escolha 8).

---

### Edge Cases

- **Duas pessoas do salão marcando o mesmo horário ao mesmo tempo, ou o salão e uma cliente
  no app:** vale o primeiro; o outro vê "horário indisponível" com os mais próximos. Provado
  com dez pedidos ao mesmo tempo em cada combinação (salão e salão, salão e app, salão e lista
  de espera, dois salões da mesma profissional).
- **Encaixe que cruza a meia-noite:** só se a escolha 1 permitir fora da jornada e o intervalo
  não cruzar nada; o calendário mostra o dia em que começa.
- **Fuso:** o salão digita a hora no fuso do salão; o computador da recepção em outro fuso não
  muda nada. Horário de verão: hora que não existe é recusada, hora repetida vale a primeira
  (ADR-0016).
- **Dia e hora em link (regra 15):** a tela de marcar aberta com dia, profissional ou cliente
  na URL confere cada um; ficha de outro salão, apagada ou inexistente, profissional
  desativada e dia inválido mostram um estado claro, com saída para a agenda.
- **Trocar uma escolha (regra 14):** trocar a cliente mantém serviços e horário; trocar um
  serviço ou a profissional limpa o horário e recarrega; trocar o dia recarrega os horários.
- **Ação em andamento (regra 13):** "Marcar", "Remarcar", "Juntar" e "Apagar" travam a tela, os
  campos e o voltar até a resposta; a falha mantém o que foi digitado.
- **Celular sem WhatsApp:** o link de WhatsApp continua lá; a Horélia não confere (ADR-0011).
  Celular de outro país: aceito no formato internacional.
- **A mesma pessoa com duas fichas sem conta** (celulares diferentes): o salão vê as duas; juntar
  fichas sem conta entre si fica fora desta spec.
- **Ficha sem conta de alguém que depois cria conta e nunca marca pelo app no salão:** nada
  acontece; as fichas só se encontram quando a conta marca no salão (US-086).
- **Cliente com conta que desligou um canal** (e-mail ou notificação do celular, CLI-62): o
  horário aparece no app do mesmo jeito; os avisos novos entram em "Confirmações e lembretes",
  sempre ligado (spec 006, FR-030), e só saem pelos canais que ela deixou ligados.
- **Profissional que sai do salão com horários à frente marcados pelo salão:** como na spec 005
  (Q5): continuam, aparecem marcados, o salão remarca ou cancela.
- **Salão com o plano em atraso:** depois da tolerância, o painel fica bloqueado
  (`planos.md`, seção 5), e marcar também; os horários marcados continuam valendo para as
  clientes.
- **Salão encerrado:** só leitura; fichas e histórico ficam guardados pelo prazo do
  `planos.md` (90 dias) e depois seguem a regra de retenção do encerramento.
- **Recado ou observação com dado de saúde** ("alergia a acetona"): fica só para a equipe com
  acesso, nunca vai para registros técnicos, análise de uso ou avisos, e não substitui a
  anamnese (`CLAUDE.md`, 7.11).
- **Muitas fichas:** a busca e a lista continuam rápidas com 5.000 fichas num salão (SC-003).
- **Profissional sem login:** aparece na agenda e recebe horários marcados pelo salão; ela não
  vê nada no Negócios porque não entra.

## Requirements *(mandatory)*

### Functional Requirements

**Marcar pelo salão (US-080, US-081)**

- **FR-001**: A dona e a gerência DEVEM poder marcar horário na agenda de qualquer profissional
  ativa do salão; a profissional, só na própria (PER-07). O fluxo DEVE começar pela cliente,
  seguir para serviços, profissional (ou "sem preferência"), dia e horário, e terminar numa
  revisão.
- **FR-002**: Os horários livres oferecidos ao salão DEVEM ser os mesmos do app para os mesmos
  serviços e profissionais (spec 005, FR-003 a FR-005), mais a opção de encaixe (FR-007).
- **FR-003**: O agendamento marcado pelo salão DEVE nascer confirmado, com a origem "pelo
  salão", quem marcou e em que papel, e DEVE guardar o mesmo que um agendamento do app (spec 005,
  FR-016): serviços, opção e adicionais, duração e preço de cada um, quem atende, início e fim,
  e as regras do salão naquele momento.
- **FR-004**: O salão DEVE poder deixar um recado interno no horário, opcional, com o mesmo
  limite do recado da cliente; ele DEVE ser visto só pela equipe com acesso ao horário e NÃO
  DEVE ir para a cliente, os avisos, os registros técnicos nem a análise de uso.
- **FR-005**: O mesmo pedido repetido (toque duplo, rede que cai e volta) DEVE resultar num
  agendamento só, com a mesma resposta.
- **FR-006**: O salão DEVE poder criar a ficha de uma cliente sem conta durante o "Marcar", com
  os dados da escolha 2 (nome e celular, ambos obrigatórios: escolha 2). Dentro de um salão
  NÃO DEVE haver duas fichas sem conta com o mesmo celular; digitar um celular existente DEVE
  levar à ficha existente.

**Encaixe (US-082)**

- **FR-007**: No encaixe, o salão DEVE poder escolher qualquer minuto de início, sem o passo, a
  antecedência mínima, o horizonte nem o limite de horários futuros por cliente das regras do
  salão (escolha 1).
- **FR-008**: Encaixe fora da jornada da profissional ou num dia em que o salão não abre DEVE
  pedir uma confirmação a mais e ficar com a marca "fora da jornada" na agenda (escolha 1).
- **FR-009**: O encaixe DEVE ser recusado quando: o início é no passado; a profissional está
  desativada ou não faz o serviço; o serviço está fora do ar; o intervalo cruza qualquer
  compromisso ativo da profissional (atendimento, intervalo de limpeza, bloqueio, folga ou
  tempo em outro salão); ou a cliente já tem outro horário **naquele salão** no mesmo intervalo.
  Horários da cliente em outros salões NÃO DEVEM ser conferidos nem revelados (escolha 1).
- **FR-010**: Toda marcação e remarcação pelo salão, com ou sem encaixe, DEVE obedecer à regra
  de que a agenda de uma profissional nunca tem dois compromissos ativos ao mesmo tempo,
  garantida pelo banco e não pela tela (spec 005, FR-022; ADR-0006; constitution, princípio
  II). Encaixe por cima NÃO DEVE existir.

**Remarcar e fechar pelo salão (US-083)**

- **FR-011**: A dona e a gerência DEVEM poder remarcar qualquer horário confirmado do salão que
  ainda não começou; a profissional, só os dela e só para a própria agenda. Remarcar DEVE
  permitir trocar o dia, a hora e a profissional de cada serviço, nunca os serviços (escolha 7).
- **FR-012**: Remarcar pelo salão DEVE seguir as regras do encaixe (FR-007 a FR-010), ocupar o
  novo horário e liberar o antigo juntos, voltar a situação a "confirmado", refazer lembrete e
  pedido de presença, mandar o horário antigo para a lista de espera (spec 005, FR-041) e NÃO
  DEVE gastar a remarcação fora do prazo da cliente (spec 005, FR-038).
- **FR-013**: Cancelar com motivo, concluir, marcar falta e corrigir em 7 dias DEVEM valer para
  os horários marcados pelo salão exatamente como para os do app (spec 005, FR-025, FR-026,
  FR-052 a FR-054).
- **FR-014**: A tabela de situações da spec 005 (FR-052) DEVE ganhar a linha "confirmado ou
  presença confirmada → confirmado (no horário novo)" para a dona, a gerência e a profissional
  do horário, antes do início; nenhuma outra mudança de situação nova DEVE existir.

**Ficha da cliente (US-084, US-087)**

- **FR-015**: Cada salão DEVE ter a lista das suas fichas, com e sem conta, com nome, celular,
  "tem o app" ou "sem app" e última visita, ordenada pela última visita, e uma busca por pedaço
  do nome ou do celular sem diferença de acento e de maiúscula.
- **FR-016**: A ficha DEVE mostrar nome, celular, link para a conversa no WhatsApp do salão,
  desde quando é cliente, os números (concluídos, faltas, cancelados pela cliente e pelo salão)
  e a lista dos agendamentos naquele salão, com dia, serviços, profissional e situação, cada um
  levando ao detalhe do horário.
- **FR-017**: A ficha DEVE ter uma observação privada do salão, texto livre com limite de
  tamanho, guardada com quem mudou e quando, e com o aviso, na própria tela, de que a cliente
  pode pedir uma cópia dela (escolha 8).
- **FR-018**: Na ficha sem conta, a dona e a gerência DEVEM poder corrigir nome e celular; na
  ficha com conta, nome e celular DEVEM ser os da conta, e o salão NÃO DEVE mudá-los.
- **FR-019**: Quem vê e edita a ficha DEVE seguir a escolha 4: a dona e
  a gerência veem e editam todas as fichas do salão; a profissional vê só as fichas das clientes
  que ela atendeu ou vai atender, com o histórico só dos atendimentos dela, e lê e edita a
  observação dessas fichas.
- **FR-020**: A ficha NÃO DEVE ter campos de saúde, documento ou foto. Anamnese e dado
  sensível ficam fora (`CLAUDE.md`, 7.11).
- **FR-021**: A dona DEVE poder apagar os dados de uma ficha sem conta: nome, celular e
  observação apagados na hora, horários futuros cancelados pelo salão junto (com a contagem
  mostrada antes), atendimentos feitos mantidos sem nome e sem contato pelo prazo legal. Numa
  ficha com conta, DEVE poder apagar só a observação.

**Salão e conta (US-080, US-081, US-086)**

- **FR-022**: O salão DEVE achar, para marcar, só as clientes que já têm ficha nele; uma pessoa
  nova DEVE entrar sempre como ficha sem conta. O Negócios NÃO DEVE buscar nem revelar se um
  celular, nome ou e-mail tem conta na Horélia (escolha 5; spec 003,
  FR-020).
- **FR-023**: Quando uma ficha sem conta e uma ficha com conta do mesmo salão têm o mesmo
  celular, a dona e a gerência DEVEM ver a sugestão "Pode ser a mesma cliente". Nada DEVE ser
  juntado sem o aceite da cliente no app (escolha 3).
- **FR-024**: O pedido de junção DEVE mostrar à cliente o nome do salão e quantos atendimentos e
  horários futuros passarão a aparecer, sem detalhe; aceito, os agendamentos da ficha sem conta
  DEVEM passar para a ficha da conta, a observação DEVE continuar, a ficha sem conta DEVE deixar
  de existir e os horários futuros DEVEM ganhar lembrete; recusado ou vencido em 7 dias, nada
  muda e um novo pedido só depois de 30 dias (escolha 3).

**O que a cliente com conta vê e recebe (US-085)**

- **FR-025**: Um horário marcado ou remarcado pelo salão para uma cliente com conta DEVE
  aparecer nos Agendamentos dela como qualquer outro, com a etiqueta "Marcado pelo salão", e ela
  DEVE poder cancelar e remarcar pelas regras públicas do salão (escolha 6).
- **FR-026**: A cliente com conta DEVE receber os avisos "horário marcado pelo salão" e
  "horário mudado pelo salão", pelos mesmos canais, preferências e regras de silêncio dos
  avisos da spec 005 e da spec 006, além do "cancelado pelo salão" que já existe. Os textos
  DEVEM estar em pt-BR, com a hora no fuso do salão, e NÃO DEVEM levar o recado interno, a
  observação nem o motivo do salão.
- **FR-027**: O lembrete e o pedido de presença DEVEM valer para os horários marcados pelo
  salão como para os do app (spec 005, FR-045 a FR-047 e FR-051), com a antecedência padrão da
  cliente.
- **FR-028**: A cliente sem conta NÃO DEVE receber mensagem nenhuma da Horélia; o detalhe do
  horário no Negócios DEVE mostrar o link para a equipe abrir a conversa no WhatsApp do salão.
- **FR-029**: O salão NÃO DEVE receber e-mail de aviso pelo que a própria equipe marcou,
  remarcou ou cancelou; a agenda ao vivo basta.

**Ao vivo, histórico e estados**

- **FR-030**: Marcar, remarcar, juntar e apagar DEVEM aparecer na agenda do salão, nos
  Agendamentos da cliente com conta e nos outros aparelhos dela em até 5 s com a tela aberta, e
  na próxima abertura com a tela fechada (spec 005, FR-030), respeitando as mesmas regras de
  acesso das leituras.
- **FR-031**: Toda ação desta spec que muda agendamento ou ficha DEVE gerar exatamente um
  registro no histórico, com quem fez, em que papel, quando, o antes e o depois e o motivo,
  quando houver. O texto da observação NÃO DEVE ir para o histórico do salão, só a marca de que
  mudou.
- **FR-032**: Toda recusa DEVE chegar à tela com um motivo que ela sabe mostrar: horário
  indisponível (com os mais próximos), conflito com o que atrapalha, início no passado,
  profissional desativada ou que não faz o serviço, serviço fora do ar, cliente com outro
  horário no salão, celular já em outra ficha, situação que não permite a ação, sem permissão,
  salão suspenso ou encerrado, plano bloqueado, sem internet e erro do servidor.
- **FR-033**: Toda tela nova DEVE tratar carregando, vazio e erro, seguir as regras de fluxo
  13 a 17 do `CLAUDE.md` e ter os testes da `WORKFLOW.md` 4.5 que se aplicam (ver [Casos de
  borda de fluxo](#casos-de-borda-de-fluxo-que-se-aplicam-workflowmd-45)).

**Isolamento, papéis e regras no banco**

- **FR-034**: Toda regra de acesso desta spec DEVE ser aplicada pelo banco, com teste
  automatizado provando que um salão não lê nem altera ficha, observação, agendamento, pedido de
  junção ou histórico de outro, e que um id de outro salão responde como inexistente
  (constitution, princípio I).
- **FR-035**: Marcar, remarcar, criar e mudar ficha, juntar e apagar DEVEM ser feitos só por
  funções do banco que conferem o papel de quem chama no salão do registro; nenhum app DEVE
  gravar direto nessas tabelas (`CLAUDE.md`, 7.3; constitution, princípio II).
- **FR-036**: Salão suspenso NÃO DEVE marcar nem remarcar; salão encerrado DEVE ficar só leitura
  (spec 005, FR-059 e FR-060). O bloqueio do painel por atraso do plano (`planos.md`, seção 5)
  DEVE impedir marcar e remarcar sem mexer no que já está marcado.

**Privacidade, conta e LGPD**

- **FR-037**: Nome, celular, recado, observação e dados do agendamento NÃO DEVEM ir para
  registros técnicos, relatórios de erro ou análise de uso (spec 003, FR-040; spec 005, FR-065).
- **FR-038**: A exclusão da conta (spec 003, FR-034) DEVE, além do que a spec 005 já faz:
  cancelar também os horários futuros marcados pelo salão, apagar a observação de cada ficha
  ligada à conta, recusar pedidos de junção abertos e deixar a ficha sem nome e sem contato. O
  resumo da exclusão DEVE contar os horários marcados pelo salão junto com os outros (`CLAUDE.md`,
  7.12).
- **FR-039**: A cópia dos dados da cliente DEVE trazer, por salão, a ficha (nome e celular que
  o salão vê), os agendamentos, com a origem, e a observação (escolha 8). Fichas sem conta NÃO DEVEM entrar na cópia de ninguém.
- **FR-040**: A Horélia DEVE tratar como operadora o que o salão registra (ficha sem conta,
  observação, recado interno) e como controladora a conta da cliente (`CLAUDE.md`, seção 13,
  provisório até o advogado); os textos do Negócios DEVEM dizer ao salão que ele é o
  responsável pelo que escreve.

**Acessibilidade e desempenho**

- **FR-041**: As telas novas do Negócios DEVEM funcionar só com teclado (ordem de foco lógica,
  foco visível, atalho para pular para o conteúdo), com leitor de tela (rótulos nos campos,
  ícones e botões; avisos de resultado lidos em voz), com zoom de 200% sem cortar, com área de
  toque de 48 × 48 (ADR-0018) e contraste AA, só com tokens do design system.
- **FR-042**: A lista, a busca, os horários livres e as ações DEVEM cumprir as metas dos SC-003
  a SC-005 com o volume da meta de 6 meses e folga de 10 vezes.

### Key Entities *(include if feature involves data)*

- **Ficha da cliente no salão**: a cliente em um salão. Com conta (ligada à conta da cliente; nome
  e celular vêm da conta) ou sem conta (nome e celular digitados pelo salão, marcada "sem app").
  Uma por conta por salão, e no máximo uma sem conta por celular por salão. Tem a data em que
  começou e pode ser apagada pela dona (sem conta).
- **Observação da ficha**: o texto privado do salão sobre a cliente, com quem mudou por último e
  quando. Dado do salão (Horélia operadora); apagada com a conta.
- **Agendamento** (da spec 005): ganha a origem "pelo salão", quem marcou, a marca "fora da
  jornada" e o recado interno da equipe; passa a poder pertencer a uma ficha sem conta.
- **Pedido de junção**: o salão, a ficha sem conta, a ficha com conta, quem pediu, quando, a
  situação (aguardando, aceito, recusado, vencido) e quando a cliente respondeu.
- **Aviso** (da spec 005): ganha os tipos "horário marcado pelo salão", "horário mudado pelo
  salão" e "pedido de junção".
- **Histórico** (da spec 001 e da 005): ganha as ações marcar e remarcar pelo salão, criar,
  corrigir, juntar e apagar ficha, e mudar a observação (sem o texto).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A recepção marca um horário para uma cliente que já tem ficha em menos de 45 s, e
  para uma cliente nova sem app em menos de 75 s, do toque em "Marcar" até o horário na agenda,
  num computador e num celular. (US-080, US-081)
- **SC-002**: Em 100% dos testes de disputa (dez pedidos ao mesmo tempo pelo mesmo intervalo em
  cada combinação: salão e salão, salão e app, salão e aviso da lista de espera, encaixe e app,
  remarcação e app, dois salões da mesma profissional), exatamente um passa. (FR-010)
- **SC-003**: A busca de fichas responde em menos de 1 s em 95% das buscas num salão com 5.000
  fichas, e a ficha abre em menos de 1,5 s com 200 agendamentos. (US-084)
- **SC-004**: Marcar, encaixar e remarcar respondem em menos de 2 s em 95% dos casos. (US-080 a
  US-083)
- **SC-005**: Com a tela aberta, o que o salão marca ou remarca aparece no app da cliente com
  conta e nas outras agendas abertas do salão em até 5 s em 95% dos casos. (US-085)
- **SC-006**: Em 100% dos testes de isolamento, ninguém de um salão lê ou altera ficha,
  observação, agendamento ou pedido de junção de outro, a profissional não vê fichas fora do que
  a escolha 4 permite, e nenhum caminho do Negócios revela se uma pessoa tem conta na Horélia.
  (FR-019, FR-022, FR-034)
- **SC-007**: 100% das ações desta spec geram exatamente um registro no histórico, e 100% das
  mudanças de situação fora da tabela da spec 005 com a linha nova do FR-014 são recusadas.
- **SC-008**: Em 100% dos testes de exclusão da conta, nenhuma observação, nome ou celular da
  cliente sobra em ficha, agendamento, aviso ou pedido de junção. (FR-038)
- **SC-009**: Nas quatro primeiras semanas de cada salão do beta, ao menos 90% dos atendimentos
  feitos aparecem na agenda da Horélia como agendamento com cliente (e não como bloqueio com
  recado), contados pela conferência semanal com o salão. (meta da spec)
- **SC-010**: Na conferência semanal do beta, zero horários aparecem diferentes entre a agenda
  do salão e os Agendamentos das clientes com conta, também nos marcados pelo salão. (US-085)

## Assumptions

### O que esta spec espera das outras

1. **Spec 005 na nuvem e na `main`**: horários livres, blocos, situações, histórico, avisos,
   lembretes, lista de espera e agenda ao vivo, inclusive o tratamento de profissional
   desativada (Q5) e de salão suspenso e encerrado (Q6).
2. **Spec 006**: os avisos novos saem também por push no Android e entram em "Confirmações e
   lembretes", o grupo sempre ligado da CLI-62 (spec 006, FR-030); nenhuma chave nova. Sem a 006 no ar, eles saem na lista do app e por e-mail.
3. **Spec 009**: serviços, equipe, jornadas e folgas editados pelo salão. Até lá, esta spec usa o
   que a spec 004 importou e o que o admin muda. Se a 009 levar as regras da agenda para o salão,
   o encaixe continua igual.
4. **Spec 010**: o acesso da equipe e a publicação na web. Esta spec usa os três papéis que já
   existem; a 010 decidiu não separar "recepção" de "gerência", então a matriz da escolha 4
   vale como está.

### Outras premissas

- **Papéis:** "gerência e recepção" são um papel só no banco (dona, gerência, profissional;
  PER-08: permissões fixas por papel no MVP).
- **Sem conta não é convidada:** a ficha sem conta não cria conta, não pede consentimento à
  cliente e não manda nada para ela; a base legal para o salão registrar nome e celular é
  executar o serviço que ela pediu (validar com o advogado, como o resto da seção 13 do
  `CLAUDE.md`).
- **Celular da ficha sem conta:** guardado no formato internacional, sem conferência por código
  (ADR-0011).
- **Recado interno:** um por horário, da equipe; o recado da cliente (spec 005, FR-017) continua
  separado e visível para a equipe.
- **"Sem preferência" no salão:** atribui a profissional pela mesma regra do app (spec 005, Q8).
- **Telas da cliente sem redesenho:** a etiqueta "Marcado pelo salão", o aviso de horário mudado
  e o pedido de junção usam os componentes e avisos do DS-06 e a lista de notificações (CLI-51).
- **Sem modo offline** no Negócios, como na spec 005.
- **Retenção:** atendimentos feitos ficam pelo prazo legal, sem nome e sem contato depois do
  apagamento ou da exclusão, como na spec 005; o prazo segue provisório até o advogado.

## Casos de borda de fluxo que se aplicam (`WORKFLOW.md` 4.5)

| Caso | Onde se aplica nesta spec |
|---|---|
| Voltar durante a ação | "Marcar", "Remarcar", "Juntar", "Apagar dados", salvar a observação |
| Toque duplo | os mesmos; marcar e remarcar repetidos geram uma ação só (FR-005) |
| Controles durante a ação | cliente, serviços, profissional, dia, hora e campos da ficha travados durante o envio |
| Falha da ação | o que foi escolhido e digitado continua (US-081, cenário 6; observação não salva fica no campo) |
| Trocar uma escolha anterior | trocar serviço ou profissional limpa o horário e recarrega; trocar o dia recarrega; trocar a cliente mantém o resto |
| Aberta por link, sozinha | marcar, ficha e detalhe abertos por URL, com saída para a agenda ou para a lista de clientes |
| Link com parâmetro ruim | ficha de outro salão, apagada, juntada ou inexistente; horário cancelado ou fechado na remarcação; profissional desativada; dia inválido |
| Convidada e conta | no app da cliente: o pedido de junção aberto sem login convida a entrar e volta para ele |
| Disputa de horário | todas as combinações do SC-002 |
| Fuso | hora digitada e mostrada no fuso do salão; regras com o relógio de teste |

## O que a exclusão da conta faz com cada dado novo

| Dado | Exclusão da conta | Resumo da exclusão | Cópia dos dados |
|---|---|---|---|
| ficha com conta | fica sem nome e sem contato, ligada só aos atendimentos feitos | não entra sozinha | nome e celular que o salão vê, por salão |
| observação do salão | apagada na mesma transação | não entra | entra (escolha 8) |
| horários futuros marcados pelo salão | cancelados ("conta excluída"), salão avisado | contados junto com os outros horários futuros | entram com os agendamentos, com a origem |
| recado interno da equipe nos horários dela | apagado nos horários futuros cancelados; nos atendimentos feitos, apagado junto com o recado da cliente | não entra | não entra (registro do salão) |
| pedido de junção aberto | recusado e apagado | não entra | não entra |
| ficha sem conta | não é tocada (não é da conta) | não entra | não entra |

## Diferenças com outros documentos

Pontos que o orquestrador ajusta depois da aprovação:

- **Spec 005, premissa "O salão não remarca no MVP"** e "Fora do escopo" (encaixar com ficha,
  remarcar pelo salão, passar o horário para outra profissional, cadastrar cliente sem app):
  passam a ser desta spec.
- **Spec 005, Q7 e FR-020:** a ficha deixa de nascer só no primeiro agendamento pelo app: o
  salão também cria, com ou sem conta. A regra de nunca ligar a conta pelo celular continua;
  a junção pede o aceite da cliente (escolha 3).
- **Spec 005, FR-052:** a tabela de situações ganha a remarcação pelo salão (FR-014).
- **`docs/product/decisions.md`, linha AGP ("encaixe por cima só para dona e profissional, com
  alerta"):** nesta spec, encaixe é marcar fora das regras públicas, nunca por cima (constitution,
  princípio II). A linha precisa da mesma correção que a spec 005 já apontou.
- **`ARCHITECTURE.md`, matriz da seção 5:** a profissional passa a ver as fichas das clientes dela
  com histórico e observação (escolha 4), e não só nome e WhatsApp; a coluna "Agenda própria"
  troca "encaixe depois" por esta spec.
- **`docs/ROADMAP.md`, Fase 4:** os itens de encaixe e de ficha da cliente apontam para esta spec.

## Fora do escopo

- **Serviços, equipe, jornadas, folgas e regras da agenda editados pelo salão**: spec 009.
- **Primeiros passos do salão, convite e papéis da equipe, publicação do Negócios na web e
  segundo fator**: spec 010.
- **Comanda, caixa, registro de pagamento, desconto e comissão**: spec própria da Fase 4.
- **WhatsApp da Horélia** (confirmação e lembrete para quem não tem conta, inclusive): spec do
  WhatsApp (EP-07).
- **Pagamento, sinal e Pix**: fora do MVP (ADR-0010).
- **Anamnese, ficha de saúde, documento e foto da cliente**: dado sensível, com tabelas e acesso
  próprios (`CLAUDE.md`, 7.11), em spec própria.
- **Painel do admin Horélia** para fichas: nenhum acesso do admin às fichas nesta spec.
- **Importar clientes de outro sistema por planilha**: spec seguinte do Negócios (P1 no backlog
  do `06-rea-para-horelia.md`).
- **Juntar duas fichas sem conta entre si** e juntar fichas de celulares diferentes.
- **Agendamento recorrente** ("toda quinta às 14h") e pacotes.
- **Arrastar horários na agenda** para remarcar.
- **Lista de espera vista ou gerida pelo salão.**
- **Etiquetas, aniversário, campanhas e mensagens em massa** para as clientes da ficha.
- **Painel de faltas e cancelamentos do salão** (o número já existe no banco; a tela fica para
  depois).
- **Encaixe por cima** (dois atendimentos ao mesmo tempo na mesma profissional): proibido pela
  constitution e pelo ADR-0006; se voltar, precisa de ADR.

## O que o dono configura fora do código

Nenhuma chave entra na spec, no repositório nem no chat.

1. **Pranchas do Negócios** no padrão das NGW-01 a 04: marcar (cliente, serviços, horário,
   encaixe e revisão), lista de clientes, ficha e remarcar, aprovadas antes das tarefas de tela.
2. **Textos dos avisos novos** ("horário marcado pelo salão", "horário mudado pelo salão",
   "pedido de junção") e do aviso de responsabilidade do salão sobre a observação.
3. **Validação com o advogado** da base legal da ficha sem conta, da observação na cópia dos
   dados (escolha 8) e do papel de operadora da Horélia, junto com os outros pontos de LGPD do
   `CLAUDE.md`, seção 13.

## Dependências

- **Spec 005 na nuvem e na `main`** (desde 27/11/2026).
- **Spec 006** para os avisos novos no celular; sem ela, saem na lista do app e por e-mail.
- **Spec 003** para a cópia dos dados e o resumo da exclusão.
- **Respostas das 8 escolhas** antes do plano, ou o plano segue com as recomendações.
- **Nenhuma dependência nova** de pacote é esperada; se o plano precisar, entra com ADR.
