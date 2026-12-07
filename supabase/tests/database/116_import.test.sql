-- The catalog import (spec 004, US-025, FR-057 to FR-059, SC-008;
-- contracts/import.md, "Testes"): a complete sheet creates everything; a
-- sheet with errors writes nothing and returns every error; importing again
-- updates without duplicating and pauses what left; only the admin; the
-- team's invitations (P8); the history as platform_admin.
begin;

select plan(55);

select tests.create_user('adm@horelia.test', 'Admin', '2e100000-0000-4000-8000-0000000000a1');
select tests.create_user('dona@import.test', 'Dona Importada', '2e100000-0000-4000-8000-0000000000a2');
select tests.create_user('iris@import.test', 'Iris', '2e100000-0000-4000-8000-0000000000a3');
select tests.create_user('app@import.test', 'Dona do App', '2e100000-0000-4000-8000-0000000000a4');
select tests.add_platform_role('2e100000-0000-4000-8000-0000000000a1', 'admin');
select tests.create_establishment('2e100000-0000-4000-8000-0000000000a4', 'Salao do App', 'salon', '2e100000-0000-4000-8000-0000000000e9');
update public.establishments set slug = 'salao-do-app' where id = '2e100000-0000-4000-8000-0000000000e9';

-- The document of the sheet of a test salon, with overrides by top key.
create function tests.doc116(p_overrides jsonb default '{}')
returns jsonb
language sql
as $$
  select jsonb_build_object(
    'format_version', 1,
    'file_name', 'catalogo-horelia.xlsx',
    'document_hash', repeat('a', 64),
    'statement_version', '2026-11',
    'establishment', jsonb_build_object(
      'id', '2e100000-0000-4000-8000-0000000000e1', 'slug', 'teste-bela', 'owner_email', 'Dona@Import.test',
      'plan_code', 'flor', 'name', 'Teste · Bela', 'kind', 'salon',
      'document_type', 'cpf', 'document_number', '52998224725', 'contact_email', 'contato@import.test',
      'whatsapp_e164', '+5543900000099', 'postal_code', '86430000', 'street', 'Rua A', 'street_number', '10',
      'district', 'Centro', 'city', 'Santo Antônio da Platina', 'state', 'PR', 'latitude', -23.29, 'longitude', -50.07,
      'accent_color', '#B63B64', 'tagline', 'Beleza no seu tempo', 'description', 'Um salão de teste.',
      'instagram_handle', 'teste.bela', 'amenities', jsonb_build_array('wifi'), 'payment_methods', jsonb_build_array('pix'),
      'niche_order', jsonb_build_array('unhas', 'Cabelo'),
      'cover', jsonb_build_object(
        'path', '2e100000-0000-4000-8000-0000000000e1/brand/2e100000-0000-4000-8000-0000000c0001.jpg',
        'width', 2048, 'height', 1365, 'byte_size', 400000, 'source_hash', repeat('b', 64), 'description', 'Fachada',
        'authorization', true),
      'source', jsonb_build_object('sheet', 'Salão', 'row', 2)
    ),
    'business_hours', jsonb_build_array(
      jsonb_build_object('weekday', 1, 'starts_at', '09:00', 'ends_at', '19:00', 'source', jsonb_build_object('sheet', 'Horários', 'row', 2)),
      jsonb_build_object('weekday', 2, 'starts_at', '09:00', 'ends_at', '19:00', 'source', jsonb_build_object('sheet', 'Horários', 'row', 3))
    ),
    'closures', jsonb_build_array(jsonb_build_object('starts_on', '2026-12-24', 'ends_on', '2026-12-26', 'note', 'Natal',
      'source', jsonb_build_object('sheet', 'Fechamentos e feriados', 'row', 2))),
    'holiday_openings', jsonb_build_array(jsonb_build_object('holiday_date', '2026-11-20',
      'source', jsonb_build_object('sheet', 'Fechamentos e feriados', 'row', 3))),
    'services', jsonb_build_array(
      jsonb_build_object('key', 'S01', 'niche', 'Cabelo', 'service_type', 'Corte', 'name', 'Corte feminino',
        'price_mode', 'fixed', 'price_cents', 9000, 'duration_minutes', 60, 'source', jsonb_build_object('sheet', 'Serviços', 'row', 2)),
      jsonb_build_object('key', 'S02', 'niche', 'cabelo', 'service_type', 'Coloração', 'name', 'Coloração',
        'price_mode', 'from', 'options_title', 'Comprimento',
        'variants', jsonb_build_array(
          jsonb_build_object('key', 'S02-O1', 'name', 'Curto', 'duration_minutes', 90, 'price_cents', 15000),
          jsonb_build_object('key', 'S02-O2', 'name', 'Médio', 'duration_minutes', 150, 'price_cents', 22000)),
        'addons', jsonb_build_array(jsonb_build_object('key', 'S02-A1', 'name', 'Hidratação', 'duration_minutes', 20, 'price_cents', 4000)),
        'source', jsonb_build_object('sheet', 'Serviços', 'row', 3)),
      jsonb_build_object('key', 'S03', 'niche', 'unhas', 'service_type', 'Manicure', 'name', 'Manicure',
        'price_mode', 'fixed', 'price_cents', 4000, 'duration_minutes', 40, 'source', jsonb_build_object('sheet', 'Serviços', 'row', 4))
    ),
    'staff', jsonb_build_array(
      jsonb_build_object('key', 'P01', 'id', '2e100000-0000-4000-8000-00000000f001', 'display_name', 'Dona', 'is_owner', true,
        'service_keys', jsonb_build_array('S01', 'S02'), 'source', jsonb_build_object('sheet', 'Equipe', 'row', 2)),
      jsonb_build_object('key', 'P02', 'id', '2e100000-0000-4000-8000-00000000f002', 'display_name', 'Iris',
        'email', 'iris@import.test', 'role', 'professional', 'service_keys', jsonb_build_array('S01', 'S03'),
        'work_schedule', jsonb_build_array(jsonb_build_object('weekday', 1, 'starts_at', '10:00', 'ends_at', '16:00')),
        'source', jsonb_build_object('sheet', 'Equipe', 'row', 3))
    ),
    'photos', jsonb_build_array(
      jsonb_build_object('key', 'F01', 'kind', 'gallery', 'authorization', true,
        'path', '2e100000-0000-4000-8000-0000000000e1/gallery/2e100000-0000-4000-8000-0000000c0002.jpg',
        'width', 2048, 'height', 1365, 'byte_size', 300000, 'source_hash', repeat('c', 64),
        'source', jsonb_build_object('sheet', 'Fotos', 'row', 2)),
      jsonb_build_object('key', 'F02', 'kind', 'portfolio', 'staff_key', 'P02', 'service_key', 'S01', 'title', 'Corte bob',
        'authorization', true,
        'path', '2e100000-0000-4000-8000-0000000000e1/staff/2e100000-0000-4000-8000-00000000f002/2e100000-0000-4000-8000-0000000c0003.jpg',
        'width', 2048, 'height', 2048, 'byte_size', 500000, 'source_hash', repeat('d', 64),
        'source', jsonb_build_object('sheet', 'Fotos', 'row', 3))
    )
  ) || p_overrides;
