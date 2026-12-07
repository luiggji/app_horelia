# Feature Specification: Conta e acesso de verdade no app Cliente

**Feature Branch**: `003-conta-e-acesso` (sem branch do Spec Kit: trunk-based, `CLAUDE.md` seção 10)

**Created**: 23/11/2026

**Status**: Aprovada pelo dono em 23/11/2026, com a recomendação de cada pergunta (Q1 a Q4).
Inclui a confirmação final da exclusão com o código de 6 dígitos (pedido do dono).

**Input**: User description: "Spec 003 (EP-01, conta e acesso de verdade): tornar real o
fluxo A do app Cliente. Entrar com Google (Android e iPhone), Apple (só no iPhone) e
código de 6 dígitos por e-mail via Supabase Auth e Resend; completar o perfil da cliente
(nome e celular com WhatsApp, sem CPF) sobre o perfil criado pelo trigger da spec 001;
modo convidada; volta para a tela que pediu login com sessão real (restauração ao reabrir
o app e expiração); sair; excluir conta dentro do app; estados de erro e sem internet em
cada passo; privacidade nos logs, Sentry e PostHog; lista do que o dono configura fora do
código. Fora: SMS, senha, outras redes sociais, 2FA para cliente."

**Épico**: Fase 3, App Cliente (MVP), EP-01 Conta e acesso · **Feature**: FT-03 Conta e
acesso de verdade

**Fontes**: `CLAUDE.md` (seções 6, regras 13 a 17, 7 e 13), constitution (princípios IV,
VI, VII e IX), ADR-0011 (login), ADR-0019 (tradução de erros), ADR-0021 (um projeto na
nuvem), ADR-0023 (Sentry e PostHog), `docs/product/decisions.md` (6.1 e Q22),
`docs/engineering/WORKFLOW.md` (4.5), spec 001 (perfil criado com a conta), spec 002
(US-007 e a volta ao ponto de origem da US-010), telas V2 CLI-02 a CLI-06 e CLI-60 a
CLI-64, `docs/research/appbarber/02-observacao-ios-login-e-agendamentos.md`.

## Contexto

A spec 002 deixou o fluxo A navegável com dados de demonstração: o código `123456`
entra, Google e Apple passam direto, e nada sai do aparelho. A spec 001 (escrita e
validada no banco local, ainda não aplicada na nuvem) cria o perfil da pessoa
(`profiles`), que nasce sozinho quando a conta é criada.

Esta spec troca a demonstração pela entrada de verdade, atrás das mesmas interfaces que
as telas já usam (`AuthRepository`, `ProfileRepository` e `AccountRepository`, contrato
da spec 002), sem redesenhar telas. Os estados que a V2 não desenhou (sessão terminada,
código não enviado, exclusão recusada, pedido de cópia recebido) usam os avisos padrão do
design system (DS-06), sem prancha nova. Ela cobre quem usa o app (convidada ou com conta),
como entra, como completa o cadastro, como a sessão sobrevive e termina, como sai e como
exclui a conta. As outras telas (Início, Descobrir, agendar, agendamentos, favoritos,
notificações) continuam com os dados de demonstração até as specs delas.

## Clarifications

### Perguntas ao dono (respondidas em 23/11/2026: a recomendação de cada uma)

A spec está escrita com a recomendação de cada pergunta (marcada com Qn no texto). Trocar
a resposta depois do plano custa refazer a parte afetada.

**Q1. O login de demonstração (código `123456`) continua nos builds `dev` e `stg`?**
Hoje esses builds entram sem internet, e a spec 002 promete que a demonstração não chama
servidor (FR-005 e SC-005 dela).

- **Recomendação:** entrada de verdade em todos os builds (`dev`, `stg` e `prod`). O
  painel de demonstração perde a troca "convidada ou com conta" e continua com os
  cenários das telas que ainda usam dados de demonstração. A spec 002 ganha uma nota de
  que conta e login saíram da demonstração.
- **Custo:** recomendado: quase zero (tirar a troca do painel). Mostrar o app a um salão
  passa a pedir internet e um e-mail só na hora de entrar; depois a sessão fica guardada,
  e como convidada nada muda. Manter os dois modos: uma chave no painel que troca os
  repositórios de conta entre demonstração e real, com reinício do app (cerca de 1 dia),
  e toda mudança de conta passa a ser testada nos dois modos.

**Q2. Pessoa da equipe de um salão que exclui a conta pelo app Cliente.** A spec 001
deixou este caso para cá ("dona que exclui a conta"). O banco não deixa apagar a conta de
quem tem histórico na equipe (vínculo, organização, convite enviado, papel da
plataforma), por isso a exclusão desta spec anonimiza o perfil e mantém essas linhas
(FR-030), em vez de apagá-las. Falta decidir o que acontece com os vínculos.

- **Recomendação:** a exclusão desativa sozinha os vínculos dela em cada salão, com
  registro no histórico do salão. Se ela for a única dona ativa de algum salão, a
  exclusão é recusada, e a tela diz qual salão e que antes é preciso passar o salão para
  outra dona ou encerrá-lo.
- **Custo:** recomendado: a exclusão trata os vínculos e grava no histórico, com testes
  (meio dia a 1 dia). Recusar sempre que houver vínculo: mais simples, mas, enquanto o
  app Negócios não existe, a pessoa não tem como sair do salão sozinha e depende de você
  mexer no banco.

**Q3. Os três itens da Q22 do `decisions.md`** (marcados para esta spec, com validação do
advogado). As telas V2 já mostram uma proposta para cada um.

- **a) Avaliações depois da exclusão.** A CLI-64 diz "As suas avaliações continuam no ar,
  sem o seu nome".
  - **Recomendação:** sim: nota e texto ficam, sem o nome; as fotos da avaliação são
    apagadas junto com a conta, porque podem mostrar o rosto dela. A regra é aplicada pela
    spec de avaliações, que ainda não existe.
  - **Custo:** recomendado: zero agora. Apagar as avaliações: zero agora, mas a nota do
    salão muda sozinha quando uma cliente sai, e o texto da CLI-64 muda.
- **b) Troca de e-mail.** A CLI-61 diz "Para trocar, fale com a ajuda".
  - **Recomendação:** no beta, pela ajuda: a cliente pede pelo contato da Horélia, e você
    troca no painel depois de confirmar pelos dois endereços. Trocar dentro do app, com
    código no e-mail novo, fica para depois do beta.
  - **Custo:** recomendado: zero no código, e um canal de contato precisa existir antes do
    beta (a tela Ajuda ainda é "Em breve"). Dentro do app: uma tela e o fluxo de
    confirmação (cerca de 1 dia).
