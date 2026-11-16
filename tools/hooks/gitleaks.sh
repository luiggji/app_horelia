#!/bin/sh
# Procura segredos (chaves, tokens, senhas) no que está sendo commitado.
set -e

if ! command -v gitleaks >/dev/null 2>&1; then
  cat >&2 <<'MSG'
gitleaks não está instalado, e o commit foi barrado para não passar segredo sem conferência.
Instale e tente de novo:
  Windows:  winget install Gitleaks.Gitleaks
  macOS:    brew install gitleaks
  Com Go:   go install github.com/zricethezav/gitleaks/v8@v8.30.1
Mais detalhes em docs/engineering/WORKFLOW.md, seção 2.5.
MSG
  exit 1
fi

exec gitleaks git --pre-commit --staged --redact --no-banner --verbose
