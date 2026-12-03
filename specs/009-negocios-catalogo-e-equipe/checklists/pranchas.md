# Pranchas da spec 009: aprovação do dono

**Para quem**: o dono do produto. **Criado**: 03/12/2026.

As telas desta spec só começam depois das pranchas aprovadas (FR-054). As fontes estão em
`docs/design/fontes/claude-design-v2/V2-NGW-06-*` a `V2-NGW-17-*` e as prévias, com uma
linha sobre cada uma, em
[`docs/design/previas/009/LEIA.md`](../../../docs/design/previas/009/LEIA.md). Para ver por
rodada, há uma folha de contato para cada uma: `docs/design/previas/009/contato-rodada-1.jpg`
(NGW-06 e NGW-16), `-2` (NGW-07 a NGW-10), `-3` (NGW-11 a NGW-13) e `-4` (NGW-14, NGW-15 e
NGW-17).

**Aprovação do dono:** 

A P1 de [`escolhas-do-plano.md`](escolhas-do-plano.md) ainda espera a resposta. As
pranchas seguem a recomendação **B** (lista "Para decidir"); com a **A**, a NGW-17 sai e o
resto fica como está (detalhe no fim do `LEIA.md`).

## Pranchas e o que cada uma trava

A ordem segue a do plano ("Dependências de design"): a casca e a folha valem para todas.

- [ ] **Espera o dono.** **NGW-06 Casca do salão** (`NGW-06-Casca`, `-Situacoes`,
  `-Salao-celular`): "Para decidir" e "Salão" no topo, a lista das seis partes, os avisos
  de suspenso, em análise e encerrado, o selo "Só consulta". **Trava todas as telas.**
- [ ] **Espera o dono.** **NGW-16 Folha "O que muda"** (`NGW-16-Pausar`, `-Desativar`,
  `-Depois`, `-Estados`, `-Recusas`, `-Celular`). **Trava NGW-08, 10, 11 e 12.**
- [ ] **Espera o dono.** **NGW-07 Serviços** (`NGW-07-Servicos`, `-Ordem`, `-Acoes`,
  `-Estados`, `-Servicos-celular`) e **NGW-08 Serviço** (`NGW-08-Servico`,
  `-Servico-rolando`, `-Erros`, `-Estados`, `-Servico-celular`). **Trava a fase 4
  (serviços).**
- [ ] **Espera o dono.** **NGW-09 Equipe** (`NGW-09-Equipe`, `-Limite`, `-Estados`,
  `-Equipe-celular`) e **NGW-10 Profissional** (`NGW-10-Profissional`, `-Servicos`,
  `-Jornada`, `-Desativada`, `-Apagar`, `-Estados`, `-Propria-celular`). **Trava a fase 4
  (equipe).**
- [ ] **Espera o dono.** **NGW-11 Horários do salão** (`NGW-11-Horarios`, `-Ajuste`,
  `-Erros`, `-Folhas`, `-Horarios-celular`), **NGW-12 Folgas** (`NGW-12-Folgas`,
  `-Recusas`, `-Estados`, `-Propria-celular`) e **NGW-13 Regras** (`NGW-13-Regras`,
  `-Estados`, `-Regras-celular`). **Trava a fase 5 (horários, folgas e regras).**
- [ ] **Espera o dono.** **NGW-14 Identidade** (`NGW-14-Identidade`, `-Perfil-publico`,
  `-Estados`, `-Identidade-celular`) e **NGW-15 Fotos** (`NGW-15-Fotos`, `-Enviar`,
  `-Portfolio`, `-Estados`, `-Fotos-celular`). **Trava a fase 5 (identidade e fotos).**
- [ ] **Espera o dono, e só com a P1-B.** **NGW-17 Para decidir** (`NGW-17-Para-decidir`,
  `-Estados`, `-Para-decidir-celular`). **Trava a tela da NGW-17 (fase 5).**
- [ ] Ajuste pequeno, sem travar: o topo da NGW-03, 04 e 05 ganha "Para decidir" e "Salão";
  a NGW-03 e a NGW-04 ganham a marca "Não faz mais este serviço". As pranchas aprovadas não
  foram mexidas.

## Requisito × prancha

Os requisitos de tela da spec e onde cada um aparece. "Sem tela" quer dizer que o requisito
é do banco, da ferramenta do admin ou do app da cliente, e nada no Negócios o desenha.

