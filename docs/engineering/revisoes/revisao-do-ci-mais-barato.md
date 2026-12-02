# Revisão: CI da `main` com base por área (ADR-0036)

- Branch revisada: `ci/cheaper-main-runs`, head `57b8104` (commits `a7948a6` e `57b8104`)
- Data: 02/12/2026
- Revisão independente (frente F53): só leitura, testes e este relatório

## Veredito

**Pode integrar depois de corrigir o achado 1.** A lógica da base por área está correta e
a trava das migrations continua de pé. Mas, assim que a mudança passar a pular áreas de
fato, um buraco antigo nos filtros começa a valer: testes do Flutter e das funções leem
arquivos de `supabase/` que não estão no filtro deles. Na reprodução dos 15 últimos pushes
da `main`, dois (`f7b40ae` e `8d506cf`) teriam pulado o Flutter com respostas de exemplo
de RPC alteradas que os testes de contrato leem. A correção é de três linhas.

## Achados

### 1. ALTO (bloqueia): testes de outras áreas leem `supabase/` e não estão no filtro delas

- **O que acontece:** os testes de contrato do Flutter leem as respostas de exemplo em
  `supabase/tests/fixtures/rpc` (`apps/cliente/test/contract/rpc_fixtures_test.dart`,
  `apps/negocios/test/contract/...`, `tools/catalog_import/test/support/review_answers.dart`),
  e `tools/catalog_import/test/reviews/contract_test.dart` lê migrations
  (`20261202120000_add_review_types.sql`, `..._add_review_replies_and_reports.sql`). Os
  testes das funções importam fixtures do mesmo diretório
  (`dispatch-notifications/handler_test.ts`, `account-cleanup/handler_test.ts`). O filtro
  `flutter` não tem `supabase/tests/fixtures/**` nem `supabase/migrations/**`, e o filtro
  `functions` não tem `supabase/tests/fixtures/**`. Hoje as funções só escapam porque a
  publicação falha em todo push e puxa o `functions` junto; quando o token for corrigido,
  o buraco vale para elas também.
- **Por que só agora:** o buraco já existia no filtro, mas na prática nunca valeu: sem
  execução verde desde 26/11, todo push rodava tudo. Com a base por área, as áreas passam a
  ser puladas de verdade.
- **Prova:** reproduzi o push `f7b40ae` (execução 46948912926) com o script e o histórico
  real: base `c764768`, 96 arquivos mudaram, entre eles 7 migrations de avaliações (uma
  delas lida pelo `contract_test.dart`) e 48 fixtures de RPC. Decisão: `flutter` pulado,
  `functions` pulado, `migrations` roda. O push `8d506cf` (base `b688396`) também pula o
  Flutter com 7 fixtures alteradas (`get_notification_preferences.json`,
  `register_push_device.json` e outras) e 4 migrations da spec 006. As migrations iriam para a nuvem sem os testes de
  contrato dos apps na mesma execução. Testes descartáveis confirmam: mudar só
  `supabase/tests/fixtures/rpc/x.json` roda apenas `supabase`; mudar só uma migration roda
  `supabase` e `migrations`, nunca `flutter`.
- **Correção mínima:** no `FILTERS` do `checks.yml`, acrescentar em `flutter`
  `supabase/tests/fixtures/rpc/**` e `supabase/migrations/**`; em `functions`,
  `supabase/tests/fixtures/rpc/**`. Na reprodução, o Flutter passa a rodar em 3 dos 15
  pushes em que hoje seria pulado (`f7b40ae`, `8d506cf` e `c764768`, este por uma
  migration). Um caso em `changes_test.py` para cada. Como o push da
  correção mexe no `checks.yml`, ele mesmo roda Flutter e funções e cobre o que ficou para
  trás.

### 2. MÉDIO (não bloqueia): os testes do script não cobrem a escolha da base

