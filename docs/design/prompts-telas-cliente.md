# Prompts de design: telas do app Horélia (cliente)

Prompts prontos para colar no **Stitch** e no **Claude Design**. O passo a passo completo
(o que anexar, em que ordem colar, como exportar e como as telas chegam ao Flutter) está
em [`README.md`](README.md). Aqui ficam só os textos.

| Bloco | Quando colar |
|---|---|
| Prompt de abertura (base + fundamentos) | uma vez, no início do projeto, junto com os anexos |
| Fluxos A a F | um por mensagem, depois que os fundamentos estiverem certos |
| Prompt de correção | sempre que a ferramenta sair da paleta ou do padrão |

Anexos (pasta `docs/design/kit/`): `horelia-guia-visual.png`, `horelia-logo.png`,
`horelia-simbolo.png` e, se quiser, o mockup original.

---

## Prompt de abertura

Cole uma vez, no início do projeto, com os três anexos. É a base mais os fundamentos.

```text
Você vai desenhar as telas do Horélia, um app mobile brasileiro de agendamento de
serviços de beleza: cabelo, unhas, cílios, sobrancelhas, maquiagem, estética. A cliente
descobre salões e profissionais perto dela e agenda em poucos toques. O público é
feminino. O tom é acolhedor e sofisticado, nunca infantil.

FORMATO
App mobile, telas de 390 x 844, tema claro. Todo o texto da interface em português do
Brasil, falando com a cliente no feminino ("Bem-vinda", "Continuar como convidada").

CORES (use somente estas)
- Framboesa #B63B64: ações. Botão principal, links, item selecionado, aba ativa.
- Ameixa #6B3B52: títulos.
- Tinta #45243A: texto de leitura.
- Apoio #7A5A67: texto secundário e legendas.
- Off-white #F8F5F2: fundo das telas.
- Superfície #FFFDFB: cartões e folhas inferiores.
- Rosa bebê #FAD8E2: fundos de destaque, chips, selos.
- Lilás #C9A1D9: detalhes decorativos e categorias. Nunca em texto.
- Taupe #C9A7A3 e Linha #EBDDDC: bordas e divisores. Nunca em texto.
- Sucesso #2F6B4F sobre #E4F0E8. Alerta #8A5A0B sobre #FBF0DC. Erro #A3262E sobre #FBE9E7.
Texto sobre Framboesa é sempre branco. Sem degradê. Sem azul, roxo ou cinza frio.

TIPOGRAFIA
- Playfair Display, peso 600: só na marca e em títulos de destaque (28 a 32 px).
- Montserrat em todo o resto: títulos de 18 a 22 px, peso 600; texto de 14 a 16 px,
  peso 400 ou 500; legendas de 12 px. Nada menor que 12 px.

FORMA
- Grade de 4 px. Margem lateral de 20 px. 24 px entre blocos.
- Cartões com raio de 16 px e sombra muito suave (deslocamento 8, desfoque 24, Ameixa a 8%).
- Botões em pílula, com 52 px de altura. Campos com 52 px de altura e raio de 14 px.
- Chips em pílula, com 36 px de altura. Folhas inferiores com raio de 24 px no topo.
- Toda área de toque com pelo menos 44 x 44 px.

ÍCONES E IMAGENS
- Ícones de traço fino, estilo Phosphor regular, 24 px, em Ameixa. Em Framboesa quando ativos.
- Fotos reais, com luz quente e rosada, e diversidade de tons de pele e de tipos de
  cabelo: lisos, cacheados, crespos, tranças.
- Sem ilustração infantil e sem emoji.
- Marca: use o logo anexado (horelia-logo.png) e, onde couber só o ícone, o símbolo
  anexado (horelia-simbolo.png). Não redesenhe, não recolora e não invente outro símbolo.
- Siga o guia visual anexado (horelia-guia-visual.png): ele mostra a paleta, a
  tipografia e o estilo dos botões, chips, selos e cartões.

NAVEGAÇÃO
Barra inferior fixa com 5 abas: Início, Agendamentos, Descobrir, Favoritos, Perfil.
A aba ativa fica em Framboesa. As outras ficam em Apoio. As telas de fluxo (agendar,
pagar, cadastro) não mostram a barra inferior: mostram seta de voltar no topo.

REGRAS PARA TODAS AS TELAS
- Um botão principal por tela. Em passo de fluxo, ele fica fixo no rodapé.
- Preço no formato R$ 85,00. Duração como 45 min ou 1h15. Data como "sex, 13 de nov".
- Conteúdo realista, com os dados abaixo. Nada de lorem ipsum.
- Contraste de texto no nível AA.
- Dê a cada tela exatamente o código e o nome indicados. Exemplo: "CLI-10 Início".

DADOS DE EXEMPLO
- Cliente: Marina. Cidade: Santo Antônio da Platina, PR.
- Lugares: Studio Bela Flor (cabelo e unhas, nota 4,9, 128 avaliações, 450 m).
  Espaço Dália (cílios e sobrancelhas, nota 4,8, 1,2 km). Ateliê Íris (estética e
  massagem, nota 4,7, 2,3 km).
- Profissionais: Ana Paula (cabeleireira), Bianca (manicure), Carol (lash designer).
- Serviços: Escova modelada, 45 min, R$ 60,00. Manicure em gel, 1h15, R$ 85,00.
  Design de sobrancelhas com henna, 40 min, R$ 45,00. Extensão de cílios fio a fio,
  2h, R$ 150,00. Progressiva, 2h30, a partir de R$ 180,00.

PRIMEIRA ENTREGA
Antes de qualquer tela, crie a folha de fundamentos do design system, com o nome
"DS-00 Fundamentos":

1. Paleta: cada cor com nome e código.
2. Escala tipográfica: os estilos de título, texto e legenda, com tamanho e peso.
3. Botões: principal (Framboesa), secundário (contorno Framboesa), de texto. Cada um
   nos estados normal, pressionado, desabilitado e carregando.
4. Campo de texto: vazio, em foco, preenchido e com erro (mensagem abaixo do campo).
5. Chips: normal e selecionado. Chip de horário: disponível, selecionado, indisponível.
6. Cartão de lugar: foto, nome, nichos, nota com estrela, distância, próximo horário.
7. Cartão de serviço: foto, nome, duração, preço, botão de adicionar.
8. Cartão de agendamento, com selo de status em cada variação: Confirmado, Aguardando
   aprovação, Aguardando sinal, Concluído, Cancelado, Falta.
9. Barra inferior com as 5 abas. Barra de topo com voltar e título.
10. Folha inferior, diálogo de confirmação e aviso rápido (toast).
11. Estados: vazio (ícone, título, texto, botão), erro (com "Tentar de novo"), sem
    internet, e esqueleto de carregamento para lista e para cartão.

Depois dos fundamentos, vou pedir as telas em 6 fluxos, um por mensagem: A Entrada,
B Início e descoberta, C Estabelecimento, D Agendar, E Agendamentos, F Favoritos e
perfil. Use sempre os mesmos componentes dos fundamentos. Agora gere só o DS-00.
```

