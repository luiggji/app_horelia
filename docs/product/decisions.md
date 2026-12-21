# Decisões de produto: registro consolidado

Fonte: [Questionário PRD Horélia](https://claude.ai/artifact/WpYb7caseGiSZBdUa9UQSs)
(25 seções, respostas salvas em 14/10/2026). Atualizado em 12/11/2026.

Legenda:

- ✅ **Respondida** pelo dono no questionário.
- 🟡 **Assumida**: sem resposta; adotamos a recomendação do questionário para não travar.
  Vale até o dono confirmar ou trocar.
- ❓ **Aberta**: precisa de resposta antes da fase indicada.

Situação do questionário: 5 seções respondidas (VIS, NEG, MER, PER, EST); 20 seções e a
matriz de prioridades (P0/P1/P2) ainda sem resposta.

## 0. Respostas do dono no chat (12/11/2026)

| Tema | Decisão | Status |
|---|---|---|
| Stack do MVP | Só Flutter + Supabase. Sem NestJS e sem Next.js no MVP. Admin em Flutter Web. | ✅ |
| Arquitetura do app | Clean Architecture na estrutura de pastas, por feature. | ✅ |
| Ordem de construção | App Cliente primeiro e completo. Gestão (app Negócios) funcional e simples, aprimorada depois. | ✅ |
| Repositório | `github.com/luiggji/app_horelia`. | ✅ |
| Time | Um desenvolvedor (o dono) + Claude Code na primeira versão. | ✅ |
| Custo | Começar nos planos gratuitos: Supabase Free e Resend Free. Gasto só quando crescer. | ✅ |
| Assinatura do salão | Stripe, com checkout e webhook, no mesmo fluxo do 7BOX. Sem pagamento, plano inativo. | ✅ |
| E-mail | Resend. Templates profissionais depois. | ✅ |
| Lilás da marca | `#C9A1D9`. | ✅ |
| Logo | SVG recebido em 13/11/2026 (`docs/references/logo/`). Em 20/11/2026 o dono entregou o símbolo v3a, que passa a valer: contorno claro, pétala de baixo em framboesa e ponteiros dentro do mostrador, sem atravessar as pétalas. Mockup original ainda não chegou. | ✅ |
| Segurança | Skill `security-audit` importada na conta. | ✅ |
| App de referência | AppBarber: Cliente (mesmo nome no Android). Gravação do iOS recebida; emulador LDPlayer instalado para a rodada Android. | ✅ |
| Backlog e prioridades | Organizar P0, P1 e P2 depois, com calma. | ⏳ |
| Planos | Botão R$ 49 (1 profissional), Flor R$ 79 (até 3), Buquê R$ 99 (até 5), Jardim R$ 149 (ilimitado). Detalhes em `planos.md`. | ✅ |
| Git | Commits direto na `main` até o beta aberto; PR com CI obrigatório depois (ADR-0007). | ✅ |
| Autoria dos commits | Sempre no nome do dono, como se fosse manual, sem marca de IA. | ✅ |
| Personalização do salão | Opção B: fotos, textos e uma cor de destaque própria no perfil do salão. | ✅ |
| Lembrete da cliente | A cliente escolhe a antecedência do lembrete (24 h, 6 h, 2 h, 30 min), como no AppBarber. | ✅ |
| Design | Gerar as telas no Stitch e no Claude Design, consolidar no Figma e implementar com fidelidade. | ✅ |
| Negócios no beta (16/11/2026) | Só na web, com o mesmo código Flutter, instalável na tela inicial. Android e iOS vão para as lojas quando o beta abrir (ADR-0013). | ✅ |
| CNPJ e contas de loja (16/11/2026) | O beta pode começar com contas pessoais na Apple e no Google. O CNPJ **da Horélia** é obrigatório antes da primeira cobrança de um salão. | 🟡 |
| CNPJ do salão (16/11/2026) | **Opcional.** Salão pequeno, em casa, ou profissional autônoma se cadastra com o CPF da dona. Quem tem CNPJ informa o CNPJ (o formato com letras também vale). | ✅ |

Sobre o plano gratuito do Supabase: serve para desenvolver e para o beta inicial. Ele não
tem backup automático e pausa projetos sem uso por uma semana, então a produção sobe para
o plano Pro antes de receber dados reais de salões (detalhes na arquitetura, seção 13).

---

## 1. Visão e posicionamento

| ID | Decisão | Status |
|---|---|---|
| VIS-01 | Cliente: encontrar e agendar qualquer serviço de beleza com profissionais de confiança, no tempo dela. Negócio: agenda cheia, menos faltas, gestão completa num só lugar, automação sem agendar por WhatsApp, mais tempo e organização. | ✅ |
| VIS-02 | Marketplace + SaaS de gestão desde o lançamento. | ✅ |
| VIS-03 | Comunicação e curadoria femininas; qualquer pessoa pode agendar. | ✅ |
| VIS-04 | 15 nichos no lançamento: cabelo, unhas, cílios, sobrancelhas, maquiagem, tranças e penteados afro, depilação (cera e linha), depilação a laser, estética facial, estética corporal, massagem e spa, podologia, micropigmentação, bronzeamento, consultoria de imagem e visagismo. **Fora:** harmonização facial e injetáveis. | ✅ |
| VIS-05 | Catálogo-modelo por nicho conforme a sugestão do questionário. | 🟡 |
| VIS-07 | Por que trocar de sistema: a Horélia enche a agenda e protege a receita, traz clientes novas, automatiza tudo, oferece a vaga cancelada para a lista de espera, ligada à gestão. | ✅ |
| VIS-09 | pt-BR e real no lançamento, código preparado para tradução. | 🟡 |
| VIS-10 | "Horélia" com acento no que a pessoa vê; `horelia` em domínio, bundle ID e código. | 🟡 |
| VIS-11 | **Nada garantido ainda**: domínio, INPI, CNPJ, conta Apple de organização (D-U-N-S), Google Play Console, @ no Instagram. Vira tarefa do Sprint 0. | ✅ |

## 2. Modelo de negócio

| ID | Decisão | Status |
|---|---|---|
| NEG-01 | Receita só por assinatura mensal do estabelecimento (SaaS). | ✅ |
| NEG-02 | Planos por número de profissionais ativos e franquia de WhatsApp (sem valor por profissional extra; versão final do PRD). | ✅ |
| NEG-03 | Botão, Flor, Buquê e Jardim (ver `planos.md`). Falta só a franquia de WhatsApp de cada um, ajustada no beta. | ✅ |
| NEG-04 | Teste grátis de 30 dias. | ✅ |
| NEG-05 | Teste sem pedir cartão. | ✅ |
| NEG-06 | Contratada fora do app. No beta, o admin ativa o plano na mão; depois do MVP, cobrança automática pela **Stripe** (ADR-0009) no cartão recorrente, e Pix Automático se a Stripe oferecer no Brasil. | ✅ |
| NEG-07 | Atraso: aviso + tolerância; depois bloqueia o painel, menos a tela de pagamento; os horários marcados continuam valendo. | ✅ |
| NEG-08 | Cancelamento: perfil sai do ar, dados guardados por 90 dias, clientes com horário são avisadas. | ✅ |
| NEG-09 | Sem taxa própria sobre pagamentos: só o custo do gateway. | ✅ |
| NEG-10 | Taxa do gateway paga pelo estabelecimento. | ✅ |
| NEG-11 | Sem comissão sobre cliente nova do marketplace no lançamento. | ✅ |
| NEG-12 | Sem destaque pago no MVP. | ✅ |
| NEG-13 | 25 estabelecimentos e 1.500 agendamentos por mês. | ✅ |

## 3. Lançamento e operação

| ID | Decisão | Status |
|---|---|---|
| MER-01 | Beta fechado só em Santo Antônio da Platina (PR). Jacarezinho entra quando a primeira cidade tiver salões suficientes para a busca não parecer vazia; depois, a região. O app não trava por cidade: a aprovação do cadastro do salão controla onde a Horélia opera (dono, 23/11/2026). | ✅ |
| Lojas | Contas de desenvolvedor da Apple e do Google e a publicação nas lojas só quando o app estiver pronto para escalar (dono, 23/11/2026). Até lá, o app roda pelo build de desenvolvimento no celular; o jeito de distribuir o beta sem loja fica para decidir. | ✅ |
| Tela de entrar e abertura | A tela de entrar é a `V2-CLI-03-Entrar-final-F3`: foto de perto no alto, "Seu tempo também é beleza." com uma linha de apoio, e a folha branca com o nome "Horélia" em ameixa, Google, Apple (só iPhone), e-mail e "Continuar como convidada" em ameixa (não mais framboesa). As três telas de boas-vindas saem: splash, esta tela, Início. A abertura não mostra mais o símbolo parado antes da animação (dono, 24/11/2026). | ✅ |
| Planos 003, 004 e 005 | Aprovados com a recomendação de cada pergunta (dono, 24/11/2026). Pontos de produto: exclusão fora do app por e-mail, feita à mão em até 7 dias; rascunho de salão encerrado junto com a exclusão da única dona; foto de pessoa pública com a declaração de quem enviou (constitution 0.1.4); "Horário hoje" e "Quando" escondidos até a agenda real; coração em salão real só no aparelho por enquanto; feriados nacionais mais a Sexta-feira Santa; fechar o salão sobre horário marcado é recusado; agendamento com duas profissionais, qualquer uma age no todo; e-mail ao salão sem o nome da cliente; a equipe entra no Negócios só com código por e-mail. | ✅ |
| Textos da conta (spec 003) | Decididos pelo orquestrador dentro das regras aprovadas (24/11/2026), o dono pode trocar: código errado "Código incorreto ou vencido. Confira ou peça um novo."; tela do código aberta por link sem e-mail volta ao passo do e-mail; única dona "Você é a única dona de {salão}. Antes, convide outra dona ou peça à Horélia para encerrar o salão."; depois de excluir a conta o app abre o Entrar (as boas-vindas saíram). O registro interno de logins do Supabase é limpo pela rotina diária, em até 24 h (FR-031). | ✅ |
| Banco do catálogo (spec 004) | Decididos na implementação e nas revisões de segurança (24/11/2026), o dono pode trocar: busca recusa texto acima de 100 letras ou 8 palavras; termos de harmonização e injetáveis recusados em serviço, bio, cargo, descrição e frase, com variações de grafia ("botox capilar" segue permitido; "harmoniza" como verbo, do visagismo, passa); fotos por dona: 400 arquivos e 300 MB antes da aprovação, 3.000 e 2 GB depois, 5 MB por arquivo; foto nunca muda de endereço; até 3 rascunhos por conta; exclusão da conta desliga o cadastro da profissional e o mantém no salão. | ✅ |
| Login de demonstração | Sai quando o login de verdade entrar (spec 003): login real em todos os builds; os dados de demonstração dos salões continuam até as specs de catálogo e agenda (dono, 23/11/2026). | ✅ |
| Exclusão de conta de quem é da equipe | Desativa os vínculos dela, com registro, e recusa a exclusão se ela for a única dona ativa de um salão (dono, 23/11/2026; spec 003, Q2). | ✅ |
| Dados depois da exclusão | Avaliações ficam sem nome e sem fotos; no beta, troca de e-mail feita à mão pela ajuda; pedido de cópia dos dados registrado e respondido à mão em até 15 dias (LGPD). Registros de acesso guardados por 6 meses, ligados só ao identificador, e depois apagados (Marco Civil); validar com advogado (dono, 23/11/2026; spec 003, Q3 e Q4). | ✅ |
| MER-02 | Há contatos de estabelecimentos, nada confirmado. | ✅ |
| MER-03 | Beta fechado por convite, depois abertura nas lojas. | ✅ |
| MER-04 | Onboarding por autoatendimento com opção de ajuda da equipe. | ✅ |
| MER-05 | Aprovação manual de novos estabelecimentos no começo, com fluxo objetivo (checklist) e estrutura pronta para virar automática com segurança depois. | ✅ |
| MER-06 | Atende: salão com equipe, autônoma (MEI), studio ou casa da profissional, atendimento a domicílio, clínica de estética, profissional parceira que aluga espaço. **Fora:** rede ou franquia (por enquanto). | ✅ |
| MER-07 | Suporte ao estabelecimento por WhatsApp da Horélia + central de ajuda. | ✅ |
| MER-08 | Dúvida da cliente: o próprio estabelecimento atende (botão de WhatsApp ou telefone); Horélia só para app e pagamentos. | ✅ |
| MER-09 | Reclamação sobre o resultado do serviço: entre cliente e estabelecimento; a Horélia media só disputas de pagamento. | ✅ |

## 4. Perfis e permissões

| ID | Decisão | Status |
|---|---|---|
| PER-01 | Perfis: cliente, profissional, dona, recepção/gerente, admin Horélia, suporte Horélia (acesso limitado e auditado). Sem perfil de contador. | ✅ |
| PER-02 | A mesma conta pode ter vários papéis e trocar de perfil. | ✅ |
| PER-03 | Profissional em mais de um estabelecimento, com agenda unificada sem expor dados. | ✅ |
| PER-04 | A dona pode ter agenda própria. | ✅ |
| PER-05 | Autônoma = estabelecimento de uma pessoa. | ✅ |
| PER-06 | Equipe: perfil sem login para quem não usa app + convite para quem quer acessar. | ✅ |
| PER-07 | Profissional pode: ver a própria agenda, encaixar e editar nela, bloquear horários, aprovar ou recusar solicitações, ver telefone e histórico das clientes, ver o próprio faturamento e comissão, registrar pagamento, editar o próprio perfil. **Não pode:** ver agenda das colegas, dar desconto. | ✅ |
| PER-08 | Permissões fixas por papel no MVP; configuráveis depois. | ✅ |
| PER-09 | Multiunidade: banco preparado desde o início, telas depois. | ✅ |

## 5. Estabelecimentos

| ID | Decisão | Status |
|---|---|---|
| EST-01 | Obrigatório para criar: nome fantasia, CNPJ ou CPF (CNPJ opcional: sem ele, vale o CPF da dona), endereço com mapa, telefone/WhatsApp, e-mail, nichos, horário de funcionamento. Dados de recebimento só ao ativar pagamentos online. | ✅ |
| EST-02 | Perfil público: logo e capa, galeria, descrição, redes sociais, comodidades, formas de pagamento, políticas. | ✅ |
| EST-03 | Página web pública para o link da bio, com agendamento pela web. | ❓ sem resposta (assumido: página pública P0 com link para o app; agendamento web P1) |
| EST-04 | Link `horelia.com.br/nome-do-salao`. | ✅ |
| EST-05 | Opção B: o salão escolhe logo, capa, uma cor e uma frase. A cor tinge o topo do perfil dele e aparece em poucos detalhes; botões, abas, chips e navegação seguem a marca Horélia. A cor precisa passar contraste AA. Regras na folha DS-02 (ver 6.1). | ✅ |
| EST-06 | Todas as regras configuráveis: antecedência mínima, horizonte, prazo de cancelamento, tolerância de atraso, sinal, intervalo entre atendimentos, "sem preferência", aceitar clientes do marketplace, limite de agendamentos futuros. | ✅ |
| EST-07 a EST-10 | Feriados nacionais automáticos; fuso por estabelecimento; pausar agenda; escolher aparecer na busca. | 🟡 |

## 6. Seções sem resposta: o que adotamos por enquanto

Todas seguem a recomendação do questionário (🟡). As que mudam a arquitetura:

| Tema | Decisão assumida |
|---|---|
| Catálogo (CAT) | Taxonomia híbrida (nicho e tipo da Horélia, nome livre do salão); serviço com variações, adicionais, preço "a partir de" e sob avaliação, preço e duração por profissional, intervalo de limpeza, tempo de pausa, cuidados antes e depois, ciclo de manutenção. |
| Equipe (EQP) | Turnos e escalas; comissão no MVP; salão-parceiro com cota-parte e relatório (split depois); recursos físicos. |
| Agendamento (AGE) | **Serviço primeiro** → profissional ou "sem preferência" → data → horário; vários serviços em sequência com profissionais diferentes; confirmação por serviço; lista de espera automática; agendar de novo; login obrigatório para agendar. |
| Agenda (AGP) | Tempo real; encaixe é marcar fora das regras públicas (fora do passo, em cima da hora, além do horizonte e, com uma confirmação, fora da jornada), nunca por cima de outro compromisso (spec 008, escolha 1; a mesma correção que a spec 005 já apontou); comanda no fechamento. |
| Faltas (CAN) | Sinal, prazo de cancelamento, retenção, confirmação de presença, bloqueio após X faltas, índice de comparecimento geral. Padrões em CAN-02. |
| Pagamentos (PAG) | Assinatura do salão na Stripe (confirmado). Sinal da cliente: o salão recebe direto, com Pix e cartão; gateway em aberto (Stripe Connect ou Mercado Pago). NFS-e via relatório para o contador. |
| Notificações (NOT) | Push, WhatsApp oficial, e-mail (Resend, confirmado) e central no app; franquia de WhatsApp por plano; lembretes configuráveis; horário de silêncio. |
| Login (AUT) | **Decidido (ADR-0011):** Google, Apple (só no iPhone) e código por e-mail; sem SMS e sem senha na primeira versão. Sem CPF no cadastro da cliente; sem idade mínima (23/11/2026); 2FA no painel web. Biometria depois. |
| App Cliente (CLI) | 5 abas do mockup; busca com filtros; avaliações só de quem foi atendida; link discreto de WhatsApp do salão (ver 6.1); tema escuro depois. |
| Clientes (CRM) | A conta é da cliente; cada salão vê só o próprio histórico; anamnese com assinatura; importação por planilha no MVP. |
| Gestão (GES) | MRR nos dois painéis (salão e Horélia); indicadores principais; caixa e financeiro. |
| Admin (ADM) | Painel no MVP com aprovação, planos, nichos, moderação, métricas; um papel de admin. |
| Técnica (TEC) | Dois apps; monorepo; banco único com RLS; regras no banco; Supabase em São Paulo. **Confirmado:** sem NestJS e sem Next.js no MVP; admin em Flutter Web (ADR-0004). |
| Qualidade (QUA) | 80% de cobertura; Patrol + pgTAP; revisão de segurança antes do lançamento; backups com PITR. |
| Metodologia (SDD) | Claude Code; PRD mestre + Spec Kit por feature; fatias verticais; aprovação humana de spec e plano; trunk-based; specs em português. |
| Identidade (DES) | Lilás `#C9A1D9` (confirmado). Papéis das cores, Playfair só em destaque, Montserrat no resto, cores de estado próprias, Phosphor, cantos arredondados, tom acolhedor no feminino. |

## 6.1 Respostas da curadoria das telas (13/11/2026)

O dono revisou 39 das 41 telas (detalhes em `docs/design/curadoria.md`). Decisões de produto que saíram dali:

| Tema | Decisão | Status |
|---|---|---|
| Pagamento no app | **Fora do MVP.** A cliente reserva e paga no salão. Sem sinal, Pix, reembolso nem crédito (ADR-0010). | ✅ |
| Contato com o salão | **Link discreto de WhatsApp** do estabelecimento, na aba Sobre do perfil e no detalhe de um agendamento já marcado, para tirar dúvida. Nunca como botão principal: agendar é sempre pelo app. Sem botão "Ligar". Chat dentro do app fica para depois do MVP. No AppBarber, WhatsApp e Instagram aparecem como links em "Redes sociais", nos detalhes da barbearia. | ✅ |
| Selo "Verificado" | Não existe. Todo salão passa pela aprovação, então o selo não diferencia nada. | ✅ |
| Estrelas por profissional | Não no MVP: a nota é do estabelecimento. | ✅ |
| Perfil da profissional | Tela simples (foto, especialidades, portfólio), sem selos. Avaliar se entra no MVP. | 🟡 |
| Mapa | Dentro do app, na aba Descobrir, já no MVP. | ✅ |
| Cadastro da cliente | Prático: só nome e celular. Sem CPF, porque não há pagamento. | 🟡 confirmar |
| Cadastro do negócio | Nome, CPF ou CNPJ, endereço, telefone, nichos e horários, com aprovação manual. Sem envio de documento no piloto. CNPJ opcional, para caber o salão em casa (confirmado em 16/11/2026). | ✅ |
| Login | Google, Apple (só no iPhone) e código de 6 dígitos por e-mail, pelo Supabase Auth com o Resend. **Sem SMS** na primeira versão, por causa do custo (ADR-0011). | ✅ |
| Celular no cadastro | Pedido como "Celular com WhatsApp", sem conferência por código. Serve para o salão e para os lembretes. | ✅ |
| Splash | Versão A, neutra: fundo off-white e símbolo no centro. A versão B (rosé) foi descartada. | ✅ |
| Estabelecimentos no MVP | Salões-piloto, com catálogo, fotos e equipe configurados pelo próprio salão no app Negócios (com ajuda no início). | ✅ |
| Metas e projeções na gestão | "Se fizer X por mês, em 3 meses chega em Y": ideia registrada para depois do MVP. | P2 |
| Design e escopo | O design guia a interface, mas as funções de cada tela são decididas aos poucos, na priorização. | ✅ |
| Padrões de interface | Topo, barra inferior fixa, equilíbrio de cor, chips e estados em `docs/design/padroes-ux.md`. | ✅ |
| Identidade do salão | O salão escolhe logo, capa, uma cor e uma frase. No topo do perfil a capa aparece inteira, com o logo, o nome e a frase. A cor entra só em detalhes (anel do logo e da equipe, marcador das categorias, resposta nas avaliações, filete no cartão do agendamento) e **nunca preenche banner nem faixa**: a primeira versão fundia a capa com a cor e o dono achou forçado. O objetivo é o salão ter cara própria sem parecer outro app. | ✅ |
| Escolha da profissional | Um serviço por tela, com cartões grandes, como no AppBarber: primeiro o serviço, depois só as profissionais que fazem aquele serviço. | ✅ |
| Escolha do dia | Calendário do mês inteiro, com bolinha de vagas em cada dia, no lugar da fila de sete dias. | ✅ |
| Agendar pelo portfólio | Cada foto do portfólio da profissional é ligada a um serviço. Ao tocar, abre a foto com "Agendar este serviço", já com serviço e profissional escolhidos. | 🟡 confirmar na spec |
| Agendamento direto | Com a agenda livre, o horário é marcado na hora, sem aprovação do salão: automatizar é o que a Horélia vende (dono, 23/11/2026). | ✅ |
| Confirmação do agendamento | **Sem aprovação no MVP:** todo serviço com vaga é confirmado na hora, e a agenda da profissional no salão já fica ocupada. A variação "Pedido enviado" da V2 fica só como referência (dono, 23/11/2026; encerra a Q20). | ✅ |
| Agendar com a profissional já escolhida | Quem chega pelo perfil da profissional ou por uma foto do portfólio abre direto no calendário (dono, 23/11/2026). | ✅ |
| Remarcar depois do prazo | Pode, **uma vez** por agendamento: remarcar segura a cliente e é melhor para o salão do que a falta ou o cancelamento tardio. Depois de remarcado fora do prazo, se o horário novo também entrar no prazo, sobra só cancelar (ou falar com o salão pelo WhatsApp). O horário novo segue as regras de sempre (vaga livre, antecedência mínima), a agenda da profissional muda na hora e o salão é avisado. A tela avisa antes: "Faltam menos de 24 h. Você pode remarcar uma vez, e o salão é avisado na hora." Dentro do prazo, remarcar é livre. (Recomendação do Claude, com a decisão delegada pelo dono em 23/11/2026.) | ✅ |
| Cancelamento tardio e falta | Sem punição no MVP: a cliente só cancela ou falta, e o salão marca "faltou" no atendimento para ter o controle. Bloqueio depois de X faltas fica para depois (dono, 23/11/2026). | ✅ |
| Sair da conta | Sem pedir confirmação: é fácil desfazer, basta entrar de novo (dono, 23/11/2026). | ✅ |
| Ajuda, Termos, Política e Horélia Negócios | Páginas no site da Horélia, abertas dentro do app. Entram quando o site e o domínio existirem, com a dependência para abrir links registrada em ADR (dono, 23/11/2026). | ✅ |
| Palavras das notas | "Não gostei", "Podia ser melhor", "Foi bom", "Gostei muito" e "Adorei" (dono, 23/11/2026). | ✅ |
| Serviço com escolha obrigatória | Abre sem nada marcado, com o botão desligado até escolher: o preço muda com a escolha (dono, 23/11/2026). | ✅ |
| Conta criada no meio do caminho | Não passa pelas telas de permissão: volta direto para onde estava. A permissão de notificações é pedida depois de marcar, na tela "Horário marcado" (dono, 23/11/2026). | ✅ |
| Agendar com uma profissional, sem serviço | Abre o passo "Qual serviço?", com os serviços que ela faz, e segue com ela escolhida (23/11/2026). | ✅ |
| Pedido de notificações | Na tela "Horário marcado", uma vez, para qualquer conta que ainda não respondeu (23/11/2026). | ✅ |
| Endereço de quem atende em casa | No perfil e na busca, só bairro e cidade; no mapa, um ponto arredondado para cerca de 1 km (o mesmo usado na busca por distância); o endereço completo aparece para a cliente depois que ela agenda. O WhatsApp que ela escolhe mostrar continua visível, como o link discreto da aba Sobre. Salão, studio e clínica mostram tudo (dono, 23/11/2026; plano da spec 001, Q2). | ✅ |
| Perfil do salão no banco | Frase do salão com até 80 caracteres (cerca de duas linhas no topo do perfil). O endereço web do salão não aceita palavras reservadas como "admin", "api" e "horelia"; a lista cresce quando a página pública existir (dono, 23/11/2026). | ✅ |
| Idade mínima | Não há. Qualquer pessoa cria conta e agenda, e a caixa "Tenho 18 anos ou mais" saiu do cadastro (dono, 23/11/2026). Validar com advogado o tratamento de dados de menores. | ✅ |

**Como a gestão funciona sem pagamento no app:** ao fim do atendimento, a profissional
ou a dona toca em "Concluir" e registra a forma de pagamento e o valor (ou marca
"Faltou"). O app Negócios lembra quando o horário termina e mostra, no fim do dia, o que
ficou sem fechar. Desse registro saem faturamento, caixa, comissão e taxa de faltas.

## 6.2 Respostas de 26/11/2026

O dono respondeu "como recomendado" às perguntas das revisões de segurança, das telas do
salão e do cruzamento da pesquisa do AppBarber com as specs
(`docs/research/appbarber/06-rea-para-horelia.md`).

| Tema | Decisão | Status |
|---|---|---|
| Como usar a referência | O que no AppBarber é excelente e funciona, a Horélia usa, do jeito dela; o que é bom, a Horélia torna excelente; o que é fraco fica de fora; e a Horélia cria o que é só dela, sem precisar de referência (`CLAUDE.md`, seção 15). | ✅ |
| Envio dos bancos | Bancos das specs 003 e 004 liberados para a nuvem, nessa ordem, depois das revisões de segurança independentes. | ✅ |
| Sentry nas funções do servidor | Fica para a spec de notificações, a primeira com várias funções. Até lá, a falha de cada passo externo fica gravada na própria exclusão e nos logs da função, sem dado pessoal (spec 003, research R24). | ✅ |
| Autorização nas fotos | **Toda foto publicada** (galeria, capa, serviço, logo, profissional e portfólio) pede a declaração "Tenho autorização de quem aparece nesta foto", guardada com quem declarou e quando. Antes valia só para profissional e portfólio. | ✅ |
| Termos de harmonização e injetáveis | "Preenchimento de sobrancelha" é permitido (design com henna ou lápis); "preenchimento" sozinho ou com lábio e rosto segue recusado; "botulínica" sozinha é recusada; o **nome do salão** também é conferido. A aprovação de cada salão pela Horélia continua sendo a última barreira. | ✅ |
| Comodidades | Entram "Espaço para crianças" e "Sala reservada", além de Wi-Fi, café, estacionamento e acessível. Sem filtro de busca por elas agora. | ✅ |
| Telas do salão na web (NGW-01 a 04) | Aprovadas, com: a marca "Negócios" ao lado de "Horélia"; a semana em grade (profissional × dia); 66 por hora com mouse e 96 por hora no toque; a legenda "Como ler a agenda" começa aberta, pode ser fechada e a escolha fica guardada; ausência do cadastro aparece como "Folga", "Férias" ou "Ausência", e "Bloqueado" só para o bloqueio feito na agenda. | ✅ |
| Calendário do celular | "Pôr no calendário do celular" entra na spec 005 (FR-071): abre o evento pronto pela tela do sistema, sem permissão de calendário. | ✅ |
| Push no Android | Antes do beta, como primeira fatia de notificações, logo depois da agenda. | ✅ |
| Agendar para outra pessoa | No MVP, pela observação. "Para quem é" e o agendamento em dupla viram uma spec P1 durante o beta. | ✅ |
| Atendimento mais silencioso | Preferência salva no perfil ("Prefiro um atendimento mais silencioso"), na spec de perfil e privacidade. | ✅ |
| Análise de uso | Chave em Privacidade para a cliente ligar ou desligar. Se começa ligada ou desligada, o advogado decide. | 🟡 |
| Pacotes e fidelidade | Fora do MVP (P2). Perguntar aos salões do beta. | ✅ |
| Pedir avaliação na loja | Só depois de um atendimento concluído com nota 4 ou 5 no app, e no máximo a cada 3 meses. | ✅ |
| Tamanho do texto longo | Testar 16 em vez de 14 no beta; sem mudança agora. | ✅ |
| AppBeleza | Uma olhada rápida antes do beta (ficha da loja e uso como convidada), com as mesmas regras do REA. | ✅ |
| Envio do banco da agenda (spec 005) | Liberado pelo dono em 27/11/2026, depois da revisão de segurança independente e das conferências das correções. | ✅ |
| Notificações lidas e lista de espera vencida | Notificações lidas e entradas da lista de espera de dias passados são apagadas depois de **90 dias** (dono, 27/11/2026). | ✅ |
| Limite da lista de espera | 31 entradas ativas por salão e 60 no total, por conta (revisão de segurança da spec 005; o dono pode trocar os números). | ✅ |
| Refinamento de UX | O dono vai passar uma lista de ajustes pontuais nas telas do Horélia Negócios e, na hora certa, do app da cliente; viram uma rodada própria de refinamento (27/11/2026). | 🟡 |
| Orquestrador numa sessão local | O dono quer o orquestrador numa sessão no computador dele, para testar no aparelho e fazer QA; o estado e as pendências ficam em `docs/engineering/ORQUESTRADOR.md` (27/11/2026). | ✅ |

## 6.3 Decisões técnicas do orquestrador (30/11/2026)

Detalhes técnicos dentro das specs aprovadas, decididos pelo orquestrador e avisados ao
dono em uma linha.

| Tema | Decisão | Status |
|---|---|---|
| Login com Google e Apple depois da T117 | As janelas nativas (`google_sign_in`, `sign_in_with_apple`, `crypto`) ficam no app da cliente, atrás de uma interface do `horelia_auth` que devolve o `idToken` e o nonce; o pacote e o Negócios não carregam os plugins (spec 003, T079 a T084). | ✅ |
| Frequência do E2E | O `e2e.yml` roda sob demanda e antes de cada release, como a P8 da spec 003, até o dono escolher uma frequência fixa (Q24). | 🟡 |
| E24 e E25 no Chrome | O Negócios ganha `flutter_driver` e `integration_test` (do próprio Flutter) só para o teste, como a research R24 da spec 005 previa. | ✅ |
| Plano e data-model da 005 contra o código | Onde divergiam, vale o código, e a arquitetura descreve o código (T137). | ✅ |
| Testes de imagem fora do Linux | Nos dois apps, os testes com a marca `golden` não rodam no Windows nem no Mac: o texto sai com alguns pixels de diferença e o hook de push travava. Valem no CI e na sessão da nuvem (01/12/2026). | ✅ |
| Onde roda o orquestrador | **Dono, 01/12/2026:** o orquestrador volta para a conversa da nuvem (Linux, com Docker). A sessão no computador do dono fica como bancada de teste (celular, Chrome, painéis), sem integrar nem fazer push. Substitui a linha "Orquestrador numa sessão local" da 6.2. O método está no `ORQUESTRADOR.md`, seção 1. | ✅ |
| Lembrete aberto sozinho por link (T142, 01/12/2026) | Vale a regra de fluxo 15: a tela ganha uma saída ("Fechar", que volta para o detalhe do agendamento) quando não há tela embaixo. Feito em 02/12/2026. | ✅ |
| Cancelar pelo salão quando o horário já mudou (T142, 01/12/2026) | Ao receber `invalid_appointment_status`, o painel recarrega o agendamento e mostra o aviso conforme a situação real: "já foi cancelado" ou "já começou". Hoje ele sempre diz que já começou e não recarrega. Feito em 01/12/2026 (texto novo: "Esse horário já tinha sido cancelado."). | ✅ |
| "Sair" enquanto o convite é aceito (T142, 01/12/2026) | Fica desligado até a resposta, como manda a regra de fluxo 13. | ✅ |
| Sair da conta sem internet (spec 006, FR-020, 01/12/2026) | O celular para de mostrar avisos da conta na hora. O servidor esquece o aparelho na hora quando há internet; sem internet, esquece quando outra conta registrar o aparelho, no primeiro envio recusado ou em até 90 dias. Não se cria uma chamada sem login só para isso. | ✅ |
| Idade mínima de pacote nas funções (spec 006, 01/12/2026) | Pacote novo das Edge Functions entra com versão exata e publicada há pelo menos 14 dias: a função roda com a chave de serviço no ambiente, e versão do mesmo dia é risco de cadeia de suprimentos. Primeira aplicação: o pacote do Sentry (ADR-0034). | ✅ |
| Função de avisos, canal de push (spec 006, 01/12/2026) | Erro geral do serviço de push (chave recusada, limite, queda) para os envios de push daquela rodada sem gastar tentativa dos demais; os e-mails seguem. Sem os segredos do Resend a função continua parando antes de reservar qualquer aviso, então o push também espera. | ✅ |
| Permissões de biometria no Android (01/12/2026) | A checagem nova do CI achou `USE_BIOMETRIC` e `USE_FINGERPRINT` no app compilado. Vêm do pacote que guarda a sessão (`flutter_secure_storage`), não pedem nada à cliente e o app não usa biometria: entram na lista de permitidas com o motivo anotado no script. Tirá-las do manifesto fica para avaliar com teste no aparelho. | ✅ |
| Hora no texto da notificação (spec 006, 01/12/2026) | Sai "09:00", no formato do resto do app, e não "9:00" como no exemplo da spec. | ✅ |
| "Novidades e ofertas" em Privacidade (spec 006, 01/12/2026) | A linha sai da tela de Privacidade (CLI-63): o dono já decidiu que esse tipo só aparece quando existir a spec dele (6.4). Feito em 02/12/2026. | ✅ |
| Lembrete atrasado no silêncio (spec 006, 01/12/2026) | A exceção do "mesmo dia" ao silêncio das 21h às 8h vale para cancelamento e afins, nunca para o lembrete: lembrete preso na fila espera as 8h do salão e é descartado se o horário já começou. | ✅ |
| Testes do banco que dependiam da hora (02/12/2026) | Três testes da spec 005 montavam "ontem" e "hoje" pela data do servidor e falhavam entre 21h e 8h de Brasília; as funções estavam certas. Regra para todo teste de banco: datas no fuso do salão ou relógio fixo, nunca `current_date` da sessão. | ✅ |
| Teste de ponta a ponta e minutos do GitHub (02/12/2026) | Cada rodada custa 60 a 75 minutos dos 2.000 do mês. Não se dispara rodada às cegas: corrige-se e investiga-se lendo o código e com testes locais, e só então uma rodada. | ✅ |
| Horários livres ignoravam bloqueios e folgas (02/12/2026) | Defeito da spec 005 achado pelo teste de ponta a ponta: a função dos horários livres ignorava bloqueios do salão e folgas, e a cliente só era recusada ao confirmar (nenhum horário chegou a ser marcado em dobro). Correção numa migration nova, que muda só a comparação, com teste. Na nuvem desde 02/12/2026. | ✅ |
| Recusa de conta excluída em qualquer tela (02/12/2026) | Feito uma vez na camada compartilhada: qualquer leitura ou escrita recusada com `account_deleted` encerra a sessão. No app da cliente ela vê "A sua sessão terminou…" e continua como convidada. No Horélia Negócios, decisão do orquestrador pela mesma regra: a tela de entrar mostra uma vez "A sua sessão terminou. Entre de novo para continuar." (avisado ao dono). | ✅ |
| Fotos de avaliação que sai do ar (spec 007, FR-018, 02/12/2026) | A pasta das fotos das avaliações passa a ser **privada**: uma regra do banco só deixa ler a foto de uma avaliação que está no ar naquele instante (e a autora, o salão e o admin, cada um o que pode). Quando a avaliação ou a foto sai do ar por qualquer motivo, a leitura fecha na hora, sem depender de mover arquivo nem de ferramenta. Recomendação da revisão de segurança, testada na pilha local. Custo: cerca de meio dia no banco e meio dia no app (o app carrega a foto com a chave pública ou com endereço assinado de poucos minutos); perde-se o cache público. A fila de limpeza continua só para apagar de verdade. Os apps carregam a foto com a chave pública e **não usam endereço assinado**: um endereço assinado emitido com a foto no ar continuaria valendo depois da retirada, pelo prazo que quem pediu escolher. | ✅ |
| Frases de aviso nos e-mails e exemplos (02/12/2026) | A decisão do dono sobre a preposição vale também para os e-mails e os exemplos: "Horário confirmado · Studio Bela Flor", "Lembrete: seu horário · Studio Bela Flor", "Studio Bela Flor cancelou o seu horário", "Abriu uma vaga · Studio Bela Flor"; o exemplo da tela de permissão é igual ao aviso de verdade ("Lembrete: amanhã às 14:30 · Studio Bela Flor", "Você vem? Toque para confirmar."). O texto do convite para avaliar e o da resposta do salão são neutros quanto ao gênero do serviço e sem artigo antes do salão. | ✅ |

## 6.4 Respostas de 01/12/2026 (spec 006, notificações no celular)

O dono respondeu "como recomendado" às escolhas da spec 006, levadas como cenas do que a
cliente vê.

| Tema | Decisão | Status |
|---|---|---|
| Quando o celular toca | No lembrete, no cancelamento pelo salão e na vaga da lista de espera. "Horário confirmado" não toca: fica na lista de avisos do app. | ✅ |
| Quando oferecer as notificações | No cadastro e, para quem disse "Agora não", mais uma única vez depois do primeiro "Horário marcado". Depois, só em Perfil → Notificações. Muda "uma vez" (23/11/2026) para "no máximo duas". | ✅ |
| O que já vem ligado | Lembretes sempre; vagas da lista de espera, notificação do app e e-mail ligados. | ✅ |
| Tipo desligado | Não toca nem vai por e-mail, mas continua na lista de avisos do app. | ✅ |
| "Hora de voltar" e "Novidades e ofertas" | Não aparecem até as specs deles. | ✅ |
| Silêncio à noite | Fixo, das 21h às 8h no fuso do salão. | ✅ |
| Texto da notificação | Mostra a hora e o salão, **sem o nome do serviço** ("Lembrete: amanhã às 9:00 na Clínica Rosa"); o serviço aparece ao abrir o app. Substitui a recomendação da spec, que mostrava o texto completo. | ✅ |
| Botão "Vou, sim" na notificação | Fica para uma fatia seguinte; tocar abre o horário com "Confirmar presença". | ✅ |
| Projeto do Firebase | Decisão técnica do orquestrador: um projeto agora, com os apps `dev` e `stg`; a produção ganha o dela junto com o Supabase de produção. | ✅ |
| Plano da spec 006 | **Aprovado pelo dono em 01/12/2026** (`specs/006-push-e-preferencias/plan.md`). O Firebase entra só para a entrega da notificação ao Android (FCM); banco, login e funções continuam no Supabase. | ✅ |
| Celular novo, conta antiga | O convite para ligar as notificações aparece uma vez logo depois de entrar num celular que ainda não respondeu (além do cadastro e do primeiro "Horário marcado"). | ✅ |
| Lembrete e cancelamento do mesmo horário | O cancelamento toma o lugar do lembrete na bandeja do celular. | ✅ |
| Notificação de horário que já passou | Some sozinha quando o horário começa (a de vaga, quando o dia acaba); o aviso continua na lista do app. | ✅ |
| Botão "Enviar uma notificação de teste" | Sem botão; o dono confere pelo roteiro de teste. | ✅ |
| Convite em celular novo: dois detalhes (leitura da frente, avisada ao dono em 01/12/2026) | Se ela entra na conta no meio de outra tela (por exemplo, ao agendar), o convite não interrompe: aparece depois do "Horário marcado". O "Agora não" depois de entrar vale como o do cadastro: no máximo dois convites por celular. | 🟡 |
| Preposição antes do nome do salão na notificação | **Dono, 01/12/2026: opção A.** O texto fica sem preposição, com um ponto no meio: "Lembrete: amanhã às 09:00 · Clínica Rosa". Vale para todos os avisos que mostram hora e salão. | ✅ |
| Banco da spec 006 | **"Pode enviar o banco da 006", dono, 01/12/2026**, depois da revisão de segurança independente (veredito final "pode enviar") e da pilha completa rodada pelo orquestrador no `563a5c0` (52 arquivos, 1.810 testes). O envio para o celular nasce desligado. **Aplicado na nuvem pelo CI em 02/12/2026** (`6230276`). | ✅ |

## 6.5 Respostas de 01/12/2026 (spec 007, favoritos e avaliações)

O dono respondeu "007 como recomendado": as 8 escolhas do fim da
`specs/007-favoritos-e-avaliacoes/spec.md` ficam na opção A. O texto completo de cada
opção está na spec.

| # | Tema | Decisão | Status |
|---|---|---|---|
| 1 | Prazo para avaliar e lembrete | 30 dias para avaliar; umas duas horas depois do atendimento chega um aviso convidando. | ✅ |
| 2 | Uma por visita ou uma por salão | Uma avaliação por salão; a cada visita nova ela pode avaliar de novo, e a nova fica no lugar da anterior. | ✅ |
| 3 | Aparece na hora ou espera análise | Aparece na hora; se o salão achar que fere as regras, pede análise, e a Horélia decide. | ✅ |
| 4 | Nome da autora | Primeiro nome e a inicial do sobrenome ("Juliana M."). | ✅ |
| 5 | Quando a nota do salão aparece | A partir de 3 avaliações; antes disso o cartão não mostra nota. | ✅ |
| 6 | Quem do salão responde | Dona e gerência respondem; a profissional vê, mas não responde. | ✅ |
| 7 | Favoritar profissional | Por enquanto, só salões. | ✅ |
| 8 | Destaques das clientes | Os três destaques mais marcados aparecem na aba Avaliações, embaixo da nota. | ✅ |

Próximo passo: uma frente ajusta a spec com as respostas e escreve o plano, que o dono
aprova antes de qualquer código. O banco só sobe depois do "pode enviar" e da revisão de
segurança.

**Plano da spec 007: aprovado pelo dono em 01/12/2026**, "como recomendado" nas três
escolhas que o plano trouxe (`specs/007-favoritos-e-avaliacoes/plan.md`):

| Tema | Decisão | Status |
|---|---|---|
| Filtro por nota | Os filtros ganham a linha "Nota", com "4 ou mais" e "4,5 ou mais", além de "Melhor avaliados" (pede ajuste na prancha da CLI-13). | ✅ |
| Quando sai o "Como foi?" se o salão esquece de concluir | O convite para avaliar sai só quando o atendimento fica concluído, respeitando o silêncio; nunca leva a uma tela que não deixa avaliar. | ✅ |
| Falta marcada por engano e corrigida | A avaliação que saiu do ar volta sozinha quando o salão corrige para "concluído". | ✅ |

Próximo passo: uma frente aplica as três respostas e gera as tarefas; o banco da 007 só
sobe depois da revisão de segurança independente e do "pode enviar" do dono.

**Levado ao dono em 02/12/2026 e respondido no mesmo dia** (achado da revisão da correção dos
bloqueios; já existia antes dela):

| Tema | Opções | Status |
|---|---|---|
| Bloqueios e folgas de um salão encerrado ou de um cadastro desativado | **Dono, 02/12/2026: opção A.** Ao encerrar o salão ou desativar o cadastro da profissional, os bloqueios e folgas futuros de lá deixam de valer e não escondem mais os horários dela em outro salão. Pede uma migration nova, com revisão independente e "pode enviar". | ✅ |

**Levado ao dono em 02/12/2026 e respondido no mesmo dia** (achados da revisão de segurança do
banco da 007):

| Tema | Opções | Status |
|---|---|---|
| Resposta do salão com o nome da cliente depois de a conta ser excluída | **Dono, 02/12/2026: opção A.** Quando a conta é excluída, a resposta do salão às avaliações dela sai do ar junto; a avaliação fica como "Cliente da Horélia". | ✅ |
| Salão que tira avaliação ruim do ar marcando "faltou" | **Dono, 02/12/2026: opção A.** Quando a falta é marcada depois de a avaliação já estar publicada, a Horélia é avisada para olhar (entra na lista de pedidos de análise do admin). | ✅ |
| Pedir análise de novo depois de uma recusa | **Dono, 02/12/2026: opção A.** No beta, o salão não pode pedir análise de novo sobre a mesma avaliação depois de uma recusa. | ✅ |

**Dono, 02/12/2026: "pode enviar os bloqueios e o banco da 007, resto como recomendado".**

| Tema | Decisão | Status |
|---|---|---|
| Correção dos bloqueios (`private.compute_slots`) | **"Pode enviar".** Revisão independente com veredito "pode enviar"; pilha completa rodada pelo orquestrador (53 arquivos, 1.850 testes). Sobe num push próprio. **Aplicada na nuvem pelo CI em 02/12/2026** (`c764768`). | ✅ |
| Banco da spec 007 | **"Pode enviar".** Revisão independente e reconferência com veredito "pode enviar" sobre o `29f7eef`. Antes de subir entram as três regras que o dono acabou de decidir (resposta do salão, "faltou", pedir análise de novo), ainda dentro das migrations não aplicadas, com reconferência independente só desses commits; se aparecer algo fora do combinado, o envio para e o dono é avisado. | ✅ |
| Pranchas da spec 007 (NGW-05, CLI-44, CLI-24, CLI-13) | **Aprovadas**, com as cinco escolhas na opção recomendada: abas "Agenda" e "Avaliações" no topo do Negócios, com o número das sem resposta; salão com menos de 3 avaliações mostra "A nota do lugar aparece a partir de 3 avaliações"; a profissional vê o filtro "Sem resposta" mesmo sem poder responder; não se pede análise de novo depois de uma recusa; o prazo da análise fica fora do texto da tela. | ✅ |
| Regras de conteúdo das avaliações | Seis motivos tiram uma avaliação do ar: ofensa ou discriminação, dado pessoal de alguém, propaganda, assunto que não é a visita, foto sem autorização ou imprópria, e avaliação falsa. Nota baixa sozinha nunca é motivo. Vai para os termos de uso, a validar com o advogado. | ✅ |
| Quem analisa no beta | O dono, em até 2 dias úteis; a avaliação fica no ar enquanto isso. | ✅ |
| Aviso de sessão terminada no Horélia Negócios | Confirmado: a tela de entrar mostra uma vez "A sua sessão terminou. Entre de novo para continuar." | ✅ |

**Dono, 02/12/2026: "pode enviar os bloqueios de salão encerrado, recusar como recomendado".**
Vale para as duas migrations (`20261202130000` e `20261202130100`), que sobem juntas, depois
de duas passadas de revisão independente com "pode enviar" e da pilha completa rodada pelo
orquestrador. **Na nuvem desde 02/12/2026** (push `60653c0`; o CI aplicou as duas migrations).

| Tema | Opções | Status |
|---|---|---|
| Folga ou bloqueio novo em cadastro desativado | A dona do Studio C desativa o cadastro da Bianca e as folgas de lá deixam de valer. Depois, sem reparar, lança uma folga nova no cadastro desativado, que volta a esconder os horários da Bianca no outro salão. A) recusar folga e bloqueio em cadastro desativado, com aviso no app (recomendada); B) deixar como está. **Resposta: A, recusar.** | ✅ |

