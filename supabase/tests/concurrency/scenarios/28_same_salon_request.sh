# Spec 008: the same request of the salon ten times (a double click, a
# network that comes back): one appointment and ten equal answers (FR-005).
DIR="$WORK/28"
setup8 s28-1
REC="$(record8 s28-1 'Dona Cida' '+5543982800001')"
REQUEST="$(uuid8)"
DAY="$(sql -c 'select tests.agenda_day(3)')"
for n in $(seq 1 10); do
  job "$DIR" "$n" "$(ref owner:s28-1)" "$(fit8 s28-1 "$REC" "$(lines escova ana s28-1)" "$DAY" '10:00' true "$REQUEST")"
done
race "$DIR"
check "the same request of the salon ten times: one appointment" \
  "$(sql -c "select count(*) from public.appointments where establishment_id = '$(ref salon:s28-1)' and request_id = '$REQUEST'")" 1
check "the same request of the salon ten times: ten answers with the same id" \
  "$(cat "$DIR"/*.out | grep -Eo '"appointment": \{"id": "[0-9a-f-]{36}"' | sort -u | wc -l | tr -d ' ')" 1
