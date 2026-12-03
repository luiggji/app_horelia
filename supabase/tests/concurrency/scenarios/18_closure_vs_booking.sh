# A closure, and a time off, sent at the instant a client books a time in
# them (spec 009; research R16; spec 005, P1 and FR-022): exactly one of the
# two goes in, and nothing is left half done: never a confirmed time on a
# closed day, never a time off over a confirmed time. The closure that loses
# is refused with agenda_conflict and the list; the app then asks the
# preview again.
DIR="$WORK/18"
mkdir -p "$DIR"
# Self-contained: its own salon, owner and client (labels *:s18-1).
sql >/dev/null <<SQL
begin;
select tests.create_user('dona-s18-$RUN@corrida.test', 'Dona S18', tests.ref(md5('$RUN')::uuid, 'owner:s18-1'));
select tests.create_agenda_salon(tests.ref(md5('$RUN')::uuid, 'owner:s18-1'), tests.ref(md5('$RUN')::uuid, 'salon:s18-1'), 'Corrida S18 $RUN');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select tests.ref(md5('$RUN')::uuid, 'salon:s18-1'), h.id from public.holidays h;
select tests.create_client('cliente-s18-1-$RUN@corrida.test', 'Cliente S18', '+5543981800001',
  tests.ref(md5('$RUN')::uuid, 'client:s18-1'));
select tests.create_client('cliente-s18-2-$RUN@corrida.test', 'Cliente S18 B', '+5543981800002',
  tests.ref(md5('$RUN')::uuid, 'client:s18-2'));
commit;
SQL
OWNER_S18="$(ref owner:s18-1)"
SALON_S18="$(ref salon:s18-1)"
DAY_S18="$(sql -c "select tests.agenda_day(4)")"
D18_10="$(sql -c "select tests.at('$DAY_S18'::date, '10:00')")"
D18_11="$(sql -c "select tests.at('$DAY_S18'::date, '11:00')")"
D18_NEXT_10="$(sql -c "select tests.at('$DAY_S18'::date + 7, '10:00')")"
D18_NEXT_11="$(sql -c "select tests.at('$DAY_S18'::date + 7, '11:00')")"

# 1. The closure of the day against a booking on it.
# Released at the same instant, either may take the salon first; when the
# closure does, only a booking that takes the salon before its slots
# (private.lock_bookable_establishment, 20261202140100) then finds the day
# closed. Without that lock the round is skipped (scenario 20 holds each
# order).
if [ "$(sql -c "select exists (select 1 from pg_proc where proname = 'lock_bookable_establishment')")" = "t" ]; then
  job "$DIR/1" 1 "$(ref client:s18-1)" "$(book s18-1 "$(lines escova ana s18-1)" "$D18_10" "$(sql -c 'select gen_random_uuid()')")"
  job "$DIR/1" 2 "$OWNER_S18" "select 'closed ' || public.add_establishment_closure('$SALON_S18', '$DAY_S18', '$DAY_S18');"
  race "$DIR/1"
  BOOKED="$(count "$DIR/1" '"display_status"')"
  CLOSED="$(count "$DIR/1" '^closed ')"
  check "closure against booking: exactly one goes in" "$((BOOKED + CLOSED))" 1
  check "closure against booking: the loser is refused by the rule (agenda_conflict or slot_unavailable)" \
    "$(count "$DIR/1" 'agenda_conflict\|slot_unavailable')" 1
  check "closure against booking: never a confirmed time on a closed day" \
    "$(sql -c "select count(*) from public.appointments a where a.establishment_id = '$SALON_S18'
               and a.status in ('confirmed', 'attendance_confirmed')
               and private.is_closed_day(a.establishment_id, private.local_date(a.starts_at, 'America/Sao_Paulo'))")" 0
else
  echo "ok - closure against booking # SKIP needs private.lock_bookable_establishment (20261202140100)"
fi

# 2. A time off of Ana against a booking with her, a week later.
job "$DIR/2" 1 "$(ref client:s18-2)" "$(book s18-1 "$(lines escova ana s18-1)" "$D18_NEXT_10" "$(sql -c 'select gen_random_uuid()')")"
job "$DIR/2" 2 "$OWNER_S18" "select 'time off ' || public.create_time_off('$(rec ana s18-1)', 'other', '$D18_NEXT_10', '$D18_NEXT_11');"
race "$DIR/2"
BOOKED="$(count "$DIR/2" '"display_status"')"
OFF="$(count "$DIR/2" '^time off ')"
check "time off against booking: exactly one goes in" "$((BOOKED + OFF))" 1
check "time off against booking: the loser is refused by the rule (agenda_conflict or slot_unavailable)" \
  "$(count "$DIR/2" 'agenda_conflict\|slot_unavailable')" 1
check "time off against booking: never a time off over a confirmed time" \
  "$(sql -c "select count(*) from public.agenda_blocks t join public.agenda_blocks a
             on a.agenda_owner_id = t.agenda_owner_id and a.period && t.period
             where t.establishment_id = '$SALON_S18' and t.kind = 'time_off' and t.active
               and a.kind = 'appointment' and a.active")" 0
