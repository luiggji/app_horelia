# Feature Specification: Horélia Negócios: serviços, equipe e horários pelo salão

**Feature Branch**: `009-negocios-catalogo-e-equipe` (o rascunho sobe no ramo `docs/009-negocios-catalogo-e-equipe`; o trabalho segue trunk-based, `CLAUDE.md` seção 10)

**Created**: 02/12/2026

**Status**: Aprovada pelo dono em 02/12/2026, "como recomendado": escolhas 1A, 2A, 3B, 4A,
5A, 6B, 7A e 8A de [`checklists/escolhas-do-dono.md`](checklists/escolhas-do-dono.md),
citadas no texto como "(escolha N do dono)".

**Input**: User description: "Spec 009: Horélia Negócios, serviços, equipe e horários pelo
salão. Hoje tudo o que a cliente vê de um salão (serviços, preços, equipe, horários, fotos)
entra pela planilha que o admin da Horélia importa; o salão não muda um preço nem um dia de
trabalho sozinho. Esta spec deixa o salão cuidar da própria vitrine e das regras da agenda:
serviços (criar, editar, pausar, remover), equipe (adicionar, editar, desativar, reativar,
com o limite do plano), jornadas, folgas, bloqueios e regras de agendamento, identidade e
fotos, e o que a cliente vê depois de cada mudança."

**Épico**: Fase 4, App Negócios funcional e simples ("Serviços, equipe e horários") ·
**Feature**: FT-09 Catálogo e equipe pelo salão

**Fontes**: `CLAUDE.md` (seções 1, 6 com as regras de fluxo 13 a 17, 7 com a regra 12, 8,
9, 13 e 15), constitution (princípios I, II, III, IV, VI, VII e IX), ADR-0013 (Negócios na
web no beta), ADR-0016 (fuso), ADR-0018 (toque de 48), ADR-0019 (erros), ADR-0027
(exclusão por anonimização), ADR-0028 (fotos e autorização), `docs/ROADMAP.md` (Fase 4),
`docs/product/decisions.md` (NEG-02, NEG-06, NEG-07, PER-03 a PER-08, EST-01, EST-02,
EST-05 a EST-10, seção 6.1), `docs/product/planos.md` (limite de profissionais ativas),
`docs/research/appbarber/04-feature-map.md` e `06-rea-para-horelia.md`,
`docs/design/padroes-ux.md`, `docs/design/design-system.md` (DS-02 e DS-06),
`docs/engineering/WORKFLOW.md` (4.5), specs 001 (papéis, histórico, situações do salão), 003
(exclusão de conta), 004 (catálogo, equipe, horários, fotos, importação: Q1 a Q12 e FR-001 a
FR-064), 005 (regras da agenda, Q5, Q6, Q8, US-051, FR-001, FR-002, FR-057 a FR-059) e 007
(tom e estrutura), decisões do dono de 02/12/2026 sobre cadastro desativado (frente F30,
`docs/engineering/ORQUESTRADOR.md`), telas do salão na web NGW-01 a NGW-05.

## Contexto

A spec 004 tornou real o catálogo de cada salão: serviços com opções e adicionais, equipe e
quem faz o quê, horário do salão, jornadas, fechamentos, feriados, ausências, identidade e
fotos, com todas as regras no banco. Mas, no beta, o único caminho de entrada é a planilha
que a dona preenche e o admin importa (spec 004, Q1, opção D). A própria spec 004 combinou
que essa exceção dura "só até o Negócios ter a configuração do salão (Fase 4)". A spec 005
deu ao Horélia Negócios, na web, a agenda do salão, o bloqueio de horário e o cancelamento
pelo salão, e criou as regras de agendamento de cada salão, com valores padrão e sem tela
para mudar.

Hoje, então, se a dona quer subir o preço da escova, tirar a manicure que saiu, mudar o
sábado para 8h às 14h ou trocar a capa, ela manda uma mensagem para a Horélia, e o admin
refaz a importação. Isso não escala para 25 salões e tira da dona a sensação de que a
vitrine é dela.

Esta spec dá ao salão, no Horélia Negócios, as telas para cuidar sozinho do que a cliente
vê e das regras da agenda. Ela **não cria regra nova de catálogo**: usa as da spec 004 e da
spec 005, que já estão no banco, e acrescenta só o que falta para a dona decidir com
segurança (ver o que uma mudança atinge antes de confirmar) e o que nenhuma spec fixou (as
8 escolhas).

### O que já existe e o que falta

Levantado no repositório em 02/12/2026.

| Assunto | No banco (regras da 004 e da 005) | No Horélia Negócios (web) |
|---|---|---|
| Serviços: criar, editar, pausar, excluir, ordenar, opções, adicionais | aceita, só da dona, com todas as recusas da 004 | não existe |
| Equipe: criar, editar, quem faz o quê, ativar e desativar, limite do plano | aceita, só da dona; o limite é conferido ao ativar | não existe |
| Perfil público da profissional (foto, especialidade, apresentação, portfólio) | a dona e a própria profissional com login | não existe |
| Horário do salão, jornadas, fechamentos, feriados | aceita, só da dona; jornada fora do horário do salão é recusada; fechamento sobre horário marcado é recusado | não existe |
| Folgas e ausências | dona e gerência para qualquer profissional; a profissional para si | não existe |
| Bloqueio de horário na agenda | dona e gerência para qualquer uma; a profissional para si | **existe** (spec 005) |
| Regras de agendamento (antecedência, horizonte, passo, prazo de cancelamento, tolerância, limite por cliente, "sem preferência") | aceita, só da dona (e do admin) | não existe |
| Identidade (logo, capa, cor, frase, iniciais) e perfil público (descrição, Instagram, comodidades, pagamento) | aceita, só da dona, com o contraste da cor conferido | não existe |
| Fotos (galeria, serviço, profissional, portfólio), com a declaração de autorização | aceita, com limites e moderação depois de publicar | não existe |
| Cadastro desativado: folgas e bloqueios futuros deixam de valer; nada novo é aceito nele | **existe** (frente F30, na nuvem desde 02/12/2026) | não existe |
| Agenda marca "fora da jornada", "profissional desativada" e "serviço indisponível" | existe (spec 005) | existe na agenda |
| Ver, antes de confirmar, o que uma mudança atinge (horários marcados, folgas que somem, jornadas fora) | **falta** | **falta** |
| Diminuir o horário do salão e ajustar as jornadas na mesma ação | **falta** (hoje é recusado; escolha 3) | **falta** |
| Apagar os dados pessoais de quem saiu da equipe | **falta** (escolha 6) | **falta** |
| Importação do admin convivendo com a edição pelo salão | **falta** (escolha 8) | n/a |

## Fronteira com as outras specs

| Assunto | Onde fica |
|---|---|
| Regras do catálogo, da equipe, dos horários e das fotos (o que é aceito e o que é público) | spec 004; esta spec só as usa e acrescenta as de "ver antes de confirmar" |
| Horários livres, agendar, remarcar, cancelar, o que acontece com horário marcado quando o salão muda algo (Q5 e Q6 da 005) | spec 005; esta spec mostra à dona, antes de confirmar, o que a 005 vai fazer |
| Bloquear e liberar horário na agenda | spec 005 (já no Negócios); esta spec acrescenta folgas e férias, que hoje só entram pela importação |
| O salão agenda para uma cliente, ficha e cadastro da cliente | spec 008 (escrita em paralelo) |
| Entrada de um salão novo (passo a passo, envio para análise), convites e papéis da equipe, ligar a profissional à conta dela, publicação do Negócios na web | spec 010; as telas desta spec são as mesmas que o passo a passo da 010 vai abrir |
| Nichos e tipos de serviço da Horélia, aprovação do salão, tirar do ar e devolver | admin (spec 004), fora do Negócios |