`changes_test.py` (12 testes, passam) cobre `parse_filters`, os globs e `proven()`. Não
cobre `main_bases()` nem `decide()`/`main()`: execução descartada da fila, execução que
não é ancestral do push, `newer_deploy`, limite de 30 execuções, API fora, `workflow_dispatch`,
PR, e o "migrations leva o supabase junto" de `main()`. Escrevi testes descartáveis com um
repositório git temporário e execuções falsas para esses casos: todos deram o resultado
seguro (ver "O que foi verificado"). **Correção:** trazer esses casos para
`changes_test.py`, com destaque para a regra "migrations ⇒ supabase", que é a trava da
nuvem e hoje não tem teste.

### 3. BAIXO (não bloqueia): erro inesperado derruba o job em vez de rodar tudo

`decide()` só pega `RuntimeError, OSError, ValueError, KeyError`. Uma resposta da API com
formato estranho (por exemplo `"jobs": null`) gera `TypeError`, o script sai com erro, o
`changes` falha e a execução inteira fica vermelha. Para o banco é seguro (nada é aplicado),
mas não é a queda para "roda tudo" que o ADR promete. Provado com teste descartável.
**Correção:** `except Exception` em volta de `main_bases()`.

### 4. BAIXO (não bloqueia): mudar a detecção não faz todas as áreas rodarem

`tools/ci/**` não está em filtro nenhum, e os filtros de `android` e `migrations` não têm
o `checks.yml`, onde estão escritos. Se um filtro for corrigido (como no achado 1), o que
ele deixava passar antes não é reconferido naquela área. **Correção:** pôr `tools/ci/**` e
`.github/workflows/checks.yml` em todas as áreas (para `migrations` o custo é um `db push`
que não aplica nada, mais o Supabase).

### 5. BAIXO, já existia: mudança em `supabase/config.toml` não publica as funções

O `verify_jwt` e o import map das funções vêm do `config.toml`, que não está no filtro
`deploy`. Desligar ou ligar o `verify_jwt` só chega à nuvem quando alguma função mudar.
Não é checagem pulada, mas mexe com segurança. **Correção:** `supabase/config.toml` no
filtro `deploy` (e em `functions`).

### 6. NOTA, já existia: "sem credenciais" conta como sucesso

`migrations` e `functions-deploy` terminam verdes, só com aviso, quando faltam as chaves do
`staging`. Com a base por job, esse verde vira prova, e a migration daquele push não é
retentada pela regra de "mudou desde". O `db push` seguinte aplica o que faltar, então o
risco é atraso, não perda. Hoje as chaves existem. Sugestão para depois: falhar em vez de
avisar.

### 7. NOTA, já existia: `pubspec.yaml` da raiz fora do filtro `android`

Mudança de dependência aparece também no `pubspec.lock`, que está no filtro. Mudar só a
lista do workspace não altera o APK. Sem ação.

## Tabela do item 1: mudança → o que roda → seguro?

