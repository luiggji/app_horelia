# Feature Specification: Horélia Negócios: primeiros passos, acesso da equipe e publicação na web

**Feature Branch**: `010-negocios-acesso-e-publicacao` (o rascunho sobe no ramo `docs/010-negocios-acesso-e-publicacao`; o trabalho segue trunk-based, `CLAUDE.md` seção 10)

**Created**: 02/12/2026

**Status**: Rascunho, para o dono aprovar. A spec está escrita com a recomendação de cada uma
das 8 escolhas do dono (`checklists/escolhas-do-dono.md`), marcadas no texto como "(a
confirmar com o dono: escolha N)".

**Input**: User description: "Spec 010, Horélia Negócios: primeiros passos, acesso da equipe e
publicação na web. Tudo o que um salão do beta precisa para começar a usar o Negócios e
deixar a equipe entrar, e o que a Horélia precisa para pôr o Negócios no ar: o convite da
Horélia, o primeiro acesso da dona e a lista guiada de primeiros passos até a análise; o
acesso da equipe por convite, o que cada papel vê, tirar o acesso, profissional sem login; a
segurança do painel na web (segundo fator da dona e do admin, sessão em computador
compartilhado, CAPTCHA na entrada); o resumo do salão (teste e plano só mostrados, números de
comparecimento); a publicação (endereço, HTTPS, regra de segurança da página, instalar na
tela inicial, notificações no navegador, versão nova com a página aberta, termos e
privacidade que o salão aceita). Fora: specs 008 e 009, comanda e caixa, WhatsApp, cobrança,
painel web do admin, Negócios nas lojas, página pública do salão."

**Épico**: Fase 4, App Negócios funcional e simples (para o beta) · **Feature**: FT-10 Primeiros
passos, acesso da equipe e publicação do Negócios

**Fontes**: `CLAUDE.md` (seções 1, 3, 6 com as regras de fluxo 13 a 17, 7, 8, 9, 12 e 13),
constitution (princípios I, II, IV, VI, VII e IX), `docs/ROADMAP.md` (Fases 4 e 5),
`docs/product/decisions.md` (NEG-04 a NEG-07, MER-01, MER-03 a MER-05, PER-01 a PER-08,
EST-01, EST-10, "Planos 003, 004 e 005", "Exclusão de conta de quem é da equipe",
"Ajuda, Termos, Política e Horélia Negócios"), `docs/product/planos.md`,
`docs/architecture/ARCHITECTURE.md` (seções 3.1, 5 e 13), ADR-0011, ADR-0013, ADR-0021,
ADR-0027, ADR-0029, ADR-0031 e ADR-0033, `docs/engineering/chaves-e-segredos.md`,
`docs/engineering/ORQUESTRADOR.md` (seção 4, itens 4, 6 e 7), `docs/engineering/WORKFLOW.md`
(4.5), `docs/research/appbarber/04-feature-map.md` e `06-rea-para-horelia.md`,
`docs/design/padroes-ux.md`, specs 001 (estabelecimento, vínculos, papéis, convites, admin,
histórico), 003 (entrar por código, termos, exclusão da conta), 004 (importação, envio para
análise, profissional com e sem login, limite do plano) e 005 (Negócios na web: entrar,
escolher o salão, agenda ao vivo; perguntas P4 a P7 do plano).

## Contexto

Hoje o Horélia Negócios já existe na web, em três telas aprovadas (NGW-01 a NGW-04): entrar
por código no e-mail, escolher o salão (com os convites pendentes para o e-mail da pessoa e o
"Aceitar") e a agenda do dia e da semana, ao vivo, com o detalhe do horário. Ele ainda não
foi publicado (espera a conta do Cloudflare do dono, ADR-0031) e só serve a quem a Horélia já
pôs dentro de um salão.

O banco já tem quase todas as regras de que esta spec precisa (specs 001, 004 e 005): o
salão nasce em rascunho, vai para análise com uma lista do que falta (onze itens) e é
aprovado, devolvido, suspenso ou encerrado; papéis fixos (dona, gerência e recepção num papel
só, profissional) decididos no banco e registrados no histórico; convites por e-mail e por
link, de 7 dias e uso único, que podem apontar para o cadastro de uma profissional sem
login; os planos e o plano de cada salão, definido pelo admin; os números de comparecimento
do mês, só para a dona; o aceite dos termos e da privacidade de cada conta; o encerramento
do salão pela dona. Mas hoje ninguém recebe o convite por e-mail (o banco guarda o convite e
nada é enviado), a dona não tem como ver o que falta nem enviar o salão para análise pelo
Negócios, os primeiros salões entram pela planilha da Horélia (exceção da spec 004, FR-059,
que vale só até o Negócios ter a configuração), não há segundo fator, nem registro de
quando o teste de 30 dias começa e acaba.

Esta spec junta o que falta para um salão começar sozinho e para o Negócios ir ao ar no beta
fechado, em Santo Antônio da Platina. Ela não redesenha a agenda (spec 005) nem as telas de
cadastro do salão (specs 008 e 009): só aponta para elas.

### Divisa com as specs 008 e 009

| Assunto | Spec 010 (esta) | Spec 008 | Spec 009 |
|---|---|---|---|
| Lista de primeiros passos | mostra o que falta, leva à tela certa e envia para análise | n/a | as telas que preenchem cada item |
| Dados de cadastro do salão (nome, tipo, documento, endereço com o ponto no mapa, WhatsApp de atendimento, e-mail de contato, fuso, endereço na web) e aparecer na busca | tudo (US-108) | n/a | n/a |
| Serviços, equipe, horários, folgas, regras, identidade e fotos | só aponta | n/a | edita |
| Cadastro da profissional | dá acesso: convida, liga o cadastro à conta, desliga e religa (US-109) | n/a | cria, edita, desativa o cadastro |
| Fichas das clientes e o que cada papel vê nelas | repete a regra da 008 na tabela do FR-016 | decide (escolha 4 da 008) | n/a |
| Agendar pela cliente no balcão, encaixe, ficha da cliente | n/a | tudo | n/a |
| Convite, papéis, tirar acesso, segundo fator, sessão, CAPTCHA | tudo | n/a | n/a |
| Resumo do salão (teste, plano, números do mês) | tudo | n/a | n/a |
| Publicação, instalar, notificações no navegador, versão nova, termos | tudo | n/a | n/a |

Os dados de cadastro do salão e a ligação do cadastro de profissional à conta passaram da
spec 009 para esta, na divisão feita entre as três specs em 02/12/2026.

### O que o AppBarber ensina aqui

Pela regra do dono (`CLAUDE.md`, seção 15), sem copiar texto, tela nem imagem: o AppBarber
tem o app "PRO" e um painel na web, e a ficha da loja fala de equipe com acesso próprio.
O que é bom lá e a Horélia torna excelente: a equipe com o próprio acesso, cada uma vendo o
que pode. O que a Horélia faz diferente: o salão começa por uma lista curta do que falta, em
vez de um cadastro longo de uma vez só; o segundo fator para quem vê os dados de todas as
clientes; a profissional sem login continua na agenda sem precisar de conta.

## User Scenarios & Testing *(mandatory)*

As histórias valem para o Horélia Negócios na web (no computador e no navegador do celular) e,
onde a Horélia age, para a ferramenta de linha de comando do admin. Cada uma é provada pelos
testes do banco, de ViewModel, de tela e de fluxo da `WORKFLOW.md` (4.5) que se aplicam.

Os exemplos usam o Studio Bela Flor (fuso `America/Sao_Paulo`, plano ainda não ativado); a
Marta, dona; a Júlia, da gerência e recepção; a Carla, profissional que vai ter acesso; e a
Rosa, profissional que não quer usar o Negócios.

### User Story 1 - A dona do beta recebe o convite e entra pela primeira vez (Priority: P1) · US-100

A Horélia escolhe um salão para o beta e manda um convite para o e-mail da dona. A Marta abre
o e-mail, cai no Negócios, entra com o código no e-mail (o mesmo da Horélia que ela já usa
como cliente, se usar), cria o segundo fator, aceita os termos do estabelecimento e chega ao
salão dela, já em rascunho, com a lista de primeiros passos aberta.

**Why this priority**: é a porta de entrada do beta. Sem ela, todo salão continua dependendo
da planilha e do admin (exceção da spec 004, FR-059), que não escala para 25 salões.

**Independent Test**: a Horélia convida o e-mail da Marta para o Studio Bela Flor; a Marta
(sem conta e, em outro teste, com conta de cliente) abre o link do e-mail, entra, cria o
segundo fator, aceita os termos e chega ao rascunho como dona ativa, com o histórico
registrando cada passo.

**Acceptance Scenarios**:

1. **Dado** que a Horélia criou o rascunho do Studio Bela Flor com o e-mail da Marta como dona
   (decidido pelo dono em 02/12/2026: escolha 1, opção A), **Quando** o convite é criado, **Então** a Marta recebe
   um e-mail da Horélia com o nome do salão, quem convidou ("Horélia"), a validade e um botão
   para abrir o Negócios, sem nenhum dado de cliente.
2. **Dado** o e-mail do convite, **Quando** a Marta abre o botão num navegador sem sessão,
   **Então** vê a entrada do Negócios com o e-mail dela já preenchido e, depois do código,
   volta direto para o convite, sem telas de entrada na pilha (regra 16).
3. **Dado** que a Marta entrou com o e-mail do convite, **Quando** aceita, **Então** ela vira
   dona ativa do Studio Bela Flor na hora, e o histórico do salão registra o aceite.
