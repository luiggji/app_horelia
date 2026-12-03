---
description: "Tarefas da spec 002: telas V2 do app Cliente em modo demonstração"
---

# Tasks: Telas V2 do app Cliente navegáveis, com dados de demonstração

**Input**: `specs/002-telas-v2-demonstracao/` (spec.md, plan.md, research.md, data-model.md,
contracts/repositories.md, quickstart.md)

**Prerequisites**: spec e plano aprovados pelo dono em 17/11/2026; MVVM do ADR-0024.

**Tests**: obrigatórios pela constitution (princípio III):
- `bloc_test` em todo ViewModel;
- widget test de cada View nos estados carregando, vazio, erro e sucesso;
- golden de cada componente novo (fonte normal e 2×);
- golden de página em 390 × 844 comparado com o render da V2.

**Organization**: uma fase por história, na ordem de entrega do plano. Rótulos: [US1] =
US-007 (fluxo A), [US2] = US-008 (B), [US3] = US-009 (C), [US4] = US-010 (D), [US5] =
US-011 (E), [US6] = US-012 (F). A base e o fluxo A estão detalhados tarefa a tarefa. Os
fluxos B a F estão por tela e componente e serão detalhados quando cada um começar
(como manda o pedido do dono).

Caminhos relativos à raiz do repositório. `app/` = `apps/cliente/lib/app/`, `features/`
= `apps/cliente/lib/features/`, `ui-pkg/` = `packages/horelia_ui/lib/src/components/`.

## Phase 1: Setup

**Purpose**: o que todas as telas usam.

- [x] T001 Copiar as fotos usadas pelas telas de `docs/design/kit/fotos/` para `apps/cliente/assets/demo/` e declarar a pasta no `apps/cliente/pubspec.yaml` (todos os builds, research R4)
- [x] T002 [P] Acrescentar `alchemist` às dependências de desenvolvimento em `apps/cliente/pubspec.yaml` e criar `apps/cliente/test/flutter_test_config.dart`, com as fontes do `horelia_ui` e o tema dos goldens, como em `packages/horelia_ui/test/flutter_test_config.dart`
- [x] T003 [P] Criar `apps/cliente/test/helpers/page_golden.dart`: golden de página em 390 × 844 que pré-carrega as imagens, desliga animações e aceita fonte 1× e 2×
- [x] T004 [P] Criar `tools/quality/check_no_demo.sh`, que falha se `apps/cliente/assets/demo/` ou `apps/cliente/lib/demo/` existirem, para o futuro `release.yml` (FR-010, research R4)

---

## Phase 2: Foundational (demonstração)

**Purpose**: sessão, cenários, painel e dados de demonstração. Bloqueia todas as histórias.

- [x] T005 Criar `app/demo/demo_controller.dart`:
  - `DemoScenario` (normal, loading, empty, offline, error, slotUnavailable);
  - `DemoSession` (guest ou signedIn, com o `ClientProfile` de demonstração);
  - `DemoController`, que guarda os dois, avisa mudanças e tem `reset()`;
  - os métodos `respond<T>()` e `respondList<T>()`, que aplicam o cenário: atraso de 400 ms; atraso longo em loading; lista vazia em empty; `NetworkFailure` em offline; `ServerFailure` em error; `ConflictFailure(ConflictCodes.slotUnavailable)` em slotUnavailable.
- [x] T006 [P] Testes do `DemoController` em `apps/cliente/test/app/demo/demo_controller_test.dart`: cada cenário devolve o `Result` esperado, e `reset()` volta à sessão inicial
- [x] T007 Criar `apps/cliente/lib/demo/demo_data.dart` com o perfil de demonstração e os textos fixos do fluxo A (código `123456`). Os salões entram na Phase 4
- [x] T008 Criar o painel em `app/demo/demo_panel.dart`: botão pequeno e arrastável por cima do app só quando `AppFlavor.showsEnvironment`; abre o `HBottomSheet` com chips dos cenários, alternância convidada ou com conta e "recomeçar"; textos novos em `apps/cliente/lib/l10n/app_pt.arb`
- [x] T009 Ligar o painel no `builder` do `MaterialApp` em `app/app.dart` e registrar o `DemoController` em `app/di/injector.dart`
- [x] T010 [P] Widget test do painel em `apps/cliente/test/app/demo/demo_panel_test.dart`: aparece em dev, some em prod, troca o cenário e recomeça

