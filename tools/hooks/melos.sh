#!/bin/sh
# Roda o Melos na versão fixada no pubspec.yaml da raiz, com o Dart do projeto (FVM
# quando existe). Não depende de o Melos estar instalado globalmente.
set -e

if command -v fvm >/dev/null 2>&1 && [ -f .fvmrc ]; then
  exec fvm dart run melos "$@"
elif command -v dart >/dev/null 2>&1; then
  exec dart run melos "$@"
fi

echo "melos: Dart não encontrado. Instale o Flutter pelo FVM (ver docs/engineering/WORKFLOW.md, seção 2.5)." >&2
exit 1
