# Padrões de UX: o polimento que vale para todas as telas

Regras que saíram da curadoria do dono (13/11/2026) e da segunda rodada de design.
Toda tela nova ou refeita passa por esta lista antes de ir para aprovação.

## 1. Tamanho e estrutura

- Toda tela é desenhada em **390 × 844**, no tamanho real do celular. Nada esticado: uma
  tela que rola mostra o primeiro "andar" completo, e o resto é continuação.
- Área segura: 47 px livres no topo e 34 px embaixo. Sem barra de status desenhada.
- Margem lateral de 24 px em telas de leitura e de 20 px em listas.
- **Um botão principal por tela**, em pílula de 52 px, no rodapé quando é passo de fluxo.
- Nunca desenhar teclado do sistema nem teclado numérico.

## 2. Topo das telas

| Tipo de tela | Topo |
|---|---|
| Início | símbolo + "Horélia" bem juntos (3 px), sino e foto de perfil (como no mockup). Para convidada, "Entrar" no lugar do sino e da foto |
| Abas (Agendamentos, Descobrir, Favoritos, Perfil) | só o título da aba, em Playfair. No Descobrir, a troca Lista / Mapa fica na mesma linha, à direita |
| Telas internas | seta de voltar e, se precisar, o título em Montserrat 16 |
| Passos de fluxo | seta de voltar, "Passo X de 3" e barra de progresso |

Proibido: logo quebrado, ícone de perfil solto, código da tela ("CLI-30") ou nome do
arquivo aparecendo na interface.

## 3. Barra inferior

Sempre fixa nas cinco abas (Início, Agendamentos, Descobrir, Favoritos, Perfil), mesmo
com a lista rolando. Some só em passos de fluxo e em folhas inferiores.

## 4. Cor: equilíbrio, não rosa sobre rosa

- **60% neutro** (off-white e branco), **30% ameixa e tinta** (texto e títulos),
  **10% framboesa** (ação e seleção).
- Rosa bebê só em destaques pontuais: um selo informativo, um aviso, o fundo de um ícone.
  Nunca em cartões inteiros, um ao lado do outro.
- **Chip não selecionado:** fundo branco com borda linha. **Selecionado:** framboesa com
  texto branco. Vale para filtros, horários e categorias, em todas as telas.
- Cartões sempre em superfície branca sobre o fundo off-white.
- O degradê rosado suave aparece em splash, cabeçalhos de boas-vindas e ilustrações.

## 5. Delicadeza com propriedade

- Título de destaque em Playfair Display 28 a 30; todo o resto em Montserrat.
- Campos de formulário com 52 px de altura, raio 14, borda taupe fina e foco em framboesa
  com um halo suave.
- Campo de busca em **pílula** (52 px, raio 26), com lupa em ameixa e sombra suave. O
  mesmo campo em todas as telas; o botão de filtros é um círculo de 52 px ao lado.
- Entrar: botões do Google e da Apple no padrão de cada marca, sobre superfície branca.
  O selo "Último acesso" marca o método usado da última vez.
- Ícones de traço fino. Ícones de nicho na tela inicial são **fotos reais em círculo**,
  para chamar atenção e deixar o app mais lúdico.
- Sombra única e suave nos cartões. Nada de borda grossa nem sombra dura.
- Selos sobre foto: no máximo um, e só quando informa algo útil para decidir.

## 6. Menos é mais no cartão de lugar

O cartão da busca mostra o suficiente para dar vontade de entrar no perfil: foto, nome,
nichos, nota, distância e o próximo horário. Preços, lista de horários e detalhes ficam
dentro do perfil.

**Filtros** abrem em folha inferior, com um botão principal que já diz quantos lugares
sobram ("Ver 8 lugares"). Não há filtro por estrelas: a nota entra só como ordem
("Melhor avaliados").

No **mapa**, o topo (título, busca e chips) é o mesmo da lista: só o miolo troca. O lugar
tocado fica com o marcador em ameixa e maior, e o cartão dele aparece embaixo, acima da
barra inferior.

## 6.1 Perfil do lugar