## Escolhas do dono

As 8 escolhas, com exemplo, opções e recomendação, estão em
[`checklists/escolhas-do-dono.md`](checklists/escolhas-do-dono.md). O dono respondeu em
02/12/2026, como recomendado. Em resumo, a spec segue:

1. só a dona muda serviços, preços, equipe, horários, regras e identidade (escolha 1, A);
2. preço e duração continuam iguais para qualquer profissional (escolha 2, A);
3. diminuir o horário do salão ajusta as jornadas que ficam fora, na mesma confirmação
   (escolha 3, B);
4. cada mudança vale para a cliente assim que é salva, sem "publicar alterações" (escolha
   4, A);
5. identidade e fotos aparecem na hora; a Horélia modera depois (escolha 5, A);
6. a dona pode apagar os dados pessoais de quem saiu da equipe (escolha 6, B);
7. salão suspenso pela Horélia continua editando, sem nada aparecer até voltar (escolha 7,
   A);
8. depois que o salão edita pelo Negócios, a importação do admin só substitui com a
   confirmação explícita dele (escolha 8, A).

## User Scenarios & Testing *(mandatory)*

As regras de banco desta spec (as novas: o resumo do que uma mudança atinge, o ajuste das
jornadas, apagar os dados de quem saiu, a trava da importação) são provadas por testes
automatizados do banco, agindo como cada tipo de pessoa (dona, gerência e recepção,
profissional, cliente, visitante, admin, suporte), como nas specs 001 e 004. As telas são
provadas no Horélia Negócios na web, com dados de teste, além dos testes de cada camada. Os
casos de borda de fluxo do `WORKFLOW.md` (4.5) valem para toda tela desta spec.

### User Story 1 - A dona cuida dos serviços do salão (Priority: P1) · US-090

A dona abre "Serviços" no Horélia Negócios, vê os serviços por categoria (nicho) na ordem
em que a cliente vê, cria um serviço novo, muda preço, duração, opções, adicionais, "Antes
de vir" e foto, pausa, reativa, exclui e muda a ordem. Quando a mudança atinge horários já
marcados, ela vê quais antes de confirmar.

**Why this priority**: preço e serviço são o que mais muda num salão e o motivo número um
de a dona pedir ajuda hoje.

**Independent Test**: num salão de teste com horários marcados na semana, criar um serviço
de cada modo de preço, mudar o preço de outro, pausar um com horários marcados, excluir um
sem horários e reordenar, conferindo o que a cliente vê e o que a agenda mostra depois de
cada passo.

**Acceptance Scenarios**:

1. **Dado** a dona do Salão A em "Serviços", **Quando** cria "Escova modelada" em Cabelo,
   tipo "Escova", preço fixo de R$ 70,00 e 50 minutos, e marca quem faz, **Então** o serviço
   fica ativo no fim da categoria Cabelo e aparece para a cliente na próxima abertura do
   perfil.
2. **Dado** um serviço salvo sem nenhuma profissional marcada, **Quando** a dona volta à
   lista, **Então** ele aparece com o aviso "Ninguém faz este serviço: a cliente não vê", e
   a cliente de fato não o vê (spec 004, FR-041).
3. **Dado** um formulário com erro (preço vazio num preço fixo, só uma opção, nome repetido
   no mesmo nicho, termo vetado), **Quando** a dona salva, **Então** o campo com problema é
   apontado com o motivo em linguagem simples, e tudo o que ela digitou continua lá (regra
   13).
4. **Dado** um serviço com três horários marcados, **Quando** a dona muda o preço de R$ 70,00
   para R$ 80,00, **Então** antes de salvar ela lê "3 horários já marcados continuam com o
   preço de quando foram marcados"; depois de salvar, a cliente que agenda dali em diante vê
   R$ 80,00, e as três clientes continuam vendo R$ 70,00 no horário delas (spec 005).
5. **Dado** um serviço com horários marcados, **Quando** a dona pausa ou exclui, **Então**
   antes de confirmar ela vê a lista desses horários (dia, hora, cliente, profissional) e
   que eles continuam valendo; depois, eles aparecem na agenda como "serviço indisponível",
   e ela decide em cada um entre manter e cancelar com aviso à cliente (spec 005, Q5).
6. **Dado** um serviço pausado, **Quando** a dona reativa, **Então** ele volta no mesmo lugar
   da ordem; **Dado** um excluído, **Então** ele não aparece mais na lista dela e não pode ser
   reativado (spec 004, FR-010).
7. **Dado** a dona arrastando um serviço para cima ou usando "Mover para cima" pelo
   teclado, **Quando** solta, **Então** a nova ordem vale para a cliente na próxima abertura.
8. **Dado** um serviço tirado do ar pela Horélia, **Quando** a dona abre, **Então** vê o
   motivo e não consegue reativá-lo; pode editá-lo e pedir ajuda pelo contato da Horélia.
9. **Dado** uma pessoa de gerência e recepção ou uma profissional, **Quando** abre o
   Negócios, **Então** vê os serviços só para consulta, sem nenhum botão de mudar, e o banco
   recusa qualquer mudança que ela tente por outro caminho (escolha 1 do dono).

---

### User Story 2 - A dona cuida da equipe, dentro do plano (Priority: P1) · US-091

A dona adiciona uma profissional (sem login; o acesso ao Negócios é da spec 010), edita o
nome, a foto, a especialidade e a apresentação, marca os serviços que ela faz, muda a
ordem da equipe, desativa quem saiu e reativa quem voltou. Antes de desativar, ela vê
exatamente o que vai acontecer.

**Why this priority**: a equipe muda com frequência num salão de bairro, e o número de
profissionais ativas é o que separa os planos (NEG-02).

**Independent Test**: num salão de teste no plano Flor, com três profissionais ativas,
tentar a quarta, desativar uma com horários e folgas futuras, reativar e conferir cada
efeito na agenda e no app da cliente.

**Acceptance Scenarios**:

1. **Dado** a dona em "Equipe", **Quando** adiciona "Paula" com especialidade "Manicure ·
   unhas em gel" e marca três serviços, **Então** Paula fica ativa, com jornada igual ao
   horário do salão (spec 004, FR-024), e aparece para a cliente nesses serviços na próxima
   abertura.
2. **Dado** o salão no limite do plano (3 ativas no Flor), **Quando** a dona tenta adicionar
   ou reativar mais uma, **Então** vê "Seu plano Flor permite 3 profissionais ativas. Para
   ativar mais uma, o plano Buquê permite 5", com o contato da Horélia para mudar o plano
   (no beta, o admin muda à mão: NEG-06), e nada do que existe muda (`planos.md`).
3. **Dado** Paula com 4 horários marcados, 1 folga e 2 bloqueios futuros, **Quando** a dona
   toca em "Desativar", **Então** antes de confirmar ela lê: os 4 horários continuam valendo
   e ficam marcados na agenda para ela decidir (spec 005, Q5); a folga e os 2 bloqueios
   futuros deixam de valer e **não voltam** se Paula for reativada; Paula some do perfil do
   salão para as clientes; e o registro fica guardado (decisão do dono de 02/12/2026).
