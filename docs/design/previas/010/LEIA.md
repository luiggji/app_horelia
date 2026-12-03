# Pranchas da spec 010: primeiros passos, acesso da equipe e publicação

Pranchas NGW-30 a NGW-39 do Horélia Negócios na web e a CLI-48 do app da cliente, para a
aprovação do dono antes das telas (item 6 de "O que o dono configura fora do código" da
spec). A aprovação e a tabela requisito × prancha estão em
[`checklists/pranchas.md`](../../../../specs/010-negocios-acesso-e-publicacao/checklists/pranchas.md).

- **Fontes:** `docs/design/fontes/claude-design-v2/V2-NGW-30-*` a `V2-NGW-39-*` e
  `V2-CLI-48-*`, geradas por `tools/design/ngw/main.py` (módulos `s30_32.py`, `s33_34.py`,
  `s35_36.py`, `s37_39.py` e `c48.py`, com as peças comuns em `c010.py`). As NGW ficam no
  `canvas.json` na página "V2 · Negócios beta", abaixo das pranchas da spec 008, uma linha
  por código com a nota rosada; a CLI-48 fica na página "V2 · Agendamentos", numa linha
  abaixo da CLI-47.
- **Prévias:** os WebP desta pasta, em 1x (1280 × 800 na tela larga e 390 × 844 no
  celular), gerados com `node tools/design/render_v2.cjs V2-NGW-3 V2-CLI-48` e convertidos
  para WebP. Para a imagem cheia, renderize de novo a partir das fontes.
- **Folhas de contato**, uma por rodada de aprovação: `contato-rodada-1.jpg` (NGW-30 a
  NGW-32 e CLI-48: entrar, convite, segundo passo e termos), `contato-rodada-2.jpg` (NGW-33
  a NGW-36: primeiros passos, dados do salão, equipe e resumo) e `contato-rodada-3.jpg`
  (NGW-37 a NGW-39: avisos, faixas, menu, instalar e conta).
- **Casca:** a da spec 009 (NGW-06) com o topo da 008 ("Clientes" depois de Agenda) e a
  faixa de cinco abas no celular, como estão. O que a 010 acrescenta vai na **lista lateral do
  Salão**, num grupo novo "Seu salão" no alto: Primeiros passos (só em rascunho), Resumo,
  Dados do salão e Acesso da equipe. O topo não mudou. Os itens da 009 ficam embaixo, em
  "Cadastro".
- **Salão de exemplo:** o das NGW-01 a 27 (Studio Bela Flor, cor `#5E7A64`). Para não
  mudar a casca, os papéis usam o elenco das pranchas: a spec chama a dona de Marta e a
  gerente de Júlia; aqui são **Marina Alves** (dona) e **Renata Lopes** (gerência e recepção).
  **Carla** é a profissional com acesso, **Ana Paula** a que não usa o Negócios (a Rosa da
  spec), Bianca aceitou pelo link e Juliana tem o convite enviado. Nomes, e-mails e celulares
  são inventados. Hoje é quinta, 3 de dezembro; o resumo usa o exemplo da spec (aprovado em
  1/12, teste até 31/12).