---

## Fluxo A: entrada e conta

```text
Desenhe o fluxo de entrada do Horélia, com 6 telas:

CLI-01 Splash
Fundo Rosa bebê. Marca Horélia no centro. Abaixo, a frase "Beleza no seu tempo".

CLI-02 Boas-vindas
Foto grande no topo: mulher sorrindo num salão claro. Título em Playfair Display:
"Agende. Cuide. Viva a sua melhor versão." Texto: "Encontre profissionais de confiança
perto de você e agende em poucos toques." Indicador de 3 páginas. Botão principal
"Criar conta". Botão secundário "Já tenho conta". Link "Continuar como convidada".

CLI-03 Entrar
Título "Bem-vinda à Horélia". Campo "Celular" com +55 e máscara (43) 99999-0000.
Botão principal "Receber código". Divisor "ou". Botões "Continuar com Google",
"Continuar com Apple" e "Entrar com e-mail". No botão do Google, um selo pequeno
"Último acesso". Esta tela também abre quando a convidada toca em "Agendar"; nesse caso,
o título é "Entre para agendar seu horário". No rodapé, texto pequeno: "Ao continuar,
você aceita os Termos de Uso e a Política de Privacidade."

CLI-04 Código de verificação
Título "Digite o código". Texto "Enviamos um código de 6 dígitos para (43) 99999-0000".
Seis caixas de dígito. "Reenviar código em 0:45". Link "Trocar número".
Faça também a variação de erro: caixas com borda de erro e a mensagem "Código
incorreto. Confira e tente de novo."

CLI-05 Completar cadastro
Título "Conte um pouco sobre você". Campos: Nome completo, CPF, Data de nascimento.
Caixa de seleção "Li e aceito os Termos de Uso e a Política de Privacidade".
Caixa separada e desmarcada: "Quero receber novidades e ofertas". Botão "Concluir".

CLI-06 Permissões
Dois passos com o mesmo layout. Passo 1: ícone de localização, título "Veja o que
está perto de você", texto "Usamos sua localização só para mostrar lugares próximos",
botão "Ativar localização", link "Agora não". Passo 2: ícone de sino, título "Nunca
perca um horário", texto "Avisamos você na confirmação e antes do atendimento", botão
"Ativar notificações", link "Agora não".
```