4. **Dado** Paula desativada, **Quando** a dona ou a gerência tenta lançar uma folga ou um
   bloqueio para ela, **Então** é recusado com "Esta profissional está desativada"
   (decisão do dono de 02/12/2026).
5. **Dado** Paula desativada e o salão abaixo do limite, **Quando** a dona reativa, **Então**
   ela volta com a jornada e os serviços que tinha, sem as folgas e os bloqueios que
   deixaram de valer, e reaparece para as clientes.
6. **Dado** a dona que também atende, **Quando** marca "Eu também atendo", **Então** ganha um
   registro de profissional ligado à própria conta, que conta para o limite (spec 004,
   FR-015); no plano Botão, ela ocupa a única vaga.
7. **Dado** a dona desmarcando um serviço de Paula que tem 2 horários marcados com ela
   nesse serviço, **Quando** salva, **Então** antes de confirmar vê esses 2 horários e que eles
   continuam valendo; depois, eles aparecem na agenda marcados para ela decidir, como na
   desativação.
8. **Dado** a última profissional ativa que faz um serviço, **Quando** a dona a desativa ou
   desmarca o serviço, **Então** o aviso diz também "Ninguém mais faz Escova modelada: a
   cliente deixa de ver este serviço".
9. **Dado** uma profissional com login (depois da spec 010), **Quando** edita no Negócios a
   própria foto, especialidade, apresentação ou portfólio, **Então** a mudança é aceita sem
   aprovação da dona; **Quando** tenta mudar os serviços dela, a jornada ou o registro de
   outra, **Então** não vê os botões e o banco recusa (spec 004, FR-021).

---

### User Story 3 - Horário do salão e jornada de cada profissional (Priority: P1) · US-092

A dona diz quando o salão abre, com uma ou mais faixas por dia, lança recessos e feriados
municipais, escolhe abrir ou não em cada feriado nacional, e ajusta a jornada de cada
profissional dentro do horário do salão.

**Why this priority**: horário errado gera agendamento em dia fechado ou dia aberto sem
vaga, e hoje toda mudança passa pelo admin.

**Independent Test**: num salão de teste com horários marcados no sábado, ampliar a
quarta, diminuir o sábado com jornadas e horários fora, lançar um recesso sobre um dia com
horário marcado e abrir um feriado nacional, com o relógio controlado e o navegador em
outro fuso.

**Acceptance Scenarios**:

1. **Dado** a dona em "Horários", **Quando** muda a quarta para 9h às 12h e 13h às 20h,
   **Então** o horário vale para a cliente na próxima abertura da aba Sobre, e os horários
   livres seguem o novo horário (spec 005).
2. **Dado** o sábado das 8h às 18h e duas profissionais com jornada até 18h, **Quando** a dona
   muda o sábado para 8h às 14h, **Então** antes de confirmar ela lê "A jornada de Ana e de
   Paula passa a terminar às 14h no sábado" e, se houver, "5 horários marcados ficam fora da
   jornada e continuam valendo"; ao confirmar, o horário do salão e as duas jornadas mudam
   juntos (escolha 3 do dono).
3. **Dado** uma jornada que passa do horário do salão, **Quando** a dona salva a jornada,
   **Então** é recusado com "A jornada precisa caber no horário do salão: no sábado o salão
   fecha às 14h" (spec 004, FR-024).
4. **Dado** um recesso de 24/12 a 02/01 com um horário marcado em 26/12, **Quando** a dona
   lança, **Então** é recusado, mostrando o horário que atrapalha, até ela remarcar ou
   cancelar (spec 005, Q5); sem horário marcado, o recesso é aceito, e o salão aparece
   fechado nesses dias.
5. **Dado** um feriado nacional fechado por padrão (spec 004, Q6c), **Quando** a dona escolhe
   abrir nele, **Então** os horários livres daquele dia seguem as jornadas normais; **Quando**
   volta a fechar com horário marcado no dia, **Então** é recusado, mostrando o horário.
6. **Dado** o navegador da dona em outro fuso (viajando, ou o computador com o fuso errado),
   **Quando** ela vê ou muda horários, **Então** tudo aparece e é gravado no fuso do salão,
   escrito na tela ("horário de Brasília"), nunca no fuso do computador (`CLAUDE.md` seção 6,
   regra 7).
7. **Dado** uma faixa invertida, sobreposta ou que passa da meia-noite, **Quando** a dona
   salva, **Então** a tela aponta a faixa com o motivo, e o resto do formulário continua
   preenchido.

---

### User Story 4 - Folgas, férias e bloqueios pela equipe (Priority: P2) · US-093

A dona ou a gerência lança folga, férias ou uma ausência de qualquer profissional; a
profissional com login lança as próprias. O bloqueio de horário na agenda já existe (spec
005) e segue como está.

**Why this priority**: hoje folga e férias só entram pela importação, e o bloqueio da agenda
resolve só pedaços de um dia.

**Independent Test**: lançar uma folga sem horário marcado, uma férias sobre um horário
marcado, cancelar uma folga e tentar tudo isso com cada papel, inclusive para uma
profissional desativada.

**Acceptance Scenarios**:

1. **Dado** a dona ou a gerência, **Quando** lança férias de Ana de 06/01 a 15/01 com o motivo
   interno "viagem", **Então** a ausência é guardada, os horários livres de Ana somem nesses
   dias, e nenhuma cliente vê a ausência nem o motivo (spec 004, FR-052).
2. **Dado** um horário marcado com Ana em 08/01, **Quando** alguém lança as férias por cima,
   **Então** é recusado, mostrando o horário que atrapalha (spec 005, Q5).
3. **Dado** uma folga futura, **Quando** quem pode lançar a cancela, **Então** os horários
   livres voltam a aparecer, e quem estava na lista de espera daquele dia é avisada (spec
   005).
4. **Dado** uma profissional com login, **Quando** lança folga para si, **Então** é aceita;
   **Quando** tenta para outra, **Então** não vê a opção e o banco recusa.
5. **Dado** uma folga que já começou (por exemplo, a semana de férias está na terça),
   **Quando** alguém a cancela, **Então** só o restante dela deixa de valer.

---

### User Story 5 - Regras de agendamento do salão (Priority: P2) · US-094

A dona ajusta as regras de agendamento do salão: com quanta antecedência a cliente pode
marcar, até quantos dias à frente, o passo dos horários, até quando ela cancela e remarca
sem problema, a tolerância de atraso, quantos horários futuros cada cliente pode ter e se a
cliente pode escolher "sem preferência".

**Why this priority**: a EST-06 pede todas as regras configuráveis, e hoje todo salão roda
com os padrões da spec 005 (Q8), sem tela para mudar.

**Independent Test**: mudar cada regra para um valor no limite e um fora, conferir os
horários livres de uma cliente de teste antes e depois, e conferir que um horário marcado
antes segue a regra antiga.

**Acceptance Scenarios**:

1. **Dado** a antecedência de 30 minutos, **Quando** a dona muda para 2 horas, **Então** a
   cliente que agenda dali em diante não vê horários a menos de 2 horas.
2. **Dado** o prazo de cancelamento de 24 horas, **Quando** a dona muda para 48 horas,
   **Então** antes de salvar ela lê "Vale para os agendamentos novos. Os já marcados seguem
   o prazo de quando foram marcados" (spec 005, FR-002), e é isso que acontece.