Decisão técnica do orquestrador (02/12/2026): se o cadastro for reativado, as folgas e os
bloqueios que foram liberados não voltam sozinhos.

Reconferência do banco da spec 007 (02/12/2026): a entrada do sistema "falta marcada depois
da avaliação" aparecia para a dona do salão no registro de auditoria. Como o dono decidiu que
o salão nunca vê essa entrada, a correção entra antes do envio, sem nova pergunta.
Corrigida, reconferida ("pode enviar") e enviada para a `main` no mesmo dia, junto com o
resto do banco da 007.

**Banco da spec 007 na nuvem desde 02/12/2026** (push `f7b40ae`; o CI aplicou as oito
migrations). Falta o dono conferir no SQL Editor os três pontos do `quickstart.md` da 007,
seção 7.

**Dono, 02/12/2026:** "termine então tudo que dá pra terminar mantendo nossa estrutura de
desenvolvimento e passando por todas as etapas, para preparar para podermos focar direto com
o app no celular, e também continue as specs do web do Negócios para concluirmos."

O que o orquestrador fez com isso (a aprovar pelo dono em cada spec):

- o Horélia Negócios do beta foi dividido em três specs: **008**, marcar para a cliente (com
  ou sem app), encaixe e ficha da cliente; **009**, serviços, equipe e horários pelo salão;
  **010**, primeiros passos, acesso da equipe e publicação na web;
