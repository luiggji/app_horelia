# Design system da v2: app da cliente

Valores e componentes finais das telas V2. É daqui que sai o pacote `horelia_ui` no
Sprint 0: cada token desta página vira uma constante, e cada componente vira um widget
com teste golden. Nenhuma tela escreve cor, tamanho ou raio na mão.

- **Onde ver desenhado:** canvas "Horélia · telas do app da cliente", página
  "V2 · Design system" (https://claude.ai/artifact/8YBMuX58HQuk2AXhcEfxSM).
- **Código das folhas:** `fontes/claude-design-v2/V2-DS-*.dc.html`.
- **Regras de uso tela a tela:** [`padroes-ux.md`](padroes-ux.md).

| Folha | Conteúdo |
|---|---|
| DS-00 Fundamentos | cor, texto, espaço, forma, sombra, ícones, marca e movimento |
| DS-01 Carregamento | carregador da marca, esqueleto, botão carregando, quando demora |
| DS-02 Identidade do salão | o que o salão escolhe e onde a cor dele aparece |
| DS-03 Ações e campos | botões, campos, chips, etiquetas e peças de escolha |
| DS-04 Cartões e listas | lugar, serviço, profissional, horário, linhas, notificação, avaliação |
| DS-05 Navegação e estrutura | tipos de tela, topos, barras de baixo, folha, calendário |
| DS-06 Estados e avisos | vazio, sem internet, erro, avisos, situações e tom de voz |

## 1. Como foi montado

Os valores saíram de uma conferência das 60 telas V2 e das duas folhas que já existiam
(16/11/2026), não de memória.

| O que foi conferido | Encontrado nas telas | Fica no sistema |
|---|---|---|
| Cores | paleta respeitada; extras só em exemplos de salão e ilustrações | 18 tokens |
| Tamanhos de texto | 12, 14, 16, 18, 22, 28, 30, 32, mais um 20 e um 26 soltos | 11 estilos |
| Raios | 26 valores (a maioria é pílula de alturas diferentes) | 6 tokens |
| Sombras | 37 variações pequenas | 6 tokens e o halo de foco |
| Espaços | passo de 4, com 6, 10 e 14 dentro de componentes | 7 passos e 3 meios-passos |

Corrigido nas telas durante a conferência:

- O logo pequeno do salão aparecia preenchido com a cor dele em 12 telas dos fluxos C e
  D. Agora é sempre círculo branco com anel e iniciais na cor do salão.
- O nome do salão sobre a capa estava em 26 e passou para 28; a frase do salão na aba
  Sobre estava em 20 e passou para 22. Os dois tamanhos agora são da escala.
- As miniaturas do portfólio na aba Equipe estavam com raio 10; passaram para 12.

Fica para a implementação: as variações de sombra e os raios de 18 em cartões soltos
sobre mapa e ilustrações são arredondados para o token mais próximo.

## 2. Tokens

### Cor

| Token | Hex | Uso | Texto sobre fundo claro |
|---|---|---|---|
| `raspberry` | `#B63B64` | botão principal, link, seleção, o que está ativo | sim, 5,1:1 |
| `raspberryPressed` | `#A03458` | botão principal enquanto é tocado (novo) | branco por cima, 6,7:1 |
| `plum` | `#6B3B52` | títulos, ícones, nomes | sim, 8,1:1 |
| `babyPink` | `#FAD8E2` | etiquetas, avisos, fundos pequenos de destaque | ameixa por cima, 6,7:1 |
| `lilac` | `#C9A1D9` | só enfeite, nas ilustrações | nunca, 2,0:1 |
| `taupe` | `#C9A7A3` | borda de campo, alça da folha, opção vazia | nunca, 2,0:1 |
| `offWhite` | `#F8F5F2` | fundo das telas | |
| `ink` | `#45243A` | texto de leitura | sim, 12,3:1 |
| `muted` | `#7A5A67` | texto de apoio, legenda, ícone secundário | sim, 5,5:1 |
| `surface` | `#FFFDFB` | cartões, campos, barras, folhas | |
| `line` | `#EBDDDC` | divisores, borda de chip, trilho, botão desligado | |
| `white` | `#FFFFFF` | texto sobre framboesa e sobre foto | |
| `success` / `successBg` | `#2F6B4F` / `#E4F0E8` | deu certo, tem vaga, aberto | 5,4:1 |
| `warning` / `warningBg` | `#8A5A0B` / `#FBF0DC` | atenção: poucas vagas, fora do prazo | 5,2:1 |
| `error` / `errorBg` | `#A3262E` / `#FBE9E7` | erro de campo, cancelar, apagar | 6,2:1 |

Fora da paleta, só com valor fixo: fundo que escurece a tela atrás da folha (Tinta a
46%), esqueleto (`#EBDDDC` com brilho `#F6EEED`) e as cores oficiais dos símbolos do
Google e da Apple. A cor de cada salão vem do cadastro dele (regras na folha DS-02).

Transparência de controle travado (spec 007, pranchas da CLI-44 enviando), só para o
que não pode ser usado naquele momento:

| Token | Valor | Uso |
|---|---|---|
| `HoreliaColors.lockedOpacity` | 0,48 | desenho de um controle travado, como as estrelas para dar nota |
| `HoreliaColors.lockedIconOpacity` | 0,38 | ícone de um botão travado, como o fechar do topo |

Texto nunca usa essas transparências: continua numa cor de token com contraste AA.

### Texto

Playfair Display 600 só na marca e nos títulos de destaque; Montserrat em todo o resto.
Nada abaixo de 12. Números em Playfair usam algarismos alinhados (`lining-nums`).

| Token | Fonte e peso | Tamanho/linha | Uso |
|---|---|---|---|
| `displayLg` | Playfair 600 | 32/40 | número em destaque (a nota do lugar) |
| `displayMd` | Playfair 600 | 30/36 | frases das boas-vindas |
| `titleLg` | Playfair 600 | 28/36 | título de tela, nome do salão sobre a capa |
| `titleMd` | Playfair 600 | 22/28 | título de folha, de estado vazio, data no cartão do horário |
| `titleSm` | Playfair 600 | 18/24 | nome do salão no cartão do agendamento |
| `headline` | Montserrat 600 | 18/24 | título de seção, total em reais |
| `label` | Montserrat 600 | 16/22 | título de cartão e de linha |
| `bodyLg` | Montserrat 400 (600 em botão) | 16/24 | texto de leitura, campo, botão |
| `body` | Montserrat 400, 500 ou 600 | 14/20 | padrão do app |
| `caption` | Montserrat 400, 500 ou 600 | 12/16 | legenda, etiqueta, rótulo da barra de baixo |
| `overline` | Montserrat 600, caixa alta, +0,6 | 12/16 | rótulo curto acima de um valor |

As iniciais dentro do logo do salão são desenho, não texto: acompanham o tamanho do
círculo (8 a 22) e ficam fora desta escala.

### Espaço e medidas

- Escala: 4, 8, 12, 16, 20, 24, 32. Meios-passos 2, 6, 10 e 14 só dentro de componente.
- Tela de referência 390 × 844. Em cima, 47 livres; embaixo, 34.
- Margem lateral: 20 em listas, 24 em telas de leitura.
- Área de toque: 48 × 48 no mínimo, mesmo quando o desenho é menor (padrão do Android, que
  passa do mínimo de 44 da Apple; ADR-0018). As folhas DS ainda mostram 44.

| Peça | Medida |
|---|---|
| Botão e campo | 52 de altura (botão compacto 44) |
| Chip de filtro / de horário / etiqueta | 40 / 44 / 24 |
| Barra de topo | 56 |
| Barra de baixo | 64 + 34 |
| Barra de ação | respiro 12 em cima, 20 dos lados, 34 embaixo (ver "Rodapé" na seção 5c) |
| Linha de lista | 52 (56 com segunda linha) |
| Dia do calendário | 44 |

### Raio

| Token | Valor | Uso |
|---|---|---|
| `radiusPill` | metade da altura | botão, chip, etiqueta, busca |
| `radiusThumb` | 12 | foto pequena de serviço e de portfólio |
| `radiusField` | 14 | campo, casa do código, bloco da data |
| `radiusCard` | 16 | cartões, avisos, grupos de linhas |
| `radiusCardLg` | 20 | cartão do horário, da profissional, calendário |
| `radiusSheet` | 28 | cantos de cima da folha inferior |

Traço: 1 em divisor e borda em repouso; 1,5 em contorno de botão, item escolhido e
campo em foco; 2 a 3 em anel de foto, de logo e na aba ativa.

### Sombra

| Token | Valor | Uso |
|---|---|---|
| `shadowCard` | 0 8 24, ameixa 8% | cartões |
| `shadowRaised` | 0 12 28, ameixa 12% | cartão do horário |
| `shadowFloat` | 0 4 12, tinta 20% | botão ou cartão sobre foto e mapa |
| `shadowBar` | 0 −8 24, ameixa 6% | barras de baixo |
| `shadowSheet` | 0 −12 40, tinta 20% | folha inferior |
| `shadowAction` | 0 8 20, framboesa 24% | botão principal e item escolhido |
| `focusRing` | 0 0 0 4, framboesa 12% | campo em foco |

Ameixa é `rgba(107,59,82)`, tinta é `rgba(69,36,58)`, framboesa é `rgba(182,59,100)`.

### Ícones e movimento

- Ícones de traço 1,5, pontas redondas, sem preenchimento (a estrela da nota é a única
  cheia). 24 no topo e na barra de baixo, 20 a 22 em linhas e campos, 16 a 18 ao lado de
  texto. No app, família Phosphor. Ícone sem texto sempre tem nome para leitor de tela.
- Movimento (proposta): toque 120 ms, troca de estado 200 ms, folha e troca de tela
  280 ms. Carregador: uma volta a cada 2,4 s. Com "reduzir movimento" ligado no
  aparelho, tudo troca sem animação.

## 3. Componentes

| Componente | Variações e estados | Folha |
|---|---|---|
| Botão principal | repouso, tocado, desligado, carregando | DS-03 |
| Botão de contorno | 52 e compacto de 44 | DS-03 |
| Botão de texto | simples e com seta de "sai do app" | DS-03 |
| Botão de cancelar ou apagar | cheio, contorno e texto, sempre em vermelho | DS-03 |
| Botão de entrar com Google e Apple | fundo claro, símbolo oficial | DS-03 |
| Botão redondo | sobre foto (40), favoritar (36), filtros (52), adicionar e escolhido (36) | DS-03 |
| Campo de texto | vazio, em foco, preenchido, com erro, travado, com prefixo | DS-03 |
| Texto longo, busca, código de 6 dígitos | busca em pílula; código com estado de erro | DS-03 |
| Chip de filtro e de horário | repouso, escolhido e travado (seção 5g) | DS-03 |
| Etiqueta | situação (verde, âmbar, neutra) e neutra em rosa bebê | DS-03, DS-06 |
| Alternador, abas, passos | duas visões; seções do perfil; "Passo X de 3" | DS-03 |
| Chave, caixa de marcar, opção | ligado e desligado | DS-03 |
| Estrelas | para dar nota (5 de 38, as que faltam em taupe; travadas na seção 5g) e nota do lugar (1 estrela e o número) | DS-03 |
| Botão de ícone | 48 × 48, ícone de 24 (20 dentro de campo), com ponto de novidade; repouso e travado (seção 5g) | DS-05 |
| Cartão de lugar | foto, nome, nota, tipos, distância, próximo horário | DS-04 |
| Cartão de serviço | repouso e escolhido; "a partir de" quando o preço varia | DS-04 |
| Cartão de profissional | repouso e escolhida; "Sem preferência" | DS-04 |
| Horário marcado | na lista, cartão grande (ingresso), já passou, lista de espera | DS-04 |
| Linha de lista | com seta, que sai do app, com segunda linha, com chave | DS-04 |
| Notificação | lida e não lida; com ação dentro | DS-04 |
| Avaliação | com resposta do salão | DS-04 |
| Logo do salão e fotos de pessoas | logo de 20 a 64; profissional, cliente e iniciais | DS-04, DS-02 |
| Topo | Início, aba, tela interna, passo do agendar, perfil rolando, sobre foto | DS-05 |
| Barra de navegação | cinco abas, uma ativa | DS-05 |
| Barra de ação | com resumo, com duas ações, com um botão | DS-05 |
| Folha inferior | alça, título, texto e ações; fundo escurecido | DS-05 |
| Calendário do mês e horários do dia | com vagas, poucas, lotado, fechado, hoje, escolhido | DS-05 |
| Estado de tela | vazio, sem resultado, sem internet, erro | DS-06 |
| Aviso dentro da tela | informação, deu certo, atenção, erro, erro de campo | DS-06 |
| Aviso rápido | faixa que some sozinha, com "Desfazer" (novo) | DS-06 |
| Carregando | carregador da marca, esqueleto, botão, quando demora | DS-01 |

## 4. O que é novo nesta rodada

Estas peças não apareciam em nenhuma tela e foram definidas agora, seguindo o que já
existia. Valem como proposta até a revisão do dono.

| Peça | Definição |
|---|---|
| Botão principal tocado | fundo `raspberryPressed` e sombra menor |
| Botão principal desligado | fundo `line`, texto `muted`, sem sombra |
| Campo de texto com erro | borda `error` de 1,5 e frase com ícone embaixo |
| Aviso de erro | caixa em `errorBg`, como os outros avisos |
| Aviso rápido | faixa em `ink`, raio 16, acima da barra de baixo, some em 4 s |
| Tempos de animação | 120, 200 e 280 ms |

## 5. Definido ao construir os componentes (bloco 5)

As folhas não desenham estes detalhes; o `horelia_ui` decidiu assim, seguindo o que já
existia. Valem como proposta até a revisão do dono.

| Peça | Definição |
|---|---|
| Contorno e texto tocados | borda e texto escurecem para `raspberryPressed`; o contorno ganha fundo framboesa a 6% |
| Apagar tocado | o vermelho escurece (tinta a 18% por cima) e a sombra encolhe, como no botão principal |
| Contorno desligado | borda `line` e texto `muted`, como o principal desligado |
| Área de toque | 48 (ADR-0018): o chip de filtro (40) ganha 4 em cima e 4 embaixo; o chip de horário e o botão compacto (44), 2 e 2; o botão de texto e o de ícone têm 48 |
| Foco pelo teclado | todo componente tocável mostra o halo `focusRing` quando recebe foco pelo teclado (importa no Negócios, que roda no navegador) |
| Fonte do aparelho aumentada | o texto do botão quebra em até 3 linhas e o do chip de filtro e da etiqueta em até 2; o título da barra de topo quebra em mais linhas (`HWrapText`; a barra cresce e o controle de abas que não cabe ao lado desce para baixo do título), e a barra de baixo mostra só os ícones quando os nomes não cabem; nada termina em reticências e o leitor de tela lê o nome inteiro |
| Ícone do erro de campo | o triângulo de atenção, como na DS-03; o círculo com exclamação fica para o aviso de erro (DS-06) |
| Splash (`HSplash`, bloco 7) | a CLI-01 inteira vira um componente, para os dois apps: flor de 144 com o ponteiro girando, nome, frase e a barrinha. Com "reduzir movimento", o ponteiro para e a barrinha fica no meio |
| Relógio do carregador (`HBrandLoader`, símbolo v3a) | os ponteiros são desenhados onde o símbolo os tem: o das horas parado, o dos minutos girando a partir das 2 horas, com o traço e o miolo na proporção do símbolo (mínimo de 1,25 no carregador de 40). O ponteiro alcança 14% da largura e a pétala mais próxima fica a 17%, então ele nunca toca nas pétalas. Parado, o carregador é igual ao símbolo |

Ficaram para quando as telas pedirem: botões redondos (sobre foto, favoritar, filtros),
busca, alternador, abas, chave, opção, estrelas, os cartões de lugar, serviço e
profissional, linhas de lista, avisos e os topos de Início, passo do agendar, perfil
rolando e sobre foto.

## 5a. Fluxo A da spec 002 (primeira entrada)

Componentes que entraram com as telas CLI-02 a CLI-06, com testes de imagem em fonte normal
e 2×.

| Componente | Onde | Definição |
|---|---|---|
| `HStepDots` | boas-vindas e permissões | traço de 22 no passo atual, pontos de 6 em `taupe`; o leitor de tela lê "Foto 1 de 3" |
| `HSocialButton` | entrar | pílula clara de 52 com a marca do Google, da Apple ou o envelope do e-mail, o texto centralizado e a etiqueta "Último acesso" no canto |
| `HPhotoEntry` | entrar (CLI-03) | a tela de entrar escolhida pelo dono (`V2-CLI-03-Entrar-final-F3`): foto no alto com o título e uma linha sobre um degradê ameixa só onde há texto, e a folha branca com o nome "Horélia" em ameixa, os botões de entrar e "Continuar como convidada" em ameixa com seta. Substitui as três telas de boas-vindas (24/11/2026) |
| `HCodeField` | código | 6 caixas de 50 × 60; a ativa ganha borda framboesa e halo; com erro, fundo `errorBg` e texto `error`; aceita colar |
| `HCheckbox` | cadastro | caixa de 24 (raio 7) dentro da área de 48 |
| `HNotice` e `HTextDivider` | cadastro e entrar | caixa calma com ícone em `muted`; linha com texto no meio (o texto quebra depois de 240) |
| `HLocationIllustration`, `HNotificationsIllustration` | permissões | mapa ilustrado e os dois avisos de exemplo |
| `HBrandSymbol` | entrar | o símbolo da marca, com a exportação de 56 acima de 36 para ficar nítido em telas 3× |
| `HGlowBackground` | entrar, código, cadastro, boas-vindas | fundo off-white com o brilho rosa num canto (em cima ou embaixo) |
| `HIconBadge` | código | ícone de 24 num círculo `babyPink` de 56 |
| `HLink` | código | link de texto framboesa, 14 seminegrito, só da largura do texto, com área de 48 e ícone opcional de 16 |

Com a fonte do aparelho em 2×, a foto das boas-vindas encolhe (até 1,6 vez) para a frase
caber, e as telas de entrar, código e cadastro rolam.

## 5b. Fluxo B da spec 002 (Início e Descobrir)

Componentes que entraram com as telas CLI-10 a CLI-16, com testes de imagem em fonte normal
e 2× e testes de comportamento.

| Componente | Onde | Definição |
|---|---|---|
| `HSearchField` | Início, Descobrir, busca | pílula de 52 com a lupa; digitável na tela de busca (borda framboesa e halo com foco, botão de limpar quando há texto) ou só um atalho que abre a busca |
| `HSegmentedControl` | Descobrir | pílula clara com a opção escolhida em framboesa (Lista e Mapa); cada opção responde ao toque em 48 de altura |
| `HRoundButton` | Descobrir, mapa | círculo claro com um ícone: 52 com borda (filtros, com ponto quando há filtro ligado) ou 44 flutuando (centralizar) |
| `HFavoriteButton` | cartão de lugar | coração de contorno em ameixa; salvo, cheio em framboesa. Sobre foto, num círculo branco de 36 |
| `HPlaceCard` | Início, Descobrir | capa de 148, nome e nota, tipos de serviço e distância, próximo horário em verde. Versão compacta sobre o mapa e esqueleto para o carregamento |
| `HBrandBar`, `HAvatar` | Início | só o nome da marca, com 24 de altura (sem o símbolo: seção 5c); sino, foto ou "Entrar" à direita; a linha de baixo aparece ao rolar |
| `HNicheItem` | Início | foto redonda de 64 com anel rosa e o nome embaixo |
| `HHeroBanner` | Início | cartão ameixa de 156 com foto à direita, frase em Playfair e pílula branca |
| `HSectionHeader`, `HGroupLabel` | Início, filtros | título de seção com link à direita; rótulo de grupo com ícone e valor |
| `HCallout` | Início | caixa rosa bebê: lembrete com ícone e link, ou convite com botão |
| `HThumbCard` | Início | cartão com foto quadrada (96 ou 56), linhas de texto, etiqueta e botão |
| `HSwitchRow`, `HRangeSlider`, `HPanelSheet` | filtros | chave de 52 × 32, faixa de dois puxadores de 28 e folha com título, fechar e rodapé fixo |
| `HListGroup`, `HListRow` | busca | cartão de linhas com divisor; a linha marca em negrito o começo que combina com a busca |
| `HMapBlocks`, `HMapPin`, `HMapCluster`, `HMapUserDot`, `HFloatingPill` | Descobrir no mapa, permissão | quarteirões desenhados, marcador (38, ou 52 em ameixa com halo quando escolhido), grupo com número, "você está aqui" pulsando e pílula flutuante |

**Leitor de tela.** Um componente tocável com rótulo próprio lê só o rótulo: o conteúdo
de dentro vira desenho. Antes, links e botões com texto eram lidos duas vezes. Chave,
caixa de marcar e coração dizem o estado (ligada, marcada, salvo) no mesmo item que
responde ao toque.

## 5d. Fluxo F da spec 002 (Favoritos, Notificações e Perfil)

Componentes que entraram com as telas CLI-50, CLI-51 e CLI-60 a CLI-64, com testes de imagem
em fonte normal e 2× e testes de comportamento.

| Componente | Onde | Definição |
|---|---|---|
| `HSettingsRow` (e `.toggle`) | Perfil, preferências, privacidade | as "Linhas" da DS-04: ícone e seta, linha que sai do app, segunda linha de apoio, chave, cadeado (sempre ligado) e perigo |
| `HNotificationRow` | Notificações | ícone num círculo rosa, título, texto, quando chegou, ponto de não lida e, quando cabe, um botão compacto |
| `HProfileCard` | Perfil | foto, nome e e-mail com seta; para convidada, o nome "Horélia", o convite e o botão de entrar |
| `HPromoCard` | Perfil | cartão ameixa com chamada e seta (Horélia Negócios) |
| `HPlaceCard.row` | Favoritos | cartão deitado: foto quadrada, nome, tipos, nota e distância, próximo horário (verde só quando é hoje) e o coração |
| `HBrandWordmark` | Perfil de convidada | o nome da marca como imagem, sozinho |
| `HSocialMark` | Meus dados | a marca do Google ou da Apple sozinha, para dizer por onde a conta entra |
| `HAlert` | excluir conta, avisos | os avisos da DS-06: informação, sucesso, alerta e erro |
| `HToast`, `HToastBar` | salvar, sair | o aviso rápido da DS-06, que some sozinho |

## 5b2. Fluxo C da spec 002 (perfil do lugar)

Componentes que entraram com as telas CLI-20 a CLI-25, com testes de imagem em fonte normal e
2× e testes de comportamento. A identidade do salão segue a DS-02: a cor do salão só em
detalhes.

| Componente | Onde | Definição |
|---|---|---|
| `HTabs` | perfil do lugar | abas de texto com o traço framboesa na escolhida; 48 de altura para o toque (a prancha tem 44) |
| `HServiceCard`, `HAddButton` | aba Serviços | foto, nome, duração e preço ("a partir de" quando há opções), com o botão redondo de adicionar, que vira marcado |
| `HOptionRow`, `HInlineNote` | detalhe do serviço | opção com duração e preço à direita (escolha única ou adicional) e o aviso "Antes de vir" |
| `HProfessionalCard`, `HProfessionalOption`, `HPortfolioThumb` | aba Equipe, perfil da profissional | foto com anel na cor do salão, especialidades, próximo horário e miniaturas do portfólio; a versão de escolha serve ao fluxo D |
| `HStars`, `HRatingLine`, `HRatingSummary`, `HReviewCard` | aba Avaliações | estrelas só para ler, a nota em linha, o resumo com as barras de 5 a 1 e a avaliação com fotos e a resposta do salão (borda na cor do salão) |
| `HInfoRow`, `HInfoPill` | aba Sobre | linha de informação (horário, endereço, contato) e etiqueta de comodidade |
| `HPhotoButton`, `HPhotoCounter`, `HPhotoDots` | capa e foto do portfólio | botões redondos sobre foto, contador "1/4" e os pontos |
| `HSalonLogo`, `HPersonPhoto`, `HInitials` | topo e listas | logo do salão em círculo claro com anel na cor dele, foto de pessoa com anel e as iniciais |
| `HCategoryTitle`, `HSalonPhrase`, `HSalonAccent.readable` | perfil | título de categoria com o marcador na cor do salão, a frase do salão e o ajuste que escurece a cor quando ela não dá leitura |

**Texto grande.** Uma linha com link ou botão ao lado quebra para baixo em vez de espremer o
texto.

## 5b3. Fluxo D da spec 002 (agendar)

As telas CLI-30 a CLI-37 reaproveitam o calendário, os horários, o ingresso e as opções dos
outros fluxos. No `horelia_ui` entraram só a situação no ingresso (`HAppointmentTicket.status`,
sob o dia e a hora) e o ícone `team` (o `sent` saiu com o modo com aprovação).

| Peça (ainda no app) | Definição |
|---|---|
| `BookingHeader` | voltar, "Passo 1 de 3", o salão e os três traços de progresso |
| `ScheduleCalendar`, `DaySlots`, `DaySlotsHeader` | o mês e os horários do dia, os mesmos em agendar e remarcar |
| `SlotAlternatives` | horários mais próximos, cada um com "Escolher" |
| `BookingFooter` | resumo à esquerda e o botão à direita |
| `HResultBadge` (já no `horelia_ui`) | ícone num círculo com três pontos, no resultado (CLI-35 e CLI-37); o traço do progresso usa `HoreliaSizes.strokeProgress` |
| Passo "Qual serviço?" | quando "Agendar com {profissional}" chega sem serviço, a cliente escolhe entre os serviços que ela faz; não tem prancha |
| Cartão de notificações | na tela "Horário marcado", para quem nunca respondeu, pede a permissão uma vez, com "Agora não"; usa a ilustração da CLI-06; não tem prancha |

**Texto grande.** A etiqueta "Serviço 2 de 2" e o link "Trocar" descem para a linha de baixo.

## 5c. Ajustes depois do primeiro teste no Android

O dono instalou o app no celular e pediu estes ajustes. Valem para todas as telas.

| Assunto | Definição |
|---|---|
| Marca dentro do app | nos topos (`HBrandBar`) e na tela de entrar aparece só o nome "Horélia". O símbolo fica no ícone do app, na splash, no carregamento e no exemplo de notificação |
| Ícone do app | símbolo sobre fundo rosé forte em degradê (`roseForte`: #FBE6EA, #F3C3D0, #E6A1B7; o dono recusou o ameixa e, comparando os tons, escolheu o forte), ocupando 82% da moldura (antes 62%), com folga na máscara redonda. O fundo é uma constante em `tools/design/build_brand.cjs` (`ICON_BACKGROUND`) |
| Splash (`HSplash`) | a splash do sistema mostra só o fundo off-white (sem o símbolo, em todos os Android e no iPhone); o app toca a entrada inteira desde o primeiro quadro: a flor abre, o ponteiro gira, o nome, a frase e a barrinha aparecem (900 ms). Fica no mínimo 2 s e a primeira tela entra esmaecendo (360 ms, `HoreliaMotion.screenFade`). Com "reduzir movimento", aparece inteira e parada |
| Até a borda | o app desenha atrás das barras do sistema (`HoreliaSystemUi.light`: barras transparentes, ícones escuros, sem véu de contraste). O fundo da barra de abas vai até a borda de baixo, e o espaço abaixo dos itens é o do aparelho: barra de 3 botões, de gestos ou iPhone |
| Abas com fonte muito grande | quando os nomes não cabem, só os ícones; o nome fica no leitor de tela e aparece ao segurar o dedo; a aba escolhida ganha um traço framboesa de 16 × 3 sob o ícone |
| Confirmar exclusão | folha "Excluir a sua conta?" com o código de 6 dígitos enviado ao e-mail e "Sim, excluir" em vermelho; trava enquanto exclui |
| Rodapé | o último elemento embaixo (borda do botão fixo, da folha ou os nomes das abas) fica na altura da borda que o celular reserva, nunca a menos de 16 da borda: borda 0 → 16; 16 → 16; 24 → 24; 34 → 34; 48 → 48 (`HoreliaSpacing.bottomAction(context)`). Antes eram 24 a 58. Cada aba mantém pelo menos 48 de toque, sempre acima da barra de 3 botões do Android: nesses celulares os nomes das abas ficam a 58 da borda, para o toque não cair nos botões do sistema |
| Cadastro | saíram as duas caixas de marcar: "Quero receber novidades e ofertas" e "Tenho 18 anos ou mais". Não há idade mínima; o aceite dos termos é a frase da tela de entrar |

## 5e. Fluxo E da spec 002 (meus agendamentos) e o calendário

Componentes que entraram com as telas CLI-40 a CLI-46, com testes de imagem em fonte normal e
2× e testes de comportamento. O calendário e os horários servem também ao fluxo D.

| Componente | Onde | Definição |
|---|---|---|
| `HMonthCalendar` | remarcar (e agendar) | o mês inteiro, com bolinha de vagas em cada dia, hoje, o dia já marcado e o dia escolhido; setas para trocar de mês. As linhas têm 48 de altura para o toque, 8 a mais que na prancha |
| `HTimeSlotGroup` | remarcar (e agendar) | horários por período (manhã, tarde, noite), de 4 a 2 colunas conforme o tamanho da fonte |
| `HAppointmentCard` | Agendamentos | próximo horário: data em destaque, hora e duração, salão, serviços e situação, com o rodapé "Você vem?" |
| `HPastAppointmentCard` | Agendamentos, anteriores | horário que já passou, com link e botão compacto |
| `HWaitlistCard` | Agendamentos | item da lista de espera, com contorno tracejado |
| `HAppointmentTicket` | detalhe (e horário marcado) | "ingresso" com o filete na cor do salão |
| `HRatingInput` | avaliar | cinco estrelas tocáveis, com a palavra da nota embaixo |
| `HOptionGroup`, `HRadioMark` | cancelar, lembrete | lista de escolha única |
| `HPlaceMonogram` | cartões e detalhe | logo ou iniciais do salão num círculo, de 20 a 64; escurece a cor do salão quando ela não dá leitura |
| `HDashedBox`, `HDashedLine` | lista de espera, ingresso | contorno e linha tracejados |

`HSegmentedControl` ganhou a opção de ocupar a largura toda, e `HBottomSheet.show` a de abrir
por cima da barra de abas.

## 5f. Acabamento da spec 002 (peças unificadas)

As frentes paralelas criaram peças diferentes para o mesmo trabalho. O acabamento deixou uma
por função; as telas não mudaram, salvo onde duas peças iguais apareciam diferentes.

| Mudança | Antes | Agora |
|---|---|---|
| Logo do salão | `HSalonLogo` e `HPlaceMonogram`, com anel e iniciais de tamanhos diferentes | só `HSalonLogo`, com as medidas das pranchas (iniciais 18 no logo de 44) |
| Aviso dentro da tela | `HInlineNote` e `HAlert` | só `HAlert` |
| Escolha única | `HOptionRow` e `HOptionGroup`, cada um com a sua bolinha | `HOptionGroup` montado sobre `HOptionRow`, uma bolinha só; a marca pode ficar à direita (`markAtEnd`) |
| Linha com ícone e seta | `HSettingsRow`, `HInfoRow` e uma linha própria no detalhe do agendamento | só `HSettingsRow`, com a versão `compact` (texto de 14, das telas Sobre e detalhe), detalhe no título, título em negrito e link à direita. `HSwitchRow` (filtros) e `HListRow` (busca) continuam, por serem desenhos diferentes |
| Foto e folha | sombra sobre foto, borda da folha e brilho rosa feitos tela a tela | `HPhotoScrim` (em cima e embaixo), `HSheetEdge` e `HGlow` |
| Texto grande | cinco limites diferentes | `HoreliaTextScale.isLarge`, com um limite só (1,3×) |
| Erro e convidada | o mesmo bloco repetido em cada tela | `FailureView` e `AccountOnlyView` no app, nas telas sem variação própria |
| Medidas soltas | véu de toque e pequenos ajustes digitados na tela | `HoreliaColors.pressed`, `HoreliaSpacing.s2` e `onFirstLine()` |

Saíram também `HBrandSymbol` (sem uso desde a marca só com o nome) e `HoreliaIcons.sent`.
Depois do teste no celular do dono entraram: `HDelayedLoading` (o esqueleto só aparece se a resposta passar de 300 ms, `HoreliaMotion.loadingDelay`; tela que está entrando mostra o esqueleto na hora, nunca em branco) e o `ContentSkeleton` do app. O carregador da marca fica só na splash. **Regra: nenhum texto cortado com reticências.** Em celulares de 360 de largura, o calendário do mês usa parte da margem da tela (`HMonthCalendar.marginFor`) para manter cada dia com 48 de toque, e os chips de horário usam 8 de respiro lateral. Nome, serviço, endereço e título quebram para a linha de baixo ou reduzem um pouco para caber; só o texto que a cliente digita na busca pode terminar em reticências.
No fechamento entraram `HoreliaSkeletonSizes` (as alturas dos esqueletos e da folha que carrega)
e, no app, as variações de `FailureView` para "não encontrado" e para uma segunda ação. Todas
as telas de erro e de convidada usam `FailureView` e `AccountOnlyView`. Entre seções das
preferências de notificação o espaço é 20 (`s20`).
Entrou `HCheckMark`, a marca de "feito" das caixas e opções. Hora ("09:00"), data curta ("2
de mai.") e situação do agendamento são escritas do mesmo jeito em todas as telas.

## 5g. Spec 007: controle travado (CLI-44 enviando)

Enquanto a avaliação é enviada, as pranchas mostram as estrelas, os chips e o fechar
esmaecidos. `HChip`, `HRatingInput` e `HIconButton` ganharam o estado travado
(`disabled: true`), opcional: quem não o usa fica como antes, com as mesmas goldens.

| Peça | Travado |
|---|---|
| Chip escolhido | fundo e borda `babyPink`, texto `plum` (6,7:1), sem sombra |
| Chip não escolhido | fundo `surface`, borda `line`, texto e ícone `muted` (6,0:1) |
| Estrelas para dar nota | as dadas em framboesa e as que faltam em taupe, ambas a `lockedOpacity` (0,48); a palavra da nota embaixo não muda |
| Botão de ícone | o ícone (e o ponto de novidade) a `lockedIconOpacity` (0,38), também quando não tem ação (como a seta de mês anterior do calendário): uma aparência só de desligado |

Regras:

- **O texto de um chip continua legível (AA).** Por isso o chip troca de cor em vez de
  esmaecer a 0,48 como na prancha, onde o branco sobre o framboesa claro não passaria de AA.
- Estrelas e botão de ícone esmaecem pela transparência: são desenho, e a informação segue
  na palavra da nota e no nome lido pelo leitor de tela.
- Travado não recebe toque nem foco do teclado, qualquer que seja a ação passada. O leitor de
  tela anuncia o controle como desligado, sem ação de tocar, e mantém o nome e o estado
  (escolhido, nota marcada).
- Campo de texto e caixa de marcar seguem com o travado que já tinham.

## 5h. Spec 005: agenda do salão (Horélia Negócios na web)

Quatro componentes do `horelia_ui` para as telas NGW-03 e NGW-04, aprovadas pelo dono em
26/11/2026. A especificação completa (medidas, textos lidos pelo leitor de tela e a
revisão das pranchas) está em
`specs/005-agenda-e-agendamento/contracts/componentes-agenda.md`. As medidas ficam todas
em `HAgendaScale` (`packages/horelia_ui/lib/src/components/agenda_layout.dart`): mudar
uma é mudar uma linha. Goldens em fonte 1,0 e 2,0 em `packages/horelia_ui/test/`.

A cor do salão entra como parâmetro e só pinta o filete do horário marcado, o ponto da
semana e o anel das fotos (regra da opção B, DS-02).

| Componente | Variações e estados |
|---|---|
| `HAgendaTimeline` | o dia em colunas, uma por profissional; calha das horas de 56, cabeçalho de 64 (foto de 36 com anel); escala de 66 por hora com mouse e 96 com toque (30 min viram 48, ADR-0018); linha do agora em `raspberry` com a hora numa pílula; folga do dia inteiro com a hachura e a etiqueta; carregando com `HAgendaTimelineSkeleton` (vazio, erro e sem internet são o estado de tela DS-06, na tela) |
| `HAgendaEntry` | uma peça da agenda: marcado, já atendido, sem fechar, faltou, cancelado, limpeza, bloqueio, ausência (folga, férias) e ocupado em outro lugar; presença confirmada (visto em `success`), sem resposta (ampulheta em `warning`) ou não pedida; marcas de atenção e neutras; repouso, escolhido (borda 1,5 `raspberry` e `shadowAction`) e foco (`focusRing`); na lista do celular, altura mínima de 56 |
| `HAgendaWeekCell` | uma profissional num dia da semana: até 3 linhas ("09:00 Fernanda L.") com o ponto na cor do salão, `taupe` no passado e em "Ocupado", e o ícone de atenção no lugar do ponto quando ficou sem fechar; "+N horários"; a ocupação numa barra de 4 com "6 de 9 h ocupadas"; dia de trabalho, passado e fechado ou folga (hachura com a etiqueta); a célula inteira é um botão, com o anel de foco para dentro |
| `HSidePanel` | o detalhe e as ações: a partir de 1024 de largura, preso à direita com 408, topo de 64 com o título e fechar, e o rodapé fixo das ações; no celular, a folha inferior do DS-05; enquanto envia, fechar e Esc ficam desligados (regra 13) |

Regras:

- **Texto inteiro, nunca reticências** (seção 5f): nome e serviço quebram em quantas linhas
  precisarem. Quando não cabem na altura da peça, saem linhas inteiras de baixo para cima
  (marca, depois serviço) e o nome fica sempre (`HFitColumn`); o que saiu está no texto
  lido e no detalhe. Na semana, quando não cabem, a célula mostra menos horários e o "+N"
  conta os de fora.
- **Cor nunca sozinha**: cada situação tem também ícone, etiqueta ou borda (cancelado com
  borda tracejada).
- Limpeza e ocupado em outro lugar não são tocáveis; ocupado não mostra nenhum detalhe do
  outro salão.
- Abaixo de 1024 de largura, a agenda vira a lista do celular e o painel vira folha: é a
  tela que troca, não uma variante dos componentes.

## 6. Falta definir

- Tema escuro (os tokens têm nome para isso, mas não há tela desenhada).
- Como cada tela se comporta com a fonte do aparelho aumentada (os componentes já seguem a regra da seção 5).
- As palavras que acompanham cada nota de 1 a 4 estrelas (só "Adorei" está nas telas).
- Ícones próprios dos nichos (hoje os nichos aparecem como foto em círculo).
- Componentes do app Negócios: os da agenda estão na seção 5h; os das outras telas entram quando elas forem desenhadas.
