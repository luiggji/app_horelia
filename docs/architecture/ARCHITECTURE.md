# Horélia: arquitetura e system design

Versão 0.1 · 12/11/2026 · status: **rascunho para aprovação**

Atualizado em 01/12/2026 com o que a spec 005 (agenda e agendamento) construiu: seções 2,
3, 4.1, 4.5, 5, 6, 7 e 8.

Este documento descreve como a Horélia é construída. As decisões com trade-off estão
em `adr/`. O que ainda depende do dono do produto está marcado **(provisório)** e
listado em `../product/decisions.md`.

---

## 1. Objetivos e restrições

**Objetivos de arquitetura**

1. MVP rápido com um time pequeno (1 dev + Claude Code): poucas peças, uma linguagem no
   cliente (Dart), backend gerenciado.
2. Correção da agenda: nunca dois atendimentos no mesmo horário da mesma profissional,
   em nenhum canal.
3. Isolamento entre estabelecimentos garantido pelo banco e provado por teste.
4. Pronto para crescer sem reescrever: multiunidade, dois apps, web pública e API própria
   entram depois sem migração destrutiva.

**Restrições**

- LGPD (dados de saúde na anamnese, fotos de rosto, menores de idade).
- Regras das lojas: exclusão de conta no app, "Entrar com Apple" junto com login social,
  assinatura do estabelecimento contratada **fora** do app (sem compra in-app).
- Cidades de lançamento pequenas (beta só em Santo Antônio da Platina, PR; Jacarezinho depois): a
  descoberta tem pouca oferta no início, então o SaaS precisa gerar valor sozinho.
- Custo: começar nos planos gratuitos (Supabase Free, Resend Free) e subir de plano antes
  de ter dados reais de salões (seção 13).

**Metas não funcionais (NFRs)**

| Meta | Valor |
|---|---|
| Horários disponíveis (RPC) | p95 < 1 s |
| Abertura do app (cold start) | < 2 s em aparelho intermediário |
| Disponibilidade | 99,5% mensal |
| Backup | a partir do plano Pro: diário, com restauração testada por trimestre; PITR quando o volume justificar |
| Acessibilidade | WCAG 2.1 AA |
| Cobertura de testes | ≥ 80% em domain, presentation e regras do banco |
| Recuperação | RPO 24 h no Pro (5 min com PITR), RTO 4 h |

---

## 2. Visão de contexto

```mermaid
flowchart LR
  cliente([Cliente]) -->|busca, agenda, avalia| appC[App Horélia]
  dona(["Dona, profissional, recepção"]) -->|agenda, equipe, caixa| appN["App Horélia Negócios<br/>(web no beta)"]
  equipe([Equipe Horélia]) -->|aprovação, planos, moderação| admin[Painel Admin]
  visitante([Visitante do Instagram]) -->|link da bio| web[Página pública]

  appC & appN & admin & web --> supa[(Supabase)]
  supa -.->|sinais ao vivo| appC & appN

  supa -->|push| fcm[Firebase Cloud Messaging]
  supa -->|lembretes| wa[WhatsApp Cloud API]
  supa -->|"e-mail transacional, código de login"| resend[Resend]
  supa <-->|assinatura do estabelecimento| pay[Stripe]
  appC & appN -->|mapas, endereço| gmaps[Google Maps / Places]
  appC & appN & supa -->|erros| sentry[Sentry]
  appC & appN -->|eventos, flags| posthog[PostHog]
```

O que já existe no código (01/12/2026):

- Os dois apps entram com a **mesma conta** da Horélia, pelo pacote `horelia_auth`
  (seção 4.1). Hoje só com o código de 6 dígitos por e-mail; o Google e a Apple esperam
  as fases P2 e P3 da spec 003.
- O Supabase avisa os dois apps por **sinais ao vivo** sem dado pessoal (ADR-0029); o
  app busca de novo pelas funções do banco (seções 4.5 e 8.3).
- A cliente reserva e paga no salão: não há pagamento no app (ADR-0010). O Stripe só
  cobra a assinatura do estabelecimento (ADR-0009) e ainda não está ligado.
- Saem do Supabase hoje só os e-mails (Resend). O push no Android (FCM) entra com a spec
  006 (seção 8.6, ADR-0033); o WhatsApp, com a spec dele. O Sentry roda nos dois apps quando
  há chave e, a partir da spec 006, também nas Edge Functions (ADR-0034); o PostHog só no app da
  cliente (no Negócios web fica desligado). O painel admin e a página pública ainda não
  existem.

## 3. Containers

```mermaid
flowchart TB
  subgraph Clientes
    C[apps/cliente<br/>Flutter]
    N[apps/negocios<br/>Flutter, web no beta]
    A[Admin<br/>Flutter Web]
    W[Página pública<br/>Next.js SSR]
  end

  subgraph Supabase["Supabase (sa-east-1)"]
    AUTH[Auth<br/>Google, Apple, código por e-mail]
    PG[(Postgres 17<br/>RLS, RPC, PostGIS,<br/>pg_trgm, pg_cron, pgmq)]
    RT[Realtime<br/>agenda ao vivo]
    ST[Storage<br/>public-media, private-media]
    EF[Edge Functions<br/>webhooks, envio de mensagens,<br/>integrações]
  end

  C & N & A -->|supabase_flutter| AUTH & PG & RT & ST
  W -->|leitura pública| PG
  PG -->|pg_cron + pgmq| EF
  EF --> PG
```

| Container | Responsabilidade | Quando |
|---|---|---|
| `apps/cliente` | descoberta, agendamento, pagamentos, histórico, favoritos, avaliações | MVP (agora) |
| `apps/negocios` | agenda, encaixe, catálogo, equipe, horários, clientes, comanda, caixa | MVP (funcional e simples; no beta só na web, lojas depois: ADR-0013). Hoje (spec 005): entrar, escolher o salão e a agenda (seção 3.1); com a spec 009, serviços, equipe, horários, folgas, regras, identidade e fotos (seção 3.2) |
| Admin Horélia | aprovação de estabelecimentos, planos, nichos, moderação, métricas | MVP mínimo, em Flutter Web no mesmo workspace |
| Página pública | perfil do estabelecimento para o link da bio, SEO, link para o app | depois do MVP (Next.js) |
| Postgres | dados, regras críticas, RLS, agenda, busca | MVP |
| Edge Functions | gateway, WhatsApp, e-mail, push, tarefas agendadas | MVP. Hoje: `account-cleanup` (spec 003; a partir da spec 007, também apaga as fotos de avaliação que saíram, seção 11) e `dispatch-notifications` (avisos por e-mail, spec 005; push no Android a partir da spec 006) |
| API NestJS | só se surgir carga ou integração que não cabe em Edge Function | fora do MVP (ADR-0004) |

### 3.1 Horélia Negócios na web (spec 005)

No beta, o Negócios é um app Flutter web (ADR-0013), feito só com os tokens e os
componentes do `horelia_ui`, para a dona, a gerência e as profissionais. Ele tem o mínimo
da Q1 da spec 005, nas telas aprovadas NGW-01 a NGW-04:

| Tela | Rota | O que faz |
|---|---|---|
| Entrar (NGW-01) | `/sign-in`, `/sign-in/code` | só o código de 6 dígitos por e-mail (P5); a mesma conta do app da cliente |
| Escolher o salão (NGW-02) | `/establishments` | os salões em que a pessoa tem vínculo ativo e os convites pendentes para o e-mail dela, com "Aceitar" (`list_my_establishments` e `accept_invitation` da spec 001; P7) |
| Agenda (NGW-03) | `/e/:establishmentId/agenda` | o dia ou a semana por profissional, ao vivo; colunas na tela larga, lista no celular; bloquear e liberar horário |
| Detalhe do horário (NGW-04) | `/e/:establishmentId/appointments/:appointmentId` | painel ou folha com cliente (nome e link discreto de WhatsApp), serviços, quem atende, recado, situação, presença, marcas e histórico; só as ações que o servidor libera: cancelar com motivo, concluir, faltou |

- **Duas features:** `access` (entrar e escolher o salão) e `agenda` (agenda e detalhe),
  no mesmo MVVM do app da cliente (seção 4.2).
- **Conta:** a conta e a sessão da spec 003 saíram para `packages/horelia_auth` (regra de
  extração). Os dois apps usam o pacote desde a T117 (seção 4.1).
- **Ao vivo:** `HoreliaRealtime` (`packages/horelia_data`) escuta os tópicos `agenda:` do
  salão e busca de novo o que está na tela (seção 8.3).
- **Quem vê o quê:** decidido no banco. A profissional vê só a agenda dela (o banco
  recusa outra com `forbidden`); a dona e a gerência veem a equipe toda ou uma
  profissional escolhida. A tela só mostra as ações que a resposta traz.
- **Sem sessão**, qualquer rota leva à entrada e volta à mesma rota depois (regra 16).
- **Publicação** (ADR-0031): Cloudflare Pages, plano gratuito, endereço `*.pages.dev`
  antes do domínio, publicado pelo job `negocios-web` do `main.yml` com o `config/stg.json`
  do Environment `staging` (entrou com a spec 010; sem a conta e o token do dono, o job só
  confere os cabeçalhos e avisa). Os cabeçalhos de segurança (CSP, HSTS, `nosniff`,
  `Referrer-Policy`, `Permissions-Policy`, `Cache-Control`) ficam em
  `apps/negocios/web/_headers`; a CSP libera o projeto do Supabase, o host do Sentry quando
  houver e, desde a spec 010, o Turnstile (seção 3.4). Na web o PostHog fica desligado.
- **Segundo fator** da dona e da gerência: chega com a spec 010 (seção 3.4, ADR-0038), no
  ponto único `private.require_salon_member`. Ainda fora: Google na web. Marcar, encaixar e remarcar pelo salão chegam com a spec 008 (seção 3.3). A tela de regras da agenda chega com a spec 009
  (NGW-13, seção 3.2); até lá, o admin muda a pedido do salão (P3).

### 3.2 Catálogo e equipe pelo salão (spec 009)

Com a spec 009, o salão cuida do próprio catálogo pelo Negócios, sem pedir ao admin. A
importação da spec 004 deixa de ser o único caminho de entrada: vira a **primeira carga** de
um salão novo e a **recarga combinada** com a dona.

| Tela | Rota (`/e/:establishmentId/...`) | O que faz |
|---|---|---|
| Serviços (NGW-07, 08) | `services`, `services/new`, `services/:serviceId` | criar, editar, pausar, excluir e ordenar serviços e categorias; quem faz cada serviço |
| Equipe (NGW-09, 10) | `team`, `team/new`, `team/:staffMemberId` | cadastrar, editar, ativar e desativar dentro do limite do plano, ordenar, "Eu também atendo" e apagar os dados de quem saiu |
| Horários (NGW-11) | `hours` | horário do salão, jornadas, fechamentos e feriados |
| Folgas (NGW-12) | `time-off` | folgas e ausências; a profissional cuida das próprias |
| Regras (NGW-13) | `rules` | as regras da agenda por `update_booking_rules` |
| Identidade e fotos (NGW-14, 15) | `identity`, `photos` | logo, capa, cor, frase, perfil público e as fotos de cada tipo (seção 11) |
| Para decidir (NGW-17) | `to-decide` | horários marcados que uma mudança deixou com aviso; cancelar com aviso à cliente ou manter |

- **Seis features** em `apps/negocios/lib/features/` (`services`, `team`, `schedule`,
  `booking_rules`, `identity`, `salon_changes`) no MVVM da seção 4.2, e a casca do salão
  (NGW-06) em `lib/app/`, com o grupo "Salão" no menu, o modo só leitura e o aviso de salão
  suspenso ou encerrado. As specs 008 e 010 acrescentam as telas delas na mesma casca.
- **Gravação pelas funções que já existem.** Toda mudança passa pelas funções das specs 004
  e 005 (`save_service`, `save_staff_member`, `set_work_schedule`, `add_photo` e as demais),
  que já conferem papel, limite do plano, contraste da cor e declaração de foto. A spec 009
  só soma leituras por tela, a prévia e as poucas ações que faltavam (seção 5).
- **Leituras por tela** (`get_salon_services`, `get_salon_team`, `get_salon_schedule`,
  `get_salon_identity`, `get_booking_rules`): devolvem o que a tela mostra com os avisos já
  calculados no banco ("Ninguém faz este serviço", "4 de 3 ativas no plano") e `can_edit` e
  `can_manage_time_off`. A tela não decide papel sozinha.
- **Prévia** (`preview_salon_change`): antes de confirmar uma mudança que atinge a agenda
  (preço ou duração, pausar ou excluir serviço, desativar profissional, jornada, horário do
  salão, fechamento, feriado, folga), a dona vê os horários futuros atingidos, as folgas que
  deixam de valer e as jornadas que mudam. Calculada na hora e nunca guardada. A confirmação
  confere tudo de novo (regra 17); se entrou um horário entre a prévia e o "Confirmar", o app
  pede a prévia de novo.
