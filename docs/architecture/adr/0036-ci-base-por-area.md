# ADR-0036: CI da `main` compara cada área com o último commit em que ela passou

- Status: aceito
- Data: 02/12/2026
- Atualiza: ADR-0022 (a parte "na `main`, 'mudou' é desde a última execução verde")

## Contexto

Desde 23/11/2026 (ADR-0022), o job `changes` compara cada push da `main` com o commit da
última execução **inteira** verde do `main.yml`. Com a spec 003 entrou o job
`functions-deploy`, e ele falha em todo push com HTTP 403 (`edge_functions_write`): o token
do Environment `staging` não tem a permissão, e só o dono pode trocar. Resultado:

- a última execução verde é de 26/11/2026 (`e89c79f`), mais de 400 commits atrás;
- todo push roda todas as áreas, até um push só de documentação: cerca de 38 minutos
  cobrados por push, contra uns 3 previstos no ADR-0022;
- os cerca de 2.000 minutos do mês acabam em poucos dias.

A falha de um job que só publica (ou do `commits`, que confere as mensagens) não diz nada
sobre o Flutter, o banco ou o APK, e mesmo assim fazia tudo rodar de novo.

## Decisão

**Cada área tem a sua base.** No push da `main`, `tools/ci/changes.py` (chamado pelo job
`changes` do `checks.yml`) procura, nas últimas 30 execuções concluídas do `main.yml` na
`main`, o commit mais novo em que o job **daquela área** passou, ou foi pulado porque nada
dela tinha mudado desde a base dela. A área roda se algum arquivo do filtro dela mudou
desde esse commit.

| Área | Job que prova a área | Filtro (resumo) |
|---|---|---|
| `flutter` | `checks / flutter` | `apps/`, `packages/`, `pubspec.*`, `.fvmrc`, `tools/quality/`, `tools/catalog_import/`, `supabase/tests/fixtures/rpc/`, `supabase/migrations/`; menos `*.md` |
| `supabase` | `checks / supabase` | `supabase/`, `package*.json`; menos `*.md` |
| `functions` | `checks / functions` | `supabase/functions/`, `supabase/tests/fixtures/rpc/`, `supabase/config.toml` |
| `android` | `android` | `apps/cliente/`, `packages/`, `pubspec.*`, `.fvmrc`, a checagem do manifesto; menos testes e `*.md` |
| `migrations` | passo "Push the migrations" do job `migrations` | `supabase/migrations/` |
| `deploy` | passo "Deploy the functions" do job `functions-deploy` | `supabase/functions/`, `supabase/config.toml` |

- **Toda área** também roda quando muda `tools/ci/*.py`, `checks.yml` ou `main.yml`: um
  filtro corrigido reconfere o que antes deixava passar.
- **Leitura entre áreas entra no filtro de quem lê** (revisão de 02/12/2026): os testes de
  contrato dos dois apps e do `tools/catalog_import` leem as respostas de exemplo de
  `supabase/tests/fixtures/rpc` e migrations (`taxonomy_test.dart`, `review_answers.dart`);
  os testes Deno leem as mesmas respostas; o `verify_jwt` e o import map das funções vêm do
  `supabase/config.toml`. Teste novo que leia arquivo de outra área traz o caminho para o
  filtro da sua área no mesmo commit.
- **Sem credenciais não é prova:** `migrations` e `functions-deploy` continuam verdes, só
  com aviso, quando faltam as chaves do `staging` (ADR-0022), mas só contam como prova se o
  passo que aplica rodou e passou. Sem as chaves, a área segue pendente e roda no push
  seguinte, até as chaves chegarem.

- Pulado só conta como prova se a execução não foi cancelada, o `changes` passou e, nos
  jobs que vêm depois das checagens (APK, migrations, publicação), todas as checagens
  passaram ou foram puladas, e as migrations não falharam (para a publicação). Pulado
  porque algo antes falhou não prova nada.
- Sem prova nas últimas 30 execuções, com a API fora ou com qualquer erro inesperado na
  decisão (resposta estranha da API, filtro quebrado), tudo roda: o `changes` nunca falha
  por isso. Um commit que não
  é ancestral do push (reexecução de uma execução antiga) não serve de base, e uma
  reexecução antiga nunca publica funções por cima de uma publicação mais nova.
- Continua valendo: migration pendente leva junto as checagens do Supabase da mesma
  execução, e publicação pendente leva junto os testes das funções (Deno) da mesma
  execução. `migrations` e `functions-deploy` só começam se todo o `checks.yml` passou.
- No PR, a comparação é com os arquivos do próprio PR (diferença do commit de merge);
  manual (`workflow_dispatch`) roda tudo. Os filtros ficam no `checks.yml` e trocam o
  `dorny/paths-filter`, que comparava com uma base só.

**Publicação das funções.** A base dela é a última publicação que deu certo. Enquanto o
token estiver errado, ela roda e falha em todo push (com os testes das funções, cerca de
2 minutos), e a falha continua à vista. Quando o dono corrigir o token, a primeira execução
seguinte publica todas as funções que já estão na `main` (specs 003 a 007), sem ninguém
mexer num arquivo de função. Para publicar na hora, sem esperar um push: "Re-run failed
jobs" na última execução da `main` (só a publicação roda de novo) ou o `main.yml` à mão
(roda tudo, cerca de 35 minutos).

**Também sem mudar o que é conferido:** markdown fora de `supabase/functions` não faz
rodar Flutter, Supabase nem APK (nenhum deles lê `.md`; o `deno fmt` lê, por isso as
funções ficam com ele), e testes (`apps/cliente/test`, `integration_test`,
`packages/*/test`) não fazem rodar o APK, que não os empacota.

## Alternativas

- **Tirar `functions-deploy` da conta da "execução verde":** resolve só este job; o
  próximo job de publicação ou o `commits` voltaria a travar a base.
- **Desligar a publicação até o token chegar:** esconde a falha, e as funções ficariam
  esperando alguém lembrar de religar.
- **Uma base só, a do último push (`before`):** perde as mudanças de uma execução
  descartada na fila, o motivo do ADR-0022 de 23/11/2026.
- **Ler as decisões de cada execução por artefato:** mais um upload por push e mais
  código; os resultados dos jobs, que a API já dá, bastam.

## Consequências

- Na reprodução dos últimos 15 pushes da `main` (`8d506cf` a `71c0d0e`), os minutos
  cobrados caem de 552 para 363 (nos últimos 10, de 382 para 228); um push só de
  documentação passa de cerca de 37 para 6 minutos (4 depois que a publicação passar).
  Push que mexe em migration ou resposta de exemplo roda também o Flutter.
- O `changes` faz até 31 chamadas à API por push (a lista e os jobs de cada execução) e
  baixa o histórico inteiro: segue abaixo de um minuto.
- O primeiro push com esta mudança roda tudo, porque mexe no `checks.yml` e no `main.yml`.
- Filtro novo de área vai no `FILTERS` do `checks.yml`; o `!` tira um caminho da área.
- O script tem testes próprios (`tools/ci/changes_test.py`: filtros reais do `checks.yml`,
  provas, execução descartada ou cancelada, reexecução antiga, publicação mais nova, limite
  de 30, API fora, PR, manual e "migration leva o Supabase junto"), rodados no início do
  `changes`; se um teste falhar, o `checks` falha e nada é publicado.
- Volta atrás: reverter o commit que trocou o `changes` restaura a última execução verde
  como base.