---

## Fluxo B: início e descoberta

```text
Desenhe o fluxo de início e descoberta do Horélia, com 6 telas:

CLI-10 Início
Topo: "Olá, Marina" e ícone de sino com ponto de não lida. Campo de busca: "O que você
quer fazer hoje?". Linha de nichos com rolagem horizontal: círculos em Rosa bebê com
ícone e rótulo (Cabelo, Unhas, Cílios, Sobrancelhas, Maquiagem, Tranças, Depilação,
Estética, Massagem).
Cartão "Seu próximo horário": Manicure em gel, Studio Bela Flor, com Bianca,
"sex, 13 de nov às 14:30", selo "Confirmado", link "Ver detalhes".
Seção "Agendar de novo": cartões pequenos na horizontal, com serviço e lugar.
Cartão de lembrete em Rosa bebê: "Seus cílios estão no 18º dia. Que tal agendar a
manutenção?", com link "Agendar".
Seção "Perto de você": cartões de lugar com foto, nome, nichos, estrela 4,9 (128),
450 m e "Próximo horário: hoje às 16:30".
Barra inferior com Início ativa.

CLI-11 Início para convidada
A mesma tela, sem "Seu próximo horário" e sem "Agendar de novo". No lugar, cartão:
"Entre para agendar e acompanhar seus horários", com botão "Entrar ou criar conta".
Saudação: "Bem-vinda".

CLI-12 Descobrir
Campo de busca preenchido com "manicure". Abaixo, o local: ícone de pino e "Santo
Antônio da Platina". Chips de filtro com rolagem: Hoje, Perto de mim, Nota 4,5+, Preço,
A domicílio. Ícone de filtros à direita. Texto "12 lugares". Lista de cartões de lugar.
Em cada cartão, o serviço encontrado em destaque ("Manicure em gel · 1h15 · R$ 85,00")
e três chips com os próximos horários (14:30, 15:00, 16:30). Barra inferior com
Descobrir ativa.

CLI-13 Filtros
Folha inferior alta. Seções: "Ordenar por" (Relevância, Distância, Menor preço, Melhor
nota). "Quando" (Hoje, Amanhã, Escolher data). "Faixa de preço" com controle
deslizante de dois pontos. "Nota mínima". "Distância". Chaves: "Atende a domicílio",
"Pagamento pelo app", "Acessível". Rodapé: botão de texto "Limpar" e botão principal
"Ver 12 lugares".

CLI-14 Busca com sugestões
Campo de busca em foco, com teclado. Seções: "Buscas recentes" (manicure, escova),
"Serviços populares" (chips) e "Nichos" (lista com ícone).

CLI-15 Estados da busca
Quatro variações da tela Descobrir, lado a lado:
a) carregando, com esqueleto dos cartões;
b) sem resultado: "Não encontramos lugares para essa busca", texto "Tente outro
   serviço ou tire alguns filtros", botão "Limpar filtros";
c) sem internet: "Você está sem conexão", botão "Tentar de novo";
d) erro: "Algo deu errado do nosso lado", botão "Tentar de novo".
```

---

## Fluxo C: estabelecimento

