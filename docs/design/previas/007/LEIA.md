# Pranchas da spec 007: favoritos e avaliações

Pranchas das tarefas T001 a T004 de
[`specs/007-favoritos-e-avaliacoes/tasks.md`](../../../../specs/007-favoritos-e-avaliacoes/tasks.md),
para a aprovação do dono antes das telas.

- **Fontes:** `docs/design/fontes/claude-design-v2/`, no mesmo formato das V2, registradas no
  `canvas.json`. As pranchas ajustadas são arquivos novos com `-007` no nome, numa linha
  "Ajuste da spec 007" embaixo da prancha aprovada (páginas V2 B, C e E). A prancha aprovada
  não foi mexida: aprovado o ajuste, a `-007` passa a valer no lugar dela.
- **Prévias:** os PNGs desta pasta, em 1x (390 × 844 no celular e 1280 × 800 na web),
  gerados com `node tools/design/render_v2.cjs V2-CLI-13 V2-CLI-24 V2-CLI-44 V2-NGW-05`.
  Os arquivos `-antes.png` são as pranchas aprovadas, para comparar.

## NGW-05 Avaliações do salão (nova, Horélia Negócios na web)

| Prévia | O que mostra |
|---|---|
| `NGW-05-Avaliacoes.png` | Visão da dona: item "Avaliações" no topo, ao lado de "Agenda", com o número das sem resposta; filtro "Todas 128" e "Sem resposta 3"; cartões das mais novas para as mais antigas com iniciais, "Juliana M.", data, serviço, estrelas, destaques, texto, fotos e a marca "Sem resposta"; "Responder" e "Pedir análise"; resposta com a borda na cor do salão, "Editar resposta" e "Apagar resposta"; ao lado, a nota com as barras, "As clientes destacam" e "Como funciona" |
| `NGW-05-Responder.png` | Painel ao lado (como o detalhe da NGW-04) com a avaliação, o campo com contador de 500, o aviso de que a cliente fica sabendo e "Publicar resposta" |
| `NGW-05-Folhas.png` | Regra 13 na resposta: publicando (tudo travado, anel no botão), falha (o texto fica) e "Apagar a resposta?" |
| `NGW-05-Pedir-analise.png` | Diálogo com os seis motivos; "Outro motivo" com a nota obrigatória e o erro; enviando |
| `NGW-05-Cartoes.png` | Resposta publicada com o aviso rápido; análise pedida; análise mantida; tirada do ar com o motivo; uma foto tirada do ar; a nota com menos de 3 avaliações ("As clientes veem a nota a partir de 3 avaliações") |
| `NGW-05-Estados.png` | Carregando, vazio, "Tudo respondido" (filtro Sem resposta vazio), sem internet, erro e carregando mais ao rolar |
| `NGW-05-Profissional-celular.png` | A profissional no celular: a mesma lista sem nenhum botão, com o aviso "Só a dona e a gerência respondem às avaliações" |

## CLI-44 Avaliar atendimento (ajustada)

| Prévia | O que mostra |
|---|---|
| `CLI-44-Avaliar-atendimento-007.png` | O topo da tela, com o contador de 500, a linha "Fotos (opcional, até 3)" e a frase nova do nome |
| `CLI-44-Avaliar-fotos-007.png` | Rolada: uma foto enviada, uma subindo (62%), uma que não subiu com "Tentar de novo" e "Tirar"; a autorização desmarcada e o botão desligado com o motivo |
| `CLI-44-Avaliar-enviando-007.png` | Enviando: estrelas, destaques, texto, fotos, autorização e o fechar travados; anel no botão |
| `CLI-44-Avaliar-erro-007.png` | Falha no envio: o aviso de erro do DS-06 e tudo o que ela fez continua na tela |
| `CLI-44-Avaliar-ja-avaliou-007.png` | "Você já avaliou", com a avaliação dela e "Apagar avaliação" |
| `CLI-44-Avaliar-apagar-007.png` | A confirmação de apagar |
| `CLI-44-Avaliar-ainda-nao-007.png`, `-prazo-007.png`, `-nao-encontrado-007.png` | Os três estados por link, cada um com a sua saída |

**O que mudou:** a frase do nome virou "A avaliação aparece com o seu primeiro nome e a inicial
do sobrenome" e saiu de perto do botão da câmera; o texto ganhou contador; as fotos ganharam
linha própria, com progresso, "Tentar de novo" e "Tirar"; a autorização aparece só com foto; o
botão desligado diz por quê, numa linha acima dele. Os estados de envio, falha, "Você já
avaliou", apagar e por link são novos. Estrelas, palavra da nota e destaques ficam iguais.

