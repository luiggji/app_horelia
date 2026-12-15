# Feature Specification: Notificações no celular Android e preferências de verdade

**Feature Branch**: `006-push-e-preferencias` (sem branch do Spec Kit: trunk-based, `CLAUDE.md` seção 10)

**Created**: 30/11/2026

**Status**: aprovada pelo dono em 01/12/2026, com a recomendação de cada pergunta (Q1 a Q6,
Q8 e Q9) e, na Q7, a opção do orquestrador: a notificação mostra a hora e o salão, sem o
nome do serviço. O registro das respostas está no fim, em
[Respostas do dono](#respostas-do-dono-01122026). Atualizada em 01/12/2026 com as respostas
do dono às perguntas do plano (P1 a P4, todas com a recomendação), registradas em
[Respostas do dono ao plano](#respostas-do-dono-ao-plano-01122026).

**Input**: User description: "Spec 006: notificações, primeira fatia (EP-07). Push no
Android pelo Firebase Cloud Messaging, ligado à fila de avisos da spec 005 (ADR-0030), e
preferências de notificação de verdade na CLI-62 (tipo de aviso × canal, silêncio,
novidades desligadas). Toque no push abre a tela certa por link. Permissão de notificações
do Android 13+. Token do aparelho registrado por conta e apagado na exclusão da conta e ao
sair. Sentry nas funções do servidor. Notificações lidas apagadas depois de 90 dias. Fora:
push no iPhone (até haver conta da Apple), WhatsApp, e-mail de marketing."

**Épico**: EP-07 Notificações (primeira fatia) · **Feature**: FT-06 Notificações no Android
e preferências

**Fontes**: `CLAUDE.md` (seções 3, 6 com as regras de fluxo 13 a 17, 7 com a regra 12, 8 e
13), constitution (princípios I, III, IV, VI, VII e IX), ADR-0023 (Firebase só com o push;
Sentry e PostHog sem dado pessoal), ADR-0027 (exclusão por anonimização), ADR-0029 (sinais
ao vivo), ADR-0030 (avisos agendados no banco, canais em ordem), `docs/ROADMAP.md` (Fase 3,
"Próximas specs", item 1), `docs/product/decisions.md` (NOT, 6.1 "Pedido de notificações" e
"Conta criada no meio do caminho", 6.2 "Push no Android", "Sentry nas funções do servidor"
e "Notificações lidas"), `docs/engineering/WORKFLOW.md` (4.3 e 4.5), specs 003 (FR-027 a
FR-034) e 005 (US-048, FR-044 a FR-050, Q2, Q8, research R18, `data-model.md` "Avisos"),
telas V2 CLI-06 (permissão de notificações), CLI-35, CLI-36, CLI-46, CLI-51 e CLI-62,
`docs/research/appbarber/06-rea-para-horelia.md` (L2 e backlog do EP-07) e
`docs/research/appbarber/04-feature-map.md` (só como referência).

## Contexto

A spec 005 deixou os avisos da agenda prontos no servidor: cada aviso nasce uma vez, sai na
hora certa (com o silêncio das 21h às 8h no fuso do salão) e fica na lista de notificações
do app (CLI-51). Os canais de fora entram em ordem: o e-mail espera o domínio no Resend, e o
push e o WhatsApp ficaram para depois (ADR-0030). Na prática, hoje a cliente só vê o
lembrete se abrir o app. A pesquisa do AppBarber (L2) mostrou o risco: o lembrete é a
principal proteção contra a falta, e sem push ele quase não chega. Por isso o dono decidiu
trazer o push no Android para antes do beta, logo depois da agenda (decisão de 26/11/2026).

Esta spec acrescenta:

1. **O push no Android** como um canal a mais da mesma fila de avisos: nenhum aviso novo e
   nenhuma regra nova de quando cada um sai. O push sai quando o aviso é entregue na lista.
2. **A permissão de notificações** do Android 13 em diante, nos momentos que o dono já
   decidiu (cadastro e "Horário marcado"), agora pedindo de verdade ao sistema.
3. **Os aparelhos da conta**: o celular passa a ser registrado para receber, e é esquecido
   ao sair da conta, ao trocar de conta, ao excluir a conta e quando o app some do
   aparelho. Um aviso nunca aparece no celular de outra pessoa.
4. **Tocar na notificação abre a tela certa**, com as regras de link (regras 15 e 16).
5. **As preferências da CLI-62 de verdade**: hoje só a antecedência do lembrete é gravada;
   as chaves de tipo e de canal passam a valer no servidor, para todos os aparelhos.
6. **Os erros das funções do servidor no Sentry**, sem dado pessoal (decisão de
   26/11/2026: entra nesta spec, a primeira com várias funções).

A guarda de 90 dias das notificações lidas (decisão de 27/11/2026) **já existe** desde a
spec 005 (rotina diária). Esta spec só confirma a regra e a estende aos dados novos.

### Divisa com a spec 005 (agenda e agendamento)

| A spec 005 cuida de | Esta spec cuida de |
|---|---|
| quando cada aviso nasce, quando sai (lembrete pela antecedência, silêncio, "mesmo dia", vagas juntas), o texto em pt-BR, a lista do app, o e-mail e o registro de cada envio | o push no Android como canal novo da mesma fila, a permissão, os aparelhos da conta, o toque que abre a tela, as preferências de tipo e de canal, os erros das funções no Sentry |

O que esta spec espera da 005 está em [Assumptions](#assumptions).

## User Scenarios & Testing *(mandatory)*

As histórias valem para o app da cliente (telas da spec 002, sem redesenho; o que não tem
prancha usa os avisos e as etiquetas do design system, DS-06). Cada uma é provada pelos
testes do banco, da função de envio, de tela e de fluxo da `WORKFLOW.md` (4.5) que se
aplicam, e por um roteiro em celular Android de verdade.

Os exemplos usam o Studio Bela Flor (fuso `America/Sao_Paulo`) e a Lívia, cliente com conta
num celular com Android 14.

### User Story 1 - Receber o aviso no celular Android (Priority: P1) · US-060

Com a permissão dada, a Lívia recebe no celular, com o app fechado, o lembrete do horário,
o aviso de que o salão cancelou e o aviso de vaga da lista de espera. A notificação diz a
hora e o salão, sem o nome do serviço (Q7); o texto completo está no app.

**Why this priority**: é o motivo da spec. Sem push, o lembrete só aparece para quem abre
o app (REA L2), e a falta é a dor número um do salão no MVP sem sinal (ADR-0010).

**Independent Test**: com o relógio de teste e um celular Android 13 ou mais novo, marcar
um horário, esperar o lembrete com o app fechado, cancelar outro pelo salão e abrir uma
vaga da lista de espera, conferindo o momento, o texto e o registro de cada envio.

**Acceptance Scenarios**:

1. **Dado** a Lívia com a permissão dada e "Notificação do app" ligada, **Quando** chega a
   hora do lembrete do horário de sexta (regras da spec 005), **Então** o celular mostra a
   notificação "Lembrete: amanhã às 09:00 · Studio Bela Flor" e, enquanto ela não confirmou
   presença, "Você vem? Toque para confirmar.", com o app fechado, em segundo plano ou
   aberto, igual na tela bloqueada e na bandeja; o nome do serviço não aparece (Q7). O
   mesmo aviso aparece na CLI-51 com o texto completo (serviços, profissional e endereço).
2. **Dado** que o salão cancela às 22h o horário dela de amanhã, **Então** a notificação
   sai às 8h, junto com o aviso da lista (silêncio da spec 005); **Dado** que cancela às 7h
   o horário de hoje, **Então** sai na hora.
3. **Dado** uma entrada dela na lista de espera, **Quando** abre um horário que serve,
   **Então** ela recebe a notificação "Abriu uma vaga: sexta, 5/12, de manhã · Studio
   Bela Flor", junto com as outras clientes avisadas, e várias vagas abertas juntas viram
   uma notificação só (spec 005, FR-044).
4. **Dado** que ela acabou de marcar um horário no app, **Então** o aviso "Horário
   confirmado" fica na lista (e no e-mail, quando ligado) e não vira notificação no
   celular (Q1).
5. **Dado** a mesma conta em dois celulares Android com a permissão dada, **Então** os dois
   recebem a notificação.
6. **Dado** o horário remarcado depois que o lembrete foi agendado, **Então** só sai o
   lembrete da hora nova; **Dado** o horário cancelado, **Então** nenhum lembrete sai, nem
   no celular (spec 005, FR-047).
7. **Dado** o celular desligado ou sem internet na hora do aviso, **Quando** ele volta antes
   do início do horário, **Então** a notificação chega; **Quando** volta depois do início,
   **Então** a notificação não aparece mais, e o aviso continua na lista.
8. **Dado** uma falha do serviço de push, **Então** o envio é tentado de novo com a espera
   crescente da spec 005, sem atrasar o e-mail, e o registro guarda só um código curto do
   erro, sem o código do aparelho, sem o texto e sem dado pessoal.
9. **Dado** a permissão negada no celular, **Então** nada aparece no sistema, o aviso fica
   na lista, e o registro do envio diz por quê.
10. **Dado** uma cliente num iPhone ou na prévia web, **Então** nada muda para ela: lista do
    app e, quando ligado, e-mail.
11. **Dado** o lembrete do horário de hoje às 9:00 ainda na bandeja, **Quando** o salão
    cancela esse horário, **Então** a notificação "Horário cancelado: hoje às 09:00 · Studio
    Bela Flor" toma o lugar do lembrete na bandeja, e só ela fica (P2 do plano).
12. **Dado** o lembrete das 9:00 na bandeja sem ela tocar, **Quando** chegam as 9:00,
    **Então** a notificação some sozinha da bandeja e o aviso continua na CLI-51; **Dado** a
    notificação de uma vaga, **Então** ela some quando o dia da vaga acaba, no fuso do salão
    (P3 do plano).

---

### User Story 2 - Permitir as notificações (Priority: P1) · US-061 · Q2

A Lívia vê, nos momentos já decididos pelo dono, a tela "Nunca perca um horário" (CLI-06)
e, ao tocar em "Ativar notificações", o pedido do próprio Android. Se negar, o app não
insiste e mostra onde ligar depois.

**Why this priority**: do Android 13 em diante, sem a permissão o push não aparece. O
Android só deixa o app mostrar o pedido do sistema poucas vezes; depois disso, só pelos
ajustes. Pedir na hora errada custa a permissão para sempre.

**Independent Test**: num celular Android 13 ou mais novo, criar uma conta pelo Entrar,
passar pela CLI-06 com "Agora não", marcar um horário, permitir na CLI-35 e conferir que o
celular passa a receber; repetir negando no pedido do sistema e ligando pelos ajustes;
entrar com uma conta antiga num celular que ainda não respondeu e conferir a oferta logo
depois de entrar.

**Acceptance Scenarios**:

1. **Dado** uma conta nova criada pelo Entrar, **Quando** ela chega na CLI-06 e toca em
   "Ativar notificações", **Então** aparece o pedido do Android; **Quando** ela permite,
   **Então** segue para o Início e o celular fica pronto para receber.
2. **Dado** a CLI-06, **Quando** ela toca em "Agora não", **Então** o pedido do Android não
   aparece, ela segue para o Início, e a oferta volta uma única vez no primeiro "Horário
   marcado" (Q2).
3. **Dado** uma conta que ainda não respondeu (por exemplo, criada no meio do agendamento,
   que não passa pelas telas de permissão), **Quando** ela marca um horário, **Então** a
   CLI-35 oferece as notificações uma vez (decisão de 23/11/2026).
4. **Dado** que ela negou no pedido do Android, **Então** o app não oferece de novo; na
   CLI-62, "Notificação do app" aparece desligada com o aviso de que as notificações estão
   desligadas no celular e um botão que abre os ajustes do Android na página da Horélia.
5. **Dado** que ela liga as notificações nos ajustes do Android e volta ao app, **Então** a
   CLI-62 mostra o novo estado sem precisar sair da tela, e o celular passa a receber.
6. **Dado** um celular com Android 12 ou mais antigo, **Então** a CLI-06 não aparece (o
   sistema não pede essa permissão), e o celular fica pronto para receber ao entrar.
7. **Dado** a permissão já dada no celular (por exemplo, por outra conta), **Então** a
   oferta não aparece para a conta nova, e o celular fica pronto para ela ao entrar.
8. **Dado** o pedido do Android aberto, **Quando** ela toca de novo em "Ativar
   notificações" ou usa o gesto de voltar, **Então** acontece um pedido só e a tela não
   fecha até a resposta (regra 13).
9. **Dado** que ela tira a permissão nos ajustes depois, **Então** as notificações param, e
   a CLI-62 mostra o estado da próxima vez que for aberta.
10. **Dado** que a Lívia troca de celular e entra pelo Entrar na conta dela, que já existe,
    num celular que ainda não respondeu à oferta para essa conta, **Então** a CLI-06
    aparece uma vez, logo depois de entrar, antes do Início; "Agora não" ali conta como o
    "Agora não" do cadastro, e a oferta volta só mais uma vez, no primeiro "Horário marcado"
    (P1 do plano). **Dado** que ela entra no meio de outra tela (o convite para entrar da
    regra 16), **Então** a oferta não interrompe a volta: espera o "Horário marcado", como a
    conta criada no meio do caminho (decisão de 23/11/2026).

---

### User Story 3 - Só a conta certa recebe (Priority: P1) · US-062

Um celular mostra só os avisos de quem está logado nele. Sair, trocar de conta ou excluir a
conta para as notificações na hora.

**Why this priority**: o público da Horélia divide celular (mãe e filha, irmãs). Mostrar o
horário de uma pessoa no celular de outra é vazamento de dado pessoal (constitution,
princípio VII).

**Independent Test**: num celular Android, entrar com a conta A, receber um aviso, sair
sem internet, entrar com a conta B e disparar avisos para as duas: só os de B aparecem.
Depois, excluir a conta B e conferir que nada mais chega.

**Acceptance Scenarios**:

1. **Dado** a Lívia logada, **Quando** ela toca em "Sair da conta", **Então** o celular para
   de mostrar os avisos dela na hora, mesmo sem internet; as notificações dela que estavam
   na bandeja do sistema somem; e o servidor esquece o aparelho assim que houver internet
   (a saída continua sem confirmação, spec 003, FR-027).
2. **Dado** que a mãe dela entra na própria conta no mesmo celular, **Então** o celular
   passa a receber só os avisos da mãe, e nenhum aviso da Lívia aparece nele, mesmo que o
   servidor ainda não tenha sido avisado da saída.
3. **Dado** que a Lívia exclui a conta, **Então**, na mesma exclusão, todos os aparelhos
   dela são esquecidos, nenhum aviso sai depois, e o resumo da CLI-64 diz que as
   notificações param em todos os aparelhos.
4. **Dado** que o serviço de push responde que o aparelho não existe mais (o app foi
   desinstalado), **Então** o aparelho é esquecido, e o envio fica registrado com o código
   curto.
5. **Dado** um aparelho que não abre o app há 90 dias, **Então** ele é esquecido.
6. **Dado** que ela reinstala o app e entra de novo, **Então** o celular volta a receber.
7. **Dado** uma convidada, **Então** nenhum aparelho é registrado e nada chega.
8. **Dado** uma tentativa de registrar um aparelho para uma conta excluída, **Então** ela é
   recusada (`account_deleted`, regra 12 da seção 7 do `CLAUDE.md`).

---

### User Story 4 - Tocar na notificação abre a tela certa (Priority: P2) · US-063

Ao tocar na notificação, o app abre direto no que ela fala: o detalhe do horário ou a vaga
da lista de espera, com o app fechado ou aberto.

**Why this priority**: sem o toque certo, a notificação vira só um lembrete de abrir o app.
Mas o aviso já cumpre o papel principal mesmo sem o toque.

**Independent Test**: com o app fechado, tocar em cada tipo de notificação e conferir a
tela aberta, a saída dela e os estados de horário cancelado, vaga preenchida e sessão
vencida.

**Acceptance Scenarios**:

1. **Dado** a notificação do lembrete ou do cancelamento, **Quando** ela toca, **Então** abre o detalhe daquele horário (CLI-41), e o
   aviso fica marcado como lido na lista.
2. **Dado** a notificação "Abriu uma vaga", **Quando** ela toca, **Então** abre o mesmo
   caminho do "Quero a vaga" da CLI-51, com os serviços, a profissional e o dia da entrada.
3. **Dado** que a vaga já foi preenchida, **Quando** ela toca, **Então** vê "Horário
   indisponível" (CLI-37) e continua na lista de espera.
4. **Dado** que o horário foi cancelado depois do lembrete, **Quando** ela toca no
   lembrete, **Então** o detalhe mostra o horário cancelado, sem erro.
5. **Dado** o app fechado, **Quando** ela abre pela notificação e toca em voltar, **Então**
   vai para a rota de origem (Agendamentos para os avisos de horário, Notificações para a
   vaga), sem fechar o app de repente (regra 15).
6. **Dado** a sessão vencida, **Quando** ela toca, **Então** vê o convite para entrar e,
   depois de entrar, volta à tela do aviso, que carrega logada, sem telas de login na pilha
   (regra 16).
7. **Dado** um aviso que não existe mais (apagado depois de 90 dias) ou de outro estado
   (horário já passado e fechado), **Então** a tela mostra um estado claro, nunca uma tela
   quebrada.
8. **Dado** uma notificação que, por qualquer motivo, não é da conta logada, **Quando** ela
   toca, **Então** o app abre o Início e não mostra nada daquele aviso.

---

### User Story 5 - Escolher o que receber e por onde (Priority: P2) · US-064 · Q3, Q4, Q5, Q6

Na CLI-62, a Lívia escolhe se quer os avisos de vaga, se quer notificação no celular e
e-mail. A escolha vale para a conta, em todos os aparelhos, e muda o próximo aviso.

**Why this priority**: a tela já existe e hoje só a antecedência é de verdade (spec 005,
premissas). A escolha é obrigação de respeito e de LGPD, mas o push funciona com o padrão.

**Independent Test**: desligar cada chave, disparar o aviso daquele tipo e conferir os
canais por onde ele saiu; abrir a CLI-62 noutro aparelho e ver as mesmas escolhas.

**Acceptance Scenarios**:

1. **Dado** a CLI-62, **Então** ela vê "Confirmações e lembretes" sempre ligado, com o
   cadeado; a antecedência do lembrete; "Vagas da lista de espera"; em "Por onde avisar",
   "Notificação do app" (só no Android e só quando a Horélia ligou o push) e "E-mail" (só
   quando a Horélia ligou o e-mail); e a frase do silêncio. WhatsApp, "Hora de voltar" e
   "Novidades e ofertas" não aparecem nesta fatia (Q5).
2. **Dado** "Vagas da lista de espera" desligada, **Quando** abre uma vaga que serve,
   **Então** o aviso não vira notificação nem e-mail, e fica na lista do app (Q4).
3. **Dado** "Notificação do app" desligada, **Então** nenhum aviso vira notificação em
   nenhum aparelho dela; a lista e o e-mail seguem.
4. **Dado** "E-mail" desligado, **Então** nenhum aviso sai por e-mail para ela.
5. **Dado** uma chave tocada, **Então** a escolha é salva na hora; enquanto salva, aquela
   chave fica travada; um toque duplo faz uma mudança só; se falhar, a chave volta ao valor
   anterior com o aviso de erro do DS-06 (regra 13).
6. **Dado** uma troca feita no celular A, **Quando** ela abre a CLI-62 no celular B,
   **Então** vê a mesma escolha.
7. **Dado** uma escolha salva, **Então** ela vale para os avisos que saem dali em diante;
   o que já saiu não muda.
8. **Dado** a CLI-62 aberta por link por uma convidada, **Então** ela vê o convite para
   entrar e, depois de entrar, a tela recarrega com as escolhas dela (regra 16).
9. **Dado** a CLI-62 sem internet, **Então** mostra o estado de erro com "Tentar de novo";
   carregando, mostra o esqueleto de linhas.
10. **Dado** as telas que citam canais (CLI-36 e CLI-46), **Então** elas citam só os canais
    pelos quais ela recebe de verdade (por exemplo, "pela notificação do celular e pela
    lista do app").

---

### User Story 6 - O dono vê os erros das funções do servidor (Priority: P3) · US-065

Quando uma função do servidor falha (envio de push, de e-mail, limpeza de contas), o erro
aparece agrupado no Sentry, sem dado pessoal, e o dono fica sabendo sem abrir os logs.

**Why this priority**: com o push, o servidor passa a ter três integrações de fora. Hoje
uma falha só aparece no registro de cada envio e nos logs da função. Não muda nada para a
cliente, por isso vem depois.

**Independent Test**: provocar uma falha de envio (chave errada do serviço de push) e uma
exceção de teste, e conferir o que chega ao Sentry e o que não chega.

**Acceptance Scenarios**:

1. **Dado** uma falha no envio de push, de e-mail ou num passo da limpeza de contas,
   **Então** ela aparece no Sentry, agrupada, com o ambiente, a função, o passo e o código
   curto, sem nome, e-mail, celular, código do aparelho, texto do aviso nem endereço IP.
2. **Dado** um envio que falhou na última tentativa, **Então** vira um erro registrado,
   além da situação `failed` do envio.
3. **Dado** as funções sem a chave do Sentry, **Então** rodam normalmente, sem mandar nada
   (como o app, ADR-0023).
4. **Dado** um erro de teste disparado pelo dono, **Então** ele aparece no Sentry em até
   5 minutos.

---

### Edge Cases

- **Notificação atrasada:** uma notificação que chegaria depois do início do horário (ou da
  vaga) a que se refere não aparece mais; o aviso fica na lista.
- **Notificação vencida na bandeja:** some sozinha quando o horário começa (a de vaga, quando
  o dia dela acaba), mesmo com o celular sem internet; o aviso fica na lista (P3 do plano).
- **Lembrete e cancelamento do mesmo horário:** o cancelamento toma o lugar do lembrete na
  bandeja; se os dois chegam juntos depois de o celular voltar a ter internet, fica só o
  cancelamento (P2 do plano).
- **Economia de bateria:** os avisos de horário vão com prioridade alta, para chegar com o
  celular parado. Fabricantes que fecham apps à força podem atrasar a entrega; o roteiro
  de QA usa pelo menos duas marcas (`WORKFLOW.md` 4.3).
- **Aviso cancelado no meio do envio:** o envio confere o aviso logo antes de mandar; se o
  horário foi cancelado ou a conta excluída, o push não sai. Uma janela de poucos segundos
  entre a conferência e a entrega é aceita e registrada.
- **Conta excluída durante o envio:** o envio que já estava na fila termina com o código
  curto de conta excluída, sem erro e sem push.
- **Sair sem internet:** o celular para de mostrar os avisos da conta na hora; o servidor só
  esquece o aparelho quando houver internet. Até lá, um push que chegue é descartado pelo
  próprio celular, porque não é da conta logada.
- **Duas contas no mesmo celular, trocando rápido:** o aparelho pertence a uma conta por vez;
  entrar com a conta B tira o aparelho da conta A antes de registrar para B.
- **Código do aparelho trocado pelo serviço de push** (atualização do app, limpeza de dados):
  o app registra o código novo ao abrir, e o antigo é esquecido.
- **Lida em outro aparelho:** a notificação lida no celular A continua na bandeja do celular
  B; sincronizar a bandeja fica fora desta fatia.
- **Categoria desligada nos ajustes do Android:** se ela silenciar só uma categoria (por
  exemplo, "Vagas da lista de espera") nos ajustes do sistema, aquela categoria não aparece;
  a CLI-62 mostra só o estado geral da permissão.
- **Teto diário do e-mail:** o push não tem teto; o teto de 80 e-mails por dia da spec 005
  continua valendo só para o e-mail.
- **Push ligado pela Horélia sem a configuração completa:** o envio falha com um código
  curto, vai para o Sentry e não segura a lista nem o e-mail.
- **Fuso e relógio do celular:** o momento do aviso e o silêncio são decididos no servidor,
  no fuso do salão; um celular com a hora errada não muda nada.
- **Fonte ampliada:** a CLI-62, a CLI-06 e o aviso de "desligadas no celular" funcionam com
  fonte em 200% e leitor de tela; a notificação em si segue o tamanho do sistema.
- **Celular em outro idioma:** os textos continuam em pt-BR.
- **Salão encerrado:** os avisos de cancelamento do encerramento saem também por push (spec
  005, Q6).

## Requirements *(mandatory)*

### Functional Requirements

**Push no Android (US-060)**

- **FR-001**: Cada aviso entregue a uma cliente DEVE virar notificação em cada aparelho
  Android ativo da conta dela quando, ao mesmo tempo: a Horélia ligou o push; o tipo do
  aviso vai por push (FR-002); e o tipo e o canal estão ligados nas preferências dela
  (FR-031 a FR-033). O push DEVE sair no momento em que o aviso é entregue na lista, sem
  regra nova de quando cada aviso nasce ou sai (spec 005, FR-044 a FR-047).
- **FR-002**: Nesta fatia, DEVEM ir por push: o lembrete do horário (com "Você vem?"
  enquanto a presença não foi confirmada), o cancelamento pelo salão e a vaga da lista de
  espera. "Horário confirmado" DEVE ficar só na lista e no e-mail (Q1).
- **FR-003**: A notificação DEVE dizer o tipo do aviso, o dia, a hora no fuso do salão e o
  nome do salão, em pt-BR, e NÃO DEVE levar o nome do serviço nem da profissional, o
  endereço, o recado, o motivo interno do salão ou dado de outra cliente (Q7; spec 005,
  FR-049). O texto é o mesmo na tela bloqueada e na bandeja. O dia aparece como "hoje",
  "amanhã" ou dia da semana com a data, e DEVE estar certo no momento em que a notificação
  aparece. Textos desta fatia:

  | Aviso | Título | Texto |
  |---|---|---|
  | lembrete | "Lembrete: amanhã às 09:00 · Studio Bela Flor" | "Você vem? Toque para confirmar." enquanto a presença não foi confirmada; depois, "Toque para ver os detalhes." |
  | cancelamento pelo salão | "Horário cancelado: amanhã às 09:00 · Studio Bela Flor" | "Toque para escolher outro horário." |
  | vaga da lista de espera | "Abriu uma vaga: sexta, 5/12, de manhã · Studio Bela Flor" | "Quem confirmar primeiro fica com ela." |

  O texto completo (serviços, profissional, endereço) DEVE aparecer quando ela abre o app:
  na tela aberta pelo toque e na CLI-51, que continua com o texto da spec 005.
- **FR-004**: Uma notificação que chegaria depois do início do horário ou da vaga a que se
  refere NÃO DEVE aparecer. Uma notificação que já está na bandeja DEVE sumir sozinha quando o
  horário começa (a de vaga, quando o dia dela acaba, no fuso do salão), e o aviso DEVE
  continuar na lista do app (P3 do plano). O aviso de cancelamento de um horário DEVE tomar o
  lugar, na bandeja, do lembrete daquele mesmo horário (P2 do plano).
- **FR-005**: O envio DEVE conferir o aviso logo antes de mandar e não mandar se ele foi
  cancelado ou se a conta foi excluída.
- **FR-006**: Uma falha do serviço de push DEVE ser tentada de novo com a espera crescente
  da spec 005, sem segurar os outros canais, e virar `failed` na última tentativa. Cada
  envio DEVE ficar registrado (o quê, quando, por onde, se chegou e o código curto do
  erro), sem o código do aparelho, sem o texto e sem dado pessoal (spec 005, FR-050).
- **FR-007**: A notificação DEVE aparecer com o app fechado, em segundo plano ou aberto; com
  o app aberto, o ponto no sino DEVE atualizar como já faz hoje (ADR-0029).
- **FR-008**: Os avisos de horário DEVEM ir com prioridade alta.
- **FR-009**: As notificações DEVEM usar duas categorias nos ajustes do Android, com os nomes
  dos grupos da CLI-62: "Seus horários" (lembretes e cancelamentos) e "Vagas da lista de
  espera".
- **FR-010**: A Horélia DEVE poder ligar e desligar o push como um todo, como os outros
  canais (spec 005, research R18). Desligado, nenhum push sai e o app não mostra nenhuma
  opção de push.
- **FR-011**: Um build sem a configuração do push DEVE rodar normalmente, sem push (testes,
  CI e quem ainda não criou a conta do serviço), como as chaves do ADR-0023.
- **FR-012**: O app DEVE levar só a parte de push do serviço do Google (ADR-0023): sem
  análise de uso do Google, sem ID de anúncio, sem alarme exato e sem lembrete agendado no
  próprio celular. A única permissão nova que o Android pede à cliente DEVE ser a de
  notificações.

**Permissão (US-061)**

- **FR-013**: A oferta das notificações (CLI-06) DEVE aparecer só nos momentos decididos:
  no fluxo de entrada de uma conta nova criada pelo Entrar; logo depois de entrar pelo
  Entrar numa conta que já existe, num celular que ainda não respondeu à oferta para essa
  conta (P1 do plano); e no "Horário marcado" (CLI-35) de quem ainda não respondeu. Quem
  tocou em "Agora não" no cadastro ou logo depois de entrar DEVE ver a oferta uma única vez
  mais, no primeiro "Horário marcado" (Q2): no máximo duas vezes por conta em cada celular.
  Entrar no meio de outra tela (regra 16) não mostra a oferta: ela espera o "Horário
  marcado". Nunca DEVE aparecer depois de ela negar no pedido do Android.
- **FR-014**: O pedido do Android DEVE aparecer só depois de "Ativar notificações"; "Agora
  não" NÃO DEVE chamar o pedido do sistema.
- **FR-015**: No Android 12 ou mais antigo, e quando a permissão já foi dada no celular, a
  oferta NÃO DEVE aparecer, e o celular DEVE ficar pronto para receber ao entrar.
- **FR-016**: Com a permissão negada no celular, a CLI-62 DEVE mostrar "Notificação do app"
  desligada, o aviso de que estão desligadas no celular e um botão que abre os ajustes do
  Android na página da Horélia (aviso do DS-06, sem prancha nova); ao voltar dos ajustes, a
  tela DEVE mostrar o estado novo.
- **FR-017**: "Ativar notificações" DEVE seguir a regra 13: um pedido só por toque duplo, e
  a tela não fecha enquanto o pedido do sistema está aberto.
- **FR-018**: No iPhone e na prévia web, a oferta e a opção de push NÃO DEVEM aparecer até
  haver push nessas plataformas (Q2).

**Aparelhos da conta (US-062)**

- **FR-019**: Um aparelho DEVE ser registrado para receber só com uma conta logada e com as
  notificações permitidas no celular. Cada aparelho DEVE pertencer a uma conta por vez:
  entrar com outra conta no mesmo celular DEVE tirá-lo da conta anterior. (Desde a auditoria
  antes do beta, 15/12/2026: o servidor recusa o código de outra conta ativa e o app troca
  o código do celular por um novo; o efeito para a cliente é o mesmo.)
- **FR-020**: "Sair da conta" DEVE parar na hora, mesmo sem internet, as notificações da
  conta naquele celular e tirar da bandeja do sistema as notificações dela. Com internet,
  o servidor DEVE esquecer o aparelho na mesma hora. Sem internet, o celular já não mostra
  nada dessa conta (FR-021), e o servidor esquece o aparelho quando outra conta registrar
  o mesmo aparelho, no primeiro envio que o serviço de push recusar (FR-022) ou, no
  máximo, em 90 dias (decisão técnica de 01/12/2026, `decisions.md` 6.3).
- **FR-021**: O celular DEVE mostrar um aviso só se ele for da conta logada naquele
  momento; um aviso de outra conta, ou com ninguém logado, DEVE ser descartado sem
  aparecer.
- **FR-022**: Um aparelho DEVE ser esquecido quando o serviço de push disser que ele não
  existe mais e quando ficar 90 dias sem abrir o app. O app DEVE atualizar, a cada
  abertura, a última vez que o aparelho foi visto e registrar o código novo se ele mudar.
- **FR-023**: Cada conta DEVE ver e mudar só os próprios aparelhos. O código do aparelho
  DEVE ser lido só pelas funções do servidor que enviam, nunca pelos salões, por outras
  contas ou pelo app depois de registrado.
- **FR-024**: Registrar um aparelho para uma conta excluída DEVE ser recusado com
  `account_deleted` (regra 12 da seção 7 do `CLAUDE.md`).

**Tocar na notificação (US-063)**

- **FR-025**: Tocar na notificação DEVE abrir o que ela fala: o detalhe do horário (CLI-41)
  para os avisos de horário e o caminho do "Quero a vaga" da CLI-51 para a vaga, e marcar
  o aviso como lido.
- **FR-026**: A tela aberta pela notificação DEVE seguir a regra 15: ter saída para a rota
  de origem quando não há tela embaixo (Agendamentos para os avisos de horário,
  Notificações para a vaga); conferir cada parâmetro com os dados; e mostrar um estado
  claro para aviso que não existe, horário cancelado ou passado, vaga preenchida
  (CLI-37) e aviso de outra conta (abre o Início sem mostrar nada dele).
- **FR-027**: Com a sessão vencida, a notificação DEVE levar ao convite para entrar e,
  depois de entrar, voltar à tela do aviso, sem telas de login na pilha (regra 16).
- **FR-028**: Datas no link da notificação DEVEM estar em UTC ou com fuso explícito; a tela
  mostra no fuso do salão.

**Preferências (US-064)**

- **FR-029**: As escolhas da CLI-62 DEVEM ser gravadas no servidor, por conta, e valer em
  todos os aparelhos e canais. A antecedência padrão do lembrete continua como na spec 005.
- **FR-030**: A CLI-62 DEVE mostrar: "Confirmações e lembretes" fixo, com o cadeado; a
  antecedência; "Vagas da lista de espera"; "Notificação do app" só no Android e com o push
  ligado pela Horélia; "E-mail" só com o e-mail ligado pela Horélia; e a frase do silêncio.
  WhatsApp, "Hora de voltar" e "Novidades e ofertas" NÃO DEVEM aparecer nesta fatia (Q5).
  **Nota da spec 008 (03/12/2026):** a descrição de "Confirmações e lembretes" passa a citar
  também os horários marcados ou mudados pelo salão. Os avisos novos da 008 ("Horário marcado
  pelo salão", "Seu horário mudou" e "Juntar o seu histórico") entram nesse grupo, sem chave
  nova ([avisos da 008](../008-negocios-agendar-e-clientes/contracts/avisos.md#tipos-novos)).
- **FR-031**: Os padrões de uma conta que nunca escolheu DEVEM ser: "Vagas da lista de
  espera" ligada, "Notificação do app" ligada e "E-mail" ligado (Q3).
- **FR-032**: Um tipo desligado NÃO DEVE sair por push nem por e-mail, e DEVE continuar na
  lista do app (Q4). "Confirmações e lembretes" NÃO DEVEM ter chave.
- **FR-033**: Um canal desligado NÃO DEVE ser usado para nenhum tipo. A lista do app DEVE
  receber sempre.
- **FR-034**: Cada chave DEVE ser salva ao ser tocada, travada enquanto salva, com uma
  mudança só por toque duplo, e voltar ao valor anterior com o aviso de erro do DS-06 se
  falhar (regra 13).
- **FR-035**: Uma escolha salva DEVE valer para os avisos que saem dali em diante, sem mudar
  o que já saiu.
- **FR-036**: O silêncio DEVE continuar fixo, das 21h às 8h no fuso do salão, para todos os
  canais, com a exceção dos avisos do mesmo dia, como na spec 005 e na frase da CLI-62
  (Q6).
- **FR-037**: As telas que citam canais (CLI-36, CLI-46 e CLI-62) DEVEM citar só os canais
  pelos quais a cliente recebe de verdade naquele momento.
- **FR-038**: A CLI-62 DEVE tratar carregando, erro com "Tentar de novo" e convidada
  (convite para entrar e volta limpa, regra 16).

**Guarda dos dados**

- **FR-039**: Os avisos lidos e os cancelados DEVEM ser apagados 90 dias depois, com os
  registros de envio deles, como a rotina da spec 005 já faz (decisão de 27/11/2026). Os
  registros de envio por push DEVEM seguir a mesma guarda de 90 dias dos outros canais.

**Exclusão da conta (regra 12 da seção 7 do `CLAUDE.md`)**

- **FR-040**: A exclusão da conta DEVE, na mesma transação da exclusão (tudo ou nada, spec
  003, FR-029): esquecer todos os aparelhos da conta; apagar as preferências de
  notificação (como a 005 já faz com a antecedência); e deixar de mandar qualquer push. O
  resumo da exclusão (CLI-64) DEVE dizer que as notificações param em todos os aparelhos,
  com quantos aparelhos recebem hoje. A cópia dos dados DEVE trazer as preferências e, para
  cada aparelho, o sistema, quando entrou e a última vez que foi visto, sem o código do
  aparelho. O pgTAP DEVE provar as três coisas.

**Erros das funções do servidor (US-065)**

- **FR-041**: As funções do servidor (envio de avisos e limpeza de contas) DEVEM mandar ao
  Sentry cada exceção e cada passo externo que falhou de vez, com o ambiente, a função, o
  passo e o código curto, e NÃO DEVEM mandar nome, e-mail, celular, código do aparelho,
  texto do aviso, endereço IP nem a resposta inteira do provedor.
- **FR-042**: Sem a chave do Sentry, as funções DEVEM rodar normalmente.
- **FR-043**: Os erros repetidos DEVEM ser agrupados pelo código, e o volume DEVE caber na
  cota gratuita do Sentry.

**Medição e privacidade**

- **FR-044**: O app DEVE registrar, sem dado pessoal e seguindo o ADR-0023, os eventos da
  resposta à oferta (onde apareceu: cadastro, depois de entrar ou "Horário marcado"; e se ela
  permitiu, negou ou deixou para depois) e da
  notificação aberta (tipo do aviso), para medir o SC-005.
- **FR-045**: O código do aparelho DEVE ser tratado como dado da conta: nunca em logs, no
  Sentry, nos eventos de uso nem na cópia dos dados.
- **FR-046**: Os aparelhos são da conta, não de um salão: sem `establishment_id` e com
  acesso só da própria pessoa, como as preferências da spec 005. O pgTAP DEVE provar que
  uma conta não lê nem muda os aparelhos de outra, e que nenhum papel da API lê o código do
  aparelho.

### Key Entities

- **Aparelho que recebe notificações**: uma instalação do app num celular Android com uma
  conta logada. Guarda a conta, o sistema (Android), o código que o serviço de push dá
  àquela instalação (segredo, lido só pelas funções de envio), o app (ambiente), a versão
  do app, quando entrou e a última vez que foi visto. Um código pertence a uma conta por
  vez.
- **Preferências de notificação** (da conta, já existem com a antecedência): passam a
  guardar também "Vagas da lista de espera", "Notificação do app" e "E-mail".
- **Envio por push**: um registro de envio da spec 005 no canal push, com a situação, as
  tentativas, a próxima tentativa e o código curto do erro; sem o código do aparelho, sem
  texto e sem endereço.
- **Canal push**: a chave da Horélia que liga o push como um todo, ao lado dos outros canais
  (spec 005, research R18).

  Atualizado pela spec 010: canal `web_push` (avisos do salão no navegador, ADR-0040), com
  inscrições numa tabela própria; `push_devices` continua só do Android.
- **Aviso** (da spec 005, sem mudança): a lista do app continua com o título e o texto
  completos; o push usa só o tipo, o dia, a hora e o salão dele (Q7).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Em celular Android ligado e com internet, 95% das notificações aparecem até
  2 minutos depois do momento previsto do aviso (medido nos aparelhos de teste antes do
  beta e pelos registros de envio no beta).
- **SC-002**: Zero notificações para horário cancelado ou mudado, para conta que não está
  logada no celular, depois de "Sair da conta" naquele celular e depois da exclusão da
  conta, provado por teste automático de cada regra e por um roteiro com duas contas no
  mesmo celular.
- **SC-003**: Em 100% dos casos testados, uma troca na CLI-62 vale para o próximo aviso que
  sai, em todos os aparelhos da conta.
- **SC-004**: Em 95% dos toques, a notificação abre a tela certa em até 3 segundos com o app
  fechado, num celular intermediário, e nunca abre tela sem saída ou de outra conta.
- **SC-005**: Pelo menos 60% das clientes com Android no beta ficam com as notificações
  permitidas (meta provisória, medida pelos eventos do FR-044; revisar depois de 4 semanas).
- **SC-006**: Um erro de teste das funções aparece no Sentry em até 5 minutos, e nas
  conferências por amostra do beta zero eventos trazem dado pessoal.
- **SC-007**: 100% dos aparelhos de uma conta excluída são esquecidos na exclusão, e um
  aparelho que o serviço de push diz não existir é esquecido em até 24 horas.
- **SC-008**: Na versão com push, o Android pede à cliente só uma permissão nova
  (notificações), e o app não declara alarme exato nem ID de anúncio.

## Assumptions

### O que esta spec espera da spec 005

1. **Um aviso, uma linha** (ADR-0030): o push entra como canal novo da tabela de envios, com
   o mesmo despertar da função de envio, a mesma espera crescente e a mesma guarda de 90
   dias.
2. **Dados prontos na entrega:** o aviso entregue já guarda o salão, o início do horário (ou
   o dia e o período da vaga) e o fuso; o push usa esses dados para o texto curto da Q7, e
   a lista do app segue com o texto completo da spec 005.
3. **Silêncio e "mesmo dia"** já são decididos no momento da entrega; o push não tem regra
   própria de horário.
4. **Canais ligados pela Horélia** (`private.notification_channels`, research R18): a linha do
   push já existe e começa desligada.
5. **A exclusão da conta** já apaga os avisos e as preferências da cliente (spec 005, M12);
   esta spec soma os aparelhos.

### Outras premissas

- **Respostas antigas não valem:** antes desta spec, a CLI-06 só guardava a resposta no
  aparelho, sem pedir nada ao Android. Como o beta não começou, essas respostas são
  descartadas, e o app oferece de novo nos momentos do FR-013.
- **Preferências por conta, permissão por aparelho:** "Notificação do app" desligada vale em
  todos os aparelhos; a permissão do Android é de cada celular.
- **Notificação com o app aberto:** aparece igual, no sistema, para nada se perder; não há
  aviso dentro da tela além do ponto no sino.
- **Som e vibração:** os do sistema, sem som próprio.
- **Bandeja:** tocar numa notificação tira ela da bandeja daquele celular; sair da conta
  limpa a bandeja das notificações da conta; a notificação some quando o horário começa (a de
  vaga, no fim do dia dela) e o cancelamento toma o lugar do lembrete do mesmo horário (P2 e
  P3 do plano); a bandeja não é sincronizada entre aparelhos.
- **Aparelho esquecido depois de 90 dias sem abrir o app:** mais longo que o horizonte de 60
  dias da agenda, para que um horário marcado com antecedência ainda receba o lembrete.
- **Cópia dos dados sem o código do aparelho:** o código é um identificador técnico, sem uso
  para a cliente, e mostrá-lo só aumenta o risco; validar com o advogado junto com os outros
  pontos provisórios de LGPD (`CLAUDE.md`, seção 13).
- **Sem modo offline:** a CLI-62 só funciona com internet, como as outras telas da conta.
- **Volume do beta:** o da spec 005 (25 salões, 1.500 agendamentos por mês); o serviço de
  push não cobra por mensagem.
- **Só o app da cliente:** o salão continua vendo a agenda ao vivo no Horélia Negócios e
  recebendo e-mail quando ligado (spec 005).

## Casos de borda de fluxo que se aplicam (`WORKFLOW.md` 4.5)

| Caso | Onde se aplica nesta spec |
|---|---|
| Voltar durante a ação | "Ativar notificações" com o pedido do Android aberto (FR-017); chave da CLI-62 salvando (FR-034) |
| Toque duplo | "Ativar notificações" (FR-017); cada chave da CLI-62 (FR-034) |
| Controles durante a ação | a chave que está salvando fica travada (FR-034) |
| Falha da ação | a chave volta ao valor anterior com o aviso (FR-034) |
| Trocar uma escolha anterior | só a antecedência do lembrete, que já tem o teste da spec 005; as chaves são independentes entre si |
| Aberta por link, sozinha | tela aberta pela notificação com o app fechado (FR-026); CLI-62 aberta por link (FR-038) |
| Link com parâmetro ruim | aviso apagado, horário cancelado ou passado, vaga preenchida, aviso de outra conta (FR-026) |
| Convidada e conta | sessão vencida ao tocar na notificação (FR-027); CLI-62 por convidada (FR-038) |
| Disputa de horário | tocar em "Abriu uma vaga" depois que outra cliente ficou com ela (US-063, cenário 3; a regra é a da spec 005) |
| Fuso | momento do aviso e silêncio no fuso do salão com o relógio de teste; datas do link em UTC (FR-028, FR-036) |

## O que a exclusão da conta faz com cada dado novo

| Dado | Exclusão da conta | Resumo da CLI-64 | Cópia dos dados |
|---|---|---|---|
| aparelhos que recebem notificações | todos esquecidos na mesma transação; nenhum push depois | "As notificações param em todos os seus aparelhos" com quantos recebem hoje | sistema, quando entrou e última vez visto, sem o código |
| preferências de notificação (as novas chaves) | apagadas, como a antecedência já é | não entra (nada a perder) | todas as escolhas |
| registros de envio por push | apagados com os avisos dela (a 005 já apaga os avisos da conta) | não entra | não entra (registro técnico, sem dado dela) |
| eventos no Sentry | não guardam dado pessoal (FR-041), nada a apagar | não entra | não entra |
| resposta à oferta guardada no celular | apagada com os dados da conta no aparelho (spec 003, FR-030) | não entra | não entra |

## Diferenças com outros documentos

Pontos em que esta spec segue a decisão mais nova ou a resposta do dono a uma pergunta e o
documento antigo precisa de ajuste (quem ajusta é o orquestrador, depois da aprovação):

- **CLI-62 (V2):** mostra WhatsApp ligado e e-mail desligado por padrão, além de "Hora de
  voltar" e "Novidades e ofertas". Esta spec esconde o que não existe (Q5) e liga o e-mail
  por padrão (Q3), mantendo o que a spec 005 já faz.
- **`decisions.md`, 6.1 "Pedido de notificações":** "uma vez". Com a Q2, quem
  disse "Agora não" no cadastro vê a oferta mais uma vez, no primeiro "Horário marcado"; com
  a P1 do plano, a oferta também aparece logo depois de entrar numa conta antiga, num
  celular que ainda não respondeu.
- **ADR-0023:** prevê um projeto do Firebase com três apps Android (um por flavor). Com a Q8,
  entram agora só `dev` e `stg`; a produção entra com o projeto de produção do Supabase (Q23
  do `decisions.md`).
- **CLI-06 (V2):** o exemplo de notificação da prancha traz o serviço ("Lembrete: amanhã às
  14:30. Manicure em gel no Studio Bela Flor"). Com a Q7, o exemplo passa a ser "Lembrete:
  amanhã às 14:30 no Studio Bela Flor".
- **`docs/ROADMAP.md`, EP-07:** cita "horário de silêncio" como parte do épico. Nesta fatia
  ele continua fixo (Q6).
- **Contrato da spec 002 (`NotificationPreferences`):** tem campos de "Hora de voltar",
  novidades e WhatsApp que ficam sem uso nesta fatia; o plano decide se saem ou ficam
  guardados para as próximas.

## Fora do escopo

- **Push no iPhone:** espera a conta paga de desenvolvedor da Apple (decisão de 23/11/2026).
- **WhatsApp:** espera a conta da Meta e a franquia de cada plano (Q14 do `decisions.md`).
- **E-mail de marketing e "Novidades e ofertas"**, com o consentimento de marketing por
  canal (`CLAUDE.md`, seção 13).
- **"Hora de voltar"** pelo ciclo de manutenção (P1 no backlog do REA) e o mural de
  novidades do salão (P2).
- **Push para o salão:** o Horélia Negócios roda na web no beta; a notificação no navegador
  está na Fase 4.
- **Botões de ação na notificação** ("Vou, sim" sem abrir o app) (Q9).
- **Silêncio escolhido pela cliente** (Q6).
- **Sincronizar a bandeja entre aparelhos**, som próprio e imagem na notificação.
- **Lembrete agendado no próprio celular** (descartado no REA, L2: erra quando o salão
  cancela com o app fechado).
- **Pedido de avaliação por notificação** (EP-08).
- **"Sair de todos os aparelhos"** (spec 003).
- **Selo de pendência na aba Agendamentos** (REA, L7).
- **Botão "Enviar uma notificação de teste"** na CLI-62 (P4 do plano): o envio é conferido
  pelo roteiro de teste do dono.

## O que o dono configura fora do código

Nenhuma chave entra na spec, no repositório nem no chat. O plano diz onde cada valor vai
(`docs/engineering/chaves-e-segredos.md`).

1. **Projeto no Firebase** (Q8), com um app Android para cada flavor que recebe push agora
   (`br.com.horelia.cliente.dev` e `br.com.horelia.cliente.stg`), e o arquivo de
   configuração do Android (`google-services.json`) de cada um. O plano decide se o arquivo
   fica fora do git, como os `config/*.json`.
2. **Chave de envio do serviço de push** (conta de serviço do Firebase) nos segredos das
   funções do Supabase.
3. **Ligar o canal push** com o comando documentado no `supabase/README.md`, depois do
   primeiro teste no celular.
4. **Chave do Sentry para as funções** nos segredos das funções (o mesmo projeto do app ou
   um próprio, o plano recomenda).
5. **Token do CI com permissão de publicar funções:** a etapa que publica as funções está
   falhando por falta dessa permissão (`docs/engineering/ORQUESTRADOR.md`, seção 4, item 0),
   e a função de envio nunca foi publicada. Sem isso, nenhum push sai da nuvem.
6. **Celulares de teste:** pelo menos um com Android 13 ou mais novo (o do dono) e, se
   possível, um com Android 12 ou mais antigo, de outra marca.
7. **Formulário de segurança de dados do Google Play** (quando o app for para a loja):
   declarar o identificador do aparelho para notificações.

## Dependências

- **Spec 005 na nuvem e na `main`** (desde 27/11/2026): avisos, registro de envios, canais
  ligados e rotina de 90 dias.
- **Spec 003:** conta, sair da conta e exclusão (o resumo e a cópia dos dados ganham itens
  novos).
- **A função de envio publicada** (item 5 acima).
- **Respostas de Q1 a Q9 e de P1 a P4 (do plano):** dadas pelo dono em 01/12/2026 (abaixo).
- **Dependências novas:** o pacote de push do Firebase no app e o envio pela API do serviço
  de push nas funções entram com ADR no plano (`CLAUDE.md`, seção 3); o ADR-0023 já
  escolheu o Firebase só para o push.

## Respostas do dono (01/12/2026)

O dono respondeu "como recomendado" a todas, menos à Q7, em que aprovou a opção do
orquestrador. A spec acima já está escrita com estas respostas.

| # | Pergunta | Resposta |
|---|---|---|
| Q1 | Quais avisos viram notificação no celular | **A.** O lembrete, o cancelamento pelo salão e a vaga da lista de espera. "Horário confirmado" fica só na lista do app (e no e-mail). |
| Q2 | Quando oferecer as notificações | **A.** No cadastro (CLI-06) e, para quem disse "Agora não", mais uma vez depois do primeiro "Horário marcado"; o pedido do Android só depois de "Ativar notificações"; nunca depois de negar no Android. A palavra "uma vez" da decisão de 23/11/2026 passa a "no máximo duas". |
| Q3 | Padrão de cada chave | **A.** Lembretes sempre ligados; vagas da lista de espera, notificação do app e e-mail ligados. |
| Q4 | Aviso de um tipo desligado | **A.** Não vira notificação nem e-mail, mas fica na lista do app. |
| Q5 | "Hora de voltar" e "Novidades e ofertas" na CLI-62 | **A.** Escondidos até as specs deles. |
| Q6 | Horário de silêncio | **A.** Fixo, das 21h às 8h no fuso do salão. |
| Q7 | O que a notificação mostra | **Opção do orquestrador** (não a recomendação do rascunho): a hora e o salão, sem o nome do serviço ("Lembrete: amanhã às 9:00 na Clínica Rosa"), igual na tela bloqueada e na bandeja; o serviço aparece quando o app abre, e a lista do app guarda o texto completo (FR-003). |
| Q8 | Projeto do Firebase | **A.** Um projeto agora, com os apps Android `dev` e `stg`; a produção ganha o seu junto com o projeto de produção do Supabase. |
| Q9 | Botão de ação na notificação | **A.** Nenhum nesta fatia; tocar abre o detalhe. |

## Respostas do dono ao plano (01/12/2026)

O dono aprovou o plano "como recomendado". As quatro perguntas do plano ficaram na opção A,
e os requisitos e cenários acima já estão escritos com elas.

| # | Pergunta | Resposta | Onde entrou |
|---|---|---|---|
| P1 | Celular novo, conta antiga | **A.** A oferta aparece uma vez logo depois de entrar, num celular que ainda não respondeu para essa conta (além do cadastro e do primeiro "Horário marcado"). | FR-013, FR-044; US-061, cenário 10 |
| P2 | Lembrete e cancelamento do mesmo horário | **A.** O cancelamento toma o lugar do lembrete daquele horário na bandeja. | FR-004; US-060, cenário 11; casos de borda |
| P3 | Notificação de um horário que já passou | **A.** Some sozinha quando o horário começa (a de vaga, quando o dia dela acaba); o aviso continua na lista do app. | FR-004; US-060, cenário 12; casos de borda |
| P4 | Botão "Enviar uma notificação de teste" | **A.** Sem botão; o dono confere pelo roteiro de teste. | Fora do escopo |
