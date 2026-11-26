# A client moves her time to 16h while nine others book 16h with the same
# professional. Exactly one gets 16h; if the move loses, she keeps 10h.
DIR="$WORK/03"
OLD="$(at 4 '10:00')"
NEW="$(at 4 '16:00')"
LINES="$(lines escova ana a)"
MOVER="$(ref client:11)"
APPOINTMENT="$(psql "$DB_URL" -X -q -t -A <<SQL | tail -1
select set_config('request.jwt.claims', json_build_object('sub', '$MOVER', 'role', 'authenticated')::text, false);
select set_config('request.jwt.claim.sub', '$MOVER', false);
set role authenticated;
select public.book_appointment('$(ref salon:a)', $LINES, '$OLD', gen_random_uuid()) ->> 'id';
SQL
)"
job "$DIR" 0 "$MOVER" "select public.reschedule_appointment('$APPOINTMENT', '$NEW');"
for n in $(seq 1 9); do
  job "$DIR" "$n" "$(ref "client:$n")" "$(book a "$LINES" "$NEW" "$(sql -c 'select gen_random_uuid()')")"
done
race "$DIR"
check "move to 16h against nine bookings of 16h: one answer wins" "$(count "$DIR" '"display_status"')" 1
check "and only one appointment of Ana at 16h" \
  "$(sql -c "select count(*) from public.appointments a join public.appointment_items i on i.appointment_id = a.id
             where i.staff_member_id = '$(rec ana a)' and a.starts_at = '$NEW' and a.status = 'confirmed'")" 1
check "the mover is at 16h, or still at 10h with her blocks" \
  "$(sql -c "select count(*) from public.appointments a where a.id = '$APPOINTMENT' and (
               a.starts_at = '$NEW' or (a.starts_at = '$OLD' and exists (
                 select 1 from public.agenda_blocks b where b.appointment_id = a.id and b.active and lower(b.period) = '$OLD')))")" 1
