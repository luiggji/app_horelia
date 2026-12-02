# Escolhas do dono: spec 008 (marcar pelo salão e ficha da cliente)

A spec está escrita com a recomendação de cada escolha, marcada "(a confirmar com o dono:
escolha N)". Responder com o número e a letra basta ("1A, 2A, 3B..."). Trocar uma resposta
depois do plano custa refazer a parte afetada.

Os exemplos usam o Studio Bela Flor (passo de 30 min, jornada das 9h às 19h, antecedência
mínima de 30 min, horizonte de 60 dias, até 3 horários futuros por cliente), a Carla da
recepção, a Juliana (unhas), a Lívia (tem o app) e a Dona Cida (não usa o app).

---

## Escolha 1. Até onde vai o encaixe

**O que a recepção vê:** a Dona Cida pede 8h30 de sábado, antes de o salão abrir. A Lívia pede
para vir daqui a 10 minutos. A Carla quer marcar 14h15, fora do passo de 30 min. A Lívia já tem
3 horários futuros. Em nenhum caso o encaixe pode ficar por cima de outra cliente da Juliana:
isso a constitution e o ADR-0006 proíbem, e não está em escolha.

- **A.** O salão escolhe qualquer minuto livre, sem passo, antecedência, horizonte nem limite
  por cliente. Fora da jornada ou em dia fechado, pede uma confirmação a mais ("Fora da jornada
  da Juliana. Marcar mesmo assim?") e o horário fica marcado "fora da jornada" na agenda.
  Recusado: início no passado, profissional desativada ou que não faz o serviço, serviço fora
  do ar, ou a cliente com outro horário **no mesmo salão** na mesma hora. Horários dela em
  outros salões não são conferidos.
- **B.** Igual à A, mas só dentro da jornada: para atender às 8h30, o salão primeiro muda a
  jornada daquele dia (spec 009).
- **C.** Só sem o passo: antecedência, horizonte, jornada e limite por cliente continuam
  valendo também para o salão.

**Recomendação: A.** É o que o salão faz hoje no caderno; a marca "fora da jornada" deixa tudo
visível, e não conferir outros salões evita contar ao Studio Bela Flor onde mais a Lívia vai.

Respondido em 02/12/2026: A

---

## Escolha 2. O que é preciso para criar a ficha de quem não usa o app

**O que a recepção vê:** "Cliente nova" com os campos Nome e Celular. A Dona Cida ditou só
"Cida" e não lembra o número de cabeça.

- **A.** Nome e celular obrigatórios. Um celular só pode estar em uma ficha sem conta por
  salão; digitar um que já existe leva à ficha existente.
- **B.** Só o nome obrigatório; celular opcional. Sem celular, não há como evitar ficha
  repetida nem sugerir a junção quando ela baixar o app.

**Recomendação: A.** O celular é o que identifica a cliente, evita "duas Cidas" e é o único jeito
de o salão falar com ela; a Horélia não confere o número (ADR-0011).

Respondido em 02/12/2026: A

---

## Escolha 3. Como a ficha sem conta passa a ser da conta da cliente

**O que acontece:** a Dona Cida baixa o app e marca pelo app no Studio Bela Flor. O salão passa a
ter "Cida (sem app)" e "Aparecida Souza (tem o app)" com o mesmo celular, cada uma com uma parte
do histórico.

- **A.** O salão vê "Pode ser a mesma cliente" e toca em "Juntar". A Dona Cida recebe no app "O
  Studio Bela Flor quer juntar o seu histórico de lá à sua conta: 6 atendimentos e 1 horário
  marcado", e aceita ou recusa. Só com o aceite as fichas se juntam e o horário marcado aparece
  no app dela. Sem resposta em 7 dias, nada muda; novo pedido só depois de 30 dias.
- **B.** O salão junta sozinho, e a cliente só recebe o aviso de que o histórico foi juntado.
- **C.** Não juntar no MVP: as duas fichas convivem, e o salão vê as duas.

**Recomendação: A.** A spec 003 (FR-020) não deixa o celular, sozinho, ligar a conta a uma ficha;
com o aceite, um erro do salão nunca mostra a uma cliente o histórico de outra pessoa.

Respondido em 02/12/2026: A

---

## Escolha 4. Quem vê e mexe na ficha e na observação

**O que cada uma vê:** a Marta (dona), a Carla (recepção, papel de gerência) e a Juliana
(profissional) abrem "Clientes". A observação da Dona Cida diz "alérgica a perfume forte,
prefere a Juliana".

- **A.** Dona e gerência: todas as fichas, com todo o histórico, editam a observação e corrigem
  nome e celular da ficha sem conta. Profissional: só as fichas das clientes que ela atendeu ou
  vai atender, com o histórico só dos atendimentos dela; lê e edita a observação dessas fichas.
- **B.** Como a A, mas a profissional só lê a observação, sem editar.
- **C.** A profissional vê só nome e celular das clientes dos horários dela, como hoje; ficha,
  histórico e observação só para dona e gerência.

**Recomendação: A.** É o que a PER-07 já decidiu ("ver telefone e histórico das clientes"), e
quem mais sabe da preferência da cliente é quem atende; cada mudança fica com quem fez.

Respondido em 02/12/2026: A

---

## Escolha 5. Como o salão acha uma cliente que tem conta na Horélia

**O que a recepção vê:** a Carla digita o celular da Bia, que tem conta na Horélia mas nunca
marcou no Studio Bela Flor.

- **A.** O salão só acha quem já tem ficha nele. A Bia entra como ficha sem conta, como qualquer
  pessoa nova; quando ela marcar pelo app, vale a junção da escolha 3. O Negócios nunca diz se
  alguém tem conta.
- **B.** O salão busca entre todas as contas da Horélia pelo celular exato; achando, marca direto
  na conta da Bia, e ela recebe o aviso.

**Recomendação: A.** Na B, qualquer salão descobre quem usa a Horélia digitando números, e uma
pessoa recebe horário de um salão que nunca escolheu; é um vazamento que a LGPD não perdoa.

Respondido em 02/12/2026: A

---

## Escolha 6. O que a cliente com conta vê quando o salão marca para ela

**O que a Lívia vê:** a Carla marca para ela uma manicure na quinta às 14h.

- **A.** O horário aparece direto em Próximos, com a etiqueta discreta "Marcado pelo salão", e
  ela recebe "O Studio Bela Flor marcou um horário para você: quinta, 14h, manicure com a
  Juliana". Pode cancelar e remarcar pelas regras de sempre. O aviso entra em "Confirmações e
  lembretes", que na CLI-62 é sempre ligado (spec 006, FR-030); os canais seguem as chaves dela.
- **B.** O horário aparece como "Aguardando você" e só vale depois que ela tocar em "Confirmar";
  enquanto isso, ocupa a agenda.
- **C.** Igual à A, sem aviso: ela só vê ao abrir o app.

**Recomendação: A.** Quem pediu o horário foi ela, por WhatsApp ou no balcão; pedir confirmação de
novo é atrito, e a B cria uma situação nova na agenda (que a spec 005 evitou ao tirar a aprovação).

Respondido em 02/12/2026: A

---

## Escolha 7. O que o salão pode mudar ao remarcar

**O que a recepção vê:** a Juliana vai faltar na quinta. A Carla abre o horário da Lívia.

- **A.** Trocar o dia, a hora e a profissional de cada serviço; os serviços ficam. Para trocar o
  serviço, cancela e marca de novo.
- **B.** Trocar só o dia e a hora, com a mesma profissional (como a cliente remarca no app).
- **C.** Trocar tudo, inclusive os serviços.

**Recomendação: A.** Profissional que falta é o motivo mais comum de o salão remarcar; trocar o
serviço muda preço e duração, e é mais claro como um agendamento novo.

Respondido em 02/12/2026: A

---

## Escolha 8. A observação do salão entra na cópia dos dados da cliente?

**O que acontece:** a Lívia pede a cópia dos dados dela (spec 003). A observação do Studio Bela
Flor sobre ela diz "chega sempre atrasada, marcar com folga".

- **A.** Sim. A cópia traz, por salão, a ficha, os agendamentos e a observação. O Negócios avisa,
  embaixo do campo: "A cliente pode pedir uma cópia do que você escrever aqui."
- **B.** Não. A cópia traz a ficha e os agendamentos; a observação é registro do salão, e o pedido
  dela vai para o salão, que é o controlador desse dado (a Horélia só opera).

**Recomendação: A.** É a leitura mais segura do direito de acesso da LGPD, mais simples de cumprir,
e o aviso ensina o salão a escrever com respeito; validar com o advogado junto com a seção 13.

Respondido em 02/12/2026: A
