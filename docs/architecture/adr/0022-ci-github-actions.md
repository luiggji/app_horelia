# ADR-0022: CI no GitHub Actions: checagens por área, ações fixadas e minutos contados

- Status: aceito (atualizado em 23/11/2026: na `main`, a comparação parte da última execução verde; em 02/12/2026, cada área parte do último commit em que ela passou: ADR-0036)
- Data: 16/11/2026

## Contexto

O bloco 9 do Sprint 0 liga o CI. Alguns fatos pesam nas escolhas:

- O repositório é privado. A conta gratuita do GitHub dá cerca de 2.000 minutos de
  Linux por mês, e cada job conta pelo menos um minuto.
- Quase todo commit vai direto para a `main`, até o beta aberto (`CLAUDE.md`, seção 10).
- Muitos commits só mexem em documentação.
- O build Android ainda não tinha rodado em nenhuma máquina: a sessão na nuvem não tem
  Android SDK, e o dono ainda não testou no celular.

## Decisão

**Três arquivos.**
- `checks.yml`: reutilizável, com as checagens comuns.
- `pr.yml`: chama as checagens e confere o título do PR.
- `main.yml`: confere as mensagens dos commits enviados, chama as checagens, gera o APK
  `stg` e aplica as migrations no projeto da nuvem.

**Cada área roda quando os arquivos dela mudam** (`dorny/paths-filter`). Uma execução
manual (`workflow_dispatch`) roda tudo.

| Job | Roda quando muda |
|---|---|
| gitleaks (histórico inteiro) | sempre |
| commitlint | sempre (na `main`: os commits do push; no PR: o título) |
| Flutter: format, analyze, código gerado, testes, goldens e cobertura de 80% | `apps/`, `packages/`, `pubspec.*`, `.fvmrc`, `tools/quality/` |
| Supabase: `db start` (migrations e seed), pgTAP e lint do `public` | `supabase/`, `package*.json` |
| APK Android `stg` (artefato por 14 dias) | `apps/cliente/`, `packages/`, `pubspec.lock`, `.fvmrc` |
| Migrations no projeto da nuvem (Environment `staging`) | `supabase/migrations/` |

Um commit só de documentação gasta uns 3 minutos; um que mexe em tudo, perto de 25.

**Versões fixadas.**
- Toda ação de terceiros é fixada pelo hash do commit, com a versão em comentário.
- O Flutter sai do `.fvmrc`, a CLI do Supabase e o commitlint do `package-lock.json`
  (`npm ci --ignore-scripts`, sem rodar scripts de instalação).
- O gitleaks é compilado com `go install` numa versão fixa, conferida pela base de hashes
  do Go.

**APK `stg`.** Endereço do projeto e chave publicável vêm das *variáveis* do Environment
`staging`, não de segredos, porque os dois vão dentro do app de qualquer jeito. Sem elas,
o build roda com os valores de exemplo, só para conferir a configuração do Android.

**Migrations na nuvem.**
- Credenciais: o token de acesso e a senha do banco ficam nos segredos do Environment
  `staging`; o ID do projeto, nas variáveis.
- Sem as credenciais, o job avisa e não aplica nada, e o CI continua verde.
- Antes de aplicar, um `--dry-run` lista as migrations no log.
- As execuções da `main` esperam umas pelas outras em vez de serem canceladas, para uma
  migration nunca parar no meio.

**Ainda não entram:**
- distribuição interna do APK (Firebase, no bloco 10);
- builds de loja e `release.yml`;
- `db-release.yml`, que espera o projeto de produção (ADR-0021);
- `nightly.yml`, que espera os testes E2E.

## Alternativas

- **Rodar tudo em todo push:** por volta de 25 minutos por commit, o que esgota os 2.000
  minutos em poucos dias de trabalho.
- **`gitleaks-action` e `supabase/setup-cli`:** mais duas ações de terceiros. As
  ferramentas já estão fixadas no repositório (Go e `package.json`).
- **Build Android só no release:** o primeiro erro de configuração do Gradle apareceria
  só na hora de publicar.

## Consequências

- O CI é a primeira máquina a compilar o app para Android.
- Um job pulado aparece como "skipped" no GitHub, e isso não é falha.
- Mudou algo que só uma área usa (por exemplo, um script novo em `tools/`)? Inclua o
  caminho no filtro dela em `checks.yml`.
- Se os minutos apertarem, o primeiro corte é o APK, que pode passar a rodar só sob
  demanda.
- **Na `main`, "mudou" é desde a última execução verde** (23/11/2026). O GitHub guarda
  só a execução pendente mais nova do grupo `main`: as outras são descartadas antes de
  começar. Comparando só com o `before` do push, uma migration de uma execução
  descartada ficou sem aplicar. Agora o job `changes` busca pela API (`gh`, permissão
  `actions: read`) o commit da última execução verde do `main.yml` e compara com ele.
  - Sem execução verde, ou com a API fora, roda tudo.
  - Uma execução que falhou volta a ser conferida no push seguinte, até ficar verde.
  - Migration pendente sempre leva junto as checagens do Supabase da mesma execução.
  - No dia a dia o custo é o mesmo: a base é o `before` do push. Só se paga a mais pelo
    que ficou sem conferir.