| Mudança no push (ou num push anterior que falhou ou foi descartado) | O que roda | Seguro? |
|---|---|---|
| Só `.md` fora de `supabase/functions` | gitleaks, commits (e `functions` + `deploy` enquanto a publicação falhar) | sim: nenhum job lê `.md` (conferi assets, testes e scripts) |
| `.md` em `supabase/functions` | functions, deploy | sim |
| `apps/cliente/lib/**` | flutter, android | sim |
| Só `apps/cliente/test/**`, `integration_test/**`, `packages/*/test/**` | flutter (sem android) | sim: o APK não empacota testes e a checagem do manifesto não lê esses diretórios |
| `pubspec.lock`, `.fvmrc` | flutter, android | sim |
| `pubspec.yaml` da raiz, `analysis_options.yaml` | flutter | sim (achado 7) |
| `packages/*/lib/**` | flutter, android | sim |
| `tools/quality/check_android_permissions*.sh` ou `fixtures/**` | flutter, android | sim |
| `supabase/migrations/**` | supabase, migrations | **não**: o Flutter lê migrations (achado 1) |
| `supabase/tests/fixtures/rpc/**` | supabase | **não**: Flutter e funções leem as fixtures (achado 1) |
| `supabase/tests/database/**`, `seed.sql`, `config.toml` | supabase | sim para as checagens; `config.toml` não publica as funções (achado 5) |
| `supabase/functions/**`, `deno.lock` | functions, deploy | sim |
| `package.json`, `package-lock.json` | supabase | sim |
| `checks.yml` | flutter, supabase, functions, deploy | sim |
| `main.yml` | android, migrations (+ supabase), functions, deploy | sim |
| `tools/ci/**` | nada além do autoteste | sim para o código; ver achado 4 |
| Vários pushes durante uma execução (a do meio é descartada) | a seguinte compara com a última prova, que é anterior | sim (teste descartável) |
| Execução cancelada ou com tempo esgotado | só o que passou nela vale como prova; pulado não vale | sim |
| Área pulada porque um job anterior falhou (`changes` falhou; checagens falharam antes de `android`, `migrations` e publicação) | não vale como prova; a área roda no push seguinte | sim (testes do autor e descartáveis) |
| Revert que devolve os arquivos ao estado da base provada | a área é pulada | sim: a árvore é igual à que passou |
| Rename ou arquivo movido entre áreas | as duas áreas (`--no-renames` lista os dois caminhos) | sim |
| Merge commit | diff da base até o merge | sim |
| Reexecução de uma execução antiga | bases só entre ancestrais; nunca publica funções por cima de uma publicação mais nova | sim |

## Itens 2 a 6

- **Queda segura (item 2):** API fora ou sem `runs.json` → tudo roda (provado). Histórico
  vazio ou nenhuma prova em 30 execuções → a área roda. A lista pega até 100 execuções numa
  página e usa 30; não precisa de paginação. Até 31 chamadas por push, longe do limite de
  1.000 por hora do token. `workflow_dispatch` e qualquer evento que não seja push na
  `main` → tudo roda (provado). PR, inclusive de fork: diff `HEAD^1...HEAD^2` do commit de
  merge, com o token só de leitura e sem segredos. Exceção: achado 3.
- **Trava das migrations (item 3):** `migrations` tem `needs: checks` e
  `if: needs.checks.outputs.migrations == 'true'`, sem `always()` nem `!cancelled()`, então
  só começa se o job `checks` inteiro deu `success`, o que exige cada job do `checks.yml`
  com sucesso ou pulado. `main()` força `supabase = supabase or migrations` na mesma
  execução do script, com as duas saídas no mesmo `GITHUB_OUTPUT`. E o job `supabase`
  depende só de `changes`, então com `supabase=true` ele não tem como ser pulado: ou roda e
  passa, ou o `checks` falha e as migrations não começam. Migration pendente sem pgTAP na
  mesma execução é impossível. Ressalva: sem o achado 1, o Flutter pode ficar de fora dessa
  mesma execução.
- **Segurança (item 4):** nenhuma expressão `${{ }}` dentro de `run:`; tudo entra por `env`.
  O `GITHUB_OUTPUT` só recebe nomes de área do `FILTERS` (fixo no workflow) e
  `true`/`false`. Nomes de branch, mensagens de commit e nomes de arquivo não são impressos
  nem escritos. O token não aparece no log (o erro do `gh` imprime só o caminho, sem o
  stderr). As permissões são as de antes (`actions: read` já existia). As ações continuam
  fixadas por hash, nenhuma ação nova entrou e o `dorny/paths-filter` saiu (uma ação de
  terceiro a menos). O autoteste em Python roda código do PR, mas só com o token de
  leitura, como os outros jobs já faziam.
