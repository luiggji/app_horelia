# Five clients book Bianca at 10h while the owner, on five tabs, blocks
# 10h to 11h for her: exactly one of the ten goes through.
DIR="$WORK/06"
START="$(at 6 '10:00')"
END="$(at 6 '11:00')"
OWNER="$(ref owner:a)"
for n in $(seq 1 10); do
  if [ $((n % 2)) -eq 0 ]; then
    job "$DIR" "$n" "$(ref "client:$n")" "$(book a "$(lines manicure bianca a)" "$START" "$(sql -c 'select gen_random_uuid()')")"
  else
    job "$DIR" "$n" "$OWNER" "select 'blocked ' || public.block_agenda_time('$(ref salon:a)', '$(rec bianca a)', '$START', '$END', 'Corrida');"
  fi
done
race "$DIR"
check "client against block of the salon: one of the ten goes through" \
  "$(( $(count "$DIR" '"display_status"') + $(count "$DIR" '^blocked ') ))" 1
check "client against block of the salon: one active thing on the agenda of Bianca" \
  "$(sql -c "select count(*) from public.agenda_blocks where staff_member_id = '$(rec bianca a)' and active
             and period && tstzrange('$START', '$END')")" 1
