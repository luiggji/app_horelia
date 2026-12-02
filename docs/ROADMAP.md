# Roadmap da Horélia

Atualizado em 16/11/2026. Time: um desenvolvedor + Claude Code. Sem datas até o prazo ser
definido (pergunta Q8 em `product/decisions.md`). A ordem das fases é a recomendação; o backlog detalhado
(épico → feature → história → tarefa) será montado com calma, fase a fase.

**Onde estamos:** documentação de base, design de todas as telas do app da cliente (V2),
design system e cópia no Figma prontos. Próximo passo: **Sprint 0**, logo abaixo.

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

**Já feito**

- [x] `CLAUDE.md`, arquitetura, ADRs, constitution, fluxo de engenharia
- [x] Repositório `luiggji/app_horelia` com o Claude liberado e os commits no remoto
- [x] Ferramentas de design em `tools/design/` (render das telas V2 e exportação para o Figma, ADR-0012)
- [x] Permissões do Claude Code no repositório (`.claude/settings.json`): comandos de rotina sem pedir aprovação
- [x] Sprint 0, bloco 1 (16/11/2026): Spec Kit 1.4.0, hooks locais, release-please e templates (ADR-0014)
- [x] Sprint 0, bloco 2 (16/11/2026): Flutter 3.47.9, Melos 8, very_good_analysis e os três pacotes vazios (ADR-0015)
- [x] Sprint 0, bloco 3 (16/11/2026): `horelia_core` com 79 testes e 100% de cobertura; fuso pelo pacote `timezone` (ADR-0016)
- [x] Sprint 0, bloco 4 (16/11/2026): tokens, tema, fontes e ícones no `horelia_ui`; a página de tokens em Flutter bate com a DS-00 (ADR-0017)
- [x] Sprint 0, bloco 5 (16/11/2026): 13 componentes no `horelia_ui`, com testes de imagem em fonte normal e 2×, comparados com DS-01, DS-03, DS-05 e DS-06
- [x] Área de toque de 48 em todos os componentes, conferida contra o padrão do Android e do iPhone (ADR-0018)
- [x] Sprint 0, bloco 6 (16/11/2026): `horelia_data` com configuração segura, sessão no armazenamento seguro e tradução de erros do Supabase, 99% de cobertura (ADR-0019)
- [x] Sprint 0, bloco 7 (16/11/2026): `apps/cliente` abre com a splash da CLI-01 e navega entre as 5 abas; flavors no Android, ícone e splash do sistema, `tools/create_feature.sh` (ADR-0020). Conferido na web; o emulador fica com o dono
- [x] Sprint 0, bloco 8 (16/11/2026): `supabase/` com as extensões, GRANT explícito por padrão e testes pgTAP de guarda (RLS, `search_path`, GRANT), conferidos num Supabase local; um só projeto na nuvem até o beta (ADR-0021)
- [x] Sprint 0, bloco 9 (16/11/2026): CI no GitHub Actions (`checks.yml`, `pr.yml`, `main.yml`), cada área só quando muda, ações fixadas por hash; primeira execução verde, com o primeiro build Android (APK `stg`). As migrations na nuvem esperam as credenciais do Environment `staging` (ADR-0022, `docs/engineering/chaves-e-segredos.md`)
- [x] Spec 002 (23/11/2026): as 60 telas V2 do app da cliente navegáveis com dados de demonstração, fluxos A a F, com as regras de fluxo 13 a 17 e os casos de borda testados. Falta só decidir as abas com fonte muito grande (T052).
- [ ] Sprint 0, bloco 10 (17/11/2026): Sentry e PostHog no app, sem dado pessoal e desligados sem chave (ADR-0023). Falta o dono criar as contas e ver o evento de teste chegar ao Sentry

### Sprint 0: base técnica

Objetivo: deixar o monorepo, o design system em código, o banco local e o CI funcionando,
com um teste de exemplo em cada camada, para a primeira spec começar sem atrito. Nada de
regra de negócio aqui: só fundação. Cada bloco termina num commit (ou poucos) na `main`.

