-- Moderation (spec 004, FR-036, US-028): the admin takes a photo or a
-- service down and restores it, with a reason; the owner reads the reason
-- and cannot undo; each action is logged once.
begin;

select plan(28);

select tests.create_user('ana@a.test', 'Ana Dona', '1c100000-0000-4000-8000-0000000000a1');
select tests.create_user('adm@horelia.test', 'Admin', '1c100000-0000-4000-8000-0000000000a2');
select tests.add_platform_role('1c100000-0000-4000-8000-0000000000a2', 'admin');
select tests.create_establishment('1c100000-0000-4000-8000-0000000000a1', 'Salao A', 'salon', '1c100000-0000-4000-8000-0000000000e1');
select tests.add_service('1c100000-0000-4000-8000-0000000000e1', 'estetica-facial-outro', 'Botox facial', 30000, 60, '1c100000-0000-4000-8000-0000000005a1');
insert into public.catalog_photos (id, establishment_id, kind, path, width, height, byte_size, created_by)
values ('1c100000-0000-4000-8000-0000000c0001', '1c100000-0000-4000-8000-0000000000e1', 'logo',
  '1c100000-0000-4000-8000-0000000000e1/brand/1c100000-0000-4000-8000-0000000c0001.jpg', 800, 800, 1000,
  '1c100000-0000-4000-8000-0000000000a1');

-- Only the admin.
select tests.act_as('1c100000-0000-4000-8000-0000000000a1');
select throws_ok(
  $$ select public.admin_take_down_photo('1c100000-0000-4000-8000-0000000c0001', 'Imagem fora das regras') $$,
  '42501', null, 'the owner cannot take a photo down'
);
select throws_ok(
  $$ select public.admin_restore_service(gen_random_uuid()) $$,
  '42501', null, 'nor learn whether an id exists: the admin is checked first (finding 10)'
);

select tests.act_as('1c100000-0000-4000-8000-0000000000a2');
select throws_ok(
  $$ select public.admin_take_down_photo('1c100000-0000-4000-8000-0000000c0001', '  ') $$,
  'P0001', 'reason_required', 'the reason is required'
);
select throws_ok(
  $$ select public.admin_take_down_photo('1c100000-0000-4000-8000-0000000c0001', 'Feia') $$,
  'P0001', 'reason_too_short', 'the reason has at least 10 characters'
);
select lives_ok(
  $$ select public.admin_take_down_photo('1c100000-0000-4000-8000-0000000c0001', 'Logo com marca de terceiros') $$,
  'the admin takes the logo down'
);
select is(
  (select logo_path from public.establishments where id = '1c100000-0000-4000-8000-0000000000e1'),
  null,
  'the salon stops showing it at once'
);
select throws_ok(
  $$ select public.admin_take_down_photo('1c100000-0000-4000-8000-0000000c0001', 'Logo com marca de terceiros') $$,
  'P0001', 'already_taken_down', 'taking it down twice is refused'
);
select lives_ok(
  $$ select public.admin_take_down_service('1c100000-0000-4000-8000-0000000005a1', 'Injetável fora do escopo da Horélia') $$,
  'the admin takes a service down (US-021, scenario 10)'
);

-- The owner reads the reason and cannot undo.
select tests.act_as('1c100000-0000-4000-8000-0000000000a1');
select results_eq(
  $$ select taken_down_reason from public.services where id = '1c100000-0000-4000-8000-0000000005a1'
     union all select taken_down_reason from public.catalog_photos where id = '1c100000-0000-4000-8000-0000000c0001' $$,
  $$ values ('Injetável fora do escopo da Horélia'), ('Logo com marca de terceiros') $$,
  'the owner reads the reasons'
);
select throws_ok(
  $$ select public.admin_restore_service('1c100000-0000-4000-8000-0000000005a1') $$,
  '42501', null, 'the owner cannot restore'
);
select lives_ok(
  format('select public.save_service(%L, %L)', '1c100000-0000-4000-8000-0000000000e1', jsonb_build_object(
    'id', '1c100000-0000-4000-8000-0000000005a1', 'service_type_id', tests.type_id('estetica-facial-outro'),
    'name', 'Rejuvenescimento facial', 'price_mode', 'fixed', 'price_cents', 29000, 'duration_minutes', 60)),
  'saving the service again'
);
select isnt(
  (select taken_down_at from public.services where id = '1c100000-0000-4000-8000-0000000005a1'),
  null,
  'does not bring it back'
);
select throws_ok(
  $$ update public.services set taken_down_at = null $$,
  '42501', null, 'nor does a direct edit'
);
select throws_ok(
  $$ select public.set_service_status('1c100000-0000-4000-8000-0000000005a1', 'deleted') $$,
  'P0001', 'taken_down', 'the owner cannot delete a service taken down, to create it again (finding 5)'
);
select throws_ok(
  $$ select public.delete_photo('1c100000-0000-4000-8000-0000000c0001') $$,
  'P0001', 'taken_down', 'nor delete a photo taken down'
);

