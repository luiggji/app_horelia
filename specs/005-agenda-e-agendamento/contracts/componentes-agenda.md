# Contrato: telas e componentes da agenda do salão (Horélia Negócios na web)

Resultado da T012: a revisão das pranchas NGW-01 a NGW-04 e a especificação dos quatro
componentes novos do `horelia_ui`. O texto da seção "Componentes da agenda do salão" é o
pedido ao orquestrador para o `docs/design/design-system.md` (T141). Nada daqui vira código
antes de o dono aprovar as pranchas (T013).

As telas usam o prefixo **NGW** (Negócios web). NEG-01 a NEG-09 continuam sendo as
decisões do `docs/product/decisions.md`.

## Pranchas

Página "V2 · Negócios beta" do canvas; fontes em `docs/design/fontes/claude-design-v2/`.

| Prancha | Tamanho | O que mostra |
|---|---|---|
| `V2-NGW-01-Entrar` | 1280 × 800 | foto do salão e o passo do e-mail (só código, P5) |
| `V2-NGW-01-Codigo-celular` | 390 × 844 | o código de 6 dígitos, igual à CLI-04 |
| `V2-NGW-02-Escolher-o-salao` | 1280 × 800 | salões com o papel, um encerrado (somente leitura) e um convite com "Aceitar" (P7) |
| `V2-NGW-02-Sem-salao-celular` | 390 × 844 | vazio: ainda sem salão, com o e-mail para onde o convite vai |
| `V2-NGW-03-Agenda-dia` | 1280 × 800 | dia em colunas por profissional, linha do agora, "Ficou sem fechar" e a legenda com as marcas |
| `V2-NGW-03-Agenda-semana` | 1280 × 800 | semana em grade (profissional × dia), dias fechados, folga, ocupação e foco pelo teclado numa célula |
| `V2-NGW-03-Agenda-celular` | 390 × 844 | dia em lista por profissional, faixa da semana, escolha da profissional e o aviso de sem fechar |
| `V2-NGW-03-Agenda-estados` | 1280 × 800 | carregando, vazio, sem permissão, sem internet ao abrir, sem internet com a agenda aberta, erro |
| `V2-NGW-04-Detalhe` | 1280 × 800 | painel ao lado: cliente, WhatsApp discreto, serviços, recado, marcas, histórico e só "Cancelar horário" (antes do início) |
| `V2-NGW-04-Detalhe-celular` | 390 × 844 | folha de baixo de um horário que já terminou: "Marcar falta" e "Concluir" |
| `V2-NGW-04-Folhas` | 1280 × 800 | "Bloquear horário" com a recusa `agenda_conflict`, "Cancelar horário" com motivo e a confirmação da falta |

## Revisão

### Acessibilidade (`design:accessibility-review`)

- **Contraste**: todo texto novo passa AA. O pior par é o texto de apoio sobre a hachura de
  dia fechado e de limpeza (5,0:1); o nome no horário marcado tem 13,4:1, o bloqueio 7,6:1,
  as etiquetas 5,2:1 ou mais. O anel da cor do salão tem 4,7:1 sobre branco (não é texto;
  pede 3:1). O filete taupe do horário já atendido é só enfeite: a situação também está no
  ícone e no texto lido.
- **Cor nunca sozinha**: presença confirmada e sem resposta têm ícones diferentes (círculo
  com visto e ampulheta); cada marca é uma etiqueta com texto; cancelado tem borda
  tracejada e a etiqueta.
- **Foco pelo teclado**: Tab percorre os horários na ordem do tempo, coluna por coluna;
  Enter abre o detalhe; Esc fecha o painel e devolve o foco ao horário. Peças e botões usam
  o `focusRing`; numa célula recortada pela grade (semana), o anel fica para dentro (2 em
  framboesa e 4 a 12%), como na prancha da semana.
- **Área de toque (ADR-0018)**: na escala de 66 por hora, um horário de 45 min tem 47,5 de
  altura e um de 30 min, 31. Decisão desta revisão: com mouse, a escala fica em 66 por hora
  (o dia inteiro cabe sem rolar muito); com toque (tablet ou computador com tela de toque),
  a escala sobe para 96 por hora, e 30 min passam a ter 48. Limpeza e "ocupado" não são
  tocáveis. No celular, a lista já tem linhas de 56 ou mais.
- **Leitor de tela**: cada horário é lido como "15:00 a 15:45, Maria Souza, escova modelada
  com Ana Paula, presença confirmada"; limpeza como "15:45 a 16:00, limpeza"; "ocupado"
  como "11:00 a 12:30, ocupado em outro lugar"; a célula da semana como "Bianca, sáb, 28, 2
  horários, 3 de 9 h ocupadas. Abrir o dia". "Ao vivo" é uma região de estado; a linha do
  agora é lida como "Agora, 14:20".
