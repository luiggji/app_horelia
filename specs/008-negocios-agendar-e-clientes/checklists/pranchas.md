# Pranchas da spec 008: aprovação do dono

**Para quem**: o dono do produto. **Criado**: 03/12/2026.

As telas desta spec só começam depois das pranchas aprovadas (T002 a T005 de
[`tasks.md`](../tasks.md)). As fontes estão em `docs/design/fontes/claude-design-v2/V2-NGW-20-*`
a `V2-NGW-27-*` e `V2-CLI-47-*`, e as prévias, com uma linha sobre cada uma, em
[`docs/design/previas/008/LEIA.md`](../../../docs/design/previas/008/LEIA.md). Para ver por
rodada, há uma folha de contato para cada uma: `docs/design/previas/008/contato-rodada-1.jpg`
(NGW-20 a NGW-23), `-2` (NGW-24, NGW-25 e NGW-27) e `-3` (NGW-26 e CLI-47).

**Aprovação do dono:** 

As escolhas P1 a P3 de [`escolhas-do-plano.md`](escolhas-do-plano.md) ainda esperam a
resposta. As pranchas seguem as recomendações **P1A**, **P2A** e **P3A**; com as outras,
só um cartão da `NGW-20-Estados` muda (detalhe no fim do `LEIA.md`). As pranchas usam a
casca da spec 009 (NGW-06), ainda não aprovada, com "Clientes" no topo.

## Pranchas e o que cada uma trava

- [ ] **Espera o dono.** **NGW-20 Marcar: cliente** (`NGW-20-Cliente`, `-Cliente-nova`,
  `-Estados`, `-Cliente-celular`), **NGW-21 Serviços e profissional** (`NGW-21-Servicos`,
  `-Estados`, `-Servicos-celular`), **NGW-22 Dia, horário e encaixe** (`NGW-22-Horario`,
  `-Encaixe`, `-Recusas`, `-Estados`, `-Horario-celular`) e **NGW-23 Revisão**
  (`NGW-23-Revisao`, `-Confirmar`, `-Estados`, `-Na-agenda`, `-Revisao-celular`). **T002:
  trava T061 e T068 a T071.**
- [ ] **Espera o dono.** **NGW-24 Clientes** (`NGW-24-Clientes`, `-Estados`,
  `-Clientes-celular`), **NGW-25 Ficha da cliente** (`NGW-25-Ficha`, `-Observacao`,
  `-Estados`, `-Ficha-celular`) e **NGW-27 Diálogos da ficha** (`NGW-27-Juntar`, `-Apagar`,
  `-Estados`, `-Juntar-celular`). **T003: trava T074, T075 e T080.**
- [ ] **Espera o dono.** **NGW-26 Remarcar** (`NGW-26-Remarcar`, `-Estados`,
  `-Remarcar-celular`). **T004: trava T077.**
- [ ] **Espera o dono.** **CLI-47 Juntar histórico** (`CLI-47-Juntar-historico`,
  `-enviando`, `-carregando`, `-aceito`, `-recusado`, `-vencido`, `-respondido`,
  `-nao-encontrado`, `-sem-internet`, `-convidada`). **T005: trava T094.**
- [ ] Ajuste pequeno, sem travar (T008): o topo da casca ganha "Clientes"; a NGW-03 e a
  NGW-04 ganham "Marcar", "Sem app", "Pelo salão", "Encaixe", recado da equipe, quem
  marcou, o link para a ficha e "Remarcar", desenhados só na `NGW-23-Na-agenda`. As
  pranchas aprovadas não foram mexidas.

## Requisito × prancha

Os requisitos da spec e onde cada um aparece. "Sem tela" quer dizer que o requisito é do
banco, dos avisos ou dos testes, e nada nas telas desta rodada o desenha.

