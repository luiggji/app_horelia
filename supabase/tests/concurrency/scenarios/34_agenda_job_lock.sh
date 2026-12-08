# Spec 005 (FR-054, SC-006; T151): two runs of one agenda job never overlap.
# While a first run holds private.job_lock (an advisory lock of its
# transaction), a second private.run_agenda_job of the same job answers
# "skipped: still running" and touches nothing; another job still runs; once
# the first transaction ends, the job runs again. The pgTAP files run in one
# session and cannot show this. The job is auto-close, and the proof is an
# appointment of its own salon left open three days ago. Self-contained: its
# own salon, owner and client (labels *:s34-1), removed by cleanup.psql.
DIR="$WORK/34"
mkdir -p "$DIR"
sql >/dev/null <<SQL
begin;
select tests.create_user('dona-s34-$RUN@corrida.test', 'Dona S34', tests.ref(md5('$RUN')::uuid, 'owner:s34-1'));
select tests.create_agenda_salon(tests.ref(md5('$RUN')::uuid, 'owner:s34-1'), tests.ref(md5('$RUN')::uuid, 'salon:s34-1'), 'Corrida S34 $RUN');
select tests.create_client('cliente-s34-$RUN@corrida.test', 'Cliente S34', '+5543983400001',
  tests.ref(md5('$RUN')::uuid, 'client:s34-1'));
commit;
SQL
SALON_S34="$(ref salon:s34-1)"
APPT_S34="$(sql -c "select tests.add_appointment('$(ref client:s34-1)', '$(rec ana s34-1)',
  date_trunc('hour', now()) - interval '3 days')")"
status34() { sql -c "select status from public.appointments where id = '$APPT_S34'"; }

# The job of the cron, as postgres, inside a transaction that ends after
# $2 seconds: a first run that is still going.
hold34() {
  local ready="$DIR/$1.ready"
  rm -f "$ready"
  psql "$DB_URL" -X -q -t -A >"$DIR/$1.out" 2>&1 <<SQL &
begin;
select 'held ' || private.job_lock('auto-close');
\! touch $ready
select pg_sleep($2);
commit;
SQL
  HOLD34_PID=$!
  until [ -f "$ready" ]; do sleep 0.1; done
}
run34() { sql -c "select private.run_agenda_job('$1')" 2>&1 || true; }

# 1. The lock is held: a second run of the same job does nothing.
hold34 1 3
SECOND34="$(run34 auto-close)"
STATUS_DURING34="$(status34)"
OTHER34="$(run34 waitlist-openings)"
wait "$HOLD34_PID"
check "first run holds the job lock: it has it" "$(grep -c '^held true$' "$DIR/1.out" || true)" 1
check "second run of auto-close while the first holds the lock: skipped" "$SECOND34" "skipped: still running"
check "second run of auto-close while the first holds the lock: nothing closed" "$STATUS_DURING34" "confirmed"
check "another job while auto-close is held: it runs" "$OTHER34" "done"

# 2. The first run ended: the next run does its work.
check "run of auto-close after the first ended: done" "$(run34 auto-close)" "done"
check "run of auto-close after the first ended: the visit left open is closed" "$(status34)" "completed"

# 3. Two runs released at the same instant, each keeping its transaction
#    open for a moment: exactly one runs, the other is skipped.
for n in 1 2; do
  job "$DIR/race" "$n" "$(ref owner:s34-1)" "reset role;
begin;
select private.run_agenda_job('auto-close');
select pg_sleep(1);
commit;"
done
race "$DIR/race"
check "two runs of auto-close at once: one done" "$(count "$DIR/race" '^done$')" 1
check "two runs of auto-close at once: one skipped" "$(count "$DIR/race" '^skipped: still running$')" 1
