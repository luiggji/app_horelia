#!/usr/bin/env bash
# Tests for check_negocios_real_data.sh (spec 005, T147). Runs in a second:
#   tools/quality/check_negocios_real_data_test.sh
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/../.." && pwd)"
check="$here/check_negocios_real_data.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
failures=0

indent() {
  local line
  while IFS= read -r line; do printf '  %s\n' "$line"; done <<<"$1"
}

expect() {
  local name="$1" want="$2" file="$3"
  shift 3
  local out code
  out="$(bash "$check" "$file" 2>&1)"
  code=$?
  if [[ $code -ne $want ]]; then
    echo "FALHOU: $name (saída $code, esperada $want)"
    indent "$out"
    failures=$((failures + 1))
    return
  fi
  local text
  for text in "$@"; do
    if ! grep -qF -- "$text" <<<"$out"; then
      echo "FALHOU: $name (faltou na saída: $text)"
      indent "$out"
      failures=$((failures + 1))
      return
    fi
  done
  echo "ok: $name"
}

echo '{"SUPABASE_URL": "https://x.supabase.co", "HORELIA_REAL_DATA": true}' \
  > "$tmp/real.json"
expect "dados reais ligados passam" 0 "$tmp/real.json" \
  "com os dados reais ligados"

echo '{"HORELIA_REAL_DATA": false}' > "$tmp/demo.json"
expect "demonstração ligada falha" 1 "$tmp/demo.json" \
  "(está: false)" "Build publicado bloqueado"

echo '{"SUPABASE_URL": "https://x.supabase.co"}' > "$tmp/missing.json"
expect "chave ausente falha" 1 "$tmp/missing.json" "(está: ausente)"

echo '{"HORELIA_REAL_DATA": "true"}' > "$tmp/string.json"
expect "texto em vez de booleano falha" 1 "$tmp/string.json" \
  "Build publicado bloqueado"

echo '{"HORELIA_REAL_DATA": tru' > "$tmp/broken.json"
expect "arquivo quebrado falha" 1 "$tmp/broken.json" "Configuração inválida"

expect "arquivo que não existe falha" 1 "$tmp/none.json" "não encontrada"

expect "exemplo de stg passa" 0 "$root/apps/negocios/config/stg.example.json"
expect "exemplo de prod passa" 0 "$root/apps/negocios/config/prod.example.json"
expect "exemplo de dev (demonstração) falha" 1 \
  "$root/apps/negocios/config/dev.example.json"

if [[ $failures -gt 0 ]]; then
  echo "$failures caso(s) falharam."
  exit 1
fi
echo "Todos os casos passaram."
