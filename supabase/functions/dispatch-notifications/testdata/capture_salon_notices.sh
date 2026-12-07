#!/usr/bin/env bash
# Writes claim_notification_deliveries.salon_notices.json from the database of
# the local stack (capture_salon_notices.psql): what the claim hands over for
# the three notices of spec 008, in the order booked, rescheduled, merge
# request. The contract test in ../handler_test.ts reads it. Only the local
# stack; nothing stays in the database. Run after `npx supabase db reset`,
# from the repository root:
#
#   bash supabase/functions/dispatch-notifications/testdata/capture_salon_notices.sh
#
# Until supabase/tests/fixtures/generate.psql writes these answers with the
# others, this is where they come from.
set -euo pipefail

DB_URL="${DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"
case "$DB_URL" in
  *@127.0.0.1:54322/*|*@localhost:54322/*) ;;
  *) echo "capture: only the local stack (127.0.0.1:54322) is allowed" >&2; exit 1 ;;
esac
HERE="$(cd "$(dirname "$0")" && pwd)"
RAW="$(mktemp)"
trap 'rm -f "$RAW"' EXIT
psql "$DB_URL" -X -q -A -t -v ON_ERROR_STOP=1 -v out="$RAW" -f "$HERE/capture_salon_notices.psql" >/dev/null
OUT="$HERE/claim_notification_deliveries.salon_notices.json"
jq '[
  ("appointment_booked_by_establishment", "appointment_rescheduled_by_establishment", "client_merge_request")
  as $kind | .[] | select(.kind == $kind)
]' "$RAW" >"$OUT"
if [ "$(jq length "$OUT")" != 3 ]; then
  echo "capture: expected the three notices, got $(jq -c '[.[].kind]' "$OUT")" >&2
  exit 1
fi
(cd "$HERE/.." && deno fmt -q "testdata/$(basename "$OUT")")
echo "capture: $(jq -c '[.[].kind]' "$OUT")"
