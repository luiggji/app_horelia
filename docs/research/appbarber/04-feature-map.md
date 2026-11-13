# Feature map: AppBarber Cliente → Horélia

Baseado nas duas gravações do iOS (`01-observacao-ios.md` e `02-observacao-ios-login-e-agendamentos.md`). As prioridades
são sugestão: a matriz final sai da priorização P0/P1/P2 com o dono.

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
| 8 abas no perfil | adaptar | 4 abas no MVP: Serviços, Equipe, Avaliações, Sobre. Pacotes, fidelidade, assinaturas e produtos entram como seções quando existirem | P0 |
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
| Profissional obrigatória | adaptar | opção "Sem preferência" em primeiro lugar | P0 |
| Horários agrupados por período, com contagem | manter | Manhã, Tarde, Noite | P0 |
| Passo fixo de 20 min | adaptar | passo configurável por estabelecimento; só aparecem horários em que o serviço cabe | P0 |
| "Waiting list" quando não há vaga | manter | lista de espera automática: quem confirmar primeiro leva | P0 |
| Folha de confirmação com resumo e observações | adaptar | tela de revisão com política de cancelamento, sinal e aceite | P0 |
| "Add to cart" | adaptar | sacola de serviços desde o início, com profissionais diferentes em sequência | P0 |
| Chave "não quero conversar durante o atendimento" | adaptar | preferência "Prefiro um atendimento mais silencioso", salva no perfil | P1 |
| Sem sinal visível | manter | só reserva no MVP; pagamento no salão (ADR-0010) | n/a |
| n/a | novo | confirmação com aprovação por serviço; cuidados antes e depois; fotos de referência | P0 / P1 |

## Conta e menu

| No AppBarber | Decisão | Na Horélia | Prioridade |
|---|---|---|---|
| Login Google, Apple e e-mail, com vincular e desvincular | manter | Google, Apple (só no iPhone) e código por e-mail, sem SMS (ADR-0011); tela "Formas de entrar" | P0 |
| Login só quando tenta agendar, e volta ao ponto do fluxo | manter | idem | P0 |
| Selo "último acesso" no método de login usado antes | manter | idem | P1 |
| Login com Facebook e "código de acesso" | descartar | n/a | n/a |
| Cliente escolhe a antecedência do lembrete (24 h, 6 h, 30 min) | adaptar | 24 h, 6 h, 2 h ou 30 min, dentro do que o salão permitir | P0 |
| Meus dados, endereço, segurança | manter | idem | P0 |
| Favoritos dentro do menu | adaptar | aba própria (estabelecimentos, profissionais, serviços) | P0 |
| Meus cartões | adiar | cartão salvo no gateway | P1 |
| Histórico separado da aba de agendamentos | adaptar | aba Agendamentos com "Próximos" e "Anteriores" | P0 |
| FAQ, preferências, termos, sair, versão | manter | mais privacidade, consentimentos e exclusão de conta | P0 |
| Foto de perfil com câmera ou galeria | manter | idem | P1 |
| App só em tema escuro | descartar | tema claro da marca; escuro depois | n/a |
