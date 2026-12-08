# Feature Specification: Agenda e agendamento de verdade, iguais nos dois lados

**Feature Branch**: `005-agenda-e-agendamento` (sem branch do Spec Kit: trunk-based, `CLAUDE.md` seção 10)

**Created**: 23/11/2026

**Status**: Aprovada pelo dono em 23/11/2026, com a recomendação de cada pergunta (o dono pediu para revisar juntos o que for preciso).

**Input**: User description: "Spec 005: agenda e agendamento de verdade. Horários livres
calculados a partir do catálogo e da equipe da spec 004; agendar um ou mais serviços com
uma profissional escolhida ou 'sem preferência'; remarcar, cancelar, lista de espera,
situações do agendamento e suas transições sem aprovação, confirmação de presença, falta
marcada pelo salão, lembretes e seu agendamento, sincronia ao vivo entre o app da cliente e
o lado do salão e o 'próximo horário' dos cartões. Um horário marcado no app ocupa a agenda
da profissional na hora, e os dois lados veem a mesma agenda. Fora: pagamento, sinal e
modo de aprovação."

**Épicos**: Fase 2 (Núcleo de agenda, banco), EP-05 Agendar, EP-06 Meus agendamentos e
EP-07 Notificações (só os lembretes e os avisos da agenda) · **Feature**: FT-05 Agenda e
agendamento de verdade

**Fontes**: `CLAUDE.md` (seções 1, 3, 6 com as regras de fluxo 13 a 17, 7, 8 e 13),
constitution (princípios I, II, IV, V, VII e IX), ADR-0006 (blocos de agenda), ADR-0010
(sem pagamento no app), ADR-0013 (Negócios na web), ADR-0016 (fuso), ADR-0019 (erros),
`docs/architecture/ARCHITECTURE.md` (seções 5 a 8), `docs/product/decisions.md` (EST-06,
AGE, AGP, CAN, NOT, 6.1 e Q21), `docs/product/planos.md` (seção 5),
`docs/engineering/WORKFLOW.md` (4.2 e 4.5), specs 001 (tenancy), 002 (US-010 e US-011,
`data-model.md` e `contracts/repositories.md`) e 003 (FR-019, FR-020 e FR-034), telas V2
CLI-30 a CLI-46 e CLI-51, `docs/research/appbarber/` (só como referência), as regras da
demonstração em `apps/cliente/lib/demo/demo_availability.dart` e nos repositórios de
demonstração de `booking` e `appointments`.

## Contexto

A spec 002 deixou o app da cliente inteiro navegável com dados de demonstração, inclusive
agendar (fluxo D), Agendamentos, cancelar, remarcar, lista de espera e lembrete (fluxo E).
As regras que o dono decidiu já moram nos repositórios de demonstração, que fazem o papel
do banco: o horário marcado sai da agenda de quem atende, cancelar devolve o horário,
remarcar fora do prazo vale uma vez, e o horário é conferido de novo ao confirmar.

Esta spec troca a demonstração pela agenda de verdade, atrás das mesmas interfaces que as
telas já usam (`AvailabilityRepository`, `BookingRepository` e `AppointmentsRepository`,
contrato da spec 002), e acrescenta o que a demonstração não tem: o lado do salão, a
sincronia ao vivo entre os dois lados, os lembretes de verdade e a lista de espera que
avisa quando abre uma vaga. A regra 17 do `CLAUDE.md` é o centro dela: **a agenda decide,
a tela mostra**. Horário livre, conflito, prazo e mudança de situação são decididos no
banco; o horário marcado sai da agenda da profissional na hora, e o mesmo horário nunca é
marcado duas vezes.

### Divisa com a spec 004 (catálogo e equipe)

| A spec 004 cuida de | Esta spec cuida de |
|---|---|
| serviços (duração, opções, adicionais, intervalo de limpeza, preço), profissionais, quem faz o quê, jornadas, horário de funcionamento, feriados, folgas e ausências, identidade e fotos do salão, e a leitura do catálogo e da equipe | blocos de agenda com a regra que impede conflito (ADR-0006), o cálculo dos horários livres a partir das entradas da spec 004, agendar, remarcar, cancelar, lista de espera, situações e transições, confirmação de presença, falta marcada pelo salão, lembretes e avisos da agenda, sincronia ao vivo, as regras da agenda do salão (EST-06) e o "próximo horário" de cartões e perfis |

