# ADR-0014: Ferramentas de processo: Spec Kit, hooks locais e release-please

- Status: aceito
- Data: 16/11/2026
- Detalha: ADR-0007 (commits e release) e ADR-0008 (Spec Kit)

## Contexto

Os ADRs 0007 e 0008 escolheram o Spec Kit, o lefthook, o commitlint, o gitleaks e o
release-please, mas não disseram como cada um é instalado nem em que versão. Como os
commits vão direto na `main`, os hooks locais são a primeira rede de segurança, e
precisam funcionar igual na máquina do dono (Windows) e nas sessões do Claude na nuvem.

## Decisão

| Ferramenta | Versão | Como entra | Para quê |
|---|---|---|---|
| Spec Kit (`specify-cli`) | 1.4.0 | `uv tool install specify-cli==1.4.0`, só para instalar ou atualizar os templates | skills `/speckit-*` em `.claude/skills/`, templates e scripts em `.specify/` |
| lefthook | 2.2.2 | `package.json` da raiz, `npm install` instala os hooks | roda os hooks de `pre-commit` e `commit-msg` |
| commitlint | 21.2.4 | `package.json` da raiz | confere o Conventional Commit, os escopos e a ausência de marca de IA |
| gitleaks | 8.30.1 | binário instalado em cada máquina (winget, brew ou `go install`) | barra segredo no commit |
| release-please-action | 5.0.0, fixada pelo SHA | `.github/workflows/release-please.yml` | PR de release e tags por componente |

- O `package.json` da raiz existe só para os hooks: nada dele entra nos apps. As
  ferramentas de design continuam isoladas em `tools/design/` (ADR-0012).
- O `specify init` foi rodado com `--here --force --integration claude --script sh`. A
  constitution existente foi preservada (conferido pelo hash antes e depois).
- O hook de formatação usa o Dart do FVM quando ele existe, para formatar igual em
  qualquer máquina. O `pre-push` (análise e testes pelo Melos) entra no bloco 2 do
  Sprint 0, junto com o workspace.
- Além das regras do Conventional Commits, o commitlint exige escopo da lista do
  `CLAUDE.md`, resumo de até 72 caracteres e recusa `Co-Authored-By`, `Claude-Session` e
  "Generated with Claude".
- O release-please trata `apps/cliente` e `apps/negocios` como pacotes Dart (versão no
  `pubspec.yaml`) e `supabase` como pacote simples (`version.txt`). O título do PR de
  release usa o escopo `release`, para passar no commitlint.

## Alternativas

- **commitlint em Dart (`commitlint_cli`):** evita o Node, mas depende do workspace Dart
  (bloco 2) e é bem menos usado que o original.
- **husky no lugar do lefthook:** só roda com Node e é mais lento em hooks paralelos. O
  lefthook já estava escolhido no ADR-0007.
- **framework `pre-commit` (Python):** mais um runtime na máquina do dono, só para hooks.
- **gitleaks pelo Docker:** dispensa instalar o binário, mas deixa cada commit bem mais
  lento.

## Consequências

- Cada clone precisa, uma vez: Node 22.12 ou mais novo, `npm install` na raiz e o
  gitleaks instalado. Sem o gitleaks, o commit é barrado com a instrução de instalação.
- Commit fora do padrão e segredo no commit são recusados na máquina, antes de chegar à
  `main`. O CI (bloco 9) repete as duas checagens.
- Os templates do Spec Kit vêm em inglês. As specs continuam em português (`CLAUDE.md`,
  seção 9); se o template atrapalhar, ele é adaptado na primeira spec.
- Para o release-please abrir o PR de release, o repositório precisa permitir que o
  GitHub Actions crie pull requests (Settings, Actions, General, Workflow permissions).
- Atualizar uma dessas ferramentas é mudança de versão neste ADR, num commit próprio.