- proposta para depois do beta: comanda e caixa, WhatsApp, painel web do admin e a cobrança
  da assinatura;
- a spec 007 fecha com todas as etapas (revisão independente do código, cenários de ponta a
  ponta das avaliações, conferência final), menos o que espera o celular (fotos e push);
- um roteiro único para a bancada no celular (`docs/engineering/bancada-no-celular.md`), e a
  rodada de design no app de verdade logo depois dela.

**Dono, 02/12/2026: "008, 009 e 010 como recomendado".** As três specs do Horélia Negócios
estão aprovadas, com todas as escolhas na opção recomendada:

- **Spec 008** (marcar para a cliente e ficha da cliente), escolhas 1 a 8, todas A: encaixe
  em qualquer minuto livre, com confirmação e marca "fora da jornada" fora do horário, nunca
  por cima de outra cliente; ficha de quem não usa o app com nome e celular, uma por celular
  em cada salão; juntar ficha e conta quando o salão pede e a cliente aceita no app; dona e
  gerente veem todas as fichas, a profissional só as das clientes dela; busca só entre as
  fichas do próprio salão, sem revelar quem tem conta; o horário marcado pelo salão aparece
  direto para a cliente, com "Marcado pelo salão" e um aviso; o salão remarca dia, horário e
  profissional, não os serviços; a anotação do salão entra na cópia dos dados da cliente, com
  aviso ao salão (ponto para o advogado).