```text
Desenhe o perfil de um estabelecimento no Horélia, com 6 telas:

CLI-20 Perfil do lugar, aba Serviços
Galeria de fotos no topo, com contador "1/8". Sobre a foto: voltar, compartilhar e
favoritar (coração). Abaixo: logo redondo, nome "Studio Bela Flor" com selo
"Verificado", nichos "Cabelo · Unhas", linha com estrela 4,9 (128 avaliações) · 450 m ·
"Aberto até 19:00". Dois botões secundários: "WhatsApp" e "Como chegar".
Abas: Serviços, Equipe, Avaliações, Sobre.
Na aba Serviços: campo "Buscar serviço" e lista agrupada por categoria (Cabelo, Unhas).
Cada serviço: foto, nome, duração, preço e botão redondo "+". Um dos serviços já
adicionado, com o botão em Framboesa e um "✓".
Barra fixa no rodapé: "2 serviços · 2h · R$ 145,00" e botão principal "Continuar".

CLI-21 Detalhe do serviço
Folha inferior alta. Fotos do serviço. Nome "Progressiva". Descrição curta.
"Escolha o comprimento": três opções de seleção única. Curto, 2h, R$ 180,00. Médio,
2h30, R$ 220,00. Longo, 3h, R$ 280,00.
"Adicionais": caixa "Hidratação · 20 min · + R$ 40,00".
Bloco "Antes de vir": "Venha com o cabelo lavado e sem creme."
Aviso em Rosa bebê: "Este serviço pede sinal de 30%."
Botão principal "Adicionar · R$ 220,00".

CLI-22 Aba Equipe
Lista de profissionais: foto redonda, nome, especialidade, estrela com nota.
Ana Paula, cabeleireira, 4,9. Bianca, manicure, 5,0. Carol, lash designer, 4,8.

CLI-23 Perfil da profissional
Foto grande, nome "Ana Paula", "Cabeleireira · 8 anos de experiência". Nota 4,9 (64).
Bio de duas linhas. Chips de especialidade: Coloração, Mechas, Cachos. Seção
"Portfólio": grade de fotos de 3 colunas. Botão principal "Agendar com Ana Paula".

CLI-24 Aba Avaliações
Resumo: nota 4,9 em tamanho grande, estrelas, "128 avaliações" e barras por nota de 5
a 1. Lista de avaliações: avatar, nome, data, estrelas, serviço feito ("Manicure em
gel com Bianca"), comentário, fotos pequenas. Em uma delas, a resposta do salão num
bloco recuado.

CLI-25 Aba Sobre
Descrição do lugar. "Horário de funcionamento" por dia, com o dia de hoje destacado.
"Comodidades" com ícones: Wi-Fi, Café, Estacionamento, Acessibilidade, Espaço kids.
"Formas de pagamento": Pix, Cartão, Dinheiro. "Políticas": "Cancelamento grátis até
24h antes", "Tolerância de atraso: 15 min", "Sinal de 30% em serviços acima de
R$ 150,00". Endereço com mapa pequeno e botão "Como chegar". Redes sociais.
```

---

## Fluxo D: agendar