3. **Dado** um valor fora do limite (horizonte de 400 dias, passo de 3 minutos), **Quando** a
   dona salva, **Então** a tela diz o limite ("de 1 a 365 dias") e não grava.
4. **Dado** uma regra mudada, **Quando** a dona ou o suporte consultam o histórico do salão,
   **Então** veem quem mudou, quando, o valor de antes e o de depois (spec 005, FR-002).
5. **Dado** a gerência ou uma profissional, **Quando** abre as regras, **Então** vê os valores
   só para consulta (escolha 1 do dono).

---

### User Story 6 - Identidade do salão e fotos (Priority: P2) · US-095

A dona troca o logo, a capa, a cor, a frase e as iniciais, escreve a descrição, marca as
comodidades e as formas de pagamento no salão, monta a galeria e põe fotos nos serviços e
no portfólio de cada profissional, sempre com a declaração de autorização de quem aparece.

**Why this priority**: o salão ter cara própria é decisão do dono (EST-05), mas o perfil já
funciona com o que veio da importação.

**Independent Test**: trocar cada item da identidade, escolher uma cor sem leitura, subir
uma foto grande demais, uma sem a declaração e a 13ª da galeria, e conferir o perfil no app
da cliente depois de cada passo.

**Acceptance Scenarios**:

1. **Dado** a dona escolhendo uma cor clara demais para leitura, **Quando** escolhe, **Então**
   a tela mostra o tom escurecido que passa e uma prévia do anel do logo e do filete do
   cartão antes de salvar, com o código da cor escrito (DS-02; spec 004, FR-031).
2. **Dado** a prévia da identidade, **Quando** a dona olha, **Então** vê o topo do perfil como
   a cliente verá (capa inteira, logo no círculo branco com anel na cor, nome e frase), sem a
   cor preencher nenhuma faixa, botão ou área grande (DS-02).
3. **Dado** uma foto nova (capa, logo, galeria, serviço, profissional ou portfólio),
   **Quando** a dona envia sem marcar "Tenho autorização de quem aparece nesta foto",
   **Então** a foto não é publicada (spec 004, FR-035); com a declaração, aparece para a
   cliente na próxima abertura (escolha 5 do dono).
4. **Dado** um arquivo de formato não aceito, maior que o limite ou além da quantidade (12 na
   galeria, 30 no portfólio de cada profissional, 1 por serviço), **Quando** a dona envia,
   **Então** é recusado com o motivo, e o resto do que ela preencheu continua lá.
5. **Dado** uma foto do portfólio, **Quando** a dona ou a profissional publica, **Então**
   precisa escolher um serviço que aquela profissional faz (spec 004, FR-034).
6. **Dado** uma foto tirada do ar pela Horélia, **Quando** a dona abre a galeria, **Então** vê
   a foto marcada com o motivo; a cliente não a vê.
7. **Dado** a frase com 81 caracteres, **Quando** a dona digita, **Então** o contador mostra
   o limite antes de salvar, e o banco recusa se chegar assim.

---

### User Story 7 - Cada salão só mexe no que é seu, e cada papel no que pode (Priority: P1) · US-096

Dona, gerência e recepção e profissional veem e mudam só o catálogo, a equipe, os horários
e as fotos do próprio salão, dentro do papel. Nada disso depende da tela: o banco decide.

**Why this priority**: é o princípio I da constitution, e esta spec abre ao salão a escrita
de dados que até hoje só o admin gravava.

**Independent Test**: com Salão A e Salão B, uma pessoa de cada papel em cada um e um salão
em cada situação, cada pessoa tenta ler e mudar os dados do outro salão e os que o papel
dela não permite, pelas telas e direto contra o banco; toda tentativa indevida é recusada.

**Acceptance Scenarios**:

1. **Dado** a dona do Salão A, **Quando** tenta mudar serviço, profissional, jornada,
   ausência, regra, identidade ou foto do Salão B, inclusive enviando arquivo, **Então** é
   recusada e nada muda no B.
2. **Dado** a gerência e recepção do Salão A, **Quando** tenta mudar preço, serviço, equipe,
   jornada, horário, regra ou identidade, **Então** é recusada; **Quando** lança folga para
   qualquer profissional do A, **Então** é aceita (escolha 1 do dono).
3. **Dado** uma pessoa de dois salões, **Quando** troca de salão no Negócios, **Então** cada
   tela recarrega com os dados do salão escolhido, e nada do outro fica na tela.
4. **Dado** uma pessoa cujo vínculo foi desativado enquanto a tela estava aberta, **Quando**
   tenta salvar, **Então** é recusada e levada para fora do salão, sem perder a mensagem do
   que aconteceu.
5. **Dado** o suporte com acesso aberto ao salão (spec 001), **Quando** abre as telas desta
   spec, **Então** lê tudo e não muda nada.
6. **Dado** um salão encerrado, **Quando** qualquer pessoa abre as telas, **Então** vê tudo só
   para consulta, e o banco recusa qualquer mudança (spec 001).
7. **Dado** um salão suspenso pela Horélia, **Quando** a dona edita, **Então** a mudança é
   aceita e nada aparece para as clientes até a suspensão acabar (escolha 7 do dono).

---

### User Story 8 - A cliente vê o salão como ele está (Priority: P2) · US-097

Depois de cada mudança, a cliente vê o salão atualizado no app, no tempo combinado, e nada
que ela já marcou muda sem alguém do salão decidir.

**Why this priority**: é o objetivo da vitrine, mas depende das histórias US-090 a US-095.

**Independent Test**: com o app da cliente aberto num salão de teste, fazer cada tipo de
mudança no Negócios e medir quando aparece; conferir um horário marcado antes de cada
mudança.

**Acceptance Scenarios**:

1. **Dado** uma mudança salva no Negócios (preço, serviço novo, pausado ou excluído,
   profissional nova ou desativada, horário, identidade, foto), **Quando** a cliente abre ou
   recarrega a tela do salão, **Então** vê a mudança, no máximo 60 segundos depois de salva
   (spec 004, FR-048).
2. **Dado** a cliente com um serviço escolhido na sacola, **Quando** o salão pausa o serviço
   ou muda o preço antes de ela confirmar, **Então** a confirmação confere de novo e mostra o
   que mudou, sem marcar com o valor antigo (spec 005).
3. **Dado** um horário marcado, **Quando** o salão muda preço, duração, jornada, regra,
   serviço ou profissional, **Então** o horário da cliente continua igual, com o serviço, o
   preço, a duração e a profissional de quando marcou; ela só é avisada se o salão cancelar
   (spec 005, FR-057; spec 006).
4. **Dado** um link antigo para um serviço pausado ou uma profissional desativada, **Quando**
   a cliente abre, **Então** vê o estado claro com saída para o perfil do salão (spec 004,
   FR-062).

---

### User Story 9 - Quem saiu da equipe não deixa dado pessoal à mostra (Priority: P3) · US-098

Quando uma profissional sai do salão, a dona desativa o registro. Se a profissional pedir,
ou se a dona quiser, a dona apaga os dados pessoais dela: foto, apresentação, especialidades
e portfólio. O nome fica só nos horários passados, para o salão saber quem atendeu.

**Why this priority**: acontece pouco no beta, mas é dado pessoal de quem não tem mais
relação com o salão, e hoje não há como apagar.

