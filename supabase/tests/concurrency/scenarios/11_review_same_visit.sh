# Spec 007 (research R16; Edge Case "Duas abas ou dois aparelhos"): ten
# sessions of the same client send the review of the same completed visit
# at the same instant, each with its own request id. Exactly one review is
# written; the other nine get review_already_exists.
DIR="$WORK/11"
ME="$(ref client:4)"
VISIT="$(sql -c "select tests.add_appointment('$ME', '$(rec ana a)',
  tests.at(private.local_date(now(), 'America/Sao_Paulo') - 2, '08:00'), null, null, 'completed')")"
for n in $(seq 1 10); do
  job "$DIR" "$n" "$ME" "select public.submit_review('$VISIT', 5, '{result}', 'Corrida', '[]', false, gen_random_uuid());"
done
race "$DIR"
check "10 sends of the same visit: one review answered" "$(count "$DIR" '"author_name"')" 1
check "10 sends of the same visit: nine review_already_exists" "$(count "$DIR" 'review_already_exists')" 9
check "10 sends of the same visit: one review in the table" \
  "$(sql -c "select count(*) from public.reviews where appointment_id = '$VISIT'")" 1
