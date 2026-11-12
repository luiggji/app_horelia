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
| Logo | O dono envia o SVG depois. | ⏳ |
| Segurança | Skill `security-audit` importada na conta. | ✅ |
| App de referência | AppBarber: Cliente (mesmo nome no Android). Gravação do iOS recebida; emulador LDPlayer instalado para a rodada Android. | ✅ |
| Backlog e prioridades | Organizar P0, P1 e P2 depois, com calma. | ⏳ |
| Design | Gerar as telas no Stitch e no Claude Design, consolidar no Figma e implementar com fidelidade. | ✅ |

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
| NEG-02 | Planos por recursos + valor por profissional extra. | ✅ |
| NEG-03 | Nomes, preços e recursos de cada plano: o dono tem uma sugestão num PDF ou conversa anterior e **falta enviar** para registrar aqui. Estrutura provisória abaixo. | ❓ antes do beta |
| NEG-04 | Teste grátis de 30 dias. | ✅ |
| NEG-05 | Teste sem pedir cartão. | 🟡 |
| NEG-06 | Assinatura por cartão recorrente via **Stripe** (ADR-0009), contratada fora do app. Pix Automático: conferir se a Stripe oferece no Brasil; se não, o MVP fica só com cartão. | ✅ |
| NEG-07 | Atraso: aviso + tolerância; depois bloqueia o painel, mas os horários marcados continuam valendo. | ✅ |
| NEG-08 | Cancelamento: perfil sai do ar, dados guardados por 90 dias, clientes com horário são avisadas. | ✅ |
| NEG-09 | Sem taxa própria sobre pagamentos: só o custo do gateway. | ✅ |
| NEG-10 | Taxa do gateway paga pelo estabelecimento. | ✅ |
| NEG-11 | Sem comissão sobre cliente nova do marketplace no lançamento. | ✅ |
| NEG-12 | Sem destaque pago no MVP. | ✅ |
| NEG-13 | Metas dos 6 primeiros meses. | ❓ antes do beta |

**Proposta para NEG-03 (estrutura, preços a definir com pesquisa de mercado):**

| Plano | Para quem | Inclui | Preço |
|---|---|---|---|
| Solo | profissional autônoma | 1 agenda, perfil no marketplace, link da bio, lembretes por push e e-mail, sinal via Pix, franquia pequena de WhatsApp | [definir] |
| Salão | até 5 profissionais | tudo do Solo + comissões, caixa, lista de espera, recepção, relatórios principais, franquia maior de WhatsApp | [definir] + [valor] por profissional extra |
| Premium | equipes maiores | tudo do Salão + profissionais ilimitados, multiunidade, relatórios avançados, exportação para contador, prioridade no suporte | [definir] |

## 3. Lançamento e operação

| ID | Decisão | Status |
|---|---|---|
| MER-01 | Santo Antônio da Platina e Jacarezinho (PR). | ✅ |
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
| EST-01 | Obrigatório para criar: nome fantasia, CNPJ ou CPF, endereço com mapa, telefone/WhatsApp, e-mail, nichos, horário de funcionamento. Dados de recebimento só ao ativar pagamentos online. | ✅ |
| EST-02 | Perfil público: logo e capa, galeria, descrição, redes sociais, comodidades, formas de pagamento, políticas. | ✅ |
| EST-03 | Página web pública para o link da bio, com agendamento pela web. | ❓ sem resposta (assumido: página pública P0 com link para o app; agendamento web P1) |
| EST-04 | Link `horelia.com.br/nome-do-salao`. | ✅ |
| EST-05 | O dono quer que o salão consiga "deixar sua marca" no perfil. Falta escolher até onde: (A) só fotos e textos; (B) fotos, textos e **uma cor de destaque do salão** no perfil dele (recomendado); (C) tema completo por salão. | ❓ escolher A, B ou C |
| EST-06 | Todas as regras configuráveis: antecedência mínima, horizonte, confirmação automática ou com aprovação, prazo de cancelamento, tolerância de atraso, sinal, intervalo entre atendimentos, "sem preferência", aceitar clientes do marketplace, limite de agendamentos futuros. | ✅ |
| EST-07 a EST-10 | Feriados nacionais automáticos; fuso por estabelecimento; pausar agenda; escolher aparecer na busca. | 🟡 |

## 6. Seções sem resposta: o que adotamos por enquanto

