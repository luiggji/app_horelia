# Feature Specification: Telas V2 do app Cliente navegáveis, com dados de demonstração

**Feature Branch**: `002-telas-v2-demonstracao` (sem branch: trunk-based, `CLAUDE.md` seção 10)

**Created**: 17/11/2026

**Status**: Aprovada pelo dono em 17/11/2026

**Input**: User description: "Codar as telas visuais do app da cliente para ver as telas e
o desenvolvimento do app mobile." (dono, 17/11/2026)

**Épico**: Fase 3, App Cliente (MVP) · **Feature**: FT-02 Telas V2 em modo demonstração

**Fontes**: telas V2 em `docs/design/fontes/claude-design-v2/` (60 telas e estados),
`docs/design/design-system.md`, `docs/design/padroes-ux.md`, `CLAUDE.md` (seções 6 e 8),
constitution (princípios IV, VI e IX).

## Contexto

O dono quer ver e usar o app no celular e no navegador antes de o backend de cada épico
existir. Esta spec traz as 60 telas e estados da V2 para o app, navegáveis de ponta a
ponta, com **dados de demonstração**. Os salões, profissionais e horários são os
fictícios das telas (Studio Bela Flor, Espaço Dália, Ateliê Íris).

As regras de verdade (login, busca, agenda, cancelamento, avaliações) continuam nas
specs de cada épico (EP-01 a EP-10). Cada uma troca os dados de demonstração pelos reais
sem redesenhar a tela.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Primeira entrada no app (Priority: P1) · US-007 · fluxo A

A cliente abre o app, passa pelas três telas de boas-vindas, escolhe entrar (Google,
Apple só no iPhone, ou código por e-mail) ou seguir como convidada, digita o código,
completa o cadastro (nome e celular) e responde aos pedidos de localização e
notificações. No fim, chega ao Início.

**Why this priority**: é a primeira impressão do app e o caminho para todo o resto.

**Independent Test**: no celular, abrir o app pela primeira vez e chegar ao Início pelos
dois caminhos (entrando com código e como convidada), vendo cada tela igual à V2.

**Acceptance Scenarios**:

1. **Dado** o app aberto pela primeira vez, **Quando** a splash termina, **Então** aparecem
   as boas-vindas (CLI-02), com as três telas e a opção de pular.
2. **Dado** a tela Entrar (CLI-03), **Quando** a cliente escolhe "continuar como
   convidada", **Então** vai para o Início de convidada (CLI-11).
3. **Dado** a tela do código (CLI-04), **Quando** digita o código de demonstração,
   **Então** segue para o cadastro (CLI-05); **Quando** digita outro código, **Então** vê o
   estado de erro (CLI-04 erro).
4. **Dado** o cadastro completo, **Quando** confirma, **Então** passa pelos pedidos de
   localização e de notificações (CLI-06) e chega ao Início (CLI-10).
5. **Dado** um nome inválido ou um celular incompleto no cadastro, **Quando** tenta
   seguir, **Então** vê o erro no campo, com a validação da Horélia.

---

### User Story 2 - Início e Descobrir (Priority: P1) · US-008 · fluxo B

A cliente vê o Início (saudação, busca, nichos, próximos horários, destaques), rola a
tela, e na aba Descobrir busca serviços e lugares, usa filtros, vê sugestões e alterna
entre lista e mapa. Os estados de carregando, sem resultado, sem internet e erro
aparecem como na V2.

**Why this priority**: são as telas mais vistas e as que mais mostram a cara da Horélia.

**Independent Test**: no Início, rolar até o fim; no Descobrir, buscar, filtrar, abrir o
mapa e provocar cada estado pelo painel de demonstração.

**Acceptance Scenarios**:

1. **Dado** uma cliente com conta, **Quando** abre o Início, **Então** vê a tela CLI-10 (e
   CLI-10 rolando); **Dado** uma convidada, **Então** vê a CLI-11.
2. **Dado** o Descobrir (CLI-12), **Quando** toca na busca, **Então** vê as sugestões
   (CLI-14); **Quando** busca, **Então** vê os resultados.
3. **Dado** o Descobrir, **Quando** abre os filtros (CLI-13) e aplica, **Então** a lista
   reflete os filtros escolhidos.
