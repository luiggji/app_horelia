# A booking sent while the salon is being closed (spec 005, FR-060;
# hardening of 20261202140100). Whichever comes first, no confirmed
# appointment ahead is left in the closed salon: if the closing holds its
# commit, the booking waits on the salon row (FOR SHARE) and is then refused
# (establishment_unavailable; before 20261202140100 a later guard answered
# establishment_closed); if the booking holds its commit, the closing
# waits for it and then cancels it as every future appointment. Then
# bookings, blocks and the closing at once on a third salon: no deadlock.
# After the review of the batch (findings 1 and 2): rescheduling, cancelling
# and joining the waitlist against a closing, in both orders, and a mixed
# race; no deadlock (40P01) in any of them.
DIR="$WORK/16"
mkdir -p "$DIR"
# Self-contained: its own three salons, owners and clients (labels
# *:s16-N), created here and removed by cleanup.psql.
sql >/dev/null <<SQL
begin;
select tests.create_user('dona-s16-' || n || '-$RUN@corrida.test', 'Dona S16 ' || n,
  tests.ref(md5('$RUN')::uuid, 'owner:s16-' || n)) from generate_series(1, 12) as n;
select tests.create_agenda_salon(tests.ref(md5('$RUN')::uuid, 'owner:s16-' || n),
  tests.ref(md5('$RUN')::uuid, 'salon:s16-' || n), 'Corrida S16 ' || n || ' $RUN') from generate_series(1, 12) as n;
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select tests.ref(md5('$RUN')::uuid, 'salon:s16-' || n), h.id from public.holidays h cross join generate_series(1, 12) as n;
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

# --- After the review of the batch: the roads that lock an appointment ---
# booked <salon n> <client n> <time>: books Juliana's escova (committed) and
# prints the id of the appointment.
booked() {
  local who
  who="$(ref "client:s16-$2")"
  psql "$DB_URL" -X -q -t -A <<SQL | grep -Eo '"id": "[0-9a-f-]{36}"' | head -1 | grep -Eo '[0-9a-f-]{36}'
select set_config('request.jwt.claims', json_build_object('sub', '$who', 'role', 'authenticated')::text, false);
select set_config('request.jwt.claim.sub', '$who', false);
set role authenticated;
$(book "s16-$1" "$(lines escova juliana "s16-$1")" "$3" "$(uuid)")
SQL
}
appt_status() { sql -c "select status from public.appointments where id = '$1'"; }
no_deadlock() { cat "$@" 2>/dev/null | grep -c 'deadlock' || true; }
reschedule() { echo "select 'moved ' || (public.reschedule_appointment('$1', '$2', true) ->> 'id');"; }
cancel() { echo "select 'cancelled ' || (public.cancel_appointment('$1', 'changed_mind', true) ->> 'id');"; }
D7_16="$(at 7 '16:00')"
DAY7="$(sql -c 'select tests.agenda_day(7)')"

# 4. Rescheduling first, closing second (salon 4): the closing waits, then
#    cancels the moved appointment.
A4="$(booked 4 1 "$D7_10")"
first16 "$(ref client:s16-1)" "$(reschedule "$A4" "$D7_14")" "$DIR/4a.out"
then16 "$(ref owner:s16-4)" "$(close16 "$(ref salon:s16-4)")" "$DIR/4b.out"
wait "$FIRST_PID"
check "rescheduling then closing: no deadlock" "$(no_deadlock "$DIR/4a.out" "$DIR/4b.out")" 0
check "rescheduling then closing: the rescheduling went through" "$(grep -c '^moved ' "$DIR/4a.out" || true)" 1
check "rescheduling then closing: the closing cancelled the moved appointment" "$(appt_status "$A4")" cancelled_by_establishment