4. **Dado** que a Marta é dona e ainda não tem segundo fator, **Quando** aceita o convite,
   **Então** o Negócios pede que ela crie o segundo fator antes de abrir o salão, explicando
   em uma frase por quê ("Você vê os dados de todas as suas clientes. Um segundo passo na
   entrada protege esses dados.").
5. **Dado** que a Marta ainda não aceitou a versão em vigor dos termos do estabelecimento,
   **Quando** chega ao salão pela primeira vez, **Então** vê os termos do estabelecimento e a
   política de privacidade e só segue depois de aceitar; o aceite fica registrado com a
   versão, a data e quem aceitou.
6. **Dado** que a Marta já tem conta como cliente na Horélia, **Quando** entra no Negócios,
   **Então** é a mesma conta: agendamentos, favoritos e dados de cliente dela continuam no app
   da cliente e não aparecem para o salão.
7. **Dado** um convite de dona vencido ou cancelado pela Horélia, **Quando** a Marta abre o
   link, **Então** vê "Este convite não vale mais" com o caminho para pedir outro à Horélia,
   sem nenhum dado do salão.
8. **Dado** que a pessoa entrou com outro e-mail, **Quando** abre o convite da Marta,
   **Então** vê que o convite é para outro endereço (mostrado com parte do e-mail escondida) e
   a opção de sair e entrar com o e-mail certo; o aceite é recusado pelo banco.

---

### User Story 2 - A lista de primeiros passos mostra o que falta e leva a cada tela (Priority: P1) · US-101

Enquanto o salão não está no ar, a primeira coisa que a dona vê no Negócios é uma lista curta
do que falta para ele aparecer para as clientes, na ordem em que vale a pena fazer, com o
progresso ("6 de 9 prontos"). Cada item leva à tela que resolve (das specs 008 e 009) e volta
para a lista marcado como pronto quando o banco confirmar.

**Why this priority**: sem saber o que falta, a dona trava ou chama a Horélia no WhatsApp a
cada passo. A lista é o que transforma o rascunho em salão no ar sem o admin.

**Independent Test**: com um rascunho sem serviço, sem capa e sem horário, a dona vê esses três
itens pendentes e os outros prontos; preenche um (pela tela da spec 009 ou, no teste, direto
no banco) e, ao voltar, o item aparece pronto, sem ela recarregar.

**Acceptance Scenarios**:

1. **Dado** o Studio Bela Flor em rascunho, **Quando** a Marta abre o salão, **Então** vê os
   primeiros passos com os itens obrigatórios que o banco exige para a análise, agrupados em
   linguagem simples: dados do salão (nome, documento, endereço com o ponto no mapa, WhatsApp
   de atendimento, e-mail de contato, fuso), pelo menos um serviço feito por uma profissional
   ativa, horário de funcionamento, capa e cor do salão.
2. **Dado** a lista, **Quando** a Marta toca num item pendente, **Então** abre a tela que
   resolve aquele item; ao voltar, a lista recarrega o que falta do banco.
3. **Dado** a lista, **Quando** aparecem os itens recomendados que não travam a análise
   (convidar a equipe, ligar as notificações, instalar na tela inicial, conferir as regras da
   agenda), **Então** eles ficam separados dos obrigatórios, com "Pular por enquanto", e nunca
   impedem o envio.
4. **Dado** que todos os obrigatórios estão prontos, **Quando** a Marta toca em "Enviar para a
   Horélia analisar", **Então** o salão passa a "em análise", a lista dá lugar a "A Horélia
   está analisando o seu salão" com o prazo esperado, e a Horélia é avisada.
5. **Dado** que falta algum obrigatório, **Quando** a Marta tenta enviar, **Então** o botão
   fica desligado com o motivo, e, se o banco recusar mesmo assim (algo mudou em outra aba),
   a lista mostra o que o banco disse que falta.
6. **Dado** a Júlia (gerência e recepção) ou a Carla (profissional), **Quando** abrem um salão
   em rascunho, **Então** não veem a lista nem o botão de enviar: veem que o salão ainda não
   está no ar e que a dona está terminando o cadastro.
7. **Dado** que a Horélia devolveu o salão com um motivo, **Quando** a Marta abre o salão,
   **Então** a lista volta, com o motivo da Horélia no alto, e a Marta pode corrigir e enviar
   de novo.
8. **Dado** que a Horélia aprovou o salão, **Quando** a Marta abre o Negócios, **Então** vê uma
   vez "O Studio Bela Flor está no ar", a escolha de aparecer ou não na busca (EST-10) e, daí
   em diante, a agenda como tela inicial; a lista some.

---

### User Story 3 - A dona convida a equipe e cada papel vê o que pode (Priority: P1) · US-102

A Marta convida a Júlia para a gerência e recepção e a Carla como profissional, pelo e-mail de
cada uma. Para a Carla, o convite aponta para o cadastro de profissional que já existe (spec
009), para a agenda dela ficar ligada à conta. Cada uma entra e vê só o que o papel permite,
com as permissões decididas no banco.

**Why this priority**: a agenda do salão só fica igual nos dois lados quando quem atende e
quem recebe as clientes entram nela. É o caso principal dos planos Flor, Buquê e Jardim.

**Independent Test**: a dona convida uma gerente e uma profissional; as duas aceitam; a
gerente vê a agenda de todas e não vê o resumo do salão nem a equipe; a profissional vê só a
agenda dela; cada tentativa fora do papel é recusada pelo banco e cada mudança fica no
histórico.

**Acceptance Scenarios**:

1. **Dado** a Marta na tela da equipe, **Quando** convida "julia@…" para a gerência e
   recepção, **Então** fica um convite pendente de 7 dias, que ela pode cancelar ou mandar de
   novo, e a Júlia recebe o e-mail do convite com o nome do salão, o papel em palavras simples
   e o nome da Marta.
2. **Dado** o cadastro da Carla como profissional sem login, **Quando** a Marta convida
   "carla@…" a partir desse cadastro, **Então** o convite fica ligado ao cadastro, e, quando a
   Carla aceita, a agenda dela passa a ser a da conta da Carla, sem duplicar a profissional.
3. **Dado** que a Marta prefere mandar pelo WhatsApp, **Quando** escolhe "Copiar link de
   convite", **Então** recebe um link de uso único; quem abrir e aceitar fica aguardando, e só
   ganha acesso quando a Marta confirma vendo o nome e o e-mail de quem aceitou (spec 001).
4. **Dado** que a Júlia aceitou, **Quando** abre o salão, **Então** vê a agenda de toda a
   equipe, o detalhe dos horários e as fichas das clientes (spec 008), e não vê o resumo do
   salão (teste, plano e números), a equipe e os convites, os primeiros passos nem os termos
   do estabelecimento.
5. **Dado** que a Carla aceitou, **Quando** abre o salão, **Então** vê só a agenda dela, com o
   nome e o WhatsApp das clientes dos horários dela; a agenda das colegas, o resumo e a equipe
   não aparecem e, se pedidos por link, são recusados com uma tela clara.
6. **Dado** a Júlia ou a Carla, **Quando** tentam convidar, mudar papel, tirar acesso ou ver o
   resumo (pela tela ou chamando o servidor direto), **Então** o banco recusa.
7. **Dado** que a Marta muda o papel da Júlia para profissional, **Quando** a Júlia faz a
   próxima ação ou volta para a aba, **Então** passa a ver só o que a profissional vê, e o
   histórico registra quem mudou, quando e de qual papel para qual.
8. **Dado** o plano do salão no limite de profissionais ativas, **Quando** a Marta convida
   alguém como profissional para um cadastro novo, **Então** o convite é recusado com o plano
   seguinte sugerido (`planos.md`, seção 2); convidar para a gerência e recepção não conta no
   limite.

---

### User Story 4 - A dona tira o acesso de alguém sem perder a agenda (Priority: P1) · US-103

A Carla saiu do Studio Bela Flor. A Marta tira o acesso dela: a Carla deixa de entrar no salão
na hora, e o cadastro de profissional continua na equipe, sem login, com os horários já
marcados, até a Marta decidir o que fazer com ele (spec 009).

**Why this priority**: um acesso que não sai na hora deixa uma ex-funcionária vendo as clientes
do salão. É um risco de LGPD e de confiança desde o primeiro salão com equipe.

**Independent Test**: a dona tira o acesso de uma profissional com a agenda aberta em outro
navegador; a próxima ação dela é recusada e a tela mostra que o acesso saiu; o cadastro e os
horários continuam; o histórico registra a mudança; reativar devolve o mesmo papel.

**Acceptance Scenarios**:

1. **Dado** a Carla com acesso ativo, **Quando** a Marta toca em "Tirar acesso" e confirma,
   **Então** o vínculo fica desativado, a Carla perde o acesso na consulta seguinte, e o
   histórico registra quem tirou, quando e o motivo, se a Marta escreveu um.
2. **Dado** que a Carla está com a agenda aberta, **Quando** o acesso sai, **Então** em até 5
   minutos (ou na próxima ação, o que vier antes) ela vê "O seu acesso ao Studio Bela Flor foi
   retirado" e volta à escolha do salão; nada do salão fica na tela.
3. **Dado** o acesso da Carla retirado, **Quando** a Marta abre a equipe, **Então** o cadastro
   da Carla continua lá como "sem acesso", com os horários marcados intactos, e a Marta pode
   convidá-la de novo ou desativar o cadastro (spec 009).
4. **Dado** a Marta como única dona ativa, **Quando** tenta tirar o próprio acesso ou mudar o
   próprio papel, **Então** é recusado com a explicação (convidar outra dona antes ou pedir à
   Horélia para encerrar o salão).
5. **Dado** a Júlia, **Quando** escolhe "Sair deste salão", **Então** perde o acesso a ele, e a
   Marta vê no histórico que a Júlia saiu.
6. **Dado** a Rosa, profissional sem login, **Quando** a Marta abre a equipe, **Então** a Rosa
   aparece como "sem acesso ao Negócios", com a agenda dela normal para a Marta e a Júlia, e o
   convite como opção, nunca como obrigação.

---

### User Story 5 - O painel na web protege a conta da dona e o computador do salão (Priority: P1) · US-104

A dona e a gerência veem os dados de todas as clientes do salão, num navegador, muitas vezes
no computador da recepção que várias pessoas usam. O Negócios pede um segundo passo na
entrada de quem vê esses dados, deixa escolher "computador do salão" para a sessão não ficar
aberta, e confere que quem pede o código é uma pessoa e não um robô.

**Why this priority**: o `CLAUDE.md` (seção 13) exige o segundo fator no painel da dona e do
admin; o ADR-0013 lembra que a sessão no navegador é menos protegida que no celular. Sem isso,
o beta não abre para salões além dos pilotos (spec 005, P4).

**Independent Test**: a dona entra, cria o segundo fator e guarda os códigos de recuperação;
numa nova entrada, o salão só abre depois do segundo passo; com "computador do salão",
fechar o navegador encerra a sessão; um pedido de código feito por programa, sem a
verificação, é recusado.

**Acceptance Scenarios**:

1. **Dado** a Marta (dona) ou a Júlia (gerência e recepção) sem segundo fator (decidido pelo dono em 02/12/2026: escolha 3, opção A), **Quando** tentam abrir o salão, **Então** o Negócios pede que criem o
   segundo fator com um app autenticador no celular (o código de 6 números que muda a cada 30
   segundos) e mostra uma vez os códigos de recuperação, para guardar.
2. **Dado** a Marta com segundo fator, **Quando** entra num navegador novo, **Então** depois
   do código no e-mail o Negócios pede o código do app autenticador, e só então abre o salão;
   errar cinco vezes seguidas trava novas tentativas por 15 minutos.
3. **Dado** a Carla, profissional, sem segundo fator, **Quando** entra, **Então** abre a agenda
   dela sem o segundo passo; ela pode ligar o segundo fator por conta própria.
4. **Dado** que a Marta perdeu o celular, **Quando** usa um código de recuperação, **Então**
   entra, o código usado deixa de valer, e o Negócios sugere criar o segundo fator de novo;
   sem nenhum código, ela pede ajuda à Horélia, que confere a identidade e zera o segundo
   fator, com registro no histórico e aviso por e-mail à Marta.
5. **Dado** o computador da recepção, **Quando** a Júlia entra marcando "Este é o computador do
   salão" (decidido pelo dono em 02/12/2026: escolha 4, opção A), **Então** a sessão termina ao fechar o
   navegador e depois de 8 horas, e nada do salão fica guardado no navegador depois de sair.
6. **Dado** a Júlia num computador do salão, **Quando** a Marta vai usar o mesmo computador,
   **Então** "Trocar de pessoa" encerra a sessão da Júlia e abre a entrada, sem misturar
   salões nem contas.
7. **Dado** um pedido de código de entrada, **Quando** ele chega sem a verificação de que é uma
   pessoa, **Então** é recusado; para a pessoa de verdade, a verificação não pede nada na
   maioria das vezes e, quando pede, é um desafio simples, acessível por teclado e leitor de
   tela.
8. **Dado** o admin da Horélia, **Quando** usa a ferramenta de linha de comando para uma ação
   de admin, **Então** também precisa do segundo fator, e nenhuma ação de admin passa sem ele.
9. **Dado** a Marta com sessão aberta em dois navegadores, **Quando** sai num deles com "Sair
   de todos os lugares", **Então** a outra sessão termina na consulta seguinte.

---

### User Story 6 - O resumo do salão mostra o teste, o plano e os números do mês (Priority: P2) · US-105

A Marta abre o resumo e vê em que plano o salão está, quantos dias faltam do teste de 30 dias
(ou que o plano foi ativado pela Horélia), quantas profissionais ativas o plano permite, e os
números de comparecimento do mês: agendados, concluídos, faltas, cancelamentos pela cliente
(e quantos em cima da hora) e pelo salão, com a taxa de faltas.

**Why this priority**: a dona precisa saber se o teste está acabando e se a Horélia está
trazendo resultado. Mas o salão já funciona sem o resumo, por isso é P2.

**Independent Test**: com um salão aprovado há 10 dias e 40 agendamentos no mês, a dona vê
"20 dias de teste", o plano e os números certos para o mês, no fuso do salão; a gerente e a
profissional não veem o resumo.

**Acceptance Scenarios**:

1. **Dado** o Studio Bela Flor aprovado em 01/12 (decidido pelo dono em 02/12/2026: escolha 5, opção A), **Quando**
   a Marta abre o resumo em 11/12, **Então** vê "Teste grátis: faltam 20 dias (até 31/12)" e
   que nenhum cartão foi pedido.
2. **Dado** que a Horélia ativou o plano Flor à mão, **Quando** a Marta abre o resumo, **Então**
   vê "Plano Flor · até 3 profissionais ativas", quantas estão ativas, e nenhum botão de
   pagamento, preço para pagar ou link de compra.
3. **Dado** o teste com 7 dias ou menos, **Quando** a Marta abre o Negócios, **Então** vê um
   aviso discreto de quantos dias faltam e que a Horélia vai combinar o plano com ela; a
   Horélia recebe o mesmo aviso.
4. **Dado** o teste acabado sem plano ativado, **Quando** a Marta abre o Negócios, **Então** o
   salão segue funcionando normalmente, ela vê "O seu teste acabou. A Horélia vai falar com
   você para ativar o plano." e as clientes não percebem nada (decidido pelo dono em 02/12/2026: escolha 5, opção A).
5. **Dado** dezembro, **Quando** a Marta escolhe o mês, **Então** vê os números do mês no fuso
   do salão, a taxa de faltas sobre os atendimentos que terminaram (concluídos e faltas) e,
   sem nenhum atendimento terminado, "ainda sem atendimentos neste mês" no lugar da taxa.
6. **Dado** a Júlia ou a Carla, **Quando** tentam abrir o resumo (inclusive por link), **Então**
   o banco recusa e a tela diz que é só da dona.

---

### User Story 7 - O Negócios no ar: endereço seguro, tela inicial e versão nova (Priority: P1) · US-106

A Horélia publica o Negócios num endereço próprio com HTTPS, uma regra de segurança da página
que só deixa carregar o que é da Horélia, e o salão instala o painel na tela inicial do
celular ou do computador. Quando sai uma versão nova com a página aberta, ninguém perde o
que estava fazendo.

**Why this priority**: sem estar publicado, nenhum salão usa o Negócios (é a T132 da spec 005,
parada na conta do Cloudflare). Instalar e atualizar sem susto são o que faz o painel no
navegador parecer um app.

**Independent Test**: abrir o endereço público em HTTP leva ao HTTPS; a página não abre dentro
de outro site; um script de outro endereço é recusado; o painel instala no Android, no iPhone
e no computador; com a agenda aberta, publicar uma versão nova mostra o aviso e nenhum envio
em andamento se perde.

**Acceptance Scenarios**:

1. **Dado** o Negócios publicado, **Quando** alguém abre o endereço sem HTTPS, **Então** é levado
   ao endereço com HTTPS, e o navegador passa a usar só HTTPS daí em diante.
2. **Dado** o Negócios, **Quando** outra página tenta abri-lo dentro dela, ou a página tenta
   carregar código de um endereço que não é da Horélia, **Então** o navegador recusa.
3. **Dado** o domínio da Horélia ainda inexistente, **Quando** a Horélia publica, **Então** o
   Negócios fica num endereço provisório do serviço de hospedagem, com HTTPS; quando o domínio
   entrar, o endereço provisório leva ao novo, e os links de convite antigos continuam
   funcionando.
4. **Dado** a Marta no Chrome do Android ou no computador, **Quando** o painel pode ser
   instalado, **Então** vê uma vez a sugestão "Instalar na tela inicial", com "Agora não"; no
   iPhone, vê o passo a passo do Safari ("Compartilhar" e "Adicionar à Tela de Início").
5. **Dado** o painel instalado, **Quando** a Marta o abre pela tela inicial, **Então** ele abre
   em tela própria, com o nome "Horélia Negócios" e o ícone da Horélia, sem a barra do
   navegador, e cai na última tela que ela usava ou na agenda.
6. **Dado** uma versão nova publicada com a agenda aberta (decidido pelo dono em 02/12/2026: escolha 8, opção A),
   **Quando** o painel percebe a versão nova, **Então** mostra "Nova versão do Horélia Negócios ·
   Atualizar" sem recarregar sozinho; com algo em andamento (envio, texto digitado), nunca
   recarrega até terminar.
7. **Dado** uma versão nova que não funciona com a antiga (o servidor mudou o formato),
   **Quando** a Marta faz a próxima ação, **Então** o painel atualiza antes, explicando, e o que
   ela digitou não se perde.
8. **Dado** o painel sem internet, **Quando** a Marta o abre, **Então** vê o aviso de sem
   internet com "Tentar de novo", nunca uma agenda velha como se fosse a de agora.

---

### User Story 8 - Avisos no navegador de novo agendamento e de cancelamento (Priority: P2) · US-107

A Marta e a Carla querem saber na hora quando uma cliente marca ou cancela, sem ficar olhando
a agenda. O Negócios pede licença para mandar avisos no navegador, explica o que dá e o que
não dá em cada aparelho, e manda só o que cabe ao papel de cada uma.

**Why this priority**: a agenda já se atualiza sozinha com a página aberta (spec 005), e o
salão já recebe e-mail. O aviso no navegador é a melhora seguinte, mas o beta funciona sem
ele.

**Independent Test**: a Carla liga os avisos no Chrome do Android; uma cliente marca com ela e
outra cancela; os dois avisos chegam em até 1 minuto, com a página fechada e o navegador
aberto em segundo plano; um agendamento com outra profissional não gera aviso para a Carla.

**Acceptance Scenarios**:

1. **Dado** a Marta que ainda não respondeu, **Quando** abre a agenda pela primeira vez depois
   de entrar, **Então** vê um convite explicando os avisos ("Saiba na hora quando uma cliente
   marcar ou cancelar") com "Ligar" e "Agora não"; o pedido do navegador só aparece depois do
   "Ligar".
2. **Dado** os avisos ligados (decidido pelo dono em 02/12/2026: escolha 7, opção A), **Quando** uma cliente marca
   pelo app com a Carla, **Então** a Carla, a Marta e a Júlia recebem "Novo horário · terça
   10/12, 14:30 · Escova"; tocar no aviso abre o detalhe do horário no Negócios.
3. **Dado** os avisos ligados, **Quando** uma cliente cancela, **Então** chega "Horário cancelado
   pela cliente · terça 10/12, 14:30"; um cancelamento feito pelo próprio salão não gera aviso
   para quem cancelou.
4. **Dado** um aviso, **Então** ele traz só o tipo, o serviço, o dia e a hora: nem o nome, nem o
   telefone, nem o recado da cliente, porque o aviso aparece na tela bloqueada e no computador
   da recepção, à vista de quem passa.
5. **Dado** o iPhone com o painel aberto só no Safari, **Quando** a Marta tenta ligar os avisos,
   **Então** vê que no iPhone os avisos só funcionam com o painel na tela inicial (iOS 16.4 ou
   mais novo) e o passo a passo para instalar.
6. **Dado** que a Marta negou o pedido do navegador, **Quando** volta à tela de avisos, **Então**
   vê como reativar nas configurações do navegador; o Negócios não pede de novo sozinho.
7. **Dado** que a Carla perdeu o acesso ao salão ou saiu da conta naquele navegador, **Quando**
   uma cliente marca, **Então** aquele navegador não recebe mais nenhum aviso do salão.
8. **Dado** a página aberta, **Quando** chega um novo agendamento, **Então** a agenda se atualiza
   ao vivo como hoje (spec 005), e o aviso do navegador não duplica um aviso dentro da página.

---

### User Story 9 - A dona mantém os dados de cadastro do salão (Priority: P1) · US-108

A Marta confere e completa os dados de cadastro do Studio Bela Flor: nome, tipo, CPF ou CNPJ,
endereço com o ponto no mapa, WhatsApp de atendimento, e-mail de contato com a Horélia, fuso e
o endereço na web do salão. É o primeiro item da lista de primeiros passos, e a mesma tela serve
depois, com o salão no ar.

**Why this priority**: sete dos onze itens que o banco exige para a análise são dados de
cadastro. Sem esta tela, nenhum salão chega à análise sem a planilha.

**Independent Test**: com um rascunho só com nome, a dona preenche os dados; um CPF inválido é
recusado com a explicação; o ponto no mapa fica certo; a lista marca os itens como prontos; a
gerente só vê nome, endereço e WhatsApp, e a profissional não vê a tela; o documento aparece
mascarado no histórico.

**Acceptance Scenarios**:

1. **Dado** o rascunho do Studio Bela Flor, **Quando** a Marta abre "Dados do salão", **Então** vê
   o que já está preenchido (pela Horélia ou pela planilha) e o que falta, campo a campo.
2. **Dado** o salão sem CNPJ, **Quando** a Marta informa o próprio CPF, **Então** é aceito no lugar
   do CNPJ (EST-01); CPF ou CNPJ inválido é recusado na hora, com o motivo, e o que ela digitou
   continua lá (regra 13).
3. **Dado** o endereço digitado, **Quando** a Marta confere o ponto no mapa e o arrasta para a
   porta do salão, **Então** o ponto escolhido é o que vale para a busca; no atendimento em
   domicílio, a tela explica que a cliente só vê o bairro e a cidade antes de agendar (spec 001).
4. **Dado** o endereço na web sugerido a partir do nome, **Quando** a Marta o troca, **Então** um
   endereço já usado ou com palavra reservada da Horélia é recusado com uma sugestão (spec 001,
   FR-006).
5. **Dado** os dados salvos, **Quando** a Marta volta à lista, **Então** os itens de cadastro
   aparecem como prontos, conforme o banco.
6. **Dado** o salão já aprovado, **Quando** a Marta muda o endereço ou o WhatsApp, **Então** a
   mudança vale para as clientes assim que é salva, como no resto do cadastro (spec 009); a
   mudança de documento fica no histórico com o número mascarado.
7. **Dado** a Júlia (gerência e recepção), **Quando** abre o salão, **Então** vê o nome, o endereço
   e o WhatsApp, mas não o documento nem o e-mail de contato com a Horélia, e não edita nada;
   a Carla (profissional) não vê a tela.
8. **Dado** o salão aprovado, **Quando** a Marta liga ou desliga "Aparecer na busca", **Então** a
   escolha vale na hora, e um salão fora da busca continua abrindo por quem tem o link (spec 001,
   FR-011).

---

### User Story 10 - A dona dá acesso a uma profissional e liga o cadastro à conta dela (Priority: P1) · US-109

> **Nota (spec 009):** o cadastro reusa o formulário da NGW-10 da spec 009.

A Rosa e a Carla já estão na equipe do Studio Bela Flor como cadastros de profissional, com
agenda, mas sem login (spec 009). A Marta decide quem ganha acesso ao Negócios. Para a Carla,
ela toca em "Dar acesso" no cadastro e manda o convite; quando a Carla aceita, o cadastro passa
a ser dela, com a mesma agenda. A Rosa continua sem login, e nada muda para ela.

**Why this priority**: é o que faz a profissional ver a própria agenda sem a dona criar uma
segunda Carla. Ligar o cadastro errado mostraria a agenda de outra pessoa.

**Independent Test**: a dona dá acesso a um cadastro sem login; a convidada aceita e passa a ver
a agenda daquele cadastro; uma segunda tentativa de ligar outro cadastro à mesma conta no mesmo
salão é recusada; tirar o acesso desliga a conta e mantém o cadastro; devolver religa o mesmo.

**Acceptance Scenarios**:

1. **Dado** o cadastro da Carla sem login, **Quando** a Marta toca em "Dar acesso" e informa o
   e-mail, **Então** o convite de profissional sai ligado àquele cadastro (US-102), e o cadastro
   mostra "convite enviado" com a validade.
2. **Dado** o convite aceito pela Carla, **Quando** a Carla abre o Negócios, **Então** vê a agenda
   daquele cadastro, com os horários já marcados, e pode editar o próprio perfil público e lançar
   as próprias ausências (spec 009).
3. **Dado** que a Marta quer dar acesso a alguém que ainda não está na equipe, **Quando** convida
   como profissional, **Então** primeiro cria o cadastro (nome de exibição e o que ela faz, spec
   009) no mesmo passo, e o convite sai ligado a ele; não existe profissional com acesso sem
   cadastro.
4. **Dado** um cadastro já ligado a outra conta, ou uma conta já ligada a outro cadastro do mesmo
   salão, **Quando** alguém tenta ligar de novo, **Então** o banco recusa e a tela explica qual
   ligação já existe.
5. **Dado** o convite por link aceito por alguém, **Quando** a Marta vai confirmar, **Então** vê o
   nome e o e-mail de quem aceitou ao lado do cadastro que será ligado, e pode recusar se não for
   a Carla.
6. **Dado** a Carla com acesso, **Quando** a Marta tira o acesso (US-103), **Então** a conta deixa
   de estar ligada, o cadastro fica "sem acesso" com a mesma agenda, e dar acesso de novo religa
   ao mesmo cadastro.
7. **Dado** a Carla que exclui a conta, **Então** o cadastro perde a ligação e continua no salão,
   sem login (spec 004, Q5d), e a Marta vê "sem acesso".
8. **Dado** a Júlia ou a Carla, **Quando** tentam dar ou tirar acesso de alguém, **Então** o banco
   recusa.

---

### Edge Cases

- **Convite que chega à pessoa errada:** por e-mail, só quem entra com aquele e-mail aceita;
  por link, quem aceita fica aguardando e a dona vê o nome e o e-mail antes de confirmar ou
  recusar. A dona pode cancelar um convite pendente a qualquer momento.
- **Convite vencido (7 dias):** o link mostra "Este convite não vale mais. Peça um novo a
  {dona}" e nenhum dado do salão; a dona vê o convite como vencido e pode mandar de novo, o
  que cria um convite novo com mais 7 dias.
- **Convite para quem já é da equipe do salão:** recusado; para mudar o papel, a dona edita o
  vínculo (spec 001).
- **Convite aceito duas vezes, ou em duas abas:** a segunda tentativa é recusada pelo banco e
  a tela mostra que o convite já foi usado, levando ao salão se a pessoa já for da equipe.
- **Pessoa com vários salões e papéis diferentes:** a Júlia é gerente no Studio Bela Flor e
  profissional em outro salão. O segundo fator vale para a conta; ela precisa dele para abrir
  o Studio Bela Flor e não para o outro. Cada salão mostra só o que o papel dela ali permite.
- **Sócia (segunda dona):** o convite não oferece o papel de dona (spec 001). A Marta convida a
  sócia para a gerência e recepção e depois muda o papel para dona; a sócia passa a precisar do
  segundo fator e a ver o resumo.
- **Dona que exclui a conta:** regra da spec 003. Se for a única dona ativa, a exclusão é
  recusada até haver outra dona ou o salão ser encerrado. Se houver outra, os vínculos dela
  são desativados com registro, os convites que ela fez continuam valendo em nome do salão, e
  o segundo fator e os códigos de recuperação são apagados.
- **Pessoa da equipe que exclui a conta:** o vínculo é desativado com registro; o cadastro de
  profissional continua no salão sem login (spec 004); os avisos no navegador dela param; os
  convites pendentes para o e-mail dela perdem o e-mail e são cancelados (spec 003).
- **Salão suspenso pela Horélia:** a equipe continua entrando, vê no alto "O Studio Bela Flor
  está suspenso pela Horélia" com o motivo para a dona, a agenda continua visível e os
  horários já marcados seguem (spec 005); novos convites ficam recusados e a lista de
  primeiros passos não aparece.
- **Salão encerrado pela dona:** o salão aparece na escolha como "encerrado", só para leitura;
  convites pendentes deixam de valer; os avisos no navegador param; ninguém da equipe consegue
  mudar nada; ele nunca volta à lista de primeiros passos.
- **Encerrar o salão em rascunho:** a dona pode encerrar um rascunho que não quer mais (por
  exemplo, criado por engano); o rascunho some da escolha de salão de quem não for dona.
- **Salão em análise quando a dona muda algo obrigatório:** a análise continua com o que está
  gravado; se a mudança apagar um item obrigatório (por exemplo, desativar o único serviço), a
  Horélia vê o que falta na hora de aprovar, e a aprovação é recusada pelo banco (spec 001).
- **Plano diminuído pela Horélia com mais profissionais ativas que o novo limite:** nada é
  desativado sozinho (`planos.md`); o resumo mostra que o salão está acima do limite, e novas
  ativações ficam recusadas.
- **Teste acabando no meio de uma ação:** nada é interrompido; o aviso aparece só na próxima
  vez que a tela recarregar.
- **Segundo fator perdido pela única dona:** os códigos de recuperação resolvem; sem eles, a
  Horélia confere a identidade fora do app (pelo WhatsApp de atendimento e pelo e-mail de
  contato do salão) e zera, com registro e aviso; ninguém da equipe consegue zerar o segundo
  fator de outra pessoa.
- **Sessão em computador compartilhado esquecida aberta:** termina em até 8 horas ou ao fechar
  o navegador; no aparelho próprio, segue a regra da spec 003 (sem prazo de inatividade), mas
  o segundo fator é pedido de novo a cada 30 dias.
- **Duas abas do Negócios:** sair numa sai em todas (já existe, spec 005); tirar o acesso vale
  para as duas; a versão nova aparece nas duas.
- **Link de outro salão:** abrir o endereço de uma tela do Studio Bela Flor sem ser da equipe dá
  "não encontrado", igual a um salão que não existe, para não dar para sondar salões.
- **Aviso no navegador de um horário que já mudou:** tocar no aviso abre o detalhe com a
  situação de agora (cancelado, remarcado), nunca a do aviso.
- **Vários navegadores da mesma pessoa:** cada navegador liga os avisos por conta própria;
  sair num não desliga o outro.
- **CAPTCHA indisponível:** se o serviço de verificação não responder, a entrada mostra "Não
  conseguimos confirmar agora. Tente de novo em instantes." e não deixa pedir o código sem a
  verificação.

## Requirements *(mandatory)*

### Functional Requirements

**Entrada do salão no beta** (US-100)

- **FR-001**: No beta fechado, só a Horélia DEVE poder abrir um salão novo: ela cria o rascunho
  com o nome, o tipo e o e-mail da dona, e o sistema manda o convite de dona para esse e-mail
  (decidido pelo dono em 02/12/2026: escolha 1, opção A). Uma pessoa sem esse convite que entra no Negócios vê
  que o beta é por convite e o contato da Horélia.
- **FR-002**: O convite de dona DEVE valer 7 dias, ser de uso único, só aceito por quem entra
  com aquele e-mail, e poder ser cancelado e mandado de novo pela Horélia. Ao aceitar, a pessoa
  vira dona ativa do salão na hora, e o histórico do salão registra o convite, o aceite e quem
  agiu.
- **FR-003**: A Horélia DEVE poder criar o rascunho já preenchido pela importação da planilha
  (spec 004) antes de convidar a dona, e a dona DEVE poder completar e corrigir tudo depois
  pelo Negócios. A exceção da spec 004 (FR-059: o admin envia para análise e liga "aparecer na
  busca" em nome da dona) DEVE terminar quando esta spec estiver no ar: daí em diante, enviar
  para análise e escolher aparecer na busca são só da dona.
- **FR-004**: Todo convite (de dona e da equipe) DEVE chegar por e-mail da Horélia com o nome do
  salão, quem convidou, o papel em palavras simples, a validade (dia no fuso do salão) e um
  botão que abre o convite no Negócios. O e-mail NÃO DEVE trazer nenhum dado de cliente.
- **FR-005**: Abrir o convite sem sessão DEVE levar à entrada com o e-mail do convite
  preenchido e, depois do código, de volta ao convite, sem telas de entrada na pilha (regra
  16). Convite vencido, cancelado, já usado, de outro e-mail ou de salão encerrado DEVE mostrar
  um estado claro, sem nenhum dado do salão além do nome (regra 15).

**Termos do estabelecimento** (US-100)

- **FR-006**: A dona DEVE aceitar os termos de uso do estabelecimento e a política de
  privacidade na versão em vigor antes de usar o salão; o aceite DEVE guardar a versão, a data
  e quem aceitou, no histórico do salão. Uma versão nova dos termos DEVE ser pedida de novo à
  dona na próxima entrada, com um resumo do que mudou.
- **FR-007**: As outras pessoas da equipe DEVEM aceitar os termos de uso e a privacidade da
  conta (os mesmos da spec 003), uma vez por versão, antes do primeiro uso do Negócios. Os
  textos ficam em páginas da Horélia, abertas a partir do Negócios e da entrada.

**Primeiros passos e análise** (US-101)

- **FR-008**: Enquanto o salão estiver em rascunho, a dona DEVE ver a lista de primeiros passos
  como tela inicial do salão, com cada item obrigatório que o banco exige para a análise
  (spec 001, FR-005; spec 004, FR-060), em palavras simples, com o progresso, e cada item
  levando à tela que o resolve (US-108 ou spec 009).
- **FR-009**: O que está pronto e o que falta DEVEM vir sempre do banco, nunca de uma conta feita
  na tela; ao voltar de uma tela de cadastro, a lista DEVE recarregar sozinha.
- **FR-010**: A lista DEVE mostrar, separados e sem travar o envio, os itens recomendados:
  convidar a equipe (US-102), ligar os avisos no navegador (US-107), instalar na tela inicial
  (US-106) e conferir as regras da agenda (spec 009). Cada um pode ser pulado, e o "pular" vale
  só para aquela dona.
- **FR-011**: Só a dona DEVE poder enviar o salão para análise, só com todos os obrigatórios
  prontos; o banco DEVE recusar o envio incompleto dizendo o que falta. Ao enviar, a Horélia
  DEVE ser avisada por e-mail, sem dado de cliente.
- **FR-012**: Em análise, a dona DEVE ver que a Horélia está analisando e o prazo esperado (2
  dias úteis no beta); devolvido, DEVE ver o motivo escrito pela Horélia e a lista de novo;
  aprovado, DEVE ver uma vez que o salão está no ar e a escolha de aparecer na busca (EST-10).
  A dona DEVE receber por e-mail a aprovação e a devolução, com o motivo.
- **FR-013**: A gerência e recepção e as profissionais NÃO DEVEM ver a lista nem enviar para
  análise; num salão que ainda não está no ar, DEVEM ver que a dona está terminando o cadastro.

**Equipe e papéis** (US-102, US-103)

- **FR-014**: A dona DEVE poder convidar pessoas para a gerência e recepção ou como
  profissional, por e-mail (padrão) ou por link de uso único, com as regras da spec 001 (7
  dias, uso único, e-mail só para quem entra com ele, link aguardando a confirmação da dona).
- **FR-015**: O convite de profissional DEVE poder apontar para um cadastro de profissional já
  existente (spec 004, FR-016), para ligar a agenda dele à conta da pessoa sem duplicar; uma
  conta liga a no máximo um cadastro por salão.
- **FR-016**: Os papéis DEVEM ser os três de hoje, com "gerência e recepção" num papel só (decidido pelo dono em 02/12/2026: escolha 2, opção A). O que cada um vê no Negócios:

  | O quê | Profissional | Gerência e recepção | Dona |
  |---|---|---|---|
  | Agenda e detalhe dos horários | só os dela | de todas | de todas |
  | Fichas das clientes (spec 008, escolha 4 de lá) | só as das clientes que ela atendeu ou vai atender | todas | todas |
| Dados de cadastro do salão (US-108) | não | só lê nome, endereço e WhatsApp | tudo |
  | Cadastro do salão, serviços, equipe, horários (spec 009) | o próprio perfil e as próprias ausências | ausências de todas | tudo |
  | Primeiros passos e envio para análise | não | não | sim |
  | Equipe, convites e tirar acesso | não | não | sim |
  | Resumo (teste, plano, números do mês) | não | não | sim |
  | Termos do estabelecimento | não | não | aceita |
  | Histórico do salão | não | não | lê |

  > **Nota (spec 009):** a tabela bate com a escolha 1A da 009: só a dona edita catálogo, equipe, horários, regras e identidade; a gerência consulta e lança folgas; a profissional edita o próprio perfil público e as próprias folgas.

- **FR-017**: Toda permissão desta spec DEVE ser decidida no banco, lida a cada consulta (nunca
  guardada na tela ou na sessão), e a tela DEVE mostrar só o que o banco libera. Pedir pelo
  servidor algo fora do papel DEVE ser recusado; um id de outro salão DEVE responder "não
  encontrado".
- **FR-018**: Só a dona DEVE poder convidar, cancelar convite, confirmar ou recusar quem aceitou
  por link, mudar papel e tirar ou devolver acesso. Todo salão DEVE ter sempre pelo menos uma
  dona ativa.
- **FR-019**: Tirar o acesso DEVE valer na consulta seguinte; a tela aberta da pessoa DEVE
  perceber em até 5 minutos, ou na próxima ação, e sair do salão com um aviso. O cadastro de
  profissional ligado DEVE continuar na equipe, sem login, com os horários (spec 004, Q5b).
  Devolver o acesso DEVE religar o mesmo papel e o mesmo cadastro.
- **FR-020**: A pessoa da equipe DEVE poder sair de um salão por conta própria, menos a única
  dona ativa.
- **FR-021**: Convidar alguém como profissional para um cadastro novo DEVE respeitar o limite de
  profissionais ativas do plano (`planos.md`, seção 2), com o plano seguinte sugerido; a
  gerência e recepção que não atende não conta no limite.
- **FR-022**: DEVEM ficar no histórico do salão, com autor, data, antes e depois e motivo
  (quando houver): convites (criar, mandar de novo, cancelar, aceitar, confirmar, recusar),
  mudanças de papel, tirar e devolver acesso, sair do salão, aceite dos termos do
  estabelecimento, envio para análise, criar e zerar o segundo fator, e "sair de todos os
  lugares". A dona lê o histórico do próprio salão; o admin lê todos; ninguém altera nem
  apaga (spec 001, FR-022 a FR-024).

**Dados de cadastro do salão** (US-108)

- **FR-055**: A dona DEVE poder ver e editar os dados de cadastro do salão: nome, tipo, CPF ou
  CNPJ (CPF da dona quando não há CNPJ), endereço com o ponto no mapa, WhatsApp de atendimento,
  e-mail de contato com a Horélia, fuso e endereço na web, com as validações da spec 001 (CPF e
  CNPJ, inclusive o alfanumérico; endereço na web único e sem palavra reservada).
- **FR-056**: O documento e o e-mail de contato com a Horélia DEVEM ser lidos só pela dona (e pelo
  admin e pelo suporte com acesso aberto, spec 001); a gerência e recepção DEVE ler só nome,
  endereço e WhatsApp, sem editar; a profissional não DEVE ver a tela.
- **FR-057**: Com o salão aprovado, a mudança nos dados DEVE valer para as clientes assim que é
  salva; a mudança de documento DEVE ficar no histórico com o número mascarado (spec 001,
  FR-023), e o admin DEVE ver na análise quando o mesmo documento está em outro salão.
- **FR-058**: A dona DEVE poder ligar e desligar "Aparecer na busca" com o salão aprovado (EST-10);
  a escolha DEVE ficar no histórico.

**Ligação do cadastro de profissional à conta** (US-109)

- **FR-059**: Dar acesso a uma profissional DEVE partir sempre de um cadastro de profissional
  (existente ou criado no mesmo passo pela regra da spec 009); NÃO DEVE existir vínculo de
  profissional sem cadastro.
- **FR-060**: O aceite do convite (por e-mail) ou a confirmação da dona (por link) DEVE ligar o
  cadastro à conta; um cadastro DEVE ter no máximo uma conta, e uma conta no máximo um cadastro
  por salão; outra tentativa DEVE ser recusada pelo banco com o motivo.
- **FR-061**: Tirar o acesso DEVE desligar a conta e manter o cadastro, a agenda e os horários;
  devolver o acesso DEVE religar a mesma conta ao mesmo cadastro; a exclusão da conta DEVE
  desligar o cadastro (spec 004, Q5b e Q5d).
- **FR-062**: A equipe DEVE mostrar a situação de acesso de cada cadastro: "sem acesso", "convite
  enviado" (com a validade), "aguardando a sua confirmação" e "com acesso"; ligar e desligar DEVEM
  ficar no histórico (spec 004, FR-056).

**Segurança do painel** (US-104)

- **FR-023**: Quem é dona ou gerência e recepção em um salão DEVE ter segundo fator para abrir
  aquele salão (decidido pelo dono em 02/12/2026: escolha 3, opção A); o banco DEVE recusar as leituras e ações do
  salão de uma sessão sem o segundo passo feito, e não só a tela.
- **FR-024**: O segundo fator DEVE ser um código de app autenticador no celular, com 10 códigos
  de recuperação de uso único, mostrados uma vez. A profissional DEVE poder ligar o segundo
  fator por escolha própria.
- **FR-025**: Cinco códigos errados seguidos DEVEM travar novas tentativas por 15 minutos. O
  segundo passo DEVE ser pedido de novo em cada entrada num navegador novo e, no mesmo
  navegador, a cada 30 dias.
- **FR-026**: Zerar o segundo fator de outra pessoa DEVE ser só da Horélia (admin), depois de
  conferir a identidade fora do app, com motivo, registro no histórico e aviso por e-mail à
  pessoa. Ninguém do salão DEVE conseguir zerar o de outra pessoa.
- **FR-027**: As ações de admin (aprovar, devolver, suspender, ativar plano, importar, zerar
  segundo fator) DEVEM exigir o segundo fator do admin, também na ferramenta de linha de
  comando.
- **FR-028**: Na entrada, a pessoa DEVE poder marcar "Este é o computador do salão" (decidido pelo dono em 02/12/2026: escolha 4, opção A). Nessa sessão: ela termina ao fechar o navegador e em até 8 horas; ao
  sair, nada da sessão ou do salão fica guardado no navegador; e "Trocar de pessoa" fica à mão
  no topo.
- **FR-029**: A pessoa DEVE poder "Sair de todos os lugares", o que termina todas as sessões
  dela: no Negócios, na consulta seguinte; no app da cliente, em até 1 hora (decidido pelo dono
  em 07/12/2026, `docs/product/decisions.md`, "Respostas do dono", item 7).
- **FR-030**: Todo pedido de código de entrada DEVE passar por uma verificação de que é uma
  pessoa; sem ela, o pedido é recusado. A verificação DEVE ser invisível na maioria das vezes e,
  quando pedir algo, acessível por teclado e leitor de tela. Como a conta é a mesma, a regra
  vale também para o app da cliente (spec 003, T105).

**Resumo do salão** (US-105)

- **FR-031**: O teste grátis de 30 dias DEVE começar no dia em que a Horélia aprova o salão e
  acabar 30 dias depois, no fuso do salão (decidido pelo dono em 02/12/2026: escolha 5, opção A); a data de início
  e de fim DEVE ficar guardada no salão e no histórico, e a Horélia DEVE poder estender o teste
  à mão, com motivo.
- **FR-032**: A dona DEVE ver no resumo: o plano (ou "teste grátis") com os dias que faltam e a
  data de fim, o limite de profissionais ativas e quantas estão ativas. O Negócios NÃO DEVE
  mostrar botão de pagamento, preço a pagar nem link de compra.
- **FR-033**: Com 7 dias ou menos de teste, a dona DEVE ver um aviso discreto no Negócios, e a
  Horélia DEVE ser avisada por e-mail. Com o teste acabado sem plano ativado, o salão DEVE
  continuar funcionando para a equipe e para as clientes, com o aviso para a dona, até a
  Horélia ativar o plano (decidido pelo dono em 02/12/2026: escolha 5, opção A).
- **FR-034**: A dona DEVE ver os números de comparecimento de um mês escolhido, no fuso do salão:
  agendados, concluídos, faltas, cancelados pela cliente (e quantos em cima da hora),
  cancelados pelo salão, taxa de faltas (faltas sobre concluídos e faltas) e taxa de
  cancelamento em cima da hora. Sem atendimento terminado no mês, a taxa DEVE aparecer como
  "ainda sem atendimentos".
- **FR-035**: Só a dona (e o admin) DEVEM ler o resumo; o banco DEVE recusar os outros papéis.

**Publicação na web** (US-106)

- **FR-036**: O Negócios DEVE ser servido só por HTTPS, levando o endereço sem HTTPS ao com HTTPS,
  e pedindo ao navegador para usar só HTTPS daí em diante.
- **FR-037**: A página DEVE ter uma regra de segurança que só deixa carregar código do próprio
  endereço, conversar só com os servidores da Horélia (e o de erros, quando ligado), mostrar
  imagens só do próprio endereço e do armazenamento das fotos da Horélia, e NÃO DEVE poder ser
  aberta dentro de outro site. Cada acréscimo à regra DEVE ter o motivo registrado.
- **FR-038**: Antes do domínio, o Negócios DEVE ficar num endereço provisório com HTTPS; com o
  domínio, num endereço da Horélia, e o provisório DEVE levar ao novo, mantendo os links de
  convite e de aviso.
- **FR-039**: O painel DEVE poder ser instalado na tela inicial do Android e do computador
  (Chrome e Edge) e adicionado à tela de início do iPhone (Safari), abrindo em tela própria, com
  o nome "Horélia Negócios" e o ícone da Horélia. A sugestão de instalar DEVE aparecer uma vez,
  com "Agora não", e no iPhone com o passo a passo.
- **FR-040**: Quando sai uma versão nova com a página aberta, o painel DEVE mostrar "Nova versão
  · Atualizar" e NÃO DEVE recarregar sozinho com algo em andamento ou digitado (decidido pelo dono em 02/12/2026: escolha 8, opção A). Se a versão aberta não funcionar mais com o servidor, o painel DEVE
  atualizar antes da próxima ação, explicando e sem perder o que foi digitado.
- **FR-041**: Sem internet, o painel DEVE dizer que está sem internet, com "Tentar de novo", e
  NÃO DEVE mostrar uma agenda guardada como se fosse a de agora.

**Avisos no navegador** (US-107)

- **FR-042**: Cada pessoa DEVE ligar os avisos no próprio navegador, depois de um convite que
  explica o que chega; o pedido do navegador só DEVE aparecer depois do "Ligar". Negado o
  pedido, o Negócios DEVE explicar como reativar e NÃO DEVE pedir de novo sozinho.
- **FR-043**: Os avisos DEVEM sair para um novo agendamento e um cancelamento feitos pela
  cliente: a profissional recebe os dos horários dela; a dona e a gerência e recepção recebem os
  do salão todo (decidido pelo dono em 02/12/2026: escolha 7, opção A). O que o próprio salão faz não avisa quem
  fez.
- **FR-044**: O aviso DEVE trazer o tipo (novo ou cancelado), o dia, a hora e o serviço, e NÃO
  DEVE trazer o nome, o telefone nem o recado da cliente.
  Tocar no aviso DEVE abrir o detalhe do horário com a situação de agora.
- **FR-045**: O Negócios DEVE dizer onde os avisos funcionam: Chrome e Edge no Android e no
  computador, com o navegador aberto (mesmo com a página fechada); no iPhone, só com o painel na
  tela de início, no iOS 16.4 ou mais novo; e que, com o navegador fechado, o aviso chega
  quando ele abrir. O e-mail ao salão (spec 005) continua como reforço.
- **FR-046**: Um navegador DEVE parar de receber avisos de um salão quando a pessoa sai da conta
  nele, perde o acesso ao salão, exclui a conta, ou quando o salão é encerrado.

**Salão suspenso ou encerrado**

- **FR-047**: Num salão suspenso, a equipe DEVE continuar entrando, ver no alto que o salão está
  suspenso (a dona vê o motivo), ver a agenda e os horários já marcados; convites novos DEVEM
  ser recusados.
- **FR-048**: Num salão encerrado, o Negócios DEVE mostrar o salão como encerrado e só para
  leitura; convites pendentes DEVEM deixar de valer; avisos no navegador DEVEM parar; nenhuma
  mudança é aceita pelo banco.

**Privacidade (LGPD)**

- **FR-049**: O e-mail de quem foi convidada e não entrou DEVE ser apagado 30 dias depois de o
  convite vencer, ser cancelado ou recusado; o histórico DEVE guardar só o e-mail com parte
  escondida (decidido pelo dono em 02/12/2026: escolha 6, opção A).
- **FR-050**: A exclusão da conta (spec 003, `CLAUDE.md` 7.12) DEVE, para os dados novos desta
  spec: apagar o segundo fator e os códigos de recuperação; apagar os registros de avisos no
  navegador; manter o aceite dos termos do estabelecimento ligado só ao perfil anônimo (prova
  do aceite); e o resumo da exclusão e a cópia dos dados DEVEM listar esses dados.
- **FR-051**: Os e-mails de convite e os avisos no navegador NÃO DEVEM levar dado de cliente
  além do que o FR-044 permite, e nada desta spec DEVE registrar dado pessoal em log ou na
  medição de uso.

**Acessibilidade e estados**

- **FR-052**: Toda tela desta spec DEVE ter os estados de carregando, vazio, sem internet e
  erro; funcionar com teclado no computador (ordem de foco lógica, foco visível, Enter e Esc),
  com leitor de tela, com o zoom do navegador em 200% e com fonte ampliada no celular; ter área
  de toque mínima de 48 × 48 (ADR-0018) e contraste AA; e usar só os tokens e componentes do
  design system.
- **FR-053**: Toda ação desta spec (aceitar convite, convidar, tirar acesso, enviar para
  análise, criar o segundo fator, aceitar os termos) DEVE travar a tela enquanto confirma, não
  repetir com toque duplo e manter o que foi digitado se falhar (regra 13).

**Isolamento**

- **FR-054**: Todo dado novo desta spec que pertence a um salão DEVE ser isolado por salão, com
  teste automatizado provando que um salão não lê nem escreve dado de outro (constitution,
  princípio I); o segundo fator e os avisos no navegador pertencem à pessoa e NÃO DEVEM ser
  legíveis por ninguém do salão.

### Key Entities *(include if feature involves data)*

- **Convite** (existe, spec 001): papel oferecido por um salão, por e-mail ou link, com
  validade, uso único e situação, ligado a um cadastro de profissional quando o papel é o de
  profissional. Ganha o **convite de dona**, criado só pela Horélia, e o
  registro de cada envio do e-mail (sem o conteúdo).
- **Dados de cadastro do salão** (existem, spec 001): os dados públicos (nome, tipo, endereço,
  ponto no mapa, WhatsApp, fuso, endereço na web) e os privados (documento, e-mail de contato
  com a Horélia), separados.
- **Cadastro de profissional** (existe, spec 004): ganha a situação de acesso vista pela dona
  (sem acesso, convite enviado, aguardando confirmação, com acesso).
- **Primeiros passos**: não é um dado guardado; é a lista do que falta, que o banco já
  calcula, mais o que a dona escolheu pular entre os recomendados.
- **Aceite dos termos do estabelecimento**: quem aceitou, por qual salão, qual versão, quando.
  As versões dos termos já existem (spec 003); ganham o tipo "termos do estabelecimento".
- **Segundo fator**: o fator da pessoa (não do salão), os códigos de recuperação (guardados de
  um jeito que ninguém lê de volta), as tentativas erradas e a última confirmação por sessão.
- **Sessão do painel**: se é de computador do salão, quando começou e quando termina.
- **Teste e plano do salão**: plano ativo (existe, spec 004), início e fim do teste, extensões
  feitas pela Horélia, com motivo.
- **Inscrição de avisos no navegador**: pessoa, navegador, quando ligou, se está ativa. O
  salão é decidido na hora do aviso, pelo papel de agora.
- **Versão do painel**: o número da versão publicada e se ela ainda funciona com o servidor.
- **Registro do histórico** (existe, spec 001): ganha os tipos de ação do FR-022.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A dona de um salão do beta, com os dados e o catálogo em mãos, vai do e-mail do
  convite ao "Enviar para a Horélia analisar" sem ajuda da Horélia, em até 2 horas de uso, em
  pelo menos 4 dos 5 primeiros salões do beta.
- **SC-002**: Depois desta spec no ar, nenhum salão novo depende da planilha para enviar para
  análise ou aparecer na busca (exceção da spec 004 encerrada), medido nos 10 primeiros salões.
- **SC-003**: Em 100% dos testes automatizados, cada papel só lê e faz o que a tabela do FR-016
  permite, um salão nunca lê nem escreve dado de outro, e toda ação do FR-022 gera exatamente um
  registro no histórico.
- **SC-004**: O e-mail de convite chega em até 5 minutos em 95% dos envios; a convidada por
  e-mail tem acesso assim que aceita, sem nenhuma ação manual da Horélia.
- **SC-005**: Tirar o acesso faz a próxima consulta da pessoa ser recusada em 100% dos testes, e a
  tela aberta dela sai do salão em até 5 minutos.
- **SC-006**: 100% das donas e gerentes ativas do beta têm segundo fator, e nenhuma leitura de
  dado do salão por esses papéis passa sem o segundo passo, em 100% dos testes.
- **SC-007**: Numa sessão de computador do salão, nenhum dado da sessão ou do salão fica no
  navegador depois de sair ou de fechar o navegador, em 100% dos testes nos navegadores
  suportados.
- **SC-008**: Os avisos de novo agendamento e de cancelamento chegam em até 1 minuto em 95% dos
  casos, nos aparelhos em que o FR-045 diz que funcionam, e nunca chegam a quem não é do papel.
- **SC-009**: Uma versão nova publicada chega a 100% dos salões com a página aberta em até 24
  horas, sem nenhuma ação em andamento perdida nos testes.
- **SC-010**: A verificação de entrada não pede nada à pessoa em pelo menos 9 de cada 10 pedidos
  de código, e um pedido feito por programa sem a verificação é recusado em 100% dos testes.
- **SC-011**: As telas desta spec passam na revisão de acessibilidade (teclado, leitor de tela,
  zoom de 200%, contraste AA) sem nenhum item bloqueante.
- **SC-012**: Em 100% dos testes, um cadastro de profissional fica ligado a no máximo uma conta e
  uma conta a no máximo um cadastro por salão, e tirar e devolver o acesso mantém a mesma agenda.
- **SC-013**: A dona preenche os dados de cadastro de um salão em até 10 minutos, e nenhum
  documento ou e-mail de contato aparece para a gerência, a profissional ou a cliente, em 100%
  dos testes.

## Assumptions

### O que esta spec espera das outras

- **Spec 009** tem as telas de serviços, equipe, horários, folgas, regras, identidade e fotos,
  que a lista de primeiros passos abre, e o cadastro de profissional (criar, editar, desativar)
  a partir do qual a dona dá acesso. Os dados de cadastro do salão são desta spec (US-108).
- **Spec 008** tem a ficha da cliente, que a tabela do FR-016 cita, e o agendamento pelo salão,
  que não gera aviso no navegador para quem marcou.
- **Recepção e gerência num papel só (resolvido):** não há papel de recepção separado. A spec
  008 já foi escrita assim, e a linha das fichas no FR-016 repete a regra de lá (escolha 4 da
  008).
- **Spec 005** segue com a agenda ao vivo, a conferência de acesso a cada 5 minutos e ao voltar
  para a aba, e "sair numa aba sai em todas".
- **Spec 006** tem o serviço de envio de avisos por push (ADR-0033); os avisos no navegador usam
  o mesmo caminho do servidor, com o canal "navegador" a mais.

### Outras premissas

- **Entrar no Negócios continua só com o código por e-mail** (decisão de 24/11/2026,
  `decisions.md`); o Google na web fica para a spec 003, quando o projeto do Google existir.
- **Os papéis continuam fixos** (PER-08); configurar permissões fica para depois do beta.
- **"Gerência e recepção" que também atende** ganha um cadastro de profissional ligado à conta,
  como a dona (spec 004, Q5e), e aí conta no limite do plano.
- **O prazo da análise no beta é de 2 dias úteis**, o mesmo que o dono escolheu para as
  avaliações (spec 007).
- **Sessão no aparelho próprio** segue a spec 003 (sem prazo de inatividade), com o segundo
  passo pedido de novo a cada 30 dias.
- **Os textos dos termos do estabelecimento e da privacidade** são do dono e do advogado; esta
  spec só garante o aceite e o registro.
- **O endereço definitivo** depende do domínio (`decisions.md`, VIS-11); a spec só exige que
  seja da Horélia e que o provisório leve a ele.

## Casos de borda de fluxo que se aplicam (`WORKFLOW.md` 4.5)

| Caso | Onde se aplica nesta spec |
|---|---|
| Voltar durante a ação | aceitar convite, convidar, tirar acesso, enviar para análise, criar o segundo fator, aceitar os termos |
| Toque duplo | os mesmos botões: uma ação só (o banco também recusa o segundo aceite e o segundo envio) |
| Controles durante a ação | e-mail e papel no convite, código do segundo fator, motivo de tirar acesso |
| Falha da ação | o e-mail e o papel digitados no convite continuam; o código errado do segundo fator limpa só o código |
| Trocar uma escolha anterior | no convite, trocar o papel de profissional para gerência desfaz a ligação com o cadastro de profissional; trocar o mês no resumo recarrega os números |
| Aberta por link, sozinha | link do convite, link do aviso no navegador, link de uma tela do resumo ou da equipe: têm saída para a escolha do salão |
| Link com parâmetro ruim | convite vencido, cancelado, usado, de outro e-mail, de salão encerrado; horário que não existe ou de outro salão no aviso; mês inválido no resumo |
| Convidada e conta | abrir o convite sem sessão leva à entrada e volta ao convite, sem telas de entrada na pilha |
| Disputa de horário | não se aplica: esta spec não marca horário |
| Fuso | validade do convite, dias do teste e meses do resumo no fuso do salão; datas de link só em UTC ou com fuso |

## O que a exclusão da conta faz com cada dado novo

| Dado | O que acontece |
|---|---|
| Segundo fator e códigos de recuperação | apagados |
| Inscrições de avisos no navegador | apagadas; o navegador para de receber |
| Aceite dos termos do estabelecimento | fica, ligado ao perfil anônimo, como prova do aceite |
| Convites que a pessoa fez como dona | continuam valendo em nome do salão |
| Convites pendentes para o e-mail dela | perdem o e-mail e são cancelados (já existe, spec 003) |
| Sessões de computador do salão | encerradas |

Tudo isso entra na exclusão da conta, no resumo da exclusão e na cópia dos dados, com teste
(`CLAUDE.md`, regra 12 da seção 7).

## Diferenças com outros documentos

- **Spec 004, FR-059 (exceção da importação):** termina com esta spec (FR-003). A importação
  continua para preencher um rascunho antes do convite, mas enviar para análise e aparecer na
  busca voltam a ser só da dona.
- **Spec 003 ("Sem CAPTCHA no beta"):** esta spec põe a verificação antes de abrir o beta aos
  salões, como já previa a T105 da spec 003 e a seção 5 do `ORQUESTRADOR.md`. Como a conta é a
  mesma, o app da cliente passa a mandar a verificação também.
- **Spec 003 ("Sair da conta sai só deste aparelho"):** esta spec acrescenta "Sair de todos os
  lugares" (FR-029), que vale para os dois apps: na hora no Negócios e em até 1 hora no app da
  cliente.
- **Spec 001, convites:** o convite da equipe não oferece o papel de dona; esta spec cria o
  convite de dona só para a Horélia (FR-001).
- **Arquitetura, seção 3.1:** o 2FA aparecia para "dona e gerência"; esta spec mantém isso como
  recomendação (escolha 3).
- **Spec 009:** os dados de cadastro do salão e a ligação do cadastro de profissional à conta
  ficaram com esta spec (US-108 e US-109); a 009 cria, edita e desativa o cadastro.
- **Spec 008:** a tabela do FR-016 repete o que a 008 decide sobre as fichas (escolha 4 dela);
  se a escolha 2 desta spec separar a recepção, a matriz da 008 ganha a coluna da recepção.

## Fora do escopo

- **Tudo da spec 008:** agendar pela cliente no balcão, encaixe, ficha da cliente.
- **Tudo da spec 009:** editar serviços, equipe, jornadas, folgas, regras da agenda,
  identidade e fotos.
- **Comanda e caixa do dia:** spec própria da Fase 4.
- **WhatsApp:** confirmação, lembretes e avisos ao salão por WhatsApp ficam na spec dele.
- **Assinatura e pagamento:** contratar, pagar, atraso e bloqueio do painel; no beta, a Horélia
  ativa o plano à mão (a Stripe vem depois, ADR-0009).
- **Painel web do admin:** o admin continua com a ferramenta de linha de comando.
- **Negócios nas lojas** (Android e iOS): depois do beta (ADR-0013).
- **Página pública do salão** (link da bio): depois do MVP.
- **Abrir salão por conta própria, sem convite da Horélia:** depois do beta fechado.
- **Permissões configuráveis por salão** e um papel novo além dos três (PER-08).
- **Entrar no Negócios com o Google ou a Apple.**
- **Funcionar sem internet** (agenda guardada no aparelho).
- **Avisos no navegador de outros tipos** (remarcação, lista de espera, avaliação): só novo
  agendamento e cancelamento pela cliente nesta spec.

## O que o dono configura fora do código

Nenhuma chave entra na spec, no repositório nem no chat. Passo a passo no plano e em
`docs/engineering/chaves-e-segredos.md`.

1. **Conta do Cloudflare** e o token de publicação (já pendente, ORQUESTRADOR 4, item 6).
2. **Verificação de entrada (Turnstile)**, no mesmo Cloudflare, ligada no sistema de contas.
3. **Domínio da Horélia** e o endereço do Negócios nele (ORQUESTRADOR 4, item 7).
4. **Domínio de envio do Resend**: sem ele, o e-mail de convite só chega ao e-mail do dono, e o
   convite tem de ir pelo link (ORQUESTRADOR 4, item 4).
5. **Textos dos termos do estabelecimento e da política de privacidade**, com o advogado, e as
   páginas onde eles ficam (`TERMS_URL`, `PRIVACY_URL`).
6. **Pranchas do Negócios** das telas novas (convite, primeiros passos, equipe, segundo fator,
   resumo, avisos, versão nova), no padrão das NGW-01 a 04, aprovadas antes das tarefas de tela.
7. **Envio de avisos no navegador:** um par de chaves VAPID, gerado com um comando do
   repositório, sem o Firebase (ADR-0040).
8. **O primeiro admin com segundo fator**, antes de convidar o primeiro salão.

## Dependências

- **Spec 005 na nuvem e na `main`** (desde 27/11/2026): entrar, escolher o salão, agenda.
- **Spec 009** para as telas que a lista de primeiros passos abre; sem ela, os primeiros salões
  seguem pela planilha (spec 004) e a lista mostra o que falta com "A Horélia preenche para
  você".
- **Spec 006** (serviço de envio de avisos) para os avisos no navegador.
- **Contas do dono:** Cloudflare, Turnstile, domínio, Resend com domínio, termos (lista acima).
- **Dependências novas do app** (por exemplo, para o segundo fator ou para os avisos no
  navegador) entram com ADR no plano, conferidas também na web (ADR-0013).
