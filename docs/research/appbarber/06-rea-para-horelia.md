# O que o estudo do AppBarber muda na Horélia

- Base: os relatórios desta pasta (`01` a `05` e o roteiro Android) e o plano em
  `../rea-appbarber-cliente.md`, comparados com as specs 002 a 005 (spec, plan e tasks),
  `docs/product/decisions.md`, `docs/ROADMAP.md`, `docs/design/padroes-ux.md` e o
  `CLAUDE.md`. Escrito em 26/11/2026.
- Regra do dono (`CLAUDE.md`, seção 15): o que lá é excelente, a Horélia usa do jeito dela;
  o que é bom, ela torna excelente; o que é fraco fica de fora; e ela cria o que é só dela.
- Cada achado cita o relatório e a seção, e diz se é **observado**, **inferido** ou
  **desconhecido**. Nada aqui copia texto, imagem, ícone, marca ou layout do AppBarber.
- Abreviações: `02a` = `02-observacao-android.md`, `03t` = `03-tecnologia.md`,
  `04f` = `04-feature-map.md`, `05m` = `05-medidas.md`, `01i` e `02i` = os relatórios do iOS.

---

## 1. O que as specs aprovadas já cobrem

O comportamento abaixo foi visto no AppBarber, e a Horélia já tem resposta igual ou melhor
numa spec aprovada. Não precisa de trabalho novo.

| No AppBarber (evidência) | Na Horélia | Onde |
|---|---|---|
| Navegar sem conta; login só ao agendar, e volta ao ponto do fluxo (02i §1 e §2, 02a §1) | Convidada sem nada no servidor; volta à tela de origem sem telas de login na pilha | 003 FR-001, FR-002, FR-025; regra 16 |
| Convidada não vê horários: o login aparece ao tocar na profissional (02a §1 "Agendar como convidada") | Convidada vê os horários; a conta só é pedida ao confirmar | 005 FR-010, FR-012 |
| Ícone da lista de espera abre tela em branco para convidada (02a §1, captura 08c; a falha é inferida) | Toda tela que exige conta mostra o convite para entrar, também por link | 003 FR-002; regra 15 |
| Login por código no e-mail ("código de acesso único") (02a §1) | Código de 6 dígitos por e-mail, sem senha | 003 FR-003, FR-008 a FR-014; ADR-0011 |
| Selo do último método de login (02i §2) | Selo "Último acesso" | 003 FR-006 |
| Facebook com selo de "será descontinuado" (02a §1) | Sem Facebook nem outra rede | 003 FR-003 |
| Cadastro com senha, e-mail e celular (02a §1) | Só nome e celular com WhatsApp, sem senha | 003 FR-017, FR-018 |
| "Excluir conta" em Meus Dados (02a §2 "Menu"; a confirmação não foi vista) | Exclusão imediata, com resumo e código de confirmação | 003 FR-028 a FR-035 |
| Passo dos horários diferente por estabelecimento: 20 ou 15 min (02a §2 "Agendar", captura 74) | Passo configurável por salão, contado do início da jornada | 005 FR-001, FR-005 |
| Horários agrupados por período, só os livres (02a §2, 01i §2) | Manhã, tarde e noite no fuso do salão | 005 FR-003, FR-007 |
| Profissional obrigatória; o botão "Layout" lista todas com seus horários (02a §2, captura 56) | "Sem preferência" em primeiro lugar, com a regra de quem atende | 005 FR-003, FR-015; padroes-ux 6.2 |
| Calendário sem sinal de vaga e sem apagar dias passados (02a §2, captura 59) | Cada dia com vagas, poucas vagas, lotado ou fechado | 005 FR-006 |
| Dia sem vaga com botão de lista de espera (02a §2, capturas 57 e 58) | Lista de espera por dia e período, aviso para todas na mesma rodada, e até três horários próximos | 005 FR-008, FR-040 a FR-044 |
| Carrinho para juntar serviços antes de confirmar (02a §2 "Carrinho") | Vários serviços em sequência, com profissionais diferentes, desde o perfil | 005 FR-004, FR-013; padroes-ux 6.1 |
| Último agendamento no Início abre o agendar já preenchido (02a §2 "Início") | "Agendar de novo", que trata serviço ou profissional que saiu | 005 caso de borda; tasks T110; padroes-ux 6.3 |
| Lembrete com antecedência escolhida pela cliente (02a §2, capturas 77 e 78; 02i §4) | 24 h, 6 h, 2 h ou 30 min, agendado pelo servidor, refeito ao remarcar | 005 FR-045 a FR-047; ADR-0030 |
| Cancelar pela lixeira, sem motivo e sem mostrar o prazo (02a §2, capturas 88 e 89) | Prazo visível, "Cancelar mesmo assim" fora do prazo, motivo opcional, vaga vai para a lista | 005 FR-035, FR-036; padroes-ux 6.3 |
| Sem remarcar no agendamento futuro; o FAQ manda cancelar e marcar de novo (02a §2 item 7, §3) | Remarcar direto, mantendo serviços e equipe, numa troca só | 005 FR-037 a FR-039 |
| "Confirmar presença" depois de agendar (02a §2 item 1; não tocado) | Pedido 24 h antes, sem punição se não responder | 005 FR-051; Q3 |
| Histórico separado, com filtro por datas, que não achou o último agendamento (02a §2 "Menu", capturas 36 a 38; causa inferida) | Aba Agendamentos com Próximos e Anteriores, com a situação de cada um | 005 FR-055 |
| Prazo de cancelamento por estabelecimento (02a §3, regra declarada no FAQ) | Prazo nas regras do salão, guardado no agendamento | 005 FR-001, FR-016 |
| Serviço "a partir de", inclusive de R$ 0,00 (02a §1 "Serviços") | Preço fixo, a partir de ou sob avaliação, com opções | 004 FR-005, FR-006 |
| Lista de serviços sem categorias (02a §1, 01i §2) | Serviços agrupados por categoria, na ordem da dona | 004 FR-011 |
| Comodidades, horário, formas de pagamento e redes na aba Detalhes (02a §1, 01i §2) | Aba Sobre com comodidades, pagamento no salão, Instagram e "Aberto agora" | 004 FR-028, FR-030 |
| "Ver mais" da profissional sem botão de agendar (02a §1, captura 16) | Perfil da profissional com portfólio e o próprio "Agendar" | 004 US-027; padroes-ux 6.1 |
| Abas do perfil que mudam ou aparecem vazias (02a §1) | Só abas com conteúdo; salão sem serviço ativo não aparece | 004 FR-041; padroes-ux 6.1 |
| Busca por nome traz o Brasil todo, sem ordem por distância (01i §2) | Busca por tipo de serviço, nome e nicho, com distância, filtros e relevância | 004 FR-042 a FR-045 |
| Mapa abre app externo e falha sem o app (01i §2) | Mapa dentro do Descobrir; "Como chegar" só quando faz sentido | 004 US-030, FR-047 |
| Erro com a mensagem técnica na tela (02a §4, captura 73) | Toda recusa com motivo em linguagem simples; estados do DS-06 | 005 FR-068; 004 FR-061 |
| Alvos de toque de 19 a 40 dp (05m §1) | 48 em tudo que é tocável | ADR-0018 |
| Diálogo seco de SIM e NÃO para cancelar (02a §4) | Folha que preserva o horário como ação principal | padroes-ux 6.3 |