- **Marca nova na agenda:** `staff_service_removed`, para o horário de uma profissional que
  não faz mais o serviço daquele item (`private.appointment_flags`).
- **Horário do salão menor** (`update_business_hours`): corta as jornadas para caber, na
  mesma transação, com histórico (`work_schedule.trimmed`).
- **Quem saiu** (`erase_staff_member_data`): a dona apaga especialidades, apresentação, foto
  e portfólio de um cadastro desativado; o nome fica e `data_erased_at` é gravado, sem volta.
  Os arquivos saem do Storage pela limpeza diária da ferramenta (`reconcile`).
- **Marca de edição e trava da importação.** Um gatilho grava em
  `private.salon_catalog_edits` quando alguém do salão muda o catálogo (fora da importação e
  sem contar admin, suporte e tarefas do sistema). A ferramenta do admin passa a chamar
  `admin_import_salon_catalog`: num salão editado depois da última importação, a importação é
  recusada com `salon_edited_since_import` e nada fica gravado, a menos que venha
  `--replace-salon-edits`. O resumo da importação ganha as folgas e os bloqueios liberados e,
  quando houve, a edição substituída. A `admin_import_catalog` da 004 perde o `execute` de
  `authenticated`.
- **Papéis** (escolha 1A): a dona edita tudo; a gerência consulta e lança folgas de qualquer
  profissional; a profissional consulta os serviços dela e a própria jornada, edita o próprio
  perfil público e cuida das próprias folgas; o suporte com acesso só consulta. A tela esconde
  o que o papel não permite, e o banco recusa mesmo assim. Salão suspenso edita e nada
  aparece para a cliente; salão encerrado só lê.
- O menu do salão fica desligado (`SALON_SETTINGS_ENABLED`) até o roteiro com as donas do
  beta.

### 3.3 Marcar para a cliente e ficha da cliente (spec 008)

Com a spec 008, a agenda da Horélia vira a única do salão: a recepção marca para quem liga,
manda WhatsApp ou chega no balcão, e o salão ganha a ficha das clientes. Contratos em
`specs/008-negocios-agendar-e-clientes/contracts/`.

| Tela | Rota (`/e/:establishmentId/...`) | O que faz |
|---|---|---|
| Marcar (NGW-20 a 23) | `book?client=&date=&staff=` | cliente (achar a ficha ou criar uma sem conta), serviços e profissional, dia e horário ou encaixe, revisão |
| Clientes (NGW-24) | `clients?q=` | lista das fichas com e sem conta, busca sem acento por nome ou celular |
| Ficha (NGW-25, 27) | `clients/:clientId` | dados, números, histórico, observação, corrigir, juntar e apagar dados |
| Remarcar (NGW-26) | `appointments/:appointmentId/reschedule` | trocar dia, hora e profissional de cada serviço; os serviços ficam |

- **Duas features novas** no Negócios, `clients` e `salon_booking`, no MVVM da seção 4.2, sem
  pacote compartilhado; a `agenda` ganha o botão "Marcar", as marcas "Pelo salão" e "Encaixe" e
  o "Remarcar" no detalhe. As telas entram na casca do salão da seção 3.2.
- **Livres iguais aos do app.** Marcar num horário livre usa o mesmo cálculo da spec 005.
  **Encaixe** é marcar fora das regras públicas (fora do passo, em cima da hora, além do
  horizonte e, com uma confirmação, fora da jornada), nunca por cima de outro compromisso: a
  exclusão de `agenda_blocks` continua a única juíza (seção 7.1).
- **Remarcar pelo salão** num só lugar (`reschedule_appointment_by_establishment`), com um
  registro no histórico e um aviso à cliente com conta.
- **Quem faz não recebe** aviso do que fez: a equipe vê na agenda ao vivo, e o salão não recebe
  e-mail do que ele mesmo marcou ou remarcou (seção 8.1).
- **Nada revela conta.** O Negócios só acha as fichas que o salão já tem; uma pessoa nova entra
  sempre como ficha sem conta. A ficha sem conta só passa para a conta com o aceite da cliente
  no app (tela CLI-47).
- **Papéis** decididos no banco (seção 5): a profissional vê só as fichas das clientes dela; a
  tela esconde o que o papel não permite, e o banco recusa mesmo assim.

---

### 3.4 Acesso, primeiros passos e publicação (spec 010)

A spec 010 abre o Negócios a salões de verdade. O que muda na arquitetura (detalhes no
`specs/010-negocios-acesso-e-publicacao/plan.md`):

- **Segundo fator** (ADR-0038): TOTP do Supabase Auth para dona, gerência e admin,
  conferido pelo banco no `aal2` do token e na idade da entrada `totp` do `amr` (30 dias),
  com 10 códigos de recuperação próprios e a trava de 5 erros por 15 minutos na function
  `second-step`. "Navegador novo" é sessão nova, que nasce `aal1` (provado na T006).
- **Computador do salão** (ADR-0038, P2-A): a sessão fica no `sessionStorage` da aba e o
  banco limita a 8 horas (`private.shared_device_sessions`). "Sair de todos os lugares" é
  `signOut(scope: global)`.
- **Verificação de entrada** (ADR-0039): Turnstile pelo CAPTCHA do Supabase Auth, no pedido
  do código dos três clientes (Negócios, app da cliente e ferramenta do admin). A página
  `turnstile.html` é publicada com o Negócios. Pela prova, só o pedido do código passa pelo
  CAPTCHA; conferir o código e renovar a sessão, não.
- **Site** (`apps/negocios/web`): `_headers` com a CSP do contrato
  (`contracts/web-e-avisos.md`), conferida por `tools/quality/check_negocios_csp.sh`;
  `flutter_bootstrap.js` próprio, que registra o `push-sw.js` e não o service worker do
  Flutter (ADR-0040); `push-sw.js`, `offline.html`, `turnstile.html` e o `manifest.json` com
  `id`, `start_url` e `scope`.
- **Versão nova** (ADR-0040): `NEGOCIOS_BUILD` no build, `version.json` conferido a cada 5
  minutos e ao voltar para a aba, `min_build` no banco para a versão que não funciona mais.
- **Avisos no navegador:** seção 8.7.

## 4. App Flutter

### 4.1 Workspace

```
apps/cliente   ─┐                 ┌─▶ packages/horelia_auth ─▶ packages/horelia_data ─▶ packages/horelia_core
apps/negocios  ─┴─ dependem de ───┼─▶ packages/horelia_data
                                  ├─▶ packages/horelia_core
                                  └─▶ packages/horelia_ui
tools/catalog_import   (também no workspace; usa só o pacote `supabase`, sem os pacotes da Horélia)
```

O painel admin ainda não existe; quando vier, entra no mesmo workspace.

- `horelia_core` (Dart puro): `Result<T>`, `AppFailure`, `Money`, `Clock`,
  `EstablishmentTimeZone` e `ZonedDateTime` (UTC + fuso IANA do estabelecimento,
  ADR-0016), validadores (nome completo, celular, e-mail, CPF e CNPJ alfanumérico).
  Depois: `Env`, `Logger` e as interfaces de analytics e crash, quando os apps usarem.
- `horelia_ui`: tokens, `HoreliaTheme`, componentes `H*`, ícones, animações, catálogo
  no Widgetbook, golden tests. Não depende de outro pacote da Horélia.
- `horelia_data` (ADR-0019): `SupabaseConfig` por ambiente (recusa chave secreta),
  `HoreliaSupabase.initialize` com PKCE e a sessão em armazenamento seguro
  (`SecureValueStore`), e `mapSupabaseError`/`guardSupabase`, que traduzem todo erro do
  Supabase para `AppFailure`. Regra recusada numa RPC: `RAISE EXCEPTION '<codigo>'` vira
  `ConflictFailure(code)`. E os sinais ao vivo, `HoreliaRealtime` (abaixo).
- `horelia_auth` (spec 003, T117): a conta e a sessão, que saíram de
  `apps/cliente/lib/features/auth` pela regra de extração quando o Negócios virou o
  segundo usuário. Depende de `horelia_core` e `horelia_data`.

**`horelia_auth`: o que fica no pacote e o que fica em cada app**

| Onde | O quê |
|---|---|
| `horelia_auth`, domínio (Dart puro) | `AuthRepository` (sessão, código por e-mail, convidada, sair, sessão encerrada pelo servidor, último método), `ProfileRepository` (nome e celular do cadastro), `AuthSession` (`none`, `guest`, `needsProfile`, `signedIn`), `SignInMethod`, `SignInOutcome`, `ClientProfile`, `EmailCodePolicy` (60 s entre códigos, 6 dígitos) |
| `horelia_auth`, dados | `SupabaseAuthService` (Supabase Auth: código, `signInWithIdToken`, sair neste aparelho), `ProfileService` (a linha da própria conta em `profiles` e as RPCs da conta), `ProfileRowMapper`, `SupabaseAuthRepository`, `SupabaseProfileRepository` e `DeviceEntryStore` (as marcas do aparelho, seção 4.4) |
| `apps/cliente` | as telas de entrar, código e cadastro (`features/auth/ui`, só a camada `ui`); a conta em Perfil (`AccountRepository` em `features/profile`: Meus dados, resumo e exclusão, cópia dos dados); o aviso de sessão encerrada (`SessionNoticeViewModel`); o registro das três peças em `app/di/account_backend.dart`, com as buscas recentes do Descobrir em `personalDataKeys`, apagadas quando a sessão acaba |
| `apps/negocios` | as telas de entrar e código (`features/access`); a sessão para o roteador (`SessionListenable`, que deixa entrar também com o cadastro de cliente incompleto: o Negócios não pede nome nem celular); o registro em `app/di/injector.dart`, sem `ProfileRepository` e sem chaves extras no aparelho |

- Os dois apps chamam `DeviceEntryStore.prepareFirstOpening()` antes do Supabase.
- **Google e Apple** (decisão da 6.3 de `../product/decisions.md`): as janelas nativas
  (`google_sign_in`, `sign_in_with_apple`, `crypto`) vão ficar no app da cliente, atrás
  de uma interface do `horelia_auth` que devolve o `idToken` e o nonce; o pacote e o
  Negócios não carregam os plugins. Hoje essa interface **ainda não existe**:
  `signInWithGoogle` e `signInWithApple` devolvem `provider_unavailable`, e o pacote só
  tem a ponta do Supabase pronta (`SupabaseAuthService.signInWithIdToken`). A interface
  nasce com a fase Google da spec 003 (T079 a T084).

**`HoreliaRealtime`: os sinais ao vivo** (ADR-0029, `horelia_data/lib/src/realtime/`)

- `HoreliaRealtime.watch(tópico)` devolve `Stream<void>`. O banco manda só um sinal
  ("algo mudou neste tópico"); o app ignora o conteúdo de propósito e busca de novo pela
  função de leitura, que aplica as regras de acesso.
- Tópicos, todos privados (`RealtimeChannelConfig(private: true)`): `client:<profile_id>`,
  `agenda:<establishment_id>` e `agenda:<establishment_id>:<staff_member_id>`. Quem pode
  ouvir cada um é decidido no banco (seção 8.3). O app escuta todo evento do tópico
  (`onBroadcast(event: '*')`).
- O sinal leva só ids e dias: `appointment_id` ou `entry_id` no tópico da cliente, nada
  em `notifications_changed`, e `dates` e `staff_member_ids` em `agenda_changed`. Nunca
  nome, serviço, recado nem motivo.
- **300 ms:** sinais que chegam juntos viram um só. O primeiro sinal abre a janela, e o
  aviso sai quando ela fecha.
- **Um canal por tópico:** todas as escutas do mesmo tópico dividem um só canal, que sai
  do tópico quando a última escuta acaba. O servidor guarda uma entrada por tópico em cada
  conexão e fecha a mais antiga; com um canal por escuta (Início e a tela por cima dela
  ouvem `client:<id>`), um derrubava o outro sem parar.
- **Reconexão:** em erro ou demora no `subscribe`, o cliente
  do Supabase tenta de novo sozinho. Canal fechado pelo servidor é aberto de novo pelo
  `HoreliaRealtime`, com espera que dobra a partir de 1 s, até 30 s. Ao entrar de novo
  no tópico ele emite um sinal, porque algo pode ter mudado enquanto caiu; a primeira
  entrada não, porque a tela acabou de buscar.
- **Token:** a cada renovação da sessão (`tokenRefreshed`), o token novo vai para o
  canal (`realtime.setAuth`), e o tópico privado continua autorizado.
- Cancelar a escuta sai do tópico e remove o canal.
- O acesso ao Realtime passa por `RealtimeTransport`; o real é
  `SupabaseRealtimeTransport` e os testes usam um canal falso.
- O que cada app faz com o sinal está na seção 4.5.

### 4.2 Camadas por feature (MVVM, ADR-0024)