```text
Desenhe o fluxo de agendamento do Horélia, com 8 telas. As telas não têm barra
inferior. Todas têm voltar no topo e um indicador de passos (1 de 3, 2 de 3, 3 de 3).
A cliente já escolheu dois serviços no perfil do Studio Bela Flor: Escova modelada e
Manicure em gel.

CLI-30 Profissional (passo 1 de 3)
Título "Com quem você quer fazer?". Uma seção por serviço. Em cada seção, a primeira
opção é "Sem preferência", com o texto "Escolhemos a melhor profissional disponível".
Depois, as profissionais que fazem o serviço: foto, nome, nota e "Próximo horário:
hoje às 16:30". Seleção: Escova modelada com Ana Paula, Manicure em gel com Bianca.
Botão principal "Continuar".

CLI-31 Data e horário (passo 2 de 3)
Título "Quando fica melhor?". Faixa horizontal de dias: hoje em destaque, um dia
selecionado em Framboesa, dias sem vaga esmaecidos. Ícone de calendário à direita.
Horários agrupados em "Manhã", "Tarde" e "Noite", em grade de 3 colunas de chips.
O chip 14:30 está selecionado. Texto pequeno: "Horários no fuso do salão".
Rodapé fixo: "sex, 13 de nov · 14:30 às 16:30" e botão principal "Continuar".

CLI-32 Dia sem horários
A mesma tela, com um dia sem vaga selecionado. No lugar da grade: "Sem horários neste
dia". Botão secundário "Próxima data: seg, 16 de nov". Botão de texto "Entrar na
lista de espera".

CLI-33 Revisão (passo 3 de 3)
Título "Revise seu agendamento". Cartão do lugar com nome e endereço. Data
"sex, 13 de nov". Linha do tempo dos serviços:
14:30 · Escova modelada com Ana Paula · 45 min · R$ 60,00
15:15 · Manicure em gel com Bianca · 1h15 · R$ 85,00
Campo "Alguma observação?". Chave "Prefiro um atendimento mais silencioso".
Cartão "Política de cancelamento": "Cancelamento grátis até qui, 12 de nov às 14:30.
Depois disso, o salão retém 50% do sinal."
Valores: Total R$ 145,00. Sinal agora (30%) R$ 43,50. Restante no salão R$ 101,50.
Caixa de seleção "Li e aceito a política de cancelamento".
Botão principal "Pagar sinal de R$ 43,50".
Faça também a variação sem sinal: sem a linha de sinal e com o botão "Confirmar
agendamento".

CLI-34 Pagamento por Pix
Título "Pague o sinal para garantir seu horário". Faixa de alerta: "Seu horário fica
reservado por 14:32", com relógio. Valor R$ 43,50. QR code no centro. Botão principal
"Copiar código Pix". Texto "Estamos aguardando o pagamento" com indicador de
carregamento. Link "Pagar com cartão".

CLI-35 Horário marcado
Ícone de confirmação em Sucesso. Título em Playfair Display: "Horário marcado!".
Resumo: lugar, data, hora, serviços. Bloco "Antes de vir" com os cuidados do serviço.
Botão principal "Ver agendamento". Botão secundário "Adicionar ao calendário".
Linha "Lembrete: 24 h antes" com o link "Alterar".
Faça também a variação "Pedido enviado": "O salão confirma em até 2 horas. Avisamos
você assim que ele responder."

CLI-36 Lista de espera
Título "Você está na lista de espera". Texto "Se abrir uma vaga em sáb, 14 de nov,
avisamos na hora. Quem confirmar primeiro fica com o horário." Botão principal
"Entendi". Link "Sair da lista".

CLI-37 Horário indisponível
Folha inferior de aviso: "Esse horário acabou de ser reservado". Texto "Escolha um
destes, que ainda estão livres:". Três chips de horário: 15:00, 15:30, 16:30.
Botão de texto "Ver outros dias".
```

---

## Fluxo E: agendamentos

```text
Desenhe a área de agendamentos do Horélia, com 7 telas:

CLI-40 Agendamentos
Título "Agendamentos". Abas "Próximos" e "Anteriores". Barra inferior com Agendamentos
ativa. Em Próximos, dois cartões. Cada cartão: bloco de data à esquerda ("13 NOV"),
hora, serviços, lugar, profissional e selo de status. O primeiro, "Confirmado", tem o
botão "Confirmar presença". O segundo tem o selo "Aguardando aprovação".
Mostre também a aba Anteriores: cartões com selo "Concluído" e os botões "Agendar de
novo" e "Avaliar"; um cartão com selo "Cancelado".

CLI-41 Detalhe do agendamento
Selo "Confirmado" no topo. Data e hora em destaque: "sex, 13 de nov · 14:30".
Lugar com endereço e botão "Como chegar". Serviços com profissional, duração e preço.
Valores: "Sinal pago R$ 43,50" e "Restante no salão R$ 101,50". Política de
cancelamento resumida. Linha "Lembrete: 24 h antes" com o link "Alterar".
Ações: botão principal "Confirmar presença"; botões
secundários "Remarcar" e "Falar com o salão"; botão de texto em Erro "Cancelar
agendamento". Link "Adicionar ao calendário".

CLI-42 Cancelar
Folha inferior. Título "Cancelar este horário?". Aviso em Sucesso: "Você está dentro
do prazo. O sinal de R$ 43,50 volta para você." "Como prefere receber?": estorno no
mesmo meio de pagamento, ou crédito para usar no Studio Bela Flor. Campo opcional
"Quer contar o motivo?". Botão principal "Manter horário". Botão de texto em Erro
"Cancelar agendamento".
Faça também a variação fora do prazo, com aviso em Alerta: "O prazo de cancelamento
grátis acabou. O salão retém R$ 21,75 do sinal."

CLI-43 Remarcar
A tela de data e horário (CLI-31), com uma faixa em Rosa bebê no topo: "Remarcando:
sex, 13 de nov às 14:30" e "1 remarcação grátis disponível". Botão principal
"Confirmar novo horário".

CLI-44 Avaliar atendimento
Título "Como foi no Studio Bela Flor?". Cinco estrelas grandes para o lugar. Abaixo,
estrelas para cada profissional (Ana Paula, Bianca). Chips de elogio: Pontual,
Atenciosa, Caprichosa, Ambiente agradável. Campo "Conte como foi". Botão "Adicionar
fotos". Botão principal "Enviar avaliação".

CLI-45 Sem agendamentos
Estado vazio da aba Próximos: ícone de calendário, título "Você ainda não tem horários
marcados", texto "Que tal começar por um lugar perto de você?", botão "Descobrir
lugares".

CLI-46 Lembrete
Folha inferior que abre pelo link "Alterar" do lembrete e logo depois de marcar um
horário. Título "Quando quer ser lembrada?". Opções de seleção única: 24 horas antes,
6 horas antes, 2 horas antes, 30 minutos antes. A opção "24 horas antes" vem marcada.
Texto pequeno: "Você recebe o lembrete por notificação no celular." Botão principal
"Salvar".
```