| Requisito | O que pede | Pranchas |
|---|---|---|
| FR-001 | dona e gerência marcam para qualquer profissional; a profissional só na própria; fluxo cliente → serviços → dia → revisão | NGW-20 a NGW-23 (passos no alto); NGW-21-Estados (profissional travada) |
| FR-002 | livres iguais aos do app, mais o encaixe | NGW-22-Horario ("os mesmos horários que a cliente vê no app"), NGW-22-Encaixe |
| FR-003 | nasce confirmado, com a origem e quem marcou | NGW-23-Na-agenda ("Confirmado", "Pelo salão", histórico com quem marcou e o papel) |
| FR-004 | recado interno, só para a equipe | NGW-23-Revisao (300, "Só a equipe vê"), NGW-23-Na-agenda ("Recado da equipe") |
| FR-005 | toque duplo e rede que volta: um só | NGW-23-Estados (marcando, travado) |
| FR-006 | ficha sem conta com nome e celular; celular existente leva à ficha | NGW-20-Cliente-nova, NGW-20-Estados (erro no campo, "Usar esta ficha") |
| FR-007 | encaixe em qualquer minuto | NGW-22-Encaixe |
| FR-008 | fora da jornada ou dia fechado pede confirmação e ganha a marca | NGW-22-Encaixe (aviso), NGW-23-Confirmar, NGW-23-Estados (dia fechado), NGW-23-Revisao e Na-agenda ("Fora da jornada") |
| FR-009 | recusas do encaixe; outro salão nunca revelado | NGW-22-Recusas |
| FR-010 | nunca dois compromissos ao mesmo tempo | NGW-22-Recusas ("Encaixe por cima não existe"), NGW-26-Estados (conflito) |
| FR-011 | remarcar dia, hora e profissional, nunca o serviço | NGW-26-Remarcar, NGW-26-Remarcar-celular |
| FR-012 | remarcar com as regras do encaixe, os dois ou nada, aviso | NGW-26-Remarcar ("Antes" e "Agora", o aviso), NGW-26-Estados (encaixe, remarcado) |
| FR-013 | cancelar, concluir e falta como no app | NGW-23-Na-agenda ("Cancelar horário" no detalhe); o resto é a NGW-04 da 005 |
| FR-014 | a transição nova; nada mais | NGW-26-Estados (já começou, cancelado) |
| FR-015 | lista e busca sem acento, por nome ou celular | NGW-24-Clientes, NGW-24-Estados, NGW-24-Clientes-celular |
| FR-016 | ficha com WhatsApp, desde quando, números e histórico | NGW-25-Ficha |
| FR-017 | observação até 500, quem mudou, aviso da cópia | NGW-25-Ficha, NGW-25-Observacao |
| FR-018 | corrigir nome e celular só na sem conta | NGW-25-Ficha ("Corrigir nome e celular"), NGW-25-Estados (corrigir; ficha com o app) |
| FR-019 | quem vê e edita (escolha 4) | NGW-24-Estados (profissional), NGW-25-Ficha-celular (profissional) |
| FR-020 | sem campo de saúde, documento ou foto | NGW-25-Ficha (aviso "a ficha de saúde não é aqui") |
| FR-021 | apagar só a dona, com a contagem antes; com conta, só a observação | NGW-25-Ficha (menu), NGW-27-Apagar, NGW-27-Estados |
| FR-022 | só as fichas do salão; nunca revela conta | NGW-20-Cliente (texto da busca), NGW-24-Clientes (quadro ao lado) |
| FR-023 | "Pode ser a mesma cliente" para dona e gerência | NGW-24-Clientes, NGW-25-Ficha |
| FR-024 | pedido com os números; 7 dias; 30 dias para pedir de novo | NGW-27-Juntar, NGW-27-Estados, CLI-47 (todas) |
| FR-025 | "Marcado pelo salão" nos Agendamentos | sem tela nesta rodada (ajuste da CLI-40 e da CLI-41, T008) |
| FR-026 | avisos "marcado" e "mudado pelo salão" | CLI-47-Juntar-historico (os dois na lista de notificações); os textos são de `contracts/avisos.md` |
| FR-027 | lembrete e pedido de presença | sem tela (banco e avisos) |
| FR-028 | sem conta não recebe nada; WhatsApp no detalhe | NGW-20-Cliente-nova, NGW-23-Revisao, NGW-23-Na-agenda |
| FR-029 | o salão não recebe e-mail do que ele fez | sem tela |
| FR-030 | ao vivo em até 5 s | sem tela (a agenda da NGW-23-Na-agenda é a mesma ao vivo da 005) |
| FR-031 | histórico de cada ação, sem o texto da observação | NGW-23-Na-agenda (histórico), NGW-25-Observacao ("sem o texto") |
| FR-032 | cada recusa com o motivo | NGW-20-Estados, NGW-22-Recusas, NGW-23-Estados, NGW-25-Estados (celular em outra ficha), NGW-26-Estados, NGW-27-Estados |
| FR-033 | carregando, vazio e erro; regras 13 a 17 | as pranchas `-Estados` de cada código e os estados da CLI-47 |
| FR-034, FR-035 | isolamento e funções do banco | sem tela (banco); "Não encontramos esta cliente" na NGW-25-Estados |
| FR-036 | suspenso, encerrado e plano bloqueado | NGW-23-Estados (recusas do banco) |
| FR-037 | nada pessoal em registros técnicos | sem tela |
| FR-038, FR-039 | exclusão da conta e cópia dos dados | NGW-25-Estados (conta excluída); o resto sem tela |
| FR-040 | o salão responde pelo que escreve | NGW-20-Cliente-nova, NGW-25-Ficha (aviso da observação) |
| FR-041 | teclado, leitor, zoom, toque de 48, contraste | todas: rótulos no código e tela larga e celular em cada código; os botões pequenos e as setas desenham 44, como nas NGW-01 a 17, e a área de toque de 48 se prova na tela Flutter |
| FR-042 | metas de desempenho | sem tela |