# 5. Closing first, rescheduling second (salon 5): the rescheduling waits on
#    the salon, then finds the appointment cancelled.
A5="$(booked 5 1 "$D7_10")"
first16 "$(ref owner:s16-5)" "$(close16 "$(ref salon:s16-5)")" "$DIR/5a.out"
then16 "$(ref client:s16-1)" "$(reschedule "$A5" "$D7_14")" "$DIR/5b.out"
wait "$FIRST_PID"
check "closing then rescheduling: no deadlock" "$(no_deadlock "$DIR/5a.out" "$DIR/5b.out")" 0
check "closing then rescheduling: the rescheduling is refused with invalid_appointment_status" \
  "$(grep -c 'invalid_appointment_status' "$DIR/5b.out" || true)" 1
check "closing then rescheduling: the appointment is cancelled by the closing" "$(appt_status "$A5")" cancelled_by_establishment

# 6. Cancelling first, closing second (salon 6).
A6="$(booked 6 1 "$D7_10")"
first16 "$(ref client:s16-1)" "$(cancel "$A6")" "$DIR/6a.out"
then16 "$(ref owner:s16-6)" "$(close16 "$(ref salon:s16-6)")" "$DIR/6b.out"
wait "$FIRST_PID"
check "cancelling then closing: no deadlock" "$(no_deadlock "$DIR/6a.out" "$DIR/6b.out")" 0
check "cancelling then closing: her cancellation stands" "$(appt_status "$A6")" cancelled_by_client
check "cancelling then closing: the salon is closed" "$(status_of "$(ref salon:s16-6)")" closed

# 7. Closing first, cancelling second (salon 7): the cancellation waits on
#    the salon, then finds the appointment already cancelled by the salon.
A7="$(booked 7 1 "$D7_10")"
first16 "$(ref owner:s16-7)" "$(close16 "$(ref salon:s16-7)")" "$DIR/7a.out"
then16 "$(ref client:s16-1)" "$(cancel "$A7")" "$DIR/7b.out"
wait "$FIRST_PID"
check "closing then cancelling: no deadlock" "$(no_deadlock "$DIR/7a.out" "$DIR/7b.out")" 0
check "closing then cancelling: the cancellation gets a code, not a crash" \
  "$(grep -c 'invalid_appointment_status' "$DIR/7b.out" || true)" 1
check "closing then cancelling: the appointment is cancelled by the closing" "$(appt_status "$A7")" cancelled_by_establishment

# 8. The waitlist (finding 2): closing first, the join waits and is refused
#    (salon 8); join first, the closing waits and removes the entry (salon 9).
join_wl() {
  echo "select 'joined ' || public.join_waitlist('$(ref "salon:s16-$1")', $(lines escova juliana "s16-$1"),
    array['$DAY7']::date[], array['morning', 'afternoon', 'evening']::public.day_period[])::text;"
}
active_wl() { sql -c "select count(*) from public.waitlist_entries where establishment_id = '$1' and status = 'active'"; }
first16 "$(ref owner:s16-8)" "$(close16 "$(ref salon:s16-8)")" "$DIR/8a.out"
then16 "$(ref client:s16-2)" "$(join_wl 8)" "$DIR/8b.out"
wait "$FIRST_PID"
check "closing then joining the waitlist: the join waits and is refused" "$(grep -c 'establishment_unavailable' "$DIR/8b.out" || true)" 1
check "closing then joining the waitlist: no active entry in the closed salon" "$(active_wl "$(ref salon:s16-8)")" 0
first16 "$(ref client:s16-2)" "$(join_wl 9)" "$DIR/9a.out"
then16 "$(ref owner:s16-9)" "$(close16 "$(ref salon:s16-9)")" "$DIR/9b.out"
wait "$FIRST_PID"
check "joining the waitlist then closing: the join went in" "$(grep -c '^joined ' "$DIR/9a.out" || true)" 1
check "joining the waitlist then closing: the closing removed the entry" "$(active_wl "$(ref salon:s16-9)")" 0

