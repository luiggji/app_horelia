# An edit of the salon and an import of the admin at the same time (spec
# 009, choice 8A; security review of the spec 009 database, B3): the mark of
# the edit takes the salon row FOR SHARE and the import holds it from its
# first write, so they go one after the other. An edit that holds the salon
# makes the import wait and then refuse salon_edited_since_import; an edit
# that comes during an import waits for it and leaves the mark after it, so
# the next import sees it. Never an edit lost between the two.
DIR="$WORK/21"
mkdir -p "$DIR"
# Self-contained: an admin, an owner and the salon born by import (labels
# *:s21-1), removed by cleanup.psql.
OWNER_S21="$(ref owner:s21-1)"
ADMIN_S21="$(ref client:s21-1)"
SALON_S21="$(ref salon:s21-1)"
STAFF_S21="$(sql -c "select tests.ref(tests.ref(md5('$RUN')::uuid, 'salon:s21-1'), 'dona')")"
SLUG_S21="corrida-s21-$RUN"
doc21() {
  echo "jsonb_build_object('format_version', 1, 'file_name', 's21.xlsx', 'document_hash', repeat('e', 64),
    'establishment', jsonb_build_object('id', '$SALON_S21', 'slug', '$SLUG_S21', 'owner_email', 'dona-s21-$RUN@corrida.test',
      'plan_code', 'jardim', 'name', 'Corrida S21', 'kind', 'salon', 'source', jsonb_build_object('sheet', 'Salão', 'row', 2)),
    'business_hours', jsonb_build_array(jsonb_build_object('weekday', 2, 'starts_at', '09:00', 'ends_at', '18:00',
      'source', jsonb_build_object('sheet', 'Horários', 'row', 2))),
    'services', jsonb_build_array(jsonb_build_object('key', 'S01', 'niche', 'Cabelo', 'service_type', 'Corte', 'name', 'Corte',
      'price_mode', 'fixed', 'price_cents', 8000, 'duration_minutes', 45, 'source', jsonb_build_object('sheet', 'Serviços', 'row', 2))),
    'staff', jsonb_build_array(jsonb_build_object('key', 'P01', 'id', '$STAFF_S21', 'display_name', 'Dona', 'is_owner', true,
      'service_keys', jsonb_build_array('S01'), 'source', jsonb_build_object('sheet', 'Equipe', 'row', 2))),
    'photos', '[]'::jsonb)"
}
sql >/dev/null <<SQL
begin;
select tests.create_user('dona-s21-$RUN@corrida.test', 'Dona S21', '$OWNER_S21');
select tests.create_user('admin-s21-$RUN@corrida.test', 'Admin S21', '$ADMIN_S21');
select tests.add_platform_role('$ADMIN_S21', 'admin');
select tests.claims_as('$ADMIN_S21');
select public.admin_import_salon_catalog($(doc21));
select tests.act_as_postgres();
update public.catalog_imports set created_at = now() - interval '1 day' where establishment_id = '$SALON_S21';
commit;
SQL
# hold21 <person> <statement> <out>: the statement in a transaction kept open
# for 2 s, in the background; waits until it holds its locks.
hold21() {
  psql "$DB_URL" -X -q -t -A >"$3" 2>&1 <<SQL &
select set_config('request.jwt.claims', json_build_object('sub', '$1', 'role', 'authenticated')::text, false);
select set_config('request.jwt.claim.sub', '$1', false);
set role authenticated;
begin;
$2
select pg_sleep(2);
commit;
SQL
  HOLD21_PID=$!
  sleep 0.5
}
now21() {
  psql "$DB_URL" -X -q -t -A >"$3" 2>&1 <<SQL || true
select set_config('request.jwt.claims', json_build_object('sub', '$1', 'role', 'authenticated')::text, false);
select set_config('request.jwt.claim.sub', '$1', false);
set role authenticated;
$2
SQL
}

# 1. The edit holds the salon; the import comes during it: it waits, then
#    refuses.
hold21 "$OWNER_S21" "select 'edited' from (select public.update_staff_profile('$STAFF_S21', '{\"role_short\": \"Corte\"}')) as x;" "$DIR/1a.out"
now21 "$ADMIN_S21" "select 'imported' from (select public.admin_import_salon_catalog($(doc21))) as x;" "$DIR/1b.out"
wait "$HOLD21_PID"
check "edit then import: the edit went in" "$(grep -c '^edited' "$DIR/1a.out" || true)" 1
check "edit then import: the import waited and was refused" "$(grep -c 'salon_edited_since_import' "$DIR/1b.out" || true)" 1

# 2. The import holds the salon (replacing, as confirmed); the edit comes
#    during it: it waits, and its mark stays after the import.
hold21 "$ADMIN_S21" "select 'imported' from (select public.admin_import_salon_catalog($(doc21), false, true)) as x;" "$DIR/2a.out"
now21 "$OWNER_S21" "select 'edited' from (select public.update_staff_profile('$STAFF_S21', '{\"role_short\": \"Cor\"}')) as x;" "$DIR/2b.out"
wait "$HOLD21_PID"
check "import then edit: both went in" "$(cat "$DIR/2a.out" "$DIR/2b.out" | grep -c '^imported\|^edited' || true)" 2
check "import then edit: the next import sees the edit" \
  "$(sql -c "select private.salon_edited_since_import('$SALON_S21') is not null")" t