```mermaid
flowchart LR
  subgraph ui
    V[View / widgets] --> VM[ViewModel = Cubit]
  end
  subgraph domain
    UC[Use case, opcional] --> RI[Repository interface]
    E[Entities]
  end
  subgraph data
    RImpl[Repository] --> SV[Service]
    RImpl --> DTO[Model freezed + mapper]
  end
  VM --> RI
  VM -.regra ou reuso.-> UC
  RImpl -.implementa.-> RI
  SV --> SB[(Supabase / APIs)]
```

O ViewModel chama o repositório direto; o use case só entra quando há regra de negócio,
combinação de repositórios ou lógica reaproveitada.

### 4.3 Flavors e ambientes

| Flavor | Backend | Bundle ID | Uso |
|---|---|---|---|
| `dev` | projeto na nuvem (até o beta) ou Supabase local | `br.com.horelia.cliente.dev` | desenvolvimento |
| `stg` | staging | `br.com.horelia.cliente.stg` | QA, beta interno |
| `prod` | produção | `br.com.horelia.cliente` | lojas |

Mesmo esquema para `negocios`, que no beta também gera a versão web (ADR-0013). Configuração em `apps/<app>/config/<env>.json`
(só a versão `*.example.json` vai para o git), lida por `--dart-define-from-file`.

### 4.4 Inicialização

1. `main_<flavor>.dart` → `bootstrap(Env)`.
2. Sentry, PostHog, Firebase (push), Supabase, DI (`get_it`), localização.
3. Checagem de versão mínima (`app_config`): abaixo do mínimo, tela de atualização obrigatória.
4. Sessão restaurada do `flutter_secure_storage`; sem sessão, modo convidada.
5. `go_router` com redirecionamentos: rotas que exigem conta mandam para o login e
   voltam ao ponto de origem depois.

Hoje (blocos 7 e 10, ADR-0020 e ADR-0023): Sentry (se houver chave), Supabase, PostHog (se houver chave), get_it e o app; a splash (CLI-01) fica pelo menos
1,5 s e vai para o Início. O Firebase (só o push) entra com a spec 006, ligado pelo Dart
com os quatro valores `FIREBASE_*` do `config/<flavor>.json` (vazio desliga, ADR-0033); o
passo 3, com a spec de onboarding. O iPhone ainda roda sem esquema por ambiente.

Sessão (spec 003, research R15 e R16):

- Antes do Supabase, o app lê as marcas do aparelho (`shared_preferences`). Na primeira
  abertura depois de instalar, ele apaga o armazenamento seguro, porque o Keychain do
  iPhone sobrevive à desinstalação.
- O Supabase restaura a sessão do armazenamento seguro, sem ler sessão de link
  (`detectSessionInUri` desligado). Com a marca "cadastro completo" daquela conta, o
  app abre no Início com conta, também sem internet; sem a marca, lê o perfil e abre o
  cadastro se ele estiver incompleto. Erro de rede nunca encerra a sessão.
- Sessão encerrada pelo servidor (renovação recusada, conta excluída ou
  `account_deleted` em qualquer chamada): o app sai neste aparelho, limpa a conta,
  segue como convidada e a casca mostra uma vez "A sua sessão terminou. Entre de novo
  para continuar." (`SessionNoticeViewModel`).
- Conta, perfil e exclusão usam os repositórios reais em todos os builds. Os dados de
  demonstração dos salões seguem a sessão real por uma ponte
  (`app/demo/demo_session_bridge.dart`) até as specs 004 e 005.

### 4.5 Features do app Cliente (MVP)

Como está em `apps/cliente/lib/features` hoje (01/12/2026):

| Feature | Conteúdo |
|---|---|
| `splash` | splash animada e o destino da abertura (`GetStartDestination`: Início, entrar ou cadastro) |
| `permissions` | o pedido de permissão (localização, notificações) |
| `auth` | só telas: entrar (Google, Apple só no iPhone, código por e-mail, convidada, "Último acesso"), código e cadastro. Os botões do Google e da Apple já aparecem, mas respondem `provider_unavailable` até as fases P2 e P3. Domínio e dados ficam no `horelia_auth` (4.1) |
| `home` | saudação, busca, nichos, próximos agendamentos e o contador de avisos |
| `discover` | busca por serviço, local e disponibilidade; filtros; lista (o mapa espera as chaves do Google Maps) |
| `establishment` | perfil público, serviço, profissional, foto do portfólio |
| `booking` | serviço(s) → profissional ou "sem preferência" → data → horário → revisão + política → confirmação; lista de espera |
| `appointments` | próximos e anteriores, detalhe, remarcar, cancelar, confirmar presença, antecedência do lembrete, pôr no calendário do aparelho, avaliar |
| `notifications` | central de avisos, preferências, antecedência do lembrete, oferta da lista de espera |
| `favorites` | estabelecimentos favoritos |
| `profile` | Meus dados, privacidade, cópia dos dados e exclusão de conta (`AccountRepository`) |

Ainda fora: pagamento no app (ADR-0010), perfil de beleza (P1), "estou chegando" e
favoritar profissionais e serviços.

**Ao vivo no app da cliente.** `HoreliaRealtime` é registrado uma vez
(`appointments_di.dart`) e entra nos repositórios como `signals`:

- `SupabaseAppointmentsRepository.watchChanges()` junta três fontes: o tópico
  `client:<profile_id>` da conta, a volta ao primeiro plano (`appResumes()`) e o que o
  próprio repositório acabou de mudar. Escutam o Início (próximos), Agendamentos e o
  detalhe do agendamento, que buscam de novo a cada sinal.
- `SupabaseNotificationsRepository.watchUnreadCount()` usa as mesmas fontes (o tópico,
  a volta e o que ela leu) e busca de novo o contador do Início e da central de avisos.
- Convidada não tem conta: só a volta ao primeiro plano e as mudanças locais valem.

**Ao vivo no Negócios.** `RealtimeAgendaSignals` embrulha `HoreliaRealtime`
(`features/agenda/data/services/agenda_signals.dart`):

- A agenda escuta `agenda:<salão>` quando a pessoa vê a equipe toda (dona e gerência) e
  `agenda:<salão>:<profissional>` quando vê uma profissional só. Troca de tópico quando a
  escolha muda.
- Cada sinal, e a volta ao primeiro plano, marcam uma nova busca 300 ms depois, mantendo
  a agenda na tela.
- O detalhe do horário escuta `agenda:<salão>` e lê o agendamento de novo a cada sinal.
  A profissional não pode ouvir esse tópico (o banco recusa): para ela o detalhe só
  atualiza ao abrir e depois de uma ação.

---

## 5. Multi-tenancy e autorização

**Modelo:** banco único, `establishment_id` em toda tabela de negócio, RLS (ADR-0005,
aceito com a spec 001). Tabelas, políticas e funções de tenancy em
`specs/001-tenancy/` (data-model e contracts).

**Papéis de estabelecimento** (`membership_role`): `owner` (dona), `manager` (gerência
e recepção, um papel só) e `professional`. Uma pessoa tem um papel por estabelecimento e
pode estar em vários. Sempre há pelo menos uma dona ativa (trigger `last_owner`).

```sql
-- quem pertence a qual estabelecimento e com qual papel
create table public.memberships (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  profile_id uuid not null references public.profiles (id),
  role public.membership_role not null,  -- owner | manager | professional
  status public.membership_status not null default 'active',  -- active | inactive
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (establishment_id, profile_id)
);

-- helpers no schema private (fora da API), usados pelas políticas
create function private.establishment_ids_for(p_roles public.membership_role[])
returns setof uuid
language sql stable security definer set search_path = ''
as $$
  select m.establishment_id from public.memberships m
  where m.profile_id = (select auth.uid())
    and m.status = 'active'
    and m.role = any (p_roles);
$$;

-- forma em conjunto, resolvida uma vez por consulta
create policy establishments_select_team on public.establishments
  for select to authenticated
  using (id in (select private.establishment_ids_for('{owner,manager,professional}')));
```

Os outros helpers: `private.has_role(establishment_id, roles[])`,
`private.is_platform_admin()`, `private.is_platform_support()` e
`private.has_support_access(establishment_id)`. O papel é lido da tabela a cada
consulta, nunca do token: desativar um vínculo vale na consulta seguinte.

**Plataforma:** `admin` e `support` ficam em `platform_roles`, nunca em `memberships`. O
suporte só lê um estabelecimento por um acesso aberto com motivo e prazo de até 60
minutos (`support_access_grants`), que a dona vê no histórico. O primeiro admin é
definido pelo dono da Horélia com `private.bootstrap_platform_admin(email)`, fora do
app (`supabase/README.md`).

**Leitura pública** (cliente e visitante): nenhuma política pública nas tabelas. Os
dois leem por `list_public_establishments()` (aprovados e listados) e
`get_public_establishment(slug)` (aprovado, listado ou não), que devolvem só as colunas
públicas. No atendimento em domicílio, só bairro, cidade e um ponto arredondado a duas
casas; o endereço completo chega à cliente depois de agendar (spec de agenda).
Documento e contatos internos ficam em `establishments_private`, que só a dona lê; admin
e suporte leem por `read_establishment_private`, que registra a leitura (ADR-0025).

**Escrita crítica** só por RPC `security definer` que valida o chamador e o papel
naquele estabelecimento. Tenancy (spec 001): criar estabelecimento, toda mudança de
situação, convites, vínculos, papéis da plataforma e acessos do suporte. Nenhum `insert`
nem `delete` direto nas tabelas de tenancy; a dona edita os dados comuns do salão e o
próprio documento direto, só nas colunas liberadas, com validação por trigger.

**Agenda (spec 005):** nenhuma tabela da agenda aceita `insert`, `update` ou `delete`
pela API; tudo passa pelas funções abaixo (`contracts/` da spec 005). O cálculo e as
regras ficam em `private.*_at(..., p_now)`, e cada função pública só repassa `now()`, para
os testes fixarem o relógio. Recusa de regra: `RAISE EXCEPTION '<codigo>'`, que o app
recebe como `ConflictFailure(code)` (ADR-0019); `forbidden` e `not_found` são os mesmos de
toda a API, e um id de outro salão responde `not_found`, para não dar para sondar ids.

| Quem chama | Funções |
|---|---|
| visitante e cliente (`anon`, `authenticated`) | `get_availability_month`, `get_available_slots`, `get_nearest_slots` (horários livres; não dizem quem marcou nem por quê) e as leituras públicas da 004 recriadas com o próximo horário (`get_public_place`, `search_public_places`, `suggest_public_search`) |
| cliente com conta | `book_appointment`, `list_my_appointments`, `get_my_appointment`, `cancel_appointment`, `get_reschedule_month`, `get_reschedule_slots`, `reschedule_appointment`, `confirm_attendance`, `set_appointment_reminder`, `get_notification_preferences`, `save_notification_preferences`, `get_notification_channels`, `list_my_notifications`, `count_my_unread_notifications`, `mark_notification_read`, `mark_all_notifications_read`, `join_waitlist`, `leave_waitlist`, `get_waitlist_offer` |
| pessoa do salão (Negócios) | `list_my_establishments`, `get_salon_agenda`, `get_salon_appointment`, `block_agenda_time`, `release_agenda_block`, `cancel_appointment_by_establishment`, `close_appointment`, `get_attendance_metrics`; `update_booking_rules` (a dona, e o admin no beta, P3) |
| pessoa do salão, catálogo (spec 009) | leituras `get_salon_services`, `get_salon_team`, `get_salon_schedule`, `get_salon_identity`, `get_booking_rules`, `preview_salon_change`, `suggest_accent_color`; ações `update_business_hours`, `set_service_staff`, `reorder_staff_members`, `add_me_as_staff_member`, `erase_staff_member_data`, `list_flagged_appointments`, `keep_flagged_appointment`; e as gravações da 004 (`save_service`, `save_staff_member`, `set_work_schedule`, `create_time_off`, `add_photo` e as demais). Sem vínculo, `not_found`; suporte e salão encerrado só leem |
| pessoa do salão, marcar e fichas (spec 008) | fichas `list_salon_clients`, `get_salon_client`, `create_salon_client`, `update_salon_client`, `save_client_note`, `erase_salon_client`, `request_client_merge`; agenda `book_appointment_by_establishment`, `fit_in_appointment`, `get_salon_reschedule_month`, `get_salon_reschedule_slots`, `reschedule_appointment_by_establishment`; `get_salon_agenda` e `get_salon_appointment` recriadas com chaves novas |
| cliente com conta (spec 008) | `get_merge_request`, `answer_merge_request` (o pedido de junção, CLI-47) |
| admin (ferramenta de catálogo) | `admin_import_salon_catalog` (spec 009, com a trava), `admin_get_import_state` |
| `service_role` (Edge Function) | `claim_notification_deliveries`, `finish_notification_delivery` |
| o dono, no SQL Editor | `private.set_notification_channel`, `private.attendance_metrics_all`, `private.agenda_consistency_report` (sem GRANT para a API) |

Cada função do salão lê o papel da pessoa **naquele salão** num único lugar
(`private.require_salon_member`).

