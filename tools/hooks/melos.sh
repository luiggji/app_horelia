#!/bin/sh
# Roda o Melos na versão fixada no pubspec.yaml da raiz, com o Dart do projeto (FVM
# quando existe). Não depende de o Melos estar instalado globalmente.
set -e

# Num worktree, o Git exporta GIT_DIR para o hook. O Flutter lê a própria versão com
# git, e com essa variável ele olha o repositório errado: a versão vira desconhecida e
# o `pub` recusa os pacotes Flutter. Fora do hook a variável não existe.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE

if command -v fvm >/dev/null 2>&1 && [ -f .fvmrc ]; then
  exec fvm dart run melos "$@"
elif command -v flutter >/dev/null 2>&1; then
  # The Dart bundled with Flutter: a standalone Dart SDK earlier on the PATH cannot
  # resolve the Flutter packages of the workspace.
  exec "$(dirname "$(command -v flutter)")/dart" run melos "$@"
elif command -v dart >/dev/null 2>&1; then
  exec dart run melos "$@"
fi

echo "melos: Dart não encontrado. Instale o Flutter pelo FVM (ver docs/engineering/WORKFLOW.md, seção 2.5)." >&2
exit 1