Todas seguem a recomendação do questionário (🟡). As que mudam a arquitetura:

| Tema | Decisão assumida |
|---|---|
| Catálogo (CAT) | Taxonomia híbrida (nicho e tipo da Horélia, nome livre do salão); serviço com variações, adicionais, preço "a partir de" e sob avaliação, preço e duração por profissional, intervalo de limpeza, tempo de pausa, cuidados antes e depois, ciclo de manutenção. |
| Equipe (EQP) | Turnos e escalas; comissão no MVP; salão-parceiro com cota-parte e relatório (split depois); recursos físicos. |
| Agendamento (AGE) | **Serviço primeiro** → profissional ou "sem preferência" → data → horário; vários serviços em sequência com profissionais diferentes; confirmação por serviço; lista de espera automática; agendar de novo; login obrigatório para agendar. |
| Agenda (AGP) | Tempo real; encaixe por cima só para dona e profissional, com alerta; comanda no fechamento. |
| Faltas (CAN) | Sinal, prazo de cancelamento, retenção, confirmação de presença, bloqueio após X faltas, índice de comparecimento geral. Padrões em CAN-02. |
| Pagamentos (PAG) | Assinatura do salão na Stripe (confirmado). Sinal da cliente: o salão recebe direto, com Pix e cartão; gateway em aberto (Stripe Connect ou Mercado Pago). NFS-e via relatório para o contador. |
| Notificações (NOT) | Push, WhatsApp oficial, e-mail (Resend, confirmado) e central no app; franquia de WhatsApp por plano; lembretes configuráveis; horário de silêncio. |
| Login (AUT) | Celular + código, e-mail e senha, Google, Apple, biometria; CPF validado; 18+; 2FA no painel web. |
| App Cliente (CLI) | 5 abas do mockup; busca com filtros; avaliações só de quem foi atendida; botão de WhatsApp do salão; tema escuro depois. |
| Clientes (CRM) | A conta é da cliente; cada salão vê só o próprio histórico; anamnese com assinatura; importação por planilha no MVP. |
| Gestão (GES) | MRR nos dois painéis (salão e Horélia); indicadores principais; caixa e financeiro. |
| Admin (ADM) | Painel no MVP com aprovação, planos, nichos, moderação, métricas; um papel de admin. |
| Técnica (TEC) | Dois apps; monorepo; banco único com RLS; regras no banco; Supabase em São Paulo. **Confirmado:** sem NestJS e sem Next.js no MVP; admin em Flutter Web (ADR-0004). |
| Qualidade (QUA) | 80% de cobertura; Patrol + pgTAP; revisão de segurança antes do lançamento; backups com PITR. |
| Metodologia (SDD) | Claude Code; PRD mestre + Spec Kit por feature; fatias verticais; aprovação humana de spec e plano; trunk-based; specs em português. |
| Identidade (DES) | Lilás `#C9A1D9` (confirmado). Papéis das cores, Playfair só em destaque, Montserrat no resto, cores de estado próprias, Phosphor, cantos arredondados, tom acolhedor no feminino. |

## 7. Perguntas abertas

| # | Pergunta | Bloqueia |
|---|---|---|
| Q4 | PR com CI obrigatório desde o início, ou commit direto na `main` até o beta? Enquanto não houver resposta, vale PR + CI depois dos commits de fundação. | Sprint 0 |
| Q7 | Personalização do perfil do salão: A, B ou C (ver EST-05). | spec do perfil do estabelecimento |
| Q8 | Prazo desejado para o MVP. | planejamento de sprints |
| Q10 | Matriz de prioridades P0/P1/P2 (seção PRI do questionário). | backlog |
| Q11 | Planos e preços (enviar o PDF ou a conversa com a sugestão) e metas de 6 meses. | beta |
| Q12 | Gateway do sinal da cliente: Stripe Connect ou Mercado Pago (prova de conceito). | spec de pagamento |
| Q13 | Autoria dos commits: aparecer como o dono (com qual e-mail) ou como Claude. | primeiro push |

## 8. Pendências de envio

- Logo em SVG.
- PDF ou conversa com a sugestão de planos e preços.
- Mockup do app e folha de paleta (para `docs/references/`).
- PRD, backlog e CSV do BIG-Z (padrões herdados), se quiser que fiquem no repositório.