| Requisito | O que pede | Pranchas |
|---|---|---|
| FR-001 | o banco decide; o app só antecipa a recusa | NGW-08-Erros (recusa do banco por campo), NGW-16-Recusas, NGW-11-Folhas, NGW-12-Recusas |
| FR-002 | horário marcado nunca muda sozinho | NGW-07-Servicos (quadro "Como a cliente vê"), NGW-08-Servico (aviso do preço), NGW-16-Pausar |
| FR-003 | ver antes de confirmar o que a mudança atinge, com números e nomes | NGW-16 (todas), NGW-11-Ajuste, NGW-10-Servicos |
| FR-004 | vale assim que salva, sem "publicar" | NGW-07-Servicos ("em até 1 minuto"), NGW-14-Identidade (barra), NGW-16-Recusas (aviso rápido) |
| FR-005 | só a dona muda catálogo, equipe, horários, regras e identidade | NGW-06-Situacoes; só consulta em NGW-07-Estados, NGW-08-Estados, NGW-09-Estados, NGW-11-Folhas, NGW-13-Estados, NGW-14-Estados |
| FR-006 | gerência consulta e lança folgas | NGW-06-Situacoes (gerência), NGW-12-Folgas |
| FR-007 | profissional com login: próprio perfil e próprias folgas | NGW-10-Propria-celular, NGW-12-Propria-celular |
| FR-008 | esconder o que o papel não permite | as variantes "só consulta" acima (sem botões), NGW-06-Situacoes |
| FR-009 | lista por categoria, situação e avisos | NGW-07-Servicos, NGW-07-Servicos-celular |
| FR-010 | criar e editar com tudo da spec 004 e "quem faz" | NGW-08-Servico, NGW-08-Servico-rolando, NGW-08-Servico-celular |
| FR-011 | preço e duração iguais para qualquer profissional | NGW-08-Servico (um preço só), NGW-10-Servicos (texto) |
| FR-012 | quantos horários seguem com o valor antigo; lista ao pausar ou excluir | NGW-08-Servico, NGW-16-Pausar |
| FR-013 | depois, "serviço indisponível" e manter ou cancelar | NGW-16-Depois, NGW-17-Para-decidir |
| FR-014 | pausar, reativar, excluir, ordenar, também pelo teclado | NGW-07-Ordem, NGW-07-Acoes, NGW-08-Servico-rolando |
| FR-015 | tirado do ar com o motivo, sem reativar | NGW-07-Estados, NGW-08-Estados |
| FR-016 | adicionar profissional sem login | NGW-09-Equipe, NGW-10-Profissional |
| FR-017 | "Eu também atendo" | NGW-09-Equipe, NGW-09-Estados (vazio) |
| FR-018 | "3 de 3 ativas" e o aviso do plano seguinte | NGW-09-Equipe, NGW-09-Limite, NGW-10-Estados |
| FR-019 | plano menor não desativa ninguém ("4 de 3") | NGW-09-Estados, NGW-16-Desativar (atrás) |
| FR-020 | prévia da desativação | NGW-16-Desativar, NGW-16-Celular |
| FR-021 | nada novo numa desativada | NGW-10-Estados, NGW-12-Recusas |
| FR-022 | reativar com o que ela tinha, sem as folgas perdidas | NGW-10-Desativada, NGW-10-Estados |
| FR-023 | desmarcar serviço com horários mostra a lista | NGW-10-Servicos (aviso; a folha é a mesma da NGW-16) |
| FR-024 | ordenar a equipe | NGW-09-Equipe (alça e "Mudar ordem", no mesmo modo da NGW-07-Ordem) |
| FR-025 | horário do salão por dia, com o fuso escrito | NGW-11-Horarios, NGW-11-Erros, NGW-11-Horarios-celular |
| FR-026 | jornada dentro do horário do salão, "Igual ao horário do salão" | NGW-10-Jornada |
| FR-027 | diminuir o salão ajusta as jornadas (escolha 3B) | NGW-11-Ajuste |
| FR-028 | fechamentos e feriados; recusa sobre horário marcado | NGW-11-Horarios, NGW-11-Folhas, NGW-16-Recusas |
| FR-029 | lançar e cancelar folga, dia inteiro ou horas, motivo interno | NGW-12-Folgas, NGW-12-Propria-celular |
| FR-030 | recusa sobre horário marcado; cancelar a que começou encerra o resto | NGW-12-Recusas |
| FR-031 | folga e motivo nunca para a cliente | NGW-12-Folgas ("Só a equipe vê") |
| FR-032 | as sete regras com os limites | NGW-13-Regras, NGW-13-Estados |
| FR-033 | a frase do que faz, o padrão e "Voltar ao padrão" | NGW-13-Regras |
| FR-034 | só para agendamentos novos; histórico | NGW-13-Regras (barra), NGW-13-Estados (confirmar e histórico) |
| FR-035 | identidade e perfil público; cor escurecida com prévia | NGW-14-Identidade, NGW-14-Perfil-publico, NGW-14-Estados |
| FR-036 | prévia do topo do perfil e do cartão (DS-02) | NGW-14-Identidade, NGW-14-Perfil-publico |
| FR-037 | fotos da galeria, serviços, profissionais e portfólio | NGW-15-Fotos, NGW-15-Portfolio, NGW-15-Estados, NGW-15-Fotos-celular, NGW-10-Profissional |
| FR-038 | declaração de autorização em toda foto | NGW-15-Enviar, NGW-15-Portfolio |
| FR-039 | aparece na hora; tirada do ar marcada com o motivo | NGW-15-Fotos, NGW-14-Identidade (barra) |
| FR-040 | rascunho e análise editam; encerrado só consulta | NGW-06-Situacoes |
| FR-041 | suspenso edita, com o aviso | NGW-06-Casca, NGW-06-Situacoes, NGW-06-Salao-celular |
| FR-042 | apagar dados de quem saiu, só desativada | NGW-10-Desativada, NGW-10-Apagar |
| FR-043 | "não dá para desfazer"; registro sem o conteúdo | NGW-10-Apagar, NGW-10-Estados (dados apagados) |
| FR-044 | cópia dos dados da profissional com conta | sem tela (app da cliente e banco) |
| FR-045, FR-046 | importação do admin convivendo com o salão | sem tela (ferramenta do admin) |
| FR-047 | isolamento entre salões | sem tela (banco); as listas da NGW-16 e da NGW-17 mostram só o salão aberto |
| FR-048 | histórico das ações | NGW-13-Estados (regras); os outros registros não têm tela nesta spec |
| FR-049 | da cliente, só o que a agenda já mostra | NGW-16 e NGW-17 (nome da cliente, como na agenda) |
| FR-050 | carregando, vazio, sem internet e erro em toda tela | as pranchas `-Estados` de cada tela (NGW-07 a 17) |
| FR-051 | computador e celular, teclado, leitor, zoom, toque de 48, cor com o código | todas: cada tela tem tela larga e celular; foco pelo teclado na NGW-07-Ordem; cor sempre com o código na NGW-14 |
| FR-052 | abre por link; avisa antes de perder o que foi digitado | NGW-08-Estados (excluído, não encontrado, "Sair sem salvar?"), NGW-10-Estados |
| FR-053 | casos do WORKFLOW 4.5 com teste | sem tela (testes) |
| FR-054 | pranchas aprovadas antes do código | este arquivo |

