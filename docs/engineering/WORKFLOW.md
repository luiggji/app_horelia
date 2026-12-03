# Fluxo de engenharia da Horélia

Como uma ideia vira código em produção: SDD, git, testes, QA, CI/CD e release.
Resumo normativo no `CLAUDE.md`; este documento é o detalhe.

---

## 1. Ciclo de uma história

```mermaid
flowchart LR
  B["Backlog<br/>épico / feature"] --> S["/speckit-specify<br/>spec.md"]
  S --> C["/speckit-clarify"]
  C --> A1{Dono aprova<br/>a spec?}
  A1 -- não --> S
  A1 -- sim --> P["/speckit-plan<br/>plan.md"]
  P --> A2{Dono aprova<br/>o plano?}
  A2 -- não --> P
  A2 -- sim --> T["/speckit-tasks<br/>tasks.md"]
  T --> AN["/speckit-analyze"]
  AN --> BR[branch curta<br/>feat/US-xxx-slug]
  BR --> I[implementar<br/>teste + código]
  I --> R["/code-review<br/>/security-review"]
  R --> PR[PR + CI verde]
  PR --> M[squash merge<br/>na main]
  M --> STG[deploy automático<br/>em staging]
  STG --> QA[QA em staging]
  QA --> REL[release-please<br/>tag + lojas]
```

### Definition of Ready (DoR)

Uma história só entra em desenvolvimento quando:

- [ ] tem `spec.md` aprovada, com critérios Dado/Quando/Então e casos de borda
- [ ] tem `plan.md` aprovado (banco, functions, app, testes)
- [ ] dependências (outras histórias, contas, chaves) resolvidas
- [ ] tela definida (Figma ou componentes existentes do design system)
- [ ] estimada em story points (Fibonacci: 1, 2, 3, 5, 8; acima de 8 é dividida)

### Definition of Done (DoD)

- [ ] todos os critérios de aceite atendidos e demonstráveis
- [ ] testes no nível certo escritos e passando (ver seção 4)
- [ ] `melos analyze` e `melos run format:check` limpos
- [ ] telas com estados de carregando, vazio e erro; textos no ARB
- [ ] acessibilidade verificada (semântica, contraste, fonte ampliada, toque 44 px)
- [ ] migrations com RLS + políticas + GRANT + teste pgTAP de isolamento
- [ ] revisão de código feita (`/code-review`); `/security-review` se tocou em auth, RLS, pagamentos ou dados pessoais
- [ ] CI verde; deploy em staging funcionando
- [ ] spec, ADR e `CLAUDE.md` atualizados se algo mudou

---

## 2. Git

### 2.1 Modelo

Trunk-based (ADR-0007). Sem GitFlow. Duas etapas:

| Etapa | Como o código entra na `main` | Quando |
|---|---|---|
| MVP e beta fechado | commit direto na `main`, pequeno e atômico | agora (uma pessoa no código) |
| Depois | branch curta + PR + CI obrigatório + squash merge | entrou a segunda pessoa no código ou o beta abriu para salões reais |

Regras da etapa atual:

- `main` sempre gera build. Antes de cada commit rodam os hooks locais (seção 2.5).
- O CI roda a cada push na `main`. Se quebrar, a correção é a próxima coisa a ser feita.
- Antes de cada build de beta, uma tag (`cliente-v0.3.0`), para poder voltar.
- Branch curta só para experimento arriscado ou mudança grande que precise de mais de um dia.
- Recurso incompleto entra desligado por feature flag.

### 2.2 Nome de branch

```
<type>/<ID>-<slug-curto>

feat/US-012-booking-flow
fix/US-031-slot-timezone
chore/sprint0-ci-pipeline
docs/adr-0009-payment-gateway
```

### 2.3 Conventional Commits

```
<type>(<scope>): <summary>

<body: o porquê, em frases curtas>

Refs: US-012, FR-003
```