O que esta spec espera receber da spec 004 está listado, como premissa, em
[Entradas que vêm da spec 004](#entradas-que-vêm-da-spec-004).

## Clarifications

### Perguntas abertas para o dono (23/11/2026)

A spec está escrita com a recomendação de cada pergunta (marcada com Qn no texto). Trocar
a resposta depois do plano custa refazer a parte afetada.

**Q1. Como o salão vê e mexe na agenda durante o beta?** O app Horélia Negócios ainda não
tem telas desenhadas (o inventário `NEG-xx` nasce na Fase 4). Sem um lado do salão, a
agenda não fica igual nos dois lados: o que o salão marca pelo WhatsApp, por telefone ou
no balcão não entra, e o mesmo horário acaba marcado duas vezes, uma no app e outra no
caderno.

- **Recomendação:** uma **agenda do salão mínima** no Horélia Negócios, na web
  (ADR-0013), feita com o design system atual e uma rodada curta de desenho (três telas:
  entrar e escolher o salão, a agenda do dia e da semana, o detalhe do horário). Ela faz
  só o que esta spec precisa: ver o dia e a semana por profissional, ao vivo (dona e
  gerência veem todas, a profissional vê a dela); bloquear e liberar horário com um recado
  livre, que também serve para registrar quem marcou por fora ("Maria, escova, pelo
  WhatsApp"); cancelar um horário com motivo; marcar "concluído" ou "faltou"; ver o recado
  e o WhatsApp da cliente. Ficam para a spec do Negócios: encaixar uma cliente com ficha,
  remarcar pelo salão, editar regras, jornadas e catálogo, comanda e caixa.
  **Atualização (02/12/2026):** encaixar e remarcar pelo salão estão na spec 008; regras,
  jornadas e catálogo, na spec 009.
- **Custo:** recomendado: cerca de 1 a 1,5 semana (desenho curto, três telas, publicação
  na web com HTTPS, entrada com a mesma conta da spec 003). O `CLAUDE.md` (seção 13) pede
  2FA no painel web da dona: somar 1 a 2 dias, ou deixar o 2FA para antes do beta com
  salões de fora. **Sem tela** (só avisos por e-mail e um resumo diário da agenda, com
  bloqueios e faltas feitos por você a pedido do salão): cerca de 3 dias, mas o salão não
  bloqueia horário, as marcações por fora colidem com as do app e você vira o operador da
  agenda de cada salão. **Agenda completa do Negócios** (encaixe com ficha, remarcar,
  arrastar horários): 3 a 4 semanas, e é a spec da Fase 4.
- A spec 004 tem a mesma dúvida para catálogo, equipe e jornadas: vale responder as duas
  juntas.

**Q2. Como os lembretes e avisos chegam à cliente antes de existir notificação push?** A
cliente escolhe a antecedência do lembrete (24 h, 6 h, 2 h ou 30 min), e as telas dizem
"pela notificação do app e pelo WhatsApp" (CLI-36, CLI-46). Hoje: o push está decidido,
mas a conta do Firebase não existe e, no iPhone, push exige a conta paga de desenvolvedor
da Apple, que só vem com as lojas (decisão de 23/11/2026); o WhatsApp é provisório (conta
da Meta, número da Horélia, modelos aprovados, custo por mensagem, franquia por plano em
aberto na Q14); o e-mail precisa do domínio confirmado (sem ele, o Resend só entrega para o
seu e-mail), e o plano gratuito tem 100 envios por dia, divididos com os códigos de entrada.

- **Recomendação:** o servidor agenda cada lembrete e cada aviso uma vez, sem depender do
  canal, e guarda o que saiu. Os canais entram nesta ordem: (1) a lista de notificações do
  app (CLI-51), sempre; (2) e-mail, assim que o domínio estiver confirmado, o que a spec
  003 já exige para pessoas de fora entrarem; (3) WhatsApp, antes de abrir o beta para
  muitos salões, quando você criar a conta da Meta e fechar a franquia (Q14); (4) push,
  com a spec de notificações (EP-07): Android primeiro, iPhone quando houver a conta da
  Apple. O salão recebe os avisos por e-mail e vê a agenda ao vivo (Q1). As telas passam a
  citar só os canais ligados de verdade (troca de texto, sem prancha nova).
- **Custo:** recomendado: a agenda de envios e os modelos de e-mail (2 a 3 dias). O plano
  pago do Resend entra quando os envios passarem de 100 por dia: com 3 a 4 e-mails por
  agendamento, a partir de uns 25 agendamentos por dia (a meta de 1.500 por mês dá cerca de
  50). **WhatsApp primeiro:** é o canal que a cliente lê, mas depende da verificação da Meta
  e da aprovação dos modelos (de dias a semanas) e custa por mensagem desde o primeiro
  aviso. **Lembrete só no aparelho** (agendado pelo próprio app): de graça e funciona no
  iPhone sem a Apple, mas pede uma dependência nova (ADR) e erra quando o salão cancela com
  o app fechado.

**Q3. Confirmar presença (Q21 do `decisions.md`): quando o pedido aparece e o que acontece
se ela não responder?**

- **Recomendação:** o pedido abre 24 h antes do horário (ou logo ao agendar, se faltar
  menos que isso), aparece no cartão e no detalhe ("Você vem?", CLI-40 e CLI-41) e vai
  junto do lembrete, seja qual for a antecedência que ela escolheu, sem mensagem a mais.
  Sem resposta, nada acontece sozinho: o horário continua marcado e o salão vê "sem
  resposta", podendo chamar pelo WhatsApp. Combina com "sem punição no MVP".
- **Custo:** recomendado: baixo. **O salão escolhe se pede ou não:** mais uma regra (meio
  dia). **Cancelar sozinho quem não responder em X horas** e passar a vaga para a lista de
  espera: protege mais contra falta, mas cancela clientes que só esqueceram de responder,
  contradiz "sem punição" e depende de um canal confiável que ainda não existe. Não
  recomendado no beta.

**Q4. Quem fecha o atendimento, e se ninguém fechar?** A decisão de produto diz que a
profissional ou a dona toca em "Concluir" ou marca "Faltou". A avaliação só vale depois de
concluído (CLI-44). Se o salão esquece, a cliente nunca avalia e a taxa de faltas sai
errada.

- **Recomendação:** a dona, a gerência ou a profissional do horário marca "concluído" a
  partir do início, ou "faltou" depois da tolerância de atraso. O que ficar sem marcar até
  o fim do dia seguinte (no fuso do salão) vira "concluído" sozinho, com registro de que
  foi automático, e a dona ou a gerência ainda corrige para "faltou" por 7 dias. No fim de
  cada dia o salão recebe a lista do que ficou sem fechar (por e-mail, Q2, e na agenda, Q1).
- **Custo:** recomendado: uma tarefa agendada e o resumo do dia (1 dia). **Sem fechar
  sozinho:** a avaliação espera o salão, e em Anteriores o horário fica "a confirmar pelo
  salão" até alguém marcar. **Fechar sozinho já no fim do horário:** mais simples, mas toda
  falta depende de o salão lembrar de corrigir.

**Q5. O salão mexe na agenda com horários marcados à frente** (folga, jornada menor,
profissional desativada, serviço fora do ar).

- **Recomendação:** nada marcado muda sozinho. Folga, férias ou bloqueio por cima de um
  horário marcado é **recusado**, mostrando os horários que atrapalham. Diminuir a jornada,
  desativar uma profissional ou tirar um serviço do ar é **aceito**: os horários marcados
  continuam valendo, aparecem para o salão marcados ("fora da jornada", "profissional
  desativada"), e o salão decide entre manter e cancelar com aviso à cliente.
  > **Nota (spec 009):** a lista fica no Negócios, na tela "Para decidir" (NGW-17, spec 009, P1 = B).
- **Custo:** recomendado: a conferência e a lista (meio dia a 1 dia, dividido com a spec
  004). **Cancelar sozinho com aviso:** mais rápido para o salão e perigoso (um erro na
  jornada cancela uma semana de clientes). **Aceitar a folga por cima e deixar "a
  resolver":** quebra a regra de que a agenda nunca tem dois compromissos ao mesmo tempo
  (ADR-0006, constitution II).

**Q6. Salão suspenso ou encerrado com horários marcados** (a spec 001 deixou para cá).

- **Recomendação:** **suspenso** pela Horélia: some da busca (spec 001), não mostra
  horários livres nem recebe agendamento novo; os já marcados continuam valendo, a cliente
  ainda cancela (remarcar não, porque não há horário livre), e a equipe continua vendo a
  agenda, cancelando e fechando atendimentos. **Encerrado** pela dona: antes de ficar só
  leitura, todos os horários futuros são cancelados pelo salão, e cada cliente recebe o
  aviso (NEG-08). **Atraso na assinatura** (NEG-07): nada muda para as clientes
  (`planos.md`, seção 5).
- **Custo:** recomendado: baixo; o encerramento da spec 001 passa a cancelar os horários
  (numa migration nova, porque a da spec 001 já estará aplicada). **Cancelar tudo também
  na suspensão:** mais duro com as clientes e difícil de desfazer quando a suspensão acaba.

**Q7. O que o salão vê da cliente e como a conta se liga à ficha do salão** (a spec 003,
FR-020, deixou para cá).

- **Recomendação:** o primeiro agendamento num salão cria a ficha da cliente naquele
  salão, ligada à conta, com o nome e o WhatsApp da conta. O salão vê só isso, os
  agendamentos dela naquele salão e os recados; nunca o e-mail, os outros salões, os
  favoritos ou as avaliações de outros lugares. A conta nunca é ligada pelo celular a uma
  ficha que o salão criou à mão (spec 003, FR-020); juntar fichas repetidas fica para a
  spec de clientes (Fase 4). A base legal é executar o serviço que ela pediu (validar com o
  advogado, como o resto da seção 13 do `CLAUDE.md`).
- **Custo:** recomendado: baixo. **Só o primeiro nome e um link para o WhatsApp:** mais
  discreto, mas o salão não sabe com quem fala quando há duas Marias.

**Atualização (spec 008, 02/12/2026):** o salão também cria ficha sem conta (nome e celular), e
a ficha sem conta só passa para a conta com o aceite da cliente no app (escolhas 2, 3 e 5 da
spec 008).

**Q8. Valores padrão das regras da agenda e as regras pequenas que nenhum documento
fixou.** A EST-06 diz que todas as regras são configuráveis pelo salão, mas não há valor
padrão nem tela para mudar no beta (Q1). Os valores abaixo valem para todo salão até ele
pedir outro.

| Regra | Padrão recomendado | De onde vem |
|---|---|---|
| Antecedência mínima para marcar | 30 min | demonstração |
| Horizonte (até quando dá para marcar) | 60 dias | demonstração |
| Passo dos horários | 30 min, contados do início de cada faixa da jornada | V2 (CLI-31: 09:00, 09:30) |
| Prazo para cancelar e remarcar livremente | 24 h antes | demonstração e V2 (CLI-33, CLI-42) |
| Tolerância de atraso | 15 min | sem fonte |
| Horários futuros por cliente em cada salão | até 3 | sem fonte |
| Dois horários da mesma cliente ao mesmo tempo (em qualquer salão) | recusado | sem fonte |
| "Poucas vagas" no calendário | até 2 horários livres no dia | demonstração |
| "Sem preferência": quem atende | a profissional menos ocupada no dia; empate pela ordem da equipe | `ARCHITECTURE.md` 7.2 (a demonstração usa só a ordem da equipe) |
| "Sem preferência" ligado | sim, em todo salão | EST-06 |
| Remarcar: com quem | os mesmos serviços e as mesmas profissionais; quem marcou "sem preferência" fica com a que recebeu | demonstração e V2 (CLI-43: "Mesmos serviços e equipe") |
| Intervalo de limpeza | ocupa só a profissional, depois do último serviço dela no agendamento; o serviço e o intervalo cabem na jornada | sem fonte |
| Lembrete com a antecedência já passada ao marcar | vai na próxima opção menor que ainda dá (6 h, 2 h, 30 min); nenhum se faltar menos de 30 min | sem fonte |
| Lembrete que cairia no silêncio (21h às 8h, CLI-62) | adiado para as 8h, se ainda faltar ao menos 30 min; senão, antecipado para as 20h da véspera (o lembrete não usa a exceção "do mesmo dia", que fica para avisos como cancelamento e vaga) | sem fonte |
| Lembrete no silêncio quando as duas saídas já passaram (por exemplo, marcou às 22h para as 8h15) | nenhum lembrete: o aviso de horário confirmado acabou de chegar (linha acrescentada em 03/12/2026, achado F10; research R15) | sem fonte |
| Cliente cancela até | o início do horário | sem fonte |
| Salão cancela até | o início do horário; depois, só fecha (concluído ou faltou) | sem fonte |
| Recado para o salão | até 300 caracteres | sem fonte |
| Lista de espera | uma entrada por dia escolhido; vence no fim do dia; vagas abertas juntas (em até 5 min) viram um aviso só | V2 (CLI-36) e sem fonte |

- **Custo:** trocar um valor é barato antes e depois do plano. O que muda o desenho é tirar
  uma regra (por exemplo, deixar a mesma cliente com dois horários ao mesmo tempo).

## User Scenarios & Testing *(mandatory)*

As histórias valem para o app da cliente (telas da spec 002, sem redesenho) e para o lado
do salão (superfície da Q1). Cada uma é provada por testes do banco agindo como cada tipo
de pessoa, e pelos testes de tela e de fluxo da `WORKFLOW.md` (4.5) que se aplicam.

Os exemplos usam o Studio Bela Flor (fuso `America/Sao_Paulo`), com a Ana Paula (escova),
a Juliana (escova) e a Bianca (manicure), e as regras da Q8.

### User Story 1 - Ver os horários livres de verdade (Priority: P1) · US-040 · EP-05

A cliente, com conta ou como convidada, escolhe os serviços e com quem (ou "sem
preferência") e vê o mês com a situação de cada dia, os horários livres do dia escolhido
e, num dia lotado, os mais próximos. Os cartões dos salões e da equipe mostram o próximo
horário livre de verdade.

**Why this priority**: sem horário livre de verdade, nada mais desta spec existe, e é a
primeira coisa que a cliente consulta antes de decidir.

**Independent Test**: num salão de teste com três profissionais, jornadas e alguns
horários já marcados, conferir que o calendário, os horários do dia e o próximo horário
batem com a jornada menos o que está ocupado, para um serviço, para dois em sequência e
para "sem preferência".

**Acceptance Scenarios**:

1. **Dado** a Ana atendendo das 9h às 18h e um horário dela das 10h às 11h, **Quando** a
   cliente pede os horários da Ana para uma escova de 45 min nesse dia, **Então** vê os
   horários a cada 30 min em que os 45 min cabem inteiros, nenhum que encoste no das 10h às
   11h e nenhum que termine depois das 18h.
2. **Dado** "sem preferência" numa escova que a Ana e a Juliana fazem, **Quando** a cliente
   pede os horários, **Então** um horário aparece se pelo menos uma das duas estiver livre
   nele.
3. **Dado** escova com a Ana e, em seguida, manicure com a Bianca, **Quando** a cliente
   pede os horários, **Então** só aparece o início em que a escova cabe na agenda da Ana e,
   logo no fim dela, a manicure cabe na da Bianca.
4. **Dado** o calendário do mês, **Quando** ela abre, **Então** cada dia aparece com vagas,
   com poucas vagas, lotado ou fechado (passado, além do horizonte, dia em que o salão não
   abre ou sem jornada de ninguém que faça o serviço), e mudar de mês recarrega os dias
   (regra 14).
5. **Dado** um dia lotado, **Quando** ela o escolhe, **Então** vê até três horários livres
   mais próximos e o convite para a lista de espera (CLI-32).
6. **Dado** o dia de hoje, **Quando** ela pede os horários, **Então** nenhum começa antes da
   antecedência mínima do salão, e nenhum dia além do horizonte aparece com vaga.
7. **Dado** uma convidada, **Quando** consulta horários, **Então** vê os mesmos horários
   livres de quem tem conta, sem nenhum dado de quem marcou nem do motivo de um bloqueio.
8. **Dado** os cartões do Início, do Descobrir, dos Favoritos e da equipe, **Quando**
   aparecem, **Então** o próximo horário de cada profissional é o primeiro em que ela está
   livre para o serviço mais curto que faz, o do salão é o mais cedo da equipe, e o filtro
   "Horário hoje" mostra só salões com horário livre ainda hoje.
9. **Dado** um salão em rascunho, em análise, suspenso ou encerrado, **Quando** alguém pede
   os horários dele, **Então** não vem horário nenhum.
10. **Dado** a Ana com login, atendendo também no Espaço Dália, com um horário lá das 14h
    às 15h, **Quando** a cliente pede os horários da Ana no Studio Bela Flor, **Então**
    esse intervalo não aparece como livre (PER-03).

---

### User Story 2 - Marcar um horário (Priority: P1) · US-041 · EP-05

A cliente com conta e cadastro completo confirma na revisão (CLI-33). Com o horário ainda
livre, ele é marcado na hora, sem aprovação do salão; aparece em Agendamentos e na agenda
do salão, e sai dos horários livres de todo mundo.

**Why this priority**: é o coração do produto ("Agendamento direto", decisão de
23/11/2026).

**Independent Test**: marcar um horário, conferir que nasceu confirmado, que a agenda de
quem atende ficou ocupada, que o salão o vê e que o horário saiu da lista de livres.

**Acceptance Scenarios**:

1. **Dado** um horário livre, **Quando** a cliente confirma, **Então** o agendamento nasce
   confirmado, ela vê "Horário marcado" (CLI-35) com quem atende cada serviço, e o horário
   não aparece mais como livre para ninguém.
2. **Dado** "sem preferência", **Quando** confirma, **Então** o salão atribui a
   profissional pela regra da Q8, e o resultado já mostra o nome dela.
3. **Dado** dois serviços em sequência, **Quando** confirma e um deles não cabe mais,
   **Então** nada é marcado (os dois ou nenhum), e ela vê "Esse horário acabou de ser
   reservado" com os mais próximos (CLI-37).
4. **Dado** o toque duplo em "Confirmar agendamento", ou a rede que cai e volta durante a
   confirmação, **Quando** o mesmo pedido chega duas vezes, **Então** existe um agendamento
   só (regra 13).
5. **Dado** uma convidada, **Quando** confirma, **Então** é convidada a entrar e volta para
   a revisão com as mesmas escolhas (regra 16, spec 003); se o horário foi pego no meio,
   vê a CLI-37.
6. **Dado** uma conta com o cadastro incompleto, **Quando** tenta confirmar, **Então**
   completa o cadastro antes (spec 003, FR-019).
7. **Dado** um horário que, enquanto ela revisava, ficou mais perto do que a antecedência
   mínima, **Quando** confirma, **Então** é recusado como horário indisponível, com os mais
   próximos.
8. **Dado** uma cliente que já tem o limite de horários futuros naquele salão (Q8),
   **Quando** confirma outro, **Então** é recusada com o aviso do limite, e nada é marcado.
9. **Dado** o primeiro agendamento dela num salão, **Quando** confirma, **Então** o salão
   passa a ver a ficha dela (Q7) e o recado que ela escreveu aparece no horário.
10. **Dado** um preço, uma duração ou o prazo de cancelamento que o salão muda depois,
    **Quando** ela abre o agendamento, **Então** vê os valores e o prazo de quando marcou.

---

### User Story 3 - O mesmo horário nunca é marcado duas vezes (Priority: P1) · US-042 · EP-05

Duas clientes, uma cliente e o salão, ou dois salões da mesma profissional disputam o
mesmo intervalo. Só um passa, e quem chega depois recebe uma resposta clara, sem nada
marcado no nome dela.

**Why this priority**: conflito de agenda é bug S1 (`WORKFLOW.md` 4.4) e quebra a
promessa central da Horélia (regra 17, constitution II).

**Independent Test**: disparar dez confirmações ao mesmo tempo para o mesmo intervalo, em
cada combinação de canal; exatamente uma passa.

**Acceptance Scenarios**:

1. **Dado** duas clientes na revisão das 15h da Ana, **Quando** as duas confirmam ao mesmo
   tempo, **Então** uma vê "Horário marcado" e a outra "Esse horário acabou de ser
   reservado" (CLI-37).
2. **Dado** o salão bloqueando das 15h às 17h da Ana enquanto uma cliente confirma as 15h,
   **Quando** os dois chegam juntos, **Então** vale o que chegou primeiro: se foi o
   bloqueio, a cliente vê a CLI-37; se foi a cliente, o bloqueio é recusado mostrando o
   horário dela.
3. **Dado** a Ana, com login, em dois salões, **Quando** duas clientes, uma em cada salão,
   confirmam horários que se sobrepõem, **Então** só uma passa.
4. **Dado** uma cliente remarcando para as 16h enquanto outra marca as 16h, **Quando** as
   duas chegam juntas, **Então** só uma fica com as 16h; se perder, a que remarcava
   continua no horário antigo.
5. **Dado** a disputa vinda de qualquer canal (app, agenda do salão, aviso da lista de
   espera), **Então** a regra é a mesma, porque quem decide é a agenda, não a tela.

---

### User Story 4 - O salão acompanha e mexe na agenda (Priority: P1) · US-043 · lado do salão (Q1)

A dona, a gerência e as profissionais veem a agenda do salão ao vivo, cada uma dentro do
seu papel, e fazem o mínimo para a agenda ser a mesma dos dois lados: bloquear e liberar
horário (inclusive para quem marcou por fora), cancelar um horário com motivo e fechar o
atendimento.

**Why this priority**: sem o lado do salão não existe sincronia, e as marcações feitas
fora do app colidem com as do app.

**Independent Test**: com uma dona, uma pessoa de gerência e recepção e duas
profissionais, cada uma faz cada ação permitida e tenta as proibidas.

**Acceptance Scenarios**:

1. **Dado** uma cliente que marca pelo app, **Quando** a agenda do salão está aberta,
   **Então** o horário aparece em até 5 s, com nome e WhatsApp da cliente, serviços, quem
   atende, recado e situação.
2. **Dado** a dona ou a gerência, **Quando** abre a agenda, **Então** vê a de todas as
   profissionais; **Dado** uma profissional, **Então** vê só a dela (PER-07), e nas horas
   em que ela atende em outro salão vê apenas "ocupado", sem detalhe.
3. **Dado** um horário livre, **Quando** a profissional bloqueia a própria agenda (ou a dona
   ou a gerência bloqueia a de qualquer uma) com um recado, **Então** o intervalo sai dos
   horários livres na hora; **Quando** ela libera, **Então** o intervalo volta, e quem está
   na lista de espera daquele dia e serve é avisada.
4. **Dado** um horário marcado que ainda não começou, **Quando** a dona, a gerência ou a
   profissional dele cancela com um motivo, **Então** a cliente é avisada (Q2), o horário
   volta a ficar livre e o motivo fica no histórico.
5. **Dado** uma profissional, **Quando** tenta bloquear, cancelar ou fechar um horário de
   uma colega, **Então** é recusada.
6. **Dado** um horário que já começou, **Quando** o salão marca "concluído", **Então** fica
   concluído; **Quando** marca "faltou" antes de passar a tolerância de atraso, **Então** é
   recusado; depois dela, fica "faltou" (US-050).
7. **Dado** uma cliente que cancela ou remarca, **Quando** acontece, **Então** o salão vê na
   agenda em até 5 s, com a marca "fora do prazo" quando for o caso, e recebe o aviso (Q2).
8. **Dado** uma pessoa de outro salão, **Quando** tenta ler ou mexer nesta agenda,
   **Então** é recusada.

---

### User Story 5 - A mesma agenda dos dois lados, ao vivo (Priority: P1) · US-044 · EP-06

Qualquer mudança (marcar, remarcar, cancelar, bloquear, confirmar presença, fechar o
atendimento) aparece no outro lado sem ninguém atualizar a tela, e ninguém age em cima de
uma informação velha sem saber.

**Why this priority**: é o pedido do dono ("tudo sincronizado entre a cliente e o
salão") e o que a Horélia vende contra o agendamento por WhatsApp.

**Independent Test**: um aparelho da cliente e uma agenda do salão abertos; cada ação de
um lado aparece no outro, medindo o tempo; depois, o mesmo com um dos dois sem internet.

**Acceptance Scenarios**:

1. **Dado** a cliente com Agendamentos aberto, **Quando** o salão cancela o horário dela,
   **Então** a lista e o detalhe mostram "Cancelado pelo salão" em até 5 s, e ela recebe o
   aviso.
2. **Dado** a cliente com o app fechado, **Quando** o salão muda algo, **Então** ela vê a
   situação nova assim que abre o app.
3. **Dado** a cliente olhando os horários de um dia, **Quando** outra pessoa pega um deles,
   **Então** ao confirmar ela recebe a CLI-37 com os mais próximos, e ao voltar para a
   tela os horários são buscados de novo.
4. **Dado** a mesma conta em dois aparelhos, **Quando** ela cancela em um, **Então** o outro
   mostra o cancelamento em até 5 s.
5. **Dado** a cliente sem internet, **Quando** tenta marcar, cancelar, remarcar, confirmar
   presença ou entrar na lista de espera, **Então** vê o estado sem internet, nada fica
   pela metade nem guardado para enviar depois, e o que escolheu continua na tela para
   tentar de novo (regra 13).
6. **Dado** a internet que volta, **Quando** a tela reabre ou volta a ficar visível,
   **Então** mostra a situação atual, inclusive o que mudou enquanto estava sem internet.
7. **Dado** a agenda do salão aberta sem internet, **Quando** a conexão volta, **Então** ela
   recarrega e mostra o que mudou.

---

### User Story 6 - Cancelar (Priority: P2) · US-045 · EP-06

A cliente cancela pelo app (CLI-42). Dentro do prazo, cancela direto; fora do prazo, é
avisada e cancela só se confirmar, sem punição. O horário volta para a agenda na hora e
vai para a lista de espera.

**Why this priority**: cancelar pelo app libera a vaga para outra cliente e tira o
"cancelamento por WhatsApp" da rotina do salão; depende de marcar existir.

**Independent Test**: cancelar um horário dentro do prazo e outro fora, conferindo a
situação, a agenda, o lembrete, o aviso ao salão e o aviso à lista de espera.

**Acceptance Scenarios**:

1. **Dado** um horário dentro do prazo, **Quando** ela cancela (com ou sem motivo),
   **Então** ele fica "cancelado pela cliente", o horário volta para a agenda, o lembrete
   não sai mais, o salão é avisado e quem está na lista de espera e serve também.
2. **Dado** um horário fora do prazo, **Quando** ela toca em cancelar, **Então** vê "Falta
   menos de 24 horas" (com o prazo do salão) e só cancela com "Cancelar mesmo assim"; nada
   a mais acontece com ela, e o salão vê "cancelou fora do prazo".
3. **Dado** um horário que já começou, ou já cancelado, concluído ou com falta, **Quando** ela
   tenta cancelar (inclusive por um link antigo), **Então** é recusado com um estado claro
   (regra 15).
4. **Dado** o prazo que acaba enquanto ela está na tela de cancelar, **Quando** confirma,
   **Então** recebe o aviso de fora do prazo antes de qualquer cancelamento.
5. **Dado** um link para o agendamento de outra pessoa, **Quando** ela abre, **Então** vê
   "não encontrado", nunca o dado de outra.

---

### User Story 7 - Remarcar (Priority: P2) · US-046 · EP-06

A cliente muda o dia e o horário (CLI-43), com os mesmos serviços e profissionais. Dentro
do prazo é livre; depois do prazo, vale uma vez por agendamento, e o salão é avisado na
hora (decisão de 23/11/2026).

**Why this priority**: remarcar segura a cliente e é melhor para o salão do que a falta ou
o cancelamento tardio.

**Independent Test**: remarcar dentro do prazo duas vezes, depois fora do prazo uma vez, e
conferir que a terceira tentativa fora do prazo é recusada.

**Acceptance Scenarios**:

1. **Dado** um horário dentro do prazo, **Quando** ela escolhe um novo dia e horário,
   **Então** o agendamento passa para o horário novo com os mesmos serviços e
   profissionais, o antigo volta para a agenda na hora, o lembrete é refeito e o salão é
   avisado.
2. **Dado** um horário fora do prazo que ainda não foi remarcado fora do prazo, **Quando**
   ela toca em remarcar, **Então** vê antes "Faltam menos de 24 h. Você pode remarcar uma
   vez, e o salão é avisado na hora."; ao confirmar, remarca, e o salão vê "remarcou fora
   do prazo".
3. **Dado** um agendamento já remarcado fora do prazo e com o horário novo também dentro
   do prazo, **Quando** ela abre o detalhe, **Então** "Remarcar" não aparece, só "Cancelar";
   um pedido por link antigo é recusado.
4. **Dado** o horário novo pego por outra pessoa no meio, **Quando** ela confirma, **Então**
   nada muda (continua no horário antigo) e ela vê os mais próximos.
5. **Dado** presença já confirmada, **Quando** ela remarca, **Então** a situação volta para
   "confirmado", e o pedido de presença vale para o horário novo.
6. **Dado** um horário dentro do prazo, **Quando** ela remarca para outro também longe,
   **Então** o prazo passa a contar do horário novo, com as horas de antecedência de
   quando marcou, e o direito de remarcar uma vez fora do prazo continua.

> **Nota (03/12/2026, achado F11):** se o prazo vence com a tela aberta (ela abriu dentro do
> prazo e confirma depois), o servidor recusa com `reschedule_notice_passed`; o app mostra
> o aviso do cenário 2 e, se ela confirmar, reenvia aceitando remarcar fora do prazo
> (research R7).

---

### User Story 8 - Lista de espera (Priority: P2) · US-047 · EP-06

Num dia lotado, ou quando nenhum horário serve, a cliente entra na lista de espera com os
dias e períodos que servem (CLI-36). Quando abre uma vaga que serve, todas as clientes da
lista para aquela vaga são avisadas ao mesmo tempo, e quem confirmar primeiro fica com ela
(texto da V2, CLI-36 e CLI-51).

**Why this priority**: é como a Horélia enche a vaga cancelada (VIS-07), mas depende de
cancelar e remarcar existirem.

**Independent Test**: três clientes na lista do mesmo sábado; uma quarta cancela um
horário de sábado de manhã; as três são avisadas, duas tentam, uma fica com a vaga e a
outra continua na lista.

**Acceptance Scenarios**:

1. **Dado** um dia lotado ou sem horário que sirva, **Quando** ela entra na lista com os
   mesmos serviços e escolhas, alguns dias e períodos, **Então** fica uma entrada por dia,
   que aparece em Agendamentos ("Na lista de espera", CLI-40).
2. **Dado** entradas para sábado de manhã, **Quando** abre um horário que serve
   (cancelamento, remarcação, bloqueio liberado, jornada aumentada, folga retirada),
   **Então** todas as clientes com entrada que serve são avisadas ao mesmo tempo ("Abriu
   uma vaga", CLI-51), e ninguém fica com o horário reservado.
3. **Dado** duas avisadas, **Quando** as duas tocam em "Quero a vaga" e confirmam, **Então**
   a primeira fica com ela; a segunda vê a CLI-37 e continua na lista.
4. **Dado** uma entrada com a profissional escolhida, **Quando** abre vaga só com outra
   profissional, **Então** ela não é avisada.
5. **Dado** que ela marca um horário naquele salão naquele dia (pela lista ou não),
   **Então** a entrada daquele dia sai da lista sozinha.
6. **Dado** o dia da entrada que acaba, **Então** a entrada vence e sai de Próximos.
7. **Dado** "Sair" no cartão da lista (CLI-40), **Então** a entrada sai.
8. **Dado** que, ao entrar, já existe um horário que serve, **Então** ela é avisada na hora.
9. **Dado** várias vagas abertas juntas (o salão libera uma tarde inteira), **Então** ela
   recebe um aviso só.
10. **Dado** a vaga que abre às 22h para o dia seguinte, **Então** o aviso sai às 8h
    (silêncio das 21h às 8h, CLI-62); **Dado** uma vaga que abre às 7h para o mesmo dia,
    **Então** o aviso sai na hora.

---

### User Story 9 - Lembretes e avisos da agenda (Priority: P2) · US-048 · EP-07

A cliente recebe o lembrete na antecedência que escolheu (CLI-46, CLI-62) e os avisos do
que muda no horário dela; o salão recebe os avisos do que as clientes fazem. Os canais
seguem a Q2.

**Why this priority**: o lembrete é a proteção contra falta do MVP sem sinal (ADR-0010),
mas só tem sentido depois de marcar e cancelar.

**Independent Test**: com o relógio de teste, marcar, trocar a antecedência, remarcar e
cancelar, conferindo o momento e o conteúdo de cada envio e que nenhum sai para horário
cancelado.

**Acceptance Scenarios**:

1. **Dado** um agendamento com a antecedência das preferências dela (24 h se ela nunca
   escolheu), **Quando** chega a hora, **Então** ela recebe o lembrete com o salão, os
   serviços, o dia e a hora no fuso do salão e o endereço, pelos canais ligados (Q2), e ele
   aparece na lista de notificações.
2. **Dado** a CLI-46, **Quando** ela troca para "2 horas antes", **Então** o lembrete passa a
   sair 2 h antes.
3. **Dado** um agendamento remarcado, **Então** o lembrete sai pela hora nova; **Dado** um
   cancelado (por ela ou pelo salão), **Então** não sai.
4. **Dado** um horário marcado com menos tempo do que a antecedência escolhida, **Então** o
   lembrete segue a regra da Q8.
5. **Dado** um lembrete que cairia entre 21h e 8h, **Então** segue a regra do silêncio da Q8.
6. **Dado** o horário marcado (CLI-35), **Então** ela recebe o aviso "Horário confirmado"
   (CLI-51).
7. **Dado** uma cliente que marca, cancela ou remarca, **Então** o salão recebe o aviso (Q2),
   além de ver na agenda.
8. **Dado** uma falha de envio num canal, **Então** o envio é tentado de novo e não segura
   os outros canais, e nenhum dado pessoal vai para os registros técnicos.

---

### User Story 10 - Confirmar presença (Priority: P3) · US-049 · EP-06 · Q3

Perto do horário, a cliente diz que vem ("Você vem? Avise o salão.", CLI-41), e o salão
vê.

**Why this priority**: ajuda o salão a se planejar, mas a agenda funciona sem ela.

**Independent Test**: um horário a menos de 24 h mostra o pedido, ela confirma, o salão vê;
outro sem resposta continua marcado.

**Acceptance Scenarios**:

1. **Dado** um horário confirmado que começa em menos de 24 h (Q3), **Quando** ela abre
   Agendamentos ou o detalhe, **Então** vê "Você vem?" e "Confirmar presença".
2. **Quando** ela confirma, **Então** fica "Presença confirmada" (CLI-41), e o salão vê em
   até 5 s.
3. **Dado** nenhuma resposta até o horário, **Então** nada muda sozinho, e o salão vê "sem
   resposta".
4. **Dado** um horário a mais de 24 h, **Então** o pedido não aparece.
5. **Dado** a presença já confirmada, **Quando** ela toca de novo (ou abre um link antigo),
   **Então** continua confirmada, sem erro.
6. **Dado** um horário que já começou, foi cancelado ou fechado, **Quando** ela tenta
   confirmar, **Então** é recusado com um estado claro.

---

### User Story 11 - Fim do atendimento e histórico (Priority: P3) · US-050 · EP-06 · Q4

O salão fecha o atendimento como concluído ou como falta, e cada mudança do agendamento
fica num histórico que ninguém altera.

**Why this priority**: libera a avaliação (EP-08), mede faltas (a métrica do beta no
ADR-0010) e resolve disputas ("quem cancelou meu horário?").

**Independent Test**: fechar um atendimento como concluído, outro como falta, deixar um
sem fechar e conferir a situação, o fechamento automático e o histórico de cada um.

**Acceptance Scenarios**:

1. **Dado** um horário que começou, **Quando** o salão marca "concluído", **Então** a
   cliente o vê em Anteriores como concluído e pode avaliar.
2. **Dado** um horário marcado como "faltou", **Então** a cliente o vê em Anteriores como
   "Não compareceu", sem receber aviso.
3. **Dado** um horário sem fechar até o fim do dia seguinte, **Então** vira concluído
   sozinho (Q4), com registro de que foi automático.
4. **Dado** um fechamento errado, **Quando** a dona ou a gerência corrige dentro de 7 dias,
   **Então** muda, com registro de quem corrigiu.
5. **Dado** uma mudança de situação fora da tabela (por exemplo, cancelar um concluído),
   **Então** é recusada.
6. **Dado** qualquer ação desta spec, **Então** existe um registro com quem fez, em que
   papel, quando, de qual situação para qual e o motivo, quando houver; a dona lê o do
   salão dela; ninguém altera nem apaga.
7. **Dado** um horário que já terminou e ainda não foi fechado, **Quando** a cliente abre
   Agendamentos, **Então** ele está em Anteriores, "a confirmar pelo salão".

---

### User Story 12 - O salão muda a agenda com horários à frente (Priority: P3) · US-051 · EP-05 · Q5, Q6

O salão muda jornadas, folgas, profissionais, serviços ou regras, ou é suspenso ou
encerrado, com horários já marcados. Nada marcado muda sem alguém decidir, e a cliente é
avisada de tudo que a atinge.

**Why this priority**: acontece toda semana num salão, mas depende das histórias
anteriores e da spec 004.

**Independent Test**: com horários marcados na sexta, tentar folga na sexta, diminuir a
jornada, mudar o preço, desativar a profissional, suspender e encerrar o salão,
conferindo cada efeito.

**Acceptance Scenarios**:

1. **Dado** horários marcados na sexta, **Quando** o salão tenta pôr folga ou bloqueio por
   cima deles, **Então** é recusado, mostrando os horários que atrapalham (Q5).
2. **Dado** a jornada diminuída com horários marcados fora dela, **Então** eles continuam
   valendo e aparecem para o salão como "fora da jornada"; os horários livres novos já
   seguem a jornada nova.
3. **Dado** a duração ou o preço de um serviço mudados, **Então** os horários marcados
   ficam como foram marcados (ADR-0006).
4. **Dado** uma profissional desativada ou um serviço tirado do ar com horários à frente,
   **Então** os horários continuam valendo, e o salão vê a lista para decidir (Q5). A lista
   fica no Negócios, na tela "Para decidir" (NGW-17, spec 009).
5. **Dado** o salão suspenso, **Então** não aparece horário livre nem dá para marcar; os
   marcados continuam, e a cliente ainda pode cancelar (Q6).
6. **Dado** o salão encerrado pela dona, **Então** os horários futuros são cancelados pelo
   salão, e cada cliente é avisada (Q6, NEG-08).
7. **Dado** uma regra da agenda mudada (por exemplo, o prazo de cancelamento), **Então** ela
   vale para os agendamentos novos; os já marcados seguem a de quando foram marcados.

---

### Edge Cases

- **Fuso:** a cliente com o celular em outro fuso vê a hora do salão; "hoje", "amanhã", a
  virada do dia, os períodos (manhã, tarde, noite) e o silêncio das 21h às 8h são do fuso
  do salão. O relógio e o fuso do aparelho nunca decidem nada.
- **Horário de verão** (o Brasil não tem hoje, mas pode voltar por lei): uma hora local que
  não existe não é oferecida, uma hora que acontece duas vezes vale a primeira (ADR-0016),
  e um dia de 23 ou 25 h tem os horários certos. Provado com um fuso que muda de horário.
- **Meia-noite:** um horário que terminaria depois da meia-noite só existe se a jornada
  daquele dia for até lá; o calendário mostra o dia em que o horário começa.
- **Fuso do salão trocado com horários marcados:** cada horário continua no mesmo instante,
  e a hora mostrada passa a ser a do fuso novo.
- **Aparelho com a data errada:** não muda prazo, antecedência nem lembrete; quem decide é
  o servidor.
- **Link com parâmetro ruim (regra 15):** dia passado, além do horizonte ou inválido,
  agendamento que não existe, de outra pessoa, cancelado, já remarcado fora do prazo ou já
  fechado, e entrada da lista de espera vencida mostram um estado claro.
- **"Agendar de novo" com serviço ou profissional que saiu:** abre o passo do serviço ou da
  profissional, sem levar a escolha que não existe mais (regra 14).
- **Duas pessoas do salão no mesmo horário** (uma cancela, a outra fecha): vale a primeira;
  a segunda vê a situação nova e a ação dela é recusada.
- **Cancelar um só dos serviços de um agendamento com dois:** fora do MVP; cancela o
  agendamento inteiro, e ela marca de novo o que quiser.
- **Profissional sem login que ganha login e já atende em outro salão:** os horários dela
  passam a contar nos dois salões; se houver sobreposição, a ligação da conta é recusada até
  o salão resolver (entrada da spec 004).
- **Muitas clientes na lista para a mesma vaga:** todas são avisadas na mesma rodada, e a
  ordem de envio não favorece ninguém.
- **Vaga que abre e fecha antes de o aviso chegar:** quem toca em "Quero a vaga" vê a
  CLI-37 com os mais próximos e continua na lista.
- **Recado com dado de saúde** ("tenho alergia a acetona"): o recado é visto só pela
  cliente e pela equipe do salão com acesso àquele horário, nunca vai para registros
  técnicos, análise de uso ou avisos, e não substitui a anamnese (dado sensível,
  `CLAUDE.md` seção 7.11).
- **Conta excluída com horários marcados** (spec 003, FR-034): os horários futuros são
  cancelados ("conta excluída"), os salões são avisados, as entradas da lista de espera e
  os lembretes pendentes somem; os atendimentos já feitos ficam pelo prazo legal, sem nome
  e sem contato.
- **Muitas consultas de horário por um mesmo aparelho** (robô copiando a agenda): a
  resposta não tem dado pessoal; se aparecer abuso no beta, a proteção entra por ADR, como
  na spec 003.

## Requirements *(mandatory)*

### Functional Requirements

**Regras da agenda do salão**

- **FR-001**: Cada salão DEVE ter regras da agenda (EST-06): antecedência mínima, horizonte,
  passo dos horários, prazo para cancelar e remarcar livremente, tolerância de atraso,
  limite de horários futuros por cliente e "sem preferência" ligado ou não, com os padrões
  da Q8 desde a criação do salão. (US-040, US-041)
- **FR-002**: Mudar uma regra DEVE valer só para agendamentos novos e ficar no histórico do
  salão, com quem mudou, o antes e o depois. (US-051)

**Horários livres (US-040)**

- **FR-003**: Um horário DEVE ser oferecido só quando, para cada serviço pedido, existe uma
  profissional elegível (ativa, que faz o serviço, a escolhida ou qualquer uma em "sem
  preferência") livre durante o serviço inteiro e o intervalo de limpeza: dentro da jornada
  dela naquele dia, num dia em que o salão abre, sem nenhum compromisso na agenda dela (em
  qualquer salão em que ela atende, PER-03), depois da antecedência mínima e dentro do
  horizonte.
- **FR-004**: Vários serviços DEVEM acontecer em sequência, cada um começando no fim do
  anterior, com a mesma profissional ou com profissionais diferentes; o horário só é
  oferecido se todos couberem.
- **FR-005**: Os horários candidatos DEVEM seguir o passo do salão a partir do início de
  cada faixa da jornada, no fuso do salão, com o tratamento de horário de verão dos casos
  de borda.
- **FR-006**: O calendário do mês DEVE dar a cada dia uma situação: com vagas, poucas vagas
  (Q8), lotado ou fechado (passado, além do horizonte, salão fechado ou sem jornada de
  quem faz o serviço). (CLI-31, CLI-32, CLI-43)
- **FR-007**: Os horários de um dia DEVEM vir em ordem, no fuso do salão, agrupados em
  manhã (antes do meio-dia), tarde (do meio-dia às 18h) e noite (das 18h em diante).
- **FR-008**: Para um dia lotado ou um horário que acabou de ser pego, o sistema DEVE
  oferecer até três horários livres mais próximos, nunca o próprio horário pedido.
  (CLI-32, CLI-37)
- **FR-009**: O próximo horário livre DEVE ser, para cada profissional, o primeiro em que
  ela está livre para o serviço mais curto que faz, e, para o salão, o mais cedo da
  equipe; o filtro "Horário hoje" DEVE usar esse valor. (CLI-12, CLI-22, CLI-30, CLI-50)
  > **Nota (03/12/2026, achado F9):** o mesmo valor serve também ao "Quando: amanhã" da
  > página de resultados e às sugestões "Com horário hoje por aqui" (CLI-13, CLI-15b), como
  > o plano previa (research R19; migration `fill_availability_in_public_reads`).
- **FR-010**: Convidadas DEVEM poder consultar horários livres, e nenhuma resposta de
  horário livre DEVE revelar quem marcou, o que marcou ou o motivo de um bloqueio.
- **FR-011**: Só salões aprovados (aparecendo na busca ou abertos pelo endereço na web,
  spec 001) DEVEM ter horários livres; rascunho, em análise, suspenso e encerrado não têm.

**Marcar (US-041, US-042)**

- **FR-012**: Só uma cliente com conta e cadastro completo DEVE marcar (spec 003, FR-019);
  a convidada vê o convite para entrar e volta para a revisão (regra 16).
- **FR-013**: Ao confirmar, o sistema DEVE conferir de novo, num passo só, todas as regras
  do FR-003 e do FR-004 e marcar todos os serviços ou nenhum.
- **FR-014**: Com o horário livre, o agendamento DEVE nascer confirmado, sem aprovação do
  salão, e o horário DEVE sair dos horários livres de todo mundo no mesmo instante.
- **FR-015**: Em "sem preferência", o sistema DEVE atribuir a profissional pela regra da Q8,
  e o resultado DEVE mostrar quem atende cada serviço.
- **FR-016**: O agendamento DEVE guardar como foi marcado: serviços, opção e adicionais,
  duração e preço de cada um, quem atende, início e fim de cada serviço, o recado e as
  regras do salão naquele momento (prazo de cancelamento e tolerância). Mudanças depois no
  catálogo, na equipe ou nas regras NÃO DEVEM alterá-lo.
- **FR-017**: A cliente DEVE poder deixar um recado para o salão, opcional, com o limite da
  Q8.
- **FR-018**: O mesmo pedido de confirmação repetido (toque duplo, rede que cai e volta)
  DEVE resultar num agendamento só, com a mesma resposta.
- **FR-019**: O sistema DEVE recusar o agendamento que passe do limite de horários futuros
  da cliente naquele salão, ou que se sobreponha a outro horário dela (Q8).
- **FR-020**: O primeiro agendamento da cliente pelo app num salão DEVE criar a ficha dela
  naquele salão, ligada à conta (Q7), se ela ainda não tiver uma. O salão também cria fichas,
  sem conta (spec 008, US-081). O sistema NÃO DEVE ligar a conta, pelo celular, a uma ficha
  que o salão criou (spec 003, FR-020): a ficha sem conta só passa para a conta com o aceite
  da cliente no app (spec 008, US-086).
- **FR-021**: Um horário que não está mais livre DEVE ser recusado como "horário
  indisponível", sem nada marcado no nome da cliente, com os mais próximos (CLI-37).
- **FR-022**: A agenda de cada profissional NÃO DEVE ter, em momento nenhum, dois
  compromissos ativos ao mesmo tempo, venham de onde vierem (app, salão, lista de espera,
  outro salão da mesma profissional). A regra DEVE ser garantida pelo banco, não pela tela
  (ADR-0006, constitution II).

**Agenda do salão (US-043)**

- **FR-023**: A dona e a gerência DEVEM ver a agenda de todas as profissionais do salão; a
  profissional, só a dela (PER-07). Cada horário DEVE mostrar o nome e o WhatsApp da
  cliente, serviços, quem atende, início e fim, recado, situação, presença e as marcas
  "remarcou fora do prazo" e "cancelou fora do prazo".
- **FR-024**: A dona e a gerência DEVEM poder bloquear e liberar horário de qualquer
  profissional, e a profissional, da própria agenda, com um recado livre. Bloqueio por cima
  de compromisso DEVE ser recusado, mostrando o que atrapalha.
- **FR-025**: A dona, a gerência e a profissional do horário DEVEM poder cancelar um horário
  que ainda não começou, com motivo obrigatório; a cliente DEVE ser avisada, e o horário
  DEVE voltar a ficar livre.
- **FR-026**: O salão DEVE fechar o atendimento como concluído ou falta pela tabela de
  situações (FR-052), com o fechamento automático da Q4 (FR-054).
- **FR-027**: O salão DEVE ser avisado (Q2) de agendamento novo, cancelamento e remarcação
  feitos pela cliente, com a marca de fora do prazo quando for o caso.
- **FR-028**: O tempo que uma profissional com login tem ocupado em outro salão DEVE
  aparecer como "ocupado", sem nenhum detalhe do outro salão nem da cliente de lá.
- **FR-029**: O salão DEVE ter, já no beta, onde fazer o que pedem o FR-023 ao FR-028; a
  superfície é a da Q1.

**Ao vivo e sem internet (US-044)**

- **FR-030**: Com a tela aberta, uma mudança num agendamento DEVE aparecer no outro lado (o
  app da cliente, os outros aparelhos dela e a agenda do salão) em até 5 s; com a tela
  fechada, na próxima vez que abrir.
- **FR-031**: Os horários livres NÃO precisam mudar sozinhos na tela; DEVEM ser buscados de
  novo a cada vez que a tela é aberta ou volta a ficar visível, e conferidos de novo ao
  confirmar (FR-013).
- **FR-032**: Sem internet, nenhuma ação DEVE ficar guardada para depois nem pela metade; a
  tela DEVE mostrar o estado sem internet (DS-06), mantendo o que a pessoa escolheu ou
  digitou.
- **FR-033**: Quando a conexão volta, as telas DEVEM mostrar a situação atual do servidor,
  inclusive o que mudou enquanto estavam sem internet.
- **FR-034**: As atualizações ao vivo DEVEM respeitar as mesmas regras de acesso das
  leituras: ninguém recebe mudança de agendamento que não poderia ler.

**Cancelar (US-045)**

- **FR-035**: A cliente DEVE poder cancelar até o início do horário (Q8). Dentro do prazo,
  direto; fora do prazo, só depois de confirmar que sabe ("Cancelar mesmo assim", CLI-42),
  sem punição no MVP. O motivo é opcional, entre os da CLI-42.
- **FR-036**: Cancelar DEVE liberar o horário na hora, tirar o lembrete, avisar o salão,
  avisar a lista de espera (FR-041) e registrar se foi fora do prazo.

**Remarcar (US-046)**

- **FR-037**: Remarcar DEVE manter os serviços e as profissionais (Q8) e seguir as regras
  de um agendamento novo (FR-003, FR-004, FR-013). Ocupar o horário novo e liberar o antigo
  DEVE acontecer junto: ou os dois, ou nada.
- **FR-038**: Dentro do prazo, remarcar DEVE ser livre. Fora do prazo, DEVE valer uma vez
  por agendamento, com o aviso antes e o salão avisado na hora; depois disso, se o horário
  novo também estiver dentro do prazo, só cancelar DEVE ficar disponível (decisão de
  23/11/2026).
- **FR-039**: Depois de remarcar, a situação DEVE voltar a "confirmado", o prazo DEVE
  contar do horário novo com as horas guardadas no agendamento (FR-016), o lembrete DEVE
  ser refeito, e o horário antigo DEVE ir para a lista de espera (FR-041).

**Lista de espera (US-047)**

- **FR-040**: A cliente com conta DEVE poder entrar na lista de espera com o pedido que
  estava montando (serviços, escolhas e profissionais ou "sem preferência"), um ou mais
  dias dentro do horizonte e um ou mais períodos; cada dia vira uma entrada.
- **FR-041**: Quando um horário que serve a uma entrada fica livre, por qualquer motivo,
  o sistema DEVE avisar todas as entradas que servem na mesma rodada, sem reservar o
  horário para ninguém. Quem marcar primeiro fica com ele (FR-022); as outras recebem a
  CLI-37 se tentarem e continuam na lista.
- **FR-042**: Uma entrada DEVE servir para uma vaga quando é do mesmo salão, todos os
  serviços cabem pela regra do FR-003, a profissional escolhida (se houver) é a da vaga e
  o início cai no dia e num período da entrada.
- **FR-043**: Uma entrada DEVE sair da lista quando a cliente marca um horário naquele
  salão naquele dia, quando ela sai, quando o dia acaba ou quando a conta é excluída.
- **FR-044**: Vagas abertas juntas (Q8) DEVEM virar um aviso só por cliente; os avisos
  DEVEM respeitar o silêncio das 21h às 8h, menos os do mesmo dia; ao entrar na lista com
  um horário que já serve, a cliente DEVE ser avisada na hora.

**Lembretes e avisos (US-048)**

- **FR-045**: A cliente DEVE escolher a antecedência do lembrete entre 24 h, 6 h, 2 h e
  30 min, por agendamento (CLI-46), começando pela escolha das preferências (CLI-62) ou 24 h
  se ela nunca escolheu.
- **FR-046**: O servidor DEVE agendar o lembrete no início menos a antecedência e aplicar as
  regras da Q8 para antecedência já passada e para o silêncio.
- **FR-047**: Remarcar DEVE refazer o lembrete; cancelar, falta, conta excluída e salão
  encerrado DEVEM tirá-lo. Nenhum lembrete DEVE sair para horário cancelado ou mudado.
- **FR-048**: A cliente DEVE receber avisos de: horário confirmado, cancelado pelo salão,
  vaga na lista de espera e lembrete (com o pedido de presença, Q3). O salão DEVE receber
  avisos de: agendamento novo, cancelado pela cliente e remarcado pela cliente, com a marca
  de fora do prazo, e o resumo do que ficou sem fechar (Q4).
- **FR-049**: Os avisos DEVEM sair pelos canais da Q2 e ficar na lista de notificações do
  app da cliente (CLI-51), com marcar como lida e o ponto no sino. Os textos DEVEM estar em
  pt-BR, com hora no fuso do salão, e não DEVEM levar dado de outra cliente nem o recado.
- **FR-050**: Uma falha de envio DEVE ser tentada de novo sem segurar os outros canais, e
  cada envio DEVE ficar registrado (o que, para quem, quando, por onde e se chegou), sem
  dado pessoal nos registros técnicos.

**Presença (US-049)**

- **FR-051**: O pedido de presença DEVE abrir no momento da Q3 e só para horário confirmado
  que ainda não começou. Confirmar DEVE ser idempotente e aparecer para o salão (FR-030).
  Sem resposta, nada DEVE mudar sozinho; o salão vê "sem resposta".

**Situações e histórico (US-050)**

- **FR-052**: Um agendamento DEVE ter uma destas situações: confirmado, presença
  confirmada, concluído, faltou, cancelado pela cliente e cancelado pelo salão. Só as
  mudanças desta tabela DEVEM ser aceitas, e qualquer outra recusada:

  | De | Para | Quem | Quando |
  |---|---|---|---|
  | (novo) | confirmado | cliente; dona, gerência ou profissional (na própria agenda), pelo salão (spec 008, FR-001 e FR-007) | horário livre (FR-013), ou encaixe pelo salão (spec 008) |
  | confirmado | presença confirmada | cliente | pedido aberto (Q3), antes do início |
  | confirmado, presença confirmada | confirmado (no horário novo) | cliente | remarcar (FR-037, FR-038) |
  | confirmado, presença confirmada | confirmado (no horário novo, com a mesma ou outra profissional) | dona, gerência, profissional do horário (só para a própria agenda) | remarcar pelo salão, antes do início (spec 008, FR-011 e FR-014) |
  | confirmado, presença confirmada | cancelado pela cliente | cliente, ou o sistema na exclusão da conta | antes do início |
  | confirmado, presença confirmada | cancelado pelo salão | dona, gerência, profissional do horário, ou o sistema no encerramento (Q6) | antes do início |
  | confirmado, presença confirmada | concluído | dona, gerência, profissional do horário; o sistema (Q4) | a partir do início |
  | confirmado, presença confirmada | faltou | dona, gerência, profissional do horário | depois do início mais a tolerância |
  | concluído | faltou | dona, gerência | correção, até 7 dias depois do início (Q4) |
  | faltou | concluído | dona, gerência | correção, até 7 dias depois do início (Q4) |

- **FR-053**: Cancelado (pela cliente ou pelo salão) e faltou DEVEM liberar a parte da
  agenda que ainda não passou (`ARCHITECTURE.md`, seção 6); concluído e faltou NÃO DEVEM
  ser cancelados nem remarcados.
- **FR-054**: O que ficar sem fechar até o fim do dia seguinte DEVE virar concluído sozinho
  (Q4), com registro de que foi o sistema.
- **FR-055**: Para a cliente, Próximos DEVE ter o que ainda não terminou e está confirmado
  ou com presença confirmada, mais as entradas da lista de espera; Anteriores, o resto, com
  a situação (concluído, "Não compareceu", cancelado pela cliente, cancelado pelo salão ou
  "a confirmar pelo salão").
- **FR-056**: Toda ação desta spec que muda agendamento, bloqueio ou regra DEVE gerar
  exatamente um registro no histórico, com quem fez, em que papel (cliente, dona, gerência,
  profissional, sistema ou admin Horélia), quando, o antes e o depois e o motivo, quando
  houver. Ninguém DEVE alterar ou apagar o histórico; a dona DEVE ler o do salão dela e o
  admin, todos (spec 001).

**Mudanças do salão com horários à frente (US-051)**

- **FR-057**: Mudanças em jornada, folga, serviço, preço, duração, profissional ou regra
  NÃO DEVEM mudar sozinhas um agendamento já marcado.
- **FR-058**: Folga, férias ou bloqueio por cima de compromisso DEVEM ser recusados, com a
  lista do que atrapalha; jornada diminuída, profissional desativada e serviço fora do ar
  DEVEM ser aceitos, e os horários marcados afetados DEVEM aparecer marcados para o salão
  (Q5). Ao desativar uma profissional, as folgas e os bloqueios dela naquele salão que ainda
  não aconteceram DEVEM deixar de valer em qualquer salão onde a mesma conta atende (a folga
  que não começou é cancelada; a que já começou, e o bloqueio já começado, terminam no
  momento da desativação, guardando a parte que passou); os agendamentos dela continuam.
  Reativar NÃO DEVE trazer nada disso de volta. Cadastro desativado NÃO DEVE receber folga
  nem bloqueio novo (`staff_inactive`); reativado, volta a receber (decisão do dono de
  02/12/2026, `docs/product/decisions.md` 6.5, opção A).
- **FR-059**: Salão suspenso NÃO DEVE ter horário livre nem receber agendamento ou entrada
  na lista de espera; os horários marcados DEVEM continuar valendo e poder ser cancelados
  (Q6).
- **FR-060**: Encerrar o salão DEVE cancelar pelo salão os horários futuros, avisar cada
  cliente e tirar as entradas da lista de espera, antes de o salão ficar só leitura (Q6,
  NEG-08). As folgas e os bloqueios do salão que ainda não aconteceram DEVEM deixar de
  valer no mesmo momento, também para a mesma conta em outro salão, pela mesma regra do
  FR-058 (o que já começou termina no encerramento); nada volta. Salão suspenso não muda
  folga nem bloqueio. Atraso na assinatura NÃO DEVE afetar as clientes (NEG-07).

**Isolamento, privacidade e conta**

- **FR-061**: Toda regra de acesso desta spec DEVE ser aplicada pelo banco, com teste
  automatizado provando que um salão não lê nem altera agenda, agendamento, bloqueio,
  ficha, lista de espera ou aviso de outro (constitution, princípio I).
- **FR-062**: A cliente DEVE ler só os próprios agendamentos, entradas da lista de espera e
  avisos; nenhuma resposta DEVE trazer dado de outra cliente.
- **FR-063**: O salão DEVE ver da cliente só o que a Q7 define, e só nos salões em que ela
  marcou.
- **FR-064**: A exclusão da conta (spec 003, FR-034) DEVE cancelar os horários futuros
  ("conta excluída"), avisar os salões, tirar as entradas da lista de espera e os lembretes
  pendentes, e manter os atendimentos já feitos pelo prazo legal, sem nome e sem contato. O
  resumo da CLI-64 DEVE mostrar quantos horários futuros serão cancelados.
- **FR-065**: Nome, celular, e-mail, recado e dados do agendamento NÃO DEVEM ir para
  registros técnicos, relatórios de erro ou análise de uso (spec 003, FR-040).

**Tempo e fuso**

- **FR-066**: Todo instante DEVE ser guardado em UTC e lido no fuso do salão; datas em link
  DEVEM vir em UTC ou com fuso explícito (regra 15); nenhuma regra DEVE usar o relógio ou o
  fuso do aparelho.
- **FR-067**: O cálculo de horários DEVE tratar dias com mudança de horário: hora que não
  existe não é oferecida, hora repetida vale a primeira (ADR-0016).

**Estados, erros e regras de fluxo**

- **FR-068**: Toda recusa DEVE chegar à tela com um motivo que ela sabe mostrar: horário
  indisponível (inclusive o que ficou perto demais ou passou do horizonte enquanto ela
  escolhia), fora do prazo de cancelamento,
  remarcação fora do prazo já usada, situação que não permite a ação, limite de horários,
  horário sobreposto da própria cliente, salão indisponível, sem conta, sem cadastro
  completo, sem internet e erro do servidor. Os estados que a V2 não desenhou usam os
  avisos padrão do design system (DS-06), sem prancha nova.
- **FR-069**: Toda ação desta spec DEVE seguir as regras de fluxo 13 a 17 do `CLAUDE.md` e
  ter os testes da `WORKFLOW.md` 4.5 que se aplicam a ela.

**Calendário do celular** (emenda de 26/11/2026)

- **FR-071**: No "Horário marcado" e no detalhe de um agendamento futuro, "Pôr no
  calendário do celular" DEVE abrir a tela de novo evento do próprio sistema, já
  preenchida: título com o serviço e o salão, início e fim no fuso do salão, e o endereço
  quando ele pode ser mostrado. O app NÃO DEVE pedir permissão de calendário. A Horélia
  não lê nem atualiza o evento depois: ao remarcar ou cancelar, a tela lembra a cliente
  de ajustar na agenda do celular. Em agendamento cancelado ou passado, o botão não
  aparece. Se o aparelho não tiver como abrir o evento, a tela diz isso em linguagem
  simples. Decisão do dono a partir da pesquisa do AppBarber
  (`docs/research/appbarber/06-rea-para-horelia.md`, L1): lá o evento é gravado direto,
  com permissão de calendário; na Horélia, sem permissão.

**Desempenho**

- **FR-070**: As consultas de horário e as ações DEVEM cumprir as metas dos SC-003 e SC-004
  com o volume da meta de 6 meses (25 salões, 1.500 agendamentos por mês) e folga de 10
  vezes.

### Key Entities *(include if feature involves data)*

- **Regras da agenda do salão**: antecedência mínima, horizonte, passo, prazo de
  cancelamento, tolerância de atraso, limite de horários futuros por cliente, "sem
  preferência" ligado. Uma por salão.
- **Compromisso na agenda** (bloco): um intervalo que ocupa a agenda de uma profissional,
  com tipo (atendimento, intervalo de limpeza, folga ou ausência, bloqueio do salão com
  recado), ativo ou não. A agenda de uma profissional com login é a mesma em todos os
  salões dela (ADR-0006).
- **Agendamento**: a cliente, o salão, a situação, a origem (app ou salão), o recado, as
  regras do salão no momento, se já foi remarcado fora do prazo, a antecedência do
  lembrete e as marcas de fora do prazo.
- **Serviço do agendamento**: cada serviço em sequência, com opção, adicionais, duração,
  preço, quem atende e início e fim. Ocupa um compromisso na agenda.
- **Ficha da cliente no salão**: liga a conta da cliente a um salão (Q7). Criada no
  primeiro agendamento.
- **Entrada da lista de espera**: a cliente, o salão, os serviços e as escolhas, a
  profissional (ou nenhuma), o dia, os períodos e a situação (ativa, atendida, saiu,
  vencida).
- **Aviso**: o que vai para quem (cliente ou salão), de que tipo (confirmação, lembrete,
  vaga, cancelamento, remarcação, resumo do dia), quando deve sair, por quais canais e se
  saiu.
- **Histórico do agendamento**: cada mudança de situação ou de horário, com quem, papel,
  quando, antes e depois e motivo. Junta-se ao histórico do salão da spec 001.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Em 100% dos testes de disputa (dez pedidos ao mesmo tempo pelo mesmo
  intervalo, em cada combinação de cliente, salão, aviso da lista de espera e dois salões
  da mesma profissional), exatamente um passa, e os outros recebem "horário indisponível".
  (US-042)
- **SC-002**: Em 100% dos casos da tabela de testes de horários livres (jornada, pausa,
  compromissos, sequência, "sem preferência", antecedência, horizonte, feriado, intervalo
  de limpeza, outro salão da mesma profissional, horário de verão e meia-noite), os horários
  oferecidos são exatamente os esperados. (US-040)
- **SC-003**: Os horários livres de um dia aparecem em menos de 1 s em 95% das consultas, o
  mês em menos de 1,5 s, e o próximo horário de uma lista de 20 cartões em menos de 1,5 s,
  com dados de 25 salões, 10 profissionais cada e 60 dias de agenda. (US-040)
- **SC-004**: A confirmação de um horário, uma remarcação e um cancelamento respondem em
  menos de 2 s em 95% dos casos. (US-041, US-045, US-046)
- **SC-005**: Com a tela aberta, uma mudança feita num lado aparece no outro em até 5 s em
  95% dos casos. (US-044)
- **SC-006**: 99% dos lembretes e avisos saem até 5 min depois do momento previsto, e
  nenhum sai para horário cancelado ou mudado. (US-048)
- **SC-007**: Quando abre uma vaga, todas as clientes da lista para quem ela serve são
  avisadas em até 2 min, fora do silêncio. (US-047)
- **SC-008**: Em 100% dos testes de isolamento, ninguém de um salão lê ou altera dado de
  agenda de outro, nenhuma cliente vê dado de outra, e a profissional não vê a agenda das
  colegas. (FR-061 a FR-063)
- **SC-009**: 100% das mudanças de situação fora da tabela do FR-052 são recusadas, e 100%
  das ações geram exatamente um registro no histórico. (US-050)
- **SC-010**: A cliente marca um horário real, da escolha do serviço até "Horário marcado",
  em menos de 90 s no celular, sem beco sem saída. (US-041)
- **SC-011**: Desde o primeiro dia do beta, a taxa de faltas e a de cancelamentos fora do
  prazo saem por salão e por mês, a métrica que decide se o sinal volta (ADR-0010).
- **SC-012**: Na conferência semanal do beta, zero agendamentos aparecem diferentes entre a
  agenda do salão e os Agendamentos das clientes (situação, dia, hora ou profissional).
  (US-044)

## Assumptions

### Entradas que vêm da spec 004

Esta spec depende do que a spec 004 entrega. Se a 004 decidir diferente, esta spec muda
junto antes do plano.

1. **Serviços**: ativo ou não; duração; opções (uma obrigatória quando houver, com duração
   e preço próprios); adicionais (duração e preço a mais); intervalo de limpeza depois do
   serviço; modo de preço (fixo, a partir de, sob avaliação).
2. **Quem faz o quê**: as profissionais de cada serviço, com duração e preço próprios da
   profissional quando o salão definir.
3. **Profissionais**: ativa ou não, com ou sem login, e a ordem da equipe. Com login, a
   agenda dela é uma só em todos os salões (PER-03), e ligar a conta a uma profissional que
   já tem compromissos em outro salão confere a sobreposição.
4. **Jornada** de cada profissional por dia da semana, em faixas (com a pausa do almoço
   entre elas), no fuso do salão, cada faixa dentro de um mesmo dia; escala de semanas
   alternadas, se a 004 trouxer.
5. **Dias em que o salão não abre**: horário de funcionamento e feriados (os nacionais
   automáticos, EST-07, menos quando o salão escolhe abrir).
6. **Folgas, férias e ausências** entram na agenda como compromissos (ADR-0006), com a
   regra de nunca cair por cima de um horário marcado (Q5).
7. **As telas de leitura** do catálogo e da equipe (serviços, equipe, profissional) são da
   spec 004; o "próximo horário" que elas mostram vem desta spec (FR-009).

### Outras premissas

- **Volume do beta:** a meta de 6 meses (25 salões, 1.500 agendamentos por mês), até 10
  profissionais por salão e picos de 50 pessoas usando ao mesmo tempo.
- **Telas da cliente sem redesenho:** as da spec 002 continuam. As situações novas para a
  cliente ("Cancelado pelo salão", "Não compareceu", "a confirmar pelo salão") e as recusas
  sem prancha usam as etiquetas e os avisos do design system (DS-06), como na spec 003.
- **O motivo que o salão escreve ao cancelar é interno:** a cliente recebe um aviso neutro
  ("O Studio Bela Flor cancelou o seu horário de sexta") com o link discreto de WhatsApp e
  o convite para marcar de novo.
- **A falta não gera aviso para a cliente:** ela só vê em Anteriores.
- **O salão remarca pela spec 008:** troca dia, hora e profissional de cada serviço, e a
  cliente com conta recebe "Seu horário mudou" (spec 008, US-083).
- **Sem modo offline:** o app não guarda agendamentos no aparelho além do que está na tela.
- **Sem aprovação e sem sinal:** o modelo de dados continua pronto para os dois (ADR-0010),
  mas nenhuma situação de espera por aprovação ou por pagamento existe nesta spec.
- **"Em atendimento" e "Estou chegando"** ficam fora (a `ARCHITECTURE.md` prevê "em
  atendimento"; nenhuma tela do MVP precisa).
- **Antecedências do lembrete:** as quatro valem em todo salão; limitar por salão ("dentro
  do que o salão permitir", feature map do AppBarber) fica para depois.
- **Preferências de notificação:** desta spec, só a antecedência padrão do lembrete fica de
  verdade; os canais, "Hora de voltar" e "Novidades" da CLI-62 esperam a spec de
  notificações (EP-07).
- **Base legal e retenção** dos atendimentos feitos seguem provisórias até o advogado
  (`CLAUDE.md`, seção 13; spec 003, Q3 e Q4).

## Diferenças com outros documentos

Pontos em que esta spec segue a decisão mais nova e o documento antigo precisa de ajuste
(quem ajusta é o orquestrador, depois da aprovação):

- **ADR-0010** cita "bloqueio de agendamento online depois de um número de faltas" como
  proteção do MVP; a decisão de 23/11/2026 deixou isso para depois. Esta spec segue a
  decisão.
- **`decisions.md`, linha AGP (assumida):** "encaixe por cima só para dona e profissional,
  com alerta" contradiz a constitution (princípio II) e o ADR-0006. Esta spec deixa fora.
- **`ARCHITECTURE.md`, seção 6:** o diagrama de situações tem "aguardando sinal",
  "expirado" e "em atendimento". Sem pagamento no MVP, as duas primeiras não existem, e
  "em atendimento" fica fora (nenhuma tela precisa).
- **Demonstração:** "sem preferência" escolhe pela ordem da equipe; esta spec segue a
  `ARCHITECTURE.md` (a menos ocupada no dia, Q8). A situação do agendamento no app tem só
  confirmado, presença confirmada, concluído e cancelado pela cliente; o plano acrescenta
  cancelado pelo salão, faltou e "a confirmar pelo salão" (contrato da spec 002, com as
  telas usando o DS-06).
- **Textos da V2 (CLI-36, CLI-46):** "pela notificação do app e pelo WhatsApp" só vale
  quando esses canais existirem (Q2).
- **Spec 001:** encerrado é "somente leitura"; o encerramento passa a cancelar os horários
  futuros antes (Q6).
- **`WORKFLOW.md` 4.2:** o teste "hold de sinal expirado libera o horário" não se aplica no
  MVP sem sinal; os outros seis entram nesta spec.

## Fora do escopo

- Pagamento, sinal, Pix, cartão, reserva com prazo de pagamento e reembolso (ADR-0010), com
  as situações "aguardando sinal" e "expirado".
- Aprovação do salão por agendamento ("Pedido enviado", decisão de 23/11/2026).
- **Encaixe por cima** (dois atendimentos ao mesmo tempo para a mesma profissional, na
  linha AGP assumida do `decisions.md`): a constitution (princípio II) e o ADR-0006 não
  deixam; se voltar, precisa de ADR.
- Tempo de pausa no meio do serviço e recursos físicos (salas, macas): P1 na arquitetura.
- Bloqueio depois de X faltas e índice de comparecimento (decisão de 23/11/2026).
- Comanda, registro do pagamento, caixa e comissão (spec do Negócios).
- Avaliações (EP-08): esta spec entrega só a situação "concluído", que libera avaliar.
- Push, escolha de canal, horário de silêncio configurável, "Hora de voltar" e novidades
  (EP-07).
- Arrastar horários na agenda. Encaixar com ficha, remarcar pelo salão, passar o horário
  para outra profissional, cadastrar cliente sem app e juntar fichas passaram para a spec 008.
- Cancelar só um dos serviços de um agendamento.
- Lista de espera vista pelo salão.
- Agendamento recorrente, pacotes e agendamento pela página pública.
- Regras diferentes por profissional (antecedência ou horizonte próprios).

## O que o dono configura fora do código

Nenhuma chave entra na spec, no repositório nem no chat. O plano diz onde cada valor vai
(`docs/engineering/chaves-e-segredos.md`).

1. **Domínio confirmado no Resend** (já pedido pela spec 003) e os modelos de e-mail desta
   spec em português, se a Q2 seguir a recomendação. Acompanhar o limite diário.
2. **Conta da Meta para o WhatsApp** (número da Horélia, verificação da empresa, modelos de
   lembrete, confirmação e vaga aprovados) e a franquia de cada plano (Q14), quando o
   WhatsApp entrar (Q2).
3. **Hospedagem do Horélia Negócios na web** (HTTPS e cabeçalhos de segurança, ADR-0013),
   se a Q1 seguir a recomendação.
4. **E-mail de contato de cada salão-piloto**, que recebe os avisos do salão (já pedido
   pela spec 001 para enviar à análise).
5. **Conta do Firebase** e, para o iPhone, a conta da Apple, quando o push entrar (EP-07).

## Dependências

- **Spec 001 aplicada no projeto da nuvem**: salões, papéis e histórico. O encerramento do
  salão passa a cancelar os horários futuros (Q6) numa migration nova.
- **Spec 003 (conta de verdade)**: só quem tem conta e cadastro completo marca.
- **Spec 004 (catálogo e equipe)**: todas as entradas listadas acima. Sem ela, só dá para
  testar com dados de teste no banco.
- **Respostas de Q1 a Q8** antes do plano, ou o plano segue com as recomendações.
- **Q1 e Q2** decidem o que a Fase 4 e a spec de notificações (EP-07) herdam desta spec.