- **Nenhum texto cortado com reticências** (regra do dono, `design-system.md` 5f): nome,
  serviço e marca quebram para a linha de baixo e aparecem inteiros. A peça nunca cresce
  para fora do seu tempo; quando o texto quebrado não cabe na altura, a peça mostra só as
  linhas que cabem inteiras, nesta ordem: nome, serviço (com a hora), marca. O que ficou de
  fora está no texto lido e no detalhe. Nunca aparece uma linha cortada pela metade.
- **Fonte ampliada**: com fonte 2,0, a mesma regra: o nome quebra e fica inteiro, e as
  linhas de baixo que não cabem saem inteiras.

### Textos (`design:ux-copy`)

- Botões com verbo: "Receber código", "Bloquear", "Cancelar horário" e "Manter horário",
  "Marcar falta" e "Concluir" ("Faltou" é o nome da ação na spec, não o rótulo do botão).
- "Ficou sem fechar" segue a spec; a explicação diz o que acontece sozinho ("vira concluído
  no fim do dia seguinte", FR-054).
- A recusa de bloqueio por cima de um horário diz o que houve e o que fazer: "Já tem
  horário marcado aí. 15:00 às 15:45, Maria Souza. Escolha outro intervalo ou cancele o
  horário antes."
- O aviso de cancelar diz o que a cliente recebe e onde o motivo fica, sem culpa.
- Sem internet com a agenda aberta: a agenda continua na tela, com a hora do último dado,
  e as ações ficam desligadas (o app nunca guarda ação para depois, FR-031 a FR-033).

## Componentes da agenda do salão (pedido para o `design-system.md`, T141)

Todos no `horelia_ui`, só com os tokens existentes, golden em fonte 1,0 e 2,0 e foco pelo
teclado. A cor do salão entra como parâmetro e só pinta o filete do horário marcado e o
anel das fotos (regra da opção B, DS-02).

### `HAgendaTimeline`

Linha do tempo de um dia, com uma coluna por profissional.

- **Entradas**: início e fim visíveis (padrão 09:00 a 18:00, do horário do salão), colunas
  (nome, foto, legenda curta como "5 horários" ou "Folga hoje"), peças por coluna, agora
  (opcional) e a escala.
- **Medidas**: calha das horas de 56; cabeçalho da coluna de 64 (foto de 36 com anel);
  escala de 66 por hora com mouse e 96 com toque; linha da hora em `line` e da meia hora
  tracejada em `line`; colunas divididas por `line`.
- **Agora**: linha de 2 em `raspberry` com o ponto de 10 e a hora numa pílula `raspberry`
  com texto branco, na calha.
- **Folga do dia inteiro**: a coluna toda com a hachura (faixas de 2 em `line` sobre
  `surface`) e a etiqueta neutra "Folga · dia todo".
- **Estados**: carregando (esqueleto de colunas e peças, DS-01), vazio (estado de tela DS-06
  "Nenhum horário neste dia", saída "Ver a semana"), erro e sem internet (DS-06).
- **Largura**: a partir de 1024, colunas; abaixo, o app troca para a lista do celular (não
  é variante deste componente).

### `HAgendaEntry`

Uma peça da agenda. Na linha do tempo, altura = duração na escala, com 2 de folga; na
lista do celular, altura mínima de 56.

| Variante | Fundo e borda | Conteúdo |
|---|---|---|
| marcado | `white`, borda `line`, filete de 4 na cor do salão | nome (14/20, 600, `ink`), "15:00 · Escova modelada" (12/16, `muted`), ícone de presença no canto |
| já atendido | `offWhite`, borda `line`, filete `taupe` | nome em `plum` 500, visto em `muted` |
| sem fechar | como marcado, filete `warning` | etiqueta de atenção "Sem fechar" |
| faltou | como já atendido, sem filete | etiqueta neutra "Faltou" |
| cancelado | sem fundo, borda tracejada `taupe` | nome em `muted`, etiqueta neutra "Cancelou fora do prazo" (só quando foi fora do prazo) |
| limpeza | hachura `line` sobre `surface`, raio 8 | "Limpeza" em `muted` sobre uma pílula `surface` |
| bloqueio | `line` | cadeado e "Bloqueado" em `plum`, recado em `ink` |
| ocupado em outro lugar | `offWhite`, borda tracejada `taupe` | "Ocupado" e "em outro lugar", sem nenhum detalhe |

- **Presença**: confirmada = círculo com visto em `success`; sem resposta = ampulheta em
  `warning`; não pedida = sem ícone.
- **Marcas** (etiquetas de 20 dentro da peça, de 24 no detalhe): atenção (o salão decide
  algo) para "Sem fechar", "Fora da jornada", "Profissional desativada" e "Serviço fora do
  ar"; neutra (o que aconteceu) para "Cancelou fora do prazo", "Remarcou fora do prazo",
  "Faltou", "Fechado sozinho" e "Conta excluída".
- **Texto inteiro, nunca reticências**: nome e serviço quebram em quantas linhas precisarem
  ("09:30 · Design de / sobrancelhas"). Peça curta: abaixo de 72 de altura, com marca, a
  etiqueta toma o lugar da segunda linha; sem marca, nome e segunda linha. Se ainda assim o
  texto quebrado não couber, saem linhas inteiras de baixo para cima (marca, depois
  serviço); o nome fica sempre. O widget mede o texto para decidir, em vez de recortar.
- **Estados**: repouso; escolhido (painel aberto: borda 1,5 `raspberry` e `shadowAction`,
  em todas as peças do mesmo agendamento); foco (`focusRing`); desligado sem internet (as
  ações do detalhe, não a peça).

### `HAgendaWeekCell`

Uma profissional num dia da semana.

- **Conteúdo**: até 3 linhas "09:00 Fernanda L." (marca de 14 à esquerda: ponto de 6 na cor
  do salão, `taupe` no passado e em "Ocupado"), "+2 horários" em `raspberry`, e embaixo a
  ocupação: barra de 4 (trilho `line`, preenchimento `plum`, `taupe` no passado) com "6 de
  9 h ocupadas".
- **Nome sempre na forma curta e inteiro**: primeiro nome e a inicial do sobrenome
  ("Fernanda L.", "Tatiane S."), os dois sempre juntos na mesma linha, nunca com
  reticências. A coluna do nome quebra para a linha de baixo se precisar; quando as linhas
  quebradas não cabem na célula, a célula mostra menos horários e o "+N horários" conta os
  que ficaram de fora. Na grade de 1280, a coluna das profissionais tem 168 e cada dia
  cerca de 150, o que deixa "Fernanda L." numa linha só.
- **Variantes**: dia de trabalho; passado (texto em `muted`); salão fechado e folga (hachura
  com a etiqueta neutra "Fechado" ou "Folga"); com sem fechar (o ícone de atenção ocupa o
  lugar do ponto, sem empurrar o nome).
- **Cabeçalho do dia** (parte da grade): "SEX" em sobrelinha e o número; hoje com o anel de
  1,5 em `plum`, como no calendário da CLI-31.
- **Interação**: a célula inteira é um botão que abre o dia daquela profissional; foco com
  o anel para dentro.

### `HSidePanel`

Painel responsivo do detalhe e das ações.

- **Tela larga** (1024 ou mais): preso à direita, abaixo da barra do topo, 408 de largura,
  `surface`, borda esquerda `line` e a sombra do cartão voltada para a esquerda; topo de 64
  com o título (16, 600) e fechar (48); rodapé fixo com as ações, separado por `line`. A
  agenda continua visível e rolável ao lado; Bloquear, Cancelar e a falta abrem no mesmo
  painel.
- **Celular**: vira a folha inferior do DS-05 (alça, raio 28, fundo escurecido a 46%), com o
  rodapé de ações a 34 da borda.
- **Regras de fluxo**: enquanto envia, fechar, Esc e os campos ficam desligados (regra 13);
  falha mantém o recado e o motivo; aberto por link sem a agenda embaixo, fechar leva à
  agenda daquele dia (regra 15).
- **Estados**: carregando (esqueleto do cabeçalho e de três linhas), erro (aviso DS-06 com
  "Tentar de novo"), não encontrado (horário de outro salão ou fora do alcance).

## Perguntas ao dono sobre as telas

1. **Nome do app na tela**: o topo mostra o nome "Horélia" com a etiqueta "Negócios" ao
   lado. Fica assim, ou só o nome?
2. **Semana**: a grade é profissional × dia, com até três horários e a ocupação de cada um
   (visão de quem organiza a equipe). Prefere a semana de uma profissional por vez, com as
   horas na vertical?
3. **Escala do dia**: com mouse, cabe das 09:00 às 18:00 sem rolar, e um horário de 30 min
   fica baixo (31). Mantém, ou prefere horários mais altos e rolar mais?
4. **Legenda fixa** ao lado da agenda ("Como ler a agenda" e as marcas): fica sempre, ou só
   nas primeiras semanas (com um botão de ajuda depois)?
