# Horélia: guia do projeto para o Claude Code

> Este arquivo é carregado em toda sessão. Ele é normativo e curto de propósito:
> o que está aqui o agente segue sem perguntar. Detalhes ficam nos documentos
> listados em [Mapa de documentos](#18-mapa-de-documentos).
> Itens marcados **(provisório)** ainda dependem de confirmação do dono do produto
> e estão rastreados em `docs/product/decisions.md`.

---

## 1. Produto em 30 segundos

**Horélia: "Beleza no seu tempo".** Marketplace + SaaS de agendamento para serviços
de beleza com foco feminino (cabelo, unhas, cílios, sobrancelhas, maquiagem, tranças,
depilação, laser, estética facial e corporal, massagem, podologia, micropigmentação,
bronzeamento, visagismo). Harmonização e injetáveis estão **fora** do escopo.

- **Para a cliente:** encontrar e agendar qualquer serviço de beleza com profissionais
  de confiança, no tempo dela.
- **Para o negócio:** agenda cheia, menos faltas, gestão completa num só lugar e
  automação que acaba com o agendamento manual por WhatsApp.
- **Modelo:** marketplace (descoberta) + SaaS de gestão desde o lançamento. Receita da
  Horélia = **assinatura mensal do estabelecimento**, em 4 planos: Botão (R$ 49, 1
  profissional), Flor (R$ 79, até 3), Buquê (R$ 99, até 5) e Jardim (R$ 149, ilimitado).
  No MVP eles só diferem em profissionais ativos e franquia de WhatsApp; o resto é
  liberado em todos. Teste de 30 dias sem cartão. Sem taxa sobre pagamentos, sem comissão
  sobre cliente nova e sem destaque pago no MVP. Detalhes em `docs/product/planos.md`.
- **Meta de 6 meses:** 25 estabelecimentos e 1.500 agendamentos por mês.
- **Comunicação feminina, acesso aberto:** qualquer pessoa pode agendar; o foco feminino
  está na marca, no catálogo e no tom de voz ("bem-vinda", "convidada").
- **Lançamento:** beta fechado por convite só em Santo Antônio da Platina (PR); Jacarezinho
  e a região entram depois, e então a abertura nas lojas.
- **Referência de mercado:** AppBarber (app "AppBarber: Cliente" + "AppBarber PRO"),
  adaptado de barbearia para beleza. Ver seção 15.

Dois apps a partir do mesmo monorepo:

| App | Público | Store name |
|---|---|---|
| `apps/cliente` | clientes | Horélia |
| `apps/negocios` | dona, profissional, recepção | Horélia Negócios (no beta, só na web; lojas depois: ADR-0013) |

Mais o painel da plataforma (admin Horélia) e a página pública do estabelecimento
(link da bio), ambos definidos em `docs/architecture/ARCHITECTURE.md`.

## 2. Estado atual

- **Fase:** spec 002 entregue (as 60 telas V2 do app da cliente navegáveis com dados de demonstração, fluxos A a F, com as regras de fluxo 13 a 17); spec 001 (tenancy) aplicada no projeto da nuvem em 23/11/2026; spec 003 (conta e acesso de verdade: código por e-mail, cadastro, Meus dados, cópia dos dados e exclusão) com o banco na nuvem e o app na `main` desde 26/11/2026, faltando o Google (espera o projeto no Google Cloud) e a Apple; spec 004 (catálogo e equipe) com o banco, a ferramenta de importação e o app na `main` desde 26/11/2026 (o mapa de verdade do Descobrir está na `main` para Android desde 03/12/2026 e espera a chave do Google Maps do dono e a prova no celular; iPhone e web depois); spec 005 (agenda e agendamento) com o banco na nuvem e os dois apps na `main` desde 27/11/2026: agenda da cliente e Horélia Negócios na web, ainda sem validação no aparelho; spec 006 (push no Android e preferências; spec, plano e tarefas aprovados em 01/12/2026) com o banco na nuvem desde 02/12/2026 e as funções e a primeira rodada do app na `main`: os pacotes do Firebase e a ligação do envio esperam a prova no celular do dono (ADR-0033), o canal push fica desligado até lá, as funções ainda não foram publicadas (o token do CI não tem a permissão) e o Sentry das functions espera o DSN (ADR-0034); spec 007 (favoritos e avaliações) com spec, plano e tarefas aprovados em 01/12/2026, as pranchas aprovadas em 02/12/2026 e o banco na nuvem desde 02/12/2026; funções, ferramenta do admin, favoritos de verdade no app e as avaliações do salão no Horélia Negócios na `main`; as telas de avaliar um atendimento e de ver as avaliações de um lugar na `main` desde 02/12/2026 (as fotos esperam a prova no celular, e o pedido de avaliação na loja espera o pacote); specs 008 a 010 (Horélia Negócios do beta: marcar para a cliente e ficha, serviços e equipe pelo salão, primeiros passos e publicação) aprovadas pelo dono em 02/12/2026, com os três planos aprovados em 03/12/2026 (008 com P1A, P2A e P3A). Da 009 estão na `main` o banco (na nuvem desde 07/12/2026), a trava da ferramenta de importação (`--replace-salon-edits`), as telas de Serviços, Equipe, Horários, Folgas, Regras e identidade com o menu desligado (`SALON_SETTINGS_ENABLED`), o ADR-0037 (fotos pelo `canvas` na web) os cenários E50 a E53 e, desde 15/12/2026, a lista "Para decidir" (NGW-17); faltam o roteiro com as donas e ligar o menu. Da 008 estão na `main` o banco (na nuvem desde 07/12/2026), as funções dos avisos (ainda não publicadas), o Negócios (marcar e encaixar pela recepção, remarcar, clientes e ficha), a parte do app da cliente (etiqueta "Marcado pelo salão", os avisos na lista e a tela "Juntar histórico") e os cenários E60 a E63 (o E62 e o E63 ainda não rodaram no emulador). Da 010 estão na `main` a prova curta (T006), os ADR-0038, 0039 e 0040, o site do Negócios (`_headers` com a CSP do contrato, `push-sw.js`, `offline.html`, `turnstile.html` e o `flutter_bootstrap.js` próprio) e o job `negocios-web` do `main.yml`, que só publica com a conta e o token do Cloudflare; desde 15/12/2026, também o banco (na nuvem, revisado pela F94), as funções (ainda não publicadas: token do CI), a ferramenta e o Negócios da 010 (resumo, instalar, avisos no navegador, equipe e segundo passo), com os cenários E70 a E75, e a parte do app da cliente (Turnstile e "Sair de todos os lugares"); faltam as chaves do dono (Cloudflare, Turnstile, Resend, VAPID e domínio). A auditoria de segurança antes do beta (F105, 15/12/2026) teve os achados do banco e do segundo passo corrigidos e na nuvem desde 16/12/2026; faltam os passos do dono (ligar o segundo passo e publicar as funções). O teste de ponta a ponta teve a primeira rodada verde em 02/12/2026 e, com tudo o que está na `main`, teve todos os cenários verdes em 16/12/2026 (o E8, pulado pelo emulador na rodada inteira, passou sozinho). O estado detalhado, as pendências e as próximas frentes estão em `docs/engineering/ORQUESTRADOR.md`. A abertura oficial já está no app: splash animada desde o primeiro quadro e a tela de entrar escolhida (foto no alto, nome "Horélia" na folha branca), sem as três telas de boas-vindas.
- **Design:** todas as telas do app da cliente estão na V2, com design system (DS-00 a DS-06) e cópia no Figma. As telas do salão na web (NGW-01 a 04) foram aprovadas em 26/11/2026. Fases e próximas specs em `docs/ROADMAP.md`.
- **Repositório:** `github.com/luiggji/app_horelia` (monorepo).
- **Time:** um desenvolvedor (o dono) + Claude Code.
- **Foco imediato:** app **Cliente** completo, no nível do AppBarber: Cliente. O app
  Negócios nasce funcional e simples (o suficiente para o beta), roda no navegador durante
  o beta e vai para as lojas depois (ADR-0013).
- Roadmap e checklist da fase: `docs/ROADMAP.md`.

## 3. Stack

| Camada | Escolha | Status |
|---|---|---|
| Mobile | Flutter (stable fixado via `.fvmrc`) + Dart 3 | decidido |
| Estado | `flutter_bloc` (Cubit) | decidido |
| DI | `get_it` (registro manual por feature em `<feature>_di.dart`) | decidido |
| Rotas | `go_router` + `go_router_builder` (rotas tipadas) | decidido |
| Modelos | `freezed` + `json_serializable` | decidido |
| Backend | Supabase: Postgres 17, Auth, Storage, Realtime, RPC, Edge Functions (Deno/TS), `pg_cron`, `pgmq` | decidido |
| API Node (NestJS) | **fora do MVP**; Edge Functions cobrem integrações (ADR-0004) | decidido |
| Admin Horélia | Flutter Web, no mesmo workspace | decidido |
| Negócios no beta | Flutter Web, o mesmo código do app, instalável na tela inicial, publicado no Cloudflare Pages pelo job `negocios-web` (ADR-0031); Android e iOS depois do beta (ADR-0013) | decidido |
| Web pública (Next.js) | página do estabelecimento para o link da bio, **depois do MVP** | decidido |
| Monorepo | Dart pub workspaces + Melos | decidido |
| Push | Firebase Cloud Messaging (só push, sem Analytics), mensagens só de dados mostradas pelo app com `flutter_local_notifications`; Android desde a spec 006, iPhone depois (ADR-0033). No Negócios na web, Web Push padrão com a chave VAPID e o service worker próprio `push-sw.js`, sem o Firebase (ADR-0040) | decidido |
| Erros | Sentry no app e, a partir da spec 006, nas Edge Functions (`@sentry/deno`, lista branca de campos, projeto próprio; ADR-0034) | decidido |
| Analytics e flags | PostHog | decidido |
| Mapas | Google Maps + Places; distância com PostGIS | decidido |
| Busca | Postgres FTS (`unaccent`, `pg_trgm`) + PostGIS | decidido |
| Login | Supabase Auth: Google, Apple (só no iPhone) e código por e-mail; sem SMS (ADR-0011). Segundo fator TOTP para dona, gerência e admin no painel (ADR-0038). Verificação de entrada com o Turnstile no pedido do código (ADR-0039) | decidido |
| E-mail | Resend (plano gratuito no início; envia também o código de login; templates depois) | decidido |
| WhatsApp | Meta WhatsApp Cloud API (número da Horélia no MVP) | (provisório) |
| Assinatura do estabelecimento | Stripe: Checkout + webhooks, mesmo fluxo já usado no 7BOX (ADR-0009) | decidido |
| Pagamento da cliente no app (sinal, Pix, cartão) | **fora do MVP**: a cliente reserva e paga no salão (ADR-0010) | decidido |
| Região | Supabase `sa-east-1` (São Paulo) | decidido |
| CI | GitHub Actions | decidido |
| Builds de loja | Codemagic **ou** GitHub macOS runners + Fastlane | aberto |

Dependência nova só entra com justificativa registrada em ADR (`docs/architecture/adr/`).

Custo: começamos nos planos gratuitos (Supabase Free, Resend Free). Quando subir de plano
está em `docs/architecture/ARCHITECTURE.md`, seção 13.

## 4. Estrutura do monorepo

```
horelia/
├── CLAUDE.md                  # este arquivo
├── apps/
│   ├── cliente/               # app Flutter da cliente (flavors dev | stg | prod)
│   └── negocios/              # app Flutter do negócio (web no beta, lojas depois): entrar, escolher o salão e a agenda
├── packages/
│   ├── horelia_core/          # Result, AppFailure, Money, tempo/fuso, env, logger (Dart puro)
│   ├── horelia_ui/            # design system: tokens, tema, componentes, ícones
│   ├── horelia_data/          # bootstrap Supabase, tipos gerados, mapeamento de erros, sinais ao vivo (HoreliaRealtime)
│   └── horelia_auth/          # conta e sessão (domínio e dados), usada pelos dois apps (T117 da spec 005)
├── supabase/
│   ├── config.toml
│   ├── migrations/            # única forma de mudar o banco
│   ├── functions/             # Edge Functions (Deno/TS)
│   ├── tests/                 # pgTAP (isolamento entre estabelecimentos é obrigatório)
│   └── seed.sql               # dados de desenvolvimento (estabelecimentos fictícios)
├── specs/                     # Spec Kit: NNN-nome-da-feature/{spec,plan,tasks}.md
├── .specify/                  # Spec Kit: constitution, templates, scripts
├── docs/
│   ├── product/               # PRD, decisões, glossário
│   ├── architecture/          # ARCHITECTURE.md + adr/
│   ├── engineering/           # WORKFLOW.md (git, CI/CD, QA)
│   ├── research/              # engenharia reversa e benchmarks
│   └── references/            # logo, mockups, paleta (arquivos do dono)
├── tools/                     # create_feature.sh, hooks/, quality/ (limite de cobertura e permissões do manifesto Android), design/, ci/ (o que o CI roda em cada push, o preenchimento do `_headers` do Negócios e o `wrangler` fixado em `ci/wrangler`) e catalog_import/ (importação do catálogo e decisões de avaliações pelo admin)
├── pubspec.yaml               # raiz do workspace: lista de pacotes e scripts do Melos
├── analysis_options.yaml      # very_good_analysis para todo o workspace (ADR-0015)
├── .fvmrc                     # versão do Flutter (3.47.9)
├── lefthook.yml               # hooks locais; commitlint.config.mjs ao lado
├── package.json               # só lefthook e commitlint (ADR-0014)
├── release-please-config.json # versões por componente (+ .release-please-manifest.json)
└── .github/                   # workflows/, templates de PR e de issue
```

Regra de extração: uma feature nasce dentro do app. Quando o segundo app precisar dela,
ela sai para `packages/`. Por isso `domain/` é sempre Dart puro, sem Flutter nem Supabase.

## 5. Comandos

Já existem (blocos 1 a 8 do Sprint 0):

```bash
npm install                          # liga os hooks (lefthook + commitlint); precisa de Node 22.12+ e do gitleaks
npx commitlint --from HEAD~1         # confere a mensagem do último commit
gitleaks git --pre-commit --staged   # o mesmo que o hook roda antes do commit
uv tool install specify-cli==1.4.0   # CLI do Spec Kit, só para atualizar as skills /speckit-*
fvm install                          # instala o Flutter do .fvmrc (3.47.9)
dart pub global activate melos       # opcional: o comando `melos` usa a versão do pubspec.yaml da raiz
melos bootstrap                      # resolve as dependências do workspace
melos analyze                        # análise de todos os pacotes; falha em info e warning
melos format                         # formata; `melos run format:check` só confere (CI)
melos test                           # testes de todos os pacotes com test/
melos run test:coverage              # testes com cobertura + limite de 80% (tools/quality/check_coverage.dart)
melos run gen                        # textos do ARB + build_runner (freezed, json, rotas); `melos run gen:check` confere no CI
tools/create_feature.sh <app> <feature>   # gera o esqueleto Clean Architecture
```

App da cliente (em `apps/cliente`, depois de `cp config/dev.example.json config/dev.json`):

```bash
flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json   # emulador ou celular Android
flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=config/dev.json      # só ver as telas, sem emulador
```

Sem o Melos global, use `fvm dart run melos <comando>` (é o que os hooks fazem).

Supabase (CLI 3.2.0 do `package.json`, na raiz; detalhes em `supabase/README.md`):

```bash
npx supabase migration new <nome>    # nova migration em supabase/migrations
npx supabase db start                # Postgres local (precisa de Docker)
npx supabase db reset                # recria o banco local com migrations + seed
npx supabase test db                 # roda pgTAP (inclui as guardas de RLS, search_path e GRANT)
npx supabase db lint --schema public,private --fail-on error
```

Edge Functions (Deno 2, o mesmo do CI; dentro de `supabase/functions`):

```bash
deno fmt --check && deno lint        # formato e lint
deno check --frozen */index.ts       # tipos, com as versões do deno.lock
deno test --frozen --allow-env       # testes com fetch e banco falsos
```

Horélia Negócios (em `apps/negocios`, depois de `cp config/dev.example.json config/dev.json`):

```bash
flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=config/dev.json   # agenda do salão no navegador
flutter build web -t lib/main_dev.dart --dart-define-from-file=config/dev.json       # build da web
```

Testes de ponta a ponta (Patrol; precisam de Docker, emulador Android e `patrol_cli` 4.10.0; passo a passo em `apps/cliente/integration_test/README.md`):

```bash
dart run tools/e2e/bridge.dart       # servidor auxiliar do E2E: SQL e Mailpit só da pilha local
cd apps/cliente && patrol test --flavor dev --dart-define-from-file=config/e2e.json --target integration_test/e1_guest_test.dart
bash tools/e2e/run.sh                # todos os cenários, como o CI; `bash tools/e2e/run.sh <filtro>` roda um só (os E30 a E33 da spec 006 entram com a segunda rodada do app)
bash tools/e2e/run.sh 'e5[0-3]'      # só os E50 a E53 da spec 009 (Negócios no Chrome, sem emulador); `E6` roda os E60 a E69 da spec 008, `E62` um só
bash tools/e2e/run.sh E7             # os E70 a E74 da spec 010 (Negócios no Chrome, com Mailpit, Edge Functions e push falso; README do ponta a ponta)
```

Checagem das permissões do Android (spec 006, ADR-0033; o `main.yml` roda depois do build `stg`):

```bash
bash tools/quality/check_android_permissions_test.sh   # testes da checagem, com os manifestos de exemplo
bash tools/quality/check_android_permissions.sh        # lê o manifesto final do último build stg (ou o caminho passado)
```

Site do Negócios na web (spec 010; o `main.yml` roda no job `negocios-web`):

```bash
bash tools/quality/check_negocios_csp_test.sh   # testes da checagem do _headers
bash tools/quality/check_negocios_csp.sh        # o _headers do repositório (com os marcadores)
node --test tools/quality/push_sw_test.mjs      # o service worker dos avisos e da página sem internet
```

Contrato entre banco e apps, e disputa de horário (pilha local):

```bash
npx supabase db reset && supabase/tests/fixtures/generate.sh   # refaz as respostas de exemplo em supabase/tests/fixtures/rpc
supabase/tests/concurrency/run.sh                              # 10 sessões no mesmo horário: exatamente um vencedor
```

Importação do catálogo (admin, spec 004; dentro de `tools/catalog_import`, passo a passo no README):

```bash
fvm dart run bin/catalog.dart template              # planilha modelo
fvm dart run bin/catalog.dart check --sheet <xlsx> --photos <pasta>
fvm dart run bin/catalog.dart import --env <local|stg> --sheet <xlsx> --photos <pasta> --submit
fvm dart run bin/catalog.dart import --env <env> --sheet <xlsx> --photos <pasta> --submit --replace-salon-edits   # só quando o salão já editou pelo Negócios (spec 009)
fvm dart run bin/catalog.dart reconcile --env <env>  # limpeza diária de fotos soltas (FR-037)
```

Num salão que já editou pelo Negócios, a importação é recusada e nada é gravado, a menos que
venha `--replace-salon-edits` (spec 009, escolha 8A).

A ferramenta entra com código por e-mail e a chave publicável; nunca usa chave secreta.

Até o beta, o app usa o único projeto na nuvem (ADR-0021); a máquina do dono não precisa
de Docker. Na sessão do Claude na nuvem, ligue o Docker com `dockerd` e use as imagens do
Docker Hub (`SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`). Se o Docker não subir, valide
migrations e pgTAP pelo CI e avise que não rodou localmente. O Claude nunca aplica
migration na nuvem.

## 6. App Flutter: regras de arquitetura

MVVM do guia oficial do Flutter, por feature, com Cubit no papel de ViewModel e get_it
(ADR-0024, que atualiza o ADR-0003):

```
lib/
├── app/            # bootstrap, flavors, router, DI raiz, tema
├── features/<feature>/
│   ├── ui/             # views/ (páginas), view_models/ (Cubit + estado selado), widgets/
│   ├── domain/         # entities, repositories (interfaces), use_cases (só quando precisa). Dart puro.
│   ├── data/           # repositories (impl), services (Supabase, APIs, local), models (DTO freezed), mappers
│   └── <feature>_di.dart
└── l10n/           # ARB pt-BR
```

Regras:

1. Dependências apontam para dentro: `ui → domain ← data`. `domain` não importa Flutter, Supabase nem `data`. A View só fala com o ViewModel.
2. O ViewModel (`XViewModel extends Cubit<XState>`) chama o **repositório** direto em leituras e ações simples. **Use case** só quando há regra de negócio, quando junta mais de um repositório ou quando mais de um ViewModel usa a mesma lógica (um por ação, com um `call()` público).
3. Repositórios são a fonte única de cada dado e nunca lançam exceção: retornam `Result<T>` (sealed, de `horelia_core`) com `AppFailure` tipado. Services só embrulham uma fonte externa, sem regra. Chamada ao Supabase passa por `guardSupabase` (`horelia_data`, ADR-0019).
4. Estados do ViewModel são `sealed` + `freezed`: `initial`, `loading`, `success`, `empty`, `failure`. **Toda tela trata carregando, vazio e erro**.
5. Nada de regra de negócio em View ou widget. Nada de Supabase fora de `data/`.
6. DTO ≠ entidade. O mapeamento fica em `data/mappers`.
7. Dinheiro é `Money` (centavos, `int`). Data e hora são `DateTime` UTC + fuso do estabelecimento; nunca use hora local do aparelho para regra de agenda.
8. Textos da interface só via `AppLocalizations` (ARB pt-BR). Código, nomes e comentários em inglês.
9. Cores, fontes, espaçamentos e raios só via tokens de `horelia_ui`. Proibido `Color(0x...)`, `TextStyle(fontSize: ...)` solto ou `EdgeInsets` mágico fora do pacote de UI.
10. Acessibilidade: `Semantics` em ícones e imagens, área de toque mínima 48×48 (ADR-0018), suporte a fonte dinâmica, contraste AA.
11. Navegação só por rotas tipadas do `go_router`. Deep links declarados no router.
12. Configuração por ambiente via `--dart-define-from-file`. O app só conhece URL e chave pública (anon/publishable) do Supabase. **Nunca** a service role.

Regras de fluxo (decisão do dono depois das revisões de 23/11/2026; a lista de testes de
cada uma está em `docs/engineering/WORKFLOW.md`, seção 4.5):

13. **Ação em andamento trava a tela.** Enquanto confirma, salva ou envia, voltar (botão e gesto) e os controles que mudam o pedido ficam desligados até a resposta. Toque duplo não repete a ação. Se a ação falhar, o que a cliente digitou continua lá.
14. **Trocar uma escolha refaz o que depende dela.** Trocar serviço ou profissional limpa o dia e o horário e recarrega a agenda; mudar de mês recarrega os dias. Nada escolhido antes segue adiante sem valer para a escolha nova.
15. **Toda tela abre por link e se vira sozinha.** Tem saída quando não há tela embaixo (`canPop` ou a rota de origem), confere cada parâmetro (dia, serviço, profissional, id) com os dados e trata o que não existe, não é da cliente ou não está no estado certo (cancelado, já avaliado, passado). Data em link só em UTC ou com fuso explícito, nunca no fuso do aparelho.
16. **Conta só quando precisa, e a volta é limpa.** Tela que exige conta, aberta por convidada, convida a entrar e recarrega sozinha quando ela volta logada. O fluxo de entrada devolve para a tela de origem sem deixar telas de login na pilha.
17. **A agenda decide, a tela mostra.** Horário livre, conflito, prazo e mudança de situação são decididos no repositório (no real, no banco). Horário marcado sai da agenda da profissional na hora, e o mesmo horário nunca é marcado duas vezes.

Use `tools/create_feature.sh` para criar features e manter a estrutura idêntica.

## 7. Banco e backend: regras invioláveis

Detalhes e modelo de dados em `docs/architecture/ARCHITECTURE.md`.

1. **Multi-tenant em banco único.** Toda tabela de negócio tem `establishment_id` + RLS.
2. **Toda tabela nova nasce na mesma migration com:** `ENABLE ROW LEVEL SECURITY`, políticas, e `GRANT` explícito por papel (`anon`, `authenticated`). Projetos Supabase novos não expõem tabelas automaticamente na Data API: sem GRANT a tabela não aparece, com GRANT sem RLS ela vaza.
3. **Regra crítica fica no banco**, não no app: criar, remarcar e cancelar agendamento, horários disponíveis, transições de status, retenção de sinal. O app chama RPC; `INSERT/UPDATE` direto em `appointments` é revogado para `authenticated`.
4. **Conflito de agenda é impossível por construção:** `EXCLUDE USING gist` em `agenda_blocks` (profissional × intervalo). Ver ADR-0006.
5. Funções `SECURITY DEFINER` sempre com `SET search_path = ''` e nomes qualificados (`public.tabela`). Valide o chamador dentro da função. Regra de negócio recusada: `RAISE EXCEPTION '<codigo_em_snake_case>'` (o app recebe `ConflictFailure(code)`, ADR-0019).
6. Convenções: tabelas e colunas em inglês e `snake_case`, plural nas tabelas; PK `uuid` (`gen_random_uuid()`); dinheiro em `bigint` `*_cents`; tempo em `timestamptz`; exclusão lógica com `deleted_at`; `created_at`/`updated_at` em toda tabela.
7. Banco só muda por migration versionada em `supabase/migrations/`. Nunca altere pelo Studio em staging ou produção. Migration aplicada não se edita: crie outra.
8. **Isolamento testado:** cada tabela com `establishment_id` tem teste pgTAP provando que um estabelecimento não lê nem escreve dados de outro. Sem o teste, o PR não passa.
9. Auditoria por trigger em agendamentos, pagamentos, políticas e permissões (`audit_log`).
10. Edge Functions: validam entrada (zod), são idempotentes em webhooks (tabela de eventos processados), não logam dados pessoais, usam segredos do Supabase Secrets.
11. Dados sensíveis (anamnese, saúde, documentos) ficam em tabelas próprias com acesso mais restrito e registro de quem leu.
12. **Conta excluída não deixa rastro pessoal** (spec 003, ADR-0027): toda spec que guardar dado da cliente diz o que a exclusão faz com ele e o põe em `private.erase_account`, no resumo da exclusão (`get_account_deletion_summary`) e na cópia dos dados (`private.account_data_export`), com pgTAP. Escrita que devolve acesso a uma conta excluída é recusada com `account_deleted`.

## 8. Design system e UX

Identidade (fonte: questionário do PRD e mockup do dono):

| Token | Hex | Papel |
|---|---|---|
| `raspberry` (Framboesa Sofisticada) | `#B63B64` | ações: botão primário, link, seleção |
| `plum` (Ameixa Suave) | `#6B3B52` | títulos e texto principal |
| `babyPink` (Rosa Bebê) | `#FAD8E2` | fundos de destaque, chips |
| `offWhite` | `#F8F5F2` | fundo |
| `lilac` (Lilás Rosado) | `#C9A1D9` | categorias e detalhes (só decorativo) |
| `taupe` (Taupe Rosado) | `#C9A7A3` | bordas e divisores |

- Contraste: Framboesa e Ameixa passam AA sobre o off-white (~5:1 e ~8:1). **Taupe e Lilás nunca como cor de texto** sobre fundo claro (~2:1).
- Neutros derivados (proposta): `ink` `#45243A` (texto de leitura), `muted` `#7A5A67` (texto de apoio), `surface` `#FFFDFB` (cartões), `line` `#EBDDDC` (divisores).
- Cores de estado (proposta, todas AA sobre fundo claro): sucesso `#2F6B4F` sobre `#E4F0E8`, alerta `#8A5A0B` sobre `#FBF0DC`, erro `#A3262E` sobre `#FBE9E7`.
- Logo: `docs/references/logo/` (`horelia-logo.svg` para fundo claro, `horelia-logo-fundo-escuro.svg`, `horelia-simbolo.svg` para o ícone do app). O símbolo é a versão v3a, entregue pelo dono em 20/11/2026: contorno claro e ponteiros dentro do mostrador, sem atravessar as pétalas. Todas as imagens da marca (kit de design, `horelia_ui`, ícone, favicon e splash) saem dele com `node tools/design/build_brand.cjs`; trocar o símbolo é trocar o SVG e rodar o script. Acabamento de gráfica e versão de uma cor ficam para um designer. Nunca redesenhar nem distorcer o logo no código.
- Marca dentro do app (decisão do dono): nos topos e na tela de entrar aparece só o nome "Horélia", sem o símbolo. O símbolo fica no ícone do app, na splash, no carregamento e no exemplo de notificação.
- Ícone do app: símbolo sobre fundo rosé forte (`roseForte`, escolha do dono; o ameixa foi recusado), ocupando 82% da moldura. O fundo troca numa constante de `tools/design/build_brand.cjs`.
- Rodapé: o último elemento embaixo (botão fixo, folha ou nomes das abas) fica na altura da borda que o celular reserva e nunca a menos de 16 da borda (`HoreliaSpacing.bottomAction(context)`; números em `docs/design/design-system.md`, seção 5c).
- Identidade do salão (decidido, opção B; regras em `DS-02 Identidade do salão`): o salão escolhe **logo, capa, uma cor e uma frase**. No topo do perfil a capa aparece inteira, com o logo (círculo branco com anel na cor do salão), o nome em branco e a frase. **A cor nunca preenche banner, faixa nem área grande:** aparece só em detalhes, como o anel do logo e das fotos da equipe, o marcador das categorias, a borda da resposta do salão nas avaliações, a frase na aba Sobre e um filete no cartão do agendamento. **Botões, seleção, abas, chips e navegação são sempre da paleta Horélia.** As iniciais do salão são escritas na cor dele sobre branco; se a cor não der leitura, o sistema escurece o tom.
- Fonte da verdade visual: telas da **v2** no Claude Design (canvas "Horélia · telas do app da cliente", páginas "V2"; código em `docs/design/fontes/claude-design-v2/`) + tokens em `horelia_ui`. A v1 (Stitch e Claude Design) fica só como referência (`docs/design/curadoria.md`).
- Para ver uma tela como imagem ou comparar com o Flutter: `node tools/design/render_v2.cjs [prefixo]` (PNG em `build/design/v2`; passos em `tools/design/README.md`).
- Tokens e componentes finais: `docs/design/design-system.md` (cor, texto, espaço, raio, sombra e a lista de componentes com seus estados), desenhados nas folhas `DS-00` a `DS-06` da página "V2 · Design system" do canvas. É a especificação do pacote `horelia_ui`.
- Toda tela segue `docs/design/padroes-ux.md` (topo, barra inferior fixa, equilíbrio de cor, chips, estados, tamanho 390 × 844) e a direção de estilo elegante, empoderada e delicada (`docs/design/direcao-visual.md`).
- Carregamento: padrão único em `DS-01 Carregamento` (flor com o ponteiro girando, anel em botões, esqueleto em listas).
- Splash: fundo off-white. A splash do sistema mostra só o fundo, sem o símbolo; o app toca a entrada inteira (a flor abrindo, o ponteiro girando, o nome e a barrinha, 900 ms) desde o primeiro quadro, fica no mínimo 2 s e a primeira tela entra esmaecendo. Escolha do dono: nada de símbolo parado antes da animação.
- Fora da interface da cliente: selo "Verificado", estrelas por profissional, pagamento, botão "Ligar" e emoji.
- Contato com o salão: **link discreto de WhatsApp** na aba Sobre do perfil e no detalhe de um agendamento já marcado. Nunca como botão principal: agendar é sempre pelo app. Chat dentro do app fica para depois do MVP.
- O Stitch tem acesso por MCP (projeto "Mobile App UI Design Flows"). A chave **nunca** vai para o repositório: fica em variável de ambiente da sessão (`STITCH_API_KEY`).
- Tipografia: **Playfair Display** só na marca e em títulos de destaque; **Montserrat** em todo o resto. Fontes empacotadas como asset (não baixar em runtime; golden tests precisam delas).
- Formas: cantos bem arredondados, sombras suaves, botões em pílula.
- Ícones: Phosphor (traço fino, peso regular) + ícones próprios para os nichos. As fontes oficiais da Phosphor ficam no `horelia_ui` e cada ícone é uma constante em `HoreliaIcons` (ADR-0017).
- Fotos reais em tom quente e rosado, com diversidade de tons de pele e tipos de cabelo.
- Movimento sutil: na splash a flor abre e o ponteiro gira; transições suaves; respeitar "reduzir movimento".
- Tema claro no MVP; tokens já preparados para o escuro.
- App Cliente com 5 abas (mockup): **Início, Agendamentos, Descobrir, Favoritos, Perfil**, com a barra sempre fixa. Navegar sem conta ("Continuar como convidada"); login só para agendar, favoritar e avaliar.
- **Mapa dentro do app** na aba Descobrir (lista e mapa), no MVP.
- Frases da marca: "Beleza no seu tempo", "Agende. Cuide. Viva a sua melhor versão.", "Seu tempo também é beleza".

## 9. Fluxo de trabalho: Spec-Driven Development

Nenhuma feature começa sem spec aprovada. Ferramenta: **GitHub Spec Kit**.

```
/speckit-constitution  (uma vez; já existe rascunho em .specify/memory/constitution.md)
/speckit-specify   → spec.md      (o quê e por quê; pt-BR; cenários Dado/Quando/Então)
/speckit-clarify   → perguntas abertas resolvidas
/speckit-plan      → plan.md      (como: banco + app + functions; respeita a constitution)
/speckit-checklist → checklist de qualidade dos requisitos (opcional)
/speckit-tasks     → tasks.md     (tarefas pequenas, ordenadas, com teste)
/speckit-analyze   → consistência entre spec, plan e tasks
/speckit-implement → código + testes
/speckit-converge  → confere o código contra a spec e acrescenta o que faltou em tasks.md
```

Spec Kit 1.4.0 (ADR-0014): os comandos são skills em `.claude/skills/speckit-*`, com hífen.

- **Fatia vertical:** uma spec = um fluxo de ponta a ponta (ex.: "cliente agenda serviço com sinal via Pix": banco + function + app).
- **Aprovação humana:** o dono aprova cada `spec.md` e cada `plan.md` antes de qualquer código.
- **IDs:** épico `EP-NN`, feature `FT-NN`, história `US-NNN`, tarefa `TK-NNN`, requisito `RF-NNN`, ligados aos `FR-xxx`/`SC-xxx` do Spec Kit. Commits e PRs citam o ID.
- Pastas: `specs/NNN-slug/` (ex.: `specs/003-booking-flow/`).
- Specs em português; código, banco, commits e PRs em inglês.

## 10. Git e commits

**Trunk-based, sem GitFlow.** `main` é a única branch longa e está sempre pronta para
gerar build. Detalhes e exemplos em `docs/engineering/WORKFLOW.md`.

- **Até o beta aberto: commits direto na `main`** (decisão do dono, para acelerar o MVP com uma pessoa só). Rede de segurança: hooks locais (format, analyze, commitlint, gitleaks), CI rodando a cada push na `main`, e quebrou, conserta antes de qualquer outra coisa. Branch curta (`<type>/<ID>-<slug>`) só para experimento arriscado.
- **Frentes paralelas:** o Claude pode dividir o trabalho em worktrees, uma branch curta por frente. Só a sessão orquestradora integra na `main` (rebase, sem commit de merge), faz o push e fala com o dono. O orquestrador roda no Fable e as frentes no Opus (decisão do dono). Regras em `docs/engineering/WORKFLOW.md`, seção 2.7.
- **PR com CI obrigatório e squash merge** passa a valer quando entrar a segunda pessoa no código ou quando o beta abrir para salões reais, o que vier primeiro.
- **Autoria:** todo commit sai no nome do dono, como se fosse manual. Configure no clone: `git config user.name "Luiz Felipe Borges"` e `git config user.email` com o e-mail dos commits existentes (`git log -1 --format=%ae`). **Nunca** adicionar `Co-Authored-By`, `Claude-Session` nem menção a IA em commit, PR ou código.
- **Conventional Commits** em inglês, imperativo, minúsculas, até 72 caracteres:
  `<type>(<scope>): <summary>`
  - types: `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `style`, `build`, `ci`, `chore`, `revert`
  - scopes: `cliente`, `negocios`, `ui`, `core`, `data`, `db`, `functions`, `auth`, `booking`, `catalog`, `search`, `notifications`, `payments`, `specs`, `adr`, `design`, `research`, `config`, `ci`, `deps`, `release`
  - mudanças de configuração: `chore(config)`, `build(...)` ou `ci(...)`
  - rodapé: `Refs: US-012, FR-003`; quebra de contrato: `BREAKING CHANGE: ...`
- Um commit = uma mudança lógica, com o teste junto. Migration em commit próprio: `feat(db): add agenda_blocks with exclusion constraint`.
- Nunca: `git push --force` na `main`, commit com segredo, commit que quebra build, `--no-verify`.
- Versão SemVer gerada por release-please a partir dos commits (pré-lançamento em `0.x`).
- Só faça commit ou push quando o dono pedir ou quando a tarefa em andamento já tiver sido autorizada para isso.

## 11. Qualidade: testes, DoR e DoD

Pirâmide (detalhes em `docs/engineering/WORKFLOW.md`):

| Nível | Ferramenta | Obrigatório para |
|---|---|---|
| Unitário | `test`, `mocktail` | use cases, repositórios, mappers, `horelia_core` |
| ViewModel | `bloc_test` | todo ViewModel (Cubit), todos os estados |
| Widget | `flutter_test` | Views: carregando, vazio, erro, sucesso |
| Golden | `alchemist` | componentes do `horelia_ui` |
| Banco | pgTAP | RLS, isolamento, RPCs, constraints, transições de status |
| Functions | `deno test` | handlers e webhooks |
| E2E | Patrol | fluxos críticos: login, buscar, agendar, cancelar, pagar sinal |

- Cobertura mínima **80%** em `domain` e `ui` e nas regras do banco.
- **Definition of Ready:** spec aprovada, critérios Dado/Quando/Então, dependências resolvidas, design ou componente definido, estimativa (Fibonacci).
- **Definition of Done:** critérios atendidos; testes no nível certo passando; `analyze` e `format` limpos; estados de carregando/vazio/erro; casos de borda do fluxo testados (`WORKFLOW.md` 4.5); acessibilidade verificada; textos no ARB; migration com RLS + GRANT + pgTAP; CI verde; spec/ADR atualizados se o comportamento mudou; revisão feita (seção 14).

## 12. CI/CD

GitHub Actions (especificação completa em `docs/engineering/WORKFLOW.md`):

- **PR:** commitlint no título, gitleaks, path filters → Flutter (format, analyze, test, cobertura, golden), Supabase (`db reset`, pgTAP, `db lint`), Functions (`deno fmt/lint/test`).
- **Push na `main`:** tudo acima + build Android `stg` (com a checagem das permissões do manifesto final, `tools/quality/check_android_permissions.sh`, desde a spec 006) + migrations e functions em **staging** + o Negócios na web no Cloudflare Pages (job `negocios-web`, desde a spec 010; sem a conta e o token do Cloudflare, só confere o `_headers` e o `push-sw.js` e avisa) + distribuição interna.
- **Release (tag do release-please):** build `prod` Android/iOS → Play (teste interno) e TestFlight; migrations em **produção** com aprovação manual (GitHub Environment).
- **E2E (`e2e.yml`):** Patrol no emulador Android e o Negócios no Chrome, contra a pilha local do Supabase no runner; manual, sob demanda e antes de cada release (cerca de 50 minutos por execução).
- Hoje existem `checks.yml`, `pr.yml`, `main.yml`, `release-please.yml` e `e2e.yml`. Cada área só roda quando os arquivos dela mudam, comparando com a última execução em que ela mesma passou (roteiro `tools/ci/changes.py`, ADR-0036; repositório privado, cerca de 2.000 minutos por mês), e as ações são fixadas pelo hash do commit (ADR-0022). Onde vai cada chave: `docs/engineering/chaves-e-segredos.md`.

Ambientes: `local` → `staging` → `production`, cada um com seu projeto Supabase. Até o beta, há um só projeto na nuvem, no papel de staging; a produção ganha o seu antes de receber salões reais (ADR-0021, Q23).

## 13. Segurança e LGPD

- Segredos só em Supabase Secrets e GitHub Environments. `.env*` e `config/*.json` reais ficam fora do git (há `config/*.example.json`).
- App segue OWASP MASVS: sessão em `flutter_secure_storage`, sem log de dado pessoal, TLS sempre, ofuscação no build `prod`.
- Login (ADR-0011): **Google**, **Apple** (botão só no iPhone, porque a Apple exige quando há login do Google) e **código de 6 dígitos por e-mail** (Supabase Auth + Resend). Sem SMS e sem senha na primeira versão. No painel do salão, **segundo fator** (TOTP) para dona, gerência e admin, a cada navegador novo e a cada 30 dias (ADR-0038). O pedido do código passa pela verificação do **Turnstile** nos três clientes, ligada no Auth por último, pelo dono (ADR-0039).
- Cadastro da cliente: só nome e celular com WhatsApp (sem CPF, já que não há pagamento no app). O celular não é conferido por código: serve para o salão e para os lembretes. Segundo fator obrigatório no painel web de dona, gerência e admin (ADR-0038).
- Exclusão de conta dentro do app (exigência Apple e Google); anonimiza e guarda o financeiro pelo prazo legal.
- Horélia é **controladora** dos dados da conta da cliente e **operadora** do que o salão registra (ficha, anamnese). (provisório: validar com advogado)
- Consentimento de marketing por canal, separado do cadastro. Foto de cliente só com autorização registrada.
- Sem idade mínima para ter conta e agendar, e sem caixa de idade no cadastro (decisão do dono em 23/11/2026). (provisório: validar com advogado o tratamento de dados de menores)
- Dado de saúde (anamnese) é dado sensível.
- Antes de cada release: revisão de segurança (RLS, chaves, permissões, OWASP) com as skills da seção 14.

## 14. Skills: quando usar cada uma

| Situação | Skill |
|---|---|
| Criar ou evoluir spec, plan, tasks | `anthropic-skills:sdd` + skills `/speckit-*` |
| Decisão técnica com trade-off (vira ADR) | `engineering:architecture` |
| Desenho de sistema, API, modelo de dados | `engineering:system-design` |
| Plano de testes de uma feature | `engineering:testing-strategy` |
| Antes de abrir ou mesclar PR | `/code-review` (diff atual) e `engineering:code-review` |
| Mudança em auth, RLS, pagamentos, dados pessoais | `/security-review` + `anthropic-skills:supabase-security` |
| Auditoria de segurança completa ou pen test (antes do beta e de cada release grande) | `anthropic-skills:security-audit` |
| Telas, componentes, layout | `anthropic-skills:ui-ux-pro-max` (stack Flutter) + `anthropic-skills:frontend-design` |
| Design system e tokens | `design:design-system` |
| Acessibilidade de uma tela | `design:accessibility-review` |
| Microcopy, erros, estados vazios | `design:ux-copy` |
| Figma | `anthropic-skills:figma-design-workflows`. Arquivo "Horélia · App da cliente (V2)" (https://www.figma.com/design/6UWXXucDwVZwoYSscSCEEW), só vitrine. Na conta atual (plano Starter, assento View) o conector permite até 20 leituras por mês; escrever não conta. Leia as telas do repositório, não do Figma (ver `docs/design/README.md`) |
| Engenharia reversa do app de referência | `anthropic-skills:reverse-engineer-anything` (REA) |
| Integração de pagamento | `anthropic-skills:payment-integration` |
| Bug sem causa óbvia | `engineering:debug` |
| Antes de publicar uma versão | `engineering:deploy-checklist` |
| Dívida técnica | `engineering:tech-debt` |
| Documentação técnica | `engineering:documentation` |

A lista não é fechada: use outra skill quando ela servir melhor.

## 15. Engenharia reversa (REA): regras

Plano completo: `docs/research/rea-appbarber-cliente.md`.

- Alvo: **"AppBarber: Cliente"** (App Store id6450795073; versão 6.2.0 observada, splash
  "by Zucchetti") e, como apoio, o "AppBarber PRO". iOS: o app instalado é protegido,
  então usamos gravações de tela. Android: o app roda no emulador (BlueStacks) do dono, e a
  análise é feita numa sessão local do Claude Code, via `adb`.
- **Objetivo:** mapear funcionalidades, fluxos, telas, estados, regras de agenda,
  notificações, permissões e integrações, e com isso alimentar as specs da Horélia.
- **Como usar o que achamos** (dono, 26/11/2026): o que lá é excelente e funciona, a
  Horélia usa, do jeito dela; o que é bom, a Horélia torna excelente; o que é fraco fica de
  fora. E a Horélia cria o que é só dela, sem precisar de referência: o AppBarber é ponto
  de partida, não teto.
- **Limites:** não copiar código, textos, imagens, ícones, marca nem layout proprietário;
  não chamar a API deles nem usar credenciais; a implementação da Horélia é original.
- Toda conclusão separa **observado**, **inferido** e **desconhecido**, com referência à evidência.
- Saída em `docs/research/appbarber/` (achados + mapa de features → decisão Horélia: manter, adaptar, descartar, novo).

## 16. Protocolo do agente

1. Leia a spec da tarefa (`specs/NNN-*/`) e a constitution antes de mexer em código.
2. Se a spec for ambígua ou contradisser este arquivo, **pare e pergunte**. Não invente regra de negócio.
3. Trabalhe em fatias pequenas e verificáveis; rode `analyze`, `format` e os testes afetados antes de declarar pronto.
4. Relate o que foi verificado e o que não foi (ex.: "pgTAP não rodou: sem Docker nesta sessão").
5. Ao tomar decisão técnica nova, registre ADR; ao mudar comportamento, atualize a spec.
6. Mantenha este arquivo atualizado quando comandos, estrutura ou regras mudarem (`docs(config): ...`).
7. Grafia: "Horélia" (com acento) em tudo que a pessoa vê; `horelia` sem acento em domínio, bundle ID, pacotes e código.
   Bundle IDs: `br.com.horelia.cliente` e `br.com.horelia.negocios` (provisório: depende do domínio).

## 17. Glossário

| Termo | Significado |
|---|---|
| Estabelecimento (`establishment`) | o tenant: salão, studio, clínica ou profissional autônoma |
| Profissional (`staff_member`) | quem atende; pode não ter login |
| Cliente (`client`) | ficha da cliente **no** estabelecimento; liga ao `profile` quando ela tem conta |
| Perfil (`profile`) | a conta global da pessoa na Horélia |
| Nicho / tipo de serviço | taxonomia fixa da Horélia; o serviço do salão liga a um tipo |
| Bloco de agenda (`agenda_block`) | intervalo que ocupa a agenda de uma profissional (atendimento, pausa, folga) |
| Sinal | pagamento antecipado parcial para garantir o horário |
| Comanda | fechamento do atendimento: serviços, produtos, desconto, pagamento |
| Falta (no-show) | cliente não compareceu |

## 18. Mapa de documentos

| Documento | Conteúdo |
|---|---|
| `docs/product/decisions.md` | decisões do questionário do PRD: respondidas, assumidas e abertas |
| `docs/architecture/ARCHITECTURE.md` | system design, modelo de dados, fluxos, ambientes, NFRs |
| `docs/architecture/adr/` | decisões de arquitetura (ADR-0001 em diante) |
| `docs/engineering/WORKFLOW.md` | git, commits, PR, SDD, testes, QA, CI/CD, release |
| `docs/engineering/chaves-e-segredos.md` | onde vai cada chave: config do app, GitHub Environments, Supabase |
| `docs/engineering/ORQUESTRADOR.md` | passagem de orquestrador: estado, pendências do dono, decisões abertas, próximas frentes e receitas |
| `docs/engineering/bancada-no-celular.md` | roteiro único da bancada: app no celular, Negócios no Chrome, provas no aparelho e a tabela do resultado |
| `docs/research/rea-appbarber-cliente.md` | plano de engenharia reversa do app de referência |
| `docs/research/appbarber/` | o que já foi observado no AppBarber e o feature map para a Horélia |
| `docs/design/` | processo, kit, curadoria, direção visual, padrões de UX, design system (tokens e componentes) e fontes das telas (v1 e v2) |
| `docs/product/planos.md` | planos, preços, limites, teste, cobrança, atraso e cancelamento |
| `docs/ROADMAP.md` | fases, Sprint 0 e épicos do MVP do app Cliente |
| `.specify/memory/constitution.md` | princípios que nenhuma spec ou código pode quebrar |
| Questionário do PRD (artifact) | https://claude.ai/artifact/WpYb7caseGiSZBdUa9UQSs |
