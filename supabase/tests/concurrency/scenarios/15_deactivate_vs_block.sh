# A block or a time off sent while the record is being deactivated (spec
# 005, FR-058; review of 20261202130100, R1). Whichever comes first, no
# active block or time off that has not ended is left on the inactive
# record: if the deactivation holds its commit, the block waits and is then
# refused (staff_inactive); if the block holds its commit, the deactivation
# waits and then releases it. The same with a closing of the salon (R3):
# closing first, the block waits and is refused (establishment_closed);
# block first, the closing waits and releases it. Then everything at once on
# salon B (booking, block, deactivation and closing): no deadlock, and
# nothing ahead counts.
DIR="$WORK/15"
mkdir -p "$DIR"
# Self-contained: its own three salons (S1 as "A", S2 as "B", S3 as "C"),
# owners and clients, created here and removed by cleanup.psql (labels
# *:s15-N), so it closes and deactivates nothing the other scenarios use,
# and the order of the scenarios and repeated runs do not matter.
sql >/dev/null <<SQL
begin;
select tests.create_user('dona-s15-' || n || '-$RUN@corrida.test', 'Dona S15 ' || n,
  tests.ref(md5('$RUN')::uuid, 'owner:s15-' || n)) from generate_series(1, 3) as n;
select tests.create_agenda_salon(tests.ref(md5('$RUN')::uuid, 'owner:s15-' || n),
  tests.ref(md5('$RUN')::uuid, 'salon:s15-' || n), 'Corrida S15 ' || n || ' $RUN') from generate_series(1, 3) as n;
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select tests.ref(md5('$RUN')::uuid, 'salon:s15-' || n), h.id from public.holidays h cross join generate_series(1, 3) as n;
select tests.create_client('cliente-s15-' || n || '-$RUN@corrida.test', 'Cliente S15 ' || n,
  '+554398' || lpad(n::text, 7, '0'), tests.ref(md5('$RUN')::uuid, 'client:s15-' || n)) from generate_series(1, 2) as n;
commit;
SQL
OWNER_A="$(ref owner:s15-1)"
OWNER_B="$(ref owner:s15-2)"
SALON_A="$(ref salon:s15-1)"
SALON_B="$(ref salon:s15-2)"
OWNER_C="$(ref owner:s15-3)"
SALON_C="$(ref salon:s15-3)"

