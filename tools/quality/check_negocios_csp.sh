#!/usr/bin/env bash
# Checks the _headers of Horélia Negócios on the web (spec 010, T099; ADR-0031,
# ADR-0038 to ADR-0040; contract in
# specs/010-negocios-acesso-e-publicacao/contracts/web-e-avisos.md):
#   - the Content-Security-Policy of "/*" has only the directives and origins of
#     the contract: no 'unsafe-inline' in script-src, no wildcard, nothing else;
#   - Strict-Transport-Security with at least one year;
#   - X-Content-Type-Options: nosniff, a Referrer-Policy, a Permissions-Policy
#     and Cross-Origin-Opener-Policy: same-origin (finding B7 of the security
#     review);
#   - Cache-Control: no-cache on the files that must never be stale.
#
#   tools/quality/check_negocios_csp.sh                      # the source file, with markers
#   tools/quality/check_negocios_csp.sh --published <file>   # the build, markers replaced
#
# In the source file the Supabase and Sentry origins must be the markers
# <projeto> and <host-de-ingestao-do-sentry>; with --published they must be real
# hosts (https://<20 letters>.supabase.co, the Sentry ingest host or nothing) and
# no marker may be left. The Google Maps origins stay out until the key exists
# (choice P1 of spec 010). Exit 0 when in order, 1 with every problem listed.
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
published=false
file="$here/../../apps/negocios/web/_headers"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --published) published=true ;;
    -*) echo "Opção desconhecida: $1" >&2; exit 2 ;;
    *) file="$1" ;;
  esac
  shift
done
if [[ ! -f "$file" ]]; then
  echo "Arquivo não encontrado: $file" >&2
  exit 2
fi

problems=()
problem() { problems+=("$1"); }

# Headers of one path block of the _headers file (Cloudflare Pages format: a
# path at column 0, its headers indented below, "#" comments).
headers_of() {
  awk -v want="$1" '
    /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
    /^[^[:space:]]/ { current = $0; sub(/[[:space:]]+$/, "", current); next }
    current == want { line = $0; sub(/^[[:space:]]+/, "", line); print line }
  ' "$file"
}

all="$(headers_of '/*')"
csp_lines="$(grep -i '^Content-Security-Policy:' <<<"$all" || true)"
csp_count="$(grep -c . <<<"$csp_lines" || true)"
if [[ "$csp_count" -ne 1 ]]; then
  problem "\"/*\" precisa de exatamente um Content-Security-Policy (achei $csp_count)"
  csp_lines=""
fi
csp="${csp_lines#*:}"

if $published; then
  supabase_re='^https://[a-z0-9]{20}\.supabase\.co$'
  sentry_re='^https://o[0-9]+\.ingest(\.[a-z]{2})?\.sentry\.io$'
  markers="$(grep -v '^[[:space:]]*#' "$file" | grep -o '<[^>]*>' | sort -u | tr '\n' ' ')"
  if [[ -n "$markers" ]]; then
    problem "marcador sem trocar no arquivo publicado: $markers"
  fi
else
  supabase_re='^https://<projeto>\.supabase\.co$'
  sentry_re='^https://<host-de-ingestao-do-sentry>$'
fi

# Allowed sources per directive. SUPABASE, SUPABASE_WS and SENTRY are checked
# against the patterns above.
declare -A allowed=(
  [default-src]="'self'"
  [script-src]="'self' 'wasm-unsafe-eval' https://challenges.cloudflare.com"
  [style-src]="'self' 'unsafe-inline'"
  [connect-src]="'self' SUPABASE SUPABASE_WS SENTRY"
  [img-src]="'self' SUPABASE data:"
  [frame-src]="https://challenges.cloudflare.com"
  [worker-src]="'self'"
  [object-src]="'none'"
  [base-uri]="'self'"
  [form-action]="'none'"
  [frame-ancestors]="'none'"
)
# Sources that must be there (the optional ones: the Sentry origin).
declare -A required=(
  [default-src]="'self'"
  [script-src]="'self' 'wasm-unsafe-eval' https://challenges.cloudflare.com"
  [style-src]="'self' 'unsafe-inline'"
  [connect-src]="'self' SUPABASE SUPABASE_WS"
  [img-src]="'self' SUPABASE data:"
  [frame-src]="https://challenges.cloudflare.com"
  [worker-src]="'self'"
  [object-src]="'none'"
  [base-uri]="'self'"
  [form-action]="'none'"
  [frame-ancestors]="'none'"
)