---

## 2. Lacunas nas specs aprovadas (003 a 005)

O estudo mostra pontos que as specs aprovadas não tratam, ou tratam pior. Nenhum é
bloqueante para o plano atual; cada um precisa de decisão do dono antes de virar tarefa.

### L1. "Pôr no calendário do celular" está na tela, mas não na spec 005

- **Evidência:** 02a §2 "Agendamento confirmado", item 3 (captura 80); 03t §5 (permissão de
  ler e escrever no calendário). **Observado:** o AppBarber grava o evento direto, com a
  permissão de calendário. Na Horélia, o botão está no detalhe do horário
  (`padroes-ux.md` 6.3), mas nenhum FR da spec 005 nem tarefa o cobre.
- **Proposta:** botão que abre o evento pronto pela tela do próprio sistema (título com o
  salão e o serviço, início e fim no fuso do salão, endereço quando ele pode ser mostrado),
  sem pedir permissão de calendário. A Horélia não atualiza o evento depois: ao remarcar, a
  tela lembra de trocar na agenda do celular.
- **Custo:** 1 dia, mais uma dependência nova (ADR) se o Flutter não abrir o evento sem
  pacote.
- **Precisa de decisão do dono:** sim (entra como emenda na 005 ou fica para a EP-07).

### L2. O lembrete pode não chegar no beta

- **Evidência:** 03t §4 e §5 (Notifee e alarmes exatos: lembrete local que sobrevive ao
  reinício); 02a §2 item 8 (**desconhecido** se chega push num celular real). Na Horélia,
  a spec 005 (Q2) manda o lembrete pela lista de notificações do app e pelo e-mail; o push
  só vem com a EP-07, e o WhatsApp é provisório.