# first <person> <statement> <out>: runs the statement in a transaction kept
# open for 2 s after it, in the background; then waits until it holds its
# locks (0.5 s), so a second statement surely comes after it.
first() {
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
# then <person> <statement> <out>: runs right away, in its own transaction.
then_run() {
  psql "$DB_URL" -X -q -t -A >"$3" 2>&1 <<SQL || true
select set_config('request.jwt.claims', json_build_object('sub', '$1', 'role', 'authenticated')::text, false);
select set_config('request.jwt.claim.sub', '$1', false);
set role authenticated;
$2
SQL
}
# live <record>: active blocks and time off of the record that have not ended.
live() {
  sql -c "select count(*) from public.agenda_blocks where staff_member_id = '$1' and active
          and kind in ('block', 'time_off') and upper(period) > now()"
}
active() { sql -c "select active from public.staff_members where id = '$1'"; }
deactivate() { echo "select public.set_staff_member_active('$1', false);"; }

D7_10="$(at 7 '10:00')"
D7_11="$(at 7 '11:00')"
D7_14="$(at 7 '14:00')"
D7_15="$(at 7 '15:00')"

# 1. Deactivation first, block second (Bianca of A).
first "$OWNER_A" "$(deactivate "$(rec bianca s15-1)")" "$DIR/1a.out"
then_run "$OWNER_A" "select 'blocked ' || public.block_agenda_time('$SALON_A', '$(rec bianca s15-1)', '$D7_10', '$D7_11');" "$DIR/1b.out"
wait "$FIRST_PID"
check "deactivation then block: the block waits and is refused" "$(grep -c 'staff_inactive' "$DIR/1b.out" || true)" 1
check "deactivation then block: nothing ahead counts on the inactive record" "$(live "$(rec bianca s15-1)")" 0

# 2. Deactivation first, time off second (Juliana of A).
first "$OWNER_A" "$(deactivate "$(rec juliana s15-1)")" "$DIR/2a.out"
then_run "$OWNER_A" "select 'time off ' || public.create_time_off('$(rec juliana s15-1)', 'other', '$D7_10', '$D7_11');" "$DIR/2b.out"
wait "$FIRST_PID"
check "deactivation then time off: the time off waits and is refused" "$(grep -c 'staff_inactive' "$DIR/2b.out" || true)" 1
check "deactivation then time off: nothing ahead counts on the inactive record" "$(live "$(rec juliana s15-1)")" 0

# 3. Block first, deactivation second (Bianca of B): the deactivation waits,
#    then releases the block.
first "$OWNER_B" "select 'blocked ' || public.block_agenda_time('$SALON_B', '$(rec bianca s15-2)', '$D7_10', '$D7_11');" "$DIR/3a.out"
then_run "$OWNER_B" "$(deactivate "$(rec bianca s15-2)")" "$DIR/3b.out"
wait "$FIRST_PID"
check "block then deactivation: the block went in" "$(grep -c '^blocked ' "$DIR/3a.out" || true)" 1
check "block then deactivation: the record is inactive" "$(active "$(rec bianca s15-2)")" f
check "block then deactivation: the deactivation released the block" "$(live "$(rec bianca s15-2)")" 0

# salon_live <salon>: active blocks and time off of the salon that have not ended.
salon_live() {
  sql -c "select count(*) from public.agenda_blocks where establishment_id = '$1' and active
          and kind in ('block', 'time_off') and upper(period) > now()"
}

# 3b. Block first, closing second (Ana of A): the closing waits, then
#     releases the block.
first "$OWNER_A" "select 'blocked ' || public.block_agenda_time('$SALON_A', '$(rec ana s15-1)', '$D7_14', '$D7_15');" "$DIR/3c.out"
then_run "$OWNER_A" "select public.close_establishment('$SALON_A');" "$DIR/3d.out"
wait "$FIRST_PID"
check "block then closing: the block went in" "$(grep -c '^blocked ' "$DIR/3c.out" || true)" 1
check "block then closing: the salon is closed" "$(sql -c "select status from public.establishments where id = '$SALON_A'")" closed
check "block then closing: the closing released the block" "$(salon_live "$SALON_A")" 0

# 3c. Closing first, block and time off second (Ana and Juliana of C): each
#     waits and is refused.
first "$OWNER_C" "select public.close_establishment('$SALON_C');" "$DIR/3e.out"
then_run "$OWNER_C" "select 'blocked ' || public.block_agenda_time('$SALON_C', '$(rec ana s15-3)', '$D7_10', '$D7_11');" "$DIR/3f.out" &
then_run "$OWNER_C" "select 'time off ' || public.create_time_off('$(rec juliana s15-3)', 'other', '$D7_14', '$D7_15');" "$DIR/3g.out" &
wait
check "closing then block: the block waits and is refused" "$(grep -c 'establishment_closed' "$DIR/3f.out" || true)" 1
check "closing then time off: the time off waits and is refused" "$(grep -c 'establishment_closed' "$DIR/3g.out" || true)" 1
check "closing then block: nothing ahead of the closed salon counts" "$(salon_live "$SALON_C")" 0

# 4. Everything at once on B: a client books Juliana, the owner blocks her,
#    deactivates her and closes the salon, each twice. No deadlock; at the
#    end the salon is closed and nothing ahead of it counts.
for n in 1 2; do
  job "$DIR/4" "book$n" "$(ref "client:s15-$n")" "$(book s15-2 "$(lines escova juliana s15-2)" "$D7_14" "$(sql -c 'select gen_random_uuid()')")"
  job "$DIR/4" "block$n" "$OWNER_B" "select 'blocked ' || public.block_agenda_time('$SALON_B', '$(rec juliana s15-2)', '$D7_15', '$(at 7 '16:00')');"
  job "$DIR/4" "off$n" "$OWNER_B" "$(deactivate "$(rec juliana s15-2)")"
  job "$DIR/4" "close$n" "$OWNER_B" "select public.close_establishment('$SALON_B');"
done
race "$DIR/4"
check "booking, block, deactivation and closing at once: no deadlock" "$(count "$DIR/4" 'deadlock')" 0
check "booking, block, deactivation and closing at once: the salon is closed" \
  "$(sql -c "select status from public.establishments where id = '$SALON_B'")" closed
check "booking, block, deactivation and closing at once: nothing ahead of B counts" \
  "$(sql -c "select count(*) from public.agenda_blocks where establishment_id = '$SALON_B' and active
             and kind in ('block', 'time_off') and upper(period) > now()")" 0
check "booking, block, deactivation and closing at once: no appointment of B ahead is still booked" \
  "$(sql -c "select count(*) from public.appointments where establishment_id = '$SALON_B'
             and status in ('confirmed', 'attendance_confirmed') and starts_at > now()")" 0
