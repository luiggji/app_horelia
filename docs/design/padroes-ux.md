# Padrões de UX: o polimento que vale para todas as telas

Regras que saíram da curadoria do dono (13/11/2026) e da segunda rodada de design.
Toda tela nova ou refeita passa por esta lista antes de ir para aprovação. Os valores
exatos (cores, tamanhos, raios, sombras) e a lista de componentes estão em
[`design-system.md`](design-system.md).

## 1. Tamanho e estrutura

- Toda tela é desenhada em **390 × 844**, no tamanho real do celular. Nada esticado: uma
  tela que rola mostra o primeiro "andar" completo, e o resto é continuação.
- Área segura: 47 px livres no topo e 34 px embaixo. Sem barra de status desenhada.
- Margem lateral de 24 px em telas de leitura e de 20 px em listas.
- **Um botão principal por tela**, em pílula de 52 px, no rodapé quando é passo de fluxo.
- **Nada fixo no rodapé encosta na borda da tela nem na barra do sistema.** No celular do
  desenho, a ação fica 34 px acima da borda. No app, a regra é uma só
  (`HoreliaSpacing.bottomAction`): 24 quando o app termina acima da barra do sistema (boa
  parte dos Android), os mesmos 34 quando há uma barra de gestos fina por baixo do app, e
  a barra inteira quando ela é mais alta que isso. Dentro de uma barra com fundo próprio
  (a de ações), o mínimo é 12.
- Nunca desenhar teclado do sistema nem teclado numérico.

## 2. Topo das telas

| Tipo de tela | Topo |
|---|---|
| Início | só o nome "Horélia" (o desenho do nome, com 24 px de altura), sem o símbolo; sino e foto de perfil. Para convidada, "Entrar" no lugar do sino e da foto |
| Abas (Agendamentos, Descobrir, Favoritos, Perfil) | só o título da aba, em Playfair. No Descobrir, a troca Lista / Mapa fica na mesma linha, à direita |
| Telas internas | seta de voltar e, se precisar, o título em Montserrat 16 |
| Passos de fluxo | seta de voltar, "Passo X de 3" e barra de progresso |

Dentro do app, a marca aparece só pelo nome "Horélia", sem o símbolo (decisão do dono).
O símbolo fica no ícone do app, na splash, no carregamento e no exemplo de notificação.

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

- A capa abre a tela inteira, só com um escurecido neutro embaixo para o texto ter
  leitura. Sobre ela ficam o logo (ou as iniciais) num círculo branco com anel na
  **cor do salão**, o nome em Playfair branco e a frase do salão. O conteúdo sobe por
  cima, com cantos arredondados. Voltar, compartilhar e favoritar ficam em círculos
  brancos sobre a foto.
- A cor do salão **não preenche o banner** nem nenhuma área grande. A primeira versão
  fundia a capa com a cor e o dono achou forçado.
- Logo abaixo da capa: nota do lugar com distância, "Aberto · fecha às 19:00" e
  "Como chegar".
- Quatro abas: Serviços, Equipe, Avaliações e Sobre. Ao rolar, o topo vira uma barra
  com voltar, o nome e as abas, sempre fixos.
- **Identidade do salão (folha DS-02):** a cor do salão aparece só em detalhes: anel
  do logo e das fotos da equipe, tracinho ao lado de cada categoria, borda da resposta
  do salão nas avaliações, a frase do salão na aba Sobre e um filete no alto do cartão
  do agendamento. Nunca vira botão nem fundo. Botões, seleção, abas, chips e navegação
  são sempre da Horélia.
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
- Profissional: **um serviço por tela**, como no app de referência. No alto, o serviço
  da vez (foto, duração, preço e "Serviço 1 de 2"). Depois, "Sem preferência" e um
  cartão grande por profissional, com foto, especialidade e o próximo horário. Com mais
  de um serviço, "Continuar" leva ao serviço seguinte antes de ir para o dia.
- Dia: **calendário do mês inteiro**, com setas para trocar de mês. Cada dia leva uma
  bolinha de vagas (com vagas, poucas vagas, lotado), com legenda. Dias passados e dias
  fechados aparecem apagados; hoje tem contorno e o dia escolhido fica em framboesa.
