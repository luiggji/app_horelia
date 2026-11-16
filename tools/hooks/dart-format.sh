#!/bin/sh
# Formata os arquivos Dart do commit com o Dart do projeto: o do FVM quando ele existe,
# para que a formatação seja a mesma da máquina de qualquer pessoa e do CI.
set -e

if command -v fvm >/dev/null 2>&1 && [ -f .fvmrc ]; then
  exec fvm dart format "$@"
elif command -v dart >/dev/null 2>&1; then
  exec dart format "$@"
fi

echo "dart format: Dart não encontrado. Instale o Flutter pelo FVM (ver docs/engineering/WORKFLOW.md, seção 2.5)." >&2
exit 1
