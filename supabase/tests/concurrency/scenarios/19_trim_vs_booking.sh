# The hours of the salon cut with the schedules (choice 3B) at the instant a
# client books a time the cut leaves out (spec 009; research R16): the cut
# always goes in; the booking either goes in first and then stands with the
# mark outside_schedule, or comes after the cut and is refused as a time no
# longer free. Never refused for any other reason, never half done.
DIR="$WORK/19"
mkdir -p "$DIR"
# Self-contained: its own salon, owner and client (labels *:s19-1).
sql >/dev/null <<SQL
begin;
select tests.create_user('dona-s19-$RUN@corrida.test', 'Dona S19', tests.ref(md5('$RUN')::uuid, 'owner:s19-1'));
select tests.create_agenda_salon(tests.ref(md5('$RUN')::uuid, 'owner:s19-1'), tests.ref(md5('$RUN')::uuid, 'salon:s19-1'), 'Corrida S19 $RUN');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select tests.ref(md5('$RUN')::uuid, 'salon:s19-1'), h.id from public.holidays h;
select tests.create_client('cliente-s19-1-$RUN@corrida.test', 'Cliente S19', '+5543981900001',
  tests.ref(md5('$RUN')::uuid, 'client:s19-1'));
commit;
SQL
OWNER_S19="$(ref owner:s19-1)"
SALON_S19="$(ref salon:s19-1)"
# A Saturday weeks ahead, at 15h; the new week ends Saturday at 14h.
SAT_S19="$(sql -c "select tests.agenda_day(3, 6)")"
S19_15="$(sql -c "select tests.at('$SAT_S19'::date, '15:00')")"
WEEK_S19='[{"weekday": 1, "starts_at": "09:00", "ends_at": "18:00"}, {"weekday": 2, "starts_at": "09:00", "ends_at": "18:00"},
  {"weekday": 3, "starts_at": "09:00", "ends_at": "18:00"}, {"weekday": 4, "starts_at": "09:00", "ends_at": "18:00"},
  {"weekday": 5, "starts_at": "09:00", "ends_at": "18:00"}, {"weekday": 6, "starts_at": "09:00", "ends_at": "14:00"}]'
job "$DIR" 1 "$(ref client:s19-1)" "$(book s19-1 "$(lines escova ana s19-1)" "$S19_15" "$(sql -c 'select gen_random_uuid()')")"
job "$DIR" 2 "$OWNER_S19" "select 'trimmed ' || public.update_business_hours('$SALON_S19', '$WEEK_S19', true)::text;"
race "$DIR"
BOOKED="$(count "$DIR" '"display_status"')"
check "cut against booking: the cut always goes in" "$(count "$DIR" '^trimmed ')" 1
check "cut against booking: the booking goes in or finds the time no longer free" \
  "$((BOOKED + $(count "$DIR" 'slot_unavailable')))" 1
check "cut against booking: a time that went in stands with outside_schedule" \
  "$(sql -c "select count(*) from public.appointment_items i join public.appointments a on a.id = i.appointment_id
             where a.establishment_id = '$SALON_S19' and a.status = 'confirmed'
               and not (private.appointment_flags(i, now()) ? 'outside_schedule')")" 0
check "cut against booking: Ana's Saturday ends at 14h" \
  "$(sql -c "select max(ends_at) from public.work_schedules where staff_member_id = '$(rec ana s19-1)' and weekday = 6")" "14:00:00"