**A porta do salão** (spec 010, ADR-0038). `private.require_salon_member` (funções) e
`private.establishment_ids_for` e `has_role` (políticas) passam a conferir, nesta ordem: a
sessão do token ainda existe em `auth.sessions` (senão `session_ended`); se for de
computador do salão, não passou de 8 horas; o painel não é mais velho que
`private.app_compatibility.min_build` (cabeçalho `x-horelia-build`, senão
`client_outdated`); e o segundo passo, para dona e gerência (`aal2` e o `totp` do `amr` com
menos de 30 dias). Salão suspenso ou encerrado segue as regras da spec. As leituras da
cliente não passam pela porta: no app da cliente, "Sair de todos os lugares" vale quando o
token vence (até 1 hora); essa diferença com o FR-029 espera a resposta do dono (T008 da
spec 010). "A profissional do
horário" é quem atende pelo menos um dos serviços do agendamento (P10): ela cancela,
conclui e marca falta do agendamento inteiro, e o histórico mostra quem fez.

**Matriz resumida (MVP)**

| Recurso | Cliente | Profissional | Gerência e recepção | Dona | Admin |
|---|---|---|---|---|---|
| Perfil público do estabelecimento | ler | ler | ler | editar | ler; aprova, devolve e suspende |
| Serviços e preços | ler | ler | ler | editar | ler |
| Agenda própria | n/a | ler, bloquear, cancelar, concluir e faltou nos horários dela; marcar, encaixar e remarcar na própria agenda (spec 008) | ler, bloquear, cancelar, concluir, faltou; marcar, encaixar e remarcar (spec 008) | tudo | só as regras (P3); leitura auditada depois |
| Agenda das colegas | n/a | não | ler, bloquear, cancelar, concluir, faltou; marcar, encaixar e remarcar (spec 008) | tudo | idem |
| Corrigir concluído ↔ faltou (até 7 dias) | n/a | não | sim | sim | não |
| Ficha da cliente (spec 008) | a própria conta; aceita ou recusa juntar a ficha sem conta | as fichas das clientes que ela atendeu ou vai atender, com o histórico dos atendimentos dela; lê e edita a observação | todas: ler, criar sem conta, corrigir nome e celular da ficha sem conta, observação, pedir a junção | tudo, e apagar os dados da cliente | não |
| Faturamento | n/a | o próprio e a comissão | caixa do dia | tudo | agregados |
| Configurações e políticas | n/a | não | não | editar (regras da agenda por `update_booking_rules`) | ler; muda as regras da agenda a pedido do salão no beta (P3) |

---

## 6. Modelo de dados (núcleo do MVP)

```mermaid
erDiagram
  profiles ||--o{ memberships : "pertence"
  establishments ||--o{ memberships : "tem"
  organizations ||--|{ establishments : "agrupa"
  establishments ||--|| establishments_private : "documento e contatos"
  establishments ||--o{ invitations : "convida"
  establishments ||--o{ support_access_grants : "acesso do suporte"
  profiles ||--o{ platform_roles : "admin, suporte"
  establishments ||--|| establishment_booking_rules : "regras da agenda"
  establishments ||--o{ establishment_niches : "ordem das categorias"
  niches ||--o{ service_types : "agrupa"
  establishments ||--o{ services : "oferece"
  service_types ||--o{ services : "classifica"
  services ||--o{ service_variants : "variações"
  services ||--o{ service_addons : "adicionais"
  establishments ||--o{ staff_members : "equipe"
  profiles |o--o{ staff_members : "login opcional"
  staff_members ||--o{ staff_services : "realiza"
  services ||--o{ staff_services : "por profissional"
  staff_members ||--o{ work_schedules : "jornada"
  staff_members ||--o{ staff_time_off : "ausências"
  establishments ||--o{ business_hours : "horário"
  establishments ||--o{ establishment_closures : "fechamentos"
  holidays ||--o{ establishment_holiday_openings : "abre no feriado"
  establishments ||--o{ catalog_photos : "fotos"
  catalog_photos ||--o| photo_authorizations : "declaração"
  establishments ||--o{ catalog_imports : "importações"
  establishments ||--o{ clients : "fichas"
  profiles |o--o{ clients : "conta opcional"
  clients ||--o| client_notes : "observação (spec 008)"
  clients ||--o{ client_merge_requests : "pedido de junção (spec 008)"
  establishments ||--o{ appointments : "recebe"
  clients ||--o{ appointments : "agenda"
  appointments ||--|{ appointment_items : "serviços em sequência"
  appointment_items ||--o{ agenda_blocks : "atendimento e limpeza"
  staff_members ||--o{ agenda_blocks : "agenda"
  staff_time_off ||--o| agenda_blocks : "espelho da ausência"
  appointments ||--o{ audit_log : "histórico"
  appointments ||--o{ payments : "sinal / restante"
  appointments ||--o| reviews : "avaliação"
  reviews ||--o{ review_photos : "até 3 fotos"
  reviews ||--o| review_photo_authorizations : "declaração"
  reviews ||--o| review_replies : "resposta do salão"
  reviews |o--o{ review_reports : "pedidos de análise"
  establishments ||--o| establishment_ratings : "nota"
  profiles ||--o{ favorites : "favorita"
  establishments ||--o{ favorites : "favoritado"
  profiles ||--o| store_review_prompts : "quadro da loja"
  establishments ||--o{ waitlist_entries : "lista de espera"
  profiles ||--o{ waitlist_entries : "cliente"
  profiles ||--o| profile_notification_preferences : "antecedência do lembrete"
  establishments ||--o{ notifications : "avisos"
  notifications ||--o{ notification_deliveries : "envios por canal"
  establishments ||--o{ subscriptions : "plano Horélia"
  plans ||--o{ subscriptions : "define"
```

**Tabelas e colunas principais**