**Checkpoint**: painel funcionando no Chrome e no celular, ainda com as abas "em breve".

---

## Phase 3: User Story 1 · fluxo A, primeira entrada (Priority: P1) 🎯 MVP

**Goal**: da splash ao Início, entrando com código ou como convidada (CLI-02 a CLI-06).

**Independent Test**: roteiro do fluxo A no `quickstart.md`, no Chrome e no celular.

### Componentes (horelia_ui)

- [x] T011 [P] [US1] `HStepDots` (passos das boas-vindas, CLI-02) em `ui-pkg/step_dots.dart`, com golden em `packages/horelia_ui/test/components/step_dots_test.dart`
- [x] T012 [P] [US1] `HSocialButton` (Google e Apple, CLI-03) em `ui-pkg/social_button.dart`, com as marcas desenhadas conforme as diretrizes de cada empresa e golden em `packages/horelia_ui/test/components/social_button_test.dart`
- [x] T013 [P] [US1] `HCodeField` (6 dígitos, com erro e colar, CLI-04) em `ui-pkg/code_field.dart`, com golden e teste de digitação em `packages/horelia_ui/test/components/code_field_test.dart`
- [x] T014 [P] [US1] Ilustração de permissão (CLI-06) em `ui-pkg/permission_illustration.dart`, reaproveitando o halo do `HStateView`, com golden

### Dados e domínio

- [x] T015 [P] [US1] `features/onboarding`: sem repositório próprio. A sessão já diz se é a primeira abertura (nenhuma sessão → boas-vindas), então o `OnboardingRepository` previsto seria só repasse (princípio IX). Fica o `WelcomeViewModel` (continuar como convidada) e o `onboarding_di.dart`.
- [x] T016 [P] [US1] `features/auth`:
  - entidade `ClientProfile` (nome e celular, com os validadores `PersonName` e `BrazilianMobilePhone` do `horelia_core`);
  - interfaces `AuthRepository` e `ProfileRepository`, conforme `contracts/repositories.md`;
  - `DemoAuthRepository` (código `123456`; outro devolve `ValidationFailure(field: 'code', reason: ValidationReason.invalidCode)`) e `DemoProfileRepository`;
  - testes dos dois repositórios.
- [x] T017 [P] [US1] `features/permissions`: interface `PermissionsRepository` e `DemoPermissionsRepository` (só registra a resposta; o pedido real ao sistema vem com as specs de Descobrir e notificações)
- [x] T018 [US1] O use case `GetStartDestination` (`features/splash/domain/use_cases/`) passa a ler a sessão do `AuthRepository`:
  - boas-vindas na primeira abertura;
  - Início de convidada ou com conta depois;
  - `StartDestination` ganha `welcome`;
  - testes atualizados.

### ViewModels e Views

- [x] T019 [US1] Boas-vindas (CLI-02, 3 telas; sem "pular", porque os dois botões ficam em todas) em `features/onboarding/ui/views/welcome_view.dart`; o passo atual é estado local da View
- [x] T020 [US1] Entrar (CLI-03): `SignInViewModel` e `SignInView` em `features/auth/ui/`, com os botões do Google (e o da Apple só no iPhone, ADR-0011) e o e-mail para o código; "continuar como convidada" fica nas boas-vindas, como na V2
- [x] T021 [US1] Código (CLI-04 e CLI-04 erro): `CodeViewModel` (verificar e reenviar com contagem) e `CodeView`
- [x] T022 [US1] Cadastro (CLI-05): `SignUpViewModel` (nome completo e celular, com erros no campo) e `SignUpView`
- [x] T023 [US1] Permissões (CLI-06 localização e notificações): `PermissionView` com variantes, em `features/permissions/ui/views/permission_view.dart`
- [x] T024 [US1] Rotas tipadas em `app/router/app_router.dart` (`/welcome`, `/sign-in`, `/sign-in/code`, `/sign-up`, `/permissions/location`, `/permissions/notifications`), splash para o destino do use case, e Início de convidada provisório até o fluxo B
- [x] T025 [US1] Registro no get_it: `features/onboarding/onboarding_di.dart`, `features/auth/auth_di.dart`, `features/permissions/permissions_di.dart` e `app/di/injector.dart`; textos do fluxo A no ARB