- **Inferido:** sem push, a cliente só vê o lembrete se abrir o app ou o e-mail. O lembrete
  é a principal arma contra a falta, que é a dor número um do salão.
- **Proposta:** manter o servidor como dono do lembrete (Q2 está certa: só ele sabe se o
  salão cancelou) e trazer o **push no Android** para antes do beta, como primeira fatia da
  EP-07. O lembrete local fica descartado.
- **Custo:** 3 a 5 dias (Firebase, token do aparelho, envio pela fila do ADR-0030).
- **Precisa de decisão do dono:** sim (ordem do roadmap).

### L3. Agendar para outra pessoa e duas pessoas no mesmo horário

- **Evidência:** 02a §3 (regra declarada no FAQ: escrever na observação quem vai ser
  atendido; duas pessoas no mesmo horário são dois agendamentos). Na Horélia, o recado é o
  único lugar (005 FR-017), e a Q8 recusa dois horários da mesma cliente ao mesmo tempo
  (005 FR-019).
- **Inferido:** no público da Horélia é comum a mãe marcar para a filha, a amiga marcar
  para as duas ou a noiva marcar para as madrinhas. Hoje, mãe e filha no mesmo horário com
  duas profissionais é recusado.
- **Proposta:** campo opcional "Para quem é" (só o primeiro nome) na revisão, visto pelo
  salão no horário. Com ele preenchido, o FR-019 aceita horários ao mesmo tempo para pessoas
  diferentes. A ficha continua da dona da conta, e o nome entra na exclusão da conta
  (regra 12 do banco).
- **Custo:** 2 a 3 dias (coluna, parâmetro na RPC, regra do FR-019, pgTAP, exclusão).
- **Precisa de decisão do dono:** sim (MVP com o recado, como hoje, ou spec P1 logo depois).

### L4. Preferência de atendimento mais tranquilo

- **Evidência:** 02a §2 "Agendar" (captura 62) e 01i §2: chave por agendamento para não
  conversar durante o atendimento. **Observado.** Nenhuma spec da Horélia tem algo assim.
- **Proposta:** preferência guardada no perfil ("Prefiro um atendimento mais tranquilo"),
  que vai junto de cada agendamento e aparece para o salão no horário. Dá para trocar na
  revisão. É dado da cliente: entra na exclusão e na cópia dos dados.
- **Custo:** 1 a 2 dias.
- **Precisa de decisão do dono:** sim (texto e se entra na 005 ou na EP-10).

### L5. Análise de uso sem chave para a cliente

- **Evidência:** 02a §2 "Menu" (chave de coleta de dados de uso ligada por padrão); 03t §4
  (gravação de sessão e SDKs de anúncio). **Observado.** Na Horélia, o ADR-0023 já tira a
  gravação de sessão e só identifica depois do login, mas nenhuma spec dá à cliente uma
  chave para desligar a análise de uso. O `04f` (Conta e menu) diz "analytics só com
  consentimento", o que o ADR-0023 não faz.
- **Proposta:** chave em Privacidade para a análise de uso, mais uma frase clara do que a
  Horélia não faz (gravar a tela, usar ID de anúncio, vender dados). O padrão (ligada ou
  desligada) depende da base legal: validar com o advogado.
- **Custo:** meio dia.
- **Precisa de decisão do dono:** sim (padrão da chave e alinhar o `04f` com o ADR-0023).

### L6. Comodidades que importam para o público da Horélia

- **Evidência:** 02a §1 e 01i §2 (comodidades com espaço infantil). **Observado.** A lista
  da spec 004 (FR-030) tem Wi-Fi, café, estacionamento e acessível.
- **Proposta:** somar "espaço para crianças" e "sala reservada" (para depilação, massagem e
  estética). Só dados e ícones; o filtro de busca pode vir depois.
- **Custo:** meio dia (lista, ícone, planilha de importação).
- **Precisa de decisão do dono:** sim (quais entram).

### L7. Selo de próximos agendamentos na barra de baixo

- **Evidência:** 02a §2 "Início" (número de agendamentos futuros na aba). **Observado.**
- **Proposta:** um ponto discreto em Agendamentos quando há pedido de presença aberto ou
  mudança feita pelo salão, não a contagem. Assim o selo pede ação, em vez de só informar.
- **Custo:** meio dia.
- **Precisa de decisão do dono:** sim (baixa prioridade; pode ficar para a EP-07).