- **c) Cópia dos dados (LGPD).** A CLI-63 diz "Baixar uma cópia dos meus dados ·
  Enviamos para o seu e-mail".
  - **Recomendação:** nesta spec, o toque registra o pedido e mostra que a cópia chega no
    e-mail da conta em até 15 dias (o prazo da LGPD, art. 19); no beta, você responde à
    mão. A cópia automática entra quando houver mais dados (agendamentos, avaliações).
  - **Custo:** recomendado: um registro de pedidos e a confirmação na tela (meio dia),
    mais o seu trabalho a cada pedido. Automática agora: juntar os dados e enviar por
    e-mail (1 a 2 dias), e cada spec nova precisa acrescentar os dados dela na cópia.
    Deixar "Em breve": zero, mas a cliente não tem como exercer o direito pelo app.

**Q4. Registros de acesso depois da exclusão.** O Marco Civil da Internet (art. 15) pede
que o provedor de aplicação guarde por 6 meses a data, a hora e o endereço IP de cada
acesso. Apagar tudo junto com a conta pode descumprir a lei; guardar sem prazo mantém
dado pessoal sem motivo.

- **Recomendação:** guardar esses registros por 6 meses depois da exclusão, ligados só ao
  identificador da conta excluída (sem nome, e-mail nem celular), e apagar depois.
  Validar com o advogado, porque a regra vale para pessoa jurídica e a Horélia ainda não
  tem CNPJ.
- **Custo:** recomendado: uma limpeza agendada no banco (meio dia). Apagar junto com a
  conta: zero, com risco legal. Guardar sem prazo: zero, contra o princípio de dado
  mínimo.

## User Scenarios & Testing *(mandatory)*

Cada história é provada no app de verdade (Android e iPhone) contra o projeto do Supabase
na nuvem (ADR-0021), além dos testes automatizados de cada camada. Os casos de borda de
fluxo do `WORKFLOW.md` (4.5) valem para toda ação desta spec.

### User Story 1 - Navegar como convidada (Priority: P1) · US-013

A cliente que ainda não quer conta toca em "Continuar como convidada" e usa o app: vê o
Início, busca, abre salões e monta um agendamento. Só quando tenta algo que é da conta
(confirmar o horário, favoritar, avaliar, ver os próprios horários) o app convida a
entrar. Nada é criado no servidor para a convidada.

**Why this priority**: é o primeiro contato de quem baixa o app e a regra "conta só
quando precisa" (regra 16). Funciona sozinha, sem login nenhum.

**Independent Test**: num aparelho limpo, entrar como convidada, fechar e reabrir o app,
tocar em cada ponto que exige conta e conferir o convite, sem nenhuma conta criada no
projeto.

**Acceptance Scenarios**:

1. **Dado** o app aberto pela primeira vez, **Quando** ela toca em "Continuar como
   convidada" nas boas-vindas, **Então** chega na hora ao Início de convidada (CLI-11),
   mesmo sem internet, e nenhuma conta é criada no servidor.
2. **Dado** uma convidada, **Quando** fecha e reabre o app, **Então** ele abre direto no
   Início de convidada, sem repetir as boas-vindas.
3. **Dado** uma convidada, **Quando** toca em algo que exige conta (confirmar um
   agendamento, o coração, avaliar, as abas Agendamentos e Favoritos, o sino de
   Notificações, "Entrar" no Perfil), **Então** vê o convite para entrar, e o resto do app
   continua aberto para ela.
4. **Dado** uma convidada, **Quando** abre por link uma tela que exige conta (Meus dados,
   Privacidade, Excluir conta, o detalhe de um agendamento), **Então** vê o convite para
   entrar, e não um erro genérico.

---

### User Story 2 - Entrar com código por e-mail (Priority: P1) · US-014

A cliente digita o e-mail, recebe um código de 6 dígitos e digita no app. Não há senha:
o mesmo código cria a conta na primeira vez e entra nas outras (ADR-0011). É o caminho
que funciona em qualquer aparelho.

**Why this priority**: é a única forma de entrar que vale em todo aparelho e para quem
não quer usar Google nem Apple; sem ela, quem não tem essas contas não agenda.

**Independent Test**: com um e-mail novo, pedir o código, errar uma vez, acertar e
chegar ao cadastro; com um e-mail que já tem cadastro completo, entrar direto.

**Acceptance Scenarios**:

1. **Dado** a tela Entrar (CLI-03), **Quando** ela digita um e-mail válido e toca em
   "Receber código", **Então** recebe da Horélia um e-mail com um código de 6 dígitos, sem
   link, e a tela do código (CLI-04) mostra o e-mail e a contagem para pedir outro.
2. **Dado** um e-mail inválido ou vazio, **Quando** toca em "Receber código", **Então** vê
   o erro no campo e nada é enviado.
3. **Dado** a tela do código, **Quando** digita o último dígito do código certo, **Então**
   o código é conferido sem outro toque: se o e-mail ainda não tinha conta, a conta nasce
   com o e-mail já confirmado (o código é a confirmação, sem link nem passo extra) e ela
   vai para o cadastro (CLI-05); se já tinha conta com cadastro completo, ela entra.
11. **Dado** uma conta nova criada pelo código, **Quando** um salão a convida para a equipe
    por esse e-mail, **Então** ela pode aceitar o convite sem confirmar o e-mail de novo.
4. **Dado** um código errado ou vencido, **Quando** termina de digitar, **Então** vê a
   mensagem de código incorreto ou vencido (CLI-04 erro), continua na tela e pode corrigir
   ou pedir um código novo.
5. **Dado** vários códigos errados em pouco tempo, **Quando** passa do limite, **Então** vê
   "Muitas tentativas. Espere um pouco e tente de novo.", e o app só volta a conferir
   depois da espera.
6. **Dado** a contagem terminada, **Quando** toca em "Enviar um código novo", **Então**
   recebe outro código, o anterior deixa de valer e a contagem recomeça.
7. **Dado** a tela do código, **Quando** toca em "Trocar e-mail", **Então** volta ao
   Entrar com o e-mail digitado, pronto para corrigir.
8. **Dado** que o limite de envios foi atingido (o do e-mail dela ou o limite diário da
   Horélia), **Quando** pede o código, **Então** vê que não deu para enviar agora, com a
   sugestão de entrar com Google (ou Apple, no iPhone), e a tela não diz que o código foi
   enviado.
9. **Dado** que está sem internet, **Quando** pede ou confere o código, **Então** vê o
   estado sem conexão, e o e-mail ou os dígitos continuam lá para tentar de novo.