### Testes do fluxo

- [x] T026 [P] [US1] `bloc_test` de `SignInViewModel`, `CodeViewModel` e `SignUpViewModel` em `apps/cliente/test/features/auth/ui/view_models/`, em todos os estados
- [x] T027 [P] [US1] Widget tests das Views do fluxo A em `apps/cliente/test/features/*/ui/views/`: carregando, erro e sucesso, e a navegação de cada botão
- [x] T028 [US1] Goldens de página do fluxo A (CLI-02 1 a 3, CLI-03, CLI-04, CLI-04 erro, CLI-05, CLI-06 nas duas variantes), em 1× e 2×, comparados lado a lado com `node tools/design/render_v2.cjs V2-CLI-0`
- [x] T029 [US1] Teste de ponta a ponta do fluxo em `apps/cliente/test/app/flow_a_test.dart`: splash → boas-vindas → entrar → código errado → código certo → cadastro → permissões → Início; e o caminho de convidada

**Checkpoint**: mostrar o fluxo A ao dono (Chrome e celular por scrcpy).

**Ajustes depois do teste do dono no Android (feitos):** ícone do app em fundo ameixa com o símbolo maior; splash contínua, da splash do sistema até a primeira tela; cadastro sem a caixa de novidades (a CLI-05 mudou); entrada de convidada sem o anel de carregamento; só o nome "Horélia" nos topos e na tela de entrar; ação do rodapé sem encostar na borda. Depois, por decisão do dono: ícone em fundo rosé claro no lugar do ameixa e cadastro sem a caixa de 18 anos (não há idade mínima). Em aberto com o dono: se as três telas de boas-vindas continuam.

---

## Phase 4: User Story 2 · fluxo B, Início e Descobrir (Priority: P1)

**Goal**: CLI-10 a CLI-16, com os estados pelo painel. Detalhar ao começar.

- [x] T030 [US2] Dados de demonstração dos três salões em `apps/cliente/lib/demo/demo_places.dart`: tipos de serviço, serviços, distância, coordenadas, nota, preço inicial e o próximo horário livre, relativo ao relógio (`Clock`) para nunca ficar no passado. Equipe, avaliações e identidade entram com o fluxo C, que é quem mostra
- [x] T031 [P] [US2] Componentes em `ui-pkg/` com goldens em fonte normal e 2× e testes de comportamento: busca (`HSearchField`), alternador (`HSegmentedControl`), botões redondos e coração (`HRoundButton`, `HFavoriteButton`), cartão de lugar e o esqueleto dele (`HPlaceCard`, `HPlaceCardSkeleton`), peças do Início (`HBrandBar`, `HAvatar`, `HNicheItem`, `HHeroBanner`, `HSectionHeader`), aviso (`HCallout`), cartão com foto (`HThumbCard`), filtros (`HGroupLabel`, `HSwitchRow`, `HRangeSlider`, `HPanelSheet`), sugestões (`HListGroup`, `HListRow`) e mapa ilustrado (`HMapBlocks`, `HMapPin`, `HMapCluster`, `HMapUserDot`, `HFloatingPill`)
- [x] T032 [US2] `features/home`: `HomeRepository` (interface e demonstração), `HomeViewModel` e `HomeView` (CLI-10, rolando, CLI-11 convidada). O Início recarrega quando a sessão muda (`AuthRepository.watchSession`)
- [x] T033 [US2] `features/discover`: `SearchRepository`, ViewModels e Views de Descobrir (CLI-12), filtros (CLI-13, rota `/discover/filters` em folha), busca com sugestões (CLI-14, rota `/discover/search`), estados (CLI-15a a 15d) e mapa ilustrado (CLI-16). O coração usa o `FavoritesRepository` (`features/favorites`), que manda a convidada para o login
- [x] T034 [US2] Testes (repositórios, ViewModels em todos os estados, Views, `test/app/flow_b_test.dart` de ponta a ponta) e goldens de página (`test/features/flow_b_pages_test.dart`) comparados com `node tools/design/render_v2.cjs V2-CLI-1`. Falta só o checkpoint com o dono

