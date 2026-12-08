# Implementation Plan: Horélia Negócios: primeiros passos, acesso da equipe e publicação na web

**Branch**: `010-negocios-acesso-e-publicacao` (sem branch do Spec Kit: trunk-based; o plano sobe no ramo `docs/010-plan`) | **Date**: 02/12/2026 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/010-negocios-acesso-e-publicacao/spec.md`. A spec
está escrita com a opção A de cada uma das 8 escolhas do dono; o orquestrador repassou em
02/12/2026 que o dono respondeu "como recomendado". O registro dessas respostas na spec e em
`checklists/escolhas-do-dono.md` **ainda não foi feito** nesta frente (ver
[Pendência do registro](#pendência-do-registro-das-respostas)); o plano segue o texto da spec,
que já é a opção A.

**Status**: rascunho, para o dono aprovar, com duas escolhas do plano
([checklists/escolhas-do-plano.md](checklists/escolhas-do-plano.md)) escritas com a
recomendação.

## Resumo para o dono

- **A dona entra sozinha.** Você cria o rascunho pela ferramenta (só nome, tipo e e-mail da
  dona, ou pela planilha) e ela recebe o convite por e-mail. Ela entra com o código, cria o
  segundo passo, aceita os termos e cai na lista do que falta, até "Enviar para a Horélia
  analisar". A planilha deixa de enviar para análise em nome dela.
- **A equipe entra por convite**, por e-mail ou por link no WhatsApp. A profissional convidada
  fica ligada ao cadastro que já existe, com a mesma agenda. Tirar o acesso vale na próxima ação
  dela.
- **O painel se protege**: segundo passo com app autenticador para dona e gerência; "computador
  do salão" que termina ao fechar e em 8 horas; "Sair de todos os lugares"; e a verificação de
  que é gente na entrada (Turnstile), também no app da cliente e na ferramenta.
- **O resumo** mostra o teste (começa na aprovação, nada trava no fim), o plano e os números do
  mês, só para a dona.
- **O Negócios vai ao ar** no Cloudflare, instala na tela inicial, avisa no navegador de novo
  horário e cancelamento (sem o nome da cliente) e mostra "Nova versão · Atualizar" sem perder o
  que foi digitado.
- **O que muda no código:** 9 migrations, 6 tabelas novas (todas fechadas, só funções leem e
  escrevem), 1 function nova (`second-step`) e 1 ampliada (`dispatch-notifications`), 6 features
  novas no Negócios, 2 ajustes no app da cliente, comandos novos na ferramenta e o job de
  publicação. Um pacote novo, só no app da cliente (`webview_flutter`, para o Turnstile).
- **O que dá para fazer já, sem nada seu:** tudo do banco, das functions, das telas e dos
  testes, com as chaves de teste públicas do Turnstile e um par VAPID gerado na hora. Cada peça
  que espera você nasce desligada ([Chaves que esperam o dono](#chaves-que-esperam-o-dono)).
- **Seu trabalho fora do código:** as pranchas (NGW-30 a NGW-38 e os ajustes da NGW-01 e 02); a
  conta e o token do Cloudflare; as chaves do Turnstile; o par VAPID (um comando); o domínio de
  envio do Resend; o texto dos termos do estabelecimento; a caixa de e-mail da Horélia para os
  avisos; o seu segundo fator de admin.
- **Tamanho:** cerca de 4 semanas de trabalho em seis frentes, depois das specs 009 e 008. Duas
  perguntas: o mapa sem as chaves do Google (P1) e o computador do salão por aba (P2).

## Summary

Requisito principal: um salão do beta começa sozinho no Horélia Negócios a partir do convite da
Horélia, deixa a equipe entrar com o papel certo, protege o painel na web e vai ao ar num
endereço próprio, instalável, com avisos no navegador e atualização sem susto.

Abordagem técnica (decisões em [research.md](research.md)):

- **Banco decide** (constitution II): convite de dona como convite da tabela que já existe
  (`issued_by_platform`); a porta do salão (`require_salon_member`, `establishment_ids_for`,
  `has_role`) passa a conferir sessão viva, computador do salão, versão do painel e o segundo
  passo; os primeiros passos, o resumo, o teste e os destinatários dos avisos saem de funções.
  **9 migrations** depois das das specs 009 e 008 ([data-model.md](data-model.md)).
- **Segundo fator** pelo TOTP do Supabase (`aal2` no token), com códigos de recuperação e a
  trava de 5 erros numa function nova, `second-step` (R3, R4).
- **CAPTCHA** do Supabase com o Turnstile, levado aos três clientes antes de ligar (R7).
- **Avisos no navegador** pelo Web Push padrão (VAPID), sem Firebase, com um service worker
  próprio, enviados pela `dispatch-notifications` (R8, R9).
- **Publicação** pelo job `negocios-web` do ADR-0031, pulado sem o token (R15).

## Technical Context

**Language/Version**: SQL e PL/pgSQL no Postgres 17 do Supabase; TypeScript no Deno 2 (Edge
Functions); Dart 3 e Flutter 3.47.9 (`.fvmrc`) em `apps/negocios`, `apps/cliente`,
`packages/horelia_auth`, `packages/horelia_data`, `packages/horelia_core` e
`tools/catalog_import`; JavaScript simples no `push-sw.js` e nas páginas estáticas do site.

**Primary Dependencies**: Supabase (Postgres, Auth com TOTP e CAPTCHA, Edge Functions,
`pg_cron`, `pgcrypto`), Cloudflare Pages e Turnstile, Resend, a Push API dos navegadores. Nova:
`webview_flutter` no app da cliente (ADR-0039). Nada novo no Negócios (`dart:js_interop` do
SDK), nas functions (WebCrypto) nem na ferramenta.

**Storage**: tabelas `onboarding_skips`, `establishment_terms_acceptances`,
`web_push_subscriptions` (públicas, sem GRANT), `private.shared_device_sessions`,
`private.second_factor_recovery_codes`, `private.second_factor_attempts`,
`private.app_compatibility`, `private.security_switches`; colunas novas em `invitations` e
`subscriptions`; valores novos em `notification_kind`, na audiência e no canal; o tipo
`establishment_terms` nas versões legais.

**Testing**: pgTAP `180` a `189` e ampliações de `000`, `070`, `093`, `128` e `131`; respostas de
exemplo; `deno test` (com os vetores da RFC 8291); `test` + `mocktail`; `bloc_test`;
`flutter_test`; E2E E70 a E74 (Negócios no Chrome) e E75 (Patrol); roteiro em aparelhos.

**Target Platform**: Horélia Negócios na web (Chrome e Edge no computador e no Android; Safari no
iPhone, instalado na tela de início para os avisos); app da cliente no Android; a ferramenta do
admin no computador do dono; o projeto único do Supabase (ADR-0021).

**Project Type**: dois apps Flutter + backend gerenciado + site estático.

**Performance Goals**: convite no e-mail em até 5 minutos (SC-004, a fila roda a cada minuto);
acesso tirado percebido em até 5 minutos (SC-005); aviso no navegador em até 1 minuto (SC-008);
versão nova em até 24 horas (SC-009, a conferência é de 5 minutos); a porta do salão soma só
leituras por chave primária a cada chamada.

**Constraints**: regra no banco; o app só com a chave publicável; nenhum dado pessoal em log,
Sentry ou medição; aviso sem nome da cliente; CSP sem script embutido; o Claude nunca aplica
migration nem publica function na nuvem.

**Scale/Scope**: beta (25 salões, algumas dezenas de pessoas da equipe); 9 migrations, 10
arquivos pgTAP novos e 5 ampliados; 1 function nova e 1 ampliada; 6 features novas no Negócios;
10 telas novas ou de faixa e 4 ajustadas; 2 ajustes no app da cliente; 9 comandos na ferramenta.

Nada ficou como NEEDS CLARIFICATION: a varredura do `/speckit-clarify` está no
[research.md](research.md#varredura-de-ambiguidades-speckit-clarify-sem-perguntas).

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano cumpre | Situação |
|---|---|---|
| I. Isolamento | `onboarding_skips` e `establishment_terms_acceptances` têm `establishment_id`, RLS e pgTAP de isolamento (`183`, `186`, `070`). Inscrições de avisos, segundo fator e sessões são da pessoa, sem `establishment_id` e fora do alcance do salão (FR-054). Tudo sem GRANT direto; id de outro salão responde `not_found`. | ok |
| II. Regra crítica no banco | Quem convida, quem aceita, papéis, tirar acesso, o que falta, o envio, o teste, o resumo, o segundo passo exigido, a sessão viva, a versão mínima e quem recebe cada aviso: tudo em funções e gatilhos. A tela mostra o que `get_my_access` e `get_onboarding_state` respondem. | ok |
| III. Teste junto | Cada migration com o seu pgTAP no mesmo commit; functions com Auth e serviço de push falsos; ViewModel, widget e E2E por tela; os casos do WORKFLOW 4.5 por ação ([research.md](research.md#casos-de-borda-de-fluxo-workflow-45-por-ação)). | ok |
| IV. Spec antes do código | Spec escrita com as 8 escolhas na A (respostas repassadas pelo orquestrador, registro pendente); plano para aprovação, com P1 e P2; as diferenças com outros documentos estão listadas. | ok, com a pendência do registro |
| V. Dinheiro, tempo e idioma | Validade do convite, teste e meses do resumo no fuso do salão; datas de link em UTC; o texto do aviso montado no fuso do salão; textos no ARB (os dois textos do service worker conferidos contra o ARB). | ok |
| VI. Experiência completa e acessível | Estados de cada tela listados em [app.md](contracts/app.md#telas-novas-e-ajustadas-ngw-30-a-ngw-39); teclado, leitor de tela, zoom de 200%, toque de 48; Turnstile no modo gerenciado (desafio acessível). | ok |
| VII. Segurança e privacidade | Segundo fator para quem vê todas as clientes; códigos com hash; CAPTCHA; sessão do computador do salão sem rastro; "Sair de todos os lugares"; e-mail do convite apagado em 30 dias; aviso sem nome; CSP com cada acréscimo justificado; `/security-review`, `supabase-security` e `security-audit` antes do beta abrir. | ok |
| VIII. Mudança controlada | 9 migrations; ADR-0038 a 0040 e o ADR-0031 atualizado; cada peça que espera o dono nasce desligada por chave. | ok |
| IX. Simplicidade | Convite de dona na tabela de convites; e-mail pela fila que existe; Web Push sem Firebase e sem biblioteca; nenhuma tabela de assinatura nova; nenhum sinal ao vivo novo; recipientes calculados na entrega. | ok |

Reavaliado depois do desenho: continua tudo ok. Nada a justificar em Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/010-negocios-acesso-e-publicacao/
├── spec.md
├── plan.md                        # este arquivo
├── research.md                    # varredura do clarify, R1 a R15, dependências, ADRs, casos de borda
├── data-model.md                  # tabelas, funções, estados, exclusão, pgTAP
├── quickstart.md                  # como provar no banco, nas functions, no navegador, nos aparelhos
├── contracts/
│   ├── rpc.md                     # funções, códigos de recusa, function second-step
│   ├── web-e-avisos.md            # site, CSP, Web Push, chaves
│   └── app.md                     # features, rotas, telas NGW-30 a 39, testes
└── checklists/
    ├── requirements.md
    ├── escolhas-do-dono.md        # as 8 escolhas da spec
    └── escolhas-do-plano.md       # P1 e P2
```

