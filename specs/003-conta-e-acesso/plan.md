# Implementation Plan: Conta e acesso de verdade no app Cliente

**Branch**: `003-conta-e-acesso` (sem branch do Spec Kit: trunk-based) | **Date**: 23/11/2026 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/003-conta-e-acesso/spec.md`

**Status**: aprovado pelo dono em 24/11/2026, com a recomendação de cada pergunta (P1 a P9).

## Summary

A spec troca a entrada de demonstração pela de verdade no app Cliente, sem redesenhar as
telas da V2. É uma fatia vertical com banco, duas Edge Functions e app.

- **Entrar**: código de 6 dígitos por e-mail (Supabase Auth com o Resend como SMTP), Google
  com a janela do Android e, numa fase própria, Apple no iPhone. Mesmo e-mail, mesma conta.
- **Cadastro**: completa nome e celular no perfil que a spec 001 já cria com a conta.
- **Sessão**: guardada no armazenamento seguro, abre sem internet, volta para a tela que
  pediu a conta. Quando o servidor encerra, o app avisa uma vez e segue como convidada.
- **Sair**: na hora, neste aparelho, sem confirmação.
- **Excluir**: dentro do app, com o código do e-mail na folha final. A função do banco
  apaga a conta de login e anonimiza o perfil, numa transação só. Vínculos, organizações,
  convites, papéis e histórico dos salões ficam, apontando para o perfil anônimo. Quem é a
  única dona ativa de um salão em funcionamento é recusada antes de gastar um código.
  PostHog e Apple são avisados depois, com repetição até dar certo.
- **LGPD e Marco Civil**: aceite versionado dos Termos e da Política, pedido de cópia
  registrado, registros de acesso por 6 meses depois da exclusão. Nenhum dado pessoal em
  logs, Sentry ou PostHog.
- **Demonstração**: conta e entrada saem dela em todos os builds (Q1). Os salões, horários e
  agendamentos continuam de demonstração até as specs 004 e 005, por uma ponte que copia a
  sessão real para eles.

Decisões técnicas em [research.md](research.md) (R1 a R25, com os rascunhos dos ADRs);
tabelas e o que a exclusão faz com cada dado em [data-model.md](data-model.md); funções do
banco, Edge Functions, configuração do Auth e o que o app vê em [contracts/](contracts/);
como validar em [quickstart.md](quickstart.md).

## Technical Context

**Language/Version**: Dart 3 e Flutter do `.fvmrc` (3.47.9) no app; SQL e PL/pgSQL no
Postgres 17 do Supabase; TypeScript no Deno 2 das Edge Functions.

**Primary Dependencies**:
- já no projeto: `supabase_flutter`, `flutter_secure_storage`, `flutter_bloc`, `get_it`,
  `go_router`, `freezed`, `posthog_flutter`, `sentry_flutter`; `pg_cron` e `pgmq` no banco;
- novas, cada uma com ADR (research, "Dependências novas"): `google_sign_in`,
  `sign_in_with_apple` (fase Apple), `crypto`, `shared_preferences`, `url_launcher`,
  `patrol`; nas functions, `zod` e `supabase-js`; no banco, a extensão `pg_net` e o Vault.

**Storage**:
- Postgres: `public.profiles` ganha colunas; tabelas novas no schema `private`, fora da API.
- Auth do Supabase: contas, formas de entrar, sessões e códigos.
- No aparelho: armazenamento seguro (sessão) e `shared_preferences` (marcas que não são
  segredo).

**Testing**: pgTAP (`npx supabase test db`), `deno test`, `test`, `mocktail`, `bloc_test`,
`flutter_test`, `alchemist` (só se um componente mudar) e Patrol no emulador Android contra
a pilha local, lendo o código no Mailpit.

**Target Platform**: Android (flavors `dev` e `stg`) agora; iPhone na fase Apple; prévia
web só com o código por e-mail. Backend: o projeto único do Supabase em São Paulo, no papel
de staging (ADR-0021).

**Project Type**: app móvel + banco + Edge Functions (fatia vertical).

**Performance Goals**:
- SC-001: código até o Início em menos de 2 minutos; Google ou Apple em menos de 1 minuto.
- A pré-requisição custa uma busca por chave primária em cada chamada.

**Constraints**:
- regra crítica no banco: a exclusão e a recusa da dona única são do Postgres, não do app;
- tudo ou nada na parte da Horélia (FR-029);
- nenhum segredo no app;
- código de 6 dígitos, 10 minutos, um a cada 60 s;
- funciona sem internet depois de entrar;
- plano gratuito do Resend (100 e-mails por dia);
- cerca de 2.000 minutos de CI por mês.

**Scale/Scope**:
- banco: 6 migrations (5 agora e 1 na fase Apple), 5 tabelas novas (4 agora e 1 na fase
  Apple), 5 colunas novas, 4 funções para o app, 3 para a `service_role`, 1
  pré-requisição, 2 trabalhos agendados, 5 arquivos pgTAP novos e 4 ampliados;
- 2 Edge Functions;
- app: 3 repositórios reais no lugar dos de demonstração, cerca de 8 ViewModels mudados e
  11 cenários de E2E.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano cumpre | Situação |
|---|---|---|
| I. Isolamento | Nenhuma tabela nova tem `establishment_id`: são da conta ou da plataforma, como `profiles` (ADR-0005). Todas têm RLS ligada, nenhum `GRANT` para a API e teste pgTAP de que a API não as alcança. A exclusão de alguém do Salão A é provada sem efeito nas linhas do Salão B (`091`). | ok |
| II. Regra crítica no banco | A exclusão inteira, a recusa da dona única, a exigência do código recente, o aceite dos termos e o pedido de cópia são funções do banco; o app só chama. A exclusão pelo painel passa pelo mesmo trigger. | ok |
| III. Teste junto | Cada migration com o seu pgTAP no mesmo commit; cada function com `deno test`; cada ViewModel com `bloc_test` em todos os estados; os casos da 4.5 do `WORKFLOW.md` por ação; 11 cenários de E2E. | ok |
| IV. Spec antes do código | Spec aprovada em 23/11/2026. Este plano espera a aprovação; o que a spec não resolve virou pergunta (P1 a P9), sem regra inventada. | ok |
| V. Dinheiro, tempo e idioma | Sem dinheiro. Datas do servidor em `timestamptz`; validade do código e da sessão decididas pelo servidor, nunca pelo relógio do aparelho. Código, banco e commits em inglês; textos no ARB pt-BR. | ok |
| VI. Experiência completa e acessível | Toda ação com carregando, sem conexão e erro (FR-038); avisos com os componentes do DS-06; campo de código com leitor de tela e a contagem anunciada só no início e no fim; fonte em 2× nas telas mudadas e na folha final; área de toque de 48. | ok |
| VII. Segurança e privacidade | Só a chave publicável no app. Sessão no armazenamento seguro. Nenhum dado pessoal em logs, Sentry e PostHog (R19). Exclusão que anonimiza e prova (FR-031). Segredos só nos segredos das functions e no Vault. Token da Apple cifrado. Permissões (vínculos, papéis) auditadas na exclusão. | ok |
| VIII. Mudança controlada | 6 migrations versionadas, cada uma no seu commit; dependências novas com dois ADRs (rascunhos no research); a fase Apple só liga com a conta da Apple. | ok |
| IX. Simplicidade | Reaproveita o fluxo do código para a reautenticação; um trigger serve a todos os caminhos da exclusão; uma pré-requisição em vez de checagem em cada função; as functions só fazem o que exige chave secreta. O que sobra (Sentry nas functions, cópia automática, CAPTCHA) fica de fora com gatilho escrito. | ok |

Reavaliado depois do desenho (data-model e contratos): continua tudo ok. O único desvio de
documento normativo é o Sentry nas Edge Functions, adiado (research R24), listado em
[Contradições e ajustes](#contradições-e-ajustes-encontrados).

## Project Structure

### Documentation (this feature)

```text
specs/003-conta-e-acesso/
├── spec.md
├── plan.md                    # este arquivo
├── research.md                # R1 a R25, dependências e rascunhos do ADR-0026 e do ADR-0027
├── data-model.md              # colunas, tabelas, o que a exclusão faz com cada dado, ciclos
├── quickstart.md              # como validar: banco, functions, app, E2E, aparelhos, nuvem
├── contracts/
│   ├── rpc.md                 # funções do banco, pré-requisição, códigos e pgTAP
│   ├── edge-functions.md      # account-cleanup e apple-link
│   ├── auth-config.md         # Supabase Auth, Resend, Google, Apple, Vault, segredos
│   └── app.md                 # interfaces, falhas, eventos, rotas, aparelho, testes
├── checklists/                # requirements.md e conta-e-privacidade.md (da spec)
└── tasks.md                   # /speckit-tasks (não faz parte deste plano)
```

### Source Code (repository root)

```text
supabase/
├── migrations/                # 6 novas, na ordem da seção "Banco"
├── functions/
│   ├── deno.json              # versões fixadas (zod, supabase-js)
│   ├── _shared/               # erro, log sem dado pessoal, segredo em tempo constante, cliente
│   ├── account-cleanup/       # index.ts, handler.ts, handler_test.ts
│   └── apple-link/            # fase Apple
├── templates/access-code.html
├── tests/database/            # 090 a 094 novos; 000, 001, 020 e 060 ampliados
└── config.toml                # Auth (código, limites, modelos), functions

