# Spec 008: two salons fit the same professional (one account, one agenda)
# in at the same moment: one wins; the loser sees only "busy elsewhere".
DIR="$WORK/29"
setup8 s29-1
setup8 s29-2
sql -c "select tests.create_user('ana-s29-$RUN@corrida.test', 'Ana S29', tests.ref(md5('$RUN')::uuid, 'client:s29-ana'))" >/dev/null
sql -c "select tests.link_staff_login('$(rec ana s29-1)', '$(ref client:s29-ana)'), tests.link_staff_login('$(rec ana s29-2)', '$(ref client:s29-ana)')" >/dev/null
DAY="$(sql -c 'select tests.agenda_day(3)')"
for n in 1 2 3 4 5; do
  for s in 1 2; do
    REC="$(record8 "s29-$s" "Ficha $n" "+55439829${s}000${n}")"
    job "$DIR" "s$s-$n" "$(ref "owner:s29-$s")" "$(fit8 "s29-$s" "$REC" "$(lines escova ana "s29-$s")" "$DAY" '10:00' true "$(uuid8)")"
  done
done
race "$DIR"
check "two salons, one professional, one moment: one wins" \
  "$(( $(open8 s29-1) + $(open8 s29-2) ))" 1
for f in "$DIR"/*.out; do grep -q agenda_conflict "$f" || grep -q '"appointment": {"id"' "$f" || { echo "s29 $f:"; cat "$f"; }; done
check "two salons, one professional, one moment: the others hear agenda_conflict" "$(count "$DIR" 'agenda_conflict')" 9
check "two salons, one professional, one moment: a time of the other salon is only busy, without a name" \
  "$(cat "$DIR"/*.out | grep -c '"busy_elsewhere"[^}]*"client_name"' || true)" 0