10. **Dado** o código enviado, **Quando** ela sai do app para abrir o e-mail e volta,
    **Então** a tela do código continua igual (e-mail, contagem e o que já digitou), e ela
    pode colar o código ou aceitar o preenchimento automático do sistema.

---

### User Story 3 - Completar o cadastro na primeira vez (Priority: P1) · US-015

Logo depois de criar a conta, a cliente informa o nome completo e o celular com WhatsApp
(CLI-05). O perfil já existe desde o momento em que a conta nasceu (spec 001); o cadastro
só completa o que falta. Não há CPF, idade nem caixa de novidades.

**Why this priority**: o salão precisa saber quem vai atender e como falar com ela; sem
nome e celular, a conta não agenda.

**Independent Test**: criar a conta pelo código, conferir que o perfil já existe vazio,
concluir o cadastro e ver nome e celular guardados na conta; repetir com Google e ver o
nome já preenchido.

**Acceptance Scenarios**:

1. **Dado** uma conta recém-criada, **Quando** o cadastro abre, **Então** o perfil dela já
   existe, com o nome que o Google ou a Apple informaram (quando informaram) já
   preenchido, e ela só completa e confere.
2. **Dado** nome e celular válidos, **Quando** toca em "Concluir", **Então** os dados ficam
   salvos na conta e ela segue: para as permissões de localização e notificações (CLI-06)
   e o Início, se veio da primeira abertura; direto para a tela de origem, sem as
   permissões, se entrou no meio do caminho.
3. **Dado** um nome com uma palavra só, com caracteres que não são de nome ou comprido
   demais, ou um número que não é celular do Brasil, **Quando** toca em "Concluir",
   **Então** vê o erro no campo, com as regras de validação da Horélia, e nada é salvo.
4. **Dado** o cadastro sendo salvo, **Quando** toca em voltar, faz o gesto de voltar ou
   toca em "Concluir" de novo, **Então** nada acontece até a resposta.
5. **Dado** uma falha ao salvar (sem internet ou erro), **Quando** a resposta chega,
   **Então** vê o erro, e o nome e o celular continuam digitados.
6. **Dado** uma conta criada que fechou o app antes de concluir o cadastro, **Quando**
   reabre o app, **Então** volta ao cadastro; **Quando** toca em voltar no cadastro,
   **Então** a sessão termina e ela vai ao Entrar, sem ficar presa.
7. **Dado** o cadastro, **Quando** ela o percorre, **Então** não há pedido de CPF, de idade
   nem de consentimento para novidades.

---

### User Story 4 - Entrar com Google ou Apple (Priority: P1) · US-016

A cliente toca em "Continuar com Google" (Android e iPhone) ou "Continuar com Apple" (só
no iPhone) e confirma na janela do próprio aparelho, sem digitar nada.

**Why this priority**: é o caminho mais rápido para a maioria, e a Apple exige o botão
dela no iPhone quando o app oferece Google.

**Independent Test**: no Android, entrar com Google (conta nova e conta existente); no
iPhone, entrar com Google e com Apple; cancelar a janela e conferir que nada quebra.

**Acceptance Scenarios**:

1. **Dado** um Android ou um iPhone, **Quando** ela toca em "Continuar com Google",
   **Então** escolhe a conta Google na janela do sistema e entra, ou cria a conta e vai
   ao cadastro.
2. **Dado** um iPhone, **Quando** ela toca em "Continuar com Apple", **Então** confirma na
   janela da Apple e entra, ou cria a conta e vai ao cadastro. **Dado** um Android,
   **Então** o botão da Apple não aparece.
3. **Dado** a janela do Google ou da Apple aberta, **Quando** ela fecha sem escolher,
   **Então** volta ao Entrar, sem mensagem de erro.
4. **Dado** uma conta criada pelo código com o e-mail X, **Quando** ela entra com uma conta
   Google do mesmo e-mail X, **Então** entra na mesma conta, com o cadastro que já fez.
5. **Dado** a Apple com "Ocultar meu e-mail", **Quando** ela entra, **Então** a conta usa o
   endereço que a Apple fornece, e Meus dados mostra esse endereço.
6. **Dado** um aparelho sem os serviços do Google, **Quando** ela toca em "Continuar com
   Google", **Então** vê que essa forma não está disponível no aparelho, com a sugestão do
   código por e-mail.
7. **Dado** que está sem internet, ou o Google ou a Apple respondem com erro, **Quando** ela
   tenta entrar, **Então** vê o estado de erro certo e pode tentar de novo.
8. **Dado** que ela entrou com Google da última vez neste aparelho, **Quando** abre o
   Entrar de novo, **Então** o selo "Último acesso" aparece no botão do Google.

---

### User Story 5 - Voltar com a sessão guardada e ao ponto de origem (Priority: P1) · US-017

A cliente que já entrou não precisa entrar de novo ao reabrir o app. Quando entra no meio
de um caminho (por exemplo, na revisão de um agendamento), volta exatamente para onde
estava, já com conta. Se a sessão acabar por um motivo do servidor, o app avisa e ela
continua como convidada até entrar de novo.

**Why this priority**: entrar a cada abertura afasta a cliente, e perder o agendamento
montado por causa do login é o pior momento para errar (observado no AppBarber: a volta
ao ponto do fluxo é requisito, `02-observacao-ios-login-e-agendamentos.md`).

**Independent Test**: entrar, fechar e reabrir o app (inclusive sem internet); como
convidada, montar um agendamento, entrar na revisão e voltar a ela; encerrar a sessão
pelo servidor e ver o aviso.

**Acceptance Scenarios**:

1. **Dado** uma cliente com conta, **Quando** fecha e reabre o app, dias depois, **Então**
   o app abre direto no Início com conta (CLI-10), sem pedir para entrar.
2. **Dado** uma cliente com conta e o aparelho sem internet, **Quando** abre o app,
   **Então** ela continua com conta, as telas mostram o estado sem conexão, e a falta de
   internet nunca a tira da conta.
3. **Dado** uma conta com cadastro completo, **Quando** ela entra num aparelho novo,
   **Então** vai direto ao Início ou à tela de origem, sem refazer o cadastro.
4. **Dado** uma convidada numa tela que pediu conta (a revisão do agendamento, o coração
   de um salão, a aba Agendamentos), **Quando** entra por qualquer forma, com conta nova
   ou antiga, **Então** volta para a mesma tela, que recarrega sozinha já com conta, e
   voltar a partir dali não mostra nenhuma tela de entrada.