**Independent Test**: desativar uma profissional com foto e portfólio, apagar os dados,
conferir o armazenamento, o app da cliente, a agenda passada e o histórico; tentar apagar
uma ativa e tentar como gerência.

**Acceptance Scenarios**:

1. **Dado** Paula desativada, **Quando** a dona escolhe "Apagar dados pessoais" e confirma,
   **Então** a foto, a apresentação, as especialidades e todas as fotos do portfólio dela são
   apagadas de vez, e os arquivos saem do armazenamento em até 24 horas (spec 004, FR-037)
   (escolha 6 do dono).
2. **Dado** os dados apagados, **Quando** a dona abre um horário passado com Paula, **Então**
   vê o nome de exibição dela, sem foto.
3. **Dado** os dados apagados, **Quando** a dona tenta reativar Paula, **Então** pode, e ela
   volta sem foto, sem apresentação e sem portfólio.
4. **Dado** uma profissional ativa, **Quando** a dona tenta apagar os dados dela, **Então** a
   opção não existe e o banco recusa: primeiro desativar.
5. **Dado** a ação feita, **Quando** alguém consulta o histórico do salão, **Então** vê que a
   dona apagou os dados de um registro, quando, sem guardar a foto nem o texto apagados.

---

### User Story 10 - A importação do admin e a edição pelo salão convivem (Priority: P3) · US-099

A importação por planilha continua sendo do admin (spec 004), útil para a primeira carga de
um salão novo. Depois que o salão passa a editar sozinho, uma importação nova não pode
desfazer em silêncio o que a dona mudou.

**Why this priority**: no beta são poucos salões e o admin conversa com cada dona, mas um
erro aqui apaga preços e equipe que a dona arrumou.

**Independent Test**: importar um salão, editar um preço e uma jornada pelo Negócios,
importar de novo a planilha antiga sem e com a confirmação do admin, e conferir o
resultado e o histórico.

**Acceptance Scenarios**:

1. **Dado** um salão que nunca foi editado pelo Negócios, **Quando** o admin importa de novo,
   **Então** tudo segue como na spec 004 (atualiza, não duplica, pausa o que saiu).
2. **Dado** um salão com alguma mudança feita pelo Negócios depois da última importação,
   **Quando** o admin importa sem confirmar, **Então** nada é gravado, e o resultado diz que o
   salão já edita sozinho e desde quando (escolha 8 do dono).
3. **Dado** o mesmo salão, **Quando** o admin importa confirmando "substituir o que o salão
   mudou", **Então** a importação grava como na spec 004, e o histórico registra a
   substituição, quem fez e quando.

---

### Edge Cases

Os casos do `WORKFLOW.md` 4.5 que se aplicam a esta spec:

- **Voltar durante a ação, toque duplo, controles durante a ação (regra 13):** ao salvar um
  serviço, uma jornada, uma regra ou ao desativar, a tela trava os campos e o voltar do
  navegador até a resposta; dois cliques em "Salvar" fazem uma gravação só; se falhar, tudo
  o que a dona digitou continua lá.
- **Falha da ação:** sem internet ou erro do servidor ao salvar, a tela diz o que houve com
  "Tentar de novo", nunca "salvo"; a foto que estava subindo continua escolhida.
- **Trocar uma escolha anterior (regra 14):** trocar o nicho de um serviço limpa o tipo
  escolhido e recarrega os tipos do nicho novo; trocar a profissional na tela de jornadas
  recarrega a jornada dela, sem levar a da anterior; trocar o salão recarrega tudo.
- **Aberta por link, sozinha, e link com parâmetro ruim (regra 15):** cada tela abre pelo
  endereço do navegador (serviço, profissional, horários, regras, identidade); serviço
  excluído, profissional de outro salão, id que não existe ou salão em que a pessoa não tem
  vínculo mostram um estado claro, com saída para a lista; recarregar a página no meio de um
  formulário avisa antes de perder o que foi digitado.
- **Conta (regra 16):** sessão vencida ao salvar leva ao entrar e volta para a mesma tela,
  com o formulário como estava sempre que der; sem telas de entrada na pilha.
- **A agenda decide (regra 17):** se, entre a dona ver a lista de horários atingidos e
  confirmar, entrar um agendamento novo, o banco confere de novo: uma folga ou um fechamento
  passa a ser recusado com o horário novo na lista; uma desativação segue aceita e o horário
  novo entra na lista da agenda.
- **Fuso:** datas de folga, fechamento e regra seguem o fuso do salão; um salão em outro fuso
  (fora do Paraná) mostra o fuso dele escrito; o computador da dona nunca decide.
- **Duas pessoas editando ao mesmo tempo** (a dona em dois computadores, ou a dona e a
  profissional no perfil dela): vale a última gravação (spec 004); a tela que voltou a
  carregar mostra o valor salvo.
- **Limite do plano disputado:** duas abas da dona ativando ao mesmo tempo com uma vaga só:
  uma é aceita e a outra recusada com o aviso do plano.
- **Plano diminuído pelo admin** com mais ativas que o limite novo: ninguém é desativado;
  a tela da equipe mostra "4 de 3 ativas no plano Flor" e só deixa ativar abaixo do limite.
- **Serviço sem foto, profissional sem foto, salão sem logo:** o Negócios mostra a imagem do
  nicho, as iniciais e as iniciais do salão, como a cliente verá.
- **Jornada vazia num dia:** a profissional não atende naquele dia; se ninguém que faz um
  serviço atende em dia nenhum, a lista de serviços avisa "Sem horário para agendar".
- **Última dona tentando se desativar como profissional:** permitido (o registro de
  profissional não é o vínculo de dona); ela continua dona.
- **Salão em rascunho ou em análise:** pode editar tudo; nada é público até a aprovação
  (spec 001); o passo a passo de entrada é da spec 010.
- **Atraso na assinatura** (NEG-07): o bloqueio do painel é da spec de assinatura; até ela,
  nada desta spec muda por atraso.
- **Profissional que exclui a conta** (spec 003): o registro perde a ligação e continua na
  equipe, sem login; a dona vê "sem acesso" e pode desativá-lo.
- **Texto real mais longo que o desenho** (nome de serviço com 60 caracteres, apresentação
  com 300): as listas quebram em duas linhas ou cortam com "…" e mostram tudo no detalhe.

## Requirements *(mandatory)*

### Functional Requirements

**Princípios desta spec**

- **FR-001**: Toda mudança feita pelo Horélia Negócios DEVE passar pelas mesmas regras do
  banco que a spec 004 e a spec 005 definiram (o que é aceito, o que é recusado, quem pode),
  sem regra própria do app. O app só antecipa a recusa para ajudar a dona; quem decide é o
  banco (constitution, princípio II).
- **FR-002**: Nenhuma mudança desta spec DEVE mudar sozinha um horário já marcado: serviço,
  preço, duração, profissional e regras do horário ficam como foram marcados (spec 005,
  FR-057). O que acontece com horário marcado segue a Q5 e a Q6 da spec 005.
- **FR-003**: Toda mudança que atinge horários marcados, folgas ou bloqueios futuros, jornadas
  ou o que a cliente vê DEVE mostrar à dona, antes de confirmar, o que será atingido, com
  números e nomes (ver FR-012, FR-020, FR-027, FR-031 e FR-036). O resumo é calculado pelo
  banco no momento, e a confirmação confere de novo (regra 17).
