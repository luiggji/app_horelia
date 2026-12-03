# Pranchas da spec 008: marcar para a cliente e ficha da cliente

Pranchas NGW-20 a NGW-27 do Horélia Negócios na web e a CLI-47 do app da cliente, para a
aprovação do dono antes das telas (tarefas T002 a T005 de
`specs/008-negocios-agendar-e-clientes/tasks.md`, na `main`). A aprovação e a tabela
requisito × prancha estão em
[`checklists/pranchas.md`](../../../../specs/008-negocios-agendar-e-clientes/checklists/pranchas.md).

- **Fontes:** `docs/design/fontes/claude-design-v2/V2-NGW-20-*` a `V2-NGW-27-*` e
  `V2-CLI-47-*`, geradas por `tools/design/ngw/main.py` (módulos `s20_23.py`, `s24_27.py`
  e `c47.py`, com as peças comuns em `c008.py`). As NGW ficam no `canvas.json` na página
  "V2 · Negócios beta", abaixo das pranchas da spec 009, uma linha por tela com a nota
  rosada; a CLI-47 fica na página "V2 · Agendamentos", abaixo do ajuste da spec 007.
- **Prévias:** os WebP desta pasta, em 1x (1280 × 800 na tela larga e 390 × 844 no
  celular), gerados com `node tools/design/render_v2.cjs V2-NGW-2 V2-CLI-47` e convertidos
  para WebP. Para a imagem cheia, renderize de novo a partir das fontes.
- **Folhas de contato** (as pranchas lado a lado, com o código de cada uma), uma por rodada
  de aprovação: `contato-rodada-1.jpg` (NGW-20 a NGW-23, marcar), `contato-rodada-2.jpg`
  (NGW-24, NGW-25 e NGW-27, fichas) e `contato-rodada-3.jpg` (NGW-26 e CLI-47).
- **Casca:** a da spec 009 (NGW-06), com **"Clientes"** no topo, logo depois de Agenda, para
  os três papéis. Se o dono mudar o menu da 009, as pranchas se refazem pelo gerador.
- **Salão de exemplo:** o mesmo das NGW-01 a 17 (Studio Bela Flor, cor `#5E7A64`, dona
  Marina Alves, gerência Renata Lopes, equipe Ana Paula, Bianca, Carla e Juliana). Clientes
  de exemplo: Lívia Martins (tem o app) e Aparecida Souza (sem app, e uma segunda ficha
  com o app e o mesmo celular). Nomes e celulares são inventados. Hoje é quinta, 3 de
  dezembro, 10:20.
- **Escolhas do plano** (`checklists/escolhas-do-plano.md`): as pranchas seguem as
  recomendadas, **P1A**, **P2A** e **P3A**. O que muda com as outras está no fim deste
  arquivo.

## Marcar (NGW-20 a NGW-23)

Na tela larga, "Marcar" é uma página com os quatro passos no alto e o resumo ao lado, que
acompanha cada escolha. No celular, um passo por tela, com a barra de progresso e
"Continuar" embaixo.