- Horário: abaixo do calendário, o dia escolhido por extenso com a contagem de horários
  livres e os chips em quatro colunas, agrupados por período (manhã, tarde, noite).
- O rodapé mostra o que já foi escolhido (dia, hora e quando termina) e o botão do
  passo.
- Revisão e "Horário marcado": cartão com o logo do salão e um filete na cor dele, o
  roteiro com a hora de cada serviço e o total com o valor ao lado do R$. Sem
  pagamento: "Você paga no salão".
- Dia lotado, lista de espera e horário indisponível sempre dizem o motivo e oferecem os
  horários mais próximos.

## 6.3 Agendamentos

- Duas abas em pílula: Próximos e Anteriores.
- Cartão de próximo horário: bloco da data à esquerda (dia da semana, dia e mês), hora
  e duração, salão, serviços e o estado em selo ("Confirmado", "Aguardando o salão").
  O logo do salão aparece pequeno, com o anel na cor dele. A lista de espera aparece à
  parte, com "Sair".
- **Confirmar presença:** quando o salão pede, o cartão ganha um rodapé com "Você vem?"
  e o botão "Confirmar presença"; no detalhe, o mesmo pedido aparece numa faixa rosa
  bebê. Depois do toque, o selo vira "Presença confirmada".
- Cartão de anterior: salão, data, serviço, profissional e valor, com "Agendar de novo"
  e "Avaliar" (ou "Você avaliou" com a nota). Cancelado aparece com selo neutro.
- Detalhe do horário: o mesmo cartão do "Horário marcado", "Como chegar", o lembrete com
  "Alterar", "Pôr no calendário do celular" e o link discreto de WhatsApp. No rodapé,
  o prazo para mudar e os botões "Cancelar" (contorno) e "Remarcar" (principal).
- Cancelar é uma folha inferior, nunca um alerta seco. A ação principal é sempre a que
  preserva o horário: dentro do prazo, "Manter meu horário" (cheio) e "Cancelar
  agendamento" em contorno vermelho; a folha explica para onde vai a vaga e pede o
  motivo (opcional). Fora do prazo, avisa com cor de alerta, põe "Remarcar" como ação
  principal e deixa "Cancelar mesmo assim" em contorno vermelho. Só a ação que cancela é
  vermelha.
- Remarcar usa o mesmo calendário do agendar, com o horário atual lembrado no alto e
  "Mesmos serviços e equipe" no rodapé.
- Avaliar: cinco estrelas grandes com a palavra da nota, chips do que ela gostou,
  comentário e fotos opcionais. A nota é do lugar, não da profissional.
- Lembrete: folha com 24 h, 6 h, 2 h e 30 min antes.

## 6.4 Favoritos, notificações e perfil

- Favoritos usa o cartão de lugar da busca, com o coração preenchido e o próximo
  horário. Vazio: ilustração, uma frase e "Descobrir lugares".
- Notificações: lista por período (Hoje, Esta semana), ícone por tipo, ponto em
  framboesa nas não lidas e, quando a notificação pede ação, o botão dentro dela
  ("Quero a vaga").
- Perfil: foto, nome e e-mail no alto; depois grupos de linhas com ícone e seta. O
  convite para a Horélia Negócios fica num cartão ameixa, e "Sair da conta" é um
  link no fim. Convidada vê um cartão "Entrar ou criar conta" no lugar dos dados.
- Meus dados: nome e celular com WhatsApp editáveis; e-mail travado, com cadeado; e as
  formas de entrar que estão ligadas.
- Preferências: confirmações e lembretes aparecem travados, com cadeado ("fazem parte
  do agendamento"). Novidades e ofertas começam desligadas. Os canais (app, WhatsApp e
  e-mail) ficam separados do tipo de aviso. O horário de silêncio é dito em uma linha.
- Privacidade: no alto, uma frase clara sobre o que a Horélia guarda. Excluir a conta
  fica aqui, em vermelho, e abre uma tela que lista o que acontece antes de pedir a
  confirmação. O botão principal dessa tela é vermelho e "Manter minha conta" é o link.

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
- Nada abaixo de 12 px. Tamanhos só da escala: 12, 14, 16, 18, 22, 28, 30, 32 (os
  estilos de texto, com nome, estão em [`design-system.md`](design-system.md)).
- Datas de exemplo no ano corrente, preços no formato R$ 85,00.
