# A closure of the salon, and a holiday it stops opening on, against a
# booking on that day kept open on purpose (spec 009; security review of
# the spec 009 database, M1): never a confirmed time on a closed day. A
# booking that holds its commit makes the closure wait (the closure takes
# the salon FOR UPDATE) and then refuse agenda_conflict. A closure that holds
# its commit makes the booking wait and then find the day closed; that order
# needs the booking to take the salon first (private.lock_bookable_establishment,
# fix of spec 005 in 20261202140100): without it the round is skipped.
DIR="$WORK/20"
mkdir -p "$DIR"
# Self-contained: its own salon, owner and clients (labels *:s20-N).
sql >/dev/null <<SQL
begin;
select tests.create_user('dona-s20-$RUN@corrida.test', 'Dona S20', tests.ref(md5('$RUN')::uuid, 'owner:s20-1'));
select tests.create_agenda_salon(tests.ref(md5('$RUN')::uuid, 'owner:s20-1'), tests.ref(md5('$RUN')::uuid, 'salon:s20-1'), 'Corrida S20 $RUN');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select tests.ref(md5('$RUN')::uuid, 'salon:s20-1'), h.id from public.holidays h;
select tests.create_client('cliente-s20-' || n || '-$RUN@corrida.test', 'Cliente S20 ' || n, '+554398200000' || n,
  tests.ref(md5('$RUN')::uuid, 'client:s20-' || n)) from generate_series(1, 2) as n;
commit;
SQL
OWNER_S20="$(ref owner:s20-1)"
SALON_S20="$(ref salon:s20-1)"
DAY_S20="$(sql -c "select tests.agenda_day(5)")"
HAS_LOCK_S20="$(sql -c "select exists (select 1 from pg_proc where proname = 'lock_bookable_establishment')")"
hold20() {
  psql "$DB_URL" -X -q -t -A >"$3" 2>&1 <<SQL &
select set_config('request.jwt.claims', json_build_object('sub', '$1', 'role', 'authenticated')::text, false);
select set_config('request.jwt.claim.sub', '$1', false);
set role authenticated;
begin;
$2
select pg_sleep(2);
commit;
SQL
  HOLD20_PID=$!
  sleep 0.5
}
now20() {
  psql "$DB_URL" -X -q -t -A >"$3" 2>&1 <<SQL || true
select set_config('request.jwt.claims', json_build_object('sub', '$1', 'role', 'authenticated')::text, false);
select set_config('request.jwt.claim.sub', '$1', false);
set role authenticated;
$2
SQL
}
closed_confirmed20() {
  sql -c "select count(*) from public.appointments a where a.establishment_id = '$SALON_S20'
          and a.status in ('confirmed', 'attendance_confirmed')
          and private.is_closed_day(a.establishment_id, private.local_date(a.starts_at, 'America/Sao_Paulo'))"
}

# 1. The booking holds its commit; the closure of that day comes during it.
hold20 "$(ref client:s20-1)" "$(book s20-1 "$(lines escova ana s20-1)" "$(sql -c "select tests.at('$DAY_S20'::date, '10:00')")" "$(sql -c 'select gen_random_uuid()')")" "$DIR/1a.out"
now20 "$OWNER_S20" "select 'closed ' || public.add_establishment_closure('$SALON_S20', '$DAY_S20', '$DAY_S20');" "$DIR/1b.out"
wait "$HOLD20_PID"
check "held booking then closure: the booking stands" "$(grep -c '"display_status"' "$DIR/1a.out" || true)" 1
check "held booking then closure: the closure waited and was refused" "$(grep -c 'agenda_conflict' "$DIR/1b.out" || true)" 1
check "held booking then closure: never a confirmed time on a closed day" "$(closed_confirmed20)" 0

# 2. The closure holds its commit; a booking on that day comes during it.
DAY2_S20="$(sql -c "select tests.agenda_day(5) + 1")"
if [ "$HAS_LOCK_S20" = "t" ]; then
  hold20 "$OWNER_S20" "select 'closed ' || public.add_establishment_closure('$SALON_S20', '$DAY2_S20', '$DAY2_S20');" "$DIR/2a.out"
  now20 "$(ref client:s20-2)" "$(book s20-1 "$(lines escova juliana s20-1)" "$(sql -c "select tests.at('$DAY2_S20'::date, '10:00')")" "$(sql -c 'select gen_random_uuid()')")" "$DIR/2b.out"
  wait "$HOLD20_PID"
  check "held closure then booking: the closure went in" "$(grep -c '^closed ' "$DIR/2a.out" || true)" 1
  check "held closure then booking: the booking waited and found the day closed" "$(grep -c 'slot_unavailable' "$DIR/2b.out" || true)" 1
  check "held closure then booking: never a confirmed time on a closed day" "$(closed_confirmed20)" 0
else
  echo "ok - held closure then booking # SKIP needs private.lock_bookable_establishment (20261202140100)"
fi

# 3. A holiday the salon opens on: a booking on it holds its commit, and the
#    owner stops opening on it during the booking. Skipped when no holiday
#    falls on a working day in the next weeks.
HOLIDAY_S20="$(sql -c "select h.id || ' ' || h.holiday_date from public.holidays h
  where h.active and h.holiday_date between private.local_date(now(), 'America/Sao_Paulo') + 2
    and private.local_date(now(), 'America/Sao_Paulo') + 55
    and extract(isodow from h.holiday_date) between 1 and 6
  order by h.holiday_date limit 1")"
if [ -n "$HOLIDAY_S20" ]; then
  HOLIDAY_ID_S20="${HOLIDAY_S20%% *}"
  HOLIDAY_DAY_S20="${HOLIDAY_S20##* }"
  hold20 "$(ref client:s20-1)" "$(book s20-1 "$(lines manicure bianca s20-1)" "$(sql -c "select tests.at('$HOLIDAY_DAY_S20'::date, '14:00')")" "$(sql -c 'select gen_random_uuid()')")" "$DIR/3a.out"
  now20 "$OWNER_S20" "select 'holiday closed' from (select public.set_holiday_opening('$SALON_S20', '$HOLIDAY_ID_S20', false)) as x;" "$DIR/3b.out"
  wait "$HOLD20_PID"
  check "held booking then holiday closing: the booking stands" "$(grep -c '"display_status"' "$DIR/3a.out" || true)" 1
  check "held booking then holiday closing: the closing waited and was refused" "$(grep -c 'agenda_conflict' "$DIR/3b.out" || true)" 1
  check "held booking then holiday closing: never a confirmed time on a closed day" "$(closed_confirmed20)" 0
else
  echo "ok - held booking then holiday closing # SKIP no holiday on a working day in the next weeks"
fi