| # | Bloco | O que entra | Pronto quando |
|---|---|---|---|
| 1 ✅ | Processo | `specify init --here --force --integration claude` preservando a constitution; lefthook com `dart format`, `gitleaks` e `commitlint`; release-please em modo manifest (`cliente`, `negocios`, `supabase`); templates de PR e issue (para quando o PR virar obrigatório) | um commit fora do padrão é recusado na máquina; um segredo de teste é barrado pelo gitleaks |
| 2 ✅ | Workspace Flutter | Flutter stable fixado em `.fvmrc`; `pubspec.yaml` raiz com pub workspaces; Melos com `analyze`, `format`, `test`, `test:coverage` e `gen`; `analysis_options.yaml` comum; `pre-push` do lefthook com `melos run analyze` e testes | `melos bootstrap && melos run analyze && melos run test` passam com os pacotes vazios |
| 3 ✅ | `horelia_core` | `Result` e `AppFailure` (sealed), `Money` em centavos, hora com fuso do estabelecimento, validadores de nome, celular e e-mail (e também CPF e CNPJ, inclusive o alfanumérico) | testes unitários cobrindo 100% do pacote |
| 4 ✅ | `horelia_ui`: fundação | os tokens de `design/design-system.md` (cor, texto, espaço, raio, sombra, movimento), o tema claro, as fontes Montserrat e Playfair Display como asset (com a licença OFL), ícones Phosphor (fontes oficiais empacotadas, ADR-0017) | um golden da página de tokens bate com a folha DS-00 renderizada pelo `tools/design/render_v2.cjs` |
| 5 ✅ | `horelia_ui`: primeiros componentes | botão (principal, contorno, texto, apagar, com os quatro estados), campo de texto, chip, etiqueta, cartão, barra de baixo, barra de topo, folha inferior, estado de tela e o carregador da DS-01 | goldens de cada componente em fonte normal e ampliada, comparados com as folhas DS-03 a DS-06 |
| 6 ✅ | `horelia_data` | bootstrap do Supabase, sessão em `flutter_secure_storage`, tradução de erro do Supabase para `AppFailure` | teste unitário da tradução de erros |
| 7 ✅ | `apps/cliente` | flavors `dev`, `stg` e `prod`; `config/*.example.json`; DI com get_it; rotas tipadas com go_router e a barra das 5 abas; l10n pt-BR; a splash neutra (CLI-01) como primeira tela de verdade; `tools/create_feature.sh` | o app abre no emulador em `dev`, mostra a splash e navega entre as 5 abas (vazias, com estado de "em breve") |
| 8 ✅ | Supabase | `supabase init`, migration de extensões (`btree_gist`, `postgis`, `pg_trgm`, `unaccent`, `pg_cron`, `pgmq`), pgTAP com um teste de exemplo, `seed.sql` vazio; projetos `staging` e `production` em `sa-east-1` (até o beta, um só projeto, ADR-0021) | `supabase db reset && supabase test db` passam na máquina e no CI |
| 9 ✅ | CI | `pr.yml` e `main.yml` (seção 5 do `engineering/WORKFLOW.md`): commitlint, gitleaks, job Flutter e job Supabase; Environment `staging` no GitHub (o de `production` vem com o projeto de produção, ADR-0021) | push na `main` fica verde rodando um teste de cada camada |
| 10 | Observabilidade | Sentry no app, PostHog para eventos e flags (o Firebase, só para push, foi para a spec de notificações: ADR-0023) | um erro de teste chega ao Sentry a partir do app em `dev` (pode ir para o Sprint 1 se as contas atrasarem) |

**O que depende de você antes ou durante o Sprint 0**

- Revisar a V2 dos fluxos D, E e F e o design system (abaixo, na Fase 1). Dá para começar
  os blocos 1 a 3 antes disso; os blocos 4 e 5 seguem as folhas como estão hoje.
- Criar as contas gratuitas: **Supabase** (feito: um projeto em São Paulo; a produção
  ganha o seu antes do beta aberto, Q23), **Sentry**, **PostHog** e **Firebase**. Eu
  passo o passo a passo de cada uma na hora do bloco.
- Na sua máquina: **Flutter via FVM** e um celular Android por USB (ou emulador). O app
  roda e é testado aí. Docker é opcional: o app usa o Supabase na nuvem, e os testes do
  banco rodam no CI e nas sessões do Claude (ADR-0021).
- ~~Decidir dois pontos pequenos~~ decididos em 16/11/2026: lint `very_good_analysis`
  (ADR-0015) e Widgetbook depois, quando houver mais gente olhando os componentes ou
  quando ele fizer falta.
- A escolha entre Codemagic e runners macOS do GitHub para o build do iPhone só é
  necessária antes do primeiro TestFlight, na Fase 5.

**Depois do Sprint 0:** a primeira spec é `specs/001-tenancy` (estabelecimentos, papéis,
auditoria e o teste de isolamento), início da Fase 2.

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
- [x] Telas V2 e design system importados no Figma como camadas editáveis (`design/README.md`, seção 5)
- [x] Logo em SVG (`references/logo/`) e kit de anexos para as ferramentas de design (`design/kit/`)
- [x] Mockup original em `references/mockups/`

## Fase 2: Núcleo de agenda (banco)

Specs de banco que todo o resto usa:

- [x] Tenancy: `establishments`, `memberships`, `has_role`, papéis da plataforma, `audit_log` (spec 001, 23/11/2026: 9 migrations, 387 testes pgTAP, revisão de segurança feita)
- [ ] Catálogo: nichos, tipos, serviços, variações, adicionais, preço por profissional
- [ ] Equipe: profissionais, jornadas, folgas
- [ ] Agenda: `agenda_blocks` + exclusion, `get_available_slots`, `create_appointment`,
      transições de status, políticas congeladas
- [ ] Seed com estabelecimentos fictícios de Santo Antônio da Platina para desenvolver o app Cliente

## Fase 3: App Cliente (MVP)

Épicos (prioridades provisórias, a confirmar na matriz do questionário):