**Ficou para depois, de propósito (fluxo B):**

- "Escolher data" nos filtros (CLI-13): precisa do calendário do mês, que entra com o fluxo D.
- Trocar de cidade no Descobrir: a V2 mostra a seta, mas não há tela desenhada para a escolha. A cidade aparece sem a seta.
- O perfil do lugar e as notificações abrem uma tela provisória ("Em breve") até os fluxos C e F.
- Agrupamento de marcadores no mapa (`HMapCluster` já existe): entra com o mapa de verdade, na spec do Descobrir.

## Phase 5: User Story 3 · fluxo C, perfil do lugar (Priority: P2)

- [x] T035 [P] [US3] Componentes: abas, cartão de serviço, cartão de profissional, estrelas e linha de lista, em `ui-pkg/` com goldens
- [x] T036 [US3] `features/establishment`: `PlaceRepository` e as Views CLI-20 (e seleção), CLI-21, CLI-22, CLI-23 (e foto do portfólio), CLI-24 (e vazio), CLI-25 (e rolando), com a identidade do salão da DS-02
- [x] T037 [US3] Testes, goldens de página e checkpoint com o dono

**Ficou de fora do fluxo C, de propósito:**

- "Agendar" leva a uma tela provisória até o fluxo D; a linha "Sem preferência" da CLI-30 também vem com ele.
- "Como chegar", WhatsApp, Instagram e Compartilhar mostram um aviso: abrir link pede dependência nova, que entra com ADR.
- O filtro "Aberto agora" do Descobrir continua com o valor fixo do fluxo B; o perfil calcula pelo horário de funcionamento.
- Nas abas do perfil, o estado vazio e o de erro ficam no topo da aba, não no meio da tela, para aparecerem sem rolar com a capa aberta.

**Para a rodada de acabamento (Phase 9):** as frentes criaram peças com o mesmo papel, que viram uma só: `HSalonLogo` e `HPlaceMonogram`; `HOptionRow` e `HOptionGroup`; `HInfoRow` e `HSettingsRow`; `HInlineNote` e `HAlert`. O perfil escreve as horas como "09:00" e o resto do app como "9:00". O verde "só quando é hoje" do próximo horário vale em Favoritos, mas ainda não em Início e Descobrir. A chave `placeSoonTitle` ficou sem uso.

## Phase 6: User Story 4 · fluxo D, agendar (Priority: P2)

- [x] T038 [P] [US4] Componentes: calendário do mês, opção e caixa de marcar, em `ui-pkg/` com goldens
- [x] T039 [US4] `features/booking`: `AvailabilityRepository`, `BookingRepository` e as Views CLI-30 (e 2), CLI-31, CLI-32, CLI-33, CLI-35 (marcado e pedido enviado), CLI-36, CLI-37; convidada vai entrar e volta para a revisão
- [x] T040 [US4] Testes, goldens de página e checkpoint com o dono

**Como ficou o fluxo D:** uma tela só anda pelos três passos (com quem, quando, conferir). Com a profissional já escolhida (perfil dela ou foto do portfólio), abre direto no calendário. Com a agenda livre, o horário é marcado na hora; O modo com aprovação ("Pedido enviado") saiu do MVP por decisão do dono (T048). Depois de entrar no meio do caminho, a convidada volta para a tela que pediu o login: vale para a revisão do agendamento e para todos os outros pontos do app.

**Ficou de fora do fluxo D, de propósito:**

- "Agendar de novo" abre o perfil do lugar, de onde o fluxo começa: o agendamento da demonstração não guarda os serviços.
- "Agendar com" uma profissional, sem serviço escolhido, pede para escolher um serviço e leva aos serviços do salão.
- "Pôr no calendário" só mostra o aviso da demonstração.
- O horário agendado não sai da lista de horários livres da demonstração.
- Na demonstração não há horários à noite.

**Para a rodada de acabamento (Phase 9):** as peças do agendamento que vivem no app (`ScheduleCalendar`, `DaySlots`, `BookingHeader`, `SlotAlternatives`, `ResultBadge`, `BookingFooter`) são candidatas ao `horelia_ui`.

