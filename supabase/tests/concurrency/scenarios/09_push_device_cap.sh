# Spec 006 (research R4; security review, finding 5): one account registers
# fifteen new device codes at the same instant. The cap holds: ten rows.
DIR="$WORK/09"
ME="$(ref client:11)"
for n in $(seq 1 15); do
  job "$DIR" "$n" "$ME" "select public.register_push_device('codigo-corrida-$RUN-cap-$(printf '%04d' "$n")', 'prod');"
done
race "$DIR"
check "fifteen devices of one account at once: fifteen answers" "$(count "$DIR" '"device_id"')" 15
check "fifteen devices of one account at once: ten kept" \
  "$(sql -c "select count(*) from public.push_devices where profile_id = '$ME'")" 10
