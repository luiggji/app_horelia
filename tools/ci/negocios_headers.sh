#!/usr/bin/env bash
# Fills the markers of apps/negocios/web/_headers for publication (job
# negocios-web of main.yml; spec 010, T101; ADR-0031):
#   <projeto>                     -> the project id of SUPABASE_URL
#   <host-de-ingestao-do-sentry>  -> the host of SENTRY_DSN; without a DSN the
#                                    origin leaves the CSP
#
#   SUPABASE_URL=https://abc.supabase.co SENTRY_DSN=... \
#     tools/ci/negocios_headers.sh <_headers in> <_headers out>
#
# Neither value is a secret: both ship inside the app. Refuses a URL that is not
# https://<20 letters or digits>.supabase.co or a DSN without an ingest host, so a
# typo never reaches the published CSP. tools/quality/check_negocios_csp.sh
# --published checks the result.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Uso: SUPABASE_URL=... [SENTRY_DSN=...] $0 <entrada> <saída>" >&2
  exit 2
fi
in="$1"
out="$2"
url="${SUPABASE_URL:-}"
dsn="${SENTRY_DSN:-}"

url="${url%/}"
if [[ ! "$url" =~ ^https://([a-z0-9]{20})\.supabase\.co$ ]]; then
  echo "SUPABASE_URL fora do formato https://<id do projeto>.supabase.co" >&2
  exit 1
fi
project="${BASH_REMATCH[1]}"

sentry_host=""
if [[ -n "$dsn" ]]; then
  # https://<public key>@o123.ingest.us.sentry.io/456
  if [[ ! "$dsn" =~ ^https://[^@/]+@(o[0-9]+\.ingest(\.[a-z]{2})?\.sentry\.io)/[0-9]+$ ]]; then
    echo "SENTRY_DSN fora do formato https://<chave>@o<n>.ingest.<região>.sentry.io/<projeto>" >&2
    exit 1
  fi
  sentry_host="${BASH_REMATCH[1]}"
fi

if [[ -n "$sentry_host" ]]; then
  sed -e "s#<projeto>#${project}#g" \
    -e "s#<host-de-ingestao-do-sentry>#${sentry_host}#g" "$in" > "$out.tmp"
else
  sed -e "s#<projeto>#${project}#g" \
    -e "s# https://<host-de-ingestao-do-sentry>##g" "$in" > "$out.tmp"
fi
mv "$out.tmp" "$out"
echo "Cabeçalhos preenchidos para o projeto $project${sentry_host:+ e o Sentry em $sentry_host}."