### L8. Tamanho do texto de leitura

- **Evidência:** 05m §2: o texto de leitura do AppBarber tem cerca de 16, o da Horélia, 14
  (tamanho **inferido** pela altura da linha).
- **Proposta:** nenhuma mudança agora. No beta, testar com clientes de mais idade os textos
  longos (descrição do salão, "Antes de vir", detalhe do horário) e subir para 16 se pedirem.
- **Custo:** nenhum agora; trocar um estilo do `horelia_ui` depois.
- **Precisa de decisão do dono:** sim (incluir no roteiro do beta).

---

## 3. Backlog de specs novas

Prioridade sugerida: **P0** antes de abrir o beta, **P1** no beta, **P2** depois.

| Épico | Spec sugerida | Prioridade | Por quê |
|---|---|---|---|
| EP-07 Notificações | Push no Android (FCM) ligado à fila do ADR-0030 | P0 | Sem push, o lembrete quase não chega (L2) |
| EP-07 | Preferências reais: tipo de aviso × canal, silêncio, novidades desligadas | P0 | A CLI-62 já existe e só a antecedência é de verdade (005, premissas) |
| EP-07 | WhatsApp oficial para lembrete e confirmação | P0 (provisório) | É o canal que a cliente lê; depende da Meta e da franquia (Q14) |
| EP-07 | Push no iPhone | P1 | Espera a conta paga da Apple (decisão de 23/11/2026) |
| EP-07 | "Hora de voltar" pelo ciclo de manutenção do serviço | P1 | O dado já existe (004 FR-008); traz a cliente de volta sem o salão fazer nada |
| EP-07 | Novidades do salão (mural) | P2 | O AppBarber tem e aparece vazio (02a §2); pouco uso até o salão postar |
| EP-08 Favoritos e avaliações | Favoritar salão e profissional, com próximo horário | P0 | A aba existe no app; hoje o AppBarber esconde no menu (02a §2) |
| EP-08 | Avaliar só depois de concluído, com chips, fotos e resposta do salão | P0 | O AppBarber deixou abrir sem atendimento (02a §2, desconhecido se aceita); nota 5,0 em quase todo lugar diz pouco (02a §5) |
| EP-08 | Pedido de avaliação na loja | P1 | O AppBarber pede logo depois de agendar (02a §2 item 4); pedir só depois de uma boa avaliação no app |
| EP-10 Perfil e privacidade | Privacidade com a chave de análise de uso e a frase do que a Horélia não faz | P0 | L5 e LGPD |
| EP-10 | Perfil de beleza e preferências de atendimento | P1 | L4; dá contexto ao salão sem a cliente repetir tudo |
| EP-10 | Ajuda e perguntas frequentes | P1 | O FAQ do AppBarber faz o papel de regra (02a §3); na Horélia a regra fica na tela, o FAQ só reforça |
| EP-10 | Foto de perfil | P2 | Fora da 003; pouco valor para agendar |
| EP-10 | Tema escuro | P2 | Tokens prontos; o AppBarber segue o tema do aparelho (02a §2 "Menu") |
| EP-05 Agendar | "Para quem é" e duas pessoas no mesmo horário | P1 | L3 |
| EP-05 | Fotos de referência no agendamento | P1 | Seção 4 |
| EP-06 Meus agendamentos | "Estou atrasada" | P1 | Seção 4 |
| EP-02 Início | Banner editorial da Horélia pelo admin | P2 | Os banners do AppBarber são institucionais (01i §2); só vale com conteúdo bom |
| EP-02 | Lugares vistos há pouco | P2 | O AppBarber mostra os últimos acessos (02a §2); favoritos e "Agendar de novo" cobrem quase tudo |
| Pacotes | Pacote de sessões pago no salão, com saldo de sessões | P2 | Visto no AppBarber (02a §1, capturas 25 a 27); pede comanda no Negócios antes |
| Fidelidade | Fidelidade por salão | P2 | Uma barbearia da cidade do beta usa (02a §5), mas o `padroes-ux.md` §8 tira pontos da interface |
| Assinatura da cliente e produtos | Plano mensal com o salão; vitrine | depois do MVP | Pedem pagamento no app (ADR-0010) |
| Cupom e pagamento antecipado | Sinal, Pix, cupom | depois do MVP | Vistos só no bundle (03t §6, inferido); EP-09 |
| Negócios | Importar clientes de outro sistema | P1 | Salões da cidade já usam AppBarber (02a §5); trocar de sistema não pode custar a lista de clientes |
| Página pública | Link da bio que abre o app por App Links e Universal Links verificados | P1 | O AppBarber usa Firebase Dynamic Links, já descontinuado, sem verificação (03t §3) |
| Pesquisa | Olhar o AppBeleza (mesma base, para salões) | P0, barato | É o concorrente direto em beleza (03t §2) |

