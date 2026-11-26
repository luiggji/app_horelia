# Ana with one account in two salons: five clients book her in A and five in
# B, at the same time. One agenda, one winner.
DIR="$WORK/02"
START="$(at 3 '14:00')"
for n in $(seq 1 10); do
  salon=a; [ "$n" -gt 5 ] && salon=b
  job "$DIR" "$n" "$(ref "client:$n")" "$(book "$salon" "$(lines escova ana "$salon")" "$START" "$(sql -c 'select gen_random_uuid()')")"
done
race "$DIR"
check "Ana in two salons, ten clients: one booked" "$(count "$DIR" '"display_status"')" 1
check "Ana in two salons, ten clients: nine slot_unavailable" "$(count "$DIR" 'slot_unavailable')" 9