4. **Dado** o painel de demonstração, **Quando** escolhe "carregando", "sem resultado",
   "sem internet" ou "erro", **Então** a busca mostra CLI-15a, 15b, 15c ou 15d.
5. **Dado** o Descobrir em lista, **Quando** troca para mapa, **Então** vê a CLI-16.

---

### User Story 3 - Perfil do lugar (Priority: P2) · US-009 · fluxo C

A cliente abre um salão e vê serviços (e seleciona), detalhe do serviço, equipe, perfil e
portfólio da profissional, avaliações (e o estado vazio) e a aba Sobre, com o link
discreto de WhatsApp e a identidade do salão (DS-02).

**Why this priority**: é onde a cliente decide agendar, mas depende das telas do fluxo B
para chegar.

**Independent Test**: a partir do Descobrir, abrir cada salão de demonstração e passar
por todas as abas e detalhes.

**Acceptance Scenarios**:

1. **Dado** um salão de demonstração, **Quando** abre o perfil, **Então** vê as abas da V2
   (CLI-20 a CLI-25) com a cor do salão só nos detalhes previstos na DS-02.
2. **Dado** a aba Serviços, **Quando** seleciona serviços, **Então** vê a CLI-20 seleção e
   pode seguir para agendar.
3. **Dado** uma foto do portfólio (CLI-23), **Quando** toca em "Agendar este serviço",
   **Então** segue para o agendamento com o serviço e a profissional escolhidos.
4. **Dado** um salão sem avaliações, **Quando** abre a aba, **Então** vê o estado vazio
   (CLI-24 vazio).

---

### User Story 4 - Agendar (Priority: P2) · US-010 · fluxo D

A cliente escolhe a profissional (ou sem preferência), o dia e o horário, revisa e
confirma, vendo "horário marcado": com vaga, o horário é confirmado na hora, sem aprovação do salão (decisão do dono em 23/11/2026). Também vê o dia
sem horários, a lista de espera e o horário que ficou indisponível.

**Why this priority**: é o coração do produto, mas a versão de demonstração não grava
nada; o comportamento real vem na spec de agenda.

**Independent Test**: agendar de ponta a ponta num salão de demonstração e ver cada tela de
exceção pelo painel.

**Acceptance Scenarios**:

1. **Dado** um serviço escolhido, **Quando** a cliente segue, **Então** passa por
   profissional, data e horário e revisão (CLI-30 a CLI-33).
2. **Dado** um horário com vaga, **Quando** a cliente confirma, **Então** vê "horário
   marcado" (CLI-35), o agendamento aparece em Agendamentos e o horário deixa de aparecer
   como livre. A variação "pedido enviado" da V2 saiu do MVP (decisão do dono em
   23/11/2026).
3. **Dado** um dia sem horários, **Quando** a cliente o escolhe, **Então** vê a CLI-32 e
   pode entrar na lista de espera (CLI-36).
4. **Dado** o painel de demonstração em "horário indisponível", **Quando** confirma,
   **Então** vê a CLI-37.
5. **Dado** uma convidada, **Quando** tenta confirmar um agendamento, **Então** é levada a
   entrar (fluxo A) e volta para a revisão depois, sem passar pelas telas de permissão; a
   de notificações é pedida na tela "horário marcado" (decisão do dono em 23/11/2026).
6. **Dado** um agendamento sendo confirmado, **Quando** a cliente toca em voltar ou faz o
   gesto de voltar, **Então** nada acontece até a resposta, e "Trocar" e o recado ficam
   desligados.
7. **Dado** um horário já escolhido, **Quando** a cliente volta e troca a profissional ou o
   serviço, **Então** o dia e o horário são limpos e a agenda recarrega para a escolha nova.
8. **Dado** um horário marcado, **Quando** outra reserva procura a mesma profissional no
   mesmo dia, **Então** esse horário não aparece mais como livre.
9. **Dado** "Agendar com {profissional}" sem serviço escolhido, **Quando** a cliente
   escolhe um serviço, **Então** segue com aquela profissional já escolhida.
10. **Dado** um link para a lista de espera ou para o resultado de um agendamento, **Quando**
    o dia, o serviço ou o agendamento não valem (passado, inexistente, cancelado), **Então**
    a cliente vê um estado claro em vez de seguir com dados errados.

