# Spec 010 (FR-025; research R4; note R-N5 of the recheck of the security
# review): ten wrong codes sent to second-step at the same instant never get
# past the limit of five. Each call of the function claims its try before
# checking the code (public.claim_second_step_attempt, as the service role):
# exactly five are allowed, the fifth locks for 15 minutes, the other five
# are refused, and the count stops at five. Uses the owner of salon A of the
# fixture; her row of tries is removed by cleanup.psql.
DIR="$WORK/35"
WHO35="$(ref owner:a)"
sql -c "delete from private.second_factor_attempts where profile_id = '$WHO35'" >/dev/null
for n in $(seq 1 10); do
  job "$DIR/burst" "$n" "$WHO35" "reset role;
set role service_role;
select public.claim_second_step_attempt('$WHO35');"
done
race "$DIR/burst"
check "ten wrong codes at once: five tries allowed" "$(count "$DIR/burst" '"allowed": true')" 5
check "ten wrong codes at once: five refused while locked" "$(count "$DIR/burst" '"allowed": false')" 5
check "ten wrong codes at once: the count stops at five" \
  "$(sql -c "select failures from private.second_factor_attempts where profile_id = '$WHO35'")" 5
check "ten wrong codes at once: locked for 15 minutes" \
  "$(sql -c "select locked_until between now() + interval '14 minutes' and now() + interval '15 minutes'
             from private.second_factor_attempts where profile_id = '$WHO35'")" t