-- Restoring.
select tests.act_as('1c100000-0000-4000-8000-0000000000a2');
select lives_ok($$ select public.admin_restore_photo('1c100000-0000-4000-8000-0000000c0001') $$, 'the admin restores the logo');
select is(
  (select logo_path from public.establishments where id = '1c100000-0000-4000-8000-0000000000e1'),
  '1c100000-0000-4000-8000-0000000000e1/brand/1c100000-0000-4000-8000-0000000c0001.jpg',
  'the salon shows it again'
);
select throws_ok(
  $$ select public.admin_restore_photo('1c100000-0000-4000-8000-0000000c0001') $$,
  'P0001', 'not_taken_down', 'restoring what is not down is refused'
);
select lives_ok($$ select public.admin_restore_service('1c100000-0000-4000-8000-0000000005a1') $$, 'the admin restores the service');

-- History: once each, by the admin, with the reason.
select tests.act_as_postgres();
select results_eq(
  $$ select table_name, action, actor_capacity, reason from public.audit_log
     where establishment_id = '1c100000-0000-4000-8000-0000000000e1' and action like 'moderation.%'
     order by table_name, action desc $$,
  $$ values
       ('catalog_photos', 'moderation.taken_down', 'platform_admin', 'Logo com marca de terceiros'),
       ('catalog_photos', 'moderation.restored', 'platform_admin', null),
       ('services', 'moderation.taken_down', 'platform_admin', 'Injetável fora do escopo da Horélia'),
       ('services', 'moderation.restored', 'platform_admin', null) $$,
  'each moderation action is logged once, by the admin, with the reason'
);

-- A photo taken down is never replaced from under the admin (security
-- re-check, finding C): a new logo leaves it as it is, its files stay, and
-- restoring it afterwards brings it back retired.
select tests.act_as('1c100000-0000-4000-8000-0000000000a2');
select public.admin_take_down_photo('1c100000-0000-4000-8000-0000000c0001', 'Logo com marca de terceiros');
select tests.act_as('1c100000-0000-4000-8000-0000000000a1');
select is(
  (select replaced_paths from public.add_photo('1c100000-0000-4000-8000-0000000000e1', jsonb_build_object(
    'id', '1c100000-0000-4000-8000-0000000c0002', 'kind', 'logo',
    'path', '1c100000-0000-4000-8000-0000000000e1/brand/1c100000-0000-4000-8000-0000000c0002.jpg',
    'width', 800, 'height', 800, 'byte_size', 1000,
    'authorization', jsonb_build_object('statement_version', '2026-11')))),
  '{}'::text[],
  'a new logo does not replace the one taken down'
);
select results_eq(
  $$ select id, deleted_at is null, taken_down_at is not null from public.catalog_photos where kind = 'logo' order by id $$,
  $$ values ('1c100000-0000-4000-8000-0000000c0001'::uuid, true, true), ('1c100000-0000-4000-8000-0000000c0002'::uuid, true, false) $$,
  'both stay: the one taken down with the admin, the new one live'
);
select is(
  (select logo_path from public.establishments where id = '1c100000-0000-4000-8000-0000000000e1'),
  '1c100000-0000-4000-8000-0000000000e1/brand/1c100000-0000-4000-8000-0000000c0002.jpg',
  'the salon shows the new logo'
);
select tests.act_as_postgres();
insert into storage.objects (bucket_id, name) values
  ('catalog-media', '1c100000-0000-4000-8000-0000000000e1/brand/1c100000-0000-4000-8000-0000000c0001.jpg'),
  ('catalog-media', '1c100000-0000-4000-8000-0000000000e1/brand/1c100000-0000-4000-8000-0000000c0001.sm.jpg');
select set_config('storage.allow_delete_query', 'true', true);
select tests.act_as('1c100000-0000-4000-8000-0000000000a1');
select is(
  tests.affected($$ delete from storage.objects where bucket_id = 'catalog-media'
    and name like '1c100000-0000-4000-8000-0000000000e1/brand/1c100000-0000-4000-8000-0000000c0001%' $$),
  0, 'the owner cannot delete the files of a photo taken down'
);
select tests.act_as('1c100000-0000-4000-8000-0000000000a2');
select lives_ok(
  $$ select public.admin_restore_photo('1c100000-0000-4000-8000-0000000c0001') $$,
  'the admin restores the old logo'
);
select results_eq(
  $$ select deleted_at is not null, taken_down_at is null from public.catalog_photos where id = '1c100000-0000-4000-8000-0000000c0001' $$,
  $$ values (true, true) $$,
  'replaced while it was down, it comes back retired'
);
select is(
  (select logo_path from public.establishments where id = '1c100000-0000-4000-8000-0000000000e1'),
  '1c100000-0000-4000-8000-0000000000e1/brand/1c100000-0000-4000-8000-0000000c0002.jpg',
  'the salon keeps the new logo'
);
select ok(
  exists (select 1 from public.list_replaced_media('1c100000-0000-4000-8000-0000000000e1')
    where photo_id = '1c100000-0000-4000-8000-0000000c0001' and bucket = 'catalog-media'),
  'and the files of the old one go to the clean-up'
);

select * from finish();
rollback;
