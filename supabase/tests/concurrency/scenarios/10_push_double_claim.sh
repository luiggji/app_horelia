# Spec 006 (research R6; security review, finding 5): four claims of the
# sending function at the same instant over twenty queued pushes. Each push
# is handed over exactly once. The claim runs as the function behind
# public.claim_notification_deliveries, with the clock at noon of tomorrow,
# so a run at night is not held by the quiet hours.
DIR="$WORK/10"
ME="$(ref client:3)"
SALON="$(ref salon:a)"
PUSH_WAS_ON="$(sql -c "select enabled from private.notification_channels where channel = 'push'")"
sql >/dev/null <<SQL
select private.set_notification_channel('push', true);
insert into public.push_devices (profile_id, token, platform, app_flavor)
values ('$ME', 'codigo-corrida-$RUN-claim-0001', 'android', 'stg');
select private.notify('appointment_cancelled_by_establishment', '$SALON', '$ME', null, null, now(),
  jsonb_build_object('establishment_name', 'Corrida', 'starts_at', now() + interval '10 days'),
  'corrida:$RUN:push:' || n, now())
from generate_series(1, 20) as n;
SQL
for n in $(seq 1 4); do
  job "$DIR" "$n" "$ME" "reset role; select private.claim_notification_deliveries_at(50, private.local_bound(current_date + 1, '12:00', 'America/Sao_Paulo'));"
done
race "$DIR"
# The channel goes back to how it was.
if [ "$PUSH_WAS_ON" != "t" ]; then sql -c "select private.set_notification_channel('push', false)" >/dev/null; fi
OURS="$(sql -c "select string_agg(id::text, '|') from public.notification_deliveries where establishment_id = '$SALON' and channel = 'push'")"
check "four claims at once over twenty pushes: twenty handed over" \
  "$(cat "$DIR"/*.out | grep -oE '"delivery_id": "[^"]*"' | grep -cE "$OURS" || true)" 20
check "four claims at once over twenty pushes: none twice" \
  "$(cat "$DIR"/*.out | grep -oE '"delivery_id": "[^"]*"' | grep -E "$OURS" | sort -u | wc -l | tr -d ' ')" 20