$$;
grant execute on function tests.doc116(jsonb) to authenticated;

-- Only the admin (scenario 4).
select tests.act_as('2e100000-0000-4000-8000-0000000000a2');
select throws_ok(
  format('select public.admin_import_salon_catalog(%L)', tests.doc116()),
  '42501', null, 'the owner herself cannot import'
);

select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
-- Spec 010 (FR-003): an owner with no account no longer stops the import;
-- the salon waits for her and she is invited (180_owner_invitation). Run and
-- undone here, so the salon of the next tests is the only one.
select is(
  tests.error_message(format($f$ do $d$ begin perform public.admin_import_salon_catalog(%L); raise exception 'imported'; end $d$ $f$,
    tests.doc116(jsonb_build_object(
      'establishment', ((tests.doc116() -> 'establishment') - 'cover'::text)
        || '{"owner_email": "sem.conta@import.test", "id": "2e100000-0000-4000-8000-0000000000e8", "slug": "teste-sem-dona"}',
      'photos', '[]'::jsonb)))),
  'imported', 'an owner with no account is invited instead of refused (spec 010, FR-003)'
);
select throws_ok(
  format('select public.admin_import_salon_catalog(%L)', tests.doc116(jsonb_build_object('establishment',
    tests.doc116() -> 'establishment' || '{"slug": "salao-do-app"}'))),
  'P0001', 'establishment_not_imported', 'the address of a salon created in the app is refused'
);