5. **Dado** uma sessão encerrada pelo servidor (a conta foi excluída em outro aparelho ou
   a sessão foi revogada), **Quando** o app percebe, **Então** a sessão termina neste
   aparelho, um aviso aparece uma vez ("A sua sessão terminou. Entre de novo para
   continuar."), e ela segue como convidada na tela onde estava, com o convite nas telas
   que exigem conta.
6. **Dado** a mesma conta em dois aparelhos, **Quando** ela usa os dois, **Então** os dois
   funcionam, e sair em um não tira do outro.

---

### User Story 6 - Sair da conta (Priority: P2) · US-018

No Perfil, a cliente toca em "Sair da conta". O app sai na hora, sem pedir confirmação
(decisão do dono em 23/11/2026), e volta para as telas de entrada.

**Why this priority**: necessário para aparelho compartilhado e para trocar de conta, mas
ninguém precisa sair para começar a usar o app.

**Independent Test**: entrar, sair, conferir que nada da conta aparece, e que as análises
de uso do aparelho não ficam ligadas à conta anterior.

**Acceptance Scenarios**:

1. **Dado** uma cliente com conta, **Quando** toca em "Sair da conta" no Perfil (CLI-60),
   **Então** a sessão termina neste aparelho, sem confirmação, e ela vai para o Entrar, de
   onde pode entrar de novo ou voltar às boas-vindas e seguir como convidada.
2. **Dado** o aparelho sem internet, **Quando** ela toca em "Sair da conta", **Então** a
   sessão termina neste aparelho do mesmo jeito.
3. **Dado** que ela saiu, **Quando** outra pessoa usa o aparelho, **Então** não vê nome,
   e-mail, celular nem nada da conta, e os eventos de uso não ficam ligados à conta que
   saiu. O selo "Último acesso" continua, porque só diz o método.
4. **Dado** a saída em andamento, **Quando** ela toca de novo, **Então** acontece uma saída
   só.

---

### User Story 7 - Excluir a conta pelo app (Priority: P2) · US-019

Em Perfil, Privacidade, "Excluir minha conta" (CLI-63 e CLI-64), a cliente vê o que
acontece, marca que entende que não dá para desfazer, toca em excluir e confirma numa folha
final com o código de 6 dígitos que chega no e-mail dela (decisão do dono em 23/11/2026:
uma confirmação de certeza, à prova de toque sem querer e de quem pega o celular
destravado). A conta é excluída na hora: os dados pessoais dela somem da Horélia, e o que a lei pede para guardar fica sem
os dados de contato. É exigência da Apple e do Google para publicar.

**Why this priority**: obrigatória antes de qualquer revisão de loja (TestFlight externo e
teste fechado do Google Play, no beta), mas não bloqueia entrar e agendar.

**Independent Test**: criar uma conta, excluir, conferir no banco que nome, e-mail e
celular não existem mais, que a sessão acabou, e que entrar de novo com o mesmo e-mail
cria uma conta vazia; repetir com uma conta que tem histórico na equipe de um salão e
conferir que a exclusão passa e o histórico do salão continua inteiro.

**Acceptance Scenarios**:

1. **Dado** uma cliente com conta, **Quando** abre Excluir conta, **Então** vê o resumo do
   que acontece (CLI-64), com o primeiro nome dela e o número de horários marcados que
   serão cancelados.
2. **Dado** o resumo, **Quando** ela ainda não marcou "Entendo que não dá para desfazer",
   **Então** "Excluir minha conta" fica desligado; **Quando** toca em "Manter minha
   conta", **Então** volta sem mudar nada.
3. **Dado** a caixa marcada, **Quando** ela toca em "Excluir minha conta", **Então** abre
   a folha final "Excluir a sua conta?", com o resumo em uma linha, o campo do código de 6
   dígitos enviado ao e-mail da conta, "Sim, excluir" (em vermelho, desligado até o código
   ter 6 dígitos) e "Manter minha conta" como ação principal; **Quando** fecha a folha ou
   toca em "Manter minha conta", **Então** nada muda; **Quando** o código está errado ou
   venceu, **Então** vê o erro e pode pedir outro, como no Entrar.
4. **Dado** o código certo, **Quando** ela confirma e a exclusão termina, **Então** os
   dados pessoais da conta são apagados e o perfil fica anônimo (FR-030), a sessão acaba
   neste aparelho, o app
   volta às boas-vindas como numa primeira abertura, e os outros aparelhos perdem o
   acesso em até 1 hora.
5. **Dado** a exclusão em andamento, **Quando** ela toca em voltar, faz o gesto de voltar
   ou toca de novo no botão, **Então** nada acontece até a resposta.
6. **Dado** que está sem internet ou a exclusão falha, **Quando** a resposta chega,
   **Então** nada é apagado, ela vê o aviso ("Não deu para excluir a sua conta. Nada foi
   apagado.") e pode tentar de novo.
7. **Dado** uma cliente que também é da equipe de um salão (ou já foi, ou criou um salão,
   ou convidou alguém), **Quando** confirma a exclusão, **Então** a exclusão funciona: os
   vínculos dela são desativados, com registro no histórico de cada salão, e nenhuma
   linha de equipe, convite, organização ou histórico é apagada, só deixa de ter os dados
   dela; **Dado** que ela é a única dona ativa de um salão, **Então** a exclusão é
   recusada, e a tela diz qual salão e que antes é preciso passar o salão para outra dona
   ou encerrá-lo (Q2).
8. **Dado** uma conta excluída, **Quando** alguém entra de novo com o mesmo e-mail ou a
   mesma conta Google ou Apple, **Então** nasce uma conta nova e vazia, sem nada da
   anterior.
9. **Dado** uma conta que entrou com Apple, **Quando** é excluída, **Então** a ligação da
   Horélia com o ID Apple dela também é revogada, como a Apple exige.

---

### User Story 8 - Ver e corrigir os meus dados (Priority: P3) · US-020

Em Meus dados (CLI-61), a cliente vê nome, celular, e-mail e as formas de entrar ligadas
à conta, e corrige nome e celular.

**Why this priority**: o cadastro da primeira vez já resolve o essencial; corrigir é
raro, mas a tela já existe e precisa mostrar a conta de verdade.

**Independent Test**: abrir Meus dados, trocar o celular, salvar e ver o novo número
depois de reabrir o app.

**Acceptance Scenarios**:

1. **Dado** uma cliente com conta, **Quando** abre Meus dados, **Então** vê o nome e o
   celular para editar, o e-mail só para leitura (com "Para trocar, fale com a ajuda",
   Q3b) e as formas de entrar ligadas à conta, cada uma com "Ligado".
2. **Dado** nome ou celular corrigidos e válidos, **Quando** toca em "Salvar", **Então** os
   dados ficam salvos, aparece "Dados salvos", e o Início e o Perfil já mostram o nome
   novo.
3. **Dado** um valor inválido, **Quando** toca em "Salvar", **Então** vê o erro no campo e
   nada é salvo; **Dado** uma falha ao salvar, **Então** vê "Não deu para salvar os seus
   dados. Nada mudou.", com o que digitou ainda lá.
4. **Dado** "Trocar foto", **Quando** ela toca, **Então** continua vendo "Em breve" (a foto
   fica fora desta spec).

---

### Edge Cases

- **Mesmo e-mail por caminhos diferentes:** código, Google e Apple com o mesmo e-mail
  levam à mesma conta. E-mails diferentes são contas diferentes, inclusive o da Apple com
  "Ocultar meu e-mail". Juntar contas fica para "Formas de entrar" (fora desta spec).
- **Conta Apple no iPhone e depois um Android:** no Android não há botão da Apple. Se a
  conta usa o e-mail escondido da Apple, ela não consegue entrar nessa conta pelo
  Android e cria outra. Limitação conhecida, resolvida quando "Formas de entrar" permitir
  ligar métodos.
- **Nome que o Google ou a Apple mandam com uma palavra só:** aparece no cadastro com o
  erro de nome completo, para ela completar.
- **A Apple só manda o nome na primeira autorização:** se essa primeira tentativa falhar
  depois de a Apple responder, o nome não volta; ela digita no cadastro.
- **Código digitado com espaço, colado com texto em volta ou com menos de 6 dígitos:** só
  os 6 dígitos contam; menos que isso não é conferido.
- **Código de um pedido anterior:** depois de um código novo, o anterior é recusado como
  vencido.
- **E-mail com letras maiúsculas ou espaço no fim:** vale o mesmo e-mail, em minúsculas e
  sem espaço.
- **E-mail digitado errado:** o código vai para outro endereço; ela usa "Trocar e-mail".
  Ninguém entra sem o código.
- **Código no spam ou atrasado:** a tela do código lembra de conferir o spam (CLI-04).
- **Alguém pede códigos repetidos para o e-mail de outra pessoa:** o intervalo mínimo por
  e-mail limita os envios, e sem o código ninguém entra. O mesmo abuso pode gastar o
  limite diário de e-mails da Horélia (ver Assumptions).
- **Mesmo celular em duas contas** (mãe e filha que dividem o número): aceito. O celular
  não é conferido nem único.
- **Cliente menor de idade:** não há idade mínima nem pergunta de idade (decisão de
  23/11/2026, provisória até o advogado).
- **Conta criada que nunca concluiu o cadastro:** não agenda, não favorita e não avalia;
  ao reabrir, o app volta ao cadastro.
- **Telas de entrada abertas por link (regra 15):** o código sem e-mail volta ao Entrar; o
  cadastro sem sessão vai ao Entrar; o cadastro de quem já completou vai ao destino; o
  Entrar de quem já tem conta vai ao Início.
- **Sessão que vence enquanto ela monta um agendamento:** ao confirmar, ela é convidada a
  entrar e volta para a revisão, com o que escolheu (regra 16).
- **Conta excluída num aparelho enquanto outro está aberto:** o outro perde o acesso na
  próxima renovação da sessão (até 1 hora) e mostra o aviso de sessão terminada.
- **Exclusão de quem tem histórico na equipe:** vínculo ativo ou antigo, salão criado,
  convite enviado ou papel da plataforma. A conta é anonimizada, e essas linhas continuam,
  apontando para o perfil anônimo; apagar a conta de forma física quebraria o histórico
  dos salões (FR-030 e FR-031).
- **Exclusão com horários marcados:** o resumo diz quantos serão cancelados e que os
  salões são avisados; o cancelamento e o aviso são da spec de agendamento (FR-034).
- **Sair ou excluir com o app aberto em outra tela:** a pilha volta para as telas de
  entrada, sem deixar telas da conta para trás.
- **Aparelho com a data errada:** não afeta a entrada; a validade do código e da sessão é
  decidida pelo servidor.
- **Prévia no navegador:** só o código por e-mail precisa funcionar ali (ver Assumptions).

## Requirements *(mandatory)*

### Functional Requirements

**Convidada (US-013)**

- **FR-001**: A cliente DEVE poder usar o app como convidada sem criar nada no servidor. A
  escolha fica guardada no aparelho, e as boas-vindas aparecem só na primeira abertura.
- **FR-002**: Toda tela ou ação que exige conta DEVE mostrar à convidada o convite para
  entrar (o padrão "Entre para continuar" da spec 002), inclusive quando a tela é aberta
  por link.

**Entrar: regras gerais (US-014, US-016)**

- **FR-003**: O app DEVE oferecer três formas de entrar: Google (Android e iPhone), Apple
  (só no iPhone) e código de 6 dígitos por e-mail. Não há SMS, senha, Facebook nem outra
  rede social.
- **FR-004**: A primeira entrada com um e-mail DEVE criar a conta; as seguintes entram na
  mesma conta. Formas de entrar com o mesmo e-mail confirmado DEVEM levar à mesma conta.
- **FR-005**: Toda conta DEVE ter o e-mail confirmado desde a primeira entrada, porque os
  convites da equipe só valem para e-mail confirmado (spec 001) e o projeto da nuvem
  exige confirmação. No código por e-mail, acertar o primeiro código é a confirmação: não
  há link nem passo extra. No Google e na Apple, vale o e-mail que eles já confirmaram.
- **FR-006**: A tela Entrar DEVE mostrar o selo "Último acesso" no método usado da última
  vez naquele aparelho.
- **FR-007**: A tela Entrar DEVE ligar para os Termos de Uso e a Política de Privacidade
  vigentes, e a conta DEVE guardar quando ela aceitou e qual versão de cada um.

**Código por e-mail (US-014)**

- **FR-008**: O código DEVE ter 6 dígitos, valer por 10 minutos e servir uma vez só. Um
  código novo DEVE invalidar o anterior.
- **FR-009**: O e-mail do código DEVE sair em nome da Horélia, de um domínio da Horélia
  autenticado contra falsificação, em português, mostrando só o código (sem link de
  entrada) e um aviso para ignorar se não foi ela quem pediu.
- **FR-010**: Um código novo DEVE ficar disponível 60 segundos depois do anterior, com a
  contagem na tela; a contagem e o intervalo mínimo do servidor DEVEM ser o mesmo valor,
  para o botão nunca falhar por pressa.
- **FR-011**: O código DEVE ser conferido assim que o sexto dígito entra, sem outro toque,
  e o campo DEVE aceitar colar e o preenchimento automático de código do sistema.
- **FR-012**: Código errado ou vencido DEVE manter a cliente na tela, com uma mensagem que
  serve para os dois casos e o caminho para pedir outro código.
- **FR-013**: As tentativas de conferir código DEVEM ser limitadas, de modo que adivinhar
  um código dentro da validade seja inviável (SC-008). Passado o limite, a tela mostra
  "Muitas tentativas" e só confere de novo depois da espera.
- **FR-014**: Quando o código não puder ser enviado (limite do e-mail dela, limite diário
  da Horélia ou falha do serviço de e-mail), a tela DEVE dizer que não enviou e sugerir
  Google ou Apple; nunca DEVE dizer que enviou um código que não saiu.

**Google e Apple (US-016)**

- **FR-015**: Google e Apple DEVEM usar a janela de login do próprio aparelho. Fechar a
  janela sem escolher DEVE voltar ao Entrar sem mensagem de erro. No aparelho sem os
  serviços do Google, o app DEVE dizer que essa forma não está disponível e sugerir o
  código.
- **FR-016**: O nome informado pelo Google ou pela Apple DEVE chegar preenchido ao
  cadastro, para a cliente conferir. O e-mail da conta é o que o Google ou a Apple
  informam, inclusive o endereço escondido da Apple.

**Cadastro (US-015)**

- **FR-017**: O perfil DEVE existir desde a criação da conta (spec 001, FR-001), e o
  cadastro DEVE completar nome e celular nesse mesmo perfil. O cadastro não pede CPF,
  idade nem consentimento de novidades.
- **FR-018**: Nome e celular DEVEM seguir os validadores da Horélia: nome completo com
  pelo menos duas palavras e até 120 caracteres; celular do Brasil com DDD existente e 9
  dígitos, guardado no formato internacional. O celular não é conferido por código e não
  precisa ser único (ADR-0011).
- **FR-019**: Conta sem cadastro completo NÃO DEVE agendar, favoritar nem avaliar. Ao
  reabrir o app, ela DEVE voltar ao cadastro; voltar do cadastro DEVE encerrar a sessão e
  levar ao Entrar.
- **FR-020**: O celular informado NÃO DEVE ligar a conta, sozinho, a nenhuma ficha de
  cliente de um salão nem mostrar dados dela. Como a conta se liga à ficha do salão é
  definido na spec de agendamento ou de clientes (ADR-0011, consequências).
- **FR-021**: Depois do cadastro, a cliente DEVE seguir para as permissões de localização
  e notificações e para o Início se veio da primeira abertura, e direto para a tela de
  origem, sem as permissões, se entrou no meio do caminho (decisão de 23/11/2026).

**Sessão e volta ao ponto de origem (US-017)**

- **FR-022**: A sessão DEVE ficar guardada no armazenamento seguro do aparelho e
  sobreviver ao fechamento do app. Reabrir com sessão DEVE levar direto ao Início com
  conta, também sem internet.
- **FR-023**: A sessão DEVE durar até a cliente sair, até a conta ser excluída ou até o
  servidor encerrá-la, renovando-se sozinha enquanto isso. Falta de internet NUNCA DEVE
  encerrar a sessão.
- **FR-024**: Quando o servidor recusar a sessão, o app DEVE encerrá-la no aparelho,
  mostrar uma vez o aviso de sessão terminada e seguir como convidada na tela atual,
  com o convite onde a conta é exigida.
- **FR-025**: Ao entrar a partir de uma tela que pediu conta, a cliente DEVE voltar a essa
  tela, já com conta, sem telas de entrada na pilha, e as telas que dependem de quem usa
  o app DEVEM recarregar sozinhas quando a sessão muda (regra 16).
- **FR-026**: A mesma conta DEVE poder ficar aberta em mais de um aparelho ao mesmo
  tempo.

**Sair (US-018)**

- **FR-027**: "Sair da conta" DEVE encerrar a sessão no aparelho na hora, sem
  confirmação, mesmo sem internet, apagar do aparelho os dados da conta (o selo "Último
  acesso" fica), desligar a identidade nas análises de uso e levar ao Entrar.

**Excluir a conta (US-019)**

- **FR-028**: A exclusão DEVE ficar em Perfil, Privacidade, "Excluir minha conta", com o
  resumo da CLI-64, a caixa "Entendo que não dá para desfazer" e o botão de excluir
  desligado até ela marcar. "Manter minha conta" volta sem mudar nada. Excluir abre uma
  folha final de confirmação que pede o código de 6 dígitos enviado ao e-mail da conta
  (reautenticação), também para quem entra com Google ou Apple; enquanto exclui, a folha
  fica travada (regra 13 do `CLAUDE.md`).
- **FR-029**: A exclusão DEVE ser imediata e definitiva, sem período de arrependimento.
  O que fica na Horélia é excluído de uma vez: ou tudo, ou nada. Se falhar ou estiver sem
  internet, nada DEVE ser apagado, e a tela DEVE dizer isso. As partes fora da Horélia
  (revogar o ID Apple, apagar o perfil de análise de uso) não seguram a exclusão: se
  falharem, a exclusão vale do mesmo jeito, e elas são tentadas de novo até dar certo, com
  registro.
- **FR-030**: A exclusão DEVE anonimizar a conta, e não apagar as linhas que outros
  registros usam. DEVEM sumir o nome, o celular, o e-mail, as ligações com Google, Apple e
  código, as sessões em todos os aparelhos, os dados da conta guardados no aparelho e o
  perfil de análise de uso ligado a ela. O perfil fica como um registro anônimo, sem
  nenhum dado pessoal, para que vínculos, organizações, convites, papéis da plataforma e
  o histórico de cada salão continuem de pé. A autorização do ID Apple DEVE ser revogada
  junto, como a Apple exige.
- **FR-031**: Depois da exclusão, só DEVEM ficar:
  - o perfil anônimo e as linhas que outros usam (vínculos desativados, a organização e
    os convites que ela criou, papéis da plataforma retirados), apontando para ele;
  - o histórico de auditoria da spec 001 em que ela aparece, que ninguém altera, ligado
    só ao identificador da conta;
  - um registro de que uma conta foi excluída e quando, sem dado pessoal, para provar que
    o pedido foi atendido;
  - os registros de acesso (data, hora e IP) por 6 meses, ligados só ao identificador
    (Q4);
  - por até 24 horas, o e-mail no registro interno do sistema de login, que ninguém do
    app nem dos salões vê: a rotina diária o tira de lá e guarda só o registro de acesso
    ligado ao identificador. Assim a exclusão no app termina na hora, mesmo com o
    histórico de logins grande (revisão de segurança de 24/11/2026, research R6);
  - o que cada spec seguinte definir como guarda legal (atendimentos feitos, comanda),
    sempre sem os dados de contato dela, e as avaliações sem o nome e sem as fotos (Q3a).
- **FR-032**: Se a cliente tiver vínculo com algum salão, a exclusão DEVE desativar os
  vínculos, com registro no histórico de cada salão; se ela for a única dona ativa de um
  salão, a exclusão DEVE ser recusada, dizendo qual salão e o que fazer antes (Q2). Papéis
  da plataforma (admin, suporte) DEVEM ser retirados, com registro. Nenhuma dessas linhas
  é apagada.
- **FR-033**: Entrar de novo depois da exclusão, com o mesmo e-mail ou a mesma conta
  Google ou Apple, DEVE criar uma conta nova e vazia.
- **FR-034**: Cada spec seguinte que guardar dados da cliente (agendamentos, lista de
  espera, favoritos, avaliações, notificações, preferências) DEVE dizer o que a exclusão
  faz com eles e alimentar o resumo da CLI-64. Até lá, o resumo mostra os horários
  marcados que existirem de verdade.
- **FR-035**: DEVE existir um caminho fora do app para pedir a exclusão da conta (o Google
  Play exige um endereço na web), atendido com as mesmas regras desta seção.

**Meus dados e privacidade (US-020)**

- **FR-036**: Meus dados DEVE mostrar a conta de verdade: nome e celular editáveis, com os
  mesmos validadores do cadastro; e-mail só para leitura, trocado pela ajuda (Q3b); e as
  formas de entrar ligadas, só para leitura.
- **FR-037**: "Baixar uma cópia dos meus dados" DEVE registrar o pedido e dizer à cliente
  que a cópia chega no e-mail da conta em até 15 dias (Q3c).

**Erros, sem internet e regras de fluxo (todas as histórias)**

- **FR-038**: Todo passo desta spec (pedir código, conferir, Google, Apple, salvar
  cadastro, salvar dados, sair, excluir, pedir cópia) DEVE ter os estados de carregando,
  sem conexão e erro, com os textos do ARB e os componentes de aviso do design system
  (DS-06). Nenhuma tela DEVE mostrar sucesso antes de o servidor confirmar, menos "Sair",
  que vale no aparelho na hora.
- **FR-039**: As regras de fluxo 13 a 17 do `CLAUDE.md` DEVEM valer em toda ação desta
  spec: a tela trava voltar e os controles durante a ação, toque duplo faz uma ação só, o
  que foi digitado continua depois de uma falha, e as telas abertas por link se viram
  sozinhas (Edge Cases).

**Privacidade e análise de uso (todas as histórias)**

- **FR-040**: Nome, e-mail, celular, código e qualquer chave de sessão NUNCA DEVEM ir para
  logs, Sentry ou PostHog. O PostHog identifica a pessoa só pelo identificador da conta,
  só depois de ela entrar, e deixa de identificar quando ela sai (ADR-0023). O Sentry não
  recebe nem o identificador da conta.
- **FR-041**: O funil de entrada DEVE ser medido por eventos sem dado pessoal, com o método
  como única propriedade: início da entrada, código pedido, entrada concluída (conta nova
  ou existente), falha (com o tipo de falha), cadastro concluído e saída.
- **FR-042**: O consentimento de novidades e ofertas NÃO DEVE ser pedido na entrada nem no
  cadastro: fica só nas preferências de notificação, desligado por padrão (`CLAUDE.md`,
  seção 13).

### Key Entities *(include if feature involves data)*

- **Conta**: a identidade de login da pessoa na Horélia: e-mail, formas de entrar ligadas
  (Google, Apple, código) e as sessões abertas. Uma por e-mail.
- **Perfil** (spec 001): nome completo e celular com WhatsApp, criado junto com a conta.
  Esta spec acrescenta a versão e a data de aceite dos Termos e da Política (FR-007).
  Depois da exclusão, fica anônimo e continua existindo para os registros que apontam
  para ele (FR-030).
- **Sessão no aparelho**: nenhuma, convidada ou com conta, e o método do último acesso.
  Guardada no aparelho; a de conta, no armazenamento seguro.
- **Código de acesso**: 6 dígitos, com validade de 10 minutos e uso único, ligado a um
  e-mail. O app nunca o guarda.
- **Registro de exclusão**: que uma conta foi excluída e quando, sem dado pessoal.
- **Pedido de cópia dos dados**: quem pediu, quando e se já foi atendido (Q3c).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Uma cliente nova vai do toque em "Receber código" até o Início com o
  cadastro feito em menos de 2 minutos; com Google ou Apple, em menos de 1 minuto. (US-014,
  US-015, US-016)
- **SC-002**: Em 20 envios de teste para Gmail, Outlook e iCloud, pelo menos 19 códigos
  chegam à caixa de entrada (fora do spam) em até 1 minuto. (US-014)
- **SC-003**: Em 100% das reaberturas com sessão guardada, inclusive sem internet, o app
  abre no Início com conta, sem pedir para entrar. (US-017)
- **SC-004**: Em 100% dos pontos que exigem conta (confirmar agendamento, coração, avaliar,
  Agendamentos, Favoritos, Notificações, lista de espera, Perfil), depois de entrar a
  cliente volta à mesma tela, já com conta, sem nenhuma tela de entrada na pilha. (US-013,
  US-017)
- **SC-005**: Em 100% dos testes de exclusão, buscar pelo nome, e-mail ou celular da conta
  excluída não encontra nada além do que o FR-031 lista (depois de 24 horas, nem no
  registro interno do sistema de login), e nenhum aparelho segue com acesso à conta mais
  de 1 hora depois. (US-019)
- **SC-006**: Num roteiro completo desta spec (entrar pelos três métodos, cadastro, sair e
  excluir), nenhum evento enviado aos serviços de erro e de análise de uso e nenhum log
  contém nome, e-mail, celular, código ou chave de sessão. (todas)
- **SC-007**: Custo variável de login no beta igual a zero: nenhum SMS, e os e-mails de
  código dentro do plano gratuito do serviço de e-mail. (US-014)
- **SC-008**: A chance de alguém adivinhar um código dentro da validade, a partir de uma
  mesma rede, é menor que 1 em 10.000. (US-014)
- **SC-009**: 100% das ações desta spec têm teste para cada caso do `WORKFLOW.md` 4.5 que se
  aplica a ela, e a entrega lista os que não se aplicam. (todas)
- **SC-010**: Excluir uma conta com histórico na equipe (vínculo ativo ou desativado,
  organização criada, convites enviados, papel da plataforma retirado) funciona em 100%
  dos testes: a conta some, nenhuma linha usada por outros é apagada, e o histórico do
  salão continua legível pela dona. (US-019)
- **SC-011**: 100% das contas criadas por qualquer forma de entrar têm o e-mail
  confirmado na primeira entrada, e um convite por e-mail para elas pode ser aceito sem
  outro passo. (US-014, US-016)

## Assumptions

- **Validade do código: 10 minutos**, e **um código novo a cada 60 segundos**. São ajustes
  do servidor; você pode mudar sem mexer nas telas, desde que a contagem acompanhe o
  intervalo (FR-010).
- **Sessão sem prazo de inatividade:** ela fica com conta até sair, excluir ou o servidor
  encerrar, como na maioria dos apps de consumo. Os outros aparelhos perdem o acesso em
  até 1 hora depois de uma exclusão, o tempo de vida de cada acesso.
- **Sessão encerrada pelo servidor vira convidada**, com um aviso, em vez de abrir o
  Entrar à força: segue a regra "conta só quando precisa".
- **CAPTCHA a partir da spec 010** (ADR-0039): o pedido do código passa pelo Turnstile, no
  app também (por um `WebView` invisível). Ligado no Auth por último, pelo dono.
- **A convidada não tem conta no servidor** (nenhuma conta anônima): o que ela faz como
  convidada não vai para a conta quando ela entra, além da tela onde estava.
- **Sem e-mail de confirmação da exclusão**, para não guardar o endereço depois de a
  pessoa pedir para apagar.
- **"Sair da conta" sai só deste aparelho.** "Sair de todos os lugares" entra no perfil com a
  spec 010 (FR-029). Quanto tempo leva para valer no app da cliente espera a resposta do dono
  (T008 da spec 010).
- **Formas de entrar só para leitura.** Ligar e desligar métodos (ADR-0011, P1) fica para
  uma spec própria; a CLI-61 já mostra só "Ligado".
- **Foto de perfil fora desta spec:** "Trocar foto" continua "Em breve", e a foto do Google
  ou da Apple não é guardada (dado mínimo; a spec 001 deixou a foto para depois).
- **Prévia no navegador:** não é um alvo desta spec. Só o código por e-mail precisa
  funcionar ali; os botões do Google e da Apple podem não aparecer.
- **A mesma conta entra no app Negócios** (spec 001: conta global), mas a tela de entrada
  do Negócios e o 2FA do painel são de outra spec.
- **Revisão das lojas:** os revisores entram como convidada ou criam a própria conta com
  Apple ou Google, que são abertos; por isso não há conta de demonstração com código fixo.
- **Dados de menores:** sem idade mínima e sem pergunta de idade (decisão de 23/11/2026),
  provisório até o advogado.
- **Retenção e LGPD** (Q3 e Q4) seguem como provisórias até a validação do advogado, como
  o resto da seção 13 do `CLAUDE.md`.

## Fora do escopo

- SMS, senha e "esqueci a senha", Facebook, Instagram, TikTok, Pinterest e qualquer outra
  rede (Q19 do `decisions.md`).
- 2FA e biometria para a cliente. O 2FA do painel web de dona e admin é de outra spec.
- Ligar e desligar formas de entrar, e juntar duas contas.
- Trocar o e-mail dentro do app (Q3b) e conferir o celular por código ou WhatsApp.
- Foto de perfil.
- Cópia automática dos dados (Q3c) e "sair de todos os aparelhos".
- Telas e regras de agendamento, favoritos, avaliações e notificações: cada spec traz o
  que a exclusão faz com os dados dela (FR-034).
- Entrada do app Negócios e do painel do admin.

## O que o dono configura fora do código

Nenhuma chave entra na spec, no repositório nem no chat. O plano diz onde cada valor vai
(`docs/engineering/chaves-e-segredos.md` ganha as linhas novas).

1. **Domínio da Horélia** (VIS-11): o e-mail do código, a tela de consentimento do Google e
   as páginas legais precisam dele.
2. **Termos de Uso e Política de Privacidade** publicados num endereço fixo, revisados pelo
   advogado (Fase 5 do `ROADMAP.md`). O Entrar, o Google, a App Store e o Google Play
   pedem esses endereços. Sem eles, a entrada de verdade fica só para as suas contas de
   teste.
3. **Resend:** confirmar o domínio de envio (SPF, DKIM e DMARC), criar a chave de envio e
   colocá-la no SMTP do Supabase Auth, com o remetente "Horélia". Acompanhar os envios no
   painel: o plano gratuito tinha 100 por dia na consulta de 13/11/2026 (ADR-0011).
4. **Supabase Auth** (painel do projeto): login por e-mail com código de 6 dígitos e
   validade de 10 minutos; "Confirm email" continua ligado, como já está (FR-005);
   intervalo de 60 segundos entre códigos; limite de e-mails por hora que caiba no limite
   diário do Resend; os dois modelos de e-mail (conta nova e entrada) em português e com o
   código, que o plano entrega no repositório; provedores Google e Apple ligados; SMS e
   conta anônima desligados (nenhuma tela usa senha).
5. **Google:** um projeto no Google Cloud com a tela de consentimento (nome Horélia, e-mail
   de suporte, domínio e endereços dos Termos e da Política) publicada para uso externo;
   credenciais para a web (usada pelo Supabase), para o Android (uma por flavor, com a
   impressão digital da chave de assinatura, inclusive a do Google Play) e para o iPhone.
6. **Apple:** "Sign in with Apple" ligado nos identificadores do app da cliente (por
   flavor) na conta do Apple Developer Program, os identificadores informados no Supabase
   e uma chave de "Sign in with Apple" guardada como segredo do servidor, para revogar a
   autorização na exclusão (FR-030).
7. **PostHog:** uma chave pessoal guardada como segredo do servidor, para apagar o perfil
   de análise de uso na exclusão (FR-030), se o plano fizer isso pelo servidor.
8. **Lojas:** na App Store, a privacidade do app (e-mail, nome, celular, identificador) e
   as notas para a revisão (convidada, ou entrar com Apple); no Google Play, a seção de
   segurança dos dados e o endereço na web para pedir exclusão (FR-035).
9. **Contato da Horélia para a cliente** (troca de e-mail, cópia dos dados e exclusão por
   fora do app), antes do beta com pessoas de fora.

## Dependências

- **Spec 001 aplicada no projeto da nuvem**: o perfil criado com a conta (trigger em
  `auth.users`) e as tabelas de vínculo, que a exclusão usa (FR-032).
- **Itens 1 a 6 da lista acima** antes de testar com pessoas de fora. O item 3 é preciso
  até para os seus testes: sem domínio confirmado, o Resend só entrega para o e-mail do
  dono da conta dele.
- **Respostas de Q1 a Q4** antes do plano, ou o plano segue com as recomendações.
