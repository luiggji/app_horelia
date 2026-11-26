#!/usr/bin/env bash
# The race of SC-001 (spec 005, US-042, FR-022; research R6, R24): ten real
# sessions, each with the role and the claims of one person, as the Data API
# would run them, released at the same instant by an advisory lock, then the
# outcome is checked. One run creates its own salons and people with fresh
# ids and removes them at the end, even when a scenario fails
# (cleanup.psql), so the order with the pgTAP files does not matter.
#
# Only for the local stack: refuses any other host.
#
#   supabase/tests/concurrency/run.sh
set -euo pipefail

DB_URL="${DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"
case "$DB_URL" in
  *@127.0.0.1:54322/*|*@localhost:54322/*) ;;
  *) echo "concurrency: only the local stack (127.0.0.1:54322) is allowed" >&2; exit 1 ;;
esac

HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$(mktemp -d)"
RUN=""
cleanup() {
  if [ -n "$RUN" ]; then
    psql "$DB_URL" -X -q -v ON_ERROR_STOP=1 -v run="$RUN" -f "$HERE/cleanup.psql" >/dev/null || echo "concurrency: clean-up failed" >&2
  fi
  rm -rf "$WORK"
}
trap cleanup EXIT
LOCK_KEY=$((RANDOM * 32768 + RANDOM))
FAILED=0

sql() { psql "$DB_URL" -X -q -v ON_ERROR_STOP=1 -t -A "$@"; }

# The helpers of the pgTAP files (the `tests` schema), then the fixture of
# this run: a run id that prefixes every id.
psql "$DB_URL" -X -q -c "create extension if not exists pgtap with schema extensions" >/dev/null
sql -f "$HERE/../database/001_helpers.test.sql" >/dev/null
RUN="$(sql -c "select substr(md5(random()::text), 1, 8)")"
sql -v run="$RUN" -f "$HERE/fixture.psql" >/dev/null

# The id of a person of the fixture (client:1, ana), and of a record of a
# salon (rec ana a, rec escova b).
ref() { sql -c "select tests.ref(md5('$RUN')::uuid, '$1')"; }
rec() { sql -c "select tests.ref(tests.ref(md5('$RUN')::uuid, 'salon:$2'), '$1')"; }

# Runs one statement as a person (role authenticated with her claims), after
# the barrier opens. Prints the JSON answer or the error message.
as_person() {
  local person="$1" statement="$2" out="$3"
  psql "$DB_URL" -X -q -t -A >"$out" 2>&1 <<SQL || true
select pg_advisory_lock_shared($LOCK_KEY);
select pg_advisory_unlock_shared($LOCK_KEY);
select set_config('request.jwt.claims', json_build_object('sub', '$person', 'role', 'authenticated')::text, false);
select set_config('request.jwt.claim.sub', '$person', false);
set role authenticated;
$statement
SQL
}

# Releases the statements written to $WORK/<scenario>/<n>.job together.
race() {
  local dir="$1"
  local barrier_ready="$WORK/barrier_ready"
  rm -f "$barrier_ready"
  (psql "$DB_URL" -X -q -t -A -c "select pg_advisory_lock($LOCK_KEY)" -c "\\! touch $barrier_ready" -c "select pg_sleep(2)" \
     -c "select pg_advisory_unlock($LOCK_KEY)" >/dev/null) &
  local barrier=$!
  until [ -f "$barrier_ready" ]; do sleep 0.1; done
  local pids=()
  for job in "$dir"/*.job; do
    # shellcheck disable=SC1090
    source "$job"
    as_person "$PERSON" "$STATEMENT" "${job%.job}.out" &
    pids+=($!)
  done
  wait "$barrier"
  for pid in "${pids[@]}"; do wait "$pid"; done
}

job() {
  local dir="$1" n="$2" person="$3" statement="$4"
  mkdir -p "$dir"
  printf 'PERSON=%q\nSTATEMENT=%q\n' "$person" "$statement" >"$dir/$n.job"
}

# count <dir> <pattern>: how many answers match.
count() { cat "$1"/*.out | grep -c -- "$2" || true; }

check() {
  local label="$1" got="$2" want="$3"
  if [ "$got" = "$want" ]; then
    echo "ok - $label"
  else
    echo "not ok - $label (got $got, want $want)"
    FAILED=1
  fi
}

# One line: lines <service> <staff or empty> <salon>.
lines() {
  local staff="null"
  if [ -n "$2" ]; then staff="'$(rec "$2" "$3")'"; fi
  echo "jsonb_build_array(jsonb_build_object('service_id', '$(rec "$1" "$3")', 'staff_member_id', $staff))"
}
# A local time on a day of the scenarios (weeks ahead, ISO weekday 3).
at() { sql -c "select tests.at(tests.agenda_day($1), '$2')"; }
book() { echo "select public.book_appointment('$(ref "salon:$1")', $2, '$3', '$4');"; }

# shellcheck source=/dev/null
for scenario in "$HERE"/scenarios/*.sh; do
  source "$scenario"
done

if [ "$FAILED" -ne 0 ]; then
  echo "concurrency: some scenario failed" >&2
  exit 1
fi
echo "concurrency: every scenario has exactly one winner"