- **FR-004**: Cada mudança DEVE valer para a cliente assim que é salva, sem etapa de
  "publicar alterações" (escolha 4 do dono), e aparecer no app da cliente na
  próxima abertura da tela, no máximo 60 segundos depois (spec 004, FR-048).

**Papéis** (US-096)

- **FR-005**: Só a dona DEVE criar, editar, pausar, excluir e ordenar serviços; adicionar,
  editar, desativar, reativar e ordenar profissionais; marcar quem faz o quê; mudar o
  horário do salão, as jornadas, os fechamentos e os feriados; mudar as regras de
  agendamento; e mudar a identidade, o perfil público e as fotos do salão (spec 001, FR-014;
  spec 004, FR-021) (escolha 1 do dono).
- **FR-006**: A gerência e recepção DEVE ver tudo desta spec só para consulta e DEVE poder
  lançar e cancelar folgas e ausências de qualquer profissional do salão (spec 004, FR-021).
  O bloqueio de horário na agenda segue a spec 005.
- **FR-007**: A profissional com login (depois da spec 010) DEVE ver os serviços que faz e a
  própria jornada só para consulta, editar o próprio perfil público (foto, especialidades,
  apresentação, portfólio) e lançar e cancelar as próprias folgas (spec 004, FR-021).
- **FR-008**: O Negócios DEVE esconder as ações que o papel da pessoa não permite, em vez de
  mostrá-las desligadas sem explicação; o banco DEVE recusar a ação mesmo se ela chegar por
  outro caminho.

**Serviços** (US-090)

- **FR-009**: A dona DEVE ver os serviços do salão por categoria (nicho), na ordem que a
  cliente vê, com a situação de cada um (ativo, pausado, tirado do ar pela Horélia) e os
  avisos "Ninguém faz este serviço" e "Sem horário para agendar" quando valem.
- **FR-010**: A dona DEVE poder criar e editar um serviço com tudo o que a spec 004 permite
  (FR-004 a FR-008: nicho, tipo, nome, modo de preço, preço, duração, opções, adicionais,
  descrição, "Antes de vir", foto, intervalo de limpeza, ciclo de manutenção) e marcar, no
  mesmo formulário, quem faz o serviço.
- **FR-011**: Preço e duração DEVEM continuar iguais para qualquer profissional que faça o
  serviço (spec 004, Q3 e FR-009) (escolha 2 do dono).
- **FR-012**: Ao mudar preço ou duração de um serviço, de uma opção ou de um adicional com
  horários marcados à frente, a dona DEVE ver quantos são e que eles seguem com o valor de
  quando foram marcados. Ao pausar ou excluir um serviço com horários à frente, DEVE ver a
  lista deles (dia, hora, cliente, profissional) e que continuam valendo.
- **FR-013**: Depois de pausar ou excluir, os horários atingidos DEVEM aparecer na agenda
  marcados como "serviço indisponível" (spec 005, FR-058), e a dona DEVE poder, de cada um,
  manter ou cancelar com aviso à cliente pelo cancelamento do salão que já existe.
- **FR-014**: A dona DEVE poder pausar, reativar e excluir serviços e ordenar categorias e
  serviços, com uma forma de mudar a ordem que funcione também pelo teclado e pelo leitor de
  tela (não só arrastando).
- **FR-015**: Um serviço tirado do ar pela Horélia DEVE mostrar o motivo à dona e NÃO DEVE
  poder ser reativado por ela (spec 004, FR-036).

**Equipe** (US-091)

- **FR-016**: A dona DEVE poder adicionar uma profissional sem login, com nome de exibição,
  foto, especialidade curta e longa e apresentação (spec 004, FR-013), e marcar os serviços
  que ela faz. Dar acesso ao Negócios a essa profissional (convite e ligação com a conta) é
  da spec 010.
- **FR-017**: A dona que também atende DEVE poder criar o próprio registro de profissional,
  ligado à conta dela, numa ação só ("Eu também atendo") (spec 004, FR-015).
- **FR-018**: A tela da equipe DEVE mostrar quantas profissionais estão ativas e o limite do
  plano ("3 de 3 ativas no plano Flor"). Adicionar ou reativar além do limite DEVE ser
  recusado pelo banco com o código que o app traduz, nomeando o plano seguinte e o contato da
  Horélia para mudar de plano; nada do que existe muda (`planos.md`; spec 004, FR-018).
- **FR-019**: Mudar o plano para um limite menor NUNCA DEVE desativar ninguém (spec 004,
  FR-018); a tela mostra "4 de 3" e só deixa ativar abaixo do limite.
- **FR-020**: Antes de desativar uma profissional, a dona DEVE ver: os horários marcados à
  frente com ela, que continuam valendo e ficam marcados na agenda para decidir (spec 005,
  Q5); as folgas e os bloqueios futuros dela, que deixam de valer e não voltam com a
  reativação (decisão do dono de 02/12/2026); os serviços que ninguém mais fará e que somem
  para a cliente; e que o registro fica guardado.
- **FR-021**: Num registro desativado, NÃO DEVE ser aceita folga, ausência nem bloqueio novo
  (decisão do dono de 02/12/2026).
- **FR-022**: Reativar DEVE devolver a profissional com a jornada, os serviços e o perfil que
  ela tinha, sem as folgas e os bloqueios que deixaram de valer, dentro do limite do plano.
- **FR-023**: Desmarcar um serviço de uma profissional com horários marcados com ela nesse
  serviço DEVE mostrar esses horários antes de confirmar; depois, eles seguem valendo e
  aparecem marcados na agenda, como na desativação (mesma regra da spec 005, Q5, para
  profissional desativada).
- **FR-024**: A dona DEVE poder ordenar a equipe; o app da cliente mostra nessa ordem.

**Horário do salão e jornadas** (US-092)

- **FR-025**: A dona DEVE poder mudar o horário do salão por dia da semana, com uma ou mais
  faixas ou o dia fechado, nas regras da spec 004 (FR-023), sempre no fuso do salão, escrito
  na tela.
- **FR-026**: A dona DEVE poder mudar a jornada de cada profissional por dia da semana,
  dentro do horário do salão (spec 004, FR-024), com uma ação "igual ao horário do salão".
- **FR-027**: Ao diminuir o horário do salão num dia em que jornadas ficariam de fora, a dona
  DEVE ver quais jornadas mudam e quantos horários marcados ficam fora da jornada; ao
  confirmar, o horário do salão e as jornadas atingidas DEVEM mudar juntos, cortadas para
  caber, numa gravação só (escolha 3 do dono). Os horários marcados que
  ficam fora seguem valendo e aparecem como "fora da jornada" (spec 005, FR-058).
- **FR-028**: A dona DEVE poder lançar e remover fechamentos do salão (recesso, feriado
  municipal) e escolher abrir ou fechar em cada feriado nacional (spec 004, FR-025 e FR-026).
  Fechamento sobre horário marcado DEVE ser recusado com a lista do que atrapalha (spec 005,
  Q5).

**Folgas e ausências** (US-093)

- **FR-029**: Quem pode (FR-006 e FR-007) DEVE poder lançar folga, férias, bloqueio do dia ou
  outra ausência de uma profissional ativa, com início e fim (dia inteiro ou horas) e motivo
  interno opcional (spec 004, FR-027), e cancelar uma ausência futura.
- **FR-030**: Ausência sobre horário marcado DEVE ser recusada com a lista dos horários que
  atrapalham (spec 005, Q5). Cancelar uma ausência que já começou DEVE encerrar só o restante
  dela.