# The kind of a source: one of the names above, or the source itself.
kind_of() {
  local source="$1"
  if [[ "$source" =~ $supabase_re ]]; then echo SUPABASE; return; fi
  if [[ "$source" == wss://* && "https://${source#wss://}" =~ $supabase_re ]]; then
    echo SUPABASE_WS
    return
  fi
  if [[ "$source" =~ $sentry_re ]]; then echo SENTRY; return; fi
  echo "$source"
}

declare -A seen=()
supabase_hosts=()
if [[ -n "$csp" ]]; then
  IFS=';' read -r -a directives <<<"$csp"
  for raw in "${directives[@]}"; do
    read -r -a words <<<"$raw"
    [[ ${#words[@]} -eq 0 ]] && continue
    name="${words[0],,}"
    sources=("${words[@]:1}")
    if [[ -n "${seen[$name]:-}" ]]; then
      problem "diretiva repetida: $name"
      continue
    fi
    seen[$name]=1
    if [[ -z "${allowed[$name]:-}" ]]; then
      problem "diretiva fora do contrato: $name"
      continue
    fi
    kinds=" "
    for source in "${sources[@]}"; do
      if [[ "$source" == *"*"* ]]; then
        problem "curinga em $name: $source"
        continue
      fi
      if [[ "$name" == script-src && "$source" == "'unsafe-inline'" ]]; then
        problem "script-src com 'unsafe-inline' (ADR-0031: nunca)"
        continue
      fi
      kind="$(kind_of "$source")"
      case "$kind" in
        SUPABASE) supabase_hosts+=("${source#https://}") ;;
        SUPABASE_WS) supabase_hosts+=("${source#wss://}") ;;
      esac
      if [[ " ${allowed[$name]} " != *" $kind "* ]]; then
        problem "origem fora da lista em $name: $source"
        continue
      fi
      kinds+="$kind "
    done
    for need in ${required[$name]}; do
      if [[ "$kinds" != *" $need "* ]]; then
        case "$need" in
          SUPABASE) need="a origem https do Supabase" ;;
          SUPABASE_WS) need="a origem wss do Supabase" ;;
        esac
        problem "falta em $name: $need"
      fi
    done
  done
  for name in "${!required[@]}"; do
    [[ -z "${seen[$name]:-}" ]] && problem "falta a diretiva $name"
  done
  if [[ ${#supabase_hosts[@]} -gt 0 ]] && [[ "$(printf '%s\n' "${supabase_hosts[@]}" | sort -u | wc -l)" -ne 1 ]]; then
    problem "mais de um projeto Supabase na CSP: $(printf '%s ' "${supabase_hosts[@]}" | xargs -n1 | sort -u | tr '\n' ' ')"
  fi
fi

hsts="$(grep -i '^Strict-Transport-Security:' <<<"$all" || true)"
max_age="$(grep -oiE 'max-age=[0-9]+' <<<"$hsts" | head -1 | cut -d= -f2)"
if [[ -z "$max_age" || "$max_age" -lt 31536000 ]]; then
  problem "\"/*\" precisa de Strict-Transport-Security com max-age de pelo menos 31536000"
fi

# The other headers of "/*" (finding B7 of the security review): each one
# once, with its value.
header_value() {
  local lines count
  lines="$(grep -i "^$1:" <<<"$all" || true)"
  count="$(grep -c . <<<"$lines" || true)"
  if [[ "$count" -ne 1 ]]; then
    echo "#$count"
    return
  fi
  local value="${lines#*:}"
  value="${value#"${value%%[![:space:]]*}"}"
  echo "${value%"${value##*[![:space:]]}"}"
}
nosniff="$(header_value X-Content-Type-Options)"
if [[ "${nosniff,,}" != nosniff ]]; then
  problem "\"/*\" precisa de exatamente um X-Content-Type-Options: nosniff"
fi
referrer="$(header_value Referrer-Policy)"
if [[ -z "$referrer" || "$referrer" == \#* || "${referrer,,}" == *unsafe-url* ]]; then
  problem "\"/*\" precisa de exatamente um Referrer-Policy, sem unsafe-url"
fi
permissions="$(header_value Permissions-Policy)"
if [[ -z "$permissions" || "$permissions" == \#* ]]; then
  problem "\"/*\" precisa de exatamente um Permissions-Policy"
fi
coop="$(header_value Cross-Origin-Opener-Policy)"
if [[ "${coop,,}" != same-origin ]]; then
  problem "\"/*\" precisa de exatamente um Cross-Origin-Opener-Policy: same-origin"
fi

for path in / /index.html /version.json /flutter_bootstrap.js /main.dart.js /push-sw.js /offline.html /turnstile.html /turnstile.js; do
  if ! headers_of "$path" | grep -qiE '^Cache-Control:[[:space:]]*no-cache[[:space:]]*$'; then
    problem "falta Cache-Control: no-cache em $path"
  fi
done

if [[ ${#problems[@]} -gt 0 ]]; then
  echo "Cabeçalhos do Negócios fora do contrato ($file):"
  printf '  - %s\n' "${problems[@]}"
  exit 1
fi
mode="arquivo do repositório"
$published && mode="arquivo publicado"
echo "Cabeçalhos do Negócios em ordem ($mode): CSP do contrato, HSTS, nosniff, Referrer-Policy, Permissions-Policy, COOP e no-cache."
