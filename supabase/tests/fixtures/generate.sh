#!/usr/bin/env bash
# The contract fixtures of spec 005: the JSON answer of every function the
# two apps call, written to supabase/tests/fixtures/rpc/<function>.json, so
# the apps can parse them with their real DTOs and mappers and fail on a
# shape they do not know (Negócios: apps/negocios/test/contract/).
#
# Run after `npx supabase db reset` (it reads the fictional seed: the client
# cliente.local@horelia.test and the owner of Studio Bela Flor, who also
# attends). Values move with the day of the reset; the keys do not. Only for
# the local stack. Nothing is written to the database: one transaction,
# rolled back.
#
#   supabase/tests/fixtures/generate.sh
set -euo pipefail

DB_URL="${DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"
case "$DB_URL" in
  *@127.0.0.1:54322/*|*@localhost:54322/*) ;;
  *) echo "fixtures: only the local stack (127.0.0.1:54322) is allowed" >&2; exit 1 ;;
esac
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/rpc"
mkdir -p "$OUT"
psql "$DB_URL" -X -q -v ON_ERROR_STOP=1 -v out="$OUT" -f "$HERE/generate.psql"
echo "fixtures: $(ls "$OUT"/*.json | wc -l | tr -d ' ') files in supabase/tests/fixtures/rpc"