- **Escolhas do plano** (`checklists/escolhas-do-plano.md`): as pranchas seguem as
  recomendadas, **P1-A** (sem mapa até as chaves do Google; "A Horélia confere o ponto no
  mapa para você") e **P2-A** (a sessão do computador do salão vale só para a aba). O que muda
  com as outras está no fim.

## Rodada 1: entrar, convite, segundo passo e termos

| Prévia | O que mostra |
|---|---|
| `NGW-30-Convite.webp` | Convite de dona aberto pelo e-mail: o salão, "A Horélia convidou você para ser a dona", o que a dona faz, a validade e para qual e-mail; "Sair e entrar com outro e-mail" |
| `NGW-30-Entrar.webp` | A entrada vinda do convite: e-mail já escrito, o aviso de que volta ao convite, "Este é o computador do salão", "Conferindo que é uma pessoa" com "Receber código" travado, e "só para convidados no beta" |
| `NGW-30-Estados.webp` | Aceitando (travado), vencido, cancelado, já usado, de outro e-mail (ma•••@), salão encerrado, por link aguardando a dona, não encontrado, carregando e sem internet |
| `NGW-30-Entrada-estados.webp` | A verificação que pede um desafio (teclado e leitor de tela), a verificação fora do ar, "sem convite nem salão" e a escolha do salão com rascunho, "Pede o segundo passo", suspenso, encerrado e o convite de dona |
| `NGW-30-Convite-celular.webp` | O convite de dona no celular |
| `NGW-31-Criar.webp` | Criar o segundo passo: a frase do porquê, o QR, a chave para digitar com "Copiar" e o código de 6 números |
| `NGW-31-Codigos.webp` | Os 10 códigos de recuperação, "Copiar", "Baixar", o aviso e "Guardei os códigos" |
| `NGW-31-Pedir.webp` | O segundo passo na entrada: o código, "Usar um código de recuperação" e "Perdi o celular e os códigos" |
| `NGW-31-Estados.webp` | Conferindo, código errado, travado até as 10:47, código de recuperação, recuperação usada, a Horélia zera, sem internet, criado e a profissional (opcional) |
| `NGW-31-Pedir-celular.webp` | O segundo passo no celular |
| `NGW-32-Termos.webp` | A dona aceita os termos do estabelecimento e a política de privacidade; "Guardamos a versão, o dia e quem aceitou" |
| `NGW-32-Estados.webp` | Versão nova com o que mudou, aceitando, mudou no meio, falha, a equipe com os termos da conta e carregando |
| `NGW-32-Termos-celular.webp` | Os termos no celular |
| `CLI-48-Entrar-conferindo.webp` | App da cliente: "Conferindo que é uma pessoa" ao pedir o código |
| `CLI-48-Entrar-desafio.webp` | O desafio, quando aparece, em folha |
| `CLI-48-Entrar-falha.webp` | "Não conseguimos confirmar agora. Tente de novo em instantes." |
| `CLI-48-Sair-de-todos.webp` | Meus dados: "Sair de todos os lugares" e a confirmação |

## Rodada 2: primeiros passos, dados do salão, equipe e resumo

| Prévia | O que mostra |
|---|---|
| `NGW-33-Primeiros-passos.webp` | A tela inicial da dona em rascunho: "4 de 7 prontos", os obrigatórios em palavras simples, "Enviar para a Horélia analisar" desligado com o motivo e os recomendados com "Pular por enquanto" |
| `NGW-33-Estados.webp` | Tudo pronto, enviando, recusado com o que o banco disse, recomendado pulado, sem as telas da 009 ("A Horélia preenche para você"), carregando, erro e sem internet |
| `NGW-33-Em-analise.webp` | "A Horélia está analisando o seu salão", com o prazo de 2 dias úteis |
| `NGW-33-Devolvido.webp` | O motivo da Horélia no alto e a lista de novo |
| `NGW-33-No-ar.webp` | Uma vez: "O Studio Bela Flor está no ar", "Aparecer na busca" e o teste que começou |
| `NGW-33-Equipe.webp` | Rascunho visto pela gerência e pela profissional: "A dona está terminando o cadastro" |
| `NGW-33-Primeiros-passos-celular.webp` | Os primeiros passos no celular |
| `NGW-34-Dados.webp` | Dados do salão: nome, tipo, CPF ou CNPJ, WhatsApp, e-mail para a Horélia, fuso, endereço com "A Horélia confere o ponto no mapa para você" (P1-A) e o final do link; ao lado, quem vê o quê |
| `NGW-34-Estados.webp` | Salvando, documento inválido, salvo, final do link já usado (com sugestões), palavra reservada, erro, domicílio, "Aparecer na busca", carregando, a gerência só lendo e a profissional |
| `NGW-34-Dados-celular.webp` | Os dados do salão no celular |
| `NGW-35-Equipe.webp` | As quatro situações (com acesso, aguardando a sua confirmação, convite enviado, sem acesso), "Dar acesso", "Confirmar" e o menu (mudar o papel, abrir o cadastro, tirar acesso) |
| `NGW-35-Convidar.webp` | Convidar por e-mail ou link, o papel e o cadastro de profissional que será ligado |
| `NGW-35-Confirmar.webp` | Quem aceitou pelo link ao lado do cadastro, com "Não é ela, recusar" |
| `NGW-35-Estados.webp` | Convidando, e-mail não enviado com "Copiar link", tirar acesso com motivo, acesso retirado, mudar o papel, já é da equipe, erro, limite do plano, última dona, salão suspenso e carregando |
| `NGW-35-Bloco-profissional.webp` | O bloco "Acesso ao Negócios" para a ficha da profissional da 009, nas quatro situações |
| `NGW-35-Equipe-celular.webp` | O acesso da equipe no celular |
| `NGW-36-Resumo.webp` | "Teste grátis: faltam 20 dias", nenhum cartão, as profissionais ativas, o mês e os números com as duas taxas |
| `NGW-36-Estados.webp` | Teste acabando, teste acabado, erro, plano ativado, no limite, acima do limite, só da dona, trocando o mês e mês sem atendimento terminado |
| `NGW-36-Resumo-celular.webp` | O resumo no celular |

## Rodada 3: avisos, faixas, menu, instalar e conta

| Prévia | O que mostra |
|---|---|
| `NGW-37-Convite.webp` | Na primeira vez na agenda: "Saiba na hora quando uma cliente marcar ou cancelar", com "Ligar" e "Agora não" |
| `NGW-37-Avisos.webp` | Avisos neste navegador: ligado, o exemplo dos dois avisos (sem o nome da cliente) e onde funciona |
| `NGW-37-Estados.webp` | Negado (como reativar), sem suporte, iPhone no Safari, ligando, desligado, aviso de um horário que mudou, saiu ou perdeu o acesso, falha e carregando |
| `NGW-37-Avisos-celular.webp` | iPhone no Safari: instalar primeiro, com o passo a passo |
| `NGW-38-Menu.webp` | A lista "Seu salão" da dona (em rascunho e no ar), da gerência e da profissional, e o menu da conta |
| `NGW-38-Agenda-faixas.webp` | A agenda com duas faixas: sem internet e teste acabando |
| `NGW-38-Faixas.webp` | Cada faixa sozinha: sem internet, versão nova, atualizando, suspenso (dona e equipe), encerrado, teste acabando, teste acabado e computador do salão |
| `NGW-38-Instalar.webp` | Instalar (Chrome e Edge), acesso retirado, o passo a passo do iPhone, sessão terminou, versão nova com algo digitado, versão que não funciona mais e sem internet ao abrir |
| `NGW-38-Instalar-celular.webp` | A folha do iPhone, com a faixa de versão nova atrás |
| `NGW-39-Conta.webp` | Conta e segurança da dona: segundo passo ligado, códigos novos, "Sair de todos os lugares" e o computador do salão (P2-A) |
| `NGW-39-Estados.webp` | Confirmar e saindo de todos, a profissional (opcional), códigos novos, sair deste salão, última dona, falha e carregando |
| `NGW-39-Conta-celular.webp` | A conta da profissional no celular |

## Se o dono escolher outra opção

- **P1-B** (segurar a tela de dados até as chaves do Google): a `NGW-34-Dados` sai desta
  rodada; o item "Endereço e ponto no mapa" da `NGW-33` ganha "A Horélia preenche para
  você", como na prancha sem a 009.
- **P1-C** (latitude e longitude num campo): na `NGW-34-Dados`, o quadro "A Horélia
  confere o ponto" vira dois campos de número, com a explicação de como copiar do mapa.
- **P2-B** (o computador do salão vale para todas as abas): só o texto muda, na entrada
  (`NGW-30-Entrar`), na faixa (`NGW-38-Faixas`) e na conta (`NGW-39-Conta`): "termina ao
  fechar o navegador" no lugar de "ao fechar esta aba", e some "Outra aba pede para entrar
  de novo".

## Componentes

Nenhum token novo. Usei as peças das NGW-01 a 27 e do DS-06. Montagens novas, que merecem
entrar no DS quando a tela for feita: a **linha de passo** (feito, falta, recomendado), a
**verificação de que é uma pessoa** (sempre com a cara da Horélia, nunca a do serviço), o
**código de 6 números**, a **grade de códigos de recuperação**, o **QR** (o desenho aqui é
de mentira), o **exemplo de aviso do navegador** e as **faixas** do painel.

## Ajustes que as pranchas aprovadas ganham (não mexi nelas)

- NGW-01 (Entrar) e NGW-02 (Escolher o salão): desenhados só dentro da
  `NGW-30-Entrar` e da `NGW-30-Entrada-estados`.
- NGW-03 e NGW-04 (Agenda): as faixas, só na `NGW-38-Agenda-faixas`.
- NGW-06 a 17 (spec 009): a lista lateral ganha o grupo "Seu salão" no alto; a ficha da
  profissional (NGW-10) ganha o bloco da `NGW-35-Bloco-profissional`.
- CLI-03 e CLI-61 do app da cliente: a verificação e "Sair de todos os lugares", só na CLI-48.

## O que não foi conferido

- As pranchas foram vistas renderizadas em 1x, com as fontes do Google Fonts. Não conferi
  zoom de 200%, fonte grande nem leitor de tela; os rótulos estão no código (`aria-label`,
  `role`, `aria-current`), mas a prova é na tela Flutter.
- O celular foi conferido só na largura de 390.
- O e-mail do convite e o texto dos termos não têm prancha: o e-mail é das telas de e-mail
  (spec 006) e os termos são do advogado.
- Não subi nada para o Figma.
