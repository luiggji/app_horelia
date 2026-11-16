# Roadmap da Horélia

Atualizado em 12/11/2026. Time: um desenvolvedor + Claude Code. Sem datas até o prazo ser
definido (pergunta Q8 em `product/decisions.md`). A ordem das fases é a recomendação; o backlog detalhado
(épico → feature → história → tarefa) será montado com calma, fase a fase.

---

## Fase 0: Fundação

Objetivo: repositório, processos e base técnica prontos para a primeira spec.

**Negócio e contas** (caminho crítico: a conta Apple de organização pode levar semanas)

- [ ] Domínio `horelia.com.br` (e `horelia.app`, se quiser proteger)
- [ ] CNPJ da Horélia
- [ ] Número D-U-N-S (necessário para conta de organização na Apple e no Google)
- [ ] Apple Developer Program como organização
- [ ] Google Play Console como organização
- [ ] Pedido de marca no INPI
- [ ] @horelia no Instagram

**Repositório e processo**

- [x] `CLAUDE.md`, arquitetura, ADRs, constitution, fluxo de engenharia (este pacote)
- [x] Repositório criado: `luiggji/app_horelia`
- [ ] Liberar o repositório para o Claude (GitHub App) e enviar os commits iniciais
- [ ] Proteção da `main` + Environments `staging` e `production`
- [ ] `specify init --here --ai claude` (Spec Kit) preservando a constitution
- [ ] lefthook + commitlint + gitleaks
- [ ] Template de PR e de issue
- [ ] release-please (manifest com `cliente`, `negocios`, `supabase`)

**Base técnica**

- [ ] Flutter fixado em `.fvmrc`; Dart workspace + Melos
- [ ] `packages/horelia_core` (Result, AppFailure, Money, ZonedTime, validadores)
- [ ] `packages/horelia_ui` (tokens, tema, fontes, componentes base, Widgetbook, goldens)
- [ ] `packages/horelia_data` (bootstrap Supabase, sessão segura, tradução de erros)
- [ ] `apps/cliente` com flavors `dev`/`stg`/`prod`, splash, rotas, DI, l10n
- [ ] `tools/create_feature.sh`
- [ ] Supabase: projetos staging e produção em `sa-east-1`; `supabase/` local com extensões
      (`btree_gist`, `postgis`, `pg_trgm`, `unaccent`, `pg_cron`, `pgmq`) e pgTAP
- [ ] Firebase (FCM), Sentry, PostHog
- [ ] Pipelines `pr.yml` e `main.yml` verdes com um teste de exemplo em cada camada

## Fase 1: Descoberta do produto

- [x] Primeira leitura do AppBarber Cliente pela gravação do iOS (`research/appbarber/`)
- [ ] Segunda rodada no emulador Android: login, carrinho, pagamento, cancelar, avaliar
- [x] Feature map AppBarber → Horélia, primeira versão (`research/appbarber/04-feature-map.md`)
- [ ] Respostas pendentes do questionário (prioridades P0/P1/P2, planos, prazo, orçamento)
- [ ] PRD mestre em `docs/product/PRD.md`
- [x] Inventário de telas do app Cliente e prompts de design (`design/`)
- [x] Telas geradas no Stitch e no Claude Design (`design/fontes/`)
- [x] Curadoria tela por tela e direção visual (`design/curadoria.md`, `design/direcao-visual.md`)
- [x] Dono revisou a curadoria (39 de 41 telas)
- [x] V2 do fluxo A: splash, carregamento padrão, boas-vindas, entrar, código, cadastro e permissões
- [x] Dono aprovou a V2 do fluxo A: splash neutra (A), login sem SMS (ADR-0011)
- [x] V2 do fluxo B, primeira parte: Início (topo e rolando), Descobrir em lista e em mapa
- [x] V2 do fluxo B, restante: Início para convidada, filtros, busca com sugestões e estados
- [x] Dono revisou a V2 do fluxo B (título do Descobrir corrigido nas telas de lista e mapa)
- [x] V2 do fluxo C: perfil do lugar, detalhe do serviço, equipe, profissional, avaliações e sobre
- [x] Dono revisou a V2 do fluxo C: pediu identidade do salão mais forte e agendar pelo portfólio
- [x] Identidade do salão (folha DS-02), equipe com prévia do portfólio e foto com "Agendar este serviço"
- [x] V2 do fluxo D (sem pagamento): profissional, dia e horário, revisão, horário marcado, pedido enviado, lista de espera e horário indisponível
- [x] Dono revisou a identidade do salão e a V2 do fluxo D: cor do salão só em detalhes (sem banner colorido), profissional com um serviço por tela e calendário do mês inteiro
- [x] V2 do fluxo E: agendamentos (próximos, anteriores, vazio), detalhe, confirmar presença, lembrete, remarcar, cancelar (dentro e fora do prazo) e avaliar
- [x] V2 do fluxo F: favoritos, notificações, perfil (com conta e convidada), meus dados, preferências de notificação, privacidade e excluir conta
- [ ] Dono revisa a V2 dos fluxos D (refeito), E e F
- [x] Design system da v2: tokens e componentes finais em `design/design-system.md` e nas folhas DS-00 a DS-06 do canvas, a partir da conferência das 60 telas
- [ ] Dono revisa o design system da v2 (em especial o que é novo: botão tocado e desligado, erro de campo, aviso rápido e tempos de animação)
- [x] Logo em SVG (`references/logo/`) e kit de anexos para as ferramentas de design (`design/kit/`)
- [x] Mockup original em `references/mockups/`