- **Spec 009** (serviços, equipe e horários pelo salão), 1A, 2A, 3B, 4A, 5A, 6B, 7A, 8A: só a
  dona muda preços, equipe e regras; sem preço por profissional; ao diminuir o horário do
  salão, as jornadas são ajustadas junto depois de uma confirmação; a mudança vale na hora;
  identidade e fotos aparecem e a Horélia modera depois; a dona pode apagar os dados de quem
  saiu da equipe, depois de desativar o cadastro; salão suspenso pode editar, e nada aparece
  até voltar; a importação do admin depois que o salão editou é recusada, a menos que o admin
  confirme.
- **Spec 010** (primeiros passos, acesso da equipe e publicação na web), escolhas 1 a 8, todas
  A: a Horélia cria o rascunho do salão e convida a dona; recepção não vira papel separado;
  segundo passo na entrada para dona e gerência, opcional para a profissional; "computador
  compartilhado" termina a sessão ao fechar o navegador ou em 8 horas; o teste de 30 dias
  começa na aprovação e nada trava no fim; o e-mail de quem não aceitou o convite é apagado 30
  dias depois de o convite vencer; aviso no navegador: a profissional recebe os dela, dona e
  gerência os do salão; versão nova mostra um aviso e nunca recarrega no meio de uma ação.

