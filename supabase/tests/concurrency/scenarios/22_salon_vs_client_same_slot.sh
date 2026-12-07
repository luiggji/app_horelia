# Spec 008: the salon books a free time while clients book the same time by
# the app (SC-002): five sessions of the salon and five clients on the same
# time of Ana; exactly one appointment, and the exclusion of agenda_blocks
# decides. Self-contained: its own salon, owner and clients (labels
# *:s22-N), removed by cleanup.psql. The helpers here serve scenarios 22 to
# 31.

# setup8 <tag>: a salon with its owner (owner:<tag>, salon:<tag>), open on
# every holiday.
setup8() {
  sql >/dev/null <<SQL
begin;
select tests.create_user('dona-$1-$RUN@corrida.test', 'Dona $1', tests.ref(md5('$RUN')::uuid, 'owner:$1'));
select tests.create_agenda_salon(tests.ref(md5('$RUN')::uuid, 'owner:$1'), tests.ref(md5('$RUN')::uuid, 'salon:$1'), 'Corrida $1 $RUN');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select tests.ref(md5('$RUN')::uuid, 'salon:$1'), h.id from public.holidays h;
commit;
SQL
}
# record8 <tag> <name> <phone>: a record without an account in the salon; prints its id.
record8() { sql -c "select tests.add_salon_client(tests.ref(md5('$RUN')::uuid, 'salon:$1'), '$2', '$3')"; }
# account8 <label> <n>: a client with an account (client:<label>).
account8() {
  sql -c "select tests.create_client('$1-$RUN@corrida.test', 'Cliente $1', '+554396' || lpad('$2', 7, '0'), tests.ref(md5('$RUN')::uuid, 'client:$1'))" >/dev/null
}
# The statements of the salon.
book8() { echo "select public.book_appointment_by_establishment('$(ref "salon:$1")', '$2', $3, '$4', '$5');"; }
fit8() { echo "select public.fit_in_appointment('$(ref "salon:$1")', '$2', $3, '$4', '$5', $6, '$7');"; }
uuid8() { sql -c 'select gen_random_uuid()'; }
open8() { sql -c "select count(*) from public.appointments where establishment_id = '$(ref "salon:$1")' and status in ('confirmed', 'attendance_confirmed') ${2:-}"; }

DIR="$WORK/22"
setup8 s22-1
START="$(at 3 '10:00')"
for n in 1 2 3 4 5; do
  account8 "s22-$n" "220$n"
  REC="$(record8 s22-1 "Ficha $n" "+554398220000$n")"
  job "$DIR" "salon$n" "$(ref owner:s22-1)" "$(book8 s22-1 "$REC" "$(lines escova ana s22-1)" "$START" "$(uuid8)")"
  job "$DIR" "app$n" "$(ref "client:s22-$n")" "$(book s22-1 "$(lines escova ana s22-1)" "$START" "$(uuid8)")"
done
race "$DIR"
check "salon and clients on the same time: one appointment" "$(open8 s22-1)" 1
check "salon and clients on the same time: the others hear slot_unavailable" "$(count "$DIR" 'slot_unavailable')" 9
check "salon and clients on the same time: no deadlock" "$(count "$DIR" 'deadlock')" 0