## Fase 2: Núcleo de agenda (banco)

Specs de banco que todo o resto usa:

- [ ] Tenancy: `establishments`, `memberships`, `has_role`, papéis da plataforma, `audit_log`
- [ ] Catálogo: nichos, tipos, serviços, variações, adicionais, preço por profissional
- [ ] Equipe: profissionais, jornadas, folgas
- [ ] Agenda: `agenda_blocks` + exclusion, `get_available_slots`, `create_appointment`,
      transições de status, políticas congeladas
- [ ] Seed com estabelecimentos fictícios das duas cidades para desenvolver o app Cliente

## Fase 3: App Cliente (MVP)

Épicos (prioridades provisórias, a confirmar na matriz do questionário):

| Épico | Conteúdo | Prioridade |
|---|---|---|
| EP-01 Conta e acesso | convidada, telefone + código, Google, e-mail, Apple no iPhone, exclusão de conta | P0 |
| EP-02 Início | saudação, busca, nichos, próximos agendamentos, agendar de novo, destaques | P0 |
| EP-03 Descobrir | busca por serviço, local e disponibilidade; filtros; **mapa dentro do app** | P0 |
| EP-04 Perfil do estabelecimento | fotos, serviços, equipe, avaliações, políticas, WhatsApp | P0 |
| EP-05 Agendar | serviço → profissional → data → horário; multi-serviço; política; confirmação | P0 |
| EP-06 Meus agendamentos | próximos e anteriores, remarcar, cancelar, confirmar presença, lista de espera | P0 |
| EP-07 Notificações | push, central, lembretes, preferências, horário de silêncio | P0 |
| EP-08 Favoritos e avaliações | favoritar, avaliar com fotos | P0 |
| EP-09 Sinal e pagamento | fora do MVP (ADR-0010); volta para a fila se as faltas ficarem altas no beta | depois do MVP |
| EP-10 Perfil e privacidade | dados, consentimentos, perfil de beleza (P1) | P0 |

## Fase 4: App Negócios funcional e simples + admin mínimo (para o beta)

- [ ] Onboarding guiado do estabelecimento (checklist de primeiros passos)
- [ ] Agenda do dia e da semana em tempo real, encaixe, bloqueios
- [ ] Serviços, equipe e horários
- [ ] Ficha da cliente e cadastro de cliente sem app
- [ ] Comanda e caixa do dia
- [ ] Admin: aprovação de estabelecimentos, ativação manual de planos, preços e limites, nichos
- [ ] WhatsApp: confirmação e lembretes

## Fase 5: Beta fechado

- [ ] Parceiros confirmados nas duas cidades
- [ ] Termos de uso, política de privacidade, encarregado de dados (LGPD)
- [ ] Revisão de segurança (`/security-review`, `supabase-security`)
- [ ] TestFlight e Play teste fechado
- [ ] Métricas do beta: % de agendamentos online, faltas, recorrência
- [ ] Ajustar a franquia de WhatsApp de cada plano com o uso real
- [ ] Meta de 6 meses: 25 estabelecimentos e 1.500 agendamentos por mês

## Depois do beta

A ordem sai da matriz de prioridades do questionário. Primeiro da fila: cobrança automática
da assinatura do estabelecimento pela Stripe. Depois, página pública (Next.js) com agendamento pela web,
comissões e salão-parceiro (a recomendação põe comissões em P0, então podem subir para
a Fase 4), pacotes, combos, anamnese, cupons, relatórios avançados, multiunidade.
