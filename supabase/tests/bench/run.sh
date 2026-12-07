#!/usr/bin/env bash
# Measures the agenda functions in the volume of the 6-month goal with a
# margin of 10 (spec 005, SC-003, SC-004, FR-070; quickstart.md, section 5):
# 25 salons with 10 professionals each, schedules from 9h to 19h with lunch,
# 60 days with about 60% of the agenda taken. Everything runs in one
# transaction that is rolled back.
#
# Only for the local stack: the script refuses any other host, and the SQL
# refuses a database without the well-known development JWT secret.
#
#   supabase/tests/bench/run.sh            # every measure
#   supabase/tests/bench/run.sh booking    # only book, reschedule and cancel (M6)
#   supabase/tests/bench/run.sh clients    # only the records and the booking by the salon (spec 008)
set -euo pipefail

DB_URL="${DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"
case "$DB_URL" in
  *@127.0.0.1:54322/*|*@localhost:54322/*) ;;
  *) echo "bench: only the local stack (127.0.0.1:54322) is allowed" >&2; exit 1 ;;
esac

HERE="$(cd "$(dirname "$0")" && pwd)"
MODE="${1:-all}"

# The test helpers (tests schema) must exist: they come from the pgTAP run.
psql "$DB_URL" -X -q -c "create extension if not exists pgtap with schema extensions" >/dev/null
psql "$DB_URL" -X -q -v ON_ERROR_STOP=1 -f "$HERE/../database/001_helpers.test.sql" >/dev/null

psql "$DB_URL" -X -q -v ON_ERROR_STOP=1 -v mode="$MODE" <<SQL
\set QUIET on
\pset tuples_only on
\pset format unaligned
begin;
\i $HERE/generate.psql
\i $HERE/measure.psql
rollback;
SQL