---

## 4. Só da Horélia

Ideias além da referência, pensadas para serviços de beleza com foco feminino. Todas cabem
no stack atual e nas regras do `CLAUDE.md`.

1. **Agendar em dupla.** Um fluxo só para duas pessoas no mesmo horário (mãe e filha,
   amigas, noiva e madrinha), cada uma com o próprio serviço e a própria profissional, e o
   roteiro mostrando as duas. Usa o "Para quem é" da L3 e a regra de sequência da 005.
2. **Fotos de referência.** Até 3 fotos no agendamento ("quero assim"), vistas só pela
   equipe daquele horário e apagadas sozinhas 30 dias depois do atendimento. Entra na
   exclusão da conta. Corta a conversa de WhatsApp antes do horário.
3. **"Antes de vir" no lembrete.** O lembrete de 24 h leva o aviso do serviço (cabelo
   lavado, unhas sem esmalte, sem maquiagem nos olhos). O dado já existe (004 FR-008).
4. **"Depois do atendimento".** Um aviso de cuidados que sai quando o horário é concluído
   (não molhar os cílios por 24 h, hidratar a pele depois do laser). Um campo a mais no
   serviço e um aviso a mais na fila.
5. **"Estou atrasada".** Botão no detalhe do horário, liberado perto do início, que avisa o
   salão com 5, 10 ou 15 minutos e mostra a tolerância do salão. Respeita o tempo dos dois
   lados e diminui a falta por vergonha de avisar.
6. **O que as clientes destacam.** No perfil, os chips mais marcados nas avaliações
   (pontualidade, ambiente, capricho) ao lado da nota e do número de avaliações. Responde à
   nota 5,0 que não diz nada (02a §5).
7. **Promessa de privacidade visível.** Uma frase em Privacidade e na ficha da loja: a
   Horélia não grava a tela, não usa ID de anúncio e não vende dados. O AppBarber faz o
   contrário (03t §4); para o público da Horélia, confiança é produto.
8. **Atendimento tranquilo como preferência.** A L4 guardada no perfil, sem a cliente ter
   que pedir de novo a cada vez.
9. **Comodidades do cuidado.** Espaço para crianças e sala reservada (L6), e depois um
   filtro para elas no Descobrir.

---

## 5. Perguntas para o dono

1. **"Pôr no calendário do celular" (L1)** entra como emenda na spec 005? *Recomendação:*
   sim, pela tela do sistema, sem pedir permissão; ADR só se precisar de pacote.
2. **Push no Android antes do beta (L2)?** *Recomendação:* sim, como primeira fatia da
   EP-07, logo depois da 005. Sem ele, o lembrete fica no e-mail.
3. **Agendar para outra pessoa (L3):** MVP só com o recado, ou "Para quem é" logo depois?
   *Recomendação:* recado no MVP; "Para quem é" e o agendar em dupla numa spec P1 no beta.
4. **Atendimento tranquilo (L4):** entra? *Recomendação:* sim, como preferência do perfil
   na EP-10, com texto escolhido por você.
5. **Análise de uso (L5):** a cliente ganha uma chave em Privacidade? *Recomendação:* sim;
   o padrão fica para o advogado; alinhar o `04-feature-map.md` com o ADR-0023.
6. **Comodidades (L6):** somar "espaço para crianças" e "sala reservada"? *Recomendação:*
   sim, já na planilha de importação dos primeiros salões.
7. **Pacotes e fidelidade:** confirmar que ficam fora do MVP? *Recomendação:* sim, P2;
   perguntar aos salões do beta se usam, porque uma barbearia da cidade usa.
8. **Pedido de avaliação na loja:** quando? *Recomendação:* só depois de um atendimento
   concluído que ela avaliou com 4 ou 5 no app, no máximo uma vez a cada 3 meses.
9. **Texto de leitura (L8):** testar 16 no beta? *Recomendação:* sim, nos textos longos,
   sem mudar nada antes.
10. **AppBeleza:** fazer uma passada curta antes do beta? *Recomendação:* sim, só a ficha
    da loja e o uso como convidada, com as mesmas regras desta pesquisa.
