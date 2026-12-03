# Pranchas da spec 009: serviços, equipe e horários pelo salão

Pranchas NGW-06 a NGW-17 do Horélia Negócios na web, para a aprovação do dono antes das
telas (FR-054 de
[`specs/009-negocios-catalogo-e-equipe/spec.md`](../../../../specs/009-negocios-catalogo-e-equipe/spec.md)).
A aprovação e a tabela requisito × prancha estão em
[`checklists/pranchas.md`](../../../../specs/009-negocios-catalogo-e-equipe/checklists/pranchas.md).

- **Fontes:** `docs/design/fontes/claude-design-v2/V2-NGW-06-*` a `V2-NGW-17-*`, no mesmo
  formato das NGW-01 a 05, registradas no `canvas.json` (página "V2 · Negócios beta", uma
  linha por tela, abaixo da NGW-05, com uma nota rosada que resume cada uma).
- **Prévias:** os WebP desta pasta, em 1x (1280 × 800 na tela larga e 390 × 844 no
  celular), gerados com `node tools/design/render_v2.cjs V2-NGW-06 V2-NGW-07 ... V2-NGW-17`
  e convertidos para WebP (qualidade 68) para a pasta ficar abaixo de 3 MB. Para a imagem
  cheia, renderize de novo a partir das fontes.
- **Folhas de contato** (as pranchas lado a lado, com o código de cada uma), uma por rodada
  de aprovação: `contato-rodada-1.jpg` (NGW-06 e NGW-16), `contato-rodada-2.jpg` (NGW-07 a
  NGW-10), `contato-rodada-3.jpg` (NGW-11 a NGW-13) e `contato-rodada-4.jpg` (NGW-14, NGW-15
  e NGW-17).
- **Salão de exemplo:** o mesmo das NGW-01 a 05 (Studio Bela Flor, cor `#5E7A64`, dona
  Marina Alves, equipe Ana Paula, Bianca, Carla e Juliana), no plano Flor.
- **P1 do plano** (onde a dona decide depois os horários atingidos) ainda espera o dono. As
  pranchas seguem a recomendada, **B** (lista "Para decidir"). O que muda com a **A** está
  no fim deste arquivo.

## NGW-06 Casca do salão

| Prévia | O que mostra |
|---|---|
| `NGW-06-Casca.webp` | O topo ganha "Para decidir 7" e "Salão" ao lado de Agenda e Avaliações. Em "Salão", uma lista ao lado com Serviços, Equipe, Horários, Folgas, Regras e Identidade e fotos. Aqui com o aviso de salão suspenso ("As mudanças aparecem quando ele voltar") |
| `NGW-06-Situacoes.webp` | O topo em cada situação e papel: aprovado; suspenso; rascunho ou em análise (pode mudar tudo, nada é público); encerrado (só consulta para todos); gerência (só consulta, menos Folgas); profissional (sem "Para decidir") |
| `NGW-06-Salao-celular.webp` | No celular, "Salão" é uma aba que abre a lista das seis partes, cada uma com um resumo ("3 de 3 ativas no plano Flor") |

## NGW-07 Serviços

| Prévia | O que mostra |
|---|---|
| `NGW-07-Servicos.webp` | Lista por categoria, na ordem da cliente, com o marcador na cor do salão; preço, duração e quem faz; "Ninguém faz este serviço: a cliente não vê", "Pausado", "Sem horário para agendar" e "Tirado do ar pela Horélia"; ao lado, "Como a cliente vê" |
| `NGW-07-Ordem.webp` | "Mudar ordem": arrastar pela alça ou usar as setas de cada serviço e de cada categoria; o serviço em foco pelo teclado e o aviso lido pelo leitor de tela ("Escova modelada agora é a 1ª de Cabelo") |
| `NGW-07-Acoes.webp` | O menu de cada serviço: Editar, Pausar, Mover para cima, Mover para baixo e Excluir |
| `NGW-07-Estados.webp` | Carregando, vazio ("Seu salão ainda não tem serviços"), sem internet, erro, só consulta e tirado do ar com o motivo (editar, sem reativar) |
| `NGW-07-Servicos-celular.webp` | A mesma lista no celular, com "Criar serviço" embaixo |

## NGW-08 Serviço (criar e editar)

| Prévia | O que mostra |
|---|---|
| `NGW-08-Servico.webp` | Categoria, tipo, nome, modo de preço, preço, duração, limpeza e ciclo; foto; "Quem faz". Preço mudado: "3 horários já marcados continuam com o preço de quando foram marcados (R$ 70,00)", antes de salvar |
| `NGW-08-Servico-rolando.webp` | Um serviço com opções (pergunta e três comprimentos), adicionais, descrição, "Antes de vir", "Pausar serviço" e "Excluir serviço" |
| `NGW-08-Erros.webp` | Erros por campo (nome repetido, preço vazio, termo vetado) com o resto preenchido; salvando, com tudo travado; falha ao salvar com "Tentar de novo" |
| `NGW-08-Estados.webp` | Carregando; excluído e não encontrado, abertos por link, com saída; tirado do ar; só consulta; "Sair sem salvar?" |
| `NGW-08-Servico-celular.webp` | O formulário no celular |