| Prévia | O que mostra |
|---|---|
| `NGW-20-Cliente.webp` | Busca "liv" nas fichas do salão: três clientes com celular, "Tem o app" ou "Sem app" e a última visita; "Cliente nova" embaixo |
| `NGW-20-Cliente-nova.webp` | Nome e celular (código do país ao lado, para celular de fora); o aviso de que o salão responde pelos dados que registra |
| `NGW-20-Estados.webp` | Buscando, sem resultado (com "Cliente nova"), sem internet, erro no campo com o digitado mantido, celular já em outra ficha ("Usar esta ficha"), a profissional que vê só o nome (P3A), criando a ficha (travado), ficha criada e horário perdido depois |
| `NGW-20-Cliente-celular.webp` | O passo 1 no celular |
| `NGW-21-Servicos.webp` | Catálogo à esquerda, escolhidos à direita (2 de 5): Coloração com o comprimento e um adicional, Manicure em gel; "Quem atende" com "Sem preferência" ou a profissional |
| `NGW-21-Estados.webp` | Carregando, salão sem serviço no ar, profissional desativada (aberto por link), erro, limite de 5 e a profissional travada nela mesma |
| `NGW-21-Servicos-celular.webp` | O passo 2 no celular |
| `NGW-22-Horario.webp` | Calendário do mês e os horários livres do dia, os mesmos do app, no horário de Brasília; o convite para o encaixe |
| `NGW-22-Encaixe.webp` | "Encaixe": hora de início livre (08:30), o fim pela duração, o aviso de fora da jornada da Carla e a agenda dela no sábado |
| `NGW-22-Recusas.webp` | Horário pego por outra pessoa com os 3 mais próximos; encaixe que cruza um atendimento e um "Ocupado" de outro salão; início no passado; hora que não existe; cliente com outro horário no salão; profissional ou serviço que não vale mais; dia fechado |
| `NGW-22-Estados.webp` | Carregando, dia cheio com "Encaixe" ao lado, dia fechado e sem internet |
| `NGW-22-Horario-celular.webp` | O passo 3 no celular, com a semana em faixa |
| `NGW-23-Revisao.webp` | A cliente "Sem app", sábado 08:30 às 09:15 no horário de Brasília, "Encaixe" e "Fora da jornada", o serviço, o recado para a equipe (300, "Só a equipe vê") e "Marcar" |
| `NGW-23-Confirmar.webp` | "Fora da jornada da Carla. Marcar mesmo assim?" |
| `NGW-23-Estados.webp` | Marcando (travado), as recusas do banco com a frase de cada uma, dia fechado, cliente com o app (o aviso que ela recebe), falha e deu certo |
| `NGW-23-Na-agenda.webp` | Deu certo: a agenda abre no dia, com "Marcar" na barra, "Sem app" e "Encaixe" no cartão e o detalhe com "Pelo salão", o recado da equipe, quem marcou no histórico, o nome que leva à ficha, o WhatsApp e "Remarcar" (os ajustes pequenos da NGW-03 e da NGW-04) |
| `NGW-23-Revisao-celular.webp` | A revisão no celular |

## Clientes e ficha (NGW-24, NGW-25 e NGW-27)

| Prévia | O que mostra |
|---|---|
| `NGW-24-Clientes.webp` | A lista em tabela (nome, celular, app, última visita), o par com "Pode ser a mesma cliente" e, ao lado, o que isso quer dizer |
| `NGW-24-Estados.webp` | Esqueleto, vazio ("Marcar para uma cliente"), "cída" que acha "Aparecida", sem resultado, sem internet, fim da lista, a profissional com só as clientes dela e a busca por pedaço do celular |
| `NGW-24-Clientes-celular.webp` | A lista no celular, com as cinco abas numa faixa que rola |
| `NGW-25-Ficha.webp` | A ficha sem app vista pela dona: celular e WhatsApp, desde quando, "Marcar", "Corrigir nome e celular", o menu com "Apagar dados da cliente", a sugestão de juntar, os números, o histórico e a observação com o aviso |
| `NGW-25-Observacao.webp` | Escrevendo, salvando (travado), salva, mudou enquanto você escrevia (as duas versões lado a lado), passou do limite e falha |
| `NGW-25-Estados.webp` | Carregando, ficha com o app (dados da conta), conta excluída, corrigir nome e celular com o celular já em outra ficha, erro, não encontrada e ficha juntada aberta por link antigo |
| `NGW-25-Ficha-celular.webp` | A ficha vista pela profissional: só os atendimentos dela, a observação, sem Corrigir, Juntar e Apagar |
| `NGW-27-Juntar.webp` | As duas fichas lado a lado e "A Aparecida Souza vai receber no app um pedido para juntar 6 atendimentos e 1 horário marcado. Nada muda até ela aceitar." |
| `NGW-27-Apagar.webp` | O que é cancelado (1 horário), o que some e o que fica sem nome; "Não dá para desfazer" |
| `NGW-27-Estados.webp` | Pedindo (travado), falha, aguardando a cliente, a cliente não aceitou (e o pedido já aberto), ficha com o app (só a observação) e dados apagados |
| `NGW-27-Juntar-celular.webp` | O pedido de juntar como folha de baixo no celular |