### Source Code (repository root)

```text
supabase/
├── migrations/                          # 9 migrations, na ordem abaixo
├── functions/
│   ├── second-step/                     # nova: verify, recover, admin-reset
│   ├── dispatch-notifications/          # moldes novos; canal web_push; audiências invitee e platform
│   ├── account-cleanup/                 # passo novo: apagar fatores TOTP da conta excluída
│   └── _shared/web_push.ts              # VAPID ES256 + aes128gcm (RFC 8291)
├── tests/database/180_ ... 189_         # e os ampliados
├── tests/fixtures/rpc/
├── config.toml                          # [auth.mfa.totp] ligado; [auth.captcha] com a chave de teste
└── seed.sql

apps/negocios/
├── lib/features/{access,security,onboarding,registration,team_access,summary,web_notifications}/
├── lib/app/                             # porta das rotas, AccessWatch, VersionWatch, itens e faixas na SalonShell da 009
├── web/{_headers,manifest.json,push-sw.js,offline.html,turnstile.html}
└── config/*.example.json                # TURNSTILE_SITE_KEY, WEB_PUSH_VAPID_PUBLIC_KEY, ESTABLISHMENT_TERMS_URL

apps/cliente/
├── lib/features/auth/                   # TurnstileService e o token no pedido de código
├── lib/features/profile/                # "Sair de todos os lugares"
└── config/*.example.json                # TURNSTILE_SITE_KEY, TURNSTILE_PAGE_URL

packages/horelia_auth/                   # captchaToken, signOut global, MfaService
packages/horelia_data/                   # BrowserSessionStorage, cabeçalho x-horelia-build
packages/horelia_core/                   # códigos de recusa novos
tools/catalog_import/                    # login com Turnstile e TOTP; comandos de salão, plano, teste, termos, mfa
tools/web_push/generate_vapid_keys.ts    # gera o par VAPID sem rede
.github/workflows/main.yml               # job negocios-web (ADR-0031), pulado sem o token
```