## NGW-16 Folha "O que muda"

| Prévia | O que mostra |
|---|---|
| `NGW-16-Pausar.webp` | Pausar com horários marcados: a lista (dia, hora, cliente, serviço e profissional) e que eles continuam valendo |
| `NGW-16-Desativar.webp` | Desativar Juliana: 16 horários que continuam valendo ("e mais 13 · Ver na agenda"); 3 folgas e bloqueios que deixam de valer e não voltam; "Ninguém mais faz Extensão de cílios"; ela some do perfil e o cadastro fica guardado. Atrás, a equipe em "4 de 3" (plano diminuído) |
| `NGW-16-Depois.webp` | Depois de confirmar: cada horário com "Manter" e "Cancelar com aviso", e o caminho para "Para decidir" |
| `NGW-16-Estados.webp` | Carregando a prévia, erro da prévia (a mudança não é feita sem ela) e confirmando |
| `NGW-16-Recusas.webp` | Quando vai ser recusado (fechamento sobre horário marcado): "Entendi" e "Ver na agenda"; lista nova ("Um horário acabou de ser marcado"); nada atingido: salva direto, com o aviso rápido |
| `NGW-16-Celular.webp` | A mesma folha no celular, de baixo |

## NGW-09 Equipe

| Prévia | O que mostra |
|---|---|
| `NGW-09-Equipe.webp` | A equipe na ordem, com o anel na cor do salão; "3 de 3 ativas no plano Flor"; "Você também atende?" com "Eu também atendo"; desativadas com "Reativar"; o plano ao lado |
| `NGW-09-Limite.webp` | "Adicionar profissional" no limite: "Seu plano Flor permite 3 profissionais ativas. Para ativar mais uma, o plano Buquê permite 5" e "Falar com a Horélia" |
| `NGW-09-Estados.webp` | Carregando, vazio, erro, "4 de 3" depois de plano menor, quem excluiu a conta ("Sem acesso") e só consulta |
| `NGW-09-Equipe-celular.webp` | A equipe no celular |

## NGW-10 Profissional

| Prévia | O que mostra |
|---|---|
| `NGW-10-Profissional.webp` | Abas Perfil, Serviços, Jornada e Portfólio; perfil público com a prévia do cartão como a cliente vê; "Ver folgas" e "Desativar" |
| `NGW-10-Servicos.webp` | Desmarcando serviços: "2 horários marcados com Ana Paula em Escova modelada continuam valendo" e "Ninguém mais faz Coloração" |
| `NGW-10-Jornada.webp` | Jornada por dia com "Igual ao horário do salão"; erro "A jornada precisa caber no horário do salão: no sábado o salão fecha às 14h" |
| `NGW-10-Desativada.webp` | Desativada: o aviso, "Reativar" e "Apagar dados pessoais" |
| `NGW-10-Apagar.webp` | "Apagar os dados pessoais de Juliana?": o que some, "não dá para desfazer" e que o nome fica nos horários passados |
| `NGW-10-Estados.webp` | Carregando, dados apagados, de outro salão por link, reativar no limite, folga numa desativada ("Esta profissional está desativada") e sem internet |
| `NGW-10-Propria-celular.webp` | A própria profissional (spec 010): edita foto e apresentação; serviços e jornada com cadeado; "Minhas folgas" |

## NGW-11 Horários do salão

| Prévia | O que mostra |
|---|---|
| `NGW-11-Horarios.webp` | Semana com faixas e dias fechados, "Horários no horário de Brasília"; sábado diminuído ("antes: 18:00"); fechamentos; feriados nacionais com a chave para abrir |
| `NGW-11-Ajuste.webp` | "Diminuir o sábado?": as jornadas de Ana Paula e Carla, antes e depois; 5 horários que ficam fora da jornada; "Salvar horário e jornadas" (escolha 3B) |
| `NGW-11-Erros.webp` | Faixa invertida, faixas sobrepostas e faixa que passa da meia-noite, cada uma com o motivo |
| `NGW-11-Folhas.webp` | Lançar fechamento; fechar um feriado com horário marcado (recusado com a lista); só consulta |
| `NGW-11-Horarios-celular.webp` | No celular, um dia por linha; cada um abre a sua folha |

## NGW-12 Folgas e ausências

| Prévia | O que mostra |
|---|---|
| `NGW-12-Folgas.webp` | Em curso e próximas, por profissional, com o motivo interno e o cadeado; "Lançar folga" no painel ao lado: tipo, dia inteiro ou horas, de e até, motivo ("Só a equipe vê") |
| `NGW-12-Recusas.webp` | Sobre horário marcado (a lista e "Ver na agenda"); profissional desativada; encerrar uma folga que já começou (só o resto deixa de valer, a lista de espera é avisada) |
| `NGW-12-Estados.webp` | Carregando, vazio, salvando, sem internet, erro e filtro sem folga |
| `NGW-12-Propria-celular.webp` | A própria profissional no celular: "Minhas folgas" e "Lançar folga" |