# 10. Everything at once on salon 10: three clients with an appointment
#     move, cancel and confirm it, one books another time, the owner cancels
#     one and closes the salon twice. No deadlock; nothing ahead is booked.
A10_1="$(booked 10 1 "$D7_10")"
A10_2="$(booked 10 2 "$D7_11")"
A10_3="$(booked 10 3 "$D7_14")"
job "$DIR/10" "move" "$(ref client:s16-1)" "$(reschedule "$A10_1" "$D7_16")"
job "$DIR/10" "cancel" "$(ref client:s16-2)" "$(cancel "$A10_2")"
job "$DIR/10" "confirm" "$(ref client:s16-3)" "select public.confirm_attendance('$A10_3');"
job "$DIR/10" "book" "$(ref client:s16-1)" "$(book s16-10 "$(lines escova bianca s16-10)" "$D7_15" "$(uuid)")"
job "$DIR/10" "salon_cancel" "$(ref owner:s16-10)" "select public.cancel_appointment_by_establishment('$A10_3', 'Imprevisto no salão');"
for n in 1 2; do job "$DIR/10" "close$n" "$(ref owner:s16-10)" "$(close16 "$(ref salon:s16-10)")"; done
race "$DIR/10"
check "moving, cancelling, confirming, booking and closing at once: no deadlock" "$(count "$DIR/10" 'deadlock')" 0
check "moving, cancelling, confirming, booking and closing at once: the salon is closed" "$(status_of "$(ref salon:s16-10)")" closed
check "moving, cancelling, confirming, booking and closing at once: nothing is booked ahead" "$(booked_ahead "$(ref salon:s16-10)")" 0

# 11 and 12. The interleaving of the review (finding 1): the client holds
#     her appointment and is held up before her first write that points to
#     the salon (a session keeps the blocks of that appointment locked for
#     3 s, so release_appointment_blocks waits); the closing comes meanwhile.
#     Before 20261202140100 the closing took the salon, waited for the
#     appointment, and the client then asked KEY SHARE on the salon (the
#     foreign key of audit_log): 40P01. Now the client holds the salon from
#     the start, the closing waits for her and then settles the appointment.
held_vs_closing() {
  local appt="$1" salon="$2" statement="$3" tag="$4"
  psql "$DB_URL" -X -q -t -A >"$DIR/$tag.hold.out" 2>&1 <<SQL &
begin;
select id from public.agenda_blocks where appointment_id = '$appt' for update;
select pg_sleep(3);
rollback;
SQL
  local hold=$!
  sleep 0.5
  then16 "$(ref client:s16-1)" "$statement" "$DIR/$tag.a.out" &
  local client=$!
  sleep 0.5
  then16 "$(ref "owner:$salon")" "$(close16 "$(ref "salon:$salon")")" "$DIR/$tag.b.out" &
  local closing=$!
  wait "$hold" "$client" "$closing"
}
A11="$(booked 11 1 "$D7_10")"
held_vs_closing "$A11" s16-11 "$(reschedule "$A11" "$D7_14")" 11
check "rescheduling held up, then closing: no deadlock" "$(no_deadlock "$DIR/11.a.out" "$DIR/11.b.out")" 0
check "rescheduling held up, then closing: the rescheduling went through" "$(grep -c '^moved ' "$DIR/11.a.out" || true)" 1
check "rescheduling held up, then closing: the closing cancelled the moved appointment" "$(appt_status "$A11")" cancelled_by_establishment
A12="$(booked 12 1 "$D7_10")"
held_vs_closing "$A12" s16-12 "$(cancel "$A12")" 12
check "cancelling held up, then closing: no deadlock" "$(no_deadlock "$DIR/12.a.out" "$DIR/12.b.out")" 0
check "cancelling held up, then closing: her cancellation went through" "$(grep -c '^cancelled ' "$DIR/12.a.out" || true)" 1
check "cancelling held up, then closing: the salon is closed" "$(status_of "$(ref salon:s16-12)")" closed
