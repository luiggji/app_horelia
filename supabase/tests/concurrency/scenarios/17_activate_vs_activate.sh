# Five activations at the same instant with one place left in the plan
# (spec 009, SC-007; research R16): exactly one wins, the others get
# staff_limit_reached, and the salon never goes over its limit. The limit is
# the lock of enforce_staff_limit (spec 004) on the salon row.
DIR="$WORK/17"
mkdir -p "$DIR"
# Self-contained: its own salon and owner (labels *:s17-1), removed by
# cleanup.psql. Flor allows 3 active: Ana and Bianca stay active; Juliana and
# four new records wait inactive.
sql >/dev/null <<SQL
begin;
select tests.create_user('dona-s17-$RUN@corrida.test', 'Dona S17', tests.ref(md5('$RUN')::uuid, 'owner:s17-1'));
select tests.create_agenda_salon(tests.ref(md5('$RUN')::uuid, 'owner:s17-1'), tests.ref(md5('$RUN')::uuid, 'salon:s17-1'), 'Corrida S17 $RUN');
select tests.set_plan(tests.ref(md5('$RUN')::uuid, 'salon:s17-1'), 'flor');
update public.staff_members set active = false
where id = tests.ref(tests.ref(md5('$RUN')::uuid, 'salon:s17-1'), 'juliana');
select tests.add_staff(tests.ref(md5('$RUN')::uuid, 'salon:s17-1'), 'Espera ' || n, null, false,
  tests.ref(tests.ref(md5('$RUN')::uuid, 'salon:s17-1'), 'espera' || n)) from generate_series(1, 4) as n;
commit;
SQL
OWNER_S17="$(ref owner:s17-1)"
SALON_S17="$(ref salon:s17-1)"
job "$DIR" 1 "$OWNER_S17" "select 'activated' from (select public.set_staff_member_active('$(rec juliana s17-1)', true)) as x;"
for n in 1 2 3 4; do
  job "$DIR" "$((n + 1))" "$OWNER_S17" "select 'activated' from (select public.set_staff_member_active('$(rec "espera$n" s17-1)', true)) as x;"
done
race "$DIR"
check "5 activations with one place: one activated" "$(count "$DIR" '^activated')" 1
check "5 activations with one place: four staff_limit_reached" "$(count "$DIR" 'staff_limit_reached')" 4
check "5 activations with one place: three active, the limit of Flor" \
  "$(sql -c "select count(*) from public.staff_members where establishment_id = '$SALON_S17' and active")" 3