## NGW-13 Regras de agendamento

| Prévia | O que mostra |
|---|---|
| `NGW-13-Regras.webp` | As sete regras, cada uma com a frase do que faz para a cliente, o padrão da Horélia e "Voltar ao padrão" nas mudadas; embaixo, "Vale para os agendamentos novos" |
| `NGW-13-Estados.webp` | Fora do limite ("De 1 a 365 dias"); confirmar com antes e depois; histórico (quem, quando, antes e depois); só consulta; carregando; salvando |
| `NGW-13-Regras-celular.webp` | As regras no celular |

## NGW-14 Identidade e perfil público

| Prévia | O que mostra |
|---|---|
| `NGW-14-Identidade.webp` | Logo, capa, cor (sugestões e o código escrito), frase com contador de 80 e iniciais; a prévia do topo do perfil e do cartão do agendamento, com a cor só no anel e no filete |
| `NGW-14-Perfil-publico.webp` | Descrição, Instagram, comodidades e pagamento no salão (as listas da spec 004); a prévia da aba Sobre com a frase na cor do salão |
| `NGW-14-Estados.webp` | Cor sem leitura: "Sugerimos #A8566F, um tom mais escuro", lado a lado, com "Usar #A8566F"; enviando a capa (62%) e falha do logo; sem logo e sem capa; só consulta; carregando |
| `NGW-14-Identidade-celular.webp` | No celular, a prévia no alto e os campos embaixo |

## NGW-15 Fotos

| Prévia | O que mostra |
|---|---|
| `NGW-15-Fotos.webp` | Galeria (8 de 12) com a descrição de cada foto; uma tirada do ar pela Horélia, marcada, com o motivo; "Adicionar foto" com as vagas |
| `NGW-15-Enviar.webp` | Nova foto: prévia, descrição para leitor de tela e "Tenho autorização de quem aparece nesta foto" desmarcada; o botão desligado diz por quê |
| `NGW-15-Portfolio.webp` | Portfólio de Ana Paula (14 de 30): título, serviço que ela faz, rótulo e descrição; autorização já declarada |
| `NGW-15-Estados.webp` | Carregando, vazio, enviando e falha, recusas (formato, tamanho, limite), fotos dos serviços (1 por serviço) e sem internet |
| `NGW-15-Fotos-celular.webp` | A galeria no celular |

## NGW-17 Para decidir (escolha P1-B)

| Prévia | O que mostra |
|---|---|
| `NGW-17-Para-decidir.webp` | Os horários com marca, por dia, com o motivo e "Manter" e "Cancelar com aviso"; filtro por motivo; um cancelando; "Horário mantido. Ele sai desta lista, e a marca continua na agenda" |
| `NGW-17-Estados.webp` | Carregando, vazio ("Nada para decidir"), sem internet, erro, cancelar com aviso (a mesma folha da NGW-04) e "já resolvido por outra pessoa" |
| `NGW-17-Para-decidir-celular.webp` | A lista no celular |

## Se o dono escolher a P1-A

A NGW-17 sai inteira, "Para decidir" sai do topo (tela larga e celular) e da NGW-06, e a
folha `NGW-16-Depois` perde o link "Ver em Para decidir" (fica só a decisão na hora, com
"Manter" e "Cancelar com aviso"). Depois de fechar a folha, a dona acha os horários pela
marca na agenda (NGW-03), dia por dia. Nada mais muda nas outras pranchas.

## Componentes

Nenhum token novo. Usei os componentes que já existem: topo e abas do Negócios (NGW-03 e
05), campos, segmento, chips, chave, caixa de marcar, etiquetas, avisos, aviso rápido, anel
no botão, esqueleto, estados do DS-06, folha de baixo e o painel ao lado da NGW-04. Montagens
novas sobre peças antigas, que merecem entrar no DS quando a tela for feita: a **lista ao
lado do menu "Salão"** (item com ícone e marca de página atual), a **faixa de situação do
salão** (suspenso, em análise, encerrado), o **selo "Só consulta"**, a **linha de dia com
faixas de horário** (horários e jornada), o **cartão de regra** com o padrão e "Voltar ao
padrão", a **folha "O que muda"** (blocos com número) e a **amostra de cor** com o código.

## Ajustes que as pranchas aprovadas ganham (não mexi nelas)

- NGW-03, NGW-04 e NGW-05: o topo passa a ter "Para decidir" (com a P1-B) e "Salão",
  como na NGW-06.
- NGW-03 e NGW-04: a marca nova "Não faz mais este serviço", ao lado das que existem.

## O que não foi conferido

- As pranchas foram vistas renderizadas em 1x, com as fontes do Google Fonts. Não conferi
  zoom de 200%, fonte grande nem leitor de tela; os rótulos estão no código (`aria-label`,
  `role` e `aria-current`), mas a prova é na tela Flutter.
- O celular foi conferido só na largura de 390.
- Não subi nada para o Figma.