-- A complete sheet creates everything (scenario 1).
select set_config('tests.result', public.admin_import_salon_catalog(tests.doc116())::text, true);
select is((current_setting('tests.result')::jsonb ->> 'created')::boolean, true, 'a complete sheet creates the salon');
select tests.act_as_postgres();
select results_eq(
  $$ select status::text, listed, name, instagram_handle, cover_path is not null from public.establishments
     where id = '2e100000-0000-4000-8000-0000000000e1' $$,
  $$ values ('draft', false, 'Teste · Bela', 'teste.bela', true) $$,
  'in draft, out of the search, with its data and its cover'
);
select results_eq(
  $$ select profile_id, role::text, status::text from public.memberships where establishment_id = '2e100000-0000-4000-8000-0000000000e1' $$,
  $$ values ('2e100000-0000-4000-8000-0000000000a2'::uuid, 'owner', 'active') $$,
  'the owner is its active owner'
);
select results_eq(
  $$ select
       (select count(*)::int from public.services where establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
       (select count(*)::int from public.service_variants where establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
       (select count(*)::int from public.service_addons where establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
       (select count(*)::int from public.staff_members where establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
       (select count(*)::int from public.staff_services where establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
       (select count(*)::int from public.business_hours where establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
       (select count(*)::int from public.establishment_closures where establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
       (select count(*)::int from public.establishment_holiday_openings where establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
       (select count(*)::int from public.catalog_photos where establishment_id = '2e100000-0000-4000-8000-0000000000e1') $$,
  $$ values (3, 2, 1, 2, 4, 2, 1, 1, 3) $$,
  'services, variants, add-ons, team, who does what, hours, closure, holiday and photos'
);
select results_eq(
  $$ select n.code from public.establishment_niches en join public.niches n on n.id = en.niche_id
     where en.establishment_id = '2e100000-0000-4000-8000-0000000000e1' order by en.position $$,
  $$ values ('unhas'), ('cabelo') $$,
  'the order of the categories, by code or name'
);
select is(
  (select p.code from public.subscriptions s join public.plans p on p.id = s.plan_id
   where s.establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
  'flor', 'the plan of the sheet'
);
select is(
  (select profile_id from public.staff_members where id = '2e100000-0000-4000-8000-00000000f001'),
  '2e100000-0000-4000-8000-0000000000a2'::uuid,
  'the owner''s own record is linked to her (P8)'
);
select results_eq(
  $$ select email, role::text, status::text, invited_by from public.invitations
     where staff_member_id = '2e100000-0000-4000-8000-00000000f002' $$,
  $$ values ('iris@import.test', 'professional', 'pending', '2e100000-0000-4000-8000-0000000000a2'::uuid) $$,
  'a professional with an e-mail gets the invitation of spec 001, in the owner''s name'
);
select results_eq(
  $$ select staff_member_id, weekday::int, starts_at::text, ends_at::text from public.work_schedules
     where establishment_id = '2e100000-0000-4000-8000-0000000000e1' order by staff_member_id, weekday $$,
  $$ values ('2e100000-0000-4000-8000-00000000f001'::uuid, 1, '09:00:00', '19:00:00'),
            ('2e100000-0000-4000-8000-00000000f001'::uuid, 2, '09:00:00', '19:00:00'),
            ('2e100000-0000-4000-8000-00000000f002'::uuid, 1, '10:00:00', '16:00:00') $$,
  'a professional without rows gets the hours of the salon; one with rows, hers'
);
select results_eq(
  $$ select distinct declared_by, recorded_by, source, statement_version from public.photo_authorizations
     where establishment_id = '2e100000-0000-4000-8000-0000000000e1' $$,
  $$ values ('2e100000-0000-4000-8000-0000000000a2'::uuid, '2e100000-0000-4000-8000-0000000000a1'::uuid, 'import', '2026-11') $$,
  'the statement keeps the owner as who declared and the admin as who recorded'
);
select is(
  (select count(*)::int from public.photo_authorizations where establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
  3, 'every imported photo has its statement: cover, gallery and portfolio (owner''s decision of 26/11/2026)'
);
select results_eq(
  $$ select action, actor_capacity from public.audit_log
     where establishment_id = '2e100000-0000-4000-8000-0000000000e1'
       and action in ('establishment.created', 'membership.created', 'invitation.created', 'catalog_import.applied', 'staff_member.linked')
     order by action $$,
  $$ values ('catalog_import.applied', 'platform_admin'), ('establishment.created', 'platform_admin'),
            ('invitation.created', 'platform_admin'), ('membership.created', 'platform_admin'),
            ('staff_member.linked', 'platform_admin') $$,
  'everything the admin did in the owner''s name is in the history, as platform_admin (FR-059)'
);
select is(
  (select summary ->> 'services_created' from public.catalog_imports where establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
  '3', 'the import keeps its summary'
);
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
select is(
  public.admin_get_import_state('teste-bela') -> 'photos' -> 'F01' ->> 'source_hash',
  repeat('c', 64),
  'the state of the import gives the hash of each photo, so the tool skips unchanged files'
);
select is(public.admin_get_import_state('nao-existe'), null, 'a new address has no state');
select throws_ok(
  $$ select public.admin_get_import_state('salao-do-app') $$,
  'P0001', 'establishment_not_imported', 'nor does a salon created in the app'
);

-- Importing again with corrections (scenario 3): updates, no duplicate,
-- what left is paused, the photo that left is deleted (P7).
select set_config('tests.result2', public.admin_import_salon_catalog(tests.doc116(jsonb_build_object(
  'services', jsonb_build_array(
    tests.doc116() -> 'services' -> 0 || '{"price_cents": 9500}',
    tests.doc116() -> 'services' -> 1),
  'staff', jsonb_build_array(
    tests.doc116() -> 'staff' -> 0,
    tests.doc116() -> 'staff' -> 1 || '{"email": "iris.nova@import.test", "service_keys": ["S01"]}'),
  'photos', jsonb_build_array(tests.doc116() -> 'photos' -> 1)
)))::text, true);
select is((current_setting('tests.result2')::jsonb ->> 'created')::boolean, false, 'importing again updates the same salon');
select tests.act_as_postgres();
select results_eq(
  $$ select import_key, status::text, price_cents from public.services
     where establishment_id = '2e100000-0000-4000-8000-0000000000e1' order by import_key $$,
  $$ values ('S01', 'active', 9500::bigint), ('S02', 'active', null::bigint), ('S03', 'paused', 4000::bigint) $$,
  'no service is duplicated, the corrected one is updated and the one that left is paused'
);
select is(
  (select count(*)::int from public.catalog_photos where import_key = 'F01' and deleted_at is not null),
  1, 'the gallery photo that left the sheet is deleted'
);
select ok(
  current_setting('tests.result2')::jsonb -> 'replaced_paths'
    ? '2e100000-0000-4000-8000-0000000000e1/gallery/2e100000-0000-4000-8000-0000000c0002.jpg',
  'and its files come back for the tool to delete from the Storage'
);
select results_eq(
  $$ select email, status::text from public.invitations
     where staff_member_id = '2e100000-0000-4000-8000-00000000f002' order by status::text $$,
  $$ values ('iris@import.test', 'cancelled'), ('iris.nova@import.test', 'pending') $$,
  'a pending invitation for an e-mail that changed is cancelled and replaced'
);
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
select is(
  (public.admin_import_salon_catalog(tests.doc116(jsonb_build_object(
    'services', jsonb_build_array(tests.doc116() -> 'services' -> 0 || '{"price_cents": 9500}', tests.doc116() -> 'services' -> 1),
    'staff', jsonb_build_array(tests.doc116() -> 'staff' -> 0,
      tests.doc116() -> 'staff' -> 1 || '{"email": "iris.nova@import.test", "service_keys": ["S01"]}'),
    'photos', jsonb_build_array(tests.doc116() -> 'photos' -> 1)
  ))) -> 'summary' ->> 'invitations_created'),
  '0', 'the same sheet again does not repeat the invitation'
);

-- Accepting the invitation links the record.
select tests.act_as_postgres();
select tests.create_user('iris.nova@import.test', 'Iris Nova', '2e100000-0000-4000-8000-0000000000a5');
select tests.act_as('2e100000-0000-4000-8000-0000000000a5');
select public.accept_invitation((select id from public.invitations where email = 'iris.nova@import.test' and status = 'pending'));
select tests.act_as_postgres();
select is(
  (select profile_id from public.staff_members where id = '2e100000-0000-4000-8000-00000000f002'),
  '2e100000-0000-4000-8000-0000000000a5'::uuid,
  'whoever accepts with that e-mail gets her record linked'
);

-- A new import touches only what an import wrote (security review, 11b):
-- the owner's own professional, schedule, closure and logo stay.
select tests.act_as('2e100000-0000-4000-8000-0000000000a2');
select public.save_staff_member('2e100000-0000-4000-8000-0000000000e1',
  '{"id": "2e100000-0000-4000-8000-00000000f009", "display_name": "Da Dona"}');
select public.set_work_schedule('2e100000-0000-4000-8000-00000000f009',
  '[{"weekday": 1, "starts_at": "11:00", "ends_at": "12:00"}]');
select public.add_establishment_closure('2e100000-0000-4000-8000-0000000000e1', '2027-02-01', '2027-02-02', 'Da dona');
select public.add_photo('2e100000-0000-4000-8000-0000000000e1', jsonb_build_object('kind', 'logo',
  'path', '2e100000-0000-4000-8000-0000000000e1/brand/2e100000-0000-4000-8000-0000000c0031.jpg',
  'width', 800, 'height', 800, 'byte_size', 1000, 'authorization', jsonb_build_object('statement_version', '2026-11')));
-- Spec 009: these edits of the owner would lock the next import until the
-- admin confirms (choice 8A, proved by 165). Here the rule of spec 004 about
-- what an import touches is under test, so the mark is cleared, as the
-- confirmation of the admin would replace it.
select tests.act_as_postgres();
delete from private.salon_catalog_edits where establishment_id = '2e100000-0000-4000-8000-0000000000e1';
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
select lives_ok(
  format('select public.admin_import_salon_catalog(%L)', tests.doc116(jsonb_build_object('photos', jsonb_build_array(
      tests.doc116() -> 'photos' -> 0 || '{"path": "2e100000-0000-4000-8000-0000000000e1/gallery/2e100000-0000-4000-8000-0000000c0009.jpg"}',
      tests.doc116() -> 'photos' -> 1)))),
  'the sheet is imported again, without a logo'
);
select tests.act_as_postgres();
select results_eq(
  $$ select
       (select count(*)::int from public.catalog_photos where establishment_id = '2e100000-0000-4000-8000-0000000000e1' and kind = 'logo' and deleted_at is null),
       (select string_agg(weekday || ' ' || starts_at || '-' || ends_at, ',') from public.work_schedules where staff_member_id = '2e100000-0000-4000-8000-00000000f009'),
       (select count(*)::int from public.establishment_closures where establishment_id = '2e100000-0000-4000-8000-0000000000e1' and deleted_at is null and note = 'Da dona'),
       (select active from public.staff_members where id = '2e100000-0000-4000-8000-00000000f009') $$,
  $$ values (1, '1 11:00:00-12:00:00', 1, true) $$,
  'the logo, the professional, the schedule and the closure the owner made are untouched'
);

-- A sheet with errors writes nothing and returns every error (scenario 2).
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
select set_config('tests.errors', tests.error_detail(format('select public.admin_import_salon_catalog(%L)', tests.doc116(jsonb_build_object(
  'establishment', tests.doc116() -> 'establishment' || jsonb_build_object(
    'id', '2e100000-0000-4000-8000-0000000000e2', 'slug', 'teste-erro', 'plan_code', 'botao',
    'cover', (tests.doc116() -> 'establishment' -> 'cover') - 'authorization' || jsonb_build_object(
      'path', '2e100000-0000-4000-8000-0000000000e2/brand/2e100000-0000-4000-8000-0000000c0011.jpg')),
  'business_hours', jsonb_build_array(
    jsonb_build_object('weekday', 1, 'starts_at', '19:00', 'ends_at', '09:00', 'source', jsonb_build_object('sheet', 'Horários', 'row', 2))),
  'services', jsonb_build_array(
    tests.doc116() -> 'services' -> 0 || '{"price_cents": null}',
    tests.doc116() -> 'services' -> 2 || jsonb_build_object('photo', jsonb_build_object(
      'path', '2e100000-0000-4000-8000-0000000000e2/services/2e100000-0000-4000-8000-0000000c0012.jpg',
      'width', 2048, 'height', 1365, 'byte_size', 300000, 'source_hash', repeat('a', 64), 'authorization', false))),
  'staff', jsonb_build_array(
    jsonb_build_object('key', 'P01', 'display_name', 'Uma', 'service_keys', '["S03"]'::jsonb, 'source', jsonb_build_object('sheet', 'Equipe', 'row', 2)),
    jsonb_build_object('key', 'P02', 'display_name', 'Duas', 'service_keys', '["S03"]'::jsonb, 'source', jsonb_build_object('sheet', 'Equipe', 'row', 3))),
  'photos', jsonb_build_array((tests.doc116() -> 'photos' -> 0) - 'authorization' || jsonb_build_object(
    'path', '2e100000-0000-4000-8000-0000000000e2/gallery/2e100000-0000-4000-8000-0000000c0013.jpg'))
)))), true);
select ok(current_setting('tests.errors', true) is not null, 'a sheet with errors is refused');
select ok(
  current_setting('tests.errors')::jsonb @> '[{"sheet": "Serviços", "row": 2, "code": "price_required"}]'::jsonb,
  'the empty price is reported with its sheet and row'
);
select ok(
  current_setting('tests.errors')::jsonb @> '[{"sheet": "Horários", "row": 2, "code": "invalid_time_range"}]'::jsonb,
  'so is the inverted range'
);
-- Spec 010 (owner, 07/12/2026): a draft has no plan activated, so the
-- second professional of Botão is no error (the limit holds once Horélia
-- activates the plan).
select ok(
  not current_setting('tests.errors')::jsonb @> '[{"code": "staff_limit_reached"}]'::jsonb,
  'a draft without the plan activated has no limit of professionals'
);
select ok(
  current_setting('tests.errors')::jsonb @> '[{"sheet": "Salão", "row": 2, "field": "cover", "code": "photo_authorization_required"}]'::jsonb,
  'a cover without the statement is reported on the row of the salon (owner''s decision of 26/11/2026)'
);
select ok(
  current_setting('tests.errors')::jsonb @> '[{"sheet": "Serviços", "row": 4, "field": "photo", "code": "photo_authorization_required"}]'::jsonb,
  'so is a service photo without it'
);
select ok(
  current_setting('tests.errors')::jsonb @> '[{"sheet": "Fotos", "row": 2, "code": "photo_authorization_required"}]'::jsonb,
  'and a gallery photo without it'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.establishments where slug = 'teste-erro'),
  0, 'nothing was written, not even the new salon (SC-008)'
);
-- The name of the salon passes the veto too (owner's decision of 26/11/2026).
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
select ok(
  tests.error_detail(format('select public.admin_import_salon_catalog(%L)', tests.doc116(jsonb_build_object(
    'establishment', tests.doc116() -> 'establishment' || jsonb_build_object(
      'id', '2e100000-0000-4000-8000-0000000000e3', 'slug', 'teste-veto', 'name', 'Botox Express'),
    'photos', '[]'::jsonb))))::jsonb
    @> '[{"sheet": "Salão", "row": 2, "field": "name", "code": "vetoed_term"}]'::jsonb,
  'an import with a vetoed salon name is refused on the row of the salon'
);

-- Sending for review in the same transaction (FR-060) ended with spec 010
-- (FR-003): sending is the owner's, in the panel.
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
select throws_ok(
  format('select public.admin_import_salon_catalog(%L, true)', tests.doc116()),
  'P0001', 'submit_is_owner_only', 'the import no longer sends for review (spec 010, FR-003)'
);
select lives_ok(
  format('select public.admin_import_salon_catalog(%L, false)', tests.doc116(jsonb_build_object(
    'staff', jsonb_build_array(tests.doc116() -> 'staff' -> 0, tests.doc116() -> 'staff' -> 1 || '{"email": "iris.nova@import.test"}'),
    'photos', jsonb_build_array(
      tests.doc116() -> 'photos' -> 0 || '{"path": "2e100000-0000-4000-8000-0000000000e1/gallery/2e100000-0000-4000-8000-0000000c0009.jpg"}',
      tests.doc116() -> 'photos' -> 1)))),
  'a complete sheet is imported again'
);
select tests.act_as('2e100000-0000-4000-8000-0000000000a2');
select public.submit_establishment_for_review('2e100000-0000-4000-8000-0000000000e1');
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
select is(
  (select status::text from public.establishments where id = '2e100000-0000-4000-8000-0000000000e1'),
  'pending_review', 'it is now in review'
);

-- "Appear in the search" is the owner's since spec 010 (FR-003, FR-058):
-- the admin only takes a salon out, by moderation, with a reason.
select throws_ok(
  $$ select public.admin_set_listed('2e100000-0000-4000-8000-0000000000e1', false, ' ') $$,
  'P0001', 'reason_required', 'the reason is required'
);
select throws_ok(
  $$ select public.admin_set_listed('2e100000-0000-4000-8000-0000000000e1', true, 'Confirmado pela dona') $$,
  '42501', null, 'the admin no longer lists a salon in the owner''s name (spec 010)'
);
select lives_ok(
  $$ select public.admin_set_listed('2e100000-0000-4000-8000-0000000000e9', false, 'Denúncia de propaganda enganosa') $$,
  'the admin takes any salon out of the search, by moderation'
);
select tests.act_as_postgres();
select results_eq(
  $$ select actor_capacity, reason, new_data ->> 'listed' from public.audit_log
     where establishment_id = '2e100000-0000-4000-8000-0000000000e9' and action = 'establishment.updated'
       and new_data ? 'listed' $$,
  $$ values ('platform_admin', 'Denúncia de propaganda enganosa', 'false') $$,
  'with the reason in the history'
);
select tests.act_as('2e100000-0000-4000-8000-0000000000a2');
select throws_ok(
  $$ select public.admin_set_listed('2e100000-0000-4000-8000-0000000000e1', false, 'Quero sair da busca') $$,
  '42501', null, 'the owner does not call the admin function'
);
select is(
  (select count(*)::int from public.catalog_imports where establishment_id = '2e100000-0000-4000-8000-0000000000e1'),
  5, 'the owner reads the imports of her salon'
);

-- A new file is a new photo (security re-check, finding B): importing a
-- photo again with another file retires the row of that code and writes a
-- new one; the row never moves to the new file.
select tests.act_as_postgres();
select set_config('tests.f02', (select id::text from public.catalog_photos where import_key = 'F02' and deleted_at is null), true);
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
select set_config('tests.result4', public.admin_import_salon_catalog(tests.doc116(jsonb_build_object(
  'staff', jsonb_build_array(tests.doc116() -> 'staff' -> 0, tests.doc116() -> 'staff' -> 1 || '{"email": "iris.nova@import.test"}'),
  'photos', jsonb_build_array(
    tests.doc116() -> 'photos' -> 0 || '{"path": "2e100000-0000-4000-8000-0000000000e1/gallery/2e100000-0000-4000-8000-0000000c0009.jpg"}',
    tests.doc116() -> 'photos' -> 1 || jsonb_build_object('source_hash', repeat('e', 64),
      'path', '2e100000-0000-4000-8000-0000000000e1/staff/2e100000-0000-4000-8000-00000000f002/2e100000-0000-4000-8000-0000000c0013.jpg')))
))::text, true);
select tests.act_as_postgres();
select results_eq(
  $$ select id::text = current_setting('tests.f02'), deleted_at is null, right(path, 8) from public.catalog_photos
     where import_key = 'F02' order by deleted_at is null $$,
  $$ values (true, false, '0003.jpg'), (false, true, '0013.jpg') $$,
  'the photo with a new file is a new row; the old one is retired with its file'
);
select ok(
  current_setting('tests.result4')::jsonb -> 'replaced_paths'
    ? '2e100000-0000-4000-8000-0000000000e1/staff/2e100000-0000-4000-8000-00000000f002/2e100000-0000-4000-8000-0000000c0003.jpg',
  'and the old file comes back for the tool to delete'
);

-- A photo the admin took down stays as it is when the sheet brings a new
-- file for its code (security re-check, finding C): the new file is a new
-- photo, and nothing of the one taken down comes back to be deleted.
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
select public.admin_take_down_photo(
  (select id from public.catalog_photos where import_key = 'F01' and deleted_at is null), 'Foto de outro salão no portfólio');
select set_config('tests.result5', public.admin_import_salon_catalog(tests.doc116(jsonb_build_object(
  'staff', jsonb_build_array(tests.doc116() -> 'staff' -> 0, tests.doc116() -> 'staff' -> 1 || '{"email": "iris.nova@import.test"}'),
  'photos', jsonb_build_array(
    tests.doc116() -> 'photos' -> 0 || jsonb_build_object('source_hash', repeat('f', 64),
      'path', '2e100000-0000-4000-8000-0000000000e1/gallery/2e100000-0000-4000-8000-0000000c0019.jpg'),
    tests.doc116() -> 'photos' -> 1 || jsonb_build_object('source_hash', repeat('e', 64),
      'path', '2e100000-0000-4000-8000-0000000000e1/staff/2e100000-0000-4000-8000-00000000f002/2e100000-0000-4000-8000-0000000c0013.jpg')))
))::text, true);
select tests.act_as_postgres();
select results_eq(
  $$ select right(path, 8), deleted_at is null, taken_down_at is not null from public.catalog_photos
     where import_key = 'F01' and deleted_at is null order by path $$,
  $$ values ('0009.jpg', true, true), ('0019.jpg', true, false) $$,
  'the photo taken down stays with the admin and the new file is a new photo'
);
select is(
  jsonb_array_length(current_setting('tests.result5')::jsonb -> 'replaced_paths'),
  0, 'and no file of the photo taken down comes back to be deleted'
);
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
select is(
  public.admin_get_import_state('teste-bela') -> 'photos' -> 'F01' ->> 'path',
  '2e100000-0000-4000-8000-0000000000e1/gallery/2e100000-0000-4000-8000-0000000c0019.jpg',
  'the state of the import gives the live photo of the code'
);
select public.admin_take_down_photo(
  (select id from public.catalog_photos where import_key = 'F02' and deleted_at is null), 'Rosto de cliente sem autorização');
select ok(
  tests.error_detail(format('select public.admin_import_salon_catalog(%L)', tests.doc116(jsonb_build_object(
    'staff', jsonb_build_array(tests.doc116() -> 'staff' -> 0, tests.doc116() -> 'staff' -> 1 || '{"email": "iris.nova@import.test"}'),
    'photos', jsonb_build_array(
      tests.doc116() -> 'photos' -> 1 || jsonb_build_object('source_hash', repeat('e', 64),
        'path', '2e100000-0000-4000-8000-0000000000e1/staff/2e100000-0000-4000-8000-00000000f002/2e100000-0000-4000-8000-0000000c0023.jpg')))
  )))::jsonb @> '[{"sheet": "Fotos", "row": 3, "code": "taken_down"}]'::jsonb,
  'the source of a photo taken down does not come back under another name'
);
-- With the plan activated (Botão, one place), a new professional above the
-- limit is reported on her own row (spec 010: the limit holds once Horélia
-- activates the plan). In a savepoint, so the plan of the salon stays.
savepoint plan116;
select tests.act_as_postgres();
select tests.set_plan('2e100000-0000-4000-8000-0000000000e1', 'botao');
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');
select ok(
  tests.error_detail(format('select public.admin_import_salon_catalog(%L)', tests.doc116(jsonb_build_object(
    'staff', (tests.doc116() -> 'staff') || jsonb_build_array(jsonb_build_object('key', 'P03',
      'id', '2e100000-0000-4000-8000-00000000f003', 'display_name', 'Nova', 'service_keys', '["S03"]'::jsonb,
      'source', jsonb_build_object('sheet', 'Equipe', 'row', 4))))
  )))::jsonb @> '[{"sheet": "Equipe", "row": 4, "code": "staff_limit_reached"}]'::jsonb,
  'with the plan activated, the professional above the limit is reported on her own row'
);
rollback to savepoint plan116;
select tests.act_as('2e100000-0000-4000-8000-0000000000a1');

-- Spec 009, M5: through the new function, the import of a salon never
-- edited is the import of spec 004, with the counts of what it released;
-- the function of spec 004 is no longer called by the API.
select is(
  (select array[r -> 'summary' ->> 'time_off_released', r -> 'summary' ->> 'blocks_released', (r -> 'summary' ? 'replaced_salon_edits')::text]
   from (select current_setting('tests.result')::jsonb as r) as x),
  array['0', '0', 'false'], 'the first import of a salon never edited replaces nothing and counts nothing released'
);
select ok(
  not has_function_privilege('authenticated', 'public.admin_import_catalog(jsonb, boolean)', 'execute')
    and has_function_privilege('authenticated', 'public.admin_import_salon_catalog(jsonb, boolean, boolean)', 'execute'),
  'the tool imports only through admin_import_salon_catalog'
);

select * from finish();
rollback;