## Remarcar (NGW-26)

| Prévia | O que mostra |
|---|---|
| `NGW-26-Remarcar.webp` | Sobre a agenda, no painel do detalhe: o serviço fixo com cadeado e "Para trocar o serviço, cancele e marque de novo", quem atende, livres ou encaixe, "Antes" e "Agora", e o aviso que a cliente recebe |
| `NGW-26-Estados.webp` | Carregando, já começou, cancelado, pego por outra pessoa e conflito, profissional desativada com horários, encaixe fora da jornada, remarcado e remarcando |
| `NGW-26-Remarcar-celular.webp` | Remarcar no celular |

## CLI-47 Juntar histórico (app da cliente)

| Prévia | O que mostra |
|---|---|
| `CLI-47-Juntar-historico.webp` | A folha sobre as notificações (com os dois tipos novos na lista): o salão, os números, o que muda, o prazo, "Aceitar" e "Agora não" |
| `CLI-47-Juntar-enviando.webp` | Aceitando: tudo travado |
| `CLI-47-Juntar-carregando.webp` | Esqueleto da folha |
| `CLI-47-Juntar-aceito.webp` | "Pronto. O seu histórico do Studio Bela Flor está em Agendamentos." |
| `CLI-47-Juntar-recusado.webp` | Depois de "Agora não": o aviso rápido "Nada mudou" |
| `CLI-47-Juntar-vencido.webp`, `-respondido`, `-nao-encontrado`, `-sem-internet`, `-convidada` | Os estados por link: vencido, já respondido em outro aparelho, não encontrado, sem internet e aberto sem conta (entra e volta para o pedido) |

## Se o dono escolher outra opção

- **P1B** (o que o salão marca não conta no limite da cliente): nenhuma prancha da 008
  muda; muda só a mensagem de limite no agendar do app da cliente, que não é desta rodada.
- **P2B** (encaixe dentro do prazo conta como "fora do prazo"): nenhuma prancha da 008
  muda. A revisão (NGW-23) poderia ganhar um aviso "Este horário já começa dentro do prazo
  de cancelamento", que hoje não está desenhado.
- **P3B** (a profissional não vê o nome): em `NGW-20-Estados`, o cartão "Profissional:
  ficha que ela não vê" troca o nome por "Já existe uma ficha com este celular. Peça para
  a recepção marcar." e perde "Usar esta ficha".

## Componentes

Nenhum token novo. Usei as peças das NGW-01 a 17 e do DS-06: topo e abas, campos, segmento,
chips, caixa de marcar, etiquetas, avisos, aviso rápido, anel no botão, esqueleto, estados,
diálogo, folha de baixo, painel ao lado e a agenda da NGW-03. Montagens novas, que merecem
entrar no DS quando a tela for feita: os **passos no alto** (número, feito e atual), o
**resumo ao lado** do "Marcar", a **linha de cliente** (iniciais, celular, app, última
visita), o **horário livre** em pílula, o **calendário do mês** com dia fechado riscado, a
**linha do tempo** da profissional no encaixe e os **números** da ficha.

## Ajustes que as pranchas aprovadas ganham (não mexi nelas)

- NGW-06 e as telas da 009: o topo ganha "Clientes" depois de Agenda.
- NGW-03 e NGW-04: os ajustes pequenos (T008), desenhados só dentro da
  `NGW-23-Na-agenda`: "Marcar" na barra, "Sem app", "Pelo salão" e "Encaixe" no cartão e na
  legenda, o recado da equipe, quem marcou, o nome que leva à ficha e "Remarcar".
- CLI-40, CLI-41, CLI-51 e CLI-62: a etiqueta "Marcado pelo salão" e os três avisos novos.
  Só a lista da CLI-51 aparece aqui, atrás da folha da CLI-47.

## O que não foi conferido

- As pranchas foram vistas renderizadas em 1x, com as fontes do Google Fonts. Não conferi
  zoom de 200%, fonte grande nem leitor de tela; os rótulos estão no código (`aria-label`,
  `role`, `aria-current`), mas a prova é na tela Flutter.
- O celular foi conferido só na largura de 390.
- Não subi nada para o Figma.