- **Testes do script (item 5):** os 12 passam localmente. Lacunas no achado 2.
- **Reprodução (item 6):** refiz com as execuções reais (94 execuções, os jobs das 60 mais
  novas) os 15 últimos pushes, de `8d506cf` a `71c0d0e`. Pushes só de documentação passam a
  rodar só `functions` + `deploy` (a publicação, que falha, nunca vira prova). Para achar o
  que importava, rodei de novo com os filtros corrigidos e comparei: só mudam pushes em que
  o Flutter seria pulado com `supabase/` alterado. Dois deles pulariam testes que leem os
  arquivos alterados: `f7b40ae` e `8d506cf` (achado 1). Nos outros 13, nada que um job lê
  ficou de fora. Não recalculei os minutos (382 → 191 do
  ADR), só as decisões.

## O que foi verificado e o que não foi

Verificado:

- leitura do diff inteiro (`checks.yml`, `main.yml`, `changes.py`, testes, ADR-0036,
  `WORKFLOW.md`) contra o CLAUDE.md, o ADR-0022 e o `pr.yml`;
- nomes reais dos jobs na API (`checks / changes`, `checks / flutter`, `android`,
  `migrations`, `functions-deploy` etc.): batem com `PROOF_JOBS`;
- `changes_test.py`: 12 testes, OK;
- testes descartáveis, fora do repositório: job falhou e depois push só de docs (roda de
  novo), execução descartada com migration (roda `migrations` + `supabase`), `changes` com
  falha (não vale como prova), API fora (tudo roda), `workflow_dispatch` (tudo roda),
  resposta `jobs: null` (o script cai: achado 3), fixture e migration (achado 1);
- reprodução de 15 pushes com o histórico completo e os jobs reais;
- procura por `.md` usado como asset ou lido por teste, e por testes que leem arquivos de
  outra área (foi assim que apareceu o achado 1).

Não verificado:

- nada rodou no GitHub Actions: nenhum workflow disparado, o caminho de PR (merge commit
  com `fetch-depth: 0`) só foi conferido por leitura;
- PR vindo de fork não foi testado de verdade;
- a reexecução ("Re-run failed jobs" e "Re-run all jobs") só foi analisada por leitura;
- os minutos economizados não foram recalculados;
- jobs das execuções além das 60 mais novas não foram baixados (a reprodução dos 15
  pushes não chegou nelas).

## Reconferência (head `bef8b72`, commits `0792bcf` e `bef8b72`)

**Veredito: pode integrar.** Os achados 1 a 6 estão fechados, e a nova regra de prova e a
queda para "roda tudo" não quebraram em nenhuma das tentativas. Fica uma NOTA, sem
bloqueio.

### 1. Leituras entre áreas, procuradas de novo

Refiz a busca sem olhar a lista do autor: caminhos `../` e nomes de outras pastas em
testes Dart (`apps/*/test`, `packages/*/test`, `tools/catalog_import/test`,
`tools/quality`), nos testes Deno (`supabase/functions`) e nos scripts de
`supabase/tests`. Apareceram só:

- `supabase/tests/fixtures/rpc/**`, lidas pelos testes de contrato dos dois apps, por
  `tools/catalog_import` e pelos testes Deno: agora estão em `flutter` e em `functions`;
- `supabase/migrations/**`, lidas por `tools/catalog_import/test` (contract e taxonomy):
  agora estão em `flutter`;
- `packages/horelia_ui/assets` (fontes), lidas pelo `flutter_test_config.dart` dos apps:
  já estavam no `flutter`.

Nenhuma leitura entre áreas ficou descoberta.

### 2. Achados da primeira rodada

