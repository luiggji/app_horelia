#!/usr/bin/env bash
# Fails when the config of a published Horélia Negócios build does not turn
# the real data on (spec 005, T147): with HORELIA_REAL_DATA missing or false
# the salons would see the demonstration. The publishing job runs it before
# `flutter build web` (T132 of spec 005, spec 010); the app also refuses to
# start a stg or prod build without it (NegociosConfig.ensureFitFor).
#   tools/quality/check_negocios_real_data.sh [apps/negocios/config/stg.json]
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
config="${1:-$root/apps/negocios/config/stg.json}"

if [[ ! -f "$config" ]]; then
  echo "Configuração do Horélia Negócios não encontrada: $config" >&2
  exit 1
fi
if ! jq -e 'type == "object"' "$config" >/dev/null 2>&1; then
  echo "Configuração inválida (não é um objeto JSON): $config" >&2
  exit 1
fi
# Only the JSON boolean true passes; "true" as text does not.
value="$(jq -c 'if has("HORELIA_REAL_DATA") then .HORELIA_REAL_DATA else "ausente" end' "$config")"
if [[ "$value" != "true" ]]; then
  echo "HORELIA_REAL_DATA precisa ser true em $config (está: ${value//\"/})." >&2
  echo "Build publicado bloqueado: o Horélia Negócios mostraria a demonstração aos salões (spec 005, T147)." >&2
  exit 1
fi
echo "Horélia Negócios com os dados reais ligados: $config"
