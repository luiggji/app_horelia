# The same request ten times (a double tap, a network that comes back): one
# appointment and ten equal answers.
DIR="$WORK/05"
START="$(at 5 '15:00')"
ME="$(ref client:2)"
REQUEST="$(sql -c 'select gen_random_uuid()')"
for n in $(seq 1 10); do
  job "$DIR" "$n" "$ME" "$(book a "$(lines escova juliana a)" "$START" "$REQUEST")"
done
race "$DIR"
check "the same request ten times: ten answers" "$(count "$DIR" '"display_status"')" 10
check "the same request ten times: one id in all of them" \
  "$(cat "$DIR"/*.out | grep -o '"id": "[^"]*", "note"' | sort -u | wc -l | tr -d ' ')" 1
check "the same request ten times: one appointment" \
  "$(sql -c "select count(*) from public.appointments where client_profile_id = '$ME' and request_id = '$REQUEST'")" 1