**Structure Decision**: tudo do salão nasce no Negócios; o que os dois apps usam (o
`captchaToken`, a saída de todos os lugares, o MFA) fica no `horelia_auth`, que já é
compartilhado. O segundo fator não vai para o app da cliente nesta spec (só o Negócios e a
ferramenta exigem). pgTAP na faixa 180 a 189.

## Desenho em uma página

| Peça | Para que serve | Quem lê | Como se escreve |
|---|---|---|---|
| `invitations` (+ convite de dona) | equipe e dona entram | a pessoa convidada, a dona, o admin, por função | `create_invitation`, `resend_invitation`, `admin_create_establishment_draft`, `admin_invite_owner`, aceite, retenção |
| porta do salão | sessão viva, computador do salão, versão, segundo passo | todas as funções e políticas do salão | `require_salon_member`, `establishment_ids_for`, `has_role` |
| `shared_device_sessions` | as 8 horas do computador do salão | a porta | `mark_shared_device_session` |
| `second_factor_recovery_codes`, `second_factor_attempts` | recuperação e trava | só a function `second-step` | function e `create_recovery_codes` |
| `onboarding_skips` | recomendados pulados | `get_onboarding_state` | `skip_onboarding_item` |
| `establishment_terms_acceptances` | aceite da dona por salão e versão | `get_my_access`, histórico | `accept_establishment_terms` |
| `subscriptions` (+ teste) | teste e plano | `get_salon_summary` | gatilho da aprovação, `admin_activate_plan`, `admin_extend_trial` |
| `web_push_subscriptions` | navegadores com avisos ligados | só a function | `register_*`, `unregister_*`, 404 e 410 |
| `app_compatibility`, `security_switches` | versão mínima do painel; ligar o segundo passo | a porta | migration; SQL Editor pelo dono |

