#!/usr/bin/env bash
# Fails when demonstration data is still in the client app (spec 002, FR-010;
# research R4). The release workflow runs it before a store build: the demo
# photos and data go away as each epic connects the real data.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
found=0
for path in apps/cliente/assets/demo apps/cliente/lib/demo; do
  if [[ -e "$root/$path" ]]; then
    echo "Demonstração ainda no app: $path" >&2
    found=1
  fi
done
if [[ $found -eq 1 ]]; then
  echo "Build de loja bloqueado: troque os dados de demonstração pelos reais (spec 002, FR-010)." >&2
  exit 1
fi
echo "Sem dados de demonstração no app."
