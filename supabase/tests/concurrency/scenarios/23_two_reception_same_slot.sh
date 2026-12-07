# Spec 008: ten sessions of the salon (the owner on two computers, the
# reception) book the same time of Ana for ten records: exactly one wins.
DIR="$WORK/23"
setup8 s23-1
sql -c "insert into public.memberships (establishment_id, profile_id, role)
        select tests.ref(md5('$RUN')::uuid, 'salon:s23-1'), tests.create_user('gerente-s23-$RUN@corrida.test', 'Gerente S23',
          tests.ref(md5('$RUN')::uuid, 'owner:s23-2')), 'manager'" >/dev/null
START="$(at 3 '14:00')"
for n in $(seq 1 10); do
  REC="$(record8 s23-1 "Ficha $n" "+55439823$(printf '%05d' "$n")")"
  WHO="$(ref owner:s23-1)"
  if [ $((n % 2)) -eq 0 ]; then WHO="$(ref owner:s23-2)"; fi
  job "$DIR" "$n" "$WHO" "$(book8 s23-1 "$REC" "$(lines escova ana s23-1)" "$START" "$(uuid8)")"
done
race "$DIR"
check "two receptions on the same time: one appointment" "$(open8 s23-1)" 1
for f in "$DIR"/*.out; do grep -q slot_unavailable "$f" || grep -q "\"id\"" "$f" || { echo "s23 $f:"; cat "$f"; }; done
check "two receptions on the same time: nine slot_unavailable" "$(count "$DIR" 'slot_unavailable')" 9