- **FR-031**: Ausências e motivos NUNCA DEVEM aparecer para cliente ou visitante (spec 004,
  FR-052); para elas, a ausência só existe como horário ocupado.

**Regras de agendamento** (US-094)

- **FR-032**: A dona DEVE poder mudar as regras de agendamento do salão (spec 005, FR-001):
  antecedência mínima (0 a 24 horas), horizonte (1 a 365 dias), passo dos horários (5 a 120
  minutos), prazo para cancelar e remarcar livremente (0 a 168 horas), tolerância de atraso
  (0 a 120 minutos), horários futuros por cliente (1 a 20) e "sem preferência" ligado ou não,
  com os limites que o banco já aplica.
- **FR-033**: Cada regra DEVE ter, na tela, uma frase do que ela faz para a cliente ("A
  cliente pode cancelar sem problema até 24 horas antes") e o padrão da Horélia, com a opção
  de voltar ao padrão.
- **FR-034**: Uma regra mudada DEVE valer só para agendamentos novos, e a tela DEVE dizer isso
  antes de salvar (spec 005, FR-002). A mudança DEVE ficar no histórico do salão com quem
  mudou, o antes e o depois.

**Identidade, perfil público e fotos** (US-095)

- **FR-035**: A dona DEVE poder mudar logo, capa, cor, frase e iniciais do salão, a
  descrição, o Instagram, as comodidades e as formas de pagamento no salão, nas regras da
  spec 004 (FR-030 e FR-031) e da DS-02. A cor sem leitura DEVE ser escurecida pela tela até
  passar, com a prévia mostrada antes de salvar; o banco só aceita a cor que passa.
- **FR-036**: A tela da identidade DEVE ter a prévia do topo do perfil e do cartão do salão
  como a cliente verá, respeitando a DS-02 (a cor só em detalhes).
- **FR-037**: A dona DEVE poder enviar, descrever, ordenar e apagar as fotos da galeria, dos
  serviços, das profissionais e do portfólio, com os formatos, tamanhos e quantidades da spec
  004 (Q8d, FR-033), a descrição para leitor de tela e, no portfólio, o título, o rótulo e o
  serviço (FR-034). A profissional com login faz o mesmo com a própria foto e o próprio
  portfólio.
- **FR-038**: Toda foto enviada DEVE levar a declaração "Tenho autorização de quem aparece
  nesta foto"; sem ela, não é publicada (spec 004, FR-035; ADR-0028).
- **FR-039**: Identidade e fotos DEVEM aparecer para a cliente assim que salvas; a Horélia
  modera depois, tirando do ar com motivo (spec 004, Q8b e FR-036) (escolha 5 do dono). A
  foto tirada do ar DEVE aparecer para a dona marcada, com o motivo.

**Situações do salão** (US-096)

- **FR-040**: Em salão em rascunho, em análise ou aprovado, as telas desta spec DEVEM aceitar
  mudanças pelas regras acima. Em salão encerrado, DEVEM ser só leitura para todos (spec 001).
- **FR-041**: Em salão suspenso pela Horélia, a dona DEVE poder continuar editando, e nada
  DEVE aparecer para clientes e visitantes até a suspensão acabar (spec 001, spec 005 Q6)
  (escolha 7 do dono). A tela DEVE dizer que o salão está suspenso e que as
  mudanças só aparecem quando ele voltar.

**Dados de quem saiu da equipe** (US-098)

- **FR-042**: A dona DEVE poder apagar os dados pessoais de uma profissional **desativada**:
  foto, especialidades, apresentação e todas as fotos do portfólio, com os arquivos saindo do
  armazenamento em até 24 horas. O nome de exibição DEVE ficar só para os horários passados e
  o histórico. Não DEVE ser possível com o registro ativo (escolha 6 do dono).
- **FR-043**: Apagar os dados DEVE ficar no histórico do salão (quem, quando, qual registro),
  sem guardar o conteúdo apagado. A ação não pode ser desfeita, e a tela DEVE dizer isso antes
  de confirmar.
- **FR-044**: Quando a profissional tem conta na Horélia, a cópia dos dados dela (spec 003)
  DEVE incluir o perfil público que ela tem em cada salão, e a exclusão da conta segue a spec
  004 (FR-017: o registro perde a ligação e fica no salão). Conferir no plano se o que já
  existe cobre isso; se não, a cópia dos dados ganha esse item, com teste (`CLAUDE.md`
  seção 7, regra 12).

**Importação e edição pelo salão** (US-099)

- **FR-045**: A importação por planilha DEVE continuar só do admin (spec 004, FR-057 a
  FR-059). Num salão com alguma mudança feita pelo Negócios depois da última importação, uma
  importação nova DEVE ser recusada inteira, a menos que o admin confirme explicitamente que
  substitui o que o salão mudou; a substituição fica no histórico (escolha 8 do dono).
- **FR-046**: O resumo da importação DEVE contar, além do que a spec 004 conta, as folgas e os
  bloqueios futuros que deixaram de valer pelas profissionais desativadas na importação
  (decisão do dono de 02/12/2026).

**Isolamento, histórico e privacidade** (US-096)

- **FR-047**: Toda regra de acesso desta spec DEVE ser aplicada pelo banco e ter teste
  automatizado provando que um salão não lê nem escreve dados de outro, incluindo os resumos
  novos do FR-003 (constitution, princípio I). Os resumos NÃO DEVEM mostrar nada de outro
  salão, mesmo de uma profissional que atende nos dois (PER-03): de outro salão, só "ocupado".
- **FR-048**: DEVEM ficar no histórico do salão, com autor, data, antes e depois: ativar,
  desativar e reativar profissional, apagar dados de quem saiu, mudar regra de agendamento,
  ajustar jornadas pelo horário do salão e a importação que substituiu edições do salão. As
  edições comuns do catálogo (nome, preço, foto) seguem fora do histórico no MVP (spec 004,
  FR-056).
- **FR-049**: Os resumos que mostram horários marcados à dona DEVEM mostrar da cliente só o
  que o salão já vê na agenda (spec 005, Q7), e nada DEVE ir para logs nem para os serviços de
  erro e de análise de uso (ADR-0023).

**Telas, estados e acessibilidade**

- **FR-050**: Toda tela desta spec DEVE ter os estados de carregando, vazio (salão sem
  serviço, sem profissional, sem foto), sem internet e erro, com os textos no arquivo de tradução e os avisos
  do DS-06; sem internet e erro nunca aparecem como "não existe".
- **FR-051**: As telas DEVEM funcionar na web do Negócios no computador e no celular
  (ADR-0013), com teclado (ordem de foco, foco visível, atalhos que não dependem do mouse),
  leitor de tela (rótulos em campos, botões e fotos), zoom do navegador até 200% sem perder
  conteúdo, área de toque de 48 × 48 e contraste AA (constitution, princípio VI). A cor do
  salão DEVE vir sempre com o código escrito, nunca só a amostra.
- **FR-052**: As telas DEVEM abrir pelo endereço do navegador e se virar sozinhas (regra 15);
  recarregar ou fechar a aba com um formulário mudado DEVE avisar antes de perder o que foi
  digitado.
- **FR-053**: Os casos do `WORKFLOW.md` 4.5 DEVEM ter teste em cada tela que os tem; a
  entrega lista os que não se aplicam ("Disputa de horário" vale para os resumos do FR-003;
  "Convidada e conta" vira "sessão vencida").
- **FR-054**: As telas desta spec DEVEM ter pranchas aprovadas pelo dono antes do código, no
  padrão das NGW-01 a NGW-05.

### Key Entities *(include if feature involves data)*

Nenhuma entidade nova de catálogo: todas são as da spec 004 (serviço, opção, adicional,
profissional, quem faz o quê, horário do salão, jornada, fechamento, feriado, ausência,
perfil público, foto, declaração, plano do salão) e da spec 005 (regras da agenda, bloco de
agenda). Esta spec acrescenta:

- **Resumo do que uma mudança atinge**: calculado na hora, nunca guardado: horários marcados
  atingidos (dia, hora, cliente como o salão já vê, profissional, serviço), folgas e bloqueios
  que deixam de valer, jornadas que mudam, serviços que a cliente deixa de ver.
- **Marca de edição pelo salão**: quando o salão mudou algo pelo Negócios pela última vez,
  comparada com a última importação (escolha 8).
- **Registro de dados apagados**: no histórico do salão, qual registro teve os dados pessoais
  apagados, por quem e quando, sem o conteúdo (escolha 6).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Num roteiro com três donas de salões do beta, cada uma muda um preço, cria um
  serviço, desativa uma profissional e muda um horário sozinha, sem ajuda, em até 10 minutos
  no total. (US-090 a US-092)
- **SC-002**: Depois de a primeira dona usar o Negócios, nenhum pedido de mudança de preço,
  serviço, equipe ou horário chega ao admin para importar de novo por 30 dias, salvo
  importação de salão novo. (US-090 a US-095, US-099)
- **SC-003**: Em 100% dos testes automatizados, nenhuma pessoa de um salão lê ou muda
  serviços, equipe, horários, ausências, regras, fotos ou resumos de outro, e nenhum papel
  faz o que o FR-005 a FR-007 não permitem. (US-096)
- **SC-004**: Em 100% dos testes, nenhum horário marcado muda de serviço, preço, duração,
  profissional ou regra por causa de uma mudança desta spec. (US-097)
- **SC-005**: Em 100% das mudanças que atingem horários marcados, folgas ou jornadas, a dona
  vê o resumo antes de confirmar, e o número mostrado bate com o efeito depois de
  confirmar. (US-090 a US-093)
- **SC-006**: Uma mudança salva aparece no app da cliente na próxima abertura da tela, no
  máximo 60 segundos depois, em 95% das medições. (US-097)
- **SC-007**: 100% das tentativas de passar do limite do plano são recusadas, e nenhuma
  profissional é desativada por mudança de plano. (US-091)
- **SC-008**: 100% das telas desta spec passam na revisão de acessibilidade (teclado, leitor de
  tela, zoom de 200%, contraste AA, toque de 48) e têm teste de carregando, vazio, sem internet
  e erro. (todas)
- **SC-009**: Depois de apagar os dados de quem saiu, 100% das fotos dela deixam de abrir em até
  24 horas e nenhum texto apagado sobra no banco ou no histórico. (US-098)
- **SC-010**: Nenhuma importação grava por cima de edição do salão sem a confirmação do admin,
  em 100% dos testes. (US-099)

## Assumptions

- **Negócios na web** (ADR-0013): as telas desta spec são da web do Horélia Negócios, no
  computador e no celular; Android e iOS do Negócios vêm depois do beta.
- **Acesso da equipe**: no beta, quem entra no Negócios é a dona (e, depois da spec 010, a
  gerência e as profissionais convidadas). As histórias com profissional de login dependem da
  010; as regras dela já valem no banco.
- **Mudar de plano**: no beta, o admin muda o plano à mão (NEG-06); o aviso de limite leva ao
  contato da Horélia. A troca pelo próprio salão é da spec de assinatura.
- **Textos, medidas e limites**: os da spec 004 (Assumptions) e da spec 005 (Q8 e os limites
  das regras no FR-032), sem mudança.
- **Horários atingidos** contam só os futuros e ainda válidos (marcados e confirmados), como a
  agenda da spec 005 os mostra.
- **Lista de espera**: abrir horário (folga cancelada, jornada aumentada, horário do salão
  ampliado) avisa a lista de espera pela regra da spec 005, sem nada novo aqui.
- **Desfazer**: não há "desfazer" das mudanças de catálogo além de editar de novo; pausar é a
  forma segura de tirar um serviço do ar sem perdê-lo.
- **Prancha antes do código**: as telas novas (serviços, formulário de serviço, equipe,
  formulário da profissional, horários, folgas, regras, identidade, fotos) são desenhadas e
  aprovadas antes do plano chegar ao app (FR-054).
- **Aviso à cliente**: esta spec não cria aviso novo; a cliente só é avisada quando o salão
  cancela um horário dela (spec 005 e spec 006).

## Fora do escopo

- **Salão agenda para a cliente e ficha da cliente**: spec 008.
- **Entrada de salão novo, passo a passo e envio para análise**: spec 010.
- **Convites, papéis e acesso da equipe ao Negócios** (inclusive ligar a profissional à conta
  dela): spec 010.
- **Publicação do Negócios na web** (endereço, HTTPS, instalação na tela inicial): spec 010.
- **Dados cadastrais do salão** (nome, endereço, documento, contato, endereço na web): spec 010.
- **Comanda e caixa**: spec própria da Fase 4.
- **WhatsApp** (confirmação e lembretes): spec própria (EP-07).
- **Assinatura e pagamento do salão**, troca de plano pelo salão e bloqueio por atraso: spec
  de assinatura.
- **Painel do admin**: o admin segue com a ferramenta de importação e de moderação (spec 004).
- **Preço e duração por profissional** (escolha 2), escala de semana A e B, abertura extra num
  dia só e regras diferentes por profissional (specs 004 e 005).
- **Remarcar pelo salão** os horários atingidos: fica com a spec que trouxer a remarcação pelo
  salão (provavelmente a 008); aqui, a dona mantém ou cancela.

## O que o dono providencia fora do código

1. **Respostas às 8 escolhas** de `checklists/escolhas-do-dono.md`: respondidas em
   02/12/2026, como recomendado.
2. **"Pode enviar" da frente F30**: dado em 02/12/2026; as migrations `20261202130000` e
   `20261202130100` estão na nuvem.
3. **Aprovação das pranchas** das telas novas do Negócios (FR-054).
4. **Três donas do beta** para o roteiro do SC-001.

## Dependências

- **Spec 004** (regras do catálogo, equipe, horários, fotos e importação) e **spec 005**
  (regras da agenda, Q5, Q6), já no banco.
- **Frente F30** (na nuvem desde 02/12/2026): desativar apaga as folgas e os bloqueios
  futuros e recusa novos num cadastro desativado.
- **Spec 010**: acesso da gerência e das profissionais ao Negócios; até lá, só a dona usa
  estas telas.
- **Spec 008**: se trouxer a remarcação pelo salão, a lista de horários atingidos ganha
  "remarcar" ao lado de "manter" e "cancelar". **Atualização (03/12/2026):** a 008 trouxe a
  remarcação pelo salão. A lista ganha "Remarcar", que leva à tela de remarcar da 008
  (NGW-26); é tarefa da 008 (T086), feita depois que as duas specs estiverem na `main`. A 009
  não cria uma remarcação própria.
- **Spec de assinatura**: troca de plano pelo salão e bloqueio por atraso.
