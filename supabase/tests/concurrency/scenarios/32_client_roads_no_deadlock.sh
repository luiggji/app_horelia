# Spec 005, hardened after spec 008 (20261204120900): clients of the app
# writing the same moment of an agenda at once never hear a raw deadlock
# (40P01). Three rounds of ten clients booking one time, then ten clients
# moving their times to one time and cancelling at once: exactly one winner
# each round, the others slot_unavailable, never "deadlock". Self-contained:
# its own salon and clients (labels *:s32-N), removed by cleanup.psql.
DIR="$WORK/32"
setup8 s32-1
sql -c "update public.establishment_booking_rules set max_future_bookings_per_client = 20
        where establishment_id = '$(ref salon:s32-1)'" >/dev/null
for n in $(seq 1 10); do account8 "s32-$n" "320$n"; done
HOURS=(x 10 14 15)
for round in 1 2 3; do
  START="$(at 3 "${HOURS[$round]}:00")"
  for n in $(seq 1 10); do
    job "$DIR/book$round" "$n" "$(ref "client:s32-$n")" "$(book s32-1 "$(lines escova ana s32-1)" "$START" "$(uuid8)")"
  done
  race "$DIR/book$round"
  check "ten clients on one time, round $round: one appointment" "$(open8 s32-1 "and starts_at = '$START'")" 1
  check "ten clients on one time, round $round: nine slot_unavailable" "$(count "$DIR/book$round" 'slot_unavailable')" 9
  check "ten clients on one time, round $round: no raw deadlock" "$(count "$DIR/book$round" 'deadlock')" 0
done

# Each client with her own time of Juliana; seven move to one time of Ana
# while the other three cancel theirs.
OWN=(x)
for w in 4 5; do for h in 09 10 11 13 14; do OWN+=("$(at "$w" "$h:00")"); done; done
for n in $(seq 1 10); do
  APPT="$(psql "$DB_URL" -X -q -t -A <<SQL | grep -Eo '"id": "[0-9a-f-]{36}", "note"' | head -1 | grep -Eo '[0-9a-f-]{36}'
select set_config('request.jwt.claims', json_build_object('sub', '$(ref "client:s32-$n")', 'role', 'authenticated')::text, false);
set role authenticated;
$(book s32-1 "$(lines escova juliana s32-1)" "${OWN[$n]}" "$(uuid8)")
SQL
)"
  if [ "$n" -le 7 ]; then
    job "$DIR/move" "$n" "$(ref "client:s32-$n")" "select public.reschedule_appointment('$APPT', '$(at 3 '16:00')', true);"
  else
    job "$DIR/move" "$n" "$(ref "client:s32-$n")" "select public.cancel_appointment('$APPT', 'changed_mind', true);"
  fi
done
race "$DIR/move"
check "moving to one time and cancelling at once: one appointment at that time" "$(open8 s32-1 "and starts_at = '$(at 3 '16:00')'")" 1
check "moving to one time and cancelling at once: six slot_unavailable" "$(count "$DIR/move" 'slot_unavailable')" 6
check "moving to one time and cancelling at once: no raw deadlock" "$(count "$DIR/move" 'deadlock')" 0