| Tabela | Colunas-chave | Observação |
|---|---|---|
| `profiles` | `id` (= `auth.users.id` enquanto a conta existe, sem FK desde a spec 003), `full_name`, `phone_e164`, `terms_version`, `terms_accepted_at`, `privacy_version`, `privacy_accepted_at`, `deleted_at` | conta global, criada por trigger com a conta (spec 001); na exclusão, um trigger em `auth.users` anonimiza o perfil e preenche `deleted_at` (spec 003, ADR-0027). Tabelas da conta no `private`, sem acesso pela API: `legal_document_versions`, `data_copy_requests`, `account_deletions`, `deleted_account_access_logs` e, na fase Apple, `apple_credentials`; `cpf_hash`, `birth_date`, `avatar_path` e `attendance_score` entram com as specs que os usam |
| `platform_roles` | `profile_id`, `role` (admin, support), `granted_by`, `revoked_at` | papéis da Horélia, à parte dos vínculos |
| `organizations` | `name`, `owner_profile_id` | agrupa unidades (multiunidade: schema no MVP, telas depois) |
| `establishments` | `slug`, `name`, `kind` (salon, solo, studio, clinic, home_service), `status` (draft, pending_review, approved, suspended, closed), `listed`, `timezone`, endereço, `latitude`, `longitude`, `location geography(Point)` (gerada do ponto público; índice GIST), `whatsapp_e164`, `accent_color` (AA, 4,5:1, contra o off-white `#F8F5F2`), `tagline` (frase do salão), `logo_path` e `cover_path` (mantidos por trigger a partir de `catalog_photos`, spec 004), `description`, `instagram_handle`, `amenities`, `payment_methods`, `goes_to_client` ("vai até a cliente"), `initials` | tenant; visitante lê só pelas funções de leitura pública |
| `establishments_private` | `document_type` (cpf, cnpj), `document_number`, `contact_email`, `contact_phone_e164` | 1 para 1; só a dona lê; admin e suporte por função que registra a leitura |
| `memberships` | `profile_id`, `role` (owner, manager, professional), `status` (active, inactive) | um papel por pessoa por estabelecimento |
| `invitations` | `role`, `email` ou `token_hash`, `status`, `expires_at` (7 dias), `accepted_by` | por e-mail (vale na hora) ou por link de uso único (a dona confirma) |
| `support_access_grants` | `support_profile_id`, `reason`, `starts_at`, `expires_at` (até 60 min), `ended_at` | acesso de leitura do suporte |
| `establishment_booking_rules` | `establishment_id` (PK), `min_advance_minutes` (30), `horizon_days` (60), `slot_step_minutes` (30), `free_cancel_hours` (24), `late_tolerance_minutes` (15), `max_future_bookings_per_client` (3), `no_preference_enabled` (sim) | EST-06 (spec 005, padrões da Q8 entre parênteses); nasce por trigger com o salão; muda só por `update_booking_rules`, com histórico; vale para os agendamentos novos. `accept_marketplace_clients` e o bloqueio por faltas ficam para depois |
| `business_hours` | `weekday` (1 a 7, ISO), `starts_at`, `ends_at` (`time` local, até 24:00), sem sobreposição (exclusão) | dia sem faixa = fechado (spec 004) |
| `holidays`, `establishment_holiday_openings` | `holiday_date`, `name`, `active`; o salão que abre no feriado | feriados da lei e a Sexta-feira Santa, 2026 a 2030 (spec 004, P4) |
| `establishment_closures` | `starts_on`, `ends_on` (dias locais), `note` interna, `deleted_at` | recesso, feriado municipal |
| `niches`, `service_types` | `code`, `name`, `position`, `active`; nos tipos, `synonyms`, `is_other`, `search_text` | taxonomia da Horélia, 15 nichos; só o admin muda |
| `establishment_niches` | `niche_id`, `position` | só a ordem das categorias do salão (Q2a); os nichos saem dos serviços visíveis |
| `cities` | `name`, `state`, `center geography(Point)`, `is_default` | cidade de referência da busca (Q10a) |
| `services` | `niche_id` e `service_type_id` (chave composta com o tipo), `name`, `description`, `preparation_note`, `price_mode` (fixed, from, on_evaluation), `price_cents` e `duration_minutes` (nulos com opções), `options_title`, `buffer_after_minutes`, `maintenance_cycle_days`, `status` (active, paused, deleted), `position`, `taken_down_at`, `import_key` | CAT-02; `processing_gap`, `requires_approval`, `deposit_rule` e os cuidados ficam para as specs que os usam |
| `service_variants`, `service_addons` | `name`, `duration_minutes`, `price_cents`, `position`, `deleted_at` (exclusão lógica: a agenda aponta para elas) | opções obrigatórias e adicionais |
| `staff_members` | `display_name`, `profile_id` (nulo se sem login; uma conta por registro e por salão), `role_short`, `role_long`, `bio`, `active` (conta para o limite do plano), `position`; `data_erased_at` (spec 009: a dona apagou os dados de quem saiu, sem volta e fora das leituras públicas) | o dono da agenda unificada é `coalesce(profile_id, id)`, decidido pela spec 005 (ADR-0006) |
| `staff_services` | profissional × serviço | sem preço nem duração por profissional no MVP (spec 004, Q3) |
| `work_schedules` | `weekday`, `starts_at`, `ends_at`, sempre dentro do horário do salão (checagem adiada) | sem escala A e B no MVP (Q6a); nasce igual ao horário do salão |
| `staff_time_off` | `kind` (day_off, vacation, block, other), `starts_at`, `ends_at` (UTC), `all_day`, `reason` interno, `deleted_at` | duas vivas nunca se cruzam; a spec 005 as espelha na agenda |
| `catalog_photos` | `kind` (logo, cover, gallery, service, staff, portfolio), `path`, `width`, `height`, `byte_size`, `source_hash`, `description`, `title`, `tag`, `position`, `taken_down_at`, `deleted_at` | ADR-0028; limites iguais em todos os planos |
| `photo_authorizations` | `photo_id`, `declared_by`, `recorded_by`, `source` (app, import), `statement_version` | declaração de autorização, nunca pública |
| `catalog_imports` | `imported_by`, `file_name`, `document_hash`, `summary` | importações do beta (spec 004, US-025). A partir da spec 009, primeira carga e recarga combinada: o gatilho `before insert` recusa salão editado sem a confirmação (`salon_edited_since_import`) e põe no resumo `time_off_released`, `blocks_released` e, quando houve, `replaced_salon_edits` e `salon_edited_at` |
| `private.salon_catalog_edits` (spec 009) | `establishment_id` (PK), `last_edited_at`, `last_edited_by` | marca de edição pelo salão, escrita por gatilho nas tabelas do catálogo só quando quem grava tem vínculo ativo e não está na importação; guarda quando e quem, não o que mudou; RLS ligada sem política nem GRANT |
| `appointment_flag_reviews` (spec 009) | `establishment_id`, `appointment_id` (PK), `flags`, `kept_by`, `kept_at` | a dona escolheu "Manter" um horário da lista "Para decidir"; marca diferente faz o horário voltar à lista; RLS ligada sem GRANT, só por `list_flagged_appointments` e `keep_flagged_appointment` |
| `clients` | `profile_id` (nulo na ficha sem conta, desde a spec 008), `first_booked_at` ("desde quando é cliente"); na ficha sem conta, `full_name`, `phone_e164`, `created_by`, `erased_at`/`erased_by` e `merged_into_client_id` (spec 008); única por salão e conta, e sem conta única por salão e celular | ficha no salão (Q7). Com conta: nasce no primeiro `book_appointment`, sem nome nem celular, e o salão lê os da conta. Sem conta (spec 008): criada pelo salão com nome e celular, nunca ligada a uma conta pelo celular; só passa para a conta com o aceite da cliente, que move os agendamentos para a ficha da conta e marca `merged_into_client_id`. `profile_id` nunca muda depois de criado. Conta excluída: a ficha fica, ligada ao perfil anônimo. Etiquetas ficam para depois |
| `client_notes` (spec 008) | `client_id` (PK), `establishment_id`, `body` (até 500), `updated_by` | a observação privada do salão, uma por ficha; conflito por `updated_at`; histórico sem o texto; RLS ligada sem política nem GRANT, só por função; entra na cópia dos dados da cliente e é apagada na exclusão da conta |
| `client_merge_requests` (spec 008) | `unlinked_client_id`, `linked_client_id`, `profile_id`, `status` (pending, accepted, declined, cancelled), `requested_by`, `requested_at`, `expires_at` (7 dias), `responded_at` | o pedido para juntar a ficha sem conta à ficha da conta; um aberto por ficha; "vencido" é calculado; novo pedido do mesmo par só 30 dias depois; RLS ligada sem política nem GRANT |
| `appointments` | `client_id`, `client_profile_id`, `status`, `source` (só `app` no MVP), `starts_at`, `ends_at`, `total_cents`, `note` (recado da cliente, até 300), `cancel_notice_hours` e `late_tolerance_minutes` (as regras do momento, congeladas), `reminder_lead`, `attendance_confirmed_at`, `late_reschedule_used`, `rescheduled_late_at`, `cancelled_late`, `cancellation_reason`, `cancelled_at`/`cancelled_by`, `closed_at`/`closed_by`, `closed_automatically`, `request_id` (único com a conta), `waitlist_entry_id`; a partir da spec 008, `client_profile_id` nulo na ficha sem conta, `source` também `establishment`, `booked_by` (quem marcou pelo salão; o pedido repetido é único por salão, `booked_by` e `request_id`), `fit_in` (encaixe) e `staff_note` (recado interno, até 300, fora do `select` da cliente) | spec 005. Nunca apagado (guarda dos atendimentos feitos); as colunas congeladas não mudam (trigger `frozen_column`). O motivo do salão ao cancelar fica só no `audit_log`. O recado pode ter dado de saúde: nunca vai para log, aviso ou sinal e é apagado na exclusão da conta. Sinal e pagamento ficam fora do MVP (ADR-0010) |
| `appointment_items` | `position` (1 a 5), `service_id`, `variant_id`, `addon_ids`, `service_name`, `variant_name`, `addon_names`, `price_mode`, `price_cents` (nulo em "sob avaliação"), `duration_minutes`, `buffer_after_minutes`, `staff_member_id`, `assigned_by_system` ("sem preferência"), `starts_at`, `ends_at` | serviços em sequência, congelados; remarcar só move os horários, todos juntos |
| `agenda_blocks` | `establishment_id`, `staff_member_id`, `agenda_owner_id` (preenchido por trigger), `period tstzrange` `[)`, `kind` (appointment, buffer, time_off, block), `active`, `appointment_id`, `appointment_item_id`, `time_off_id`, `note` (só em `block`, até 300), `created_by`, `released_at`, `released_by`, `lane` (calculada) | ADR-0006, seção 7.1. Sem `processing` no MVP |
| histórico do agendamento | no `audit_log` (ADR-0025): `appointment.created`, `appointment.status_changed`, `appointment.rescheduled`, `block.*` e `booking_rules.updated` (a spec 008 soma `appointment.booked_by_establishment`, `appointment.fit_in`, `appointment.rescheduled_by_establishment` e os `client.*` da ficha, sem o texto do recado nem da observação), com a condição de quem fez (`client`, dona, gerência, profissional, `platform_admin`, `system`) | não há tabela `appointment_events`; a condição `client` entrou na `check` do `audit_log` com a spec 005 |
| `payments` | `provider`, `provider_ref`, `method` (pix, card, on_site), `amount_cents`, `status`, `kind` (deposit, balance, refund) | |
| `payment_events` | `provider_event_id` único | idempotência de webhook |
| `favorites` (a partir da spec 007) | `profile_id`, `establishment_id` (PK composta), `created_at` | só lugares, **sem** `target_type` (favoritar profissional fica para a fatia dela, com migration própria); da conta, **sem `establishment_id` como dono**; RLS ligada **sem política nem GRANT** (tudo por função: `set_favorite`, idempotente, e as leituras); tirar é apagar (sem `deleted_at`); até 500 por conta; lugar fora do ar não apaga o favorito, só some das leituras |
| `reviews` (a partir da spec 007) | `establishment_id`, `appointment_id` (único), `author_profile_id` (anulável, nunca sai em leitura pública), `author_name` (congelado no envio, "Juliana M."), `rating` (1 a 5, só do lugar), `highlights`, `body` (até 500), `service_names`, `niche_codes`, `status` (published, replaced, cancelled_no_show, taken_down), `published_at`, `replaced_by_review_id`, `taken_down_reason`, `request_id` | uma por atendimento concluído, até o fim do 30º dia no fuso do salão (`submit_review`); uma no ar por conta e salão (avaliar uma visita nova substitui a anterior); sem edição (colunas congeladas por trigger); a autora apaga a linha (`delete_my_review`), com fotos, declaração e resposta em cascata; histórico no `audit_log` sem o texto |
| `review_photos` (spec 007) | `review_id`, `position` (1 a 3), `path` (`<uuid>.jpg` no bucket `review-media`, versão `.sm.jpg`), `width`, `height`, `byte_size`, `taken_down_at`, `taken_down_reason` | o nome do arquivo não leva conta nem salão; apagar a linha põe os dois arquivos na fila `private.review_media_purges` |
| `review_photo_authorizations` (spec 007) | `review_id` (único), `declared_by`, `statement_version`, `photo_count`, `declared_at` | a declaração "Tenho autorização…", sem `update`, como `photo_authorizations`; nunca pública |
| `establishment_ratings` (spec 007) | `establishment_id` (PK), `live_count`, `rating_sum`, `star_counts`, `highlight_counts`, `average` (gerada) | a nota, recalculada por trigger na mesma transação de cada mudança nas avaliações; fora de `establishments` para a dona não editar; pública só com 3 ou mais avaliações no ar (`private.public_rating`) |
| `review_replies` (spec 007) | `review_id` (PK), `body` (até 500), `written_by` | uma resposta por avaliação, só da dona e da gerência (`save_review_reply`, `delete_review_reply`); publicar, editar e apagar vão ao `audit_log` |
| `review_reports` (spec 007) | `review_id` (nulo se a autora apagou), `reason` (offensive, personal_data, advertising, inappropriate_photo, wrong_place, other), `note`, `requested_by`, `status` (open, upheld, dismissed), `decided_by`, `decided_at`, `decision_reason` | pedido de análise do salão, um aberto por avaliação; decidido pelo admin na ferramenta de catálogo |
| `store_review_prompts` (spec 007) | `profile_id` (PK), `last_prompted_at` | a última vez que o app pediu o quadro da loja, por conta (`claim_store_review_prompt`, no máximo a cada 3 meses; ADR-0035) |
| `private.review_media_purges` (spec 007) | `bucket`, `name`, `reason` (deleted, replaced, account_deleted, orphan, no_show_expired), `attempts`, `next_attempt_at`, `done_at` | arquivos de foto que a `account-cleanup` apaga do Storage (seção 11) |
| `waitlist_entries` | `client_profile_id`, `local_date` (o dia, no fuso do salão), `periods` (manhã, tarde, noite), `lines` (o pedido no formato de `p_lines`), `status` (active, booked, left, removed), `last_offered_at`, `last_offered_slots` | AG11, spec 005. Uma entrada ativa por cliente, salão e dia; "vencida" é calculada pelo dia. No máximo 31 entradas ativas por salão e 60 no total, por conta. Apagada 90 dias depois do dia |
| `profile_notification_preferences` | `profile_id` (PK), `reminder_lead` (padrão 24 h); a partir da spec 006, `waitlist_opening`, `push_enabled` e `email_enabled` (padrão ligadas); a partir da spec 007, `review_invitation` ("Como foi o atendimento", padrão ligada) | da conta, sem `establishment_id`; conta sem linha usa os padrões; "Confirmações e lembretes" não desligam. Uma chave por chamada (`set_notification_preference`) |
| `push_devices` (spec 006) | `profile_id`, `token` (único, segredo), `platform` (só `android`), `app_flavor` (dev, stg, prod), `app_version`, `last_seen_at` | um por instalação com conta e notificações permitidas; da conta, **sem `establishment_id`**; RLS ligada **sem política nem GRANT** (tudo por função, seção 8.6); esquecer é apagar (sem `deleted_at`); até 10 por conta; apagado na exclusão da conta e depois de 90 dias sem abrir o app |
| `notifications` | `establishment_id`, `audience` (client, establishment), `recipient_profile_id`, `kind`, `appointment_id`, `waitlist_entry_id`, `deliver_at`, `status` (scheduled, delivered, cancelled), `delivered_at`, `read_at`, `title`, `body`, `payload`, `dedupe_key` (único) | cada aviso uma vez, seja qual for o canal (seção 8). A cliente lê só os dela já entregues; os do salão não têm leitura pela API |
| `notification_deliveries` | `notification_id`, `channel` (email, whatsapp, push), `status` (queued, sending, sent, failed, skipped), `attempts`, `next_attempt_at`, `provider_message_id`, `last_error_code`, `sent_at` | cada envio por canal de fora; sem endereço, texto nem nome; nenhum papel da API lê; apagado em 90 dias. No push, um envio por aviso para todos os aparelhos da conta (spec 006) |
| `private.notification_channels` | `channel` (in_app, email, whatsapp, push), `enabled`, `daily_cap`, `enabled_at` | quais canais estão ligados; só a lista do app começa ligada; o e-mail tem teto de 80 por dia |
| `plans` | `code` (botao, flor, buque, jardim), `name`, `max_active_staff` (nulo = ilimitado), `position`, `active` (spec 004); `price_cents`, `whatsapp_monthly_quota`, `features jsonb` e `stripe_price_id` entram com a spec de assinatura | preços e limites editáveis no admin |
| `subscriptions` | `plan_id`, `assigned_by` (spec 004); `status` (trialing, active, past_due, suspended, canceled), `trial_ends_at`, `current_period_end`, `activation` (manual, stripe) e `stripe_subscription_id` entram com a spec de assinatura | um por estabelecimento; sem linha vale o Botão |
| `feature_flags` | recurso × plano × estabelecimento (liga e desliga) | pronto desde o MVP, usado depois |
| `app_config` | versão mínima por app e plataforma | força atualização |
| `audit_log` | estabelecimento, ator, condição (`actor_capacity`), ação, tabela, registro, antes/depois, motivo | só trigger; imutável para os papéis da API; documento mascarado (ADR-0025) |

**Situação do agendamento** (spec 005; `appointment_status`)

```mermaid
stateDiagram-v2
  [*] --> confirmed: book_appointment (horário livre, sem aprovação do salão)
  confirmed --> attendance_confirmed: confirm_attendance (de 24 h antes até o início)
  confirmed --> confirmed: reschedule_appointment
  attendance_confirmed --> confirmed: reschedule_appointment
  confirmed --> cancelled_by_client: cliente, ou sistema na exclusão da conta
  attendance_confirmed --> cancelled_by_client
  confirmed --> cancelled_by_establishment: salão com motivo, ou encerramento
  attendance_confirmed --> cancelled_by_establishment
  confirmed --> completed: salão a partir do início, ou sistema (Q4)
  attendance_confirmed --> completed
  confirmed --> no_show: salão depois do início + tolerância
  attendance_confirmed --> no_show
  completed --> no_show: dona ou gerência, até 7 dias
  no_show --> completed: dona ou gerência, até 7 dias
```

- Cancelar (pela cliente ou pelo salão) e remarcar só antes do início. A cliente remarca
  dentro do prazo do salão quantas vezes quiser e, fora dele, uma vez
  (`late_reschedule_used`); cancelar fora do prazo é aceito e marcado (`cancelled_late`),
  sem punição no MVP.
- Cancelado e faltou liberam a agenda (os blocos ficam `active = false`); concluído não.
  Corrigir faltou para concluído não volta a ocupar a agenda.
- Um trigger em `appointments` recusa qualquer outro par com `invalid_status_transition` e
  recusa mudar as colunas congeladas (`frozen_column`). Cada mudança vai para o
  `audit_log`, com a condição de quem fez.