## Phase 7: User Story 5 · fluxo E, meus agendamentos (Priority: P3)

- [x] T041 [US5] `features/appointments`: `AppointmentsRepository` e as Views CLI-40 (e anteriores), CLI-41 (e presença confirmada), CLI-42 (e fora do prazo), CLI-43, CLI-44, CLI-45 e CLI-46
- [x] T042 [US5] Testes, goldens de página e checkpoint com o dono

**Ficou de fora do fluxo E, de propósito:**

- "Como chegar" abre o perfil do lugar. Pôr no calendário do celular, o link de WhatsApp e a foto na avaliação só mostram um aviso rápido: as ações de verdade pedem dependência nova, que entra com ADR.
- As alternativas e a lista de espera de um dia lotado (CLI-32 e CLI-36) vêm com o fluxo D.
- O Início não acompanha cancelar nem remarcar: continua mostrando o próximo horário da demonstração.
- Agendamentos para convidada, "Anteriores" vazio e a folha "Sair da lista de espera?" não tinham prancha: usam os estados padrão com texto novo.
- A T038 entrou aqui (calendário do mês, horários e opção de escolha única); a caixa de marcar já existia.

## Phase 8: User Story 6 · fluxo F, favoritos, notificações e perfil (Priority: P3)

- [x] T043 [P] [US6] Componentes: chave e linha de configuração, em `ui-pkg/` com goldens
- [x] T044 [US6] `features/favorites`, `features/notifications` e `features/profile`: repositórios de demonstração e as Views CLI-50 (e vazio), CLI-51 (e vazio), CLI-60 (e convidada), CLI-61, CLI-62, CLI-63 e CLI-64 (para na confirmação)
- [x] T045 [US6] Testes, goldens de página e checkpoint com o dono

**Ficou de fora do fluxo F, de propósito:**

- Ajuda, Termos de Uso, Política de Privacidade, Horélia Negócios, exportar dados, permissões de localização e de fotos e "Trocar foto" abrem uma tela provisória. As de verdade pedem dependência nova (abrir link, ajustes do aparelho, escolher imagem), que entra com ADR.
- A versão mostrada em "Sobre a Horélia" é fixa; ler a versão instalada pede dependência nova.
- "Antecedência do lembrete" (CLI-62) mostra o valor, mas só abre quando a folha da CLI-46 chegar com o fluxo E.
- Tocar numa notificação de agendamento abre a aba Agendamentos; o detalhe vem com o fluxo E.
- Convidada que abre um endereço de dentro do Perfil (por link) vê o erro genérico, em vez de ir para o Entrar.
- Favoritos e Notificações para convidada não tinham prancha: usam o estado padrão com "Entrar ou criar conta".

---

## Phase 9: Polish

- [x] T046 [P] Atualizar `docs/design/design-system.md` (componentes novos) e `apps/cliente/README.md` (painel e roteiro)
- [x] T047 Conferir as 60 telas e estados (SC-001), fonte 2× e 48 × 48 (SC-004) e nenhuma chamada de rede (SC-005); marcar a spec como entregue no `docs/ROADMAP.md`
  - Conferência de 23/11/2026: 59 das 60 pranchas têm golden de página (falta a CLI-01, que só tem o do componente); toda página tem a versão com fonte 2×; o 48 × 48 é testado só nos componentes do `horelia_ui`; nenhuma chamada de rede fora do Supabase, do Sentry e do PostHog. O que falta está na T049.
- [x] T048 Decisões do dono de 23/11/2026: tirar da demonstração o modo com aprovação ("Pedido enviado" e "Aguardando o salão"), fazer o horário agendado sair dos horários livres (cancelar devolve, remarcar troca) e trocar o texto da lista de espera para "Você está na lista de espera."
- [x] T049 Fechar o que a conferência da T047 achou: golden de página da CLI-01 (splash); teste de área de toque (48 × 48) nas páginas, com `androidTapTargetGuideline`; erro e convidada das telas com variação própria (agendar, resultado, lista de espera, serviço, profissional, lugar, Descobrir) sobre `FailureView` e `AccountOnlyView`; medidas soltas que sobraram (espaço de 18 nas preferências, alturas dos esqueletos, o 200 do cancelar)
  - Feito em 23/11/2026: golden de página da CLI-01 (e do estado sem internet) e a área de toque conferida em todas as páginas, em fonte normal e 2× (guias de toque do Android, do iOS e de rótulo). Duas falhas corrigidas no `horelia_ui`: abas da barra de baixo com fonte grande e links curtos. O resto (erro e convidada nas telas restantes, medidas soltas) entrou junto com a T050 e a T051.