```mermaid
sequenceDiagram
  autonumber
  participant A as Ferramenta do admin
  participant DB as Banco
  participant F as dispatch-notifications
  participant N as Negócios (dona)
  participant S as second-step
  A->>DB: admin_create_establishment_draft(nome, tipo, e-mail)
  DB->>F: invitation_sent (audiência invitee)
  F-->>N: e-mail "Abrir" → /invite/<id>
  N->>DB: signInWithOtp(captchaToken) e verifyOTP
  N->>DB: accept_invitation → vínculo owner
  N->>DB: get_my_access → second_step = enroll
  N->>S: verify (TOTP) → token aal2
  N->>DB: create_recovery_codes; accept_establishment_terms
  N->>DB: get_onboarding_state … save_establishment_registration …
  N->>DB: submit_establishment_for_review
  DB->>F: establishment_submitted (audiência platform)
  A->>DB: approve_establishment → teste começa
```

## Ordem das migrations

Depois das migrations das specs 009 e 008 (os carimbos de data são definidos na implementação).
Cada migration é um commit próprio (`feat(db): ...`), com o seu teste no mesmo commit.

| # | Arquivo | Conteúdo | Teste | Cobre |
|---|---|---|---|---|
| 1 | `<ts>_add_access_types.sql` | `notification_kind`, audiências `invitee` e `platform`, canal `web_push` (desligado), `establishment_terms` e `change_summary` nas versões legais | `000` | base |
| 2 | `<ts>_add_owner_invitation_and_invitation_emails.sql` | colunas de `invitations`; convite de dona; `create_invitation`, `accept_invitation`, `admin_import_catalog` recriadas; `resend_invitation`, `get_invitation*`, `list_team_access`, `admin_create_establishment_draft`, `admin_invite_owner`; tarefa `invitations-erase-emails` | `180`, `181` | FR-001 a FR-005, FR-014, FR-015, FR-018, FR-021, FR-049, FR-059 a FR-062 |
| 3 | `<ts>_add_registration_rpcs.sql` | `get_establishment_registration`, `save_establishment_registration`, `set_establishment_listed`, `admin_set_establishment_location` | `182` | FR-055 a FR-058 |
| 4 | `<ts>_add_onboarding.sql` | `onboarding_skips`; `get_onboarding_state`, `skip_onboarding_item`; envio, aprovação e devolução recriados com e-mail; `admin_set_listed` só para moderação (a recusa do `p_submit` da importação já entrou na migration 2) | `183` | FR-003, FR-008 a FR-013 |
| 5 | `<ts>_add_salon_gate.sql` | `shared_device_sessions`, `second_factor_*`, `app_compatibility`, `security_switches`; porta do salão; `is_platform_admin` com segundo passo; `get_my_access`, `mark_shared_device_session`, `sign_out_everywhere`, `create_recovery_codes`, funções da function e do reset | `184`, `185` | FR-017, FR-019, FR-023 a FR-029, FR-040 |
| 6 | `<ts>_add_establishment_terms.sql` | `establishment_terms_acceptances`; `accept_establishment_terms`, `current_establishment_terms`, `admin_publish_legal_version` | `186` | FR-006, FR-007 |
| 7 | `<ts>_add_trial_and_summary.sql` | colunas do teste; gatilho da aprovação; `admin_activate_plan`, `admin_extend_trial`, `get_salon_summary`; tarefa `subscriptions-trial-notices` | `187` | FR-031 a FR-035 |
| 8 | `<ts>_add_web_push.sql` | `web_push_subscriptions`; `register_*`, `unregister_*`, `web_push_targets`, `web_push_data`, `finish_web_push_target`; `claim` e `finish` recriadas | `188`, `128` | FR-042 a FR-046, FR-048 |
| 9 | `<ts>_add_access_account_effects.sql` | `erase_account`, `get_account_deletion_summary`, `account_data_export` recriadas; `kick_account_cleanup` com o passo dos fatores | `189`, `131`, `093` | FR-050, FR-051 |

A migration 5 recria a porta por onde passam as funções das specs 005, 007, 008 e 009: o pgTAP
`184` roda um teste por papel em uma função de cada spec, e as suítes delas rodam inteiras no
mesmo commit.

## Functions