Próximo passo de cada uma: o plano, para o dono aprovar antes de qualquer código. Ordem
recomendada para construir: 009, 008, 010.

Decisões técnicas do orquestrador na segunda leva da spec 007 (02/12/2026):

- o aspecto "travado" (apagado) de chips, estrelas e botão de fechar entra no `horelia_ui`,
  porque as pranchas aprovadas da CLI-44 mostram assim;
- o subtítulo da preferência do convite na CLI-62 fica "Um convite para avaliar, depois de
  cada atendimento." até a rodada de design;
- avaliação tirada do ar pela Horélia: basta o texto no cartão do agendamento ("A sua
  avaliação foi tirada do ar: <motivo>"); abrir a tela ao tocar fica para a rodada de design;

- a tela de avaliações do Horélia Negócios fica em `/e/:id/reviews`, no padrão da agenda;
- as barras de notas e "As clientes destacam" do Negócios vêm da mesma leitura pública do
  perfil do lugar, sem função nova no banco;
- os ícones e o selo de contagem que a prancha NGW-05 pede entram no `horelia_ui`;
- "Pedido de <data>" só aparece quando o banco manda a data; a data na lista entra num lote
  futuro do banco, junto com as respostas de exemplo que faltam (admin e e-mail do convite).

Decisões técnicas do orquestrador depois da revisão independente (02/12/2026):

- a folga ou o bloqueio que já começou é cortado no momento da liberação, em vez de ser
  apagado inteiro: o que já passou continua no histórico da agenda;
- a recusa de folga e bloqueio em cadastro desativado (opção A da pergunta acima) fica
  pronta num ramo à parte e só vai para a `main` com a resposta do dono;
- o aviso "as folgas futuras dela deixam de valer" ao desativar um cadastro entra na
  próxima rodada do Horélia Negócios.

Decisões técnicas do orquestrador nas specs do Horélia Negócios (02/12/2026):

- enquanto o dono não aprova os três planos, as listas de tarefas da 009 e da 008 e as
  pranchas da 009 são preparadas como **rascunho**, partindo das escolhas recomendadas;
  nenhum código antes da aprovação;
- spec 009: o logo e a capa do salão passam pelo mesmo caminho das outras fotos
  (`add_photo`, com a declaração de autorização), e não por gravação direta em
  `establishments` (constitution VII, FR-038);
- números de ADR: o 0036 ficou com o CI; a 009 usa o **ADR-0037**, a 010 fica com 0038 a
  0040 e a 008, se precisar, começa no 0041;
- o `ARCHITECTURE.md` da 009 é atualizado pela frente de documentos da spec, como na 007.

Decisões técnicas do orquestrador depois da conferência das specs antigas (F55, 02/12/2026):

- quem tenta abrir algo de um salão em que não trabalha recebe sempre a mesma resposta,
  "não encontrado", exista ou não o que procurou (001 T063); hoje a diferença entre as duas
  respostas revela que o horário existe. Muda só o banco; entra no próximo lote de
  migrations, com revisão e o "pode enviar" do dono;
- as três dúvidas da `casos-de-borda-T135.md` (005 T150): a folha do lembrete aberta por
  link ganha "Fechar"; cancelar um horário que outra pessoa já cancelou mostra o texto
  certo e recarrega o detalhe; "Sair" fica desligado enquanto o convite é aceito (regra 13);
- faixas de numeração por spec: ponta a ponta 009 = E50 a E59, 008 = E60 a E69, 010 = E70
  a E79; pgTAP 160 a 169, 170 a 179, 180 a 189; disputa 16 a 18, 19 a 28, 010 do 29 em
  diante.

Decisões técnicas do orquestrador sobre as três specs do Negócios juntas (03/12/2026):

- a casca e o menu (`SalonShell`, NGW-06) são da 009; a NGW-38 da 010 vira ajuste da NGW-06;
- um só guarda de texto digitado e não salvo, o `UnsavedChangesGuard` da 009;
- o CAPTCHA nasce desligado na pilha local e é ligado numa tarefa própria da 010, para
  não quebrar os testes de ponta a ponta nem a ferramenta; chave nova
  `TURNSTILE_PAGE_URL` para o app da cliente e a ferramenta;
- o Negócios publicado recusa a partida sem os dados reais ligados (005 T147).

Para o dono, sem pressa (a conferência separou; nenhuma trava o beta por convite):

- **Teto de horários por conta, somando todos os salões** (005 T153). Hoje cada salão
  limita quantos horários futuros uma cliente pode ter com ele (padrão 3), mas não há
  limite somando os salões; contas falsas poderiam lotar uma agenda. Proposta: 10 horários
  futuros e 5 marcados por hora, por conta. Precisa estar pronto antes de abrir nas lojas.
- **E-mail que recebe os avisos do salão** (005 T154). Hoje vai para o e-mail de contato
  que a dona digitou, sem confirmar. Proposta: usar o e-mail com que ela entra no
  Negócios, que já é confirmado pelo código; cabe na spec 010. Depois do beta.
- **"Sair de todos os lugares" no app da cliente** (010 T008). A spec diz que os outros
  aparelhos saem na ação seguinte; do jeito que o app lê os dados, saem em até 1 hora.
  Proposta: aceitar "em até 1 hora" no app da cliente e manter imediato no Negócios.
- **Dois cancelamentos quase juntos no salão.** O banco aceita o segundo como se fosse o
  primeiro e não guarda o motivo digitado por ele. Avisar a segunda pessoa pede uma
  mudança pequena no banco; fica para o próximo lote.

Decisões técnicas do orquestrador depois das frentes F63 a F65 (03/12/2026):

- **Levas de migrations da spec 005** (achado F14 da análise, fechado em 03/12/2026). O
  plano da 005 ("Como as migrations e a function chegam à nuvem", passo 2) não dizia se as
  migrations 1 a 7 podiam subir antes das 8 a 11. Na prática, a cadeia subiu inteira: as 13
  migrations da 005 chegaram à nuvem juntas em 27/11/2026, depois das specs 003 e 004, com
  pgTAP, lint e o roteiro de disputa verdes no mesmo push. Regra daqui em diante: uma spec
  sobe como uma cadeia só, a não ser que o plano dela diga quais levas podem subir
  separadas; correções depois disso entram como migrations novas (como as de 01 e
  02/12/2026).
- **Liberar um bloqueio que não existe mais** (Negócios, spec 005): fecha o painel, lê a
  agenda de novo e avisa "Esse bloqueio não existe mais.", no mesmo padrão do cancelar da
  T150. Antes o painel ficava aberto com um erro genérico e o botão ligado.
- **Bloquear entre 23:46 e 23:59** (Negócios): não sobra quarto de hora no dia, então a
  folha abre no dia seguinte, no horário de início que ela já usa num dia futuro. Depois
  das 23:00 a folha abre no próximo quarto de hora (era um defeito: abria às 23:00, já
  passado, e o banco recusava; consertado no `1330e99`).
- **Demonstração, manicure "fora do prazo de cancelar"**: o horário de exemplo cai sempre
  com o Studio aberto. De sábado depois das 17:30 até domingo às 09:00 não existe horário
  aberto dentro de 24 horas; nessa janela o exemplo vai para segunda às 09:00 e deixa de
  mostrar o caso "fora do prazo". Aceito assim: salão sempre aberto vale mais que o caso de
  prazo numa janela de 15 horas, e é só a demonstração.
- **Numeração de ponta a ponta do Descobrir (spec 004):** E26 e E27 (confirmados pela F67).
- **Rodar só uma parte do `e2e.yml`:** o workflow ganha uma entrada opcional para rodar só
  uma pasta de cenários (vazia roda tudo). Motivo: cada rodada inteira custa perto de 55
  minutos de CI, e consertar dois cenários não pede as outras vinte.
- **Permissão de localização nos testes de ponta a ponta (03/12/2026):** no emulador do CI
  o E26 recebe a permissão por comando, pelo servidor auxiliar, e o E27 toca "Agora não".
  Motivo: o app pede e o Android abre o pedido (visto na rodada `47036008529`), mas a
  ferramenta de teste não enxerga o diálogo nessa imagem do emulador (causa não fechada).
  O diálogo de verdade é conferido na bancada no celular.

### Planos 008, 009 e 010 aprovados e primeira onda do Negócios (03/12/2026)

- **Aprovação:** em 03/12/2026 o dono respondeu ao pedido de aprovação dos três planos com
  "em relação ao negócios também bora continuar mão na massa o projeto". O orquestrador leu
  como "planos aprovados, como recomendado": 009 com P1 = B (lista "Para decidir"); 008 com
  P1A, P2A e P3A; 010 com P1-A e P2-A. Se o dono disser outra coisa, as tarefas marcadas
  com a escolha são refeitas.
- **Spec 008, P1 a P3 (todas A):** o que o salão marca conta no limite de horários futuros
  que a cliente marca pelo app (P1A; o salão continua marcando sem limite); o que o salão
  marca ou remarca já dentro do prazo de cancelamento ganha um prazo menor, igual ao tempo
  que faltava, e a cliente que cancela não fica "fora do prazo" (P2A); a profissional que
  digita o celular de uma ficha que ela não vê recebe "Já existe uma ficha com este celular"
  com o nome e usa essa ficha, que passa a aparecer para ela depois de marcar (P3A).
  Detalhes em `specs/008-negocios-agendar-e-clientes/checklists/escolhas-do-plano.md`.
- **Telas:** as pranchas das três specs valem com as respostas recomendadas (009: 7
  perguntas; 008: 6; 010: 9) até o dono dizer o contrário. A rodada de design revê.
- **Ordem:** 009, depois 008, depois 010. O lote de ajustes do banco
  (`20261202140000` e `20261202140100`) entra antes das migrations da 009.
- **Continua esperando a palavra do dono:** o "pode enviar" do lote de ajustes do banco e,
  mais tarde, o do banco da 009 (depois da revisão de segurança independente); as duas
  regras da 010 que a spec não diz (limite de profissionais no teste grátis; base da taxa
  de cancelamento tardio no resumo do mês).
- **Mapa (004 T079):** aberto para implementação antes das chaves, porque o dono vai
  criá-las agora e testar no celular. Sem chave o app continua como hoje.

### Decisões técnicas do orquestrador na primeira onda da 009 e no mapa (03/12/2026)

- **Fotos do salão na web:** as duas versões saem pelo `canvas` do navegador, sem o pacote
  `image` (ADR-0037). A prova mostrou que o caminho do plano travava a tela por 7 a 8
  segundos em PNG e WebP num computador fraco e não convertia para JPEG.
- **Base do Negócios antes do banco:** a casca do salão entrou na `main` com o menu
  desligado (`SALON_SETTINGS_ENABLED`), antes de o banco da 009 existir na nuvem, para as
  outras histórias partirem dela. Desligado, as rotas novas mostram "não encontrada".
- **Rota `/e/:id/salon`:** lista das partes do salão no celular, fora do contrato, aceita.
- **Recusa com detalhe:** `ConflictFailure` ganhou `detail` (campo ou dia da recusa).
- **Ferramenta de importação (F70, ainda no ramo):** `check` aceita `--env` opcional para
  avisar que o salão já edita pelo Negócios; a data aparece no dia de Brasília; o import
  para antes de subir fotos quando o salão editou e não veio `--replace-salon-edits`.
- **Mapa:** `google_maps_flutter` 2.20.0 (o ADR-0028 não fixava a versão); a chave do
  Android vem do `config/<env>.json` e chega ao manifesto pelo Gradle; sem permissão nova.
  A busca por área arredonda o centro a 3 casas e limita o raio entre 500 m e 50 km.

### Decisões técnicas do orquestrador na segunda leva de 03/12/2026 (009 e 008)

- **009, acesso de quem excluiu a conta:** o cadastro da profissional aparece com acesso
  `none`, porque a 004 já solta o cadastro da conta. O `tasks.md` dizia `no_access`.
- **009, `get_salon_team`:** leva `can_edit_profile` por cadastro (a profissional edita só o
  próprio perfil).
- **009, importação:** os campos novos (`time_off_released`, `blocks_released`,
  `replaced_salon_edits`, `salon_edited_at`) ficam dentro de `summary`; a recusa
  `salon_edited_since_import` leva a data no detalhe. A ferramenta já lê assim.
- **009, Serviços no Negócios:** o repositório de serviços também lê nichos, tipos e a
  equipe ("Quem faz"). A ordem muda por setas, sem arrastar, até a rodada de design.
- **008, `professional_required`:** a posição do serviço conta de 1.
- **008, `client_overlap`:** o detalhe é um objeto (`appointment_id`, `starts_at`); o app da
  cliente, que hoje lê só o id da 005, passa a aceitar os dois formatos.
- **008, avisos:** os três avisos novos e o pedido de juntar histórico saem na categoria do
  Android "Seus horários"; "Confirmações e lembretes" é o nome do grupo nas preferências
  do app. As frases abrem com o nome do salão, sem artigo, como decidido em 02/12.
- **008, telefone de outro país:** `+55` nessa entrada é recusado como formato inválido,
  sem motivo próprio.
- **Integração:** os commits da lista e do formulário de Serviços entraram juntos num só,
  porque a lista sozinha não compilava.

### Revisão de segurança do banco da 009 (03/12/2026)

- **Veredito da revisão independente:** pode enviar depois de corrigir o limite de tamanho
  da semana (no máximo 28 faixas). Decidido pelo orquestrador: a trava que impede fechar o
  dia e reservar ao mesmo tempo (falha anterior à 009) entra no lote da 009, numa migration
  nova; a marca da importação passa a ser um sinal próprio da função; `last_edited_by` e
  `kept_by` entram na exclusão de conta.
- **Para o dono decidir:** a prévia de folga avisa que a profissional está ocupada em outro
  salão, sem dizer onde nem com quem; testando horário por horário, a dona de um salão
  descobre os horários ocupados dela no outro. Recomendação: manter (só "ocupada", sem
  nome nem salão; sem isso a folga cairia em cima de um horário marcado).
- **Para o advogado:** depois que a profissional exclui a conta, o perfil público dela no
  salão (apresentação e foto) continua até a dona apagar (escolha 6B da 009).

### Decisões técnicas do orquestrador na terceira leva de 03/12/2026 (009)

- **Recusas por tamanho no banco da 009:** semana com mais de 28 faixas ou lista com mais
  de 200 itens é recusada com códigos que já existiam (`too_many_items`, `invalid_order`,
  `invalid_change`); nenhum código novo.
- **Disputa:** a 009 ficou com os cenários 17 a 21; a 008 começa no 22 (até o 31) e a 010 no 32.
- **"Eu também atendo":** usa o nome da conta da dona; se a conta não tiver nome, abre o
  formulário em vez de criar direto.
- **Equipe, o que fica para a rodada de design:** a data "Desativada em", os dias de
  trabalho na lista e o fuso em `get_salon_team` pedem campo novo no banco; entram num lote
  posterior, para não reabrir o banco da 009 no meio da revisão de segurança.
- **Salvar na ficha da profissional (NGW-10):** grava perfil, serviços e jornada, nessa
  ordem; com serviço desmarcado e jornada mudada juntos, a folha "O que muda" mostra a dos
  serviços.

### Decisões técnicas do orquestrador na terceira leva de 03/12/2026 (008 no app da cliente)

- **CLI-47 "Juntar histórico":** abre como folha por cima da lista quando vem dos avisos e
  como tela própria, com saída para o Início, quando vem por link, push ou e-mail.
- **Pedido que não vale mais** (cancelado pelo salão ou celular da conta mudado): "Este
  pedido não vale mais. Nada mudou no seu histórico. Se quiser juntar, fale com o salão."
- **`get_merge_request`:** o banco da 008 passa a mandar a data da resposta, o logo e o
  endereço do salão, para a tela ficar igual à prancha.
- **Folga cancelada depois de começada (009):** o banco encerra só o restante, como a
  FR-030 diz; apagar a folga inteira era engano do banco, não regra nova.
- **Juntar frentes paralelas:** telas feitas ao mesmo tempo que mexem no mesmo arquivo de
  textos, no roteador e no DI entram na `main` por uma frente que as põe em fila reta.

### Decisões técnicas do orquestrador: Regras, fotos e numeração (03/12/2026)

- **Antecedência mínima (NGW-13):** digitada em minutos por enquanto, porque o padrão é 30
  minutos e a prancha em horas o perderia; a forma final fica para a rodada de design.
- **Histórico das regras (NGW-13):** fica para um lote posterior do banco (não há leitura).
- **Fotos (NGW-15):** a profissional vê só a própria foto e o portfólio dela; a gerência vê
  a galeria só para consulta (T077). Os códigos de recusa de foto ficam no núcleo.
- **Folga já terminada:** cancelar de novo não muda nada (antes apagava o trecho vivido).
- **Numeração do pgTAP:** a 009 usou 160 a 170; a 008 começa no 171 e a 010 no 181.

### Revisão de segurança do banco da 009: veredito final (03/12/2026)

- **"Pode enviar"** para os 18 commits do ramo (`f9b1191` a `6e5d14f`, nove migrations,
  `20261203120000` a `20261203120800`), conferidos sozinhos e com o lote de ajustes da 007 por
  baixo. Ordem de envio, cada um depois do "pode enviar" do dono: o lote de ajustes, depois o
  banco da 009 junto com a ferramenta do admin (a função antiga da importação é revogada).

### Horários e folgas juntos com a Equipe (009, 07/12/2026)

- O texto do erro da jornada fora do horário do salão mudou, porque "no {dia}" ficava "no
  segunda": agora é "A jornada precisa caber no horário do salão. {dia}: o salão fecha às
  {hora}.", e um texto à parte para o dia em que o salão não abre. Vai para a rodada de
  design se o dono quiser outro.
- O fim do dia é "24:00" só como fim de faixa; como começo continua recusado.
- A demonstração ainda apaga a folga inteira ao cancelar (o banco corta só o restante,
  FR-030); não aparece na tela, porque a lista só mostra as folgas por vir ou em curso.

### Decisões técnicas da spec 010 na prova e na publicação (07/12/2026)

- 07/12/2026, spec 010 (técnica, ADR-0040): o painel registra o `push-sw.js` no próprio
  `flutter_bootstrap.js` e não registra mais o service worker do Flutter, que no mesmo
  escopo cancelava o `push-sw.js` (provado no Chromium).
- 07/12/2026, spec 010 (técnica, ADR-0031): sem as chaves do Cloudflare, o job
  `negocios-web` só confere e avisa, e essa execução conta como feita para a área (não ocupa
  uma máquina a cada push). Para o orquestrador mudar: pôr `"negocios-web": "Publish to
  Cloudflare Pages"` em `PROOF_STEPS` do `tools/ci/changes.py` faz o job rodar a cada push
  até a primeira publicação de verdade.
- 07/12/2026, spec 010 (técnica, ADR-0031): o `wrangler` 4.166.0 fica fixado com um lockfile
  próprio em `tools/ci/wrangler`, fora do `package.json` da raiz (que é só dos hooks,
  ADR-0014).
- 07/12/2026, spec 010 (técnica): o `checks.yml` ganhou a área `negocios_web` (saída e
  filtro), sem a qual o job novo não teria área para comparar.

### Pacotes compartilhados da spec 010 (F85, 07/12/2026)

- "Sair de todos os lugares": primeiro a função do banco, depois a saída global do Auth. Se a
  função falhar, nada muda e a tela mostra o erro (regra 13). Se a função passar e a saída
  global falhar, este aparelho já saiu e a falha volta para a tela avisar. Texto sugerido para
  esse caso, junto da T008 com o dono: "Você saiu deste aparelho, mas não conseguimos encerrar
  os outros. Entre e tente de novo."
- O código errado do app autenticador vira o mesmo erro do código errado do e-mail
  (`ValidationFailure(code, invalidCode)`, tabela do ADR-0019).
- O cabeçalho `x-horelia-build` só vai quando o app passa o número; sem ele, nada muda.

### Funções do servidor da spec 010 (F86, 07/12/2026)

O contrato não dizia alguns nomes; a frente A da 010 precisa casar com eles (detalhes em
`supabase/functions/dispatch-notifications/testdata/README.md`, no ramo `feat/010-functions`):

- Campos dos e-mails novos: `invitation_id`, `invited_by_name`, `issued_by_platform`, `role`,
  `expires_at`, `establishment_id`, `trial_ends_on` e `return_reason` (o `reason` continua
  proibido no e-mail).
- Web Push na fila: `web_push_targets` (`subscription_id`, `endpoint`, `p256dh`, `auth`) e
  `web_push_data`; `finish_web_push_target(p_subscription_id, p_result)` com `sent`, `gone`
  (404 e 410, para apagar) ou `failed`. A chave `WEB_PUSH_VAPID_PRIVATE_KEY` é o escalar de
  32 bytes em base64url; a pública sai dela (o gerador da frente E segue esse formato).
- Funções novas pedidas ao banco: `second_step_locked_until(p_profile_id)` e
  `get_second_factor_reset_request(p_request_id)`, mais envoltórios públicos só para
  `service_role` das funções de `private` que a `second-step` chama. O passo do
  `account-cleanup` só roda com `second_factor_pending` e termina com `p_step='second_factor'`.
- Sem `NEGOCIOS_WEB_URL`, o convite termina `skipped` (`no_link`). Se a dona tiver que ver
  "E-mail não enviado", a contagem do banco precisa incluir o `skipped`.

### Ferramenta do admin da spec 010 (F87, 07/12/2026)

- Todo comando entra do mesmo jeito: e-mail, token do "não sou robô" colado (a página de
  teste do Turnstile abre com a chave do site; sem chave configurada, segue sem token), código
  do e-mail e código do app autenticador pela função `second-step`. Resposta que não tem 6
  dígitos vale como código de recuperação.
- `mfa enroll` recusa quem já tem segundo passo confirmado; quem barra o admin sem segundo
  passo é o banco.
- O antigo `plan --slug --plan` virou `plan set`; `plan activate` é novo (README da ferramenta).
- `publish` vira só "tirar da busca", com motivo obrigatório: o `admin_set_listed` serve só
  para moderação (FR-003, data-model). Ligar "aparecer na busca" é sempre da dona, no Negócios.
- `import --submit` fica escondido e recusa: o envio do salão para aprovação é da dona.
- `tools/web_push` (gerador das chaves VAPID, sem rede) entra no filtro de `functions` do CI.

### Banco da spec 008 (F82, 07/12/2026)

- Duas gravações no mesmo instante da agenda podiam dar deadlock (erro cru para quem marca).
  Marcar, encaixar e remarcar pelo salão tentam de novo até 5 vezes; a mesma regra entra nos
  caminhos do app da cliente (005), numa migration nova do mesmo pacote. Ordem das travas:
  cliente, salão (`FOR SHARE`), linhas, como na 005.
- Escolha P2A (encaixe dentro do prazo de cancelamento): vale o exemplo aprovado. O que o salão
  marca ou remarca já dentro do prazo pode ser cancelado "no prazo" até o início do horário; com
  as horas da regra ainda pela frente, vale a regra. O texto "prazo igual ao tempo que faltava"
  daria "fora do prazo" no próprio exemplo; o dono confirma no passo a passo (item 9).
- `booked_by`, `requested_by` e os outros `*_by` da 008 vão a nulo na exclusão da conta.
- Revisão F89: agendamento cancelado não dá à profissional acesso à ficha (FR-019, "atendeu ou vai
  atender"); as outras situações dão. Resposta sem `has_app` continua lida como "tem o app" no
  Negócios ("Sem app" nunca aparece por engano); as respostas reais sempre trazem o campo.
- Negócios da 008 (F84): as telas de clientes usam o fuso do salão já conhecido pela casca, nunca
  um fuso fixo; `get_salon_appointment` ganha `service_id` em cada serviço, para o Remarcar
  oferecer só quem faz o serviço (sem o campo, casa pelo nome); remarcar muda só profissional e
  horário; a confirmação de apagar a ficha é o botão vermelho com a contagem (pergunta 6 das
  pranchas), e a chave `clientEraseConfirm` do contrato sobra.

### Respostas do dono em 07/12/2026 (passo a passo, itens 1 a 9)

O dono respondeu "manter como recomendado, todos aprovados" aos nove itens da seção 1 de
`docs/engineering/passo-a-passo-do-dono.md`:

1. **Pode enviar o lote de ajustes do banco** (`fix/007-db-follow-ups`, revisão F50 "pode enviar").
2. **Pode enviar o banco da 009** (nove migrations, revisão F76 "pode enviar"), depois do lote e
   com a trava da ferramenta. Os dois envios esperam o CI voltar a ter minutos.
3. Salão no teste grátis não tem limite de profissionais ativas; o limite do plano vale quando o
   plano for ativado.
4. A taxa de cancelamento em cima da hora do painel do salão é calculada sobre os agendados do mês.
5. "Falar com a Horélia" vai para o WhatsApp da Horélia e um e-mail. **Respondido em
   15/12/2026:** a Horélia ainda não tem número nem e-mail. Quando tiver, os dois servem para o
   suporte (WhatsApp e e-mail, como é padrão no mercado) e entram só na configuração
   (`HORELIA_CONTACT_WHATSAPP` e `HORELIA_CONTACT_EMAIL` no Negócios, `HORELIA_OPS_EMAIL` nas
   funções), sem mudar código. **Ajustado pelo dono no mesmo dia:** o "Falar com a Horélia" não
   fica escondido; até a Horélia ter os dela, leva ao WhatsApp e ao e-mail pessoais do dono, que
   ficam só na configuração (variáveis do GitHub e segredos do Supabase), nunca no git.
6. O aviso da folga lançada pela dona diz só que a profissional está ocupada, sem dizer onde nem
   com quem.
7. No app da cliente, "Sair de todos os lugares" vale em até 1 hora; no Negócios, na hora
   (010 T008: sim; destrava o texto da T061 e da T076).
8. Pranchas do Negócios (008, 009 e 010), textos dos avisos novos da 008 e rascunhos dos sete
   e-mails novos da 010 aprovados como estão; ajustes entram na rodada de design.
9. Encaixe dentro do prazo de cancelamento (P2A da 008): vale o exemplo; cancelar "no prazo" até
   o início do horário.

### Pilhas de integração e numeração do banco da 010 (orquestrador, 07/12/2026)

- `wip/db-008-stack`: o lote, o banco da 009 e o banco da 008 (F82), nessa ordem. É a base do banco da 010 (T007 da 010) e a fila do envio para a `main`.
- `wip/e2e-008-base`: a pilha acima, mais o contrato e os E50 a E53 da 009 (F88), as duas funções da 008 e o Negócios da 008 (F84). É a base do contrato e dos E60 a E63. O título do commit `550eb211` da F88 passava de 72 caracteres e virou "test(negocios): read the spec 009 database answers in the contract".
- Banco da 010: migrations a partir de `20261205120000`, pgTAP de 181 a 190 (um acima do `tasks.md`, porque a faixa da 008 ia até o 180) e cenário de disputa 33 (a 008 usou até o 32).

### Banco da spec 010, parte 1 (F91, 07/12/2026)

- Convite vencido: aparecem só o nome do salão, o dia em que venceu e quem convidou ("Peça um novo a {dona}"), como na prancha aprovada NGW-30 Estados; sem papel, e-mail ou outro dado do salão. Os outros estados fora de "pendente" mostram só o nome do salão; "de outro e-mail" mostra o e-mail mascarado.
- Rascunho importado pela planilha com a dona ainda sem conta: os convites da equipe esperam a dona entrar (a contagem é `invitations_waiting_owner`), porque o convite diz quem convidou (FR-004) e convidar a equipe é da dona. `organizations.owner_profile_id` fica nulo no rascunho sem dona e passa a ser dela no aceite.
- `email_failed` (em `list_team_access`) conta `failed`, `skipped` (sem link) e o que não entrou na fila (canal desligado), para a dona ver "E-mail não enviado". O histórico ganha `invitation.email_sent` só quando o e-mail sai de verdade.
- `admin_invite_owner` recusa salão que já tem dona (`invalid_role`); uma sócia vem de troca de papel.
- Fim da exceção da spec 004 (FR-003): a importação deixa de enviar para análise; o `--submit` recusa com `submit_is_owner_only`, e o pgTAP `116_import` mudou para isso.

### Banco da spec 010, parte 2 (F91, 07/12/2026)

- Porta do salão: `require_salon_member` e `salon_gate` recusam, nesta ordem, `session_ended`, `client_outdated` e `second_step_required`. As funções de política (`has_role`, `establishment_ids_for`, `my_staff_member_ids`) não recusam; só deixam de dar acesso. A porta também entrou nas checagens próprias da 007, 008 e 009 (`require_review_member`, `client_record_access`, `salon_viewer`).
- "Sair de todos os lugares" vale na hora: o pedido é guardado em `private.account_sign_outs`, e toda sessão anterior a ele é recusada na consulta seguinte, mesmo antes da saída global do Auth. A tabela entra na exclusão da conta (M9).
- Códigos de recuperação: 10 códigos no formato `xxxxx-xxxxx`, sem os caracteres 0, 1, i, l e o, guardados com bcrypt de custo 8. Errar o código durante a trava não estica a trava.
- `admin_set_listed` com `true` é recusado (`forbidden`) em qualquer salão: ligar "aparecer na busca" é da dona.
- Sem versão publicada dos termos do estabelecimento, nada é pedido. A equipe que não é dona segue os termos da conta (spec 003).
- Salão suspenso: só a dona vê o motivo (FR-047). Gerência e equipe veem só que o salão está suspenso.
- O aviso `second_factor_reset` não tem salão: `notifications` e `deliveries` aceitam `establishment_id` nulo só para esse tipo.

### Negócios da spec 010, parte 1 (F90, 07/12/2026)

- Trava do segundo passo: os 15 minutos valem para qualquer tentativa, inclusive o código de recuperação (FR-025, "novas tentativas"). Durante a trava, a tela mostra até que horas está travado e o link "Perdi o celular e os códigos", e não sugere o código de recuperação. Esse texto difere da prancha.
- "Agora não" no convite só fecha a tela: o convite continua valendo até vencer.
- A conferência de acesso a cada 5 minutos saiu da agenda e foi para o topo do app (`AccessWatch`). Se a leitura do acesso falhar, a pessoa passa; se a sessão tiver acabado, ela sai deste aparelho e vê o aviso.
- A hora da trava aparece no fuso de São Paulo, porque a função não manda o fuso.
- Faixas no alto: no máximo duas, nesta ordem de prioridade: sem internet, versão nova, salão suspenso ou encerrado, teste grátis, computador do salão.
- `get_invitation`: no "já usado" de quem já é da equipe, o banco manda `establishment_id` e `already_member`, para o botão "Ir para o salão" (pedido à F91).
- Fica com o orquestrador, para uma frente de CI: o job `negocios-web` do `main.yml` deve passar `--build-number` no `flutter build web` (sem isso, o `version.json` não traz o número e "versão nova" nunca aparece) e incluir `HORELIA_CONTACT_WHATSAPP` e `HORELIA_CONTACT_EMAIL` na configuração gerada.

### Respostas do dono na noite de 07/12/2026

- **"Pode enviar o banco da 008"**: as dez migrations revisadas pela F89 ("pode enviar" e nova conferência). Vão depois do lote e do banco da 009. A T123 (aviso de junção) vai depois, com o banco da 010.
- **"CI liberado"**: o dono deixou o repositório público por um tempo, para o GitHub Actions voltar a rodar. Nenhum segredo está no repositório (gitleaks em todo commit; as chaves ficam nos Environments do GitHub e no Supabase). Recomendação do orquestrador: voltar para privado depois desta rodada de envios, com um limite de gasto de US$ 10 a 15 por mês no Actions, e estar privado antes de entrar salão de verdade.
- **Chave do mapa**: criada, restrita ao app Android e ao Maps SDK, e salva no `config/dev.json` do computador do dono. Falta a prova no celular (bancada 4.4, M1 a M9).

### Revisão de segurança do banco da 010 (F94, 07/12/2026)

- Veredito: "não pode enviar". Achados médios:
  - M1: a trava de 5 erros do segundo passo se contornava chamando o Auth direto;
  - M2: "Sair de todos os lugares" só valia no salão;
  - M3: o endereço do aviso no navegador sem lista de serviços, e o `fetch` seguia redirecionamento;
  - M4: o e-mail de contato em claro no `audit_log`, por um gatilho da 001.
- M1: o orquestrador decidiu corrigir, em vez de aceitar o risco, porque a FR-025 pede a trava. Correção: a função `second-step` grava uma marca por sessão (`private.second_step_sessions`, por `record_second_step_session`), e a porta só abre com essa marca. A primeira verificação do aplicativo autenticador e a entrada da ferramenta do admin passam pela função.
- M2: a saída vale na hora em todo o painel (funções do admin, códigos de recuperação, avisos no navegador). No app da cliente continua valendo em até 1 hora, como o dono aceitou ("Respostas do dono", item 7).
- Ponto no mapa (P1-A): quem põe é a Horélia, na análise. O ponto deixa de travar o envio e passa a ser exigido na aprovação.
- "Aprovado uma vez" (EST-10): a primeira entrada da dona depois da aprovação abre a tela de "salão no ar" uma vez.

### Negócios da spec 010, parte 2 (F90, 07/12/2026)

- Acesso da equipe (NGW-35) em `/e/:id/access`, porque `/e/:id/team` já é a Equipe da 009.
- Grupo "Seu salão" na lista lateral, por papel. A dona vê Primeiros passos (no rascunho e em análise), Dados do salão e Acesso da equipe; a gerência vê Dados do salão. Os itens da 009 continuam atrás de `SALON_SETTINGS_ENABLED`.
- A dona com o salão em rascunho ou em análise entra por `/e/:id/start`.
- "Profissional nova" cria o cadastro pelo `save_staff_member` da 009 antes do convite.
- "Sair deste salão" fica em Conta e segurança, aberta a partir do salão. O banco recusa a única dona (`last_owner`).
- Os DTOs da parte 2 foram escritos antes das respostas de exemplo do banco. Na parte 3, a F90 os acerta pelas respostas geradas pela F91.

### Banco da spec 010, parte 3 (F91, 07/12/2026)

- Na aprovação, o banco cria a assinatura (plano Botão) se o salão não tem e começa o teste de 30 dias.
- O canal `web_push` só entra na fila com o canal ligado, como o push; se for desligado depois, a entrega termina `skipped` (`not_configured`).
- A exclusão da conta apaga também `account_sign_outs` e os pedidos de troca do segundo passo (gatilho no perfil, como nas specs anteriores).
- Seed: Júlia (gerência) e Carla ficam no Salão Jasmim (`julia.acesso@` e `carla.acesso@`), para não mudar as respostas de exemplo da 004 à 009.
- `config.toml`: TOTP ligado, função `second-step` declarada, captcha com a chave de teste pública do Cloudflare e `enabled = false`.
- Decidido pelo orquestrador a partir da spec e das respostas do dono (corrigido pela F93):
  - o limite de profissionais só vale com o plano ativado: no rascunho, no teste e depois do teste sem plano ativado não há limite (respostas do dono em 07/12/2026, item 3, e FR-033). A F91 tinha tirado o limite só durante os 30 dias;
  - a dona que exclui a conta, havendo outra dona ativa: os convites que ela fez continuam valendo em nome do salão, como diz a spec 010 (casos de borda e a tabela da exclusão). A regra da 001, que cancela os convites, continua para quem perde o vínculo sem excluir a conta. O convite perde a ligação com o perfil dela, e quem convidou passa a ser o salão.

### Contrato e ponta a ponta da spec 008 (F92, 07/12/2026)

- O cursor da lista de clientes passa a levar o nome (`next.name`), porque o banco ordena pelo nome quem ainda não tem visita; sem ele, a página seguinte dessas clientes recomeçava do início. É a única mudança fora de `data/` (um campo opcional em `ClientsCursor`, no `domain` do Negócios), aceita pelo orquestrador.
- Teste das funções: `testdata/capture_salon_notices.sh` captura do banco local as respostas de `claim_notification_deliveries` com os três avisos do salão. A captura passa para o `generate.psql` na T123.
- E60: a "recepção" é a dona da Bela Flor. Pela spec, a recepção usa o papel de gerência; a permissão da gerência para marcar já é provada no pgTAP `174_salon_booking`, e trocar para uma gerência com login de teste fica opcional (T124).
- E61: a Dona Cida é uma ficha nova a cada execução. "Marcar por cima" no E60 usa um bloqueio feito pela ponte, só na pilha local.
- Filtro do roteiro: `bash tools/e2e/run.sh E6` roda os quatro cenários (E maiúsculo, como os outros filtros da 008).
- Falha no banco da 008 achada pelo contrato: `list_my_notifications` não devolve o `merge_request_id` do pedido de junção, que o contrato pede no `payload`; o aviso na lista não abre a CLI-47. Correção na T123, com nova conferência de segurança antes do "pode enviar".
- A CLI-47 vai mostrar o logo, o endereço e a data da resposta, como na prancha aprovada: o banco já manda os três, e o app passa a mostrá-los na T125.
- Não rodou: o lado da cliente do E62 e do E63 (Patrol), que precisa de emulador Android, e o `run.sh E6` inteiro. Rodam pelo `e2e.yml` ou na bancada.

### Correções do banco da 010 e da 008 (F93, 07/12/2026)

- Ramo `fix/010-db-follow-ups` (último commit `72f7ddee`), migrations `20261205120900` a
  `20261205121900`, pgTAP novo no 191.
- **008 T123:** `list_my_notifications` leva o `merge_request_id` no `payload` do aviso de junção.
- **Limite de profissionais** (resposta do dono, item 3): só vale com o plano ativado
  (`subscriptions.activated_at`), no rascunho, no teste e depois dele. O orquestrador decidiu,
  pela mesma regra:
  - sem plano ativado, o `plan_usage` e o resumo devolvem limite nulo, e a Equipe mostra só
    "7";
  - trocar o plano sem ativar mantém o limite desligado;
  - os convites de uma dona que exclui a conta param quando o salão fica sem nenhuma dona
    ativa.
- **M1 e B3:** o segundo passo vale só com a marca da sessão, gravada pela função
  `second-step` (`private.second_step_sessions`). A marca some em "sair de todos os lugares",
  na troca do segundo fator e na exclusão da conta, e uma tarefa diária limpa o que sobra.
- **M2 e B2:** sessão viva exigida no painel inteiro: admin, códigos de recuperação,
  computador do salão, aceitar convite e inscrição de aviso. O app da cliente fica com até 1
  hora (item 7 do dono). Sair de todos os lugares apaga as inscrições de aviso.
- **M3 e B1:** só serviços de aviso conhecidos. As recusas novas são `invalid_push_endpoint` e
  `push_subscription_taken`. Passando de 10 inscrições, a mais antiga sai.
- **M4:** o `audit_log` guarda do contato do salão só o domínio do e-mail e os dois últimos
  dígitos do celular. As linhas antigas foram mascaradas.
- **B5:** nenhum app grava latitude, longitude nem `listed` direto.
- **B6:** foto de avaliação só pela porta do salão.
- **P1-A:** o ponto no mapa sai dos primeiros passos e passa a ser exigido na aprovação
  (`location_required`).

### Segurança das funções, do segundo fator e da ferramenta (F95, 07/12/2026)

- Ramo `fix/010-functions-security`: os 12 commits da F86 e da F87, mais 7 correções.
- **M1:** a `second-step` lê o `session_id` do token da pessoa e grava a marca depois do código
  certo, no `verify` e no `recover`. Se a gravação falhar, responde 500.
- **`horelia_auth`:** o código do app é conferido pela função. O código novo é
  `ConflictFailure(second_step_locked)`.
- **M3:** só os serviços de aviso do Chrome, do Firefox, do Safari (`web.push.apple.com`) e do
  Edge (`*.notify.windows.com`), na porta padrão. Redirecionamento não é seguido. O envio sai
  em paralelo, 5 de cada vez.
- **B7 da ferramenta:** no Windows, o Turnstile abre sem shell. A chave privada VAPID vai para
  um arquivo 0600, que nunca sobrescreve outro. O gerador pede `--allow-write`.
- **Pendências do orquestrador:**
  - `--allow-write` em `chaves-e-segredos.md`, no ADR-0040, no `web-e-avisos.md` e no job do
    CI.

### Negócios da spec 010, parte 3 (F90, 07/12/2026)

- Resumo, faixa do teste, instalar, avisos neste navegador, abrir o horário pelo aviso e
  eventos (T085 a T089).
- Respostas do orquestrador:
  - "Agora não" na tela de avisos volta para a agenda; na agenda, o convite some neste
    aparelho;
  - o item "Resumo" fica escondido até a aprovação, porque o teste começa aí; aberto por link
    antes disso, mostra um estado curto com saída;
  - "Você recebe só os seus horários" (profissional) fica, porque bate com a spec, e vai para a
    rodada de design.
- **Parte 4 pedida:**
  - P1-A e "aprovado uma vez" na tela;
  - DTOs pelas respostas do banco da F93;
  - B4 (sessão só nesta aba);
  - COOP no `_headers`;
  - o DI do `horelia_auth` com `supabase.functions`.

### Ajustes depois da 010 (orquestrador, 08/12/2026)

- **Partes 3 e 4 do Negócios (F90), aceitas:**
  - `Cross-Origin-Opener-Policy: same-origin`; o HSTS fica sem `includeSubDomains` (e sem
    `preload`) até existir o domínio próprio;
  - P1-A como aviso da Horélia ("A Horélia confere o ponto"), e os primeiros passos seguem sem
    o ponto no mapa;
  - "aprovado uma vez" guardado numa marca do navegador; o item "Resumo" só aparece com o salão
    aprovado;
  - computador do salão (B4): a sessão fica só naquela aba (`web/tab_guard.js`); aba copiada
    ou reaberta depois de fechada pede entrada, e recarregar mantém;
  - quando o navegador trava e restaura as abas, a sessão da aba volta. Aceito: o limite de
    8 horas do servidor continua valendo, e fechar isso pediria uma marca de "aba viva" com
    prazo curto, que derrubaria a sessão também numa pausa comum;
  - o DI do `horelia_auth` recebe `supabase.functions` na junção (`c63f73ed`).
- **Campos que o Negócios pediu e o banco não traz (sem frente de banco):**
  - `is_me` em `list_team_access`: o app compara o `membership_id` da linha com o do salão
    aberto;
  - `accepted_email`: ~~fica escondido~~ **corrigido em 08/12/2026:** a spec manda mostrar
    (US-103, cenário 5: a dona vê o nome e o e-mail de quem aceitou o convite pelo link antes de
    confirmar). `list_team_access` passa a devolver os dois só nas linhas esperando a confirmação,
    e o Negócios volta a mostrar (frente F99). A decisão anterior foi um erro do orquestrador,
    achado pelo E71;
  - `establishment_id` em `get_invitation`: depois do aceite, o app usa o `membership_id` que
    `accept_invitation` devolve e recarrega a lista de salões;
  - `already_member`: vem como recusa do aceite e vira o estado "você já faz parte".
- **CLI-47 ("Juntar histórico"):** a prancha aprovada manda. `get_merge_request` ganha
  `address_line`, `initials` e `accent_color` (frente F97). Até lá, o app mostra "bairro ·
  cidade", as iniciais do nome e o anel Framboesa.
- **Notas da revisão de segurança da 010, na frente F97:**
  - R-N2: o `UPDATE` direto que ainda passa em `establishments` (`slug`, `name`, `timezone`)
    e em `establishments_private` é revogado, se nada escrever direto nessas colunas;
  - R-N3: o banco passa a cumprir a P1-A, e a dona não salva `latitude` nem `longitude`
    (o caminho do admin fica igual);
  - R-N4: a marca da sessão deixa de valer depois do `/recover`;
  - R-N5: a contagem de tentativas do `/verify` fica atômica (cenário de disputa 35).
  - A R-N1 (texto da FR-029 com a decisão de até 1 hora no app da cliente) é do orquestrador,
    na spec.
- **F97 entregue (08/12/2026, `fix/f97-db-functions-follow-ups`, migrations `20261205122000` a
  `20261205122300`):**
  - nada escrevia direto nas colunas do cadastro, então o `UPDATE` direto saiu de todas; sete
    pgTAP antigos que escreviam como a dona passaram a usar a função;
  - latitude e longitude da dona dão `invalid_request`; o Negócios só lê o ponto;
  - o `/recover` não marca a sessão; a contagem do segundo passo é reservada antes de conferir o
    código (`claim_second_step_attempt` e `release_second_step_attempt`, só `service_role`).
  - O telefone de contato com a Horélia (`contact_phone_e164`, opcional, spec 001) fica só com
    a Horélia: não está na lista do que a dona edita no cadastro da spec 010.
  - Na CLI-47, salão que atende em domicílio mostra bairro e cidade, como no perfil do lugar.

## 7. Perguntas abertas

| # | Pergunta | Bloqueia |
|---|---|---|
| Q8 | Prazo desejado para o MVP. | planejamento de sprints |
| Q10 | Matriz de prioridades P0/P1/P2 (seção PRI do questionário). | backlog |
| Q12 | Gateway do sinal da cliente: fora do caminho crítico (ADR-0010); decidir depois do MVP. | depois do MVP |
| Q14 | Franquia de WhatsApp de cada plano (valor inicial). | spec de notificações |
| Q15 | Figma: subir para um plano pago com assento Dev durante a implementação, ou seguir pelo caminho sem Figma pago (ver `docs/design/README.md`). | implementação das telas |
| Q19 | Login com Facebook ou outra rede (Instagram, TikTok, Pinterest): só se as clientes pedirem no beta. Não são provedores prontos do Supabase, exceto o Facebook. | depois do beta |
| Q21 | Quando o pedido de "Confirmar presença" aparece para a cliente e o que acontece se ela não responder. (A outra metade foi decidida: cancelamento tardio e falta não têm punição no MVP; ver 6.1.) | spec de agendamento |
| Q23 | Projeto de produção do Supabase: antes de abrir para salões reais, criar um projeto novo para a produção (no Pro, com backup) e deixar o atual como staging, ou o contrário? Hoje há um só projeto, em São Paulo, no plano gratuito (ADR-0021). Recomendação: o atual vira staging, porque já terá dados de teste. | beta com salões reais |
| Q24 | Frequência dos testes de ponta a ponta (`e2e.yml`, cerca de 50 minutos por execução): sob demanda e antes de cada release (P8 da spec 003), semanal (cerca de 220 minutos por mês) ou toda noite (cerca de 1.500 dos 2.000 minutos do mês). Recomendação: sob demanda até o beta, semanal depois. | custo do CI |
| Q25 | Meta do mês e o mês dia a dia no Horélia Negócios: o site (protótipo em `docs/design/fontes/site`, seção "Veja o seu mês chegar na meta") mostra o mês como um calendário em 3D, com os agendamentos de cada dia, a soma por dia da semana, a divisão por profissional, as faltas na agenda de cada profissional e uma meta de agendamentos num mostrador que soma o mês dia a dia e marca o dia em que ela foi batida, por escolha do dono em 18/12/2026 (refinada em 21/12/2026). O produto ainda não tem meta nem a visão por dia: a spec 010 traz só os números do mês. Qual spec do Negócios recebe isso, e antes ou depois de o site ir ao ar? | site no ar |
| Q22 | Conta da cliente: as avaliações continuam no ar sem o nome depois da exclusão da conta? A troca de e-mail é feita pela ajuda ou dentro do app? Como ela recebe a cópia dos dados (LGPD)? As telas mostram uma proposta para cada item. | spec de conta e validação com advogado |

Respondidas em 13/11/2026 (ver 6.1): Q16 (contato com o salão), Q17 (métodos de login) e Q18 (splash).

## 8. Pendências de envio

- PRD, backlog e CSV do BIG-Z (padrões herdados), se quiser que fiquem no repositório.