- [x] T050 Remarcar depois do prazo, uma vez por agendamento: regra no repositório de demonstração, aviso na tela de remarcar (CLI-43) e na folha de cancelar fora do prazo (CLI-42), "Remarcar" some do detalhe quando já foi usado; testes da regra e dos casos de borda (WORKFLOW 4.5)
- [x] T051 Sobras da correção do agendamento: filtros abertos por link mantêm os filtros ao aplicar; cartão da lista de espera mostra a profissional; a folha de cancelar não fecha arrastando enquanto cancela; o próximo horário dos cartões de lugar (Início, Descobrir, Favoritos) vem da agenda; a agenda de demonstração varia por profissional, para as telas lembrarem as pranchas; goldens do passo "Qual serviço?" e do cartão de notificações
- [x] T052 Barra de abas com fonte muito grande: hoje os nomes aparecem cortados ("In…", "Agenda…"). Decidir entre mostrar só os ícones (com o nome no leitor de tela e ao segurar o dedo) ou outra saída.
  - Feito em 23/11/2026: com fonte muito grande, só os ícones (nome no leitor de tela e ao segurar o dedo), com um traço framboesa sob a aba escolhida para não depender só da cor. Junto: o app passou a desenhar até a borda da tela, sem a faixa preta embaixo no Android, e a exclusão de conta ganhou a confirmação final com o código de 6 dígitos.
- [x] T053 Demonstração: o próximo horário de Sobrancelhas no Ateliê Íris está às 09:30 e pode cair numa segunda, mas o Ateliê abre às 13:00 e fecha domingo e segunda. Ajustar para um horário em que ele atende.
  - Dá para fazer agora (conferido em 02/12/2026): continua errado. O agendamento de sobrancelhas no Ateliê Íris (`browsId` em `apps/cliente/lib/demo/demo_appointments.dart`) usa `_atOpenDay(nowUtc, 6, 9, 30)`, que só pula o domingo. Trocar para um horário a partir das 13:00, num dia em que o Ateliê abre (pular domingo e segunda), com um teste. Tamanho P.
  - Feito em 03/12/2026 (frente F60): o horário passou para 14:30, no primeiro dia a partir do sexto em que o Ateliê abre (`_atOpenDayAfter` pula os dias fechados do salão); o teste "what is booked days ahead falls on a day and at an hour the place opens" (`test/demo/demo_consistency_test.dart`) confere os sete dias da semana, e os goldens da CLI-40 foram refeitos.

## Dependencies & Execution Order

- **Phase 1 → Phase 2 → histórias.** O painel e os cenários (Phase 2) valem para todas as telas.
- **Fluxos:** A não depende de B. B usa os dados dos salões (T030), que C, D, E e F reaproveitam. D depende de C (escolha do serviço). E depende do resultado de D só nos dados de demonstração.
- **Entrega na ordem do plano (A, B, C, D, E, F),** com checkpoint do dono a cada fluxo.

## Parallel Opportunities

- Phase 1: T002, T003 e T004 juntos.
- Fluxo A: os componentes T011 a T014 e os repositórios T015 a T017 juntos; depois as Views em sequência (T019 a T023), porque dividem rotas e ARB.
- Os componentes de cada fluxo (T031, T035, T038, T043) podem adiantar enquanto o fluxo anterior está em revisão.

## Implementation Strategy

1. Phases 1 e 2, depois o fluxo A (Phase 3): é o MVP desta spec. O dono já navega da splash ao Início.
2. Cada fluxo seguinte é um incremento mostrado ao dono antes do próximo.
3. Todo commit na `main` com testes, `analyze` e `format` limpos e o CI verde (`CLAUDE.md` seção 10).