## Perguntas para o dono

Perguntas que apareceram ao desenhar. Responder "como recomendado" aprova todas.

1. **P1 do plano: lista "Para decidir" ou só a agenda.** A Juliana sai com 16 horários
   marcados; a dona cancela 2 na hora e fecha a folha. Com a **B**, o topo mostra "Para
   decidir 14" e a lista fica num lugar só; com a **A**, ela procura as marcas na agenda,
   dia por dia. **Recomendo B** (desenhada).
2. **Onde fica o menu do salão.** São seis partes novas e o topo não cabe tudo. Desenhei
   "Salão" no topo, ao lado de Agenda, Avaliações e Para decidir, abrindo uma lista ao lado
   (no celular, uma aba com a lista). A outra opção é uma coluna de menu à esquerda para
   tudo, inclusive Agenda, o que muda a NGW-03. **Recomendo a desenhada.**
3. **"Identidade e fotos" num item só.** A dona vê um item no menu, com duas abas
   (Identidade e Fotos), em vez de dois itens. **Recomendo um item só**: menos coisas no
   menu, e as fotos ficam perto da capa e do logo.
4. **Gerência em "Para decidir".** A Renata (gerência) abre a lista. Ela pode "Manter" e
   "Cancelar com aviso", como já cancela pela agenda (spec 005)? **Recomendo sim**; se não,
   ela vê a lista sem os botões, como a profissional vê as avaliações.
5. **Cor do salão com sugestões.** Além do código livre, a tela mostra oito tons que já
   passam no contraste. **Recomendo mostrar**: a dona escolhe com um toque e quase nunca vê
   o aviso de "sem leitura".
6. **Mudar a ordem num modo próprio.** Na tela larga, a dona toca em "Mudar ordem" para
   arrastar ou usar as setas; fora dele, a lista não arrasta (evita mexer sem querer). O
   menu de cada serviço tem "Mover para cima" e "Mover para baixo" sempre. **Recomendo
   assim.**
7. **Desativar em vermelho.** "Desativar Juliana" é um botão vermelho, como "Cancelar
   horário", porque tira a profissional do perfil. Pausar um serviço fica no framboesa,
   porque volta igual. **Recomendo assim.**
