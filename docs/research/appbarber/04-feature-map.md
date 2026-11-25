# Feature map: AppBarber Cliente → Horélia

Baseado nas duas gravações do iOS (`01-observacao-ios.md` e `02-observacao-ios-login-e-agendamentos.md`)
e na rodada Android de 25/11/2026 (`02-observacao-android.md`, `03-tecnologia.md` e
`05-medidas.md`). As prioridades são sugestão: a matriz final sai da priorização P0/P1/P2
com o dono.

Decisões: **manter** (mesma ideia), **adaptar** (mesma necessidade, solução diferente
para beleza), **descartar**, **novo** (a Horélia faz e o AppBarber não mostrou).

## Estrutura e descoberta

| No AppBarber | Decisão | Na Horélia | Prioridade |
|---|---|---|---|
| 4 abas: Home, Search, Appointments, Menu | adaptar | 5 abas do mockup: Início, Agendamentos, Descobrir, Favoritos, Perfil | P0 |
| Home centrada em "último agendamento" e "últimos acessos" | adaptar | Início com próximos agendamentos, agendar de novo, nichos e estabelecimentos por perto | P0 |
| Carrossel de banners institucionais | adaptar | um banner editorial da Horélia, gerido no admin | P1 |
| Busca por nome, cidade ou "perto de você" | adaptar | busca por **serviço**, local e disponibilidade, com filtros (preço, nota, distância, hoje) | P0 |
| Busca por nome retorna o Brasil todo | descartar | resultado sempre ordenado por relevância e distância | P0 |
| Distância em metros na lista | manter | distância no card do resultado | P0 |
| Mapa abre em app externo | adaptar | mapa dentro do app na aba Descobrir (lista e mapa); "Como chegar" abre o app de mapas | P0 |
| News por estabelecimento (lidas, não lidas) | adaptar | central de notificações única; novidades do salão depois | P0 / P2 |

## Perfil do estabelecimento

| No AppBarber | Decisão | Na Horélia | Prioridade |
|---|---|---|---|
| Galeria no cabeçalho, nota, endereço, favorito | manter | idem, com selo de verificado e "aberto agora" | P0 |
| Até 8 abas no perfil, ligadas por estabelecimento (há abas vazias e abas que somem) | adaptar | 4 abas no MVP: Serviços, Equipe, Avaliações, Sobre. Pacotes, fidelidade, assinaturas e produtos entram como seções quando existirem | P0 |
| Lista de serviços simples, com busca | adaptar | serviços agrupados por categoria, com variações (curto, médio, longo), "a partir de" e adicionais | P0 |
| Preço e duração na linha do serviço | manter | idem | P0 |
| Detalhes: sobre, comodidades, horários com "hoje", pagamento, redes | manter | aba Sobre, mais políticas de cancelamento e sinal | P0 |
| Profissionais com "ver mais" | adaptar | perfil da profissional com bio, especialidades, portfólio e nota própria | P0 |
| Avaliações | adaptar | só de quem concluiu atendimento, com fotos e resposta do salão | P0 |
| Fidelidade por pontos, com itens para resgate | adiar | fidelidade por estabelecimento | P2 |
| Pacotes (bundles) | adiar | pacotes de sessões pré-pagas | P1 |
| Assinaturas da cliente | adiar | assinatura da cliente com o salão | P2 |
| Produtos | adiar | vitrine de produtos | P2 |

## Agendamento

