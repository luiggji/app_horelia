# Spec 006 (FR-019; security review, finding 5): ten accounts register the
# same device code at the same instant. Since the audit F105
# (20261205122710) the code stays with the first: one call gets the device,
# the other nine are refused with push_token_taken, and the code ends as one
# row, of one of them.
DIR="$WORK/08"
CODE="codigo-corrida-$RUN-0000000"
for n in $(seq 1 10); do
  job "$DIR" "$n" "$(ref "client:$n")" "select public.register_push_device('$CODE', 'stg');"
done
race "$DIR"
check "the same device code by ten accounts: one device" "$(count "$DIR" '"device_id"')" 1
check "the same device code by ten accounts: nine refusals" "$(count "$DIR" 'push_token_taken')" 9
check "the same device code by ten accounts: one row" \
  "$(sql -c "select count(*) from public.push_devices where token = '$CODE'")" 1
check "the same device code by ten accounts: of one of them" \
  "$(sql -c "select count(*) from public.push_devices d where d.token = '$CODE'
    and d.profile_id in (select tests.ref(md5('$RUN')::uuid, 'client:' || n) from generate_series(1, 10) as n)")" 1