---

## Fluxo F: favoritos, notificações e perfil

```text
Desenhe favoritos, notificações e perfil do Horélia, com 7 telas:

CLI-50 Favoritos
Título "Favoritos". Abas "Lugares", "Profissionais" e "Serviços". Cartões com coração
preenchido em Framboesa. Barra inferior com Favoritos ativa.
Faça também o estado vazio: "Toque no coração para guardar seus lugares preferidos".

CLI-51 Notificações
Título "Notificações". Lista agrupada em "Hoje" e "Esta semana". Cada item: ícone
redondo, título, texto, hora e ponto de não lida. Itens: "Horário confirmado".
"Lembrete: amanhã às 14:30 no Studio Bela Flor". "Abriu uma vaga! Sábado às 10:00 com
Ana Paula", com o botão "Quero esse horário". "Como foi seu atendimento?".
Faça também o estado vazio: "Nada por aqui ainda".

CLI-60 Perfil
Avatar, "Marina Souza" e celular. Lista de itens com ícone e seta: Meus dados, Formas
de entrar, Endereços, Pagamentos, Notificações, Privacidade, Ajuda, Termos de uso.
Botão de texto "Sair". Versão do app no rodapé. Barra inferior com Perfil ativa.
Faça também a variação para convidada: ilustração simples, "Entre para agendar,
favoritar e avaliar", botão "Entrar ou criar conta".

CLI-61 Meus dados
Foto com botão de trocar. Campos: Nome completo, CPF (mascarado), Data de nascimento,
Celular com selo "Verificado", E-mail. Botão principal "Salvar".

CLI-62 Preferências de notificação
Seção "Lembretes do agendamento", com chaves para Push, WhatsApp e E-mail e a nota
"Avisos do seu horário ficam sempre ligados em pelo menos um canal". Seção "Lista de
espera". Seção "Novidades e ofertas", com as chaves desligadas. Seção "Horário de
silêncio": das 21:00 às 08:00.

CLI-63 Privacidade
Itens: "Meus consentimentos" (lista com chaves por canal), "Baixar meus dados",
"Política de Privacidade". No fim, botão de texto em Erro "Excluir minha conta".

CLI-64 Excluir conta
Título "Excluir sua conta?". Texto claro sobre o que acontece: "Seus horários futuros
são cancelados. Seus dados pessoais são apagados. Registros de pagamento ficam
guardados pelo prazo exigido por lei." Campo "Digite EXCLUIR para confirmar". Botão
principal "Manter minha conta". Botão de texto em Erro "Excluir conta".
```

---

## Prompt de correção

Use quando a ferramenta sair do padrão.

```text
Revise todas as telas e corrija sem mudar o layout:
1. Só as cores da paleta do Horélia. Troque qualquer azul, roxo, cinza frio ou degradê.
2. Framboesa #B63B64 só em ações e seleção. Títulos em Ameixa #6B3B52.
3. Lilás e Taupe nunca em texto.
4. Playfair Display só na marca e nos títulos de destaque. Todo o resto em Montserrat.
5. Botões em pílula com 52 px de altura. Cartões com raio de 16 px.
6. Texto com 12 px ou mais e contraste AA.
7. Todo o texto em português do Brasil, no feminino.
8. Cada tela com o código e o nome certos (CLI-xx).
```
