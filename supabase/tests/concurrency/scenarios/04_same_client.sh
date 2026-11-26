# The same client on two phones, in two salons, at the same time: the lock
# per client lets one pass and the other sees the overlap.
DIR="$WORK/04"
START="$(at 5 '10:00')"
ME="$(ref client:1)"
job "$DIR" 1 "$ME" "$(book a "$(lines manicure bianca a)" "$START" "$(sql -c 'select gen_random_uuid()')")"
job "$DIR" 2 "$ME" "$(book b "$(lines manicure bianca b)" "$START" "$(sql -c 'select gen_random_uuid()')")"
race "$DIR"
check "one client, two salons, the same time: one booked" "$(count "$DIR" '"display_status"')" 1
check "one client, two salons, the same time: the other client_overlap" "$(count "$DIR" 'client_overlap')" 1
