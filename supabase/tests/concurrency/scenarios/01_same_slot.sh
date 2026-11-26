# Ten clients ask for the same time of Ana at the same instant: one wins.
DIR="$WORK/01"
START="$(at 3 '10:00')"
LINES="$(lines escova ana a)"
for n in $(seq 1 10); do
  job "$DIR" "$n" "$(ref "client:$n")" "$(book a "$LINES" "$START" "$(sql -c 'select gen_random_uuid()')")"
done
race "$DIR"
check "10 clients, the same time of Ana: one booked" "$(count "$DIR" '"display_status"')" 1
check "10 clients, the same time of Ana: nine slot_unavailable" "$(count "$DIR" 'slot_unavailable')" 9
