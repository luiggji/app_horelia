# Spec 008: the client accepts the merge while the salon books for the
# record of paper: never a time left on a merged record (the two records are
# locked in one order; the booking reads the record again under its lock).
DIR="$WORK/30"
setup8 s30-1
account8 s30-livia 3001
sql -c "insert into public.clients (establishment_id, profile_id) values ('$(ref salon:s30-1)', '$(ref client:s30-livia)')" >/dev/null
LINKED="$(sql -c "select id from public.clients where establishment_id = '$(ref salon:s30-1)' and profile_id = '$(ref client:s30-livia)'")"
PAPER="$(record8 s30-1 'Lívia (caderno)' '+5543960003001')"
REQ="$(psql "$DB_URL" -X -q -t -A <<SQL | grep -Eo '[0-9a-f-]{36}' | tail -1
select set_config('request.jwt.claims', json_build_object('sub', '$(ref owner:s30-1)', 'role', 'authenticated')::text, false);
set role authenticated;
select public.request_client_merge('$PAPER', '$LINKED') is not null;
reset role;
select id from public.client_merge_requests where unlinked_client_id = '$PAPER';
SQL
)"
DAY="$(sql -c 'select tests.agenda_day(3)')"
job "$DIR" "accept" "$(ref client:s30-livia)" "select 'merged ' || (public.answer_merge_request('$REQ', true) ->> 'state');"
for n in 1 2 3 4; do
  job "$DIR" "book$n" "$(ref owner:s30-1)" "$(fit8 s30-1 "$PAPER" "$(lines escova ana s30-1)" "$DAY" "1$n:00" true "$(uuid8)")"
done
race "$DIR"
check "merge against bookings: the merge went through" "$(count "$DIR" 'merged accepted')" 1
check "merge against bookings: no time is left on the merged record" \
  "$(sql -c "select count(*) from public.appointments where client_id = '$PAPER'")" 0
check "merge against bookings: each booking is on the record of the account or refused" \
  "$(( $(sql -c "select count(*) from public.appointments where client_id = '$LINKED'") + $(count "$DIR" 'client_unavailable') ))" 4
