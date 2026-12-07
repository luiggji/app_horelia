# Spec 008: fit-ins and blocks on the same moment of Bianca (out of her
# schedule, confirmed): the exclusion decides; one wins, and the others hear
# agenda_conflict.
DIR="$WORK/24"
setup8 s24-1
DAY="$(sql -c 'select tests.agenda_day(3)')"
for n in 1 2 3 4 5; do
  REC="$(record8 s24-1 "Ficha $n" "+554398240000$n")"
  job "$DIR" "fit$n" "$(ref owner:s24-1)" "$(fit8 s24-1 "$REC" "$(lines manicure bianca s24-1)" "$DAY" '19:00' true "$(uuid8)")"
  job "$DIR" "block$n" "$(ref owner:s24-1)" \
    "select 'blocked ' || public.block_agenda_time('$(ref salon:s24-1)', '$(rec bianca s24-1)', '$(at 3 '19:10')', '$(at 3 '19:40')');"
done
race "$DIR"
check "fit-ins and blocks on the same moment: one wins" \
  "$(sql -c "select count(*) from public.agenda_blocks where staff_member_id = '$(rec bianca s24-1)' and active
             and kind in ('appointment', 'block')")" 1
for f in "$DIR"/*.out; do grep -q agenda_conflict "$f" || grep -q '"appointment": {"id"\|^blocked' "$f" || { echo "s24 $f:"; cat "$f"; }; done
check "fit-ins and blocks on the same moment: the others hear agenda_conflict" "$(count "$DIR" 'agenda_conflict')" 9