---

### User Story 5 - Meus agendamentos (Priority: P3) · US-011 · fluxo E

A cliente vê os próximos e os anteriores, o estado vazio, o detalhe (e a presença
confirmada), cancela (dentro e fora do prazo), remarca, avalia e vê o lembrete.

**Why this priority**: telas de pós-agendamento; importantes no MVP, mas só fazem
sentido depois do fluxo D.

**Independent Test**: com agendamentos de demonstração, abrir cada um e passar por
cancelar, remarcar e avaliar.

**Acceptance Scenarios**:

1. **Dado** agendamentos de demonstração, **Quando** abre a aba, **Então** vê a CLI-40 e,
   na outra aba, os anteriores; sem agendamentos, vê a CLI-45.
2. **Dado** um agendamento próximo, **Quando** abre, **Então** vê o detalhe (CLI-41), com
   o link discreto de WhatsApp do salão.
3. **Dado** um agendamento dentro do prazo, **Quando** cancela, **Então** vê a CLI-42;
   **Dado** um fora do prazo, **Então** vê o aviso "fora do prazo".
4. **Dado** um atendimento concluído, **Quando** avalia, **Então** vê a CLI-44.
5. **Dado** um agendamento fora do prazo que ainda não foi remarcado, **Quando** a cliente
   remarca, **Então** vê o aviso de que pode remarcar uma vez e o salão é avisado; **Dado**
   um agendamento já remarcado fora do prazo e de novo dentro do prazo, **Então** "Remarcar"
   não aparece, só "Cancelar" (decisão de 23/11/2026).

---

### User Story 6 - Favoritos, notificações e perfil (Priority: P3) · US-012 · fluxo F

A cliente vê favoritos e notificações (com os estados vazios), o perfil com conta e de
convidada, meus dados, preferências de notificação, privacidade e excluir conta (só até a
confirmação).

**Why this priority**: completa as cinco abas; nenhuma dessas telas bloqueia agendar.

**Independent Test**: percorrer as abas Favoritos e Perfil, com e sem conta.

**Acceptance Scenarios**:

1. **Dado** favoritos de demonstração, **Quando** abre a aba, **Então** vê a CLI-50; sem
   favoritos, o estado vazio.
2. **Dado** uma convidada, **Quando** abre Perfil, **Então** vê a CLI-60 convidada, com o
   convite para entrar.
3. **Dado** a tela de excluir conta, **Quando** chega à confirmação, **Então** nada é
   excluído na demonstração, e uma mensagem avisa que é só demonstração.

---

### Edge Cases

- **Fonte do aparelho ampliada (2×):** nenhuma tela quebra a ponto de impedir o uso; textos
  quebram linha ou encurtam como manda a seção 5 do design system.
- **Telas menores que 390 × 844:** rolam em vez de cortar conteúdo.
- **Sem internet de verdade:** a demonstração não depende de internet. As fotos e os dados
  vão dentro do app.
- **Reabrir o app:** a demonstração volta ao estado inicial, porque nada é guardado.
- **Mapa:** até a spec do Descobrir trazer o mapa real (que exige chave do Google Maps), a
  CLI-16 mostra um mapa ilustrado, sem interação.
- **Ação ainda sem regra real** (favoritar, cancelar, avaliar): funciona só na memória e
  some ao reabrir.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O app DEVE ter as 60 telas e estados V2 do app Cliente, ligados pela mesma
  navegação das telas, nas 5 abas.
- **FR-002**: Cada tela DEVE seguir a V2: mesma estrutura, textos, cores, fontes, ícones e
  espaçamentos, usando só os tokens e componentes do design system. Diferenças só no
  conteúdo dinâmico (nomes, datas, fotos).
- **FR-003**: Todo componente novo que as telas pedirem DEVE entrar no design system, com
  teste de imagem em fonte normal e ampliada, como os do bloco 5.
- **FR-004**: Os dados DEVEM vir de fontes de demonstração, atrás das mesmas interfaces que
  os dados reais vão usar: trocar uma pela outra não muda a tela.