| Type | Quando |
|---|---|
| `feat` | funcionalidade nova para quem usa |
| `fix` | correção de bug |
| `refactor` | mudança interna sem alterar comportamento |
| `perf` | melhoria de desempenho |
| `test` | só testes |
| `docs` | documentação, specs, ADRs |
| `style` | formatação, sem mudança de lógica |
| `build` | dependências, Gradle, Xcode, flavors |
| `ci` | pipelines |
| `chore` | manutenção e configuração (`chore(config): ...`) |
| `revert` | reverte um commit |

Escopos: `cliente`, `negocios`, `ui`, `core`, `data`, `db`, `functions`, `auth`,
`booking`, `catalog`, `search`, `notifications`, `payments`, `specs`, `adr`, `design`,
`research`, `config`, `ci`, `deps`, `release`.

Regras:

- inglês, imperativo, minúsculas, sem ponto final, até 72 caracteres no resumo
- uma mudança lógica por commit, com o teste junto
- migration em commit próprio
- `BREAKING CHANGE:` no rodapé quando quebrar contrato (RPC, schema público, deep link)
- autoria sempre do dono (nome e e-mail dele no `git config` do clone); nenhum trailer `Co-Authored-By`, `Claude-Session` ou menção a IA

Exemplos:

```
feat(db): add agenda_blocks with no-overlap exclusion constraint

Every interval that occupies a professional becomes a block, so overlapping
bookings are impossible from any channel.

Refs: US-020, ADR-0006
```

```
feat(booking): show available slots for multi-service sequence

Refs: US-024, FR-007
```

```
fix(search): ignore accents when matching service names

Refs: US-041
```

```
chore(config): pin flutter version in .fvmrc
```

### 2.4 Pull request (a partir do beta aberto ou da segunda pessoa no código)

- Título = mensagem do commit final (Conventional Commit).
- PR pequeno: idealmente menos de 400 linhas alteradas, sem contar arquivos gerados.
- Merge: **squash**. A branch é apagada depois.
- Checks obrigatórios: commitlint, gitleaks, testes e análises dos pacotes alterados.
- Antes de pedir merge: `/code-review` no diff; `/security-review` quando aplicável.

Modelo (`.github/pull_request_template.md`):

```markdown
## O quê
<!-- uma ou duas frases -->

## Por quê
Refs: US-xxx · spec: specs/NNN-slug/spec.md

## Como testar
- [ ] passo 1
- [ ] passo 2

## Checklist
- [ ] testes no nível certo
- [ ] estados de carregando, vazio e erro
- [ ] migration com RLS + GRANT + pgTAP (se houver)
- [ ] spec/ADR atualizados (se o comportamento mudou)
- [ ] screenshots ou vídeo (se mudou tela)
```

### 2.5 Hooks locais (lefthook)

| Hook | O que roda |
|---|---|
| `pre-commit` | `dart format` nos arquivos `.dart` do commit (com o Dart do FVM) e `gitleaks` no que está sendo commitado |
| `commit-msg` | `commitlint`: Conventional Commit, escopo da lista, resumo de até 72 caracteres e nenhum `Co-Authored-By`, `Claude-Session` ou menção a IA |
| `pre-push` | `melos analyze` e `melos test` dos pacotes alterados em relação a `origin/main` e dos que dependem deles |

Configuração em `lefthook.yml`, `commitlint.config.mjs` e `tools/hooks/` (versões no
ADR-0014). Para ligar os hooks num clone novo, uma vez:

1. Node 22.12 ou mais novo, e o Flutter pelo FVM: `fvm install` na raiz (lê o `.fvmrc`).
2. O gitleaks: `winget install Gitleaks.Gitleaks` (Windows), `brew install gitleaks`
   (macOS) ou `go install github.com/zricethezav/gitleaks/v8@v8.30.1`.
3. `npm install` na raiz do repositório (instala o lefthook e o commitlint e liga os hooks).

Sem o gitleaks, o commit é barrado com a instrução de instalação.

### 2.6 Versão e release

- SemVer por componente (`cliente`, `negocios`, `supabase`), via `release-please` em modo manifest.
- Antes do lançamento público: `0.x.y`. Build number = número do run do CI.
- O release-please abre um PR de release com CHANGELOG; ao mesclar, cria a tag
  (`cliente-v0.4.0`) que dispara o pipeline de loja.