- A cliente vê também `awaiting_close` ("A confirmar pelo salão"): situação aberta com o
  fim já passado, decidida pelo servidor (`private.display_status`), nunca pelo relógio do
  aparelho.
- Fechamento automático (Q4): o que segue aberto é concluído pelo sistema à meia-noite que
  começa o segundo dia depois do fim, no fuso do salão (`closed_automatically`). Às 21h do
  salão, um aviso por e-mail lembra o que ficou sem fechar.
- Sinal, "em atendimento" e "estou chegando" ficam fora do MVP (ADR-0010; spec 005,
  Diferenças): não existem `awaiting_deposit`, `expired` nem `in_service`.

**Conta excluída e salão encerrado** (spec 005, research R20; `CLAUDE.md`, seção 7, regra
12):

| Dado | Conta excluída (trigger em `profiles.deleted_at`) | Salão encerrado (`close_establishment` recriada, Q6) |
|---|---|---|
| horário que não começou | `cancelled_by_client`, motivo `account_deleted`, salão avisado | `cancelled_by_establishment`, motivo `establishment_closed`, cliente avisada |
| horário que começou e está aberto | fica para o salão fechar | concluído pelo sistema |
| recado | apagado de todos os agendamentos dela | fica, somente leitura |
| lista de espera | `removed` | `removed` |
| avisos | todos os dela são apagados | os agendados do salão são cancelados, menos os de cancelamento |
| preferência de lembrete | apagada | não muda |
| ficha e atendimentos feitos | ficam, ligados ao perfil anônimo | ficam, somente leitura |
| observação do salão e recado interno (spec 008) | apagados (`profiles_erase_client_records`); os pedidos de junção da conta também | ficam, somente leitura |
| favoritos (spec 007) | apagados | não mudam (o lugar só some das leituras) |
| avaliações (spec 007) | ficam no ar como "Cliente da Horélia", sem `author_profile_id`; texto, nota e resposta do salão ficam | não mudam (só aparecem com o salão aprovado) |
| fotos e declaração das avaliações (spec 007) | apagadas; os arquivos saem do Storage em até 24 horas | não mudam |
| quadro da loja (spec 007) | apagado | não muda |

O resumo da exclusão conta os horários futuros (`private.count_upcoming_appointments`), e a
cópia dos dados leva agendamentos, lista de espera e avisos (`private.export_agenda_data`).
A partir da spec 007, um trigger próprio (`profiles_erase_reviews`) faz a parte das
avaliações na mesma transação; o resumo ganha `live_reviews` e `review_photos`, e a cópia,
`favorites` e `reviews` (`private.export_review_data`).

**Situação da avaliação** (spec 007; `review_status`)

```mermaid
stateDiagram-v2
  [*] --> published: submit_review (atendimento concluído, dentro do prazo)
  published --> replaced: a mesma conta avalia outra visita no salão
  published --> cancelled_no_show: salão corrige o atendimento para "faltou"
  taken_down --> cancelled_no_show: idem, já tirada do ar
  cancelled_no_show --> published: salão volta para "concluído" (sem outra no ar)
  cancelled_no_show --> replaced: idem, com outra no ar
  published --> taken_down: admin_take_down_review
  taken_down --> published: admin_restore_review (ou replaced, com outra no ar)
```

- Só `published` conta na nota, aparece no perfil e recebe resposta. O salão vê também as
  tiradas do ar, com a decisão; nunca as substituídas nem as canceladas pela falta.
- A correção para "faltou" e a volta (trigger `appointments_review_effects`) acontecem na
  mesma transação da correção do atendimento.
- Nenhuma tabela de avaliação tem GRANT para `anon` ou `authenticated`: as leituras são
  `get_public_place_reviews`, `list_salon_reviews` e `get_review_context`, por cursor
  `(published_at, id)`, e nunca trazem o id da conta da autora.

---

## 7. Agenda e disponibilidade

### 7.1 Blocos de agenda (ADR-0006)

Todo intervalo que ocupa uma profissional vira uma linha em `agenda_blocks`, e o banco não
deixa existir dois ao mesmo tempo para a mesma dona da agenda:

```sql
-- migration add_agenda_blocks (spec 005), resumida
constraint agenda_blocks_no_overlap exclude using gist (
  agenda_owner_id with =,
  period with &&,
  lane with &&
) where (active)
```

- `agenda_owner_id` = `coalesce(staff_members.profile_id, staff_members.id)`: a conta da
  profissional quando ela tem login (bloqueia todos os salões em que ela atende: agenda
  unificada, PER-03) ou o registro dela quando não tem. É preenchido por trigger, nunca
  pela API. Quando a profissional ganha ou troca de login, um trigger em `staff_members`
  re-chaveia os blocos futuros; se isso criar conflito, a ligação é recusada com
  `agenda_conflict`.
- `period` é `[início, fim)`: um compromisso pode começar exatamente quando o outro acaba.
- `lane` (calculada): as folgas da mesma pessoa em dois salões podem se cruzar (as mesmas
  férias lançadas nos dois), então cada folga tem a sua faixa; qualquer outro bloco ocupa a
  faixa toda e conflita com tudo.
- Tipos: `appointment` (cada serviço), `buffer` (a limpeza, só depois do último serviço da
  profissional naquele agendamento), `time_off` (espelho das ausências da spec 004, mantido
  por trigger) e `block` (o "Bloquear horário" do salão, até 24 h, com recado de até 300
  caracteres que só a equipe vê). Sem `processing` no MVP.
- Bloqueio e folga por cima de um compromisso ativo são recusados com `agenda_conflict` e a
  lista do que atrapalha no `detail` (Q5); o nome da cliente só aparece para quem pode vê-lo
  naquele salão. Bloqueio no passado: `block_in_past`. Fechamento do salão (recesso,
  feriado municipal, feriado em que o salão deixa de abrir) por cima de agendamento também
  é recusado (P1), conferido no fim da transação por causa da importação da 004.
- Agendamento por cima de outro cai na exclusão (`23P01`), que as funções de marcar e
  remarcar devolvem como `slot_unavailable`.
- Tempo de pausa e recursos físicos (P1) ficam para depois: dois blocos com um vão no meio
  e `resource_blocks` com exclusão por `resource_id`.

### 7.2 Horários disponíveis

O cálculo fica no banco (regra 17), em `private`, sempre com `p_now` e no fuso IANA do
salão; nunca no fuso da sessão nem no relógio do aparelho. As funções públicas:

| Função | Entrada | Saída |
|---|---|---|
| `get_availability_month` | salão, `p_lines`, ano, mês | situação de cada dia: `closed`, `full`, `few` (1 ou 2 livres) ou `available`; mais `today`, `has_previous`, `has_next` e o fuso |
| `get_available_slots` | salão, `p_lines`, dia local | os inícios livres do dia, em UTC, e o fuso |
| `get_nearest_slots` | salão, `p_lines`, instante, limite (3) | os mais próximos, de 3 dias antes a 7 depois, nunca o próprio |
| `get_reschedule_month`, `get_reschedule_slots` | agendamento, mês ou dia | o mesmo, com os serviços e as profissionais do agendamento, ignorando os blocos dele |

`p_lines` é o pedido, de 1 a 5 linhas na ordem em que acontecem:
`[{ service_id, variant_id, addon_ids, staff_member_id }]`, com `staff_member_id` nulo para
"sem preferência". As funções públicas devolvem só os inícios: não dizem quem marcou, por
quê, nem quem atende.

Como `private.compute_slots` decide (research R4), numa consulta só:

1. `resolve_booking_lines` confere cada linha no catálogo (serviço ativo, opção obrigatória,
   adicionais do serviço, profissional ativa que faz o serviço) e calcula duração, preço,
   modo de preço, limpeza e quem pode atender; recusa com `invalid_service_choice`,
   `service_unavailable` ou `professional_unavailable`.
2. Os dias vão de hoje (no fuso do salão) até o horizonte (`horizon_days`), sem os dias
   fechados (fechamento, feriado sem abertura) e só com o salão `approved`.
3. Os candidatos saem da jornada de cada profissional da primeira linha, no passo
   `slot_step_minutes` contado do início da faixa da jornada, na hora local; a hora que não
   existe na mudança de horário é pulada e a que se repete vale a primeira vez
   (`private.local_instant`). O início respeita a antecedência mínima
   (`min_advance_minutes`).
4. Cada linha começa no fim da anterior (pode trocar de profissional, AGE-04) e, com a
   limpeza depois, precisa caber inteira numa faixa da jornada da profissional e do horário
   do salão, sem nenhum bloco ativo da agenda dela em nenhum salão (o índice GiST da
   exclusão).
5. Um início vale quando todas as linhas têm pelo menos uma profissional livre.

**"Sem preferência"** (research R5), ligado por salão (`no_preference_enabled`; desligado,
a recusa é `no_preference_disabled`): na hora de marcar, linha por linha, o banco escolhe
entre as livres a que tem menos minutos ocupados naquele dia local, somando todos os salões
em que ela atende; empate pela ordem da equipe e depois pelo id (`private.assign_staff`).
Se a escolhida perder o horário no meio, tenta a próxima, até cinco vezes. O serviço
guarda `assigned_by_system`, e a resposta já traz o nome de quem vai atender. Rodízio e
prioridade ficam como configuração futura.

**Marcar** (`book_appointment`): numa transação, trava a cliente (duas abas ou dois
aparelhos não passam juntos), recalcula tudo, confere o limite de agendamentos futuros
(`booking_limit_reached`), a sobreposição com outro horário dela em qualquer salão
(`client_overlap`), o cadastro completo (`profile_incomplete`) e o recado
(`note_too_long`), cria a ficha no salão na primeira vez, grava os blocos e congela as
regras do momento. O mesmo `request_id` devolve o mesmo agendamento sem gravar de novo.
Se outra pessoa pegou o horário, a resposta é `slot_unavailable`, e o app mostra os mais
próximos. O roteiro `supabase/tests/concurrency/run.sh` prova, com 10 sessões ao mesmo
tempo, que passa exatamente uma.

**Próximo horário e "livres hoje"** (research R19): os cartões da busca e do perfil trazem
o próximo horário de cada profissional e do salão, calculado com o serviço mais curto de
cada uma, procurando hoje, os dois dias seguintes e depois uma semana por vez, até 60 dias
(`private.next_free_slot_for_staff`, `private.next_free_slot_for_establishment`). Os
filtros "Horário hoje" e "Quando: amanhã" e as sugestões "Com horário hoje por aqui" usam
`private.has_free_slot_on`. As leituras públicas da spec 004 (`get_public_place`,
`search_public_places`, `suggest_public_search`) foram recriadas com esses campos e com
`accepts_no_preference`.

### 7.3 Fluxo de agendamento com sinal via Pix

Desenho futuro, fora do MVP (ADR-0010): no MVP a cliente reserva e paga no salão, e o
agendamento nasce `confirmed` por `book_appointment`. Os nomes abaixo são do desenho
antigo.

```mermaid
sequenceDiagram
  autonumber
  participant App as App Cliente
  participant DB as Postgres (RPC)
  participant EF as Edge Function
  participant GW as Gateway
  App->>DB: get_available_slots(...)
  DB-->>App: horários
  App->>DB: create_appointment(items, slot, accept_policy_version)
  DB->>DB: valida regras, insere blocos (exclusion), status awaiting_deposit, hold 15 min
  DB-->>App: appointment_id, deposit_cents
  App->>EF: create_deposit_charge(appointment_id)
  EF->>GW: cobrança Pix na subconta do estabelecimento
  GW-->>EF: QR code + copia e cola
  EF-->>App: dados do Pix
  GW->>EF: webhook pagamento confirmado
  EF->>DB: registra payment_event (idempotente) e confirma agendamento
  DB-->>App: Realtime: status confirmed
  Note over DB: pg_cron expira holds vencidos e libera os blocos
```

---

## 8. Notificações

### 8.1 Avisos da agenda (spec 005, ADR-0030)

O servidor agenda cada aviso uma vez, numa linha de `notifications` com uma chave única
(`dedupe_key`), seja qual for o canal. Os avisos nascem no banco: dos triggers em
`appointments` (e em `appointment_items`, para o "agendamento criado", que precisa dos
serviços), da rodada da lista de espera e da tarefa das 21h.

| Aviso (`notification_kind`) | Para | Sai |
|---|---|---|
| `appointment_confirmed` | cliente | na hora |
| `appointment_reminder` | cliente | pela regra da Q8 (abaixo), com "Você vem?" enquanto a presença não foi confirmada |
| `appointment_cancelled_by_establishment` | cliente | na hora se for do mesmo dia; senão, fora do silêncio |
| `waitlist_opening` | cliente | na hora se for do mesmo dia; senão, fora do silêncio |
| `establishment_new_appointment`, `establishment_appointment_cancelled`, `establishment_appointment_rescheduled` | salão | na hora |
| `establishment_unclosed_summary` | salão | 21h no fuso do salão, se ficou algo sem fechar |
| `review_invitation` (spec 007) | cliente | quando o atendimento passa a concluído, 2 h depois do fim (ou na hora, se já passou), fora do silêncio; um por atendimento; cancelado se ela avaliar, se o salão corrigir para "faltou" ou se o prazo acabar; lista, e-mail e push, com a chave "Como foi o atendimento" |
| `review_replied` (spec 007) | autora da avaliação | na hora, na primeira resposta do salão; só na lista do app (`private.in_app_only_kinds()`) |

