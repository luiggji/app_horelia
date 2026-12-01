# Feature Specification: Favoritos e avaliações de verdade

**Feature Branch**: `007-favoritos-e-avaliacoes` (sem branch do Spec Kit: trunk-based, `CLAUDE.md` seção 10)

**Created**: 01/12/2026

**Status**: Rascunho para o dono. A spec está escrita com a recomendação de cada pergunta
aberta (no fim, em [Perguntas para o dono](#perguntas-para-o-dono)); o dono responde "como
recomendado" ou troca a opção antes do `/speckit-plan`.

**Input**: User description: "Spec 007: favoritos e avaliações (EP-08). Favoritar de verdade,
guardado na conta e igual em todos os aparelhos. Avaliar só depois de um atendimento
concluído, com nota do lugar, destaques (chips), texto e fotos opcionais, e resposta do
salão. Sem estrela por profissional e sem selo de verificado. Foto de rosto só com a
declaração de autorização. Convidada é convidada a entrar e volta à mesma tela. Pedido de
avaliação na loja só depois de um atendimento concluído com nota 4 ou 5, no máximo a cada
3 meses. A cor do salão só em detalhes."

**Épico**: EP-08 Favoritos e avaliações · **Feature**: FT-07 Favoritos e avaliações

**Fontes**: `CLAUDE.md` (seções 1, 6 com as regras de fluxo 13 a 17, 7 com a regra 12, 8, 9,
13 e 15), constitution (princípios I, II, III, IV, VI, VII e IX), ADR-0018 (toque de 48),
ADR-0019 (erros), ADR-0023 (medição sem dado pessoal), ADR-0027 (exclusão por
anonimização), ADR-0028 (fotos e autorização), ADR-0030 (avisos), `docs/ROADMAP.md` (EP-08 e
"Próximas specs", item 2), `docs/product/decisions.md` ("Dados depois da exclusão",
"Identidade do salão", "Pedir avaliação na loja", "Perfil da profissional"),
`docs/design/padroes-ux.md` (6.1, 6.3 e 6.4), `docs/research/appbarber/06-rea-para-horelia.md`
(backlog do EP-08 e "Só da Horélia", item 6), specs 002 (contratos `FavoritesRepository`,
`PlaceRepository.getReviews` e `AppointmentsRepository.review`; entidades `Review`,
`PlaceReviews`, `FavoriteChange`), 003 (Q3a, FR-019, FR-031 e FR-034), 004 (FR-033 a FR-037,
Q8, Q10c e Q10d, "O que muda nas interfaces"), 005 (Q4 e US-050) e 006 (estrutura e tom),
telas V2 CLI-10, CLI-12, CLI-16, CLI-20, CLI-24 (com e sem avaliações), CLI-40 (Anteriores,
"Avaliar" e "Você avaliou"), CLI-44, CLI-50 (com e sem favoritos), CLI-51 ("Como foi?") e
CLI-64.

## Contexto

Hoje o coração e o "Avaliar" existem nas telas, mas não guardam nada de verdade:

- **Favoritos:** o coração funciona só na memória do aparelho. A aba Favoritos já lê os
  salões reais do catálogo (spec 004), mas a escolha some ao fechar o app e não passa de um
  celular para outro.
- **Avaliações:** o salão concluído já existe (spec 005, US-050): o salão marca "concluído"
  ou o sistema conclui sozinho no fim do dia seguinte. O agendamento tem `rating` vazio
  esperando esta spec, e o botão "Avaliar" responde "Em breve". A aba Avaliações de todo
  salão real mostra o estado vazio (CLI-24 vazio), e a ordem "Melhor avaliados" funciona como
  "Mais perto" (spec 004, Q10d).

A pesquisa do AppBarber mostrou dois problemas que a Horélia não quer repetir: a tela de
avaliar abre sem atendimento, e quase todo lugar tem nota 5,0, o que não diz nada à
cliente (REA, backlog do EP-08). A resposta da Horélia é: só avalia quem foi atendida, a
avaliação diz **o que** foi bom (os destaques) e o salão pode responder.

Esta spec acrescenta:

1. **Favoritos guardados na conta**, iguais em todos os aparelhos e nas três telas que
   mostram o coração (Início, Descobrir e perfil do lugar) e na aba Favoritos.
2. **Avaliar um atendimento concluído** (CLI-44): nota do lugar de 1 a 5, destaques, texto e
   fotos opcionais. "Você avaliou" com a nota em Anteriores (CLI-40).
3. **As avaliações no perfil do lugar** (CLI-24): nota média, número de avaliações, as
   barras de 5 a 1, filtros e a lista, com a resposta do salão.
4. **A nota nos cartões e na busca**: o cartão de lugar mostra a nota e o número; o filtro
   de nota mínima e a ordem "Melhor avaliados" passam a valer; a relevância ganha o termo
   da nota (spec 004, Q10c).
5. **A resposta do salão** pelo Horélia Negócios, e o pedido de análise de uma avaliação
   que fere as regras.
6. **O pedido de avaliação na loja** (Google Play), depois de uma boa avaliação no app.

### Divisa com as specs 004, 005 e 006

| A spec | cuida de | Esta spec cuida de |
|---|---|---|
| 004 (catálogo e equipe) | o perfil do lugar, os cartões, a busca e os pesos da relevância; as regras de foto (formato, tamanho, autorização, tirar do ar) | ligar `isFavorite`, `rating` e `reviewCount`; a nota entrar nos pesos e no filtro; as fotos da avaliação seguirem as mesmas regras |
| 005 (agenda e agendamento) | a situação "concluído" e a correção para "faltou" em 7 dias; o histórico do agendamento; a fila de avisos | quem pode avaliar e quando; o que acontece com a avaliação quando o salão corrige para "faltou"; o aviso "Como foi?" |
| 006 (push e preferências) | o push no Android e as chaves da CLI-62 | se o aviso "Como foi?" vai também para o celular, e a chave dele (pergunta 1) |

## User Scenarios & Testing *(mandatory)*

As histórias valem para o app da cliente (telas da spec 002, sem redesenho) e, na resposta
do salão, para o Horélia Negócios na web (tela nova, sem prancha ainda: ver [O que o dono
configura fora do código](#o-que-o-dono-configura-fora-do-código)). Cada uma é provada pelos
testes do banco, de ViewModel, de tela e de fluxo da `WORKFLOW.md` (4.5) que se aplicam.

Os exemplos usam o Studio Bela Flor (fuso `America/Sao_Paulo`), a Lívia, cliente com conta,
e a Marta, dona do Studio Bela Flor.

### User Story 1 - Guardar um lugar nos favoritos (Priority: P1) · US-070

A Lívia toca no coração do Studio Bela Flor no Descobrir. O lugar aparece na aba Favoritos,
com a nota e o próximo horário, e continua lá no dia seguinte e no tablet dela.

**Why this priority**: a aba Favoritos é uma das cinco abas fixas do app, e hoje ela perde
tudo ao fechar. Guardar o lugar é o caminho mais curto para a cliente voltar e agendar de
novo, que é a meta de agendamentos do beta.

**Independent Test**: com uma conta, favoritar dois lugares em telas diferentes, fechar e
abrir o app, entrar noutro aparelho com a mesma conta e conferir a aba e os corações;
desfavoritar um e conferir as três telas.

**Acceptance Scenarios**:

1. **Dado** a Lívia logada no Descobrir, **Quando** ela toca no coração vazio do Studio Bela
   Flor, **Então** o coração enche na hora, o lugar entra na aba Favoritos e a escolha fica
   guardada na conta dela.
2. **Dado** o lugar favoritado, **Quando** ela abre o Início, o mapa ou o perfil do lugar,
   **Então** o coração aparece cheio em todos, sem recarregar a tela.
3. **Dado** a aba Favoritos, **Então** cada lugar aparece com o cartão da busca (nome,
   nichos, nota e número de avaliações, distância e próximo horário), o mais recente
   primeiro, e o título diz quantos lugares são ("3 lugares").
4. **Dado** um coração cheio, **Quando** ela toca, **Então** o lugar sai dos favoritos, sem
   pergunta de confirmação; na aba Favoritos, o cartão some e aparece "Lugar tirado dos
   favoritos" com "Desfazer" por alguns segundos.
5. **Dado** a mesma conta noutro aparelho, **Quando** ela abre a aba Favoritos, **Então** vê
   os mesmos lugares.
6. **Dado** que ela toca duas vezes seguidas no coração, **Então** a escolha final é a do
   último toque, sem guardar duas vezes nem piscar.
7. **Dado** uma falha ao guardar (sem internet), **Então** o coração volta ao estado
   anterior e aparece o aviso de erro do DS-06.
8. **Dado** a aba Favoritos sem nenhum lugar, **Então** ela vê o estado vazio da CLI-50 com
   "Descobrir lugares"; carregando, o esqueleto de cartões; sem internet, o erro com "Tentar
   de novo".
9. **Dado** um lugar favoritado que foi suspenso ou encerrado, **Então** ele não aparece na
   aba nem nas outras telas; se o salão suspenso voltar, o lugar volta para a aba.

---

### User Story 2 - Convidada que quer favoritar ou avaliar (Priority: P1) · US-071

Uma convidada toca no coração. O app convida a entrar e, depois de entrar, ela volta à mesma
tela com o lugar já favoritado.

**Why this priority**: navegar sem conta é regra do produto (`CLAUDE.md`, seção 8), e a
conta só é pedida para agendar, favoritar e avaliar. Perder o toque depois do login é o
tipo de atrito que faz a cliente desistir.

**Independent Test**: como convidada, tocar no coração de um lugar, entrar com código por
e-mail e conferir que volta à mesma tela, com o coração cheio e sem telas de login na pilha.

**Acceptance Scenarios**:

1. **Dado** uma convidada no perfil do Studio Bela Flor, **Quando** ela toca no coração,
   **Então** vê o convite para entrar (spec 003), e nada é guardado ainda.
2. **Dado** o convite, **Quando** ela entra (ou cria a conta e completa o cadastro),
   **Então** volta ao perfil do lugar, o coração aparece cheio e o lugar está nos favoritos
   dela; voltar a partir dali não passa pelas telas de login (regra 16).
3. **Dado** o convite, **Quando** ela fecha sem entrar, **Então** volta à mesma tela com o
   coração vazio.
4. **Dado** uma convidada que abre a aba Favoritos, **Então** vê o convite para entrar no
   lugar da lista e, depois de entrar, a aba recarrega com os favoritos da conta.
5. **Dado** a tela de avaliar aberta por link por uma convidada, **Então** ela vê o convite
   para entrar e, depois de entrar, a tela confere se aquele atendimento é dela (US-072,
   cenários 7 e 8).
6. **Dado** uma conta que ainda não completou o cadastro, **Quando** ela tenta favoritar ou
   avaliar, **Então** é levada a completar o cadastro antes (spec 003, FR-019) e depois
   volta à tela de origem.

---

### User Story 3 - Avaliar um atendimento concluído (Priority: P1) · US-072

Depois da manicure, a Lívia abre Anteriores, toca em "Avaliar", escolhe 5 estrelas, marca
"Resultado" e "Pontualidade", escreve uma frase e envia. O cartão passa a mostrar "Você
avaliou" com a nota.

**Why this priority**: é o coração da spec. A avaliação de quem foi atendida é o que dá
confiança à cliente nova e o que mostra ao salão o que está dando certo.

**Independent Test**: com o relógio de teste, concluir um atendimento pelo salão, avaliar
com e sem texto e fotos, e conferir a nota no perfil; tentar avaliar um atendimento futuro,
cancelado, com falta e de outra cliente, e conferir cada recusa.

**Acceptance Scenarios**:

1. **Dado** um atendimento concluído da Lívia no Studio Bela Flor, **Quando** ela abre
   Anteriores, **Então** o cartão mostra "Avaliar"; **Quando** ela toca, **Então** abre a
   CLI-44 com o logo, o nome do salão e os serviços daquele atendimento.
2. **Dado** a CLI-44, **Quando** ela escolhe a nota, **Então** aparece a palavra da nota
   (por exemplo, "Adorei" no 5), e "Enviar avaliação" fica ativo; sem nota, o botão fica
   desligado.
3. **Dado** a nota escolhida, **Então** os destaques ("Atendimento", "Pontualidade",
   "Resultado", "Ambiente", "Preço justo"), o texto e as fotos são opcionais, e ela pode
   marcar quantos destaques quiser.
4. **Dado** que ela envia, **Então** a avaliação é publicada (pergunta 3), o cartão em
   Anteriores mostra "Você avaliou" com a nota, a nota do salão é recalculada e a avaliação
   aparece no topo da aba Avaliações do salão.
5. **Dado** "Enviar avaliação" em andamento, **Então** o botão mostra o anel de
   carregamento, voltar (botão e gesto) não fecha a tela, as estrelas, os destaques, o texto
   e as fotos ficam travados, e um toque duplo envia uma vez só (regra 13).
6. **Dado** uma falha no envio, **Então** a nota, os destaques, o texto e as fotos continuam
   na tela para tentar de novo, com o aviso de erro do DS-06.
7. **Dado** um atendimento futuro, cancelado, marcado como "faltou" ou ainda "a confirmar
   pelo salão", **Então** o cartão não mostra "Avaliar"; aberto por link, a tela mostra um
   estado claro ("Você poderá avaliar depois do atendimento") e uma saída para Anteriores.
8. **Dado** o link de avaliar de um atendimento de outra pessoa ou que não existe, **Então**
   a tela mostra "Não encontramos este atendimento" com saída para Agendamentos, sem mostrar
   nada dele (regra 15).
9. **Dado** um atendimento já avaliado, **Quando** o link de avaliar é aberto, **Então** a
   tela mostra a avaliação dela, com "Apagar avaliação" (pergunta 2).
10. **Dado** que a Lívia já avaliou o Studio Bela Flor em outubro, **Quando** ela avalia a
    visita de dezembro, **Então** a avaliação nova substitui a de outubro na lista e na nota
    (pergunta 2).
11. **Dado** um atendimento concluído há mais de 30 dias (pergunta 1),
    **Então** o cartão não mostra mais "Avaliar", e o link mostra "O prazo para avaliar este
    atendimento terminou".
12. **Dado** que o salão corrige o atendimento para "faltou" dentro dos 7 dias (spec 005,
    US-050), **Então** a avaliação daquele atendimento sai do ar e da nota, e o cartão dela
    passa a mostrar "Não compareceu", sem "Você avaliou".
13. **Dado** um atendimento com vários serviços e profissionais, **Então** é uma avaliação
    só, do lugar, e a lista mostra os nomes dos serviços (sem estrela por profissional,
    `CLAUDE.md` seção 8).
14. **Dado** um salão suspenso depois do atendimento, **Então** ela ainda pode avaliar
    dentro do prazo, e a avaliação aparece quando o salão voltar; num salão encerrado,
    "Avaliar" some.

---

### User Story 4 - Pôr fotos na avaliação (Priority: P2) · US-073

A Lívia põe duas fotos das unhas na avaliação. Antes de enviar, ela marca "Tenho autorização
de quem aparece nestas fotos".

**Why this priority**: foto do resultado é o que mais ajuda outra cliente a escolher (o
filtro "Com fotos" já está na CLI-24). Mas a avaliação já cumpre o papel sem foto.

**Independent Test**: enviar uma avaliação com uma foto e com três, sem e com a declaração,
com um arquivo grande demais e num formato recusado; conferir as fotos no perfil e o filtro
"Com fotos".

**Acceptance Scenarios**:

1. **Dado** a CLI-44, **Quando** ela toca em "Adicionar foto", **Então** pode escolher da
   galeria ou tirar com a câmera, até 3 fotos, e cada foto aparece com um botão para tirar.
2. **Dado** pelo menos uma foto, **Então** aparece a declaração "Tenho autorização de quem
   aparece nestas fotos", desmarcada; sem marcar, "Enviar avaliação" fica desligado e a tela
   diz por quê.
3. **Dado** a declaração marcada e a avaliação enviada, **Então** a declaração fica guardada
   com quem declarou e quando, como nas fotos do salão (spec 004, FR-035).
4. **Dado** um arquivo maior que o limite ou num formato recusado (spec 004, Q8d), **Então**
   a foto não entra, e a tela diz o motivo em linguagem simples.
5. **Dado** a avaliação publicada com fotos, **Então** as fotos aparecem na lista da aba
   Avaliações, abrem em tela cheia com descrição para leitor de tela ("Foto 1 de 2 da
   avaliação de Lívia"), e a avaliação aparece no filtro "Com fotos".
6. **Dado** uma foto que demora a subir, **Então** cada foto mostra o carregamento, e a
   avaliação só é publicada quando todas as fotos subiram; se uma falhar, ela pode tentar de
   novo ou tirar aquela foto, sem perder o resto.
7. **Dado** a permissão de câmera ou de fotos negada, **Então** a tela explica onde liberar
   e a avaliação continua possível sem foto.

---

### User Story 5 - Ver as avaliações de um lugar (Priority: P1) · US-074

Antes de agendar no Studio Bela Flor, uma cliente nova abre a aba Avaliações e vê a nota
4,9, as 128 avaliações, as barras de 5 a 1, as avaliações mais novas e as respostas do
salão.

**Why this priority**: sem isso, a avaliação não serve a ninguém. É o que a cliente nova
consulta antes de escolher um lugar que não conhece.

**Independent Test**: com avaliações de exemplo, abrir a aba como convidada e com conta,
usar cada filtro, rolar até o fim da lista e conferir os cartões, o mapa e a busca com
"Melhor avaliados" e nota mínima.

**Acceptance Scenarios**:

1. **Dado** um lugar com avaliações, **Quando** qualquer pessoa (inclusive convidada) abre a
   aba Avaliações, **Então** vê a nota média com uma casa decimal, o número de avaliações,
   as barras de 5 a 1 e a lista, da mais nova para a mais antiga.
2. **Dado** a lista, **Então** cada avaliação mostra as iniciais e o nome da autora
   (pergunta 4), a data, os serviços, a nota, os destaques marcados, o texto, as fotos e,
   quando houver, a "Resposta do Studio Bela Flor" com a borda na cor do salão; nenhuma
   avaliação mostra estrela por profissional nem selo de verificado.
3. **Dado** os filtros "Todas", "Com fotos" e os nichos do salão (por exemplo, "Cabelo" e
   "Unhas"), **Quando** ela escolhe um, **Então** a lista mostra só as avaliações daquele
   filtro; um filtro sem resultado mostra uma frase curta com "Ver todas".
4. **Dado** uma lista longa, **Quando** ela rola até o fim, **Então** as próximas avaliações
   carregam aos poucos, com o esqueleto de linhas.
5. **Dado** um lugar sem avaliações, **Então** a aba mostra o estado vazio da CLI-24 ("Ainda
   sem avaliações… Só avalia quem já foi atendida aqui"); **Dado** um lugar com poucas
   avaliações (menos de 3, pergunta 5), **Então** a lista aparece, mas a nota média e os
   destaques ainda não.
6. **Dado** os cartões de lugar no Início, no Descobrir, no mapa e nos Favoritos, **Então**
   eles mostram a nota e o número ("4,9 (128)") quando o lugar já tem a nota, e escondem os
   dois quando ainda não tem.
7. **Dado** a busca com "Melhor avaliados" ou com o filtro de nota mínima, **Então** a ordem
   e o filtro usam a nota de verdade; lugares ainda sem nota vão para o fim em "Melhor
   avaliados" e não passam no filtro de nota mínima.
8. **Dado** uma avaliação tirada do ar (US-076) ou cancelada pela correção para "faltou",
   **Então** ela some da lista, das barras e da nota em até 1 minuto.
9. **Dado** a aba sem internet, **Então** mostra o erro com "Tentar de novo"; carregando, o
   esqueleto.

---

### User Story 6 - O salão responde a uma avaliação (Priority: P2) · US-075

A Marta vê no Horélia Negócios a avaliação da Juliana e escreve "Obrigada pelo carinho,
Juliana! Esperamos você de novo". A resposta aparece embaixo da avaliação no app.

**Why this priority**: responder mostra cuidado, e uma resposta educada a uma nota baixa
conta tanto quanto a nota. Mas as avaliações já funcionam sem resposta.

**Independent Test**: com a dona, a gerência e uma profissional, abrir a lista de
avaliações do salão, responder, editar e apagar a resposta, e conferir no app da cliente;
tentar responder pelo salão de outro estabelecimento.

**Acceptance Scenarios**:

1. **Dado** a Marta no Horélia Negócios, **Quando** ela abre "Avaliações", **Então** vê as
   avaliações do salão, as mais novas primeiro, com as sem resposta marcadas, e a nota e o
   número do salão.
2. **Dado** uma avaliação sem resposta, **Quando** ela escreve e toca em "Publicar resposta",
   **Então** a resposta aparece no app embaixo da avaliação, com o nome do salão, e a
   avaliação deixa de aparecer como "sem resposta".
3. **Dado** uma resposta publicada, **Quando** ela edita ou apaga, **Então** o app mostra a
   versão nova (ou nenhuma) em até 1 minuto, e a mudança fica no histórico do salão.
4. **Dado** a Bianca, profissional do salão, **Então** ela vê a lista sem o campo de
   resposta; só a dona e a gerência respondem (pergunta 6).
5. **Dado** uma avaliação, **Então** cada avaliação tem no máximo uma resposta do salão, e o
   salão nunca apaga nem muda a avaliação da cliente.
6. **Dado** "Publicar resposta" em andamento, **Então** o botão trava, o texto fica, e um
   toque duplo publica uma vez só; se falhar, o texto continua para tentar de novo (regra
   13).
7. **Dado** o salão A, **Então** ele não lê os dados internos nem responde às avaliações do
   salão B (princípio I).
8. **Dado** a resposta publicada, **Então** a autora recebe na lista do app o aviso "O
   Studio Bela Flor respondeu à sua avaliação" (pergunta 6).

---

### User Story 7 - Pedir análise de uma avaliação (Priority: P3) · US-076

Uma avaliação no Studio Bela Flor xinga a profissional pelo nome. A Marta toca em "Pedir
análise", escolhe o motivo, e a equipe da Horélia decide se a avaliação sai do ar.

**Why this priority**: o salão não pode apagar avaliação (senão a nota perde o valor), mas
precisa de um caminho para o que fere as regras: ofensa, dado pessoal, propaganda, foto
imprópria ou avaliação de outro lugar. No beta o volume é pequeno.

**Independent Test**: pedir análise de uma avaliação, tirá-la do ar pelo caminho do admin,
conferir que some do app e que a autora vê o motivo; devolver e conferir que volta.

**Acceptance Scenarios**:

1. **Dado** uma avaliação no Horélia Negócios, **Quando** a dona ou a gerência toca em
   "Pedir análise" e escolhe o motivo (ofensa, dado pessoal, propaganda, foto imprópria,
   não é deste lugar, outro), **Então** o pedido fica registrado e a avaliação continua no
   ar até a decisão.
2. **Dado** o pedido, **Quando** o admin tira a avaliação (ou só uma foto dela) do ar, com o
   motivo, **Então** ela some do app e da nota em até 1 minuto, o salão vê a decisão, e a
   autora vê no cartão de Anteriores "A sua avaliação foi tirada do ar" com o motivo.
3. **Dado** uma avaliação tirada do ar por engano, **Quando** o admin devolve, **Então** ela
   volta ao ar e à nota.
4. **Dado** um pedido recusado, **Então** a avaliação continua no ar, e o salão vê que foi
   mantida.
5. **Dado** pedidos repetidos para a mesma avaliação, **Então** fica um pedido aberto só.
6. **Dado** cada decisão, **Então** ela fica no histórico com quem decidiu, quando e o motivo
   (`CLAUDE.md`, seção 7, regra 9).

---

### User Story 8 - Pedido de avaliação na loja (Priority: P3) · US-077

Depois de enviar 5 estrelas para o Studio Bela Flor, a Lívia vê o quadro do próprio Android
pedindo uma nota para a Horélia no Google Play.

**Why this priority**: notas boas na loja ajudam na abertura das lojas, depois do beta. O
pedido só pode aparecer na hora certa (decisão do dono), e o app funciona sem ele.

**Independent Test**: com o relógio de teste, enviar avaliações com nota 3, 4 e 5 e conferir
quando o pedido é chamado; repetir dentro e depois de 3 meses.

**Acceptance Scenarios**:

1. **Dado** a Lívia que acabou de enviar uma avaliação com nota 4 ou 5 de um atendimento
   concluído, **Quando** a tela volta para Anteriores, **Então** o app pede ao Android o
   quadro de avaliação da loja.
2. **Dado** uma avaliação com nota 1, 2 ou 3, **Então** o pedido não é chamado.
3. **Dado** um pedido chamado há menos de 3 meses nesta conta, **Então** o pedido não é
   chamado de novo, mesmo com nota 5.
4. **Dado** que o Android decide não mostrar o quadro (ele tem as próprias regras), **Então**
   nada aparece e nada quebra; o app conta o pedido como feito.
5. **Dado** a prévia web ou o iPhone sem o app publicado na loja, **Então** o pedido não é
   chamado.
6. **Dado** qualquer momento fora desse (ao agendar, ao abrir o app, ao favoritar), **Então**
   o pedido nunca é chamado.

---

### Edge Cases

- **Avaliar e o salão corrigir ao mesmo tempo:** se o salão corrige para "faltou" enquanto a
  cliente envia, vence o que o banco gravar primeiro; se a correção vem depois, a avaliação
  sai do ar (US-072, cenário 11); se vem antes, o envio é recusado com "Este atendimento não
  pode mais ser avaliado".
- **Concluído sozinho:** o atendimento que o sistema concluiu sozinho (spec 005, Q4) pode
  ser avaliado como qualquer outro.
- **Duas abas ou dois aparelhos avaliando o mesmo atendimento:** só a primeira avaliação
  entra; a segunda vê "Você já avaliou este atendimento" com a avaliação dela.
- **Coração em dois aparelhos ao mesmo tempo:** vale o último toque gravado; as telas abertas
  se acertam na próxima atualização.
- **Lugar favoritado que saiu do ar:** some das telas, mas o favorito fica guardado; se o
  salão voltar, o lugar volta para a aba (US-070, cenário 9).
- **Muitos favoritos:** a aba carrega aos poucos; o limite técnico é de 500 lugares por
  conta (ver Decisões técnicas).
- **Profissional que saiu do salão:** a avaliação continua com os nomes dos serviços e o
  texto como a cliente escreveu.
- **Nota que muda enquanto a tela está aberta:** a aba Avaliações e os cartões mostram o que
  vieram buscar; a próxima abertura traz a nota nova.
- **Texto com e-mail, telefone ou link:** a avaliação é aceita; o salão pode pedir análise
  por "dado pessoal" ou "propaganda".
- **Fonte ampliada e leitor de tela:** as estrelas têm o nome da nota ("4 estrelas"), os
  destaques dizem se estão marcados, e a CLI-44, a CLI-24 e a CLI-50 funcionam com fonte em
  200%.
- **Fuso:** a data da avaliação e o prazo para avaliar contam no fuso do salão; o relógio do
  celular não muda nada.
- **Celular sem internet na CLI-44:** o envio falha com o aviso de erro, e o que ela escreveu
  fica (regra 13); não há envio guardado para depois.
- **Exclusão da conta com avaliação aberta na tela:** o envio é recusado com
  `account_deleted`.

## Requirements *(mandatory)*

### Functional Requirements

**Favoritos (US-070 e US-071)**

- **FR-001**: O favorito DEVE ser guardado no servidor, por conta, e valer em todos os
  aparelhos dela. Nesta fatia, só lugares são favoritados (pergunta 7).
- **FR-002**: O coração do Início, do Descobrir (lista e mapa), do perfil do lugar e da aba
  Favoritos DEVE mostrar a mesma escolha, sem recarregar a tela (o aviso de mudanças da spec
  002, `FavoritesRepository.changes`).
- **FR-003**: Tocar no coração DEVE mudar o desenho na hora e guardar em seguida; se falhar,
  o coração DEVE voltar ao estado anterior com o aviso de erro do DS-06. Toques repetidos
  DEVEM terminar no estado do último toque.
- **FR-004**: A aba Favoritos DEVE mostrar os lugares no cartão da busca, o favoritado mais
  recente primeiro, com o número de lugares no título, e tratar carregando, vazio (CLI-50
  vazio) e erro.
- **FR-005**: Tirar um lugar dos favoritos DEVE ser feito sem pergunta, com "Desfazer" por
  alguns segundos na aba Favoritos.
- **FR-006**: Lugares suspensos, encerrados ou que não estão aprovados NÃO DEVEM aparecer
  nas telas de favoritos; o favorito DEVE ficar guardado e voltar a aparecer se o lugar
  voltar a ser público.
- **FR-007**: A convidada que toca no coração DEVE ver o convite para entrar; depois de
  entrar (e completar o cadastro, se faltar), DEVE voltar à tela de origem com o lugar já
  favoritado, sem telas de login na pilha (regra 16). Fechar o convite NÃO DEVE guardar nada.
- **FR-008**: Conta sem cadastro completo NÃO DEVE favoritar (spec 003, FR-019).
- **FR-009**: O salão NÃO DEVE saber quem favoritou o lugar dele. Nesta fatia, nem o número
  de favoritos aparece para o salão.

**Quem pode avaliar (US-072)**

- **FR-010**: Só a dona da conta do agendamento DEVE poder avaliar, e só um atendimento
  concluído, até 30 dias depois do atendimento, no fuso do salão (pergunta 1). A regra
  DEVE ser decidida no banco, por RPC
  (`CLAUDE.md`, seção 7, regra 3); recusas DEVEM vir com código (`review_not_allowed`,
  `review_window_closed`, `review_already_exists`, `account_deleted`).
- **FR-011**: Cada atendimento DEVE ter no máximo uma avaliação, do lugar, mesmo com vários
  serviços e profissionais. Cada conta DEVE ter no máximo uma avaliação no ar por salão: a
  avaliação de uma visita nova substitui a anterior, que sai do ar e da nota, e o cartão da
  visita antiga passa a dizer "Substituída pela sua avaliação de 2 de dez." (pergunta 2).
- **FR-012**: Atendimento futuro, cancelado, com falta ou "a confirmar pelo salão" NÃO DEVE
  mostrar "Avaliar"; aberto por link, DEVE mostrar um estado claro com saída (regra 15).
- **FR-013**: Quando o salão corrige um atendimento avaliado para "faltou" (spec 005,
  US-050), a avaliação DEVE sair do ar e da nota na mesma transação, com registro.
- **FR-014**: Em salão encerrado, "Avaliar" DEVE sumir; em salão suspenso, a avaliação DEVE
  ser aceita e ficar fora do ar até ele voltar.

**A avaliação (US-072 e US-073)**

- **FR-015**: A avaliação DEVE ter a nota do lugar, de 1 a 5, obrigatória; os destaques
  "Atendimento", "Pontualidade", "Resultado", "Ambiente" e "Preço justo", opcionais e em
  qualquer número; um texto opcional de até 500 caracteres; e até 3 fotos opcionais.
- **FR-016**: A CLI-44 DEVE mostrar a palavra de cada nota, deixar "Enviar avaliação"
  desligado sem nota, e seguir a regra 13 durante o envio (voltar e controles travados, um
  envio por toque duplo, nada se perde se falhar).
- **FR-017**: Com pelo menos uma foto, a cliente DEVE marcar "Tenho autorização de quem
  aparece nestas fotos" antes de enviar; sem a declaração, as fotos NÃO DEVEM ser publicadas
  (`photo_authorization_required`). A declaração DEVE ser guardada, sem mudança, com quem
  declarou e quando (constitution, princípio VII; spec 004, FR-035; ADR-0028).
- **FR-018**: As fotos DEVEM seguir os formatos e o tamanho de arquivo das fotos do salão
  (spec 004, Q8d), ser reduzidas a no máximo 2048 pixels no lado maior com uma versão
  pequena para a lista, ter endereço não adivinhável e ser lidas só enquanto a avaliação
  estiver no ar (spec 004, FR-037 e FR-038).
- **FR-019**: A avaliação DEVE ser publicada só quando todas as fotos tiverem subido; foto
  que falhar DEVE poder ser enviada de novo ou tirada sem perder o resto.
- **FR-020**: Em Anteriores (CLI-40), o atendimento avaliado DEVE mostrar "Você avaliou" com
  a nota; o tirado do ar DEVE mostrar que saiu do ar, com o motivo.
- **FR-021**: A cliente DEVE poder apagar a própria avaliação a qualquer momento, com
  confirmação; apagada, ela sai do ar e da nota, e o atendimento volta a mostrar "Avaliar"
  se ainda estiver no prazo. Mudar a avaliação é avaliar a visita seguinte (pergunta 2).
  Toda mudança DEVE recalcular a nota do lugar.

**Avaliações no perfil e na busca (US-074)**

- **FR-022**: A aba Avaliações (CLI-24) DEVE ser pública (convidada também vê) e mostrar a
  nota média com uma casa decimal, o número de avaliações, as barras de 5 a 1 e a lista, da
  mais nova para a mais antiga, carregando aos poucos.
- **FR-023**: Cada avaliação DEVE mostrar as iniciais e o nome da autora como "Juliana M."
  (primeiro nome e inicial do sobrenome, pergunta 4), a
  data no fuso do salão, os serviços, a nota, os destaques, o texto, as fotos e a resposta
  do salão. NÃO DEVE mostrar estrela por profissional, selo de verificado, e-mail, celular
  nem foto de perfil da autora.
- **FR-024**: A resposta do salão DEVE aparecer com o nome do salão e a borda na cor dele; a
  cor do salão NÃO DEVE preencher faixa, fundo nem botão; filtros, estrelas, abas e botões
  DEVEM usar a paleta da Horélia (`CLAUDE.md`, seção 8; DS-02).
- **FR-025**: Os filtros DEVEM ser "Todas", "Com fotos" e um por nicho dos serviços
  avaliados; filtro sem resultado DEVE mostrar uma frase curta com "Ver todas".
- **FR-026**: A nota média e o número DEVEM aparecer no perfil e nos cartões só a partir de
  3 avaliações no ar (pergunta 5); antes disso, a lista aparece e a nota não.
- **FR-026a**: A partir de 3 avaliações no ar, a aba Avaliações DEVE mostrar, embaixo da
  nota, os três destaques mais marcados com o número de vezes ("As clientes destacam:
  Pontualidade (32) · Resultado (28) · Atendimento (25)"), contados só nas avaliações no ar
  (pergunta 8).
- **FR-027**: A nota DEVE ser calculada no banco só com as avaliações no ar, e a ordem
  "Melhor avaliados", o filtro de nota mínima (CLI-13) e o termo de nota da relevância (spec
  004, Q10c) DEVEM usá-la. Lugar sem nota DEVE ir para o fim de "Melhor avaliados" e não
  passar no filtro de nota mínima. Plano pago NUNCA DEVE mudar a nota nem a ordem.
- **FR-028**: Avaliação publicada, mudada, tirada do ar ou devolvida DEVE refletir na lista e
  na nota em até 1 minuto.

**Resposta do salão (US-075)**

- **FR-029**: O Horélia Negócios DEVE ter a lista de avaliações do salão, as mais novas
  primeiro, com as sem resposta marcadas, e a nota e o número do salão (tela nova, a
  desenhar: NGW-05).
- **FR-030**: A dona e a gerência (pergunta 6) DEVEM poder publicar, editar e apagar uma
  resposta por avaliação, de até 500 caracteres, por RPC; cada mudança DEVE ir para o
  histórico do salão. As profissionais DEVEM ver a lista sem poder responder. O salão NUNCA
  DEVE mudar nem apagar a avaliação.
- **FR-031**: "Publicar resposta" DEVE seguir a regra 13.
- **FR-032**: A autora DEVE receber, na lista do app (sem celular nem e-mail), o aviso "O
  Studio Bela Flor respondeu à sua avaliação", que abre a aba Avaliações do salão; uma
  edição da resposta não gera aviso novo (pergunta 6).

**Análise e tirar do ar (US-076)**

- **FR-033**: A dona e a gerência DEVEM poder pedir análise de uma avaliação do salão, com um
  motivo da lista; cada avaliação DEVE ter no máximo um pedido aberto, e a avaliação DEVE
  continuar no ar até a decisão.
- **FR-034**: O admin DEVE poder tirar do ar e devolver uma avaliação inteira ou uma foto
  dela, com motivo, pelo mesmo caminho que já usa para as fotos do salão (spec 004, FR-036;
  `takedown` da ferramenta de catálogo). O salão DEVE ver a decisão e a autora o motivo.
- **FR-035**: Cada pedido e cada decisão DEVEM ficar no histórico, com quem, quando e o
  motivo (`CLAUDE.md`, seção 7, regra 9).

**Aviso "Como foi?"**

- **FR-036**: Depois de um atendimento concluído, a cliente DEVE receber o aviso "Como foi?"
  na lista do app (CLI-51) e, no Android, pelo push da spec 006, uma vez por atendimento,
  cerca de 2 horas depois do fim do atendimento, que abre a CLI-44 (pergunta 1). A CLI-62
  DEVE ganhar a chave "Como foi o atendimento", ligada por padrão, que desliga o push e o
  e-mail desse aviso e mantém o aviso na lista (como a spec 006, Q4). O aviso NÃO DEVE
  nascer para atendimento já avaliado, com falta ou cancelado, NÃO DEVE sair depois do
  prazo para avaliar, e DEVE seguir o silêncio das 21h às 8h (spec 005).

**Pedido de avaliação na loja (US-077)**

- **FR-037**: O app DEVE pedir ao sistema o quadro de avaliação da loja só logo depois de a
  cliente enviar uma avaliação com nota 4 ou 5 de um atendimento concluído, e no máximo uma
  vez a cada 3 meses por conta (decisão do dono). O pedido NUNCA DEVE ser chamado em outro
  momento, na prévia web nem antes de o app estar na loja daquela plataforma.
- **FR-038**: O app DEVE usar o quadro do próprio sistema, sem tela própria que pergunte
  antes "Está gostando?" e sem mandar a cliente para fora do app.

**Isolamento, segurança e medição**

- **FR-039**: As avaliações DEVEM ter `establishment_id` e RLS: o salão lê e responde só as
  do próprio salão; a leitura pública DEVE passar por uma leitura que devolve só as
  avaliações no ar de salões públicos, sem o identificador da conta da autora. O pgTAP DEVE
  provar que um salão não lê os pedidos de análise nem responde as avaliações de outro, e
  que nenhuma leitura pública traz o identificador da autora.
- **FR-040**: Os favoritos são da conta, não de um salão: sem `establishment_id`, lidos e
  mudados só pela própria pessoa. O pgTAP DEVE provar que uma conta não lê nem muda os
  favoritos de outra, e que nenhum salão lê quem favoritou.
- **FR-041**: Inserir, mudar e apagar avaliações, respostas e pedidos de análise DEVE ser só
  por RPC; escrita direta nessas tabelas DEVE ser revogada para `authenticated`.
- **FR-042**: O app DEVE registrar, sem dado pessoal e seguindo o ADR-0023, os eventos de
  favoritar, de abrir e enviar a avaliação (nota, número de destaques e se tem foto, sem
  texto) e de chamar o pedido da loja, para medir os SC-003 e SC-004.

**Exclusão da conta (regra 12 da seção 7 do `CLAUDE.md`)**

- **FR-043**: A exclusão da conta DEVE, na mesma transação (tudo ou nada, spec 003,
  FR-029): apagar os favoritos; manter as avaliações no ar sem o nome da autora (aparecem
  como "Cliente da Horélia"), com nota, destaques, texto e a resposta do salão; apagar as
  fotos das avaliações (spec 003, Q3a) e tirar do armazenamento os arquivos em até 24 horas;
  e apagar os pedidos de avaliação na loja guardados. O resumo (CLI-64) DEVE dizer quantas
  avaliações continuam no ar sem o nome e que as fotos delas são apagadas. A cópia dos
  dados DEVE trazer os favoritos e as avaliações (nota, destaques, texto, data, salão,
  resposta e a lista das fotos). O pgTAP DEVE provar as três coisas.
- **FR-044**: Escrita de favorito ou de avaliação por conta excluída DEVE ser recusada com
  `account_deleted`.

### Key Entities

- **Favorito**: a ligação entre uma conta e um lugar, com quando foi feita. Sem
  `establishment_id` de dono (é dado da conta), único por conta e lugar.
- **Avaliação**: de um atendimento concluído, do lugar. Guarda o salão
  (`establishment_id`), o agendamento, a conta da autora (nunca exposta ao público), o nome
  de exibição congelado no envio, a nota de 1 a 5, os destaques, o texto, os serviços
  daquele atendimento, a situação (no ar, fora do ar por salão suspenso, tirada do ar,
  cancelada pela falta) e quando foi criada e mudada.
- **Foto da avaliação**: arquivo da avaliação, com a ordem, a descrição para leitor de tela,
  a declaração de autorização (quem e quando) e a situação (no ar ou tirada do ar).
- **Resposta do salão**: uma por avaliação, com o texto, quem escreveu e quando foi mudada.
- **Pedido de análise**: avaliação, motivo, quem pediu, quando, e a decisão do admin com o
  motivo.
- **Nota do lugar**: média e contagem por estrela das avaliações no ar, calculadas no banco,
  lidas pelo perfil, pelos cartões e pela busca.
- **Pedido de avaliação na loja**: a última vez que o app chamou o quadro da loja para a
  conta.
- **Aviso "Como foi?"**: um tipo novo na fila de avisos da spec 005.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% das tentativas de avaliar um atendimento que não é concluído, que não é
  da conta ou fora do prazo são recusadas pelo banco, provado por pgTAP para cada caso.
- **SC-002**: 100% dos favoritos feitos num aparelho aparecem no outro aparelho da mesma
  conta na próxima abertura da aba, e em 100% dos casos testados o coração das quatro telas
  concorda.
- **SC-003**: Pelo menos 30% dos atendimentos concluídos no beta recebem avaliação (meta
  provisória, medida pelos eventos do FR-042; revisar depois de 4 semanas).
- **SC-004**: Pelo menos 25% das avaliações do beta trazem texto ou foto, e pelo menos 60%
  trazem algum destaque.
- **SC-005**: A cliente leva no máximo 30 segundos para avaliar só com nota e destaques, a
  partir do toque em "Avaliar" (roteiro de QA com três pessoas).
- **SC-006**: Uma avaliação publicada, tirada do ar ou devolvida aparece (ou some) no perfil
  e na nota em até 1 minuto em 95% dos casos.
- **SC-007**: Zero chamadas ao quadro da loja fora da regra do FR-037, provado por teste de
  ViewModel com o relógio de teste.
- **SC-008**: Na exclusão da conta, 100% das avaliações perdem o nome e as fotos e 100% dos
  favoritos são apagados, provado por pgTAP; 100% dos arquivos de foto saem do armazenamento
  em até 24 horas.

## Assumptions

### O que esta spec espera das outras

1. **Spec 005:** a situação "concluído", o fechamento automático e a correção para "faltou"
   em 7 dias já existem no banco, com histórico; a fila de avisos recebe um tipo novo sem
   mudar a regra de quando sai.
2. **Spec 004:** a regra de fotos (formatos, tamanho, autorização, tirar do ar, endereço não
   adivinhável) e o `takedown` da ferramenta de catálogo podem ser reaproveitados para as
   fotos das avaliações; os cartões e o perfil já escondem nota e número quando vêm vazios.
3. **Spec 006:** o "Como foi?" entra como mais um tipo do push e da CLI-62 (pergunta 1);
   com a pergunta 1 em B ou C, a spec 007 não depende da 006.
4. **Spec 003:** o convite para entrar e a volta à tela de origem já existem para o coração
   e para avaliar (FR-002, FR-025).

### Outras premissas

- **Só o app da cliente e o Negócios na web:** a resposta e o pedido de análise ficam no
  Horélia Negócios; o admin decide pelo caminho de linha de comando que já existe, sem
  painel novo nesta fatia.
- **Avaliações de exemplo:** os salões de demonstração da spec 002 continuam com as
  avaliações fictícias deles; os salões reais começam sem nenhuma.
- **Sem modo offline:** favoritar e avaliar exigem internet, como as outras ações da conta.
- **Volume do beta:** 1.500 agendamentos por mês e no máximo algumas centenas de avaliações
  por mês; as fotos cabem no plano gratuito do armazenamento.
- **A nota é do lugar:** a avaliação cita a profissional só se a cliente escrever o nome no
  texto; nada calcula nota por profissional.

## Casos de borda de fluxo que se aplicam (`WORKFLOW.md` 4.5)

| Caso | Onde se aplica nesta spec |
|---|---|
| Voltar durante a ação | "Enviar avaliação" (FR-016); "Publicar resposta" (FR-031) |
| Toque duplo | "Enviar avaliação" (FR-016); "Publicar resposta" (FR-031); o coração termina no último toque (FR-003) |
| Controles durante a ação | estrelas, destaques, texto e fotos travados durante o envio (FR-016) |
| Falha da ação | nota, destaques, texto e fotos ficam na CLI-44 (FR-016); o coração volta ao estado anterior (FR-003); o texto da resposta fica (FR-031) |
| Trocar uma escolha anterior | trocar a nota mantém os destaques, o texto e as fotos (nenhum depende da nota); tirar todas as fotos esconde e desmarca a declaração |
| Aberta por link, sozinha | CLI-44 e aba Favoritos abertas por link, com saída para Anteriores ou para o Início (FR-012) |
| Link com parâmetro ruim | atendimento que não existe, de outra pessoa, futuro, cancelado, com falta, já avaliado ou fora do prazo (US-072, cenários 7 a 11) |
| Convidada e conta | coração e CLI-44 por convidada, com volta limpa e o favorito já feito (FR-007) |
| Disputa de horário | não se aplica a horários; o equivalente é avaliar o mesmo atendimento em dois aparelhos e o envio contra a correção para "faltou" (Edge Cases) |
| Fuso | prazo para avaliar e data da avaliação no fuso do salão, com o relógio de teste |

## O que a exclusão da conta faz com cada dado novo

| Dado | Exclusão da conta | Resumo da CLI-64 | Cópia dos dados |
|---|---|---|---|
| favoritos | apagados na mesma transação | não entra (nada que ela perca além da lista) | a lista dos lugares e quando cada um entrou |
| avaliações | continuam no ar sem o nome ("Cliente da Horélia"), sem ligação com a conta | "As suas N avaliações continuam no ar, sem o seu nome. As fotos delas são apagadas." | nota, destaques, texto, data, salão e resposta do salão |
| fotos das avaliações e as declarações | apagadas; arquivos fora do armazenamento em até 24 horas | entra na frase acima | a lista das fotos (sem o arquivo, como nos outros dados da cópia feita à mão no beta) |
| pedidos de análise sobre as avaliações dela | ficam, ligados à avaliação já sem nome (registro do salão e da Horélia) | não entra | não entra (registro do salão) |
| último pedido de avaliação na loja | apagado | não entra | não entra (registro técnico) |
| avisos "Como foi?" | apagados com os outros avisos (a spec 005 já faz) | não entra | já entram com os avisos |

## Diferenças com outros documentos

Pontos que o orquestrador ajusta depois da aprovação:

- **CLI-44 (V2):** diz "A avaliação aparece com o seu primeiro nome", e a CLI-24 mostra
  "Juliana M.". A frase segue a pergunta 4.
- **CLI-44 (V2):** não tem a declaração de autorização das fotos; ela entra embaixo das
  fotos, só quando houver foto (FR-017), com os componentes do DS-03.
- **CLI-64 (V2):** "As suas avaliações continuam no ar, sem o seu nome" ganha o número e a
  frase das fotos (FR-043).
- **`docs/architecture/ARCHITECTURE.md`:** a tabela `favorites` prevê `target_type` para
  estabelecimentos, profissionais e serviços. Com a pergunta 7 recomendada, só lugares nesta
  fatia; o plano decide se a coluna já nasce.
- **REA, backlog do EP-08:** "Favoritar salão e profissional"; ver a pergunta 7.
- **Contrato da spec 002 (`AppointmentsRepository.review`):** passa a devolver a avaliação e
  a aceitar a declaração das fotos; o `Review` ganha a situação e a ligação com o
  atendimento. O plano descreve a mudança.

## Fora do escopo

- **Estrela por profissional, nota por serviço e selo "Verificado"** (`CLAUDE.md`, seção 8).
- **Favoritar profissional ou serviço** (pergunta 7).
- **Painel do admin na web** para analisar avaliações: no beta, pela linha de comando.
- **Filtro automático de palavrões ou de fotos** e análise antes de publicar (pergunta 3).
- **Listas de favoritos com nome** ("Para o casamento") e compartilhar a lista.
- **Responder pela cliente à resposta do salão** (conversa nas avaliações).
- **Curtir ou marcar avaliação como útil**, e ordenar por "mais úteis".
- **Avaliação da Horélia dentro do app** (pesquisa de satisfação própria).
- **Número de favoritos para o salão** e qualquer métrica de favoritos no Negócios.
- **Pedir avaliação na App Store** antes de o app estar publicado lá.
- **Responder avaliação por e-mail ou WhatsApp do salão.**

## O que o dono configura fora do código

Nenhuma chave entra na spec, no repositório nem no chat.

1. **Prancha da tela de avaliações do Negócios (NGW-05):** lista, resposta e "Pedir
   análise", no padrão das NGW-01 a 04, aprovada antes da tarefa de tela.
2. **Ajuste da CLI-44** com a declaração de autorização das fotos e a frase do nome
   (pergunta 4), e da CLI-24 com a nota escondida para quem tem poucas avaliações (pergunta
   5).
3. **Regras de conteúdo das avaliações** (o que tira uma avaliação do ar), no mesmo texto
   das regras de foto do salão (spec 004, Q8c), para os termos de uso; validar com o
   advogado junto com os outros pontos de LGPD (`CLAUDE.md`, seção 13).
4. **Quem analisa os pedidos no beta** e em quanto tempo responde (sugestão: você, em até 2
   dias úteis).
5. **Ficha na loja:** o pedido de avaliação só funciona com o app publicado no Google Play
   (teste interno serve para testar o quadro).

## Dependências

- **Spec 005 na nuvem e na `main`** (desde 27/11/2026): concluído, correção para "faltou" e
  fila de avisos.
- **Spec 004 na `main`:** regras de foto e `takedown`.
- **Spec 006** para o "Como foi?" no celular e a chave nova da CLI-62 (pergunta 1, opção A).
  Sem a 006 na `main`, o aviso sai só na lista até ela chegar.
- **Respostas das perguntas** antes do plano, ou o plano segue com as recomendações.
- **Dependências novas:** o quadro de avaliação da loja do sistema e a escolha de foto da
  galeria ou da câmera no app entram com ADR no plano, se o Flutter não tiver isso sem
  pacote (`CLAUDE.md`, seção 3).

## Decisões técnicas tomadas

Detalhes que não mudam o que a cliente ou o salão decidem, fixados aqui para o plano:

- **Regra no banco:** avaliar, mudar, apagar, responder, pedir análise e tirar do ar são
  RPCs `SECURITY DEFINER` com `search_path` vazio; o app nunca grava nas tabelas.
- **Nota calculada no banco** só com avaliações no ar, guardada junto do lugar e atualizada
  na mesma transação de cada mudança, para a busca ordenar sem recalcular.
- **Leitura pública por função**, que devolve o nome de exibição congelado no envio e nunca o
  identificador da conta da autora.
- **Nome congelado no envio:** se a cliente troca o nome depois, a avaliação mantém o nome do
  envio; a exclusão troca por "Cliente da Horélia".
- **Favoritos sem `establishment_id`**, como os aparelhos da spec 006: dado da conta, com RLS
  pela própria conta. Limite técnico de 500 favoritos por conta (`favorites_limit_reached`).
- **Coração otimista:** o desenho muda antes da resposta e volta se falhar; toques
  repetidos são juntados no último estado.
- **Toque da convidada guardado:** a intenção de favoritar fica na memória da tela e é
  concluída depois do login; nada vai para o servidor antes.
- **Fotos** no armazenamento com endereço não adivinhável, em pasta própria das avaliações,
  com as mesmas versões e a mesma limpeza diária de arquivos soltos da spec 004 (FR-037).
- **Declaração pedida para toda foto**, não só para as de rosto, porque o app não sabe se há
  um rosto na foto e a constitution pede a declaração em toda foto publicada.
- **Correção para "faltou"** muda a avaliação para "cancelada pela falta" na mesma transação
  da correção (gatilho da spec 005), sem apagar a linha.
- **Salão suspenso:** as avaliações ficam guardadas e fora da leitura pública, como o resto
  do perfil.
- **Atualização em até 1 minuto** por leitura nova ao abrir a aba; sem sinal ao vivo nas
  avaliações (o sinal ao vivo do ADR-0029 fica para a agenda).
- **Pedido da loja:** a última vez guardada no servidor por conta (vale entre aparelhos) e
  chamada pelo quadro oficial do sistema; o sistema pode não mostrar, e isso conta como
  feito.
- **Palavras da nota:** o plano fecha as cinco palavras com a skill de microcopy ("Adorei" no
  5, como na CLI-44).
- **Ordem da lista** da mais nova para a mais antiga, em páginas de 20.

## Perguntas para o dono

Cada pergunta traz uma cena do dia a dia, as opções e a minha recomendação. Responda "como
recomendado" ou diga a letra que prefere (por exemplo, "nome: B"). A spec já está escrita
com a recomendação de cada uma.

**1. Até quando ela pode avaliar, e a Horélia lembra?**

A Lívia fez as unhas na sexta e esqueceu de avaliar. Na segunda ela abre o app.

- **A.** Ela tem 30 dias para avaliar. Umas duas horas depois do atendimento chega um aviso
  "Como foi a sua manicure no Studio Bela Flor?", na lista do app e no celular, uma vez só.
  Nas preferências, uma chave "Como foi o atendimento" deixa desligar o aviso no celular.
- **B.** Os mesmos 30 dias, mas o aviso fica só na lista do app, sem tocar o celular.
- **C.** Sem prazo nem aviso: o botão "Avaliar" fica em Anteriores para sempre.

**Recomendo: A.** O aviso logo depois é quando ela lembra de tudo, e o prazo evita nota de
algo de meses atrás. Custo: meio dia a mais (um tipo de aviso no push da spec 006 e uma
chave nova).

<sub>Ref.: FR-010, FR-036, US-072 cenário 11.</sub>

**2. Uma avaliação por visita ou uma por salão? E dá para mudar?**

A Juliana faz as unhas no Studio Bela Flor todo mês. Em seis meses, ela foi seis vezes.

- **A.** Uma avaliação por salão: a cada visita nova ela pode avaliar de novo, e a nova
  substitui a anterior. Ela pode apagar a avaliação quando quiser.
- **B.** Uma por visita: seis avaliações dela, todas contando na nota. Ela pode apagar
  qualquer uma, mas não editar.
- **C.** Uma por visita, mas só a mais recente dela conta na nota; as outras aparecem na
  lista.

**Recomendo: A.** A nota mostra o que cada cliente pensa hoje, e uma cliente fiel não
empurra a nota sozinha. Custo: nenhum a mais que as outras; só muda o "Você avaliou" das
visitas antigas, que passa a dizer que foi substituída.

<sub>Ref.: FR-011, FR-021, US-072 cenários 9 e 10.</sub>

**3. A avaliação aparece na hora ou espera alguém olhar?**

A Lívia envia 2 estrelas com uma foto e o texto "atrasou 40 minutos".

- **A.** Aparece na hora. Se o salão achar que fere as regras, pede análise, e a Horélia
  decide se tira do ar.
- **B.** Texto aparece na hora; as fotos só depois que a Horélia aprovar.
- **C.** Tudo espera a aprovação da Horélia antes de aparecer.

**Recomendo: A.** É justo com a cliente, não cria fila para você no beta, e o salão tem o
caminho do pedido de análise. Custo: nenhum. B custa uma fila de fotos para você olhar; C
deixa a avaliação parada e passa a impressão de que a Horélia escolhe o que publicar.

<sub>Ref.: US-076, FR-033, FR-034.</sub>

**4. Como o nome da autora aparece?**

Na lista do Studio Bela Flor, a avaliação da Juliana Martins aparece para qualquer pessoa,
inclusive para quem não tem conta.

- **A.** "Juliana M.": primeiro nome e a inicial do sobrenome.
- **B.** "Juliana": só o primeiro nome, como diz hoje a tela de avaliar.
- **C.** Ela escolhe na hora de enviar: "Juliana M." ou "Cliente da Horélia".

**Recomendo: A.** Diferencia duas Julianas na mesma lista e ainda é discreto numa cidade
pequena. Custo: nenhum; muda uma frase da tela de avaliar. C custa meio dia e uma escolha a
mais na tela.

<sub>Ref.: FR-023, CLI-44, CLI-24.</sub>

**5. A partir de quantas avaliações a nota do salão aparece?**

O Ateliê Íris chegou na semana passada e tem uma avaliação de 3 estrelas. No Descobrir,
o cartão dele mostraria "3,0 (1)" ao lado de salões com "4,8 (86)".

- **A.** A nota aparece a partir de 3 avaliações. Antes disso, o cartão não mostra nota e a
  aba Avaliações mostra a lista sem a média.
- **B.** A partir de 5 avaliações.
- **C.** Desde a primeira.

**Recomendo: A.** Uma ou duas avaliações dizem pouco e podem afundar um salão novo no
"Melhor avaliados"; três já dão uma ideia. Custo: nenhum a mais.

<sub>Ref.: FR-026, FR-027, US-074 cenário 5.</sub>

**6. Quem do salão responde, e a cliente fica sabendo?**

A Marta (dona) e a Carla (gerente) usam o Horélia Negócios. A Bianca é manicure e também
tem acesso. A Juliana escreveu uma avaliação sobre a Bianca.

- **A.** Respondem a dona e a gerência. A Bianca vê as avaliações, mas não responde. A
  Juliana recebe um aviso na lista do app: "O Studio Bela Flor respondeu à sua avaliação".
- **B.** Igual a A, mas sem aviso: a Juliana só vê a resposta se abrir o perfil do salão.
- **C.** Qualquer pessoa da equipe responde, com aviso.

**Recomendo: A.** A resposta fala em nome do salão, então fica com quem responde por ele, e
o aviso fecha a conversa com a cliente. Custo: meio dia (um tipo de aviso só na lista, sem
celular).

<sub>Ref.: US-075, FR-030, FR-032.</sub>

**7. Dá para favoritar uma profissional, além do salão?**

A Lívia adora a Ana Paula, cabeleireira do Studio Bela Flor, e queria achar a agenda dela
rápido.

- **A.** Por enquanto, só salões. A Ana Paula aparece na equipe do salão favoritado, e
  "Agendar de novo" já leva à mesma profissional.
- **B.** Salões e profissionais: um coração no perfil da profissional, e a aba Favoritos
  ganha duas partes, "Lugares" e "Profissionais".

**Recomendo: A.** As telas aprovadas só têm favoritos de lugar, e "Agendar de novo" já cobre
quase todo o caso. Custo: B pede telas novas e 2 a 3 dias a mais; pode entrar depois do beta
se as clientes pedirem.

<sub>Ref.: FR-001; backlog do REA, EP-08.</sub>

**8. O perfil do salão mostra o que as clientes mais destacam?**

No perfil do Studio Bela Flor, perto da nota 4,9, a cliente nova veria "As clientes
destacam: Pontualidade (32) · Resultado (28) · Atendimento (25)".

- **A.** Sim: os três destaques mais marcados aparecem na aba Avaliações, embaixo da nota,
  a partir de 3 avaliações.
- **B.** Não nesta fatia: os destaques aparecem só dentro de cada avaliação.

**Recomendo: A.** É o que torna a nota útil: duas notas 4,9 viram dois salões diferentes
("pontual" ou "caprichoso"), uma ideia que é só da Horélia. Custo: meio dia, mais um ajuste
pequeno na prancha da CLI-24.

<sub>Ref.: FR-026a; "Só da Horélia", item 6 (`06-rea-para-horelia.md`).</sub>
