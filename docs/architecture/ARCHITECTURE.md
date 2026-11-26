# Horélia: arquitetura e system design

Versão 0.1 · 12/11/2026 · status: **rascunho para aprovação**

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
  cliente([Cliente]) -->|busca, agenda, paga sinal| appC[App Horélia]
  dona(["Dona, profissional, recepção"]) -->|agenda, equipe, caixa| appN[App Horélia Negócios]
  equipe([Equipe Horélia]) -->|aprovação, planos, moderação| admin[Painel Admin]
  visitante([Visitante do Instagram]) -->|link da bio| web[Página pública]

  appC & appN & admin & web --> supa[(Supabase)]

  supa -->|push| fcm[Firebase Cloud Messaging]
  supa -->|lembretes| wa[WhatsApp Cloud API]
  supa -->|"e-mail transacional, código de login"| resend[Resend]
  supa <-->|Pix, cartão, split, assinatura| pay[Gateway de pagamento]
  appC & appN -->|mapas, endereço| gmaps[Google Maps / Places]
  appC & appN & supa -->|erros| sentry[Sentry]
  appC & appN -->|eventos, flags| posthog[PostHog]
```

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
| `apps/negocios` | agenda, encaixe, catálogo, equipe, horários, clientes, comanda, caixa | MVP (funcional e simples; no beta só na web, lojas depois: ADR-0013) |
| Admin Horélia | aprovação de estabelecimentos, planos, nichos, moderação, métricas | MVP mínimo, em Flutter Web no mesmo workspace |
| Página pública | perfil do estabelecimento para o link da bio, SEO, link para o app | depois do MVP (Next.js) |
| Postgres | dados, regras críticas, RLS, agenda, busca | MVP |
| Edge Functions | gateway, WhatsApp, e-mail, push, tarefas agendadas | MVP |
| API NestJS | só se surgir carga ou integração que não cabe em Edge Function | fora do MVP (ADR-0004) |

---

## 4. App Flutter

### 4.1 Workspace

```
apps/cliente        ─┐
apps/negocios       ─┼─ dependem de ─▶ packages/horelia_ui ─▶ packages/horelia_core
admin (opcional)    ─┘                packages/horelia_data ─▶ packages/horelia_core
```

- `horelia_core` (Dart puro): `Result<T>`, `AppFailure`, `Money`, `Clock`,
  `EstablishmentTimeZone` e `ZonedDateTime` (UTC + fuso IANA do estabelecimento,
  ADR-0016), validadores (nome completo, celular, e-mail, CPF e CNPJ alfanumérico).
  Depois: `Env`, `Logger` e as interfaces de analytics e crash, quando os apps usarem.
- `horelia_ui`: tokens, `HoreliaTheme`, componentes `H*`, ícones, animações, catálogo
  no Widgetbook, golden tests.
- `horelia_data` (ADR-0019): `SupabaseConfig` por ambiente (recusa chave secreta),
  `HoreliaSupabase.initialize` com PKCE e a sessão em armazenamento seguro, e
  `mapSupabaseError`/`guardSupabase`, que traduzem todo erro do Supabase para
  `AppFailure`. Regra recusada numa RPC: `RAISE EXCEPTION '<codigo>'` vira
  `ConflictFailure(code)`. Depois: helpers de RPC e Realtime, quando as features usarem.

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
1,5 s e vai para o Início. O Firebase (push) entra com a spec de notificações e o passo
3 com a spec de onboarding. O iPhone ainda roda sem esquema por ambiente.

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

| Feature | Conteúdo |
|---|---|
| `onboarding` | splash animada, boas-vindas, permissões (localização, notificações) |
| `auth` | Google, Apple (só no iPhone), código por e-mail, convidada, formas de entrar (ADR-0011) |
| `home` | saudação, busca, nichos, próximos agendamentos, agendar de novo, lembrete de manutenção, destaques por perto |
| `discover` | busca por serviço, local e disponibilidade; filtros; lista e mapa |
| `establishment` | perfil público, serviços, equipe, avaliações, políticas, WhatsApp |
| `booking` | serviço(s) → variação → profissional ou "sem preferência" → data → horário → revisão + política → confirmação ou sinal |
| `appointments` | próximos e anteriores, detalhes, remarcar, cancelar, confirmar presença, "estou chegando", agendar de novo |
| `payments` | Pix (QR e copia e cola), cartão, comprovante, estorno |
| `favorites` | estabelecimentos, profissionais, serviços |
| `reviews` | avaliar após atendimento concluído, com fotos |
| `notifications` | central de notificações, preferências, horário de silêncio |
| `profile` | dados, perfil de beleza (P1), consentimentos, exclusão de conta |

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
situação, convites, vínculos, papéis da plataforma e acessos do suporte. Agenda (specs
seguintes): `create_appointment`, `reschedule_appointment`, `cancel_appointment`,
`confirm_attendance`, `transition_appointment_status`. Nenhum `insert` nem `delete`
direto nas tabelas de tenancy; a dona edita os dados comuns do salão e o próprio
documento direto, só nas colunas liberadas, com validação por trigger.

**Matriz resumida (MVP)**

| Recurso | Cliente | Profissional | Gerência e recepção | Dona | Admin |
|---|---|---|---|---|---|
| Perfil público do estabelecimento | ler | ler | ler | editar | ler; aprova, devolve e suspende |
| Serviços e preços | ler | ler | ler | editar | ler |
| Agenda própria | n/a | ler, encaixar, bloquear | ler, encaixar | tudo | ler (auditado) |
| Agenda das colegas | n/a | não | ler, encaixar | tudo | ler (auditado) |
| Ficha da cliente | a própria conta | ler (telefone e histórico) | ler, editar | tudo | não |
| Faturamento | n/a | o próprio e a comissão | caixa do dia | tudo | agregados |
| Configurações e políticas | n/a | não | não | editar | ler |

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
  establishments ||--|| establishment_settings : "regras"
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
  establishments ||--o{ appointments : "recebe"
  clients ||--o{ appointments : "agenda"
  appointments ||--|{ appointment_items : "serviços em sequência"
  appointment_items ||--|{ agenda_blocks : "ocupa"
  staff_members ||--o{ agenda_blocks : "agenda"
  appointments ||--o{ appointment_events : "histórico de status"
  appointments ||--o{ payments : "sinal / restante"
  appointments ||--o| reviews : "avaliação"
  profiles ||--o{ favorites : "favorita"
  establishments ||--o{ waitlist_entries : "lista de espera"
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
| `establishment_settings` | `min_advance_minutes`, `max_horizon_days`, `slot_step_minutes`, `default_buffer_minutes`, `free_cancel_hours`, `late_tolerance_minutes`, `max_future_bookings_per_client`, `accept_marketplace_clients`, `no_show_block_threshold` | EST-06 |
| `business_hours` | `weekday` (1 a 7, ISO), `starts_at`, `ends_at` (`time` local, até 24:00), sem sobreposição (exclusão) | dia sem faixa = fechado (spec 004) |
| `holidays`, `establishment_holiday_openings` | `holiday_date`, `name`, `active`; o salão que abre no feriado | feriados da lei e a Sexta-feira Santa, 2026 a 2030 (spec 004, P4) |
| `establishment_closures` | `starts_on`, `ends_on` (dias locais), `note` interna, `deleted_at` | recesso, feriado municipal |
| `niches`, `service_types` | `code`, `name`, `position`, `active`; nos tipos, `synonyms`, `is_other`, `search_text` | taxonomia da Horélia, 15 nichos; só o admin muda |
| `establishment_niches` | `niche_id`, `position` | só a ordem das categorias do salão (Q2a); os nichos saem dos serviços visíveis |
| `cities` | `name`, `state`, `center geography(Point)`, `is_default` | cidade de referência da busca (Q10a) |
| `services` | `niche_id` e `service_type_id` (chave composta com o tipo), `name`, `description`, `preparation_note`, `price_mode` (fixed, from, on_evaluation), `price_cents` e `duration_minutes` (nulos com opções), `options_title`, `buffer_after_minutes`, `maintenance_cycle_days`, `status` (active, paused, deleted), `position`, `taken_down_at`, `import_key` | CAT-02; `processing_gap`, `requires_approval`, `deposit_rule` e os cuidados ficam para as specs que os usam |
| `service_variants`, `service_addons` | `name`, `duration_minutes`, `price_cents`, `position`, `deleted_at` (exclusão lógica: a agenda aponta para elas) | opções obrigatórias e adicionais |
| `staff_members` | `display_name`, `profile_id` (nulo se sem login; uma conta por registro e por salão), `role_short`, `role_long`, `bio`, `active` (conta para o limite do plano), `position` | o dono da agenda unificada é `coalesce(profile_id, id)`, decidido pela spec 005 (ADR-0006) |
| `staff_services` | profissional × serviço | sem preço nem duração por profissional no MVP (spec 004, Q3) |
| `work_schedules` | `weekday`, `starts_at`, `ends_at`, sempre dentro do horário do salão (checagem adiada) | sem escala A e B no MVP (Q6a); nasce igual ao horário do salão |
| `staff_time_off` | `kind` (day_off, vacation, block, other), `starts_at`, `ends_at` (UTC), `all_day`, `reason` interno, `deleted_at` | duas vivas nunca se cruzam; a spec 005 as espelha na agenda |
| `catalog_photos` | `kind` (logo, cover, gallery, service, staff, portfolio), `path`, `width`, `height`, `byte_size`, `source_hash`, `description`, `title`, `tag`, `position`, `taken_down_at`, `deleted_at` | ADR-0028; limites iguais em todos os planos |
| `photo_authorizations` | `photo_id`, `declared_by`, `recorded_by`, `source` (app, import), `statement_version` | declaração de autorização, nunca pública |
| `catalog_imports` | `imported_by`, `file_name`, `document_hash`, `summary` | importações do beta (spec 004, US-025) |
| `clients` | `profile_id` opcional, `name`, `phone_e164`, `tags`, `notes`, `no_show_count`, `blocked` | ficha no salão |
| `appointments` | `client_id`, `status`, `source` (app, web, marketplace, walk_in), `policy_snapshot jsonb`, `hold_expires_at`, `total_cents`, `deposit_cents` | |
| `appointment_items` | `service_id`, `variant_id`, `staff_member_id`, `starts_at`, `ends_at`, `price_cents` | sequência de serviços |
| `agenda_blocks` | `agenda_owner_id`, `establishment_id`, `period tstzrange`, `kind` (appointment, processing, buffer, time_off), `appointment_item_id`, `active` | ADR-0006 |
| `appointment_events` | `from_status`, `to_status`, `actor_id`, `reason` | auditoria de status |
| `payments` | `provider`, `provider_ref`, `method` (pix, card, on_site), `amount_cents`, `status`, `kind` (deposit, balance, refund) | |
| `payment_events` | `provider_event_id` único | idempotência de webhook |
| `reviews` | notas do estabelecimento e da profissional, texto, fotos, resposta | só após `completed` |
| `favorites` | `target_type`, `target_id` | |
| `waitlist_entries` | serviço, profissional opcional, janela desejada, `status` | AG11 |
| `notification_jobs` | canal, modelo, agenda de envio, status | fila via `pgmq` |
| `plans` | `code` (botao, flor, buque, jardim), `name`, `max_active_staff` (nulo = ilimitado), `position`, `active` (spec 004); `price_cents`, `whatsapp_monthly_quota`, `features jsonb` e `stripe_price_id` entram com a spec de assinatura | preços e limites editáveis no admin |
| `subscriptions` | `plan_id`, `assigned_by` (spec 004); `status` (trialing, active, past_due, suspended, canceled), `trial_ends_at`, `current_period_end`, `activation` (manual, stripe) e `stripe_subscription_id` entram com a spec de assinatura | um por estabelecimento; sem linha vale o Botão |
| `feature_flags` | recurso × plano × estabelecimento (liga e desliga) | pronto desde o MVP, usado depois |
| `app_config` | versão mínima por app e plataforma | força atualização |
| `audit_log` | estabelecimento, ator, condição (`actor_capacity`), ação, tabela, registro, antes/depois, motivo | só trigger; imutável para os papéis da API; documento mascarado (ADR-0025) |

**Status do agendamento**

```mermaid
stateDiagram-v2
  [*] --> awaiting_deposit: exige sinal
  [*] --> confirmed: com vaga, confirma na hora (sem aprovação no MVP)
  awaiting_deposit --> confirmed: sinal pago (webhook)
  awaiting_deposit --> expired: 15 min sem pagamento
  confirmed --> attendance_confirmed: cliente confirma presença
  confirmed --> in_service
  attendance_confirmed --> in_service: chegou / iniciou
  in_service --> completed
  confirmed --> cancelled_by_client
  attendance_confirmed --> cancelled_by_client
  confirmed --> cancelled_by_establishment
  attendance_confirmed --> cancelled_by_establishment
  confirmed --> no_show
  attendance_confirmed --> no_show
  completed --> [*]