| Achado | Situação | Como confirmei |
|---|---|---|
| 1. Fixtures de RPC e migrations fora de `flutter` e `functions` | fechado | filtros novos; testes `test_rpc_fixtures_run_flutter_functions_and_supabase` e `test_migrations_run_flutter_too`; meus testes descartáveis agora rodam `flutter` nos dois casos; reprodução abaixo |
| 2. Testes sem cobrir a escolha da base | fechado | de 12 para 35 testes, todos passando: descartada, não ancestral, `newer_deploy`, limite de 30, API fora, resposta malformada, filtros quebrados, manual, PR, e o "migrations leva o supabase junto" (`test_pending_migrations_force_the_supabase_checks`) |
| 3. Erro inesperado derrubava o job | fechado | `except Exception` em `decide()` e em `main()`; minha resposta `jobs: null` agora dá saída 0 e tudo roda |
| 4. Mudar a detecção não rodava todas as áreas | fechado | `EVERY_AREA` (`tools/ci/*.py`, `checks.yml`, `main.yml`) entra em todas as áreas antes dos `!`, então o `!**/*.md` não o anula; teste `test_detection_and_workflows_run_every_area` |
| 5. `config.toml` não publicava as funções | fechado | `supabase/config.toml` em `functions` e `deploy`; teste `test_config_toml_redeploys_the_functions` |
| 6. "Sem credenciais" contava como prova | fechado | `PROOF_STEPS`: `migrations` e `functions-deploy` só provam se o passo "Push the migrations" ou "Deploy the functions" deu `success`; senão contam como `no-op`. Os nomes batem com o `main.yml` e com os passos que a API devolve (conferi nas execuções reais). Testes `test_missing_credentials_are_no_proof` e `test_applied_is_proof` |
| 7. `pubspec.yaml` da raiz fora de `android` | fechado | entrou no filtro |

### 3. Tentativas de quebrar a queda segura e a regra de prova

- Passo de prova ausente na resposta (lista `steps` vazia), renomeado no futuro ou
  pulado: o job vira `no-op`, não prova nada e a área roda. Erra para o lado seguro.
- Job verde com o passo verde, mas reexecução depois: `filter=latest` lê a última
  tentativa.
- `migrations` pulado com as checagens verdes continua provando, como deve: com
  `migrations=true` e o `checks` verde, o job não tem como ser pulado. A publicação pulada
  agora também exige que o job `migrations` exista (`not in ("failure", None)`).
- Qualquer exceção em `decide()` ou `main()` → todas as áreas `true`. O único jeito de o
  `changes` falhar é o autoteste quebrar, e aí a execução fica vermelha e nada vai para a
  nuvem (está escrito no ADR).
- `CI_RUNS_FIXTURE` e `CI_CUTOFF` só poderiam ser injetados por um passo anterior do
  mesmo job. Num PR esse passo é código do próprio PR, que já controla o script. Na `main`
  o código é o da `main`. Não há ganho de acesso.
- **NOTA (continua, não bloqueia):** se o `git merge-base` falhasse (por exemplo, alguém
  tirar o `fetch-depth: 0`), toda execução pareceria "mais nova", e uma publicação bem-sucedida
  numa delas faria o `deploy` ser pulado. As checagens rodariam todas (sem base), então
  não há checagem pulada, só uma publicação adiada.

### 4. Reprodução dos pushes que importavam

Com o script e os filtros de `bef8b72`, contra as execuções reais:

- `f7b40ae` (base `c764768`, 96 arquivos): roda `flutter`, `supabase`, `migrations`,
  `functions` e `deploy`; pula só `android` (nenhum arquivo do APK mudou). Antes o
  `flutter` era pulado.
- `8d506cf` (base `b688396`, 28 arquivos): o mesmo conjunto; pula só `android`. Antes o
  `flutter` era pulado.

Nos 15 pushes reproduzidos, a versão nova só acrescenta áreas em relação à primeira: o
`flutter` em `f7b40ae`, `c764768` e `8d506cf`. Nos pushes só de documentação, continua
rodando apenas `functions` + `deploy` (enquanto a publicação falhar).

### Não verificado nesta rodada

O mesmo de antes: nada rodou no GitHub Actions, o caminho de PR e de fork só foi conferido
por leitura e os minutos não foram recalculados. Não revisei o texto do ADR e do
`WORKFLOW.md` além do que toca os filtros.