- Configuração em `release-please-config.json` e `.release-please-manifest.json`:
  `apps/cliente` e `apps/negocios` como pacotes Dart (versão no `pubspec.yaml`) e
  `supabase` como pacote simples (`version.txt`). O título do PR de release é
  `chore(release): ...`, para passar no commitlint.

### 2.7 Frentes paralelas (worktrees)

Para acelerar com uma pessoa só, o Claude Code trabalha em frentes paralelas: uma sessão
orquestradora, a única que fala com o dono, e uma worktree por frente, cada uma com a sua
branch curta.

| Papel | O que faz |
|---|---|
| Orquestrador | divide o trabalho, define o que cada frente pode mexer, junta as branches na `main`, roda a verificação completa, faz o push e relata ao dono |
| Frente | implementa uma parte fechada (um fluxo de uma spec, a marca, o plano do banco) na sua worktree e entrega um relatório |

Modelo (decisão do dono em 23/11/2026): o orquestrador roda no Fable; toda frente, inclusive
as de revisão só de leitura, roda no Opus.

Regras:

- Uma frente é uma parte que não depende das outras. O que depende (agendar depende do
  perfil do lugar, por exemplo) espera a onda seguinte.
- A frente faz commits só na sua branch, no padrão da seção 2.3, e nunca dá push nem mexe
  na `main`.
- Arquivos do orquestrador: `CLAUDE.md`, `specs/**/tasks.md`, `docs/ROADMAP.md`,
  `docs/design/design-system.md` e este arquivo. A frente pede a mudança no relatório.
- Arquivos divididos (rotas, ARB, exportações do `horelia_ui`, ícones, DI raiz): a frente
  só acrescenta, num bloco só, sem reordenar o que já existe.
- Integração, uma frente por vez: rebase na `main`, `melos run gen`, `melos analyze`,
  testes com cobertura, conferência dos goldens, push e CI verde. A `main` continua
  linear, sem commit de merge.
- "Sem spec e plano aprovados não há código" vale para cada frente.
- As worktrees ficam em `.claude/worktrees/` (fora do git) e são apagadas depois da
  integração.

---

## 3. SDD na prática

| Etapa | Comando | Saída | Quem aprova |
|---|---|---|---|
| 1 | `/speckit-specify <descrição>` | `specs/NNN-slug/spec.md` | dono |
| 2 | `/speckit-clarify` | perguntas respondidas na spec | dono |
| 3 | `/speckit-plan` | `plan.md`, `data-model.md`, `contracts/`, `research.md` | dono |
| 4 | `/speckit-tasks` | `tasks.md` ordenado, com tarefas de teste | agente |
| 5 | `/speckit-analyze` | relatório de consistência | agente |
| 6 | `/speckit-implement` | código + testes, por tarefa | revisão no PR |
| 7 | `/speckit-converge` | o que faltou em relação à spec vira tarefa nova em `tasks.md` | agente |

Os comandos são skills do Spec Kit 1.4.0 em `.claude/skills/speckit-*` (ADR-0014). O
`/speckit-checklist`, opcional, gera um checklist de qualidade dos requisitos depois do plano.
Para atualizar o Spec Kit: `uv tool install specify-cli==<versão>` e
`specify init --here --force --integration claude --script sh`, conferindo no diff que a
constitution não mudou.

Convenções da spec:

- Um fluxo de ponta a ponta por spec (fatia vertical).
- Requisitos `FR-001...`, critérios de sucesso `SC-001...`, ligados a `US-xxx`.
- Cenários em Dado/Quando/Então, incluindo bordas: fuso, horário de verão inexistente
  no Brasil hoje mas possível, meia-noite, conflito simultâneo, sem internet, pagamento
  que confirma depois do hold expirar.
- Fora do escopo sempre declarado.

---

## 4. Estratégia de testes e QA

### 4.1 Pirâmide

```
            E2E Patrol (fluxos críticos)          poucos, lentos, sob demanda
         Widget + golden (telas e componentes)
      ViewModel (bloc_test) + pgTAP (banco) + deno test
   Unitário (repositórios, use cases, mappers, core)  muitos, rápidos, em todo PR
```