## CLI-24 Avaliações do lugar (ajustada)

| Prévia | O que mostra |
|---|---|
| `CLI-24-Lugar-Avaliacoes-007.png` | "As clientes destacam: Pontualidade (32) · Resultado (28) · Atendimento (25)" embaixo da nota, no mesmo cartão; os destaques marcados em cada avaliação |
| `CLI-24-Lugar-Avaliacoes-poucas-007.png` | Com 2 avaliações: sem média, barras e destaques; "2 avaliações" e "A nota do lugar aparece a partir de 3 avaliações." |
| `CLI-24-Lugar-Avaliacoes-filtro-vazio-007.png` | Filtro sem resultado: "Nenhuma avaliação com este filtro." e "Ver todas" |

**O que mudou:** a linha de destaques do lugar e os destaques em cada cartão (FR-023; a prancha
aprovada não tinha); os dois estados novos. Topo, abas, filtros, cartão e resposta ficam iguais.

## CLI-13 Filtros (ajustada)

| Prévia | O que mostra |
|---|---|
| `CLI-13-Filtros-007.png` | A linha "Nota" com "4 ou mais" (escolhido) e "4,5 ou mais", logo abaixo de "Ordenar por", onde está "Melhor avaliados"; o botão conta só os lugares que passam ("Ver 6 lugares") |

**O que mudou:** só a linha nova. A folha ficou cerca de 90 px mais alta e quase cobre a tela;
em fonte grande ela já rolava.

## Componentes

Nenhum componente nem token novo. Usei os que já existem: abas (`HTabBar`) no topo do
Negócios, segmento de filtro com o número, caixa de marcar (`HCheckbox`), lista de escolha
(`HOptionGroup`), avisos (`HAlert`), aviso rápido (`HToast`), anel no botão e esqueleto do
DS-01, ilustração de estado do DS-06 e as etiquetas da agenda. Duas montagens são novas sobre
peças antigas e merecem entrar no DS quando a tela for feita: a **miniatura de foto com
progresso e erro** (CLI-44) e o **cartão de avaliação do salão** com as ações embaixo (NGW-05).

## Dúvidas para o dono

1. **Onde fica "Avaliações" no Negócios.** O topo das NGW-01 a 04 não tinha menu. Desenhei
   "Agenda" e "Avaliações" como abas ao lado do nome do salão, com o número das sem resposta.
   Opções: (a) abas no topo, como na prancha; (b) só um item no menu da conta. Recomendo (a): a
   dona vê na hora que há avaliação esperando. A NGW-03 ganha as mesmas abas.
2. **A frase da nota para a cliente com 1 ou 2 avaliações.** A Lívia abre um salão novo e vê
   "2 avaliações" e "A nota do lugar aparece a partir de 3 avaliações." Opções: (a) mostrar a
   frase; (b) só "2 avaliações". Recomendo (a): explica por que não há estrelas e não parece
   defeito.
3. **"Sem resposta" para a profissional.** A Bianca não responde, mas o filtro aparece para
   ela. Opções: (a) manter, para ela ver o que a dona ainda não respondeu; (b) esconder o
   filtro e o número. Recomendo (a), por ser a mesma tela; (b) se a dona achar que confunde.
4. **Quem pode pedir análise depois da decisão.** Na prancha, a avaliação mantida não mostra
   mais "Pedir análise" (só "Responder"). Opções: (a) um pedido por avaliação, para sempre;
   (b) permitir um pedido novo com outro motivo. Recomendo (a) no beta; a spec só exige um
   pedido aberto por vez, então é decisão sua.
5. **O prazo da análise.** "Como funciona" diz só que a equipe da Horélia decide, sem prazo,
   porque quem analisa e em quanto tempo ainda espera você (T005). Se for "em até 2 dias
   úteis", o texto ganha o prazo.
6. **Textos.** Os motivos ganharam exemplos curtos ("Dado pessoal (telefone, endereço, nome
   completo)", "Propaganda ou link"). A palavra das notas e qualquer frase podem mudar nesta
   revisão.

## O que não foi conferido

- As pranchas foram vistas renderizadas em 1x, com as fontes do Google Fonts. Não conferi em
  fonte 200% nem com leitor de tela; os rótulos estão no código (`aria-label` nas estrelas,
  fotos e botões), mas a prova é na tela Flutter.
- Não subi nada para o Figma (o conector tem poucas leituras).