| Function | Mudança | Teste |
|---|---|---|
| `second-step` (nova) | `verify`, `recover`, `admin-reset` ([rpc.md](contracts/rpc.md#function-second-step-nova-deno)); `verify_jwt = true` | `deno test` com o Auth falso: trava, recuperação, reset |
| `dispatch-notifications` | moldes `invitation_sent`, `establishment_submitted`, `establishment_approved`, `establishment_returned`, `trial_ending`, `trial_ended`, `second_factor_reset`; audiências `invitee` e `platform`; canal `web_push` com `_shared/web_push.ts` | `deno test` com os vetores da RFC 8291 e o serviço de push falso |
| `account-cleanup` | passo novo: apagar os fatores TOTP da conta excluída pelo Auth admin | `deno test` |

## Frentes de trabalho (sem arquivos em comum)

| Frente | Arquivos | O que entrega | Tamanho |
|---|---|---|---|
| **A. Banco** | `supabase/migrations`, `supabase/tests`, `supabase/seed.sql`, `supabase/config.toml` | as 9 migrations, pgTAP, respostas de exemplo | grande: 6 a 7 dias |
| **B. Functions** | `supabase/functions/*` | `second-step`, moldes, Web Push, passo da limpeza | médio: 3 dias |
| **C. Negócios** | `apps/negocios/lib`, `apps/negocios/test`, `apps/negocios/integration_test` | 6 features, porta das rotas, faixas, menu, NGW-30 a 39 | grande: 8 a 10 dias |
| **D. Pacotes e app da cliente** | `packages/horelia_auth`, `packages/horelia_data`, `packages/horelia_core`, `apps/cliente` | `captchaToken`, MFA, sessão do navegador, cabeçalho, códigos; Turnstile e "Sair de todos os lugares" no app da cliente | médio: 3 a 4 dias |
| **E. Ferramenta do admin** | `tools/catalog_import`, `tools/web_push` | login com Turnstile e TOTP, comandos novos, gerador VAPID | pequeno: 2 dias |
| **F. Publicação, CI e documentos** | `apps/negocios/web`, `.github/workflows`, `docs/` (pelo orquestrador) | `_headers`, `push-sw.js`, páginas estáticas, job `negocios-web`, teste da CSP, ADR-0038 a 0040, ADR-0031 | médio: 3 dias |

A frente D vai antes da C e da E (as duas usam o `horelia_auth` novo); a A vai antes de
qualquer chamada real (a C e a E começam com os serviços de demonstração e as respostas de
exemplo).

## Ordem de entrega

| Fase | Entrega | Depende de | Estimativa |
|---|---|---|---|
| 0 | ADR-0038 a 0040 escritos; prova curta na pilha local: TOTP e `aal2` no token, o que o CAPTCHA cobre no Auth, o `sessionStorage` com o `supabase_flutter` na web, o Turnstile num WebView Android, o Web Push no Chromium com o service worker próprio; códigos novos no `horelia_core` | aprovação deste plano | 2 dias |
| 1 | migrations 1 a 4 com pgTAP (tipos, convites, dados do salão, primeiros passos) | fase 0; specs 009 e 008 na base | 3 dias |
| 2 | migrations 5 e 6 (porta do salão, termos) com pgTAP e as suítes das outras specs | fase 1 | 2 dias |
| 3 | migrations 7 a 9 (teste e resumo, Web Push, exclusão); functions | fase 2 | 3 dias |
| 4 | pacotes e app da cliente (frente D); ferramenta (frente E) | fase 0 (a ferramenta chama o banco da fase 1) | 4 dias |
| 5 | Negócios: convite, segundo passo, termos, primeiros passos, dados do salão, acesso da equipe | fases 1 e 2; pranchas NGW-30 a 35 e NGW-38 | 6 dias; **primeira entrega usável: a dona entra pelo convite e envia para análise** |
| 6 | Negócios: resumo, avisos, instalar, versão nova, sem internet | fase 3; pranchas NGW-36 e 37 | 3 dias |
| 7 | publicação (job, `_headers`, páginas); E2E E70 a E75; revisão de segurança; documentos | fases 1 a 6 | 3 dias |
| 8 | ligar as chaves com você, na ordem abaixo, e o roteiro nos aparelhos | fase 7; itens do dono | 1 dia, com você |

## O que sai agora e o que espera o dono

### O que pode ser construído e testado agora, sem nada do dono

Todo o banco (pilha local ou CI), as functions com serviços falsos, todas as telas com os
serviços de demonstração e depois com a pilha local, o Turnstile com as chaves de teste
públicas, o Web Push com um par VAPID gerado no teste e o serviço de push falso (e, no Chromium
do E2E, o serviço real do Chrome), o e-mail pelo Mailpit, a ferramenta contra a pilha local, e o
build de publicação servido localmente com o `_headers`.

### Chaves que esperam o dono

Cada peça nasce desligada; ligar é o último passo e não muda código.

| Peça | Espera | Desligada como | Último passo |
|---|---|---|---|
| Publicação do Negócios | conta e token do Cloudflare (ORQUESTRADOR 4, item 6) | job `negocios-web` pulado com aviso | `CLOUDFLARE_API_TOKEN` e `CLOUDFLARE_ACCOUNT_ID` no `staging`; o próximo push que mexer no painel publica (ou o `main.yml` rodado à mão) |
| Endereço da Horélia | domínio (item 7) | fica no `*.pages.dev` | domínio no projeto do Cloudflare, `_redirects` e `NEGOCIOS_WEB_URL` novo |
| CAPTCHA | chaves do Turnstile (item 6), **depois da publicação no Cloudflare**: a `turnstile.html` (`TURNSTILE_PAGE_URL`) que o app da cliente e a ferramenta abrem só existe com o Negócios no ar | `TURNSTILE_SITE_KEY` vazia: sem widget; CAPTCHA desligado no Auth | 1) chave do site nos configs e no `staging`; 2) novo app da cliente com quem testa; 3) **só então** o segredo no painel do Supabase (Auth, CAPTCHA) |
| E-mail do convite para qualquer endereço | domínio de envio do Resend (item 4) | o e-mail chega só ao seu endereço; o Negócios mostra "E-mail não enviado" e "Copiar link" | domínio no Resend e `NOTIFICATIONS_FROM` com ele |
| Avisos ao salão sobre envio e teste | uma caixa da Horélia | `HORELIA_OPS_EMAIL` vazio: esses avisos terminam `skipped` | o segredo nas functions |
| Avisos no navegador | o par VAPID (comando do repositório) | `WEB_PUSH_VAPID_PUBLIC_KEY` vazia: "Ligar avisos" some; canal `web_push` desligado | chave privada nos segredos, pública nos configs; prova num celular; `private.set_notification_channel('web_push', true)` |
| Termos do estabelecimento | texto do advogado (item 7) | sem versão publicada, nada é pedido; link escondido | página no ar, `ESTABLISHMENT_TERMS_URL`, `terms publish --kind establishment_terms` |
| Segundo passo do admin | o seu segundo fator | `security_switches.admin_second_step = false` | `catalog.dart mfa enroll`; depois ligar a chave no SQL Editor |
| Segundo passo de dona e gerência | publicação e o Negócios novo no ar | `security_switches.salon_second_step = false` | ligar no SQL Editor; as donas dos pilotos criam o fator no próximo acesso |
| Mapa no cadastro | chaves do Google Maps (item 8) | escolha P1: a Horélia põe o ponto | chave no config e a CSP do Google |
| Functions na nuvem | o token do CI com permissão (item 0) | `second-step` não publicada; o Negócios mostra "Segundo passo indisponível" e a chave `salon_second_step` não é ligada | corrigir o token |