| Camada | O que testar | Meta |
|---|---|---|
| `horelia_core` | Money, ZonedTime, validadores CPF/CNPJ/telefone | 95% |
| domain | use cases (quando existem) com repositório falso (`mocktail`) | 80% |
| data | mappers DTO ↔ entidade, tradução de erros | 80% |
| ui | cada ViewModel (Cubit) em todos os estados; Views em carregando, vazio, erro, sucesso | 80% |
| `horelia_ui` | golden de cada componente em tamanhos de fonte 1.0 e 2.0 | todos os componentes |
| banco | isolamento por tabela, RPCs com tabela de casos, transições de status, constraints | todas as tabelas e RPCs |
| functions | handlers, verificação de assinatura, idempotência | 80% |
| E2E | login (Google e código por e-mail), buscar e abrir perfil, agendar, cancelar, remarcar | fluxos críticos |

### 4.2 Testes de banco que nunca podem faltar

- usuário do estabelecimento A não lê nem altera linhas do B (por tabela)
- `anon` só lê o que é público
- duas reservas simultâneas no mesmo horário: uma passa, outra recebe `slot_unavailable`
- profissional em dois salões: horário ocupado em um some no outro
- transição de status inválida é rejeitada
- hold de sinal expirado libera o horário
- política aceita fica congelada no agendamento

### 4.3 QA manual por release

- Matriz de aparelhos: Android 10+ (um intermediário e um básico) e iOS 16+ (um iPhone
  recente e um antigo). (provisório)
- Roteiro exploratório por épico entregue, em staging.
- Acessibilidade: TalkBack e VoiceOver no fluxo de agendamento; fonte em 200%.
- Rede ruim: modo avião no meio do agendamento e do pagamento.
- Checklist de release com a skill `engineering:deploy-checklist`.

### 4.4 Bugs

| Severidade | Exemplo | Prazo |
|---|---|---|
| S1 | vazamento de dados, cobrança errada, conflito de agenda | parar tudo, hotfix |
| S2 | fluxo de agendamento quebrado para parte das usuárias | próximo dia útil |
| S3 | erro em tela secundária com contorno | próximo sprint |
| S4 | visual, texto | backlog |

Todo bug corrigido ganha um teste que falhava antes da correção.

---


### 4.4a Telas em vários celulares

Todo golden de página confere também a área de toque e falha com texto cortado
(reticências, linhas perdidas ou linha que vaza). Com `--dart-define=PAGE_GOLDEN_DEVICES=true`,
cada página roda também em 360 × 800 e 412 × 915, com fonte 1× e 1,3×, e é rolada até o fim
com a borda de baixo do aparelho em 0, 24 e 48, para garantir que nada termina embaixo da
barra do sistema. Descobrir, busca, Agendamentos e Favoritos rodam assim sempre no CI.

### 4.5 Casos de borda de fluxo (obrigatórios)

As duas revisões independentes de 23/11/2026 acharam os mesmos tipos de erro em fluxos
diferentes. Por decisão do dono, todo fluxo com ação, escolha em passos ou entrada por link
só fica pronto com um teste para cada caso abaixo que se aplica a ele (regras 13 a 17 do
`CLAUDE.md`, seção 6). Quem entrega a frente lista no relatório os casos que não se aplicam.

| Caso | O que o teste prova |
|---|---|
| Voltar durante a ação | com a ação em andamento, o botão e o gesto de voltar não fecham a tela; a ação termina e mostra o resultado |
| Toque duplo | o botão principal tocado duas vezes faz uma ação só |
| Controles durante a ação | links, campos e escolhas que mudam o pedido ficam desligados até a resposta |
| Falha da ação | o que foi digitado ou escolhido continua lá para tentar de novo |
| Trocar uma escolha anterior | voltar um passo e trocar (profissional, serviço, dia) limpa o que dependia dela e recarrega |
| Aberta por link, sozinha | sem tela embaixo, voltar e fechar levam a uma rota de origem, sem quebrar |
| Link com parâmetro ruim | id que não existe, de outro estado (cancelado, já avaliado, passado) ou dia inválido mostram um estado claro |
| Convidada e conta | convidada vê o convite para entrar; depois de entrar, volta à mesma tela, que recarrega logada, sem telas de login na pilha |
| Disputa de horário | horário marcado sai da agenda; o mesmo horário não é marcado duas vezes; quem chega depois vê "acabou de ser reservado" |
| Fuso | datas de regra vêm do `Clock` injetado e do fuso do salão; datas de link são UTC ou têm fuso |