- **Silêncio:** das 21h às 8h no fuso do salão. Aviso sobre o mesmo dia local do horário
  sai na hora; os outros esperam as 8h.
- **Lembrete (Q8, research R15):** sai com a antecedência do agendamento (30 min, 2 h, 6 h
  ou 24 h; padrão da conta em `profile_notification_preferences`) ou, se ela já passou, com
  a próxima menor que ainda está no futuro, nunca com menos de 30 min. Se cair no
  silêncio, vai para as 8h quando ainda faltarem 30 min para o início; senão, para as 20h
  da véspera; sem lembrete quando as duas já passaram. Remarcar ou trocar a antecedência
  cancela o anterior e agenda outro.
- **Texto:** escrito na entrega, em pt-BR, com a hora no fuso do salão (research R17).
  Nunca leva o recado da cliente, dado de outra cliente nem o motivo interno do salão; o
  e-mail ao salão não leva o nome da cliente (P9).
- **Sem aviso:** falta marcada, presença confirmada e salão suspenso. O salão não tem lista
  de avisos no app: vê a agenda ao vivo e recebe e-mail no contato do salão.

**Entrega.** Aviso que já venceu ao nascer é entregue na mesma transação; os outros, pela
tarefa do minuto. Entregar é: marcar `delivered`, escrever título e texto, mandar o sinal
`notifications_changed` (o ponto no sino) e criar um envio em `notification_deliveries`
para cada canal de fora que estiver ligado. A cliente lê só os avisos dela já entregues.

**Canais** (`private.notification_channels`, Q2): a lista do app está sempre ligada. O
e-mail começa desligado e o dono liga com `private.set_notification_channel('email', true,
80)` depois do domínio confirmado no Resend (`supabase/README.md`); o teto é de 80 e-mails
por dia (passou, o envio fica `skipped` com `daily_cap`). O push no Android é o canal da
spec 006 (seção 8.6), também desligado no começo; o WhatsApp fica para a spec dele. Na spec
005, a CLI-62 mostra só uma linha com os canais ligados (`get_notification_channels`, P8), e a
única preferência gravada é a antecedência; a spec 006 soma as chaves "Vagas da lista de
espera", "Notificação do app" e "E-mail".

**E-mail pela Edge Function `dispatch-notifications`.** A tarefa do minuto acorda a função
por `pg_net` só quando há envio pendente, com o endereço e o segredo guardados no Vault
(`notifications_dispatch_url`, `notifications_dispatch_secret`). A função:

1. aceita só `POST` com o cabeçalho `x-horelia-dispatch-secret` igual a
   `NOTIFICATIONS_DISPATCH_SECRET` (pelo menos 32 caracteres, comparação em tempo
   constante; `verify_jwt = false`), corpo validado por `zod`;
2. pega até 20 envios (no máximo 50) com `claim_notification_deliveries`, que só a
   `service_role` chama e que lê o endereço na hora: o e-mail confirmado da conta, ou o
   e-mail de contato do salão (`establishments_private`); sem endereço, `no_address`;
3. manda pelo Resend com `Idempotency-Key` igual ao id do envio, monta o modelo do tipo
   (`templates/<kind>.ts`) e, nos e-mails ao salão, o link "Ver na agenda" quando
   `NEGOCIOS_WEB_URL` existe;
4. fecha cada envio com `finish_notification_delivery`: `sent`; `failed` com nova tentativa
   depois de 1, 2, 4, 8 e 16 min e final na sexta (endereço recusado, `resend_4xx`, é final
   na hora); `skipped` quando o canal não está configurado. Envio preso em `sending` por 15
   min volta à fila como uma tentativa.

O envio não guarda endereço, texto nem nome; o log da função só leva códigos e ids. Sem os
segredos, só a lista do app funciona, e nada falha. Cada falha fica no `last_error_code` do
envio; a partir da spec 006, a falha final de um passo de fora também vai ao Sentry (seção
12, ADR-0034).

**Guarda:** envios apagados em 90 dias; avisos lidos, cancelados e os do salão, 90 dias
depois; aviso da cliente ainda não lido fica.

### 8.2 Lista de espera (rodada de vagas)

- Uma entrada por cliente, salão e dia, com os períodos e o pedido (`waitlist_entries`).
- Tudo que pode abrir horário põe uma mensagem na fila `pgmq` `agenda_openings`: bloco que
  deixa de valer (cancelado, faltou, remarcado, bloqueio ou folga liberados) em cada dia
  que ele tocava, em todos os salões da profissional, e as mudanças das tabelas da 004
  (horário, jornada, fechamento retirado, feriado em que o salão passa a abrir,
  profissional ou serviço de volta, profissional a mais num serviço).
- A tarefa do minuto lê até 100 mensagens (invisíveis por 60 s, para voltarem se a tarefa
  cair), junta por salão e dia e avisa, com o mesmo instante, toda entrada para a qual há
  um início livre que não estava no último aviso. Ninguém fica com a vaga reservada: quem
  confirmar primeiro fica (FR-041). Vagas juntas em 5 minutos viram um aviso só. As
  mensagens lidas são apagadas, sem arquivo.
- Entrada nova num dia que já tem horário livre é avisada na hora (FR-044). Entrada
  vencida, serviço que saiu ou profissional que saiu nunca recebem aviso.
- "Quero a vaga" abre o agendamento no dia (`get_waitlist_offer`). Marcar naquele salão e
  dia dá baixa na entrada (`booked`); quando veio do aviso, o agendamento guarda
  `waitlist_entry_id`.

### 8.3 Ao vivo (ADR-0029)

Os triggers mandam, por `realtime.send` em canais privados, um sinal só com tipos, ids e
dias locais, sem dado pessoal. Quem recebe busca de novo pelas funções, que aplicam as
regras de acesso.

| Tópico | Evento | Quem escuta |
|---|---|---|
| `client:<profile_id>` | `appointments_changed`, `waitlist_changed`, `notifications_changed` | a própria conta, não excluída |
| `agenda:<establishment_id>` | `agenda_changed` (`dates`, `staff_member_ids`) | dona e gerência do salão |
| `agenda:<establishment_id>:<staff_member_id>` | `agenda_changed` | dona, gerência e a profissional ligada àquele registro |

- Quem pode escutar é decidido por uma política em `realtime.messages`
  (`private.can_listen_topic`); ninguém da API manda sinal. No painel, Realtime →
  Settings, "Allow public access" fica desligado.
- Uma mudança da profissional num salão avisa também a agenda dela nos outros salões.
- O app espera 300 ms para juntar sinais seguidos, busca de novo só o que está na tela e
  busca de novo também ao reconectar e ao voltar ao primeiro plano (`HoreliaRealtime`).

### 8.4 Tarefas agendadas da agenda (`pg_cron`)

| Tarefa | Quando (UTC) | O que faz |
|---|---|---|
| `agenda-deliver-notifications` | todo minuto | devolve à fila os envios presos, entrega os avisos vencidos e acorda a `dispatch-notifications` se há envio |
| `agenda-waitlist-openings` | todo minuto | a rodada da lista de espera (8.2) |
| `agenda-auto-close` | minuto 7 de cada hora | o fechamento automático (Q4) e, nos salões em que são 21h, o aviso do que ficou sem fechar |
| `agenda-purge-deliveries` | 04:23 | apaga envios e avisos antigos (8.1) e entradas da lista de espera 90 dias depois do dia |
| `push-purge-devices` (spec 006) | 04:41 | apaga aparelhos do push sem abrir o app há mais de 90 dias (8.6) |
| `reviews-purge-media` (spec 007) | 04:41 | põe na fila de arquivos as fotos sem avaliação há mais de 24 horas e as de avaliações canceladas pela falta depois dos 7 dias de correção; limpa a fila feita há mais de 30 dias (seção 11) |

Cada tarefa passa por `private.run_agenda_job`, que pega um `pg_try_advisory_xact_lock`
próprio e sai se outra execução ainda está rodando. Nos testes, as funções são chamadas
direto, com `p_now` fixo.

### 8.5 Outros canais e login

- WhatsApp (Meta Cloud API, modelos aprovados com variáveis) entra com a spec dele, como
  canal novo em `notification_deliveries`. O push no Android está na seção 8.6; o do iPhone
  (APNs) vem depois, pela mesma função. Botões de
  resposta (Confirmar, Remarcar, Cancelar) chegarão por webhook e virarão RPC.
- Login não usa SMS nem WhatsApp na primeira versão (ADR-0011). O código de login vai por
  e-mail, com o Resend como SMTP do Supabase Auth.
- A limpeza fora do banco depois de excluir uma conta (PostHog e, na fase Apple, a
  revogação do ID Apple) roda na Edge Function `account-cleanup`, chamada pelo
  `pg_cron` com a extensão `pg_net` e o endereço e o segredo guardados no Vault (spec
  003, ADR-0027). Conferir o celular por WhatsApp fica
  para depois (seria pelo Send SMS Hook do Supabase Auth apontando para uma Edge Function).

### 8.6 Push no Android (spec 006, ADR-0033)

A partir da spec 006, o push é um canal ligado da fila de avisos (8.1), ao lado do e-mail.
Nenhuma regra de quando avisar muda: o push só leva para fora do app o que já entra na lista.

- **Quais avisos:** lembrete, cancelamento pelo salão e vaga da lista de espera
  (`private.push_kinds()`, Q1); a partir da spec 007, também o convite "Como foi?"
  (`review_invitation`), que some da bandeja no fim do prazo para avaliar. "Horário confirmado" fica só na lista e no e-mail. Os avisos
  do salão não vão por push.
- **Quando nasce o envio:** canal `push` ligado, aviso de cliente de um tipo do push, chave
  "Notificação do app" ligada (e "Vagas da lista de espera", no aviso de vaga). Conta sem
  aparelho: o envio nasce `skipped` com `no_device`. O push não tem teto diário.
- **Aparelhos em `push_devices`** (seção 6), sem `establishment_id` e sem acesso direto pela
  API: o app registra a cada abertura (`register_push_device`, que também atualiza
  `last_seen_at` e move o código que troca de conta) e desregistra ao sair
  (`unregister_push_device`); a função esquece o código que o Firebase diz não existir
  (`forget_push_device`, só `service_role`).
- **Conferência antes de mandar:** `claim_notification_deliveries` olha de novo, na hora de
  pegar, o canal, a conta excluída, a preferência, a situação do horário ou da vaga e o
  prazo, e marca `skipped` com `not_configured`, `account_deleted`, `preference_off`, `stale`,
  `expired` ou `no_device`.
- **Mensagem só de dados, mostrada pelo app.** O banco monta os dados curtos
  (`private.push_data`: tipo, salão, fuso, início em UTC ou dia e período da vaga, ids e
  `expires_at`), sem serviço, profissional, endereço nem recado (Q7). A
  `dispatch-notifications` manda pela API HTTP v1 do FCM, sem SDK (JWT RS256 pela WebCrypto
  com a conta de serviço `FCM_SERVICE_ACCOUNT`), sem o bloco `notification`, com prioridade
  alta, `ttl` até o início do horário e o `device_id` de cada aparelho. O app confere se o
  `device_id` é o da conta logada, monta o título e o texto com o ARB (o "hoje" e o "amanhã"
  no fuso do salão, na hora em que aparece) e mostra com o `flutter_local_notifications`, em
  duas categorias do Android.
- **Bandeja:** o cancelamento toma o lugar do lembrete do mesmo horário, e toda notificação
  some sozinha no `expires_at` (`timeoutAfter`), sem alarme no celular (research R18).
- **Respostas do Firebase:** `fcm_unregistered` (esquece o aparelho; o envio conta como
  `sent` se outro recebeu) e `fcm_invalid` são finais; `fcm_auth`, `fcm_429`, `fcm_5xx` e
  `timeout` tentam de novo com a espera crescente da 8.1.
- **Desligado pela Horélia:** o canal nasce desligado e o dono liga com
  `private.set_notification_channel('push', true)` (`supabase/README.md`). Build sem os
  valores do Firebase ou canal desligado: o app esconde a oferta e a chave do push.
- **Exclusão da conta:** o trigger `profiles_erase_push_devices` apaga os aparelhos; o resumo
  da exclusão conta quantos há, e a cópia dos dados leva os aparelhos sem o código (regra 12
  da seção 7 do `CLAUDE.md`).
- **Manifesto:** `POST_NOTIFICATIONS` declarada, `AD_ID` removida, nenhuma permissão de
  alarme exato; o CI confere o manifesto final do build `stg`
  (`tools/quality/check_android_permissions.sh`).