```

As transições válidas ficam numa função; um trigger rejeita qualquer outra.
Estados `expired`, `cancelled_*` e `no_show` liberam os blocos (`active = false`).

---

## 7. Agenda e disponibilidade

### 7.1 Blocos de agenda (ADR-0006)

Todo intervalo que ocupa uma profissional vira uma linha em `agenda_blocks`:

```sql
create extension if not exists btree_gist;

alter table public.agenda_blocks
  add constraint agenda_blocks_no_overlap
  exclude using gist (agenda_owner_id with =, period with &&)
  where (active);
```

- `agenda_owner_id` = `profile_id` da profissional quando ela tem login (bloqueia todos os
  estabelecimentos em que ela trabalha: agenda unificada, PER-03) ou o `staff_members.id`
  quando não tem.
- Folga e férias também são blocos (`time_off`). Intervalo de limpeza é bloco `buffer`.
- Tempo de pausa (P1): o serviço gera dois blocos com um vão no meio, e o vão fica livre
  para outro atendimento.
- Recursos físicos (P1): mesma ideia em `resource_blocks` com exclusão por `resource_id`.

### 7.2 Horários disponíveis

RPC `get_available_slots(establishment_id, items[], staff_member_id?, date_from, date_to)`:

1. Resolve duração e intervalo de cada item (variação, profissional, adicionais).
2. Para cada profissional elegível: jornada do dia (no fuso do estabelecimento) menos
   feriados, menos blocos ativos.
3. Gera candidatos no passo `slot_step_minutes`, respeitando antecedência mínima e
   horizonte máximo.
4. Para vários serviços em sequência, encaixa cada item no fim do anterior, podendo
   trocar de profissional (AGE-04).
5. "Sem preferência": ordena por menor ocupação do dia (padrão), com rodízio ou
   prioridade como configuração futura.
6. Retorna `{starts_at, ends_at, staff_member_id[]}` em UTC; o app mostra no fuso do
   estabelecimento.

`create_appointment` recalcula tudo dentro de uma transação e insere os blocos; se
outra pessoa pegou o horário no meio, a constraint falha e a RPC devolve
`slot_unavailable`. O app mostra os horários mais próximos.

### 7.3 Fluxo de agendamento com sinal via Pix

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

- Gatilhos no banco (novo agendamento, mudança de status, vaga na lista de espera) e
  agendamentos por `pg_cron` (lembretes, confirmação de presença, manutenção) gravam em
  `notification_jobs` e enfileiram em `pgmq`.
- A Edge Function `dispatch-notifications` consome a fila, aplica horário de silêncio
  (21h às 8h, exceto avisos do mesmo dia) e preferências, e envia por FCM, WhatsApp ou e-mail.
- WhatsApp usa modelos aprovados pela Meta com variáveis (`{nome}`, `{serviço}`, `{hora}`).
- Botões de resposta (Confirmar, Remarcar, Cancelar) chegam por webhook e viram RPC.
- Login não usa SMS nem WhatsApp na primeira versão (ADR-0011). O código de login vai por
  e-mail, com o Resend como SMTP do Supabase Auth.
- A limpeza fora do banco depois de excluir uma conta (PostHog e, na fase Apple, a
  revogação do ID Apple) roda na Edge Function `account-cleanup`, chamada pelo
  `pg_cron` com a extensão `pg_net` e o endereço e o segredo guardados no Vault (spec
  003, ADR-0027). Conferir o celular por WhatsApp fica
  para depois (seria pelo Send SMS Hook do Supabase Auth apontando para uma Edge Function).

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
  disponibilidade (spec 005) e nota (avaliações) entram como novos termos da soma. Plano
  pago nunca muda a ordem orgânica.
- Sem localização, a referência é a cidade padrão de `cities`.
- Filtro "tem horário hoje" (`p_when`): aceito e ignorado até a spec 005.
- Motor dedicado (Typesense) só se o Postgres não der conta (metas de p95 no contrato).

## 11. Mídia

| Bucket | Conteúdo | Acesso |
|---|---|---|
| `catalog-media` | logo, capa, galeria, foto do serviço, foto da profissional, portfólio autorizado, imagens dos nichos; caminho `<salão>/<área>/<uuid>.jpg` e a versão `.sm.jpg` | leitura pública pelo endereço (sem listagem); escrita pela dona, pela própria profissional em `staff/<id>/` e pelo admin, por políticas em `storage.objects`; sem `update` |
| `catalog-held` | fotos que o admin tirou do ar, guardadas para devolver | só o admin |
| `private-media` | antes e depois sem autorização pública, anexos de anamnese | URL assinada de curta duração (specs de ficha) |

Duas versões de cada foto (até 2.048 px e até 800 px, JPEG), preparadas por quem envia;
JPEG, PNG e WebP até 5 MB por arquivo (só as versões publicadas; a origem de até 15 MB
fica na máquina de quem envia). Limites iguais em todos os planos (12 na galeria, 30 por
portfólio, uma por serviço, uma por profissional, um logo e uma capa), e declaração de
autorização em toda foto publicada (ADR-0028; decisão do dono em 26/11/2026).

## 12. Observabilidade

- Sentry no app (com `flavor` e `release`) e nas Edge Functions.
- O Sentry do app não recebe usuário. Um filtro (`beforeSend` e `beforeBreadcrumb`)
  apaga e-mail, telefone, sequência de 6 dígitos, JWT e chave `sb_…` de mensagens,
  exceções, endereços, tags e breadcrumbs, e erro do Supabase Auth vai só com o código
  (spec 003, FR-040).
- PostHog: funil de agendamento, retenção, flags de recurso. A pessoa é identificada só
  pelo id da conta depois de entrar e esquecida ao sair, excluir ou quando a sessão
  termina; o funil de entrada leva só o método (spec 003, FR-041).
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
