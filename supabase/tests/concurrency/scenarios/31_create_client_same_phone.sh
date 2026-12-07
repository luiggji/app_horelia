# Spec 008: ten sessions create a record with the same phone at once
# (choice 2): exactly one record; the other nine land on it.
DIR="$WORK/31"
setup8 s31-1
for n in $(seq 1 10); do
  job "$DIR" "$n" "$(ref owner:s31-1)" "select public.create_salon_client('$(ref salon:s31-1)', 'Dona Cida $n', '+5543983100001');"
done
race "$DIR"
check "ten records with one phone at once: one record" \
  "$(sql -c "select count(*) from public.clients where establishment_id = '$(ref salon:s31-1)' and phone_e164 = '+5543983100001'")" 1
check "ten records with one phone at once: nine land on it" "$(count "$DIR" '"existing": true')" 9
check "ten records with one phone at once: ten answers with the same id" \
  "$(cat "$DIR"/*.out | grep -Eo '"id": "[0-9a-f-]{36}"' | sort -u | wc -l | tr -d ' ')" 1