### 8.7 Avisos no navegador (spec 010, ADR-0040)

Os avisos do salão que a spec 005 já põe na fila (`establishment_new_appointment`,
`establishment_appointment_cancelled`) ganham o canal `web_push`, nascido desligado.

- **Quem recebe** é decidido na entrega (`private.web_push_targets`), pelo papel de agora:
  dona e gerência, o salão todo; profissional, só os horários dela; fora quem fez a ação e o
  salão encerrado. A inscrição é da pessoa, sem `establishment_id`; sair da conta e excluir a
  conta apagam a inscrição.
- **Envio:** Web Push padrão com a chave VAPID (JWT ES256 e `aes128gcm`, RFC 8291) pela
  WebCrypto do Deno, sem o Firebase. A mensagem leva só o tipo, o salão, o horário, o início,
  o fuso e o serviço (FR-044). `404` e `410` apagam a inscrição; `429` e `5xx` repetem.
- **No navegador:** o `push-sw.js` monta o texto no fuso do salão, usa `tag = appointment_id`
  e, no toque, abre o detalhe do horário. Com a agenda daquele salão visível, não mostra: o
  service worker pergunta às janelas abertas (`horelia.isShowingSalon`), porque não enxerga a
  rota. Sem internet, devolve `offline.html`, a única coisa guardada.
- **Onde funciona** (FR-045): Chrome e Edge no Android e no computador, com o navegador
  aberto; iPhone só com o painel na tela de início (iOS 16.4 ou mais novo). O e-mail ao salão
  (8.1) continua como reforço.

## 9. Pagamentos

- Cada estabelecimento tem **subconta** no gateway e recebe direto. A Horélia não toca no
  dinheiro da cliente e não cobra taxa própria (NEG-09).
- Sinal: Pix ou cartão, com hold de 15 min. Retenção conforme `policy_snapshot`
  guardado no agendamento (o que a cliente aceitou vale, mesmo se a política mudar depois).
- Cartão: tokenizado pelo SDK ou checkout do gateway. Nenhum dado de cartão no nosso banco.
- Webhooks idempotentes (`payment_events.provider_event_id` único), assinatura verificada.
- **Planos** (detalhes em `../product/planos.md`): limite de profissionais ativos e franquia
  de WhatsApp checados no banco (trigger em `staff_members` e contador mensal de mensagens).
- **Assinatura do estabelecimento: Stripe** (ADR-0009). No beta, o admin ativa o plano
  manualmente; a cobrança automática entra logo depois do MVP. Checkout hospedado da Stripe
  aberto no navegador, webhook numa Edge Function, estado em `subscriptions`. Sem
  pagamento, o plano fica inativo. É o mesmo fluxo que o dono já usa no 7BOX. A
  assinatura nunca é vendida dentro do app.
- **Pagamento da cliente no app: fora do MVP** (ADR-0010). A cliente reserva e paga no
  salão; o salão registra o valor recebido na comanda. Os itens acima sobre subconta,
  sinal e cartão descrevem o desenho futuro, não o MVP.

## 10. Busca e descoberta

Spec 004 (`specs/004-catalogo-e-equipe/contracts/public-read.md`):

- RPC `search_public_places(p_query, p_latitude, p_longitude, p_max_distance_km,
  p_min_price_cents, p_max_price_cents, p_goes_to_client, p_wheelchair_accessible,
  p_open_now, p_when, p_sort, p_area_*, p_place_ids, p_limit, p_offset)`, mais
  `suggest_public_search` (a partir de duas letras), `list_public_taxonomy` e as leituras do
  perfil (`get_public_place`, `list_public_services`, `list_public_team`...). Todas
  `security definer`, para `anon` e `authenticated`, com chaves fixas em `jsonb`.
- Texto dobrado (minúsculas, `unaccent`); cada palavra bate por começo de palavra, por
  trigramas (`pg_trgm`, cinco letras ou mais, um erro de digitação) ou pelo dicionário
  `portuguese` (plural). Campos: nome e sinônimos dos tipos, nomes dos serviços visíveis,
  nichos e nome do salão. Termos de harmonização e injetáveis não acham nada.
- Distância com PostGIS até o ponto público (arredondado no `home_service`). A posição da
  cliente chega arredondada a três casas, por `POST`, e nunca é guardada.
- Relevância `0,6 × texto + 0,4 × proximidade`, com `proximidade = 1 / (1 + km / 3)`;
  disponibilidade (spec 005) entra como novo termo da soma. Plano pago nunca muda a ordem
  orgânica.
- Nota, a partir da spec 007 (research R7): a relevância passa a
  `0,5 × texto + 0,3 × proximidade + 0,2 × nota`, com a nota normalizada `(média − 1) / 4` e
  0,5 para lugar sem nota pública (o equivalente a 3 estrelas, para não afundar o salão
  novo). "Melhor avaliados" (`best_rated`) ordena pela média, depois pelo número de
  avaliações e pela distância; `p_min_rating` (4,0 ou 4,5) deixa de fora quem não tem nota.
  A assinatura de `search_public_places` ganha o parâmetro novo com padrão, e o app antigo
  segue funcionando.
- Sem localização, a referência é a cidade padrão de `cities`.
- Filtro "tem horário hoje" (`p_when`): aceito e ignorado até a spec 005.
- Motor dedicado (Typesense) só se o Postgres não der conta (metas de p95 no contrato).

## 11. Mídia

| Bucket | Conteúdo | Acesso |
|---|---|---|
| `catalog-media` | logo, capa, galeria, foto do serviço, foto da profissional, portfólio autorizado, imagens dos nichos; caminho `<salão>/<área>/<uuid>.jpg` e a versão `.sm.jpg` | leitura pública pelo endereço (sem listagem); escrita pela dona, pela própria profissional em `staff/<id>/` e pelo admin, por políticas em `storage.objects`; sem `update` |
| `catalog-held` | fotos que o admin tirou do ar, guardadas para devolver | só o admin |
| `review-media` (a partir da spec 007) | fotos das avaliações, `<uuid>.jpg` e `<uuid>.sm.jpg` na raiz, sem id de conta ou de salão no nome; só JPEG, até 5 MB | leitura pública pelo endereço, que só sai das leituras enquanto a avaliação está no ar; envio pela cliente com conta ativa e cadastro completo, no máximo 18 arquivos sem avaliação em 24 horas; `select` e `delete` só para o admin |
| `review-held` (spec 007) | fotos de avaliação que o admin tirou do ar, guardadas para devolver | só o admin (a ferramenta de catálogo move as duas versões e devolve) |
| `private-media` | antes e depois sem autorização pública, anexos de anamnese | URL assinada de curta duração (specs de ficha) |

Duas versões de cada foto (até 2.048 px e até 800 px, JPEG), preparadas por quem envia;
JPEG, PNG e WebP até 5 MB por arquivo (só as versões publicadas; a origem de até 15 MB
fica na máquina de quem envia). Limites iguais em todos os planos (12 na galeria, 30 por
portfólio, uma por serviço, uma por profissional, um logo e uma capa), e declaração de
autorização em toda foto publicada (ADR-0028; decisão do dono em 26/11/2026).

**Fotos pelo Negócios na web** (a partir da spec 009, ADR-0037). O `image_picker` só abre o
seletor de arquivos do navegador; o app desenha a origem em dois `canvas` (2048 e 800 px) e
pede JPEG com qualidade 0,82 ao próprio navegador, que também converte PNG e WebP e tira os
metadados. Sem o pacote `image` e sem isolate na web. Sobe as duas versões no
`catalog-media` e chama `add_photo` com a declaração; falha em qualquer passo apaga o que já
subiu. A profissional envia só a própria foto e o próprio portfólio.

**Fotos das avaliações** (a partir da spec 007, ADR-0035). O app faz as duas versões no
aparelho (`image_picker` reduz a 2048 px em JPEG; o pacote `image` faz a de 800 px num
isolate), sobe as duas no `review-media` antes de `submit_review`, e o banco confere que os
arquivos existem, são da conta, estão no tamanho e ainda não têm avaliação. Até 3 fotos por
avaliação, com a declaração de autorização. O Storage não se apaga pelo SQL: quando uma foto
sai (a autora apagou, a avaliação foi substituída, a conta foi excluída, o arquivo ficou sem
avaliação), o caminho entra na fila `private.review_media_purges`, e a Edge Function
`account-cleanup` (spec 003) pega a fila (`claim_review_media_purges`) e apaga com a
`service_role`, com nova tentativa e espera crescente. O `kick_account_cleanup` dos 10
minutos passa a chamar a função também quando há arquivo vencido; a exclusão da conta tira
os arquivos em até 24 horas.

## 12. Observabilidade

- Sentry no app (com `flavor` e `release`) e nas Edge Functions.
- O Sentry do app não recebe usuário. Um filtro (`beforeSend` e `beforeBreadcrumb`)
  apaga e-mail, telefone, sequência de 6 dígitos, JWT e chave `sb_…` de mensagens,
  exceções, endereços, tags e breadcrumbs, e erro do Supabase Auth vai só com o código
  (spec 003, FR-040).
- PostHog: funil de agendamento, retenção, flags de recurso. A pessoa é identificada só
  pelo id da conta depois de entrar e esquecida ao sair, excluir ou quando a sessão
  termina; o funil de entrada leva só o método (spec 003, FR-041).
- Sentry nas Edge Functions a partir da spec 006 (ADR-0034): `@sentry/deno` num módulo só
  (`_shared/sentry.ts`), ligado pelo `SENTRY_DSN` (vazio desliga), projeto próprio
  ("horelia-functions"). Vai só a falha final de um passo de fora e a exceção não esperada,
  agrupadas por função, passo e código; uma lista branca de campos garante que nenhum dado
  pessoal sai (nem nome, e-mail, celular, código do aparelho ou texto do aviso).
- Logs estruturados nas functions, sem dado pessoal.
- Alertas: taxa de erro, falha de webhook, fila de notificações parada, backup.

## 13. Ambientes e entrega

| Ambiente | Supabase | Apps | Quem usa |
|---|---|---|---|
| local | `supabase db start` (Docker) | flavor `dev` | CI, sessões do Claude, quem tiver Docker |
| staging | projeto na nuvem (hoje o único) | flavors `dev` e `stg` | desenvolvimento, QA, beta interno |
| produção | projeto próprio, a criar antes do beta aberto | flavor `prod` | lojas |

Até o beta, o plano gratuito da organização só comporta um projeto: ele faz o papel de
staging e recebe as migrations pelo CI (ADR-0021). A produção ganha um projeto próprio
antes de receber salões reais (Q23 em `docs/product/decisions.md`).

**Planos e custo.** Desenvolvimento e beta inicial no Supabase Free (staging e produção
cabem no limite de dois projetos gratuitos). O Free não tem backup automático e pausa
projetos sem uso por uma semana, então a produção sobe para o Pro antes de receber dados
reais de salões. Enquanto estiver no Free, um workflow noturno faz `pg_dump` cifrado como
backup lógico. Conferir os limites atuais na página de preços a cada mudança de fase.

**Hospedagem do Horélia Negócios** (ADR-0031, ADR-0040). Cloudflare Pages, plano gratuito,
no `*.pages.dev` até o domínio próprio; com ele, um `_redirects` 301 do endereço provisório
para o novo (FR-038) e `NEGOCIOS_WEB_URL` trocado junto. Publicado pelo job `negocios-web`
do `main.yml` (área `negocios_web` do `tools/ci/changes.py`), com o `wrangler` fixado em
`tools/ci/wrangler`; até o projeto de produção do Supabase, aponta para o projeto da nuvem
que faz o papel de staging. Os arquivos que nunca podem ficar velhos (`index.html`,
`version.json`, `flutter_bootstrap.js`, `main.dart.js`, `push-sw.js` e as páginas da spec 010)
vão com `Cache-Control: no-cache`.

Pipelines em `../engineering/WORKFLOW.md`.

## 14. Riscos técnicos

| Risco | Mitigação |
|---|---|
| Lógica de disponibilidade complexa (sequência, pausa, várias profissionais) | RPC única, testada com pgTAP em tabela de casos; benchmark com dados realistas |
| RLS mal escrita vaza dados entre salões | helper único, teste de isolamento obrigatório por tabela, skill `supabase-security` antes do release |
| Conta Apple de organização demora (exige CNPJ e D-U-N-S) | começar com conta individual, que publica na loja com o nome do dono como vendedor, e converter para organização quando houver CNPJ; no Google Play, conta pessoal nova precisa de teste fechado com 12 pessoas por 14 dias antes da produção, o que cabe no beta (ADR-0013) |
| Gateway sem Pix Automático ou split adequado | ADR com prova de conceito antes de começar a feature de pagamento |
| Oferta baixa nas cidades de lançamento | SaaS com valor próprio; beta com parceiros; busca por região em vez de raio curto |
| Custo de WhatsApp por mensagem | franquia por plano; push primeiro; WhatsApp para confirmação e lembrete |
