#!/usr/bin/env bash
# Tests for check_negocios_csp.sh and tools/ci/negocios_headers.sh (spec 010,
# T099 and T101). Every example is the real apps/negocios/web/_headers with one
# change, so the examples never drift from the file. Runs in a second:
#   tools/quality/check_negocios_csp_test.sh
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/../.." && pwd)"
check="$here/check_negocios_csp.sh"
fill="$root/tools/ci/negocios_headers.sh"
source_headers="$root/apps/negocios/web/_headers"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
failures=0

project="abcdefghijklmnopqrst"
url="https://$project.supabase.co"
dsn="https://0123456789abcdef@o123456.ingest.us.sentry.io/789"

indent() {
  local line
  while IFS= read -r line; do printf '  %s\n' "$line"; done <<<"$1"
}

# expect <name> <exit code> <command...> -- <texts that must be in the output...>
expect() {
  local name="$1" want="$2"
  shift 2
  local cmd=()
  while [[ $# -gt 0 && "$1" != "--" ]]; do cmd+=("$1"); shift; done
  [[ $# -gt 0 ]] && shift
  local out code
  out="$("${cmd[@]}" 2>&1)"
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

# variant <name> <sed expression>: the source file with one change.
variant() {
  sed -e "$2" "$source_headers" > "$tmp/$1"
  echo "$tmp/$1"
}

expect "o _headers do repositório passa" 0 bash "$check" -- \
  "Cabeçalhos do Negócios em ordem (arquivo do repositório)"

expect "script-src com 'unsafe-inline' falha" 1 bash "$check" \
  "$(variant inline "s#script-src 'self'#script-src 'self' 'unsafe-inline'#")" -- \
  "script-src com 'unsafe-inline'"

expect "curinga falha" 1 bash "$check" \
  "$(variant wildcard "s#img-src 'self'#img-src 'self' https://*.supabase.co#")" -- \
  "curinga em img-src: https://*.supabase.co"

expect "estrela sozinha falha" 1 bash "$check" \
  "$(variant star "s#frame-src https://challenges.cloudflare.com#frame-src *#")" -- \
  "curinga em frame-src: *"

expect "Google Maps antes da chave falha" 1 bash "$check" \
  "$(variant maps "s#script-src 'self'#script-src 'self' https://maps.googleapis.com#")" -- \
  "origem fora da lista em script-src: https://maps.googleapis.com"

expect "data: fora de img-src falha" 1 bash "$check" \
  "$(variant data "s#worker-src 'self'#worker-src 'self' data:#")" -- \
  "origem fora da lista em worker-src: data:"

expect "diretiva fora do contrato falha" 1 bash "$check" \
  "$(variant extra "s#; frame-ancestors 'none'#; frame-ancestors 'none'; media-src https://exemplo.com#")" -- \
  "diretiva fora do contrato: media-src"

expect "falta de frame-ancestors falha" 1 bash "$check" \
  "$(variant noframe "s#; frame-ancestors 'none'##")" -- \
  "falta a diretiva frame-ancestors"

expect "falta do Turnstile em frame-src falha" 1 bash "$check" \
  "$(variant noturnstile "s#frame-src https://challenges.cloudflare.com#frame-src 'self'#")" -- \
  "origem fora da lista em frame-src: 'self'" "falta em frame-src: https://challenges.cloudflare.com"

expect "falta do no-cache no push-sw.js falha" 1 bash "$check" \
  "$(variant nocache "/^\/push-sw.js$/,/^$/d")" -- \
  "falta Cache-Control: no-cache em /push-sw.js"

expect "HSTS curto falha" 1 bash "$check" \
  "$(variant hsts "s#max-age=31536000#max-age=600#")" -- \
  "Strict-Transport-Security com max-age de pelo menos 31536000"

expect "falta do nosniff falha" 1 bash "$check" \
  "$(variant nonosniff "/^  X-Content-Type-Options:/d")" -- \
  "precisa de exatamente um X-Content-Type-Options: nosniff"

expect "nosniff com outro valor falha" 1 bash "$check" \
  "$(variant sniff "s#X-Content-Type-Options: nosniff#X-Content-Type-Options: sniff#")" -- \
  "precisa de exatamente um X-Content-Type-Options: nosniff"

expect "nosniff repetido falha" 1 bash "$check" \
  "$(variant twonosniff "s#^  X-Content-Type-Options: nosniff#&\n  X-Content-Type-Options: nosniff#")" -- \
  "precisa de exatamente um X-Content-Type-Options: nosniff"

expect "nosniff só em outro caminho falha" 1 bash "$check" \
  "$(variant movednosniff "/^  X-Content-Type-Options:/d; s#^/index.html\$#&\n  X-Content-Type-Options: nosniff#")" -- \
  "precisa de exatamente um X-Content-Type-Options: nosniff"

expect "falta do Referrer-Policy falha" 1 bash "$check" \
  "$(variant noreferrer "/^  Referrer-Policy:/d")" -- \
  "precisa de exatamente um Referrer-Policy"

expect "Referrer-Policy unsafe-url falha" 1 bash "$check" \
  "$(variant unsafereferrer "s#^  Referrer-Policy: .*#  Referrer-Policy: unsafe-url#")" -- \
  "precisa de exatamente um Referrer-Policy, sem unsafe-url"

expect "falta do Permissions-Policy falha" 1 bash "$check" \
  "$(variant nopermissions "/^  Permissions-Policy:/d")" -- \
  "precisa de exatamente um Permissions-Policy"

expect "falta do Cross-Origin-Opener-Policy falha" 1 bash "$check" \
  "$(variant nocoop "/^  Cross-Origin-Opener-Policy:/d")" -- \
  "precisa de exatamente um Cross-Origin-Opener-Policy: same-origin"

expect "Cross-Origin-Opener-Policy mais frouxo falha" 1 bash "$check" \
  "$(variant loosecoop "s#Cross-Origin-Opener-Policy: same-origin#Cross-Origin-Opener-Policy: same-origin-allow-popups#")" -- \
  "precisa de exatamente um Cross-Origin-Opener-Policy: same-origin"

expect "endereço de verdade no arquivo do repositório falha" 1 bash "$check" \
  "$(variant real "s#<projeto>#$project#g")" -- \
  "origem fora da lista em connect-src: https://$project.supabase.co"

expect "arquivo publicado ainda com marcadores falha" 1 bash "$check" --published "$source_headers" -- \
  "marcador sem trocar no arquivo publicado: <host-de-ingestao-do-sentry> <projeto>"

expect "preencher com o projeto e o Sentry" 0 env SUPABASE_URL="$url" SENTRY_DSN="$dsn" \
  bash "$fill" "$source_headers" "$tmp/published" -- \
  "Cabeçalhos preenchidos para o projeto $project e o Sentry em o123456.ingest.us.sentry.io"

expect "arquivo publicado com o Sentry passa" 0 bash "$check" --published "$tmp/published" -- \
  "Cabeçalhos do Negócios em ordem (arquivo publicado)"

if ! grep -qF "connect-src 'self' $url wss://$project.supabase.co https://o123456.ingest.us.sentry.io;" "$tmp/published"; then
  echo "FALHOU: connect-src preenchido não tem as três origens"
  failures=$((failures + 1))
else
  echo "ok: connect-src preenchido com as três origens"
fi

expect "preencher sem o Sentry" 0 env SUPABASE_URL="$url/" SENTRY_DSN="" \
  bash "$fill" "$source_headers" "$tmp/published-nosentry" -- \
  "Cabeçalhos preenchidos para o projeto $project."

expect "arquivo publicado sem o Sentry passa" 0 bash "$check" --published "$tmp/published-nosentry"

if grep -v "^#" "$tmp/published-nosentry" | grep -q "sentry"; then
  echo "FALHOU: sem o DSN, a origem do Sentry devia sair da CSP"
  failures=$((failures + 1))
else
  echo "ok: sem o DSN, a origem do Sentry sai da CSP"
fi

sed "s#img-src 'self' $url#img-src 'self' https://zzzzzzzzzzzzzzzzzzzz.supabase.co#" "$tmp/published" > "$tmp/two-projects"
expect "dois projetos Supabase no publicado falham" 1 bash "$check" --published "$tmp/two-projects" -- \
  "mais de um projeto Supabase na CSP"

expect "endereço do Supabase fora do formato é recusado" 1 env SUPABASE_URL="https://exemplo.com" \
  bash "$fill" "$source_headers" "$tmp/bad" -- \
  "SUPABASE_URL fora do formato"

expect "DSN fora do formato é recusado" 1 env SUPABASE_URL="$url" SENTRY_DSN="https://chave@exemplo.com/1" \
  bash "$fill" "$source_headers" "$tmp/bad" -- \
  "SENTRY_DSN fora do formato"

expect "arquivo que não existe" 2 bash "$check" "$tmp/nao-existe" -- "Arquivo não encontrado"

if [[ $failures -gt 0 ]]; then
  echo "$failures teste(s) falharam."
  exit 1
fi
echo "Todos os testes da checagem dos cabeçalhos passaram."
