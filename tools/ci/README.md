# Ferramentas do CI

| Arquivo | O que faz |
|---|---|
| `changes.py` | Decide quais áreas do CI rodam (job `changes` do `checks.yml`; ADR-0036). No push da `main`, compara cada área com o último commit em que o job dela passou. Só lê: git e `gh api`. |
| `changes_test.py` | Testes do `changes.py`; rodam no início do job `changes`. |

Rodar os testes:

```bash
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tools/ci -p '*_test.py'
```

Reproduzir a decisão de um push antigo sem chamar a API (precisa do histórico inteiro,
`git fetch --unshallow`):

```bash
# runs.json: gh api "repos/<dono>/<repo>/actions/workflows/main.yml/runs?branch=main&per_page=100"
# jobs/<id>.json: gh api "repos/<dono>/<repo>/actions/runs/<id>/jobs?filter=latest&per_page=100"
FILTERS="$(...o bloco FILTERS do checks.yml...)" EVENT=push REF=refs/heads/main \
  HEAD_SHA=<commit do push> CI_RUNS_FIXTURE=<pasta> CI_CUTOFF=<created_at da execução> \
  python3 tools/ci/changes.py
```
