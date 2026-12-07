# Spec 008: the salon moves an appointment to a free time while clients
# book that time by the app: one wins; the moved appointment keeps its old
# time when it loses (both or nothing).
DIR="$WORK/25"
setup8 s25-1
REC="$(record8 s25-1 'Dona Cida' '+5543982500001')"
OLD="$(at 3 '10:00')"
NEW="$(at 3 '15:00')"
APPT="$(psql "$DB_URL" -X -q -t -A <<SQL | grep -Eo '"appointment": \{"id": "[0-9a-f-]{36}"' | head -1 | grep -Eo '[0-9a-f-]{36}'
select set_config('request.jwt.claims', json_build_object('sub', '$(ref owner:s25-1)', 'role', 'authenticated')::text, false);
set role authenticated;
$(book8 s25-1 "$REC" "$(lines escova ana s25-1)" "$OLD" "$(uuid8)")
SQL
)"
job "$DIR" "salon" "$(ref owner:s25-1)" "select 'moved ' || (public.reschedule_appointment_by_establishment('$APPT', null, '$NEW') -> 'appointment' ->> 'id');"
for n in 1 2 3 4 5; do
  account8 "s25-$n" "250$n"
  job "$DIR" "app$n" "$(ref "client:s25-$n")" "$(book s25-1 "$(lines escova ana s25-1)" "$NEW" "$(uuid8)")"
done
race "$DIR"
check "rescheduling by the salon against the app: one appointment at the new time" \
  "$(open8 s25-1 "and starts_at = '$NEW'")" 1
check "rescheduling by the salon against the app: the moved appointment is at one time only" \
  "$(sql -c "select count(*) from public.agenda_blocks where appointment_id = '$APPT' and active and kind = 'appointment'")" 1
check "rescheduling by the salon against the app: no deadlock" "$(count "$DIR" 'deadlock')" 0