- A capa abre a tela e se funde com a **cor do salão**. Nessa faixa ficam o logo (ou as
  iniciais) num círculo branco, o nome em Playfair branco e os tipos de serviço. O
  conteúdo sobe por cima, com cantos arredondados. Voltar, compartilhar e favoritar
  ficam em círculos brancos sobre a foto.
- Logo abaixo da faixa: nota do lugar com distância, "Aberto · fecha às 19:00" e
  "Como chegar".
- Quatro abas: Serviços, Equipe, Avaliações e Sobre. Ao rolar, o topo vira uma barra
  com voltar, o nome e as abas, sempre fixos.
- **Identidade do salão (folha DS-02):** além do topo, a cor do salão aparece só em
  detalhes: anel das fotos da equipe, tracinho ao lado de cada categoria, borda da
  resposta do salão nas avaliações, a frase do salão na aba Sobre e a faixa do cartão
  do agendamento. Nunca vira botão. Botões, seleção, abas, chips e navegação são sempre
  da Horélia.
- **Equipe:** cada cartão mostra a profissional, o próximo horário e três fotos do
  portfólio. No perfil dela, cada foto leva o nome do serviço e abre a foto grande com
  "Agendar este serviço".
- Serviço em cartão com foto, duração e preço ("a partir de" quando varia). O "+" vira
  um visto em framboesa quando o serviço é escolhido, e o cartão ganha borda.
- Barra de baixo: com serviços escolhidos, mostra quantidade, duração, total e
  "Continuar". Em Avaliações e Sobre, um botão "Agendar". Em Equipe, cada profissional
  tem o próprio "Agendar" (contorno), sem botão de rodapé.
- Contato: um link de WhatsApp na aba Sobre, com o lembrete "Para agendar, use o app".

## 6.2 Agendar

- Três passos: profissional, dia e horário, revisão. No topo, voltar, "Passo X de 3", a
  barra de progresso e o salão (iniciais e nome).
- Profissional: uma seção por serviço, com "Sem preferência" em primeiro lugar.
- Dia: sete dias em pílulas, com bolinha de vagas (com vagas, poucas vagas, lotado) e
  legenda. Domingo fechado aparece apagado.
- Horário: chips em quatro colunas, agrupados por período (manhã, tarde, noite).
- O rodapé mostra o que já foi escolhido (dia, hora e quando termina) e o botão do
  passo.
- Revisão e "Horário marcado": cartão com a faixa do salão (cor, logo e nome), o roteiro
  com a hora de cada serviço e o total com o valor ao lado do R$. Sem pagamento:
  "Você paga no salão".
- Dia lotado, lista de espera e horário indisponível sempre dizem o motivo e oferecem os
  horários mais próximos.

## 7. Estados sempre explicados

- **Carregando:** padrão em `DS-01 Carregamento` (carregador da marca, esqueleto, botão).
- **Vazio, sem resultado, sem internet e erro** são telas diferentes, cada uma com
  ilustração, título, uma frase que explica o motivo e um botão com a saída. A cliente
  nunca pode confundir "não existe" com "a internet caiu".
- Ilustrações de estado podem ter um movimento sutil.

## 8. O que não entra na interface da cliente

- Botão de WhatsApp ou "Ligar" em destaque. O contato com o salão é um **link discreto
  de WhatsApp** na aba Sobre e no detalhe de um agendamento já marcado; agendar é sempre
  pelo app.
- Selo "Verificado" (todo salão passa pela aprovação; o selo não diferencia nada).
- Nota em estrelas por profissional (a nota é do lugar).
- Pagamento, sinal, Pix e reembolso (fora do MVP: ADR-0010).
- Selos internos do salão, pontos, clube de vantagens e chat.
- Emoji.

## 9. Texto

- Feminino, caloroso e direto. No máximo uma frase carinhosa por tela.
- Nada abaixo de 12 px. Tamanhos só da escala: 12, 14, 16, 18, 20, 22, 28, 30, 32.
- Datas de exemplo no ano corrente, preços no formato R$ 85,00.
