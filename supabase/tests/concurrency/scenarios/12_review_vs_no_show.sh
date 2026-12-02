# Spec 007 (research R16; Edge Case "Avaliar e o salão corrigir ao mesmo
# tempo"): five rounds, each with the client sending the review of a
# completed visit while the owner corrects it to "faltou", at the same
# instant. Whoever locks the visit first wins, and the end is always
# consistent: the review cancelled by the no show, or the send refused with
# review_not_allowed. Never a live review of a visit with a no show.
ME="$(ref client:5)"
OWNER="$(ref owner:a)"
for round in $(seq 1 5); do
  DIR="$WORK/12-$round"
  VISIT="$(sql -c "select tests.add_appointment('$ME', '$(rec juliana a)',
    tests.at(private.local_date(now(), 'America/Sao_Paulo') - 2, (time '08:00' + make_interval(hours => $round))), null, null, 'completed')")"
  job "$DIR" 1 "$ME" "select public.submit_review('$VISIT', 4, '{}', null, '[]', false, gen_random_uuid());"
  job "$DIR" 2 "$OWNER" "select public.close_appointment('$VISIT', 'no_show');"
  race "$DIR"
  STATE="$(sql -c "select a.status || ':' || coalesce(r.status::text, 'none') from public.appointments a
    left join public.reviews r on r.appointment_id = a.id where a.id = '$VISIT'")"
  SENT="$(count "$DIR" '"author_name"')"
  REFUSED="$(count "$DIR" 'review_not_allowed')"
  if { [ "$STATE" = "no_show:cancelled_no_show" ] && [ "$SENT" = 1 ]; } \
    || { [ "$STATE" = "no_show:none" ] && [ "$REFUSED" = 1 ]; }; then
    check "round $round, send against \"faltou\": a consistent end ($STATE)" ok ok
  else
    check "round $round, send against \"faltou\": a consistent end" "$STATE sent=$SENT refused=$REFUSED" "consistent"
  fi
done