**Spec 008 (Horélia Negócios: marcar, encaixar, remarcar e ficha).** Os casos que se aplicam
a cada ação estão no [research.md da 008, R20](../../specs/008-negocios-agendar-e-clientes/research.md#r20-testes-e-casos-de-borda-de-fluxo-workflow-45-por-ação):
marcar e encaixar (NGW-22 e NGW-23) travam cliente, serviços, profissional, dia, hora e recado
enquanto enviam, e o pedido repetido devolve a mesma resposta; trocar serviço ou profissional
limpa o horário; o link `book?client=&date=&staff=` confere cada parâmetro; remarcar (NGW-26)
de um horário cancelado ou fechado mostra o estado e sai para a agenda; a observação (NGW-25)
guarda o texto e mostra a versão nova quando outra pessoa salvou antes; o pedido de junção
(CLI-47) aberto sem login convida a entrar e volta, e vencido ou já respondido mostra o
estado. A disputa é provada pelos cenários 19 a 28 de `supabase/tests/concurrency/`, e o fuso
pela hora local do salão (hora que não existe e hora repetida no pgTAP).

## 5. CI/CD (GitHub Actions)

### 5.1 Pipelines

| Workflow | Gatilho | Jobs |
|---|---|---|
| `checks.yml` | chamado pelos dois abaixo | detecção de mudanças (`tools/ci/changes.py`), gitleaks, Flutter, Supabase, Functions (Deno) |
| `pr.yml` | pull request | título no padrão (commitlint) + `checks.yml` |
| `main.yml` | push na `main` ou manual | commits do push (commitlint) + `checks.yml` + APK Android `stg` (com os valores `FIREBASE_*` do Environment `staging`, vazios sem push, e a checagem das permissões do manifesto final, `tools/quality/check_android_permissions.sh`, que falha em alarme exato, `AD_ID` ou permissão fora da lista; spec 006, ADR-0033) + migrations e functions no projeto da nuvem |
| `release-please.yml` | push na `main` | abre ou atualiza o PR de release |
| `release.yml` | tag `cliente-v*` / `negocios-v*` | build `prod` Android (AAB) e iOS (IPA) → Play teste interno e TestFlight; enquanto o Negócios estiver só na web, `negocios-v*` publica a versão web (ADR-0013). **Ainda não existe.** |
| `db-release.yml` | tag `supabase-v*` | migrations e functions em produção, com aprovação manual (Environment `production`). **Espera o projeto de produção.** |
| `e2e.yml` | manual (`workflow_dispatch`), sob demanda e antes de cada release (spec 003, P8) | E2E Patrol no emulador Android (E1 a E11, E20 a E23, E26 e E27 do Descobrir e, desde a spec 007, E40 a E43; os E30 a E33 da spec 006 entram com a segunda rodada do app) e, ao mesmo tempo, o Negócios no Chrome com `flutter drive` (E24, E25 e E44), contra a pilha local do Supabase no próprio runner, nunca contra a nuvem; cerca de 50 minutos por execução, mais uns 20 com os cenários da spec 007. A entrada `only` roda só uma pasta de cenários (por exemplo `only=catalog/`, uns 25 minutos); vazia roda tudo. A escolha `solo` roda cada lado do E24, E25 e E44 sozinho (research R24). Frequência fixa: decisão aberta do dono. |

Até o beta, "staging" é o único projeto do Supabase na nuvem e não há deploy de
produção: o projeto de produção vem antes do beta aberto (ADR-0021).

Cada área só roda quando os arquivos dela mudam (ADR-0022): o repositório é privado e
a conta gratuita tem cerca de 2.000 minutos por mês. No PR, a comparação é com os arquivos
do PR. Na `main`, cada área tem a sua base (ADR-0036): o commit mais novo em que o job
dela passou, ou foi pulado sem nada a fazer. Assim, uma execução descartada na fila (o
GitHub guarda só a pendente mais nova) ou um job que falhou é conferido e aplicado no push
seguinte, e a falha de um job não faz as outras áreas rodarem de novo. Sem base nas
últimas 30 execuções, a área roda. Markdown fora de `supabase/functions` não faz rodar
Flutter, Supabase nem APK, e testes não fazem rodar o APK; um push só de documentação
roda só `commits`, `changes` e gitleaks. Os filtros ficam no `FILTERS` do `checks.yml`; teste
que lê arquivo de outra área (as respostas de exemplo de RPC e as migrations, lidas pelos
testes de contrato) põe o caminho no filtro da sua área. Mudança em `tools/ci/*.py`,
`checks.yml` ou `main.yml` roda todas as áreas. Qualquer erro na decisão faz tudo rodar.
`migrations` e `functions-deploy` sem as credenciais do `staging` ficam verdes com aviso,
mas não contam como feitos: rodam de novo no push seguinte.
Um job pulado aparece como "skipped", e isso não é falha. As ações de terceiros são
fixadas pelo hash do commit.

A publicação das funções (`functions-deploy`) roda quando uma função mudou desde a última
publicação que deu certo, com os testes das funções na mesma execução. Enquanto falhar (por
exemplo, token sem `edge_functions_write`), ela roda e falha em todo push, à vista; a
primeira execução depois da correção publica tudo o que está na `main`. Para publicar na
hora: "Re-run failed jobs" na última execução da `main`, ou o `main.yml` à mão.

### 5.2 Job Flutter

Em `checks.yml`: Flutter do `.fvmrc`, `flutter pub get --enforce-lockfile` e, pelo
Melos, `format:check`, `analyze` (falha em info e warning), `gen:check` (código gerado
em dia) e `test:coverage` (testes, goldens e o limite de 80%). Se um golden falhar, as
imagens da diferença ficam como artefato (`golden-failures`).

### 5.3 Job Supabase

Em `checks.yml`, com a CLI do `package.json`: `supabase db start` (aplica migrations e
seed), `supabase test db` (pgTAP) e `supabase db lint --schema public,private --fail-on error`.
Depois do pgTAP, o roteiro de disputa de horário (`supabase/tests/concurrency/run.sh`, spec
005, SC-001): dez sessões de verdade tentam o mesmo horário ao mesmo tempo e só uma pode
marcar. O roteiro cria e apaga os próprios salões e pessoas e só roda na pilha local.
No `main.yml`, quando há migration nova desde a última execução em que o job `migrations`
passou, `supabase db push`
aplica no projeto da nuvem, sempre depois do `db start` e do pgTAP da mesma execução, com
as credenciais do Environment `staging` (sem elas, só avisa).

### 5.4 Builds de loja

- Android: `flutter build appbundle --flavor prod` assinado com keystore guardada em
  segredo do Environment `production`.
- iOS: exige macOS. Opções: Codemagic (minutos de macOS no plano gratuito) ou runners
  macOS do GitHub com Fastlane `match`. Decisão no Sprint 0. (aberto)
- Ofuscação no `prod`: `--obfuscate --split-debug-info`, com símbolos enviados ao Sentry.

### 5.5 Segredos e ambientes

| GitHub Environment | Segredos |
|---|---|
| `staging` | segredos `SUPABASE_ACCESS_TOKEN` e `SUPABASE_DB_PASSWORD`; variáveis `SUPABASE_PROJECT_REF`, `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY` (passo a passo em `chaves-e-segredos.md`) |
| `production` | os mesmos de produção + keystore Android, certificados iOS, chave da App Store Connect; aprovação manual obrigatória |

Segredos de runtime das Edge Functions (gateway, WhatsApp, Resend) ficam no Supabase
Secrets de cada projeto, nunca no GitHub nem no app.
