# A booking sent while the salon is being closed (spec 005, FR-060;
# hardening of 20261202140100). Whichever comes first, no confirmed
# appointment ahead is left in the closed salon: if the closing holds its
# commit, the booking waits on the salon row (FOR SHARE) and is then refused
# (establishment_unavailable; before 20261202140100 a later guard answered
# establishment_closed); if the booking holds its commit, the closing
# waits for it and then cancels it as every future appointment. Then
# bookings, blocks and the closing at once on a third salon: no deadlock.
DIR="$WORK/16"
mkdir -p "$DIR"
# Self-contained: its own three salons, owners and clients (labels
# *:s16-N), created here and removed by cleanup.psql.
sql >/dev/null <<SQL
begin;
select tests.create_user('dona-s16-' || n || '-$RUN@corrida.test', 'Dona S16 ' || n,
  tests.ref(md5('$RUN')::uuid, 'owner:s16-' || n)) from generate_series(1, 3) as n;
select tests.create_agenda_salon(tests.ref(md5('$RUN')::uuid, 'owner:s16-' || n),
  tests.ref(md5('$RUN')::uuid, 'salon:s16-' || n), 'Corrida S16 ' || n || ' $RUN') from generate_series(1, 3) as n;
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select tests.ref(md5('$RUN')::uuid, 'salon:s16-' || n), h.id from public.holidays h cross join generate_series(1, 3) as n;
select tests.create_client('cliente-s16-' || n || '-$RUN@corrida.test', 'Cliente S16 ' || n,
  '+554397' || lpad(n::text, 7, '0'), tests.ref(md5('$RUN')::uuid, 'client:s16-' || n)) from generate_series(1, 3) as n;
commit;
SQL

# first <person> <statement> <out>: runs the statement in a transaction kept
# open for 2 s after it, in the background; then waits until it holds its
# locks (0.5 s), so a second statement surely comes after it.
first16() {
  psql "$DB_URL" -X -q -t -A >"$3" 2>&1 <<SQL &
select set_config('request.jwt.claims', json_build_object('sub', '$1', 'role', 'authenticated')::text, false);
select set_config('request.jwt.claim.sub', '$1', false);
set role authenticated;
begin;
$2
select pg_sleep(2);
commit;
SQL
  FIRST_PID=$!
  sleep 0.5
}
# then16 <person> <statement> <out>: runs right away, in its own transaction.
then16() {
  psql "$DB_URL" -X -q -t -A >"$3" 2>&1 <<SQL || true
select set_config('request.jwt.claims', json_build_object('sub', '$1', 'role', 'authenticated')::text, false);
select set_config('request.jwt.claim.sub', '$1', false);
set role authenticated;
$2
SQL
}
# booked_ahead <salon>: confirmed appointments of the salon that have not started.
booked_ahead() {
  sql -c "select count(*) from public.appointments where establishment_id = '$1'
          and status in ('confirmed', 'attendance_confirmed') and starts_at > now()"
}
status_of() { sql -c "select status from public.establishments where id = '$1'"; }
close16() { echo "select 'closed ' || coalesce(public.close_establishment('$1')::text, 'ok');"; }
uuid() { sql -c 'select gen_random_uuid()'; }

D7_10="$(at 7 '10:00')"
D7_11="$(at 7 '11:00')"
D7_14="$(at 7 '14:00')"
D7_15="$(at 7 '15:00')"

# 1. Closing first, booking second (salon 1): the booking waits on the
#    salon row and is refused; nothing is booked ahead in the closed salon.
first16 "$(ref owner:s16-1)" "$(close16 "$(ref salon:s16-1)")" "$DIR/1a.out"
then16 "$(ref client:s16-1)" "$(book s16-1 "$(lines escova juliana s16-1)" "$D7_10" "$(uuid)")" "$DIR/1b.out"
wait "$FIRST_PID"
check "closing then booking: the closing went through" "$(grep -c '^closed ' "$DIR/1a.out" || true)" 1
check "closing then booking: the booking waits and is refused" "$(grep -c 'establishment_unavailable' "$DIR/1b.out" || true)" 1
check "closing then booking: nothing is booked ahead in the closed salon" "$(booked_ahead "$(ref salon:s16-1)")" 0

# 2. Booking first, closing second (salon 2): the closing waits, then
#    cancels the booking.
first16 "$(ref client:s16-1)" "$(book s16-2 "$(lines escova juliana s16-2)" "$D7_10" "$(uuid)")" "$DIR/2a.out"
then16 "$(ref owner:s16-2)" "$(close16 "$(ref salon:s16-2)")" "$DIR/2b.out"
wait "$FIRST_PID"
check "booking then closing: the booking went in" "$(grep -c '"id"' "$DIR/2a.out" || true)" 1
check "booking then closing: the closing went through" "$(grep -c '^closed ' "$DIR/2b.out" || true)" 1
check "booking then closing: the salon is closed" "$(status_of "$(ref salon:s16-2)")" closed
check "booking then closing: the closing cancelled the booking" \
  "$(sql -c "select count(*) from public.appointments where establishment_id = '$(ref salon:s16-2)'
             and status = 'cancelled_by_establishment'")" 1
check "booking then closing: nothing is booked ahead in the closed salon" "$(booked_ahead "$(ref salon:s16-2)")" 0

# 3. Everything at once on salon 3: three clients book, the owner blocks
#    Bianca and closes the salon twice. No deadlock; at the end the salon
#    is closed and nothing ahead of it counts.
for n in 1 2 3; do
  job "$DIR/3" "book$n" "$(ref "client:s16-$n")" \
    "$(book s16-3 "$(lines escova juliana s16-3)" "$(at 7 "1$n:00")" "$(uuid)")"
done
for n in 1 2; do
  job "$DIR/3" "block$n" "$(ref owner:s16-3)" \
    "select 'blocked ' || public.block_agenda_time('$(ref salon:s16-3)', '$(rec bianca s16-3)', '$D7_14', '$D7_15');"
  job "$DIR/3" "close$n" "$(ref owner:s16-3)" "$(close16 "$(ref salon:s16-3)")"
done
race "$DIR/3"
check "bookings, blocks and closing at once: no deadlock" "$(count "$DIR/3" 'deadlock')" 0
check "bookings, blocks and closing at once: the salon is closed" "$(status_of "$(ref salon:s16-3)")" closed
check "bookings, blocks and closing at once: nothing is booked ahead in the closed salon" "$(booked_ahead "$(ref salon:s16-3)")" 0
check "bookings, blocks and closing at once: nothing ahead of the salon counts" \
  "$(sql -c "select count(*) from public.agenda_blocks where establishment_id = '$(ref salon:s16-3)' and active
             and upper(period) > now()")" 0