| No AppBarber | Decisão | Na Horélia | Prioridade |
|---|---|---|---|
| Começa pelo serviço ("Schedule" na linha) | manter | serviço primeiro | P0 |
| Dia e profissional na mesma tela, com faixa de 7 dias | manter | idem, com calendário completo e "próxima data disponível" | P0 |
| Profissional obrigatória; o botão "Layout" mostra todas as profissionais com seus horários numa lista vertical | adaptar | opção "Sem preferência" em primeiro lugar, que junta os horários de todas | P0 |
| Convidada vê serviço, dia e equipe, mas o login aparece ao buscar horários | adaptar | convidada vê os horários; o login só aparece ao confirmar | P0 |
| "Último agendamento" na Início abre o agendar com serviço e profissional já escolhidos | manter | "Agendar de novo" no cartão do último atendimento | P0 |
| Horários agrupados por período, com contagem | manter | Manhã, Tarde, Noite | P0 |
| Passo por estabelecimento (20 min numa barbearia, 15 min em outra) | manter | passo configurável por estabelecimento; só aparecem horários em que o serviço cabe | P0 |
| "Waiting list" quando não há vaga | manter | lista de espera automática: quem confirmar primeiro leva | P0 |
| Folha de confirmação com resumo e observações | adaptar | tela de revisão com política de cancelamento, sinal e aceite | P0 |
| "Adicionar ao carrinho" e checkout com total e "Adicionar mais serviços" | adaptar | sacola de serviços desde o início, com profissionais diferentes em sequência | P0 |
| Agendar para outra pessoa só pela observação | novo | campo "Para quem é" no agendamento | P1 |
| Depois de confirmar: lembrete local com antecedência de 15 min a 24 h e gravação direta no calendário (exige permissão de calendário) | adaptar | lembrete com antecedência escolhida; "Adicionar à agenda" pelo sistema, sem pedir permissão | P0 |
| Cancelar pela lixeira, sem motivo e sem mostrar prazo; prazo de cancelamento definido pelo estabelecimento | adaptar | política e prazo visíveis antes de cancelar; motivo opcional | P0 |
| Sem remarcar no agendamento futuro (o FAQ manda cancelar e marcar de novo) | novo | remarcar direto, mantendo serviço e profissional | P0 |
| Lista de espera confirma serviço, profissional e data; tela própria no ícone do topo | manter | idem, com aviso automático quando a vaga abre | P0 |
| Pedido de avaliação da loja logo após agendar | adaptar | pedir depois de um atendimento concluído e bem avaliado | P2 |
| Chave "não quero conversar durante o atendimento" | adaptar | preferência "Prefiro um atendimento mais silencioso", salva no perfil | P1 |
| Sem sinal visível | manter | só reserva no MVP; pagamento no salão (ADR-0010) | n/a |
| n/a | novo | confirmação com aprovação por serviço; cuidados antes e depois; fotos de referência | P0 / P1 |

## Conta e menu

| No AppBarber | Decisão | Na Horélia | Prioridade |
|---|---|---|---|
| Login Google, Apple e e-mail, com vincular e desvincular | manter | Google, Apple (só no iPhone) e código por e-mail, sem SMS (ADR-0011); tela "Formas de entrar" | P0 |
| Login só quando tenta agendar, e volta ao ponto do fluxo | manter | idem | P0 |
| Selo "último acesso" no método de login usado antes | manter | idem | P1 |
| Login com Facebook | descartar | n/a | n/a |
| "Código de acesso único" enviado por e-mail (o relatório do iOS tinha lido como código do estabelecimento) | manter | é o login por código no e-mail do ADR-0011 | P0 |
| Cadastro com nome, celular, e-mail e senha | adaptar | sem senha: código por e-mail; dados extras depois | P0 |
| Cliente escolhe a antecedência do lembrete (24 h, 6 h, 30 min) | adaptar | 24 h, 6 h, 2 h ou 30 min, dentro do que o salão permitir | P0 |
| Meus dados, endereço, segurança | manter | idem | P0 |
| Favoritos dentro do menu | adaptar | aba própria (estabelecimentos, profissionais, serviços) | P0 |
| Meus cartões | adiar | cartão salvo no gateway | P1 |
| Histórico separado da aba de agendamentos | adaptar | aba Agendamentos com "Próximos" e "Anteriores" | P0 |
| FAQ, preferências, termos, sair, versão | manter | mais privacidade, consentimentos e exclusão de conta | P0 |
| "Coleta de dados de uso" ligada por padrão; gravação de sessão (Clarity) e IDs de anúncio | descartar | analytics só com consentimento; sem gravação de sessão nem ID de anúncio | P0 |
| Sem preferências de notificação | novo | ligar e desligar notificação por tipo (lembrete, confirmação, novidades) | P1 |
| Erro com a mensagem técnica na tela ("Invariant Violation...") | descartar | erro em linguagem simples, com tentar de novo | P0 |
| Alvos de toque de 19 a 32 dp em ícones, voltar, dias e abas | descartar | 48 em tudo que é tocável (ADR-0018, ver `05-medidas.md`) | P0 |
| Foto de perfil com câmera ou galeria | manter | idem | P1 |
| Tema claro, escuro ou do aparelho (o iOS do dono estava em modo escuro) | adaptar | tema claro da marca; escuro depois | n/a |