| Épico | Conteúdo | Prioridade |
|---|---|---|
| EP-01 Conta e acesso | convidada, Google, Apple no iPhone, código por e-mail (sem SMS, ADR-0011), exclusão de conta. **Spec 003:** código por e-mail, cadastro, Meus dados, cópia dos dados e exclusão prontos no banco e no app; Google espera o projeto no Google Cloud; Apple depois da conta de desenvolvedor | P0 |
| EP-02 Início | saudação, busca, nichos, próximos agendamentos, agendar de novo, destaques | P0 |
| EP-03 Descobrir | busca por serviço, local e disponibilidade; filtros; **mapa dentro do app** | P0 |
| EP-04 Perfil do estabelecimento | fotos, serviços, equipe, avaliações, políticas, link discreto de WhatsApp | P0 |
| EP-05 Agendar | serviço → profissional → data → horário; multi-serviço; política; confirmação | P0 |
| EP-06 Meus agendamentos | próximos e anteriores, remarcar, cancelar, confirmar presença, lista de espera | P0 |
| EP-07 Notificações | push, central, lembretes, preferências, horário de silêncio. **Spec 006 (primeira fatia):** push no Android (lembrete, cancelamento pelo salão e vaga da lista de espera) e preferências de verdade na CLI-62; o silêncio continua fixo, das 21h às 8h no fuso do salão (Q6). Push no iPhone e WhatsApp ficam para as próximas fatias | P0 |
| EP-08 Favoritos e avaliações | favoritar, avaliar com fotos. **Spec 007:** favoritos de lugares (profissional fica para depois), avaliação de atendimento concluído em até 30 dias com nota, destaques, texto e até 3 fotos, uma no ar por salão, nota pública a partir de 3 avaliações e na busca, convite "Como foi?", resposta da dona e da gerência no Horélia Negócios, pedido de análise decidido pelo admin e o quadro de avaliação da loja no Android (ADR-0035) | P0 |
| EP-09 Sinal e pagamento | fora do MVP (ADR-0010); volta para a fila se as faltas ficarem altas no beta | depois do MVP |
| EP-10 Perfil e privacidade | dados, consentimentos, perfil de beleza (P1) | P0 |

**Próximas specs, na ordem** (dono, 26/11/2026; a lista completa, com o porquê de cada
uma, está em `docs/research/appbarber/06-rea-para-horelia.md`):

1. Notificações, primeira fatia (EP-07): push no Android e preferências de verdade, logo
   depois da agenda e antes do beta. Push no iPhone quando houver a conta da Apple.
   (spec 006)
2. Favoritos e avaliações (EP-08): avaliação só de quem concluiu o atendimento, com
   destaques, fotos e resposta do salão. (spec 007)
3. Perfil e privacidade (EP-10): chave de análise de uso e a preferência de atendimento
   mais silencioso.
4. Durante o beta (P1): "Para quem é" e agendar em dupla, fotos de referência e "Estou
   atrasada".
5. Depois (P2): pacotes e fidelidade, a confirmar com os salões do beta.

## Fase 4: App Negócios funcional e simples + admin mínimo (para o beta)

No beta, o Negócios roda só na web (ADR-0013); Android e iOS vão para as lojas depois.

- [ ] Onboarding guiado do estabelecimento (checklist de primeiros passos)
- [ ] Agenda do dia e da semana em tempo real, encaixe, bloqueios
- [ ] Serviços, equipe e horários
- [ ] Ficha da cliente e cadastro de cliente sem app
- [ ] Comanda e caixa do dia
- [ ] Admin: aprovação de estabelecimentos, ativação manual de planos, preços e limites, nichos
- [ ] WhatsApp: confirmação e lembretes
- [ ] Publicação web do Negócios: hospedagem com HTTPS e CSP, instalação na tela inicial, notificação no navegador

## Fase 5: Beta fechado

- [ ] Parceiros confirmados em Santo Antônio da Platina (Jacarezinho depois)
- [ ] Termos de uso, política de privacidade, encarregado de dados (LGPD)
- [ ] Revisão de segurança (`/security-review`, `supabase-security`)
- [ ] TestFlight e Play teste fechado do app Cliente (o Negócios fica na web)
- [ ] Contas de desenvolvedor: Apple e Google, pessoais se o CNPJ ainda não existir (ADR-0013)
- [ ] CNPJ aberto antes da primeira cobrança de um salão
- [ ] Métricas do beta: % de agendamentos online, faltas, recorrência
- [ ] Ajustar a franquia de WhatsApp de cada plano com o uso real
- [ ] Meta de 6 meses: 25 estabelecimentos e 1.500 agendamentos por mês

## Depois do beta

Com a abertura do beta, o app Negócios vai para as lojas (Android e iOS, ADR-0013).

A ordem sai da matriz de prioridades do questionário. Primeiro da fila: cobrança automática
da assinatura do estabelecimento pela Stripe. Depois, página pública (Next.js) com agendamento pela web,
comissões e salão-parceiro (a recomendação põe comissões em P0, então podem subir para
a Fase 4), pacotes, combos, anamnese, cupons, relatórios avançados, multiunidade.
