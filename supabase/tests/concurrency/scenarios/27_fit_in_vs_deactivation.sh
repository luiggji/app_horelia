# Spec 008: fit-ins of Juliana while the owner deactivates her: either the
# fit-in waits and is refused (professional_unavailable), or it is saved and
# the deactivation then marks it (spec 005, Q5); never a deadlock, never a
# time of a deactivated professional taken after her deactivation.
DIR="$WORK/27"
setup8 s27-1
DAY="$(sql -c 'select tests.agenda_day(3)')"
for n in 1 2 3 4; do
  REC="$(record8 s27-1 "Ficha $n" "+554398270000$n")"
  job "$DIR" "fit$n" "$(ref owner:s27-1)" "$(fit8 s27-1 "$REC" "$(lines escova juliana s27-1)" "$DAY" "1$n:00" true "$(uuid8)")"
done
job "$DIR" "off" "$(ref owner:s27-1)" "select 'off ' || public.set_staff_member_active('$(rec juliana s27-1)', false)::text;"
race "$DIR"
check "fit-ins and the deactivation: no deadlock" "$(count "$DIR" 'deadlock')" 0
check "fit-ins and the deactivation: the professional is inactive" \
  "$(sql -c "select active from public.staff_members where id = '$(rec juliana s27-1)'")" f
check "fit-ins and the deactivation: each fit-in either refused or saved before the deactivation" \
  "$(( $(count "$DIR" 'professional_unavailable') + $(open8 s27-1) ))" 4