- **FR-005**: Na demonstração, nada DEVE ser gravado fora do aparelho nem enviado a
  servidor: login, agendamento, cancelamento, favorito e avaliação são simulados em
  memória.
  > **Nota (24/11/2026):** a conta e a entrada saíram da demonstração com a spec 003
  > (entrar por código, cadastro, Meus dados, exclusão). Agendamento, favorito e avaliação
  > seguem simulados até as specs deles.
  >
  > **Nota (03/12/2026):** com a chave `HORELIA_REAL_DATA` ligada no build, saíram também da
  > demonstração o catálogo e os lugares (spec 004: busca, perfil do salão, serviços e
  > equipe), o agendamento (spec 005: horários livres, marcar, cancelar, remarcar, lista de
  > espera, lembretes e presença) e os favoritos e as avaliações (spec 007; mandar foto na
  > avaliação ainda não está no app). Os lugares e agendamentos de demonstração continuam
  > simulados em memória, e com a chave desligada o
  > catálogo, a agenda, os favoritos e as avaliações seguem a demonstração, como nesta spec.
- **FR-006**: Um painel de demonstração, só nos builds `dev` e `stg`, DEVE permitir ver os
  estados de carregando, vazio, sem internet, erro e horário indisponível em cada tela
  que os tem.
- **FR-007**: Toda tela DEVE ter estados de carregando, vazio e erro quando a V2 os prevê,
  funcionar com leitor de tela, fonte ampliada, área de toque de 48 e contraste AA
  (constitution, princípio VI).
- **FR-008**: Todos os textos DEVEM vir do arquivo de tradução pt-BR, a partir da cópia da
  V2.
- **FR-009**: O app DEVE rodar igual no celular Android e na prévia do navegador.
- **FR-010**: Os dados e as fotos de demonstração NÃO DEVEM chegar a uma versão das lojas.
  Antes do beta, cada tela passa a usar dados reais pela spec do seu épico.
- **FR-011**: A entrega DEVE ser feita por fluxo, na ordem A, B, C, D, E, F. Cada fluxo é
  mostrado ao dono antes do próximo.

### Key Entities *(include if feature involves data)*

- **Salão de demonstração**: nome, tipo, endereço, distância, nota, fotos, identidade
  (logo, capa, cor, frase), serviços, equipe e avaliações, com os dados fictícios das
  telas.
- **Serviço de demonstração**: nome, nicho, preço, duração, descrição e fotos.
- **Profissional de demonstração**: nome, foto, serviços e portfólio.
- **Horário de demonstração**: dias e horários livres por profissional, incluindo dias sem
  horários.
- **Agendamento de demonstração**: salão, serviço, profissional, data, situação (próximo,
  anterior, presença confirmada) e prazo de cancelamento.
- **Sessão de demonstração**: convidada ou com conta, e o cenário escolhido no painel.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 60 de 60 telas e estados da V2 alcançáveis no app, pela navegação ou pelo
  painel de demonstração.
- **SC-002**: Em cada tela, a comparação lado a lado com a V2 renderizada não mostra
  diferença de estrutura, cor, fonte ou espaçamento, só de conteúdo dinâmico.
- **SC-003**: O dono vai da primeira abertura até "horário marcado" (fluxos A a D) no
  celular, em menos de 2 minutos, sem beco sem saída.
- **SC-004**: 100% das telas utilizáveis com a fonte do aparelho em 2×, e 100% dos
  elementos tocáveis com área de 48 × 48 ou mais.
- **SC-005**: Nenhuma chamada a servidor durante o uso em modo demonstração.

## Assumptions

- **Código de demonstração** do fluxo A: `123456`. Qualquer outro mostra o erro.
- **Fotos:** as do kit de design (`docs/design/kit/fotos`, vindas do projeto do Stitch),
  só para a demonstração. As fotos reais dos salões vêm do cadastro deles.
- **Mapa:** ilustrado até a spec do Descobrir (precisa de chave do Google Maps e conta de
  faturamento no Google Cloud).
- **Login com Google e Apple:** os botões aparecem e levam adiante sem login real, que vem
  com a spec de conta (EP-01, ADR-0011).
- **O plano da spec 001 (banco) não bloqueia esta spec**: as duas podem andar em paralelo.
- **Prioridade de entrega:** fluxos A e B primeiro (P1), C e D (P2), E e F (P3).