O Firebase da spec 006 **não** é necessário para os avisos no navegador (R9). Isso muda o item 7
de "O que o dono configura fora do código" da spec.

## Dependências de design

As telas desta spec não existem no canvas; o código não inventa layout. As pranchas são no
padrão das NGW-01 a 04 e precisam de aprovação antes das tarefas de tela (lista e estados em
[app.md](contracts/app.md#telas-novas-e-ajustadas-ngw-30-a-ngw-39)).

| Prancha | Bloqueia |
|---|---|
| **NGW-30 Convite**, **NGW-31 Segundo passo**, **NGW-32 Termos do estabelecimento**, **NGW-33 Primeiros passos**, **NGW-34 Dados do salão**, **NGW-35 Acesso da equipe**, **NGW-38 Faixas e menu do painel** (ajuste da NGW-06 da 009), ajustes da **NGW-01** e **NGW-02** | fase 5 |
| **NGW-36 Resumo**, **NGW-37 Avisos no navegador** | fase 6 |
| Bloco "Acesso ao Negócios" na ficha da profissional (prancha da spec 009) | fase 5, junto da 009 |

A NGW-39 (Conta e segurança) e o "Sair de todos os lugares" no app da cliente são ajustes no
padrão existente, revisados pelo orquestrador sem prancha.

## Entre as specs 008, 009 e 010

### O que é compartilhado

| Peça | Dona da peça | Quem usa | Regra |
|---|---|---|---|
| A porta do salão (`require_salon_member`, `establishment_ids_for`, `has_role`) | 010 recria (migration 5) | todas as funções das 005, 007, 008 e 009 | a 008 e a 009 continuam chamando a porta como hoje; não criam porta própria nem conferem papel por fora; a 010 roda as suítes delas no commit da migration 5 |
| `staff_members` e o limite do plano | 009 (cria, edita, desativa) | 010 liga à conta (convite, aceite, tirar acesso) | a 009 não cria convite nem liga conta; a 010 não cria nem edita cadastro, só pelo passo "convidar como profissional nova", que chama a criação da 009; o uso do plano vem de `private.plan_usage`, criada pela 009 |
| `invitations`, `memberships` e papéis | 010 | 008 (quem vê as fichas), 009 (o que cada papel edita) | a 008 e a 009 usam os três papéis de hoje (escolha 2: recepção continua na gerência) |
| `establishments` e `establishments_private` | 010 (dados de cadastro, US-108) | 009 (identidade, fotos, descrição, regras) | colunas separadas: a 010 escreve nome, tipo, documento, endereço, ponto, WhatsApp, e-mail de contato, fuso e endereço na web; a 009 escreve o resto; nenhuma das duas mexe nas colunas da outra |
| `missing_requirements` | 001 e 004 (existe) | 010 mostra; 009 preenche | nenhuma das três muda as 11 chaves; se a 009 criar um requisito novo, avisa a 010 para o grupo dele na lista |
| Casca, menu e navegação do Negócios (`SalonShell`, NGW-06) | **009** cria a casca e o menu | 008 (Clientes, Agendar), 010 (Primeiros passos, Resumo, Equipe, Dados do salão, Avisos e as faixas de versão nova, sem internet, teste e "Trocar de pessoa") | um item por tela, visível por papel; a NGW-38 é um ajuste da NGW-06 com os itens e as faixas da 010 (decisão do orquestrador em 03/12/2026) |
| Lista de primeiros passos (NGW-33) | 010 | aponta para as telas da 009 (serviço, horário, capa, cor, regras) e para a NGW-34 | a 009 entrega cada tela abrível por rota tipada e voltando com o resultado; os nomes das rotas da 009 entram no plano dela |
| Fila de avisos e `dispatch-notifications` | 005, 006 | 010 soma tipos, audiências e o canal `web_push` | a 008 marca "agendado pelo salão" no aviso (quem fez a ação), que a 010 usa para não avisar quem fez |
| `AccessWatch` (conferência de 5 minutos e ao voltar para a aba) | 010 leva para o topo do app | telas das 008 e 009 | as telas novas delas não fazem conferência própria |
| `UnsavedChangesGuard` | **009** cria | formulários das 008 e 010; o `VersionWatch` da 010 consulta | um guarda só (decisão do orquestrador em 03/12/2026): a versão nova não recarrega por cima de um formulário com texto |

### O que cada uma não deve duplicar

- A **009** não faz convite, ligação de conta, tela de acesso nem dados de cadastro do salão
  (está no "fora do escopo" dela); faz o cadastro de profissional e as telas que a lista abre.
- A **008** não faz regra de papel própria para as fichas: usa a porta e o papel `manager` para
  gerência e recepção.
- A **010** não cria telas de serviço, equipe, horário, regras, identidade ou fichas; só aponta.

### Ordem sugerida

**009, depois 008, depois 010**, como o orquestrador supõe, com um ajuste: a migration 5 da 010
(a porta do salão) pode ir antes das telas da 010 e até antes da 008, desde que ligada com
`salon_second_step = false`, porque ela não muda nada para quem já entra hoje e dá à 008 e à 009
a porta final para testar contra. A 010 precisa das telas da 009 para a lista de primeiros
passos ter destino (sem elas, os itens mostram "A Horélia preenche para você", como a spec
prevê); não precisa da 008.

## Decisões técnicas tomadas

Decididas pelo plano, sem pergunta ao dono (o porquê e as alternativas em
[research.md](research.md)).

1. Convite de dona na tabela de convites, com o rascunho sem dona (R1).
2. E-mail do convite pela fila, com o "Copiar link" sempre à mão (R2).
3. Segundo fator pelo TOTP do Supabase, `aal2` e 30 dias no banco, códigos próprios; usar um
   código recomeça o fator (R3).
4. Trava de 5 erros na function `second-step` (R4).
5. Porta do salão com sessão viva, computador do salão em 8 horas, versão mínima e segundo
   passo; "Sair de todos os lugares" pela sessão do Auth (R5).
6. Primeiros passos e motivo da devolução lidos do banco, sem coluna nova (R6).
7. CAPTCHA do projeto com o Turnstile nos três clientes, na ordem de ligar (R7).
8. Destinatários dos avisos decididos na entrega, pelo papel de agora (R8).
9. Web Push padrão com VAPID, sem Firebase, service worker próprio (R9).
10. Versão nova pelo `version.json`, sem recarregar com trabalho em andamento; `min_build` no
    banco (R10).
11. Instalação pelo `beforeinstallprompt` e passo a passo no iPhone; página sem internet (R11).
12. Teste em colunas de `subscriptions`, começando na primeira aprovação (R12).
13. Termos do estabelecimento por salão e versão; nada pedido sem versão publicada (R13).
14. Ferramenta do admin com Turnstile colado e TOTP (R14).
15. Publicação pelo job do ADR-0031, pulado sem o token (R15).

## O que o dono faz fora do código

Nenhuma chave entra no plano, no repositório nem no chat.

1. **Aprovar este plano** e responder P1 e P2
   ([escolhas-do-plano.md](checklists/escolhas-do-plano.md)).
2. **Pranchas** da tabela de [Dependências de design](#dependências-de-design).
3. **Cloudflare**: conta, projeto do Pages, token de publicação e as chaves do Turnstile (com o
   endereço `*.pages.dev` e, depois, o domínio na lista do widget).
4. **Par VAPID**: rodar o gerador do repositório e guardar as duas partes onde a tabela de
   [web-e-avisos.md](contracts/web-e-avisos.md#chaves-nenhum-valor-no-repositório) diz.
5. **Resend** com o domínio de envio, e uma caixa da Horélia para os avisos (`HORELIA_OPS_EMAIL`).
6. **Termos do estabelecimento** com o advogado e a página deles.
7. **O seu segundo fator de admin**, antes de ligar `admin_second_step` e antes do primeiro
   convite de dona na nuvem.
8. **O token do CI** com a permissão das functions (ORQUESTRADOR 4, item 0), para a
   `second-step` ir ao ar.
9. **Aparelhos** para o roteiro: um Android com Chrome, um iPhone com iOS 16.4 ou mais novo e um
   computador com Edge.

## Contradições e ajustes em outros documentos

Pontos em que o plano segue a decisão mais nova; quem ajusta os documentos de fora desta pasta
é o orquestrador.

| Documento | O que diz | O que o plano faz |
|---|---|---|
| esta spec, "O que o dono configura", item 7 | a chave do push na web no projeto do Firebase da spec 006 | par VAPID, sem Firebase (R9) |
| esta spec, FR-029 | "Sair de todos os lugares" termina as sessões do app da cliente na consulta seguinte | no Negócios, na consulta seguinte; no app da cliente, até 1 hora (o token), porque as leituras da cliente não passam pela porta do salão (R5) |
| esta spec, Key Entities ("Inscrição de avisos no navegador: pessoa, navegador, salão") | inscrição por salão | inscrição da pessoa; o salão é decidido na entrega (R8) |
| spec 001 (convites: "não oferece o papel de dona") | sem convite de dona | convite de dona só do admin (`issued_by_platform`) |
| spec 003 ("Sem CAPTCHA no beta"; "Sair da conta sai só deste aparelho"; Meus dados) | | CAPTCHA no app da cliente; "Sair de todos os lugares" no perfil |
| spec 004 (FR-059 e `admin_import_catalog` com `p_submit`; dona com conta confirmada) | o admin envia e liga a busca; a dona precisa ter conta | a importação não envia; aceita e-mail sem conta e convida |
| spec 005 (T132, job `negocios-web`; conferência de 5 minutos só na agenda) | job pendente; conferência na agenda | o job entra aqui; a conferência sobe para o topo do app |
| spec 006 (canais `email`, `whatsapp`, `push`; `push_devices` só Android) | | canal `web_push` e tabela própria |
| spec 008 e 009 | | as regras da seção [Entre as specs](#entre-as-specs-008-009-e-010) entram nos planos delas |
| ADR-0011 | código por e-mail, sem segundo fator | segundo fator para dona, gerência e admin (ADR-0038) |
| ADR-0031 | CSP e publicação | acréscimos da CSP, `Cache-Control`, `_redirects` (ADR-0031 atualizado) |
| ADR-0033 | push só Android pelo Firebase | Web Push no Negócios pelo protocolo padrão (ADR-0040) |
| `docs/architecture/ARCHITECTURE.md` (3.1, 5, 13) | 2FA para "dona e gerência"; hospedagem | confirmado; porta do salão; Web Push |
| `docs/engineering/chaves-e-segredos.md` | | `TURNSTILE_SITE_KEY`, `TURNSTILE_PAGE_URL`, `WEB_PUSH_VAPID_*`, `WEB_PUSH_SUBJECT`, `ESTABLISHMENT_TERMS_URL`, `HORELIA_OPS_EMAIL` |
| `CLAUDE.md` (seções 2, 3, 5, 13) | | estado; Web Push na tabela da stack; comandos novos da ferramenta e o gerador VAPID; segundo fator e CAPTCHA |

## Pendência do registro das respostas

O primeiro passo pedido a esta frente era registrar na spec as 8 respostas do dono (trocar cada
"(a confirmar com o dono: escolha N)" pela regra e escrever "Respondido em 02/12/2026: A" em
cada escolha). A edição foi barrada pela checagem de permissão da sessão, porque a resposta
chegou repassada pelo orquestrador, não digitada pelo dono nesta sessão. A spec ficou como estava.
O registro é feito pelo dono ou pelo orquestrador; nenhuma regra do plano muda, porque a spec já
está escrita com a opção A.

## Rastreio dos requisitos

| Requisitos | Onde |
|---|---|
| FR-001 a FR-005 | migration 2; `dispatch-notifications` (`invitation_sent`); NGW-30; ferramenta (`salon create`, `salon invite-owner`) |
| FR-006, FR-007 | migration 6; NGW-32 |
| FR-008 a FR-013 | migration 4; NGW-33 |
| FR-014, FR-015, FR-018, FR-021 | migration 2; NGW-35 |
| FR-016, FR-017 | migration 5 (porta); rotas e itens de menu por papel (NGW-38, ajuste da NGW-06); `184` |
| FR-019, FR-020 | papéis da spec 001 pela porta; `AccessWatch` |
| FR-022 | ações novas do `audit_log` em cada migration |
| FR-023 a FR-027 | migration 5; `second-step`; NGW-31; ferramenta (`login`, `mfa`) |
| FR-028, FR-029 | migration 5; `BrowserSessionStorage`; NGW-01, NGW-38, NGW-39 |
| FR-030 | `horelia_auth` (`captchaToken`); Turnstile no Negócios, no app da cliente e na ferramenta |
| FR-031 a FR-035 | migration 7; NGW-36 |
| FR-036 a FR-038 | `_headers`, `_redirects`, job `negocios-web` |
| FR-039 | `manifest.json`, `InstallPrompt`, NGW-38 |
| FR-040, FR-041 | `VersionWatch`, `min_build`; `push-sw.js` com `offline.html` |
| FR-042 a FR-046 | migration 8; `_shared/web_push.ts`; `push-sw.js`; NGW-37 |
| FR-047, FR-048 | porta e convites (migrations 2 e 5); faixas da NGW-38 |
| FR-049 | migration 2 (tarefa de retenção) |
| FR-050, FR-051 | migration 9; `account-cleanup` |
| FR-052, FR-053 | todas as telas ([app.md](contracts/app.md)) |
| FR-054 | RLS sem GRANT; `070`, `188` |
| FR-055 a FR-058 | migration 3; NGW-34 |
| FR-059 a FR-062 | migration 2; NGW-35 e o bloco na ficha da 009 |
| SC-001, SC-002 | E70; medição no beta (5 primeiros salões) |
| SC-003 | `180` a `188` |
| SC-004 | fila a cada minuto; E70 com o Mailpit |
| SC-005 | `184`; E71 |
| SC-006 | `184`; E72 |
| SC-007 | E72 (computador do salão) |
| SC-008 | `188`; E74; roteiro nos aparelhos |
| SC-009 | E73 |
| SC-010 | teste do CAPTCHA com a chave que falha; E75 |
| SC-011 | revisão de acessibilidade das NGW-30 a 39 |
| SC-012 | `181` |
| SC-013 | `182` |

## Complexity Tracking

Nenhuma violação da constitution a justificar.