apps/cliente/
├── config/*.example.json      # GOOGLE_WEB_CLIENT_ID, GOOGLE_IOS_CLIENT_ID, TERMS_URL, PRIVACY_URL
├── android/app/build.gradle.kts   # assinatura do stg pela chave fixa, se existir
├── lib/app/
│   ├── demo/demo_session_bridge.dart  # sessão e perfil reais para os dados de demonstração
│   ├── demo/demo_panel.dart           # sem a troca de sessão
│   ├── observability/                 # identify/reset; filtro do Sentry
│   └── shell/                         # aviso de sessão terminada
├── lib/features/auth/
│   ├── domain/                # AuthSession.needsProfile, SignInOutcome, ClientProfileDraft
│   └── data/                  # serviços (Supabase, Google, Apple, aparelho) e repositórios reais
├── lib/features/profile/
│   ├── domain/                # resumo com recusa, DataCopyRequest, deleteAccount(code)
│   ├── data/                  # SupabaseAccountRepository
│   └── ui/                    # folha final da exclusão; pedido de cópia
├── lib/l10n/app_pt.arb        # textos novos, num bloco só
└── integration_test/          # Patrol (E1 a E11)

packages/
├── horelia_core/              # ConflictCodes novos; PersonName.maxLength 120
└── horelia_data/              # erros novos do Auth; detectSessionInUri desligado

.github/workflows/
├── checks.yml                 # job functions (deno)
├── main.yml                   # job functions-deploy; chave fixa do stg no APK
└── e2e.yml                    # novo, sob demanda (P8)
```

**Structure Decision**:
- a estrutura do `CLAUDE.md` (seção 4) e o MVVM por feature (ADR-0024);
- as features `auth` e `profile` já existem e só ganham a camada `data` real;
- as Edge Functions estreiam a pasta `supabase/functions/`;
- nenhuma feature nova e nenhum pacote novo no workspace.

## Desenho em uma página

```mermaid
sequenceDiagram
  participant App
  participant Auth as Supabase Auth
  participant DB as Postgres
  participant Cron as pg_cron + pg_net
  participant EF as account-cleanup
  App->>Auth: signInWithOtp(e-mail da conta)
  Auth-->>App: e-mail com o código (Resend)
  App->>Auth: verifyOtp(código)
  Auth-->>App: sessão nova (amr: código, agora)
  App->>DB: delete_my_account()
  DB->>DB: confere amr de até 10 min
  DB->>DB: delete from auth.users
  DB->>DB: trigger: erase_account (recusa dona única; vínculos, papéis, convites, perfil anônimo, registros de acesso, registro da exclusão)
  DB-->>App: deleted_at
  App->>App: sai neste aparelho, limpa tudo, PostHog reset, Entrar
  Cron->>EF: a cada 10 min, se há pendência
  EF->>DB: claim_account_cleanups
  EF->>EF: apaga a pessoa no PostHog; revoga a Apple
  EF->>DB: finish_account_cleanup
```

| Camada | O que entra |
|---|---|
| Banco | colunas de exclusão e aceite em `profiles`; o FK com cascata sai e entra o trigger da exclusão; termos versionados; pedidos de cópia; registro da exclusão; registros de acesso por 6 meses; pré-requisição; trabalhos agendados |
| Edge Functions | `account-cleanup` (PostHog e Apple, com repetição); `apple-link` (fase Apple) |
| Auth | código de 6 dígitos, 10 min, 60 s; limites; um modelo de e-mail só; Resend; Google; Apple na fase própria |
| App | três repositórios reais; sessão nova (`needsProfile`, aviso de sessão terminada); folha final com código; pedido de cópia; links legais; ponte para os dados de demonstração; privacidade no Sentry e no PostHog |

## Banco: o que muda sobre a spec 001

Cada migration é um commit próprio (`feat(db): ...`), com o seu pgTAP, criada com
`npx supabase migration new <nome>`. A ordem existe porque cada uma usa o que a anterior
criou.

| # | Nome | Conteúdo | Teste | Cobre |
|---|---|---|---|---|
| 10 | `add_account_lifecycle_to_profiles` | colunas `terms_*`, `privacy_*` e `deleted_at` em `profiles`; `check` de perfil anônimo; trigger de validação recusa escrita em perfil excluído (`account_deleted`), menos com a marca da exclusão | `020` | FR-007, FR-030 |
| 11 | `add_legal_terms_and_data_copy_requests` | `private.legal_document_versions` com as versões de rascunho; `accept_legal_terms`; `private.data_copy_requests`; `request_data_copy`; `private.account_data_export` | `090`, `000` | FR-007, FR-037 |
| 12 | `add_account_deletion` | **F10**: sai `profiles.id → auth.users on delete cascade`, entra o trigger `before delete on auth.users` (as duas coisas juntas, research R1); `private.erase_account`; `private.account_deletions`; `private.deleted_account_access_logs`; `get_account_deletion_summary`; `delete_my_account`; convites (regra do canal, guarda de salão encerrado, e-mail mascarado no histórico) | `091`, `060`, `000` | FR-028 a FR-034, Q2, Q4 |
| 13 | `add_request_guard_for_deleted_accounts` | `public.guard_request` e `alter role authenticator set pgrst.db_pre_request`, sozinha para ter plano B limpo (R9) | `092`, `000` | FR-024, FR-030 |
| 14 | `add_account_cleanup_jobs` | extensão `pg_net`; `claim_account_cleanups` e `finish_account_cleanup` (só `service_role`); `private.kick_account_cleanup`; `private.purge_expired_access_logs`; os dois trabalhos do `pg_cron` | `093`, `000` | FR-029, FR-030, Q4 |
| 15 | `add_apple_credentials` (fase Apple) | `private.apple_credentials`; `save_apple_credential` (só `service_role`); `claim_account_cleanups` passa a devolver o token cifrado | `094`, `000` | FR-030 (Apple) |

Regras de cada migration:
- tabela nova nasce com `enable row level security` e `GRANT` explícito por papel, que
  aqui é **nenhum** para `anon` e `authenticated`;
- função nova com `GRANT EXECUTE` só para quem chama: `authenticated` nas do app,
  `service_role` nas das functions;
- as guardas do `000_foundation` passam a conferir também as tabelas do `private`;
- `npx supabase db lint --schema public,private --fail-on error` verde.

Os testes que agem como pessoa com código recente usam um helper novo,
`tests.act_as(user_id, amr)`, em `001_helpers`.

**Pontos para a spec 005** (anotado em 03/12/2026, achado F8 da análise da 005): a
migration 11 traz o stub `private.export_agenda_data(p_profile_id)`, que devolve `{}` e
entra na cópia dos dados como `agenda`, e `request_data_copy` recusa o cadastro sem nome
ou celular com `profile_incomplete`, o mesmo código que a spec 005 usa ao marcar. A
migration 12 traz o stub `private.count_upcoming_appointments(p_profile_id)`, que devolve
0 e alimenta o `upcoming_appointments` do resumo da exclusão. A spec 005 recria os dois
stubs (migration `add_account_and_closing_effects`). Os contratos estão em
[contracts/rpc.md](contracts/rpc.md).

**Dependência**: as migrations 10 a 15 vêm depois das 9 da spec 001. A implementação só
começa com a spec 001 na `main`, ou empilhada sobre a branch dela, como o orquestrador
decidir.

## Como as migrations e as functions chegam à nuvem

1. Tudo é escrito e testado no banco local. Na sessão do Claude, o Docker liga com
   `dockerd`; se não subir, a prova fica com o CI, e isso é avisado.
2. A frente trabalha na worktree dela. O orquestrador leva para a `main` só quando a cadeia
   inteira passa no local: todo push na `main` aplica migrations na nuvem, e migration
   aplicada não se edita.
3. No push, o `checks.yml` roda pgTAP, lint e `deno test`. Só se passarem:
   - o job `migrations` do `main.yml` lista (`--dry-run`) e aplica as migrations;
   - o job novo `functions-deploy` publica as functions;
   - os dois usam as credenciais do Environment `staging`. Sem elas, só avisam.
4. O Claude nunca roda `supabase db push` nem `functions deploy`.
5. Se a nuvem recusar a migration 12 (trigger em `auth.users`) ou a 13 (pré-requisição),
   ela não fica registrada. O plano B de cada uma (research R1 e R9) entra num commit novo,
   e as anteriores ficam como estão.
6. Depois de aplicado, o dono cadastra os dois segredos no Vault e os segredos das functions
   (lista abaixo, item 7). Sem isso, a exclusão funciona e só os passos externos esperam.

## Supabase Auth, e-mail e provedores

Os valores, onde cada um fica no painel e no `config.toml`, e o que muda antes e depois do
domínio estão em [contracts/auth-config.md](contracts/auth-config.md). Em resumo:

- **Código**: 6 dígitos, 600 s, um a cada 60 s; 30 conferências por IP a cada 5 minutos
  (SC-008 dá 1 em 16.667); 20 e-mails por hora.
- **Confirmar e-mail**: ligado (FR-005). O código é a confirmação, então o convite por
  e-mail da spec 001 vale sem outro passo (SC-011).
- **Modelo de e-mail**: um HTML só, com `{{ .Token }}` e sem link, nos modelos "Confirm
  signup" e "Magic Link"; arquivo em `supabase/templates/`.
- **Resend**:
  - antes do domínio, só o e-mail do dono da conta Resend recebe, e dá para testar tudo
    com ele;
  - depois, domínio com SPF, DKIM e DMARC, remetente "Horélia" e chave restrita ao
    domínio.
- **Google**:
  - cliente web (o `serverClientId`);
  - clientes Android por flavor e por chave de assinatura, com SHA-1;
  - provedor no Supabase só com os identificadores, sem pular o nonce.
- **Apple** (fase própria): identificadores dos apps no Supabase; a chave `.p8` só para a
  revogação; endereço de envio registrado na retransmissão de e-mail da Apple.
- **Links**: nenhum endereço de volta ao app, nenhuma "Redirect URL" (research R23).

## Edge Functions

As duas primeiras do projeto, com `zod`, idempotentes e sem dado pessoal no log. Detalhes
em [contracts/edge-functions.md](contracts/edge-functions.md).

- `account-cleanup`: chamada pelo `pg_cron` com um segredo compartilhado; apaga a pessoa no
  PostHog e revoga a Apple; grava cada resultado; repete com espera crescente.
- `apple-link` (fase Apple): chamada pelo app logo depois da entrada com Apple; troca o
  código de autorização por um token, confere que é a mesma identidade e guarda o token
  cifrado.

O CI ganha o job `functions` (formatação, lint e testes do Deno) e o `functions-deploy`.

## App: o que muda (MVVM, ADR-0024)

O contrato completo está em [contracts/app.md](contracts/app.md).

- **Repositórios reais atrás das mesmas interfaces**:
  - `SupabaseAuthRepository`, `SupabaseProfileRepository` e `SupabaseAccountRepository`
    entram no lugar de `DemoAuthRepository`, `DemoProfileRepository` e
    `DemoAccountRepository`, em todos os builds (Q1);
  - os serviços embrulham o Supabase, o Google, a Apple e o `shared_preferences`;
  - toda chamada ao Supabase passa por `guardSupabase`.
- **O que muda nas interfaces**:
  - `AuthSession` ganha `needsProfile`;
  - as entradas devolvem `SignInOutcome` (com `cancelled`, para fechar a janela sem erro);
  - `AuthRepository` ganha `sessionEnded()` e `abandonSignUp()`;
  - `AccountRepository` ganha `requestDeletionCode()` e `requestDataCopy()`, e
    `deleteAccount` passa a receber o código;
  - sai `AccountDeletion.simulated`.

  O contrato da spec 002 permite acrescentar; o que muda de forma muda junto com o
  ViewModel que usa.
- **Painel de demonstração**: perde a troca "convidada ou com conta" e mantém os cenários
  dos dados que continuam de demonstração. "Recomeçar" não mexe na sessão.
- **Dados de demonstração dos salões até as specs 004 e 005**: a
  `demo_session_bridge.dart` copia a sessão real (com `needsProfile` contando como
  convidada) e o perfil real para o `DemoController`. Os sete repositórios de demonstração
  ficam como estão, e o Início saúda pelo nome de verdade (R17).
- **Sessão**:
  - armazenamento seguro (ADR-0019);
  - restauração sem internet pela marca "cadastro completo" da conta;
  - limpeza do armazenamento seguro na primeira abertura depois de instalar (o Keychain do
    iPhone sobrevive à desinstalação);
  - `detectSessionInUri` desligado;
  - sessão encerrada pelo servidor ou `account_deleted`: o app sai neste aparelho, avisa
    uma vez e segue como convidada (R15, R16).
- **Volta ao ponto de origem**: o `entry_flow.dart` da spec 002 continua igual. As telas que
  dependem da sessão já ouvem `watchSession()` e recarregam.
- **Folha final da exclusão**, com os componentes que já existem (`HBottomSheet`,
  `HCodeField`, botão de perigo):
  - "Excluir minha conta" primeiro olha o resumo: com salão que impede, mostra o aviso
    com os nomes;
  - sem impedimento, pede o código ao e-mail da conta e abre a folha com a contagem de 60
    s;
  - "Sim, excluir" fica desligado até os 6 dígitos; "Manter minha conta" é a ação
    principal;
  - enquanto exclui, a folha trava voltar, gesto e botões (regra 13);
  - sucesso: sai, limpa e vai ao Entrar.
- **Pedido de cópia**: Privacidade → "Baixar uma cópia dos meus dados" registra o pedido e
  mostra o aviso dos 15 dias.
- **Termos e Política**: os nomes no Entrar e em Privacidade viram links (`url_launcher`,
  navegador dentro do app). Sem endereço configurado, abrem o "Em breve" de hoje.
- **Erros**: a tabela "Falhas e o que a tela mostra" do contrato. "Não enviou" e "Muitas
  tentativas" saem do mesmo `rate_limited`, decididos pela ação (R18).
- **Privacidade**:
  - Sentry sem usuário e com filtro de e-mail, telefone, código e token;
  - PostHog com `identify` só pelo id da conta e `reset` ao sair, excluir ou terminar a
    sessão;
  - funil com seis eventos sem dado pessoal (R19).
- **Ajustes pequenos**: `PersonName.maxLength` de 100 para 120 (FR-018, R25); contagem de
  45 s para 60 s numa constante só (FR-010).

## Testes

- **Banco**: os arquivos de [contracts/rpc.md](contracts/rpc.md#testes-pgtap), com a recusa
  da dona única, o caminho do painel, a idempotência e o isolamento entre salões.
- **Functions**: `deno test` com `fetch` e banco falsos (contracts/edge-functions.md).
- **App**:
  - unitários nos repositórios, serviços, mappers, aparelho e filtro do Sentry;
  - `bloc_test` em todos os estados dos ViewModels mudados;
  - widget nas telas, em carregando, sem conexão, erro e sucesso;
  - cobertura de 80% em `domain` e `ui`.
- **E2E (Patrol)**: E1 a E11 do [quickstart.md](quickstart.md#4-ponta-a-ponta-patrol), na
  pilha local, com o código lido do Mailpit. Google e Apple ficam no roteiro manual dos
  aparelhos.
- **Revisão de segurança** antes de ir para a `main`: `/security-review` e a skill
  `supabase-security` (`CLAUDE.md`, seção 14), porque mexe em Auth, RLS e dado pessoal.

### Casos de borda de fluxo (WORKFLOW 4.5)

| Caso | Onde se aplica | Teste |
|---|---|---|
| Voltar durante a ação | conferir código, salvar cadastro, salvar Meus dados, Google e Apple (janela aberta), excluir | widget: com a ação pendente, o botão e o gesto de voltar não fecham; a ação termina e mostra o resultado |
| Toque duplo | Receber código, Enviar código novo, Google, Apple, Concluir, Salvar, Sair, Excluir, Sim excluir, Baixar cópia | ViewModel e widget: uma chamada só ao repositório |
| Controles durante a ação | campos de e-mail, código, nome e celular; "Trocar e-mail"; a caixa "Entendo…"; "Manter minha conta" | widget: desligados até a resposta |
| Falha da ação | e-mail, dígitos, nome e celular continuam depois da falha; a folha da exclusão continua aberta com o código | widget |
| Trocar uma escolha anterior | "Trocar e-mail" no código: volta ao Entrar com o e-mail para corrigir, e o código antigo deixa de valer quando o novo é pedido | widget e E2E (E7) |
| Aberta por link, sozinha | Entrar, código, cadastro, Meus dados, Privacidade, Excluir conta | widget: saída para a rota de origem sem tela embaixo |
| Link com parâmetro ruim | código sem e-mail ou com e-mail inválido; cadastro sem sessão ou já completo; Entrar com conta | widget: vai para o destino da tabela de rotas do contrato |
| Convidada e conta | coração, confirmar agendamento, avaliar, Agendamentos, Favoritos, sino, Perfil, Meus dados, Privacidade, Excluir conta | widget e E2E (E1, E5): convite; depois de entrar, volta à mesma tela recarregada, sem telas de entrada na pilha |
| Disputa de horário | **não se aplica**: nenhuma ação desta spec marca horário | |
| Fuso | **não se aplica** a datas de agenda. A validade do código e da sessão é decidida pelo servidor; a contagem de 60 s usa o `Clock` injetado (`fake_async` no teste) | ViewModel |

## Ordem de entrega

| Fase | Conteúdo | Depende de | Libera |
|---|---|---|---|
| 0 | ADR-0026 e ADR-0027 (dos rascunhos); chaves novas nos `*.example.json`; `PersonName` 120; `ConflictCodes` | aprovação deste plano | tudo |
| 1 | migrations 10 a 14 com pgTAP | spec 001 na base | fases 2 a 6 |
| 2 | `account-cleanup`, job `functions` no CI, `functions-deploy` | fase 1 | passos externos da exclusão |
| 3 | base do app: serviços, `DeviceEntryStore`, repositório de auth real, sessão, ponte de demonstração, painel, Sentry e PostHog | fase 0 | fases 4 a 6 |
| 4 | US-013, US-014, US-015 (convidada, código, cadastro), com E2E E1 a E3 e E7 | fases 1 e 3 | **primeira entrega usável no Android** |
| 5 | US-017 e US-018 (sessão, volta ao ponto, sessão terminada, sair), com E4 a E6 e E10 | fase 4 | |
| 6 | US-019 e US-020 (exclusão com código, Meus dados, pedido de cópia, termos), com E8, E9 e E11 | fases 1, 2 e 5 | exigência das lojas |
| 7 | US-016 Google no Android, com a chave fixa do `stg` | fase 4 e item 5 da lista do dono | |
| 8 | fase Apple: botão, `sign_in_with_apple`, `apple-link`, migration 15, revogação, cliente Google do iPhone | conta Apple e um jeito de compilar para o iPhone (P3) | iPhone |
| 9 | documentos, revisão de segurança, pedidos ao orquestrador | fases 1 a 7 | integração na `main` |

## O que o dono configura fora do código

Em ordem. Cada item diz o que ele bloqueia (CHK038): **dono** (os testes do dono nos
aparelhos), **beta** (pessoas de fora), **iPhone** ou **lojas**. Nenhum item bloqueia a
implementação: o Claude desenvolve e testa tudo na pilha local, com o Mailpit no lugar do
e-mail. Nenhum valor de chave entra no repositório, no chat ou nos documentos: cada um vai
direto no painel indicado.

1. **Levar a spec 001 e depois esta para a nuvem**: autorizar o orquestrador a integrar na
   `main`. Conferir no painel as tabelas, os trabalhos do Cron e o `pg_net`
   (quickstart, seção 7). Bloqueia: **dono**.
2. **Supabase Auth** (Authentication):
   - Email: código de 6 dígitos, 600 s, intervalo de 60 s;
   - Rate Limits: 20 e-mails por hora, 30 conferências;
   - "Confirm email" ligado;
   - anônimo e telefone desligados;
   - colar o modelo `supabase/templates/access-code.html` em "Confirm signup" e em
     "Magic Link", com o assunto do contrato.

   Bloqueia: **dono**.
3. **Resend, antes do domínio**:
   - criar uma chave só de envio;
   - pôr no SMTP do Supabase com o remetente de teste do Resend e o nome "Horélia";
   - os códigos só chegam ao e-mail do dono da conta Resend.

   Bloqueia: **dono**.
4. **Google Cloud**:
   - projeto "Horélia";
   - tela de consentimento com o nome e o e-mail de suporte, uso externo, **em teste**, com
     as contas de teste do dono;
   - cliente web;
   - cliente Android de `br.com.horelia.cliente.dev` com o SHA-1 da chave de debug da
     máquina do dono (`keytool -list -v -keystore ~/.android/debug.keystore`, senha
     `android`);
   - no Supabase, ligar o Google com o identificador do cliente web;
   - no `config/dev.json`, o `GOOGLE_WEB_CLIENT_ID`.

   Bloqueia: **dono** (só o Google).
5. **Chave fixa do APK `stg`**:
   - gerar uma chave de assinatura só para o `stg` e guardar o arquivo e as senhas no
     gerenciador de senhas;
   - pôr nos segredos do Environment `staging` (`ANDROID_STG_KEYSTORE_BASE64` e as
     senhas);
   - criar no Google Cloud o cliente Android de `br.com.horelia.cliente.stg` com o SHA-1
     dela;
   - pôr o `GOOGLE_WEB_CLIENT_ID` nas variáveis do `staging`.

   Bloqueia: **dono** (Google no APK do CI).
6. **PostHog e Sentry** (se as contas já existem):
   - PostHog: ligar "descartar o IP do cliente" e criar uma chave pessoal com permissão de
     apagar pessoas;
   - Sentry: ligar "não guardar IP".

   Bloqueia: **beta**.
7. **Segredos da limpeza**, depois da primeira publicação da function:
   - gerar um valor aleatório e pôr em `ACCOUNT_CLEANUP_SECRET` (Edge Functions → Secrets)
     e no Vault como `account_cleanup_secret`;
   - pôr o endereço da function no Vault como `account_cleanup_url` (SQL Editor, comando no
     README do Supabase);
   - os três segredos do PostHog, se ele estiver ligado.

   Bloqueia: **beta** (sem isso, só os passos externos esperam).
8. **Domínio da Horélia (VIS-11)**, e com ele:
   - Resend com o domínio confirmado (SPF, DKIM, DMARC), remetente do domínio e chave
     restrita a ele no SMTP;
   - "Site URL" do Auth com o domínio;
   - tela de consentimento do Google com domínio autorizado, publicada para uso externo;
   - Termos de Uso e Política de Privacidade publicados num endereço fixo, revisados pelo
     advogado, com os endereços em `TERMS_URL` e `PRIVACY_URL` (config e variáveis do
     `staging`) e uma versão nova por migration;
   - página na web para pedir a exclusão (FR-035, P4);
   - contato da Horélia para a cliente (ajuda, troca de e-mail, cópia e exclusão por fora
     do app).

   Bloqueia: **beta**.
9. **Teste de entrega (SC-002)**: 20 envios para Gmail, Outlook e iCloud (quickstart,
   seção 6). Bloqueia: **beta**.
10. **Fase Apple**, quando houver a conta do Apple Developer Program e um jeito de compilar
    para o iPhone:
    - "Sign in with Apple" nos identificadores do app;
    - chave `.p8` nos segredos das functions (`APPLE_TEAM_ID`, `APPLE_KEY_ID`,
      `APPLE_PRIVATE_KEY`, `APPLE_CLIENT_ID`) e um `APPLE_TOKEN_KEY` aleatório;
    - provedor Apple no Supabase com os bundle IDs;
    - domínio e endereço de envio registrados na retransmissão de e-mail da Apple;
    - cliente iOS do Google, com `GOOGLE_IOS_CLIENT_ID`.

    Bloqueia: **iPhone**.
11. **Lojas** (quando forem abertas):
    - App Store: privacidade do app (e-mail, nome, celular, identificador) e notas para a
      revisão (convidada, ou entrar com Apple ou Google);
    - Google Play: segurança dos dados, endereço da exclusão na web e o SHA-1 da assinatura
      do Play no cliente Android de produção.

    Bloqueia: **lojas**.

### Onde vai cada chave (linhas novas do `chaves-e-segredos.md`)

| Chave | Onde | É segredo? |
|---|---|---|
| `GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID` | `config/<flavor>.json` e variáveis do `staging` | não, vão no app |
| `TERMS_URL`, `PRIVACY_URL` | `config/<flavor>.json` e variáveis do `staging` | não |
| segredo do cliente web do Google | só no painel do Supabase, se ele pedir | sim |
| chave de envio do Resend | só no SMTP do Supabase Auth | sim |
| `ANDROID_STG_KEYSTORE_BASE64` e senhas | segredos do Environment `staging` | sim |
| `ACCOUNT_CLEANUP_SECRET` | segredos das Edge Functions e Vault (`account_cleanup_secret`) | sim |
| `account_cleanup_url` | Vault | não, mas fica junto |
| `POSTHOG_PERSONAL_API_KEY`, `POSTHOG_PROJECT_ID`, `POSTHOG_API_HOST` | segredos das Edge Functions | a chave sim |
| `APPLE_TEAM_ID`, `APPLE_KEY_ID`, `APPLE_PRIVATE_KEY`, `APPLE_CLIENT_ID`, `APPLE_TOKEN_KEY` | segredos das Edge Functions | a chave e o `APPLE_TOKEN_KEY` sim |

## Perguntas para o dono

O plano segue com a recomendação de cada uma até você responder. Trocar depois da
implementação custa uma migration nova ou refazer a parte afetada.

| # | Pergunta | Recomendação | Custo de cada opção |
|---|---|---|---|
| P1 | Quem exclui a conta e é a única dona de um salão **em rascunho** (nunca enviado para análise) é recusada? A spec recusa para qualquer salão, mas, sem o app Negócios, ela não tem como encerrar o rascunho. | **Encerrar o rascunho junto com a exclusão**, com registro no histórico. Salão em análise, aprovado ou suspenso continua recusando. | Recomendado: uma regra e dois testes (cerca de 2 horas). Recusar sempre: zero código, mas ela depende de você mexer no banco. |
| P2 | A spec 001 grava no histórico, que não muda nunca, o e-mail completo de quem foi convidada, e os convites guardam o e-mail. O FR-031 e o SC-005 dizem que, depois da exclusão, o e-mail dela não fica em lugar nenhum. | **Gravar o e-mail mascarado no histórico daqui para a frente** (nenhum convite existe na nuvem ainda), e, na exclusão, **apagar o e-mail** dos convites que ela aceitou e dos pendentes para ela, cancelando os pendentes. | Recomendado: meio dia com testes. Manter: zero código, mas a spec muda (FR-031 e SC-005 passam a listar convite e histórico). |
| P3 | A parte da Apple (botão no iPhone, revogação na exclusão) pode ficar numa entrega separada, quando houver a conta da Apple e um jeito de compilar para o iPhone? | **Sim.** A spec fica entregue no Android, com a fase Apple aberta e a revogação já prevista no banco. | Recomendado: zero agora; a fase Apple leva 1 a 2 dias quando a conta existir. Esperar a Apple: segura a entrega inteira sem ganho no Android. |
| P4 | Pedido de exclusão fora do app (FR-035, o Google Play exige um endereço na web): por onde chega, como confirmar que é a dona da conta e em quanto tempo? | Uma **página no site** explica: mandar e-mail do endereço da conta para o contato da Horélia; você responde para esse endereço pedindo a confirmação; com a resposta, você exclui em Authentication → Users em até **7 dias**. O banco aplica as mesmas regras do app (recusa da dona única, anonimização). | Recomendado: zero código, seu tempo a cada pedido. Formulário na web com código por e-mail: 1 a 2 dias, com a página pública que ainda não existe. |
| P5 | Como você fica sabendo de um pedido de cópia dos dados (prazo de 15 dias)? | **Sem aviso automático no beta.** Uma consulta salva no painel mostra os pedidos abertos; você confere toda semana. | Recomendado: zero. E-mail automático para o contato da Horélia a cada pedido: meio dia, com mais uma chave do Resend nas functions. |
| P6 | Os registros de acesso (data, hora e IP) de quem **ainda tem conta** ficam para sempre no histórico do Auth, junto com o e-mail. | **Guardar só os últimos 6 meses para todas as contas**, no mesmo trabalho diário da Q4. Validar com o advogado. | Recomendado: zero a mais. Guardar sem prazo: zero, contra o dado mínimo. |
| P7 | Quando os Termos ou a Política mudarem, quem já tem a sessão guardada precisa aceitar de novo? | **Não nesta spec.** A versão é gravada a cada passagem pelo Entrar; o aviso de "termos atualizados" entra com a primeira mudança de verdade. Validar com o advogado. | Recomendado: zero agora; o aviso depois, meio dia. Aviso agora: meio dia, sem termos publicados para testar. |
| P8 | Os testes de ponta a ponta (Patrol) rodam toda noite, como prevê o `WORKFLOW.md`? | **Sob demanda e antes de cada release.** | Recomendado: cerca de 25 minutos por vez. Toda noite: cerca de 750 dos 2.000 minutos do mês. |
| P9 | A spec diz que a foto do Google não é guardada, mas o Supabase Auth guarda sozinho o endereço da foto do Google nos dados de login. | **Aceitar**: a Horélia não lê nem copia, e o endereço some com a conta na exclusão. A spec troca a frase para "a Horélia não guarda a foto". | Recomendado: zero. Apagar o endereço a cada entrada, por trigger nas tabelas do Auth: meio dia, mexendo em tabela interna do Supabase. |

Leituras que o plano adota sem perguntar, por já estarem na spec, no `CLAUDE.md` ou na
spec 001:
- reautenticação pelo mesmo código do Entrar, também para quem entra com Google ou Apple;
- salão encerrado não impede a exclusão;
- vínculos de salões encerrados ficam como estão;
- dados de contato do salão são do salão, mesmo quando eram os dela;
- nenhum e-mail de confirmação depois da exclusão;
- sem CAPTCHA no beta, com o gatilho do R10;
- e-mail do código com texto neutro, que serve para entrar e para excluir (R12).

## Contradições e ajustes encontrados

| Onde | O quê | Como o plano resolve |
|---|---|---|
| spec 001 × spec 003 | O histórico grava o e-mail de quem foi convidada em aberto, e nada nele muda; o FR-031 e o SC-005 pedem que o e-mail suma | P2; a máscara pode entrar já na migration da spec 001, se o orquestrador preferir (R5) |
| spec 001 | `profiles.id` apaga em cascata com a conta de login, e as tabelas de equipe barram (F10) | migration 12 (R1) |
| spec 003 (Assumptions) × Supabase | "a foto do Google não é guardada", mas o Auth guarda o endereço dela | P9 |
| spec 003 × `horelia_core` | o FR-018 diz até 120 caracteres; o `PersonName` aceita 100 | sobe para 120 (R25) |
| spec 003 × app | a contagem do código é de 45 s; o FR-010 pede 60 s, igual ao servidor | constante única de 60 s |
| spec 003 × `decisions.md` (lojas) | US-016 e SC-001 incluem a Apple, mas a conta da Apple só vem quando o app estiver pronto | P3 |
| spec 002 | FR-005 e SC-005 ("nada sai do aparelho") deixam de valer para conta e entrada (Q1) | pedido ao orquestrador: nota na spec 002 |
| spec 003 (FR-029, SC-005) × desempenho | copiar e apagar os registros de acesso do Auth na transação da exclusão faz uma busca sem índice no histórico do Auth (cerca de 6 s com 2 milhões de linhas, perto do limite de 8 s do app) | revisão de segurança de 24/11/2026: o passo vai para o trabalho diário, e o e-mail dela fica no histórico interno do Auth por até 24 horas (research R6); o orquestrador leva ao dono a frase do FR-029 e do SC-005 |
| CI | o APK `stg` é assinado com a chave de debug do runner, que muda a cada execução, e o Google nunca funcionaria nele | chave fixa do `stg` (item 5 do dono) |
| `CLAUDE.md`, seção 3 | Sentry previsto nas Edge Functions | adiado para a spec de notificações, com a falha gravada na própria exclusão (R24): o orquestrador confirma com o dono |
| `WORKFLOW.md`, 5.1 | E2E noturno | P8 |
| Supabase (exclusão pelo painel) | o Auth grava um registro `user_deleted` com o e-mail | o trabalho diário limpa (R6) |

## Fora deste plano

- Tudo o que a spec põe fora do escopo: SMS, senha, outras redes, 2FA da cliente, ligar e
  desligar formas de entrar, trocar e-mail no app, foto de perfil, cópia automática, "sair
  de todos os aparelhos", entrada do app Negócios e do painel do admin.
- O que a exclusão faz com agendamentos, lista de espera, favoritos, avaliações,
  notificações e preferências: cada spec traz o seu e acrescenta em `private.erase_account`,
  no resumo e na cópia dos dados (FR-034).
- Sentry nas Edge Functions (R24); CAPTCHA (R10); ligação da conta com a ficha da cliente
  no salão (FR-020, spec de agendamento ou clientes).
- Checagem de versão mínima do app (`ARCHITECTURE.md`, 4.4): sem relação com esta spec.

## Documentos a atualizar na implementação

Não fazem parte deste plano, mas mudam com ele (princípio IV). Os arquivos do orquestrador
são pedidos no relatório da frente.

- `docs/architecture/adr/0026-…` e `0027-…`, a partir dos rascunhos do research.
- `docs/engineering/chaves-e-segredos.md`: as linhas da seção "Onde vai cada chave".
- `docs/architecture/ARCHITECTURE.md`:
  - 4.4: sessão restaurada e aviso de sessão terminada;
  - 5 e 6: `profiles` sem FK para o Auth e com `deleted_at`, mais as tabelas do `private`;
  - 8: `pg_net`;
  - 12: o filtro do Sentry.
- `supabase/README.md`: Vault, segredos das functions, `functions serve`, a consulta dos
  pedidos de cópia e o `account_data_export`.
- Pedidos ao orquestrador:
  - `CLAUDE.md`: comandos do Deno e do Patrol; a regra "toda spec que cria dado do perfil
    acrescenta em `erase_account`";
  - `docs/ROADMAP.md`: EP-01;
  - nota na spec 002 (Q1);
  - `docs/product/decisions.md`: respostas de P1 a P9.

## Rastreio dos requisitos

| Requisitos | Onde |
|---|---|
| FR-001, FR-002 | `AuthRepository.continueAsGuest`, `entry_choice`, convites das telas (contracts/app.md); E1 |
| FR-003 a FR-006 | Auth (contracts/auth-config.md), `SignInViewModel`, `last_sign_in_method`; R13, R14 |
| FR-007 | migrations 10 e 11, `accept_legal_terms`, links (R20) |
| FR-008 a FR-014 | Auth (código, limites, modelo, Resend), `CodeViewModel`, falhas do contrato; R10 a R12, R18; E2, E7 |
| FR-015, FR-016 | `GoogleSignInService`, `AppleSignInService`, rascunho do cadastro; R13, R14 |
| FR-017 a FR-021 | trigger da spec 001, `SupabaseProfileRepository`, `needsProfile`, `abandonSignUp`, `entry_flow.dart`; E2, E3 |
| FR-022 a FR-026 | R15, R16, migration 13, `sessionEnded()`; E4, E5, E10 |
| FR-027 | `signOut` local e a tabela do R16; E6 |
| FR-028 | folha final, `requestDeletionCode`, `delete_my_account` com `amr` (R2) |
| FR-029 a FR-033 | migrations 12 a 14, `account-cleanup`; data-model, "O que a exclusão faz"; `091`, `093`; E8, E9 |
| FR-034 | `get_account_deletion_summary` (agendamentos = 0 até a spec deles) |
| FR-035 | P4; mesmo trigger do painel (`091`, caminho do painel) |
| FR-036 | `SupabaseAccountRepository.getAccount` e `updateAccount` |
| FR-037 | migration 11, `request_data_copy`, `account_data_export`; E11 |
| FR-038, FR-039 | falhas do contrato e a tabela da 4.5 acima |
| FR-040 a FR-042 | R19, eventos do contrato; consentimento só nas preferências (sem mudança) |
| SC-001, SC-002 | roteiro do dono (quickstart, seção 6) |
| SC-003, SC-004 | E4, E5 e os testes de widget de "Convidada e conta" |
| SC-005, SC-010 | `091` e roteiro do dono (busca no painel) |
| SC-006 | R19 (filtro, `Analytics` falso, console das functions, roteiro) |
| SC-007 | Auth sem SMS, Resend gratuito, 20 por hora |
| SC-008 | R10 (conta) |
| SC-009 | tabela da 4.5 acima |
| SC-011 | "Confirm email" ligado; o código confirma; convite da spec 001 sem outro passo (`040` da spec 001 com conta criada pelo código) |

## Complexity Tracking

Nenhuma violação da constitution a justificar. A pré-requisição da API (R9) e os
trabalhos com `pg_net` (R7) são as duas peças novas de infraestrutura; cada uma tem motivo,
alternativa e plano B no research e entra por ADR (ADR-0027).