## Perguntas para o dono

Perguntas que apareceram ao desenhar. Responder "como recomendado" aprova todas.

1. **Onde pedir a confirmação de "fora da jornada".** A Renata escolhe 08:30 no sábado. A
   tela já avisa no passo do horário ("08:30 é antes da jornada da Carla") e pergunta
   "Marcar mesmo assim?" só ao tocar em "Marcar", porque quem decide é o banco. A outra
   opção é perguntar já no passo do horário. **Recomendo a desenhada**: uma pergunta só,
   na hora de marcar.
2. **"Marcar" como página com o resumo ao lado.** Na tela larga, o fluxo ocupa a página
   (passos no alto e resumo à direita); a outra opção é um painel estreito sobre a agenda,
   como o detalhe. **Recomendo a página**: cabe o calendário e os horários lado a lado, e o
   resumo mostra tudo antes de confirmar. A remarcação, mais curta, fica no painel.
3. **Cinco abas no celular.** Com "Clientes", o topo do celular tem Agenda, Clientes,
   Avaliações, Para decidir e Salão, e não cabe em 390. Desenhei a faixa que rola, com
   "Salão" escondida à direita e um esmaecido na borda. A outra opção é uma barra de baixo
   com ícones. **Recomendo a faixa** agora e rever quando a 010 acrescentar mais seções.
4. **Ficha duplicada na lista.** As duas fichas da Aparecida aparecem na lista, cada uma
   com "Pode ser a mesma cliente". A outra opção é mostrar uma linha só, com as duas dentro.
   **Recomendo duas linhas**: são fichas diferentes até ela aceitar.
5. **Observação mudada por outra pessoa.** A Marina escreve enquanto a Renata salva outra
   versão. A tela mostra as duas e pergunta: "Salvar o meu" ou "Ficar com o dela".
   **Recomendo assim**; a outra opção é só recarregar, e a Marina perderia o que escreveu.
6. **Apagar com horário marcado.** "Apagar dados e cancelar 1 horário" é um botão
   vermelho só, com o horário listado antes. **Recomendo assim**: a spec não deixa manter
   o horário, então não há segunda escolha.
