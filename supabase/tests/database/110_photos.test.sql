-- Catalog photos (spec 004, US-028, FR-031 to FR-037, Q8): the limits, the
-- authorization statement on every photo (owner's decision of 26/11/2026),
-- the portfolio rule, the logo and cover kept on
-- establishments, and deleting returns the paths.
begin;

select plan(45);

select tests.create_user('ana@a.test', 'Ana Dona', '1a100000-0000-4000-8000-0000000000a1');
select tests.create_user('pri@a.test', 'Pri Profissional', '1a100000-0000-4000-8000-0000000000a2');
select tests.create_user('mia@a.test', 'Mia Gerente', '1a100000-0000-4000-8000-0000000000a3');
select tests.create_establishment('1a100000-0000-4000-8000-0000000000a1', 'Salao A', 'salon', '1a100000-0000-4000-8000-0000000000e1');
select tests.set_plan('1a100000-0000-4000-8000-0000000000e1', 'jardim');
select tests.add_member('1a100000-0000-4000-8000-0000000000e1', '1a100000-0000-4000-8000-0000000000a2', 'professional');
select tests.add_member('1a100000-0000-4000-8000-0000000000e1', '1a100000-0000-4000-8000-0000000000a3', 'manager');
select tests.add_staff('1a100000-0000-4000-8000-0000000000e1', 'Pri', '1a100000-0000-4000-8000-0000000000a2', true, '1a100000-0000-4000-8000-00000000f001');
select tests.add_staff('1a100000-0000-4000-8000-0000000000e1', 'Lu', null, true, '1a100000-0000-4000-8000-00000000f002');
select tests.add_service('1a100000-0000-4000-8000-0000000000e1', 'cabelo-corte', 'Corte', 9000, 60, '1a100000-0000-4000-8000-0000000005a1');
select tests.add_service('1a100000-0000-4000-8000-0000000000e1', 'cabelo-escova', 'Escova', 7000, 45, '1a100000-0000-4000-8000-0000000005a2');
select tests.add_staff_service('1a100000-0000-4000-8000-00000000f001', '1a100000-0000-4000-8000-0000000005a1');

-- A photo document: the area follows the kind; the file name is random;
-- the statement comes by default (a test drops it with "authorization": null).
create function tests.photo110(p_kind text, p_fields jsonb default '{}')
returns jsonb
language sql
as $$
  select jsonb_build_object(
    'kind', p_kind,
    'path', '1a100000-0000-4000-8000-0000000000e1/' || case p_kind
      when 'logo' then 'brand' when 'cover' then 'brand' when 'gallery' then 'gallery'
      when 'service' then 'services'
      else 'staff/' || coalesce(p_fields ->> 'staff_member_id', '1a100000-0000-4000-8000-00000000f001')
    end || '/' || gen_random_uuid() || '.jpg',
    'width', 2048, 'height', 1365, 'byte_size', 480000,
    'authorization', jsonb_build_object('statement_version', '2026-11')
  ) || p_fields;
$$;
grant execute on function tests.photo110(text, jsonb) to authenticated;

select tests.act_as('1a100000-0000-4000-8000-0000000000a1');

-- Logo and cover keep establishments up to date (R11).
select lives_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('cover', '{"id": "1a100000-0000-4000-8000-0000000c0001", "description": "Fachada do salão"}')),
  'the owner publishes the cover'
);
select is(
  (select cover_path from public.establishments where id = '1a100000-0000-4000-8000-0000000000e1'),
  (select path from public.catalog_photos where id = '1a100000-0000-4000-8000-0000000c0001'),
  'the cover path of the salon follows the photo'
);
select set_config('tests.old_cover', (select path from public.catalog_photos where id = '1a100000-0000-4000-8000-0000000c0001'), true);
select is(
  (select replaced_paths from public.add_photo('1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('cover', '{"id": "1a100000-0000-4000-8000-0000000c0002"}'))),
  array[current_setting('tests.old_cover'), replace(current_setting('tests.old_cover'), '.jpg', '.sm.jpg')],
  'a new cover replaces the old one and returns both of its files'
);
select is(
  (select cover_path from public.establishments where id = '1a100000-0000-4000-8000-0000000000e1'),
  (select path from public.catalog_photos where id = '1a100000-0000-4000-8000-0000000c0002'),
  'the salon shows the new cover'
);
select throws_ok(
  $$ update public.establishments set logo_path = '1a100000-0000-4000-8000-0000000000e1/brand/x.jpg'
     where id = '1a100000-0000-4000-8000-0000000000e1' $$,
  '42501', null, 'the owner no longer edits logo_path directly'
);

-- Paths: the area of the kind, inside the salon, random name (FR-038).
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('logo') || '{"path": "1a100000-0000-4000-8000-0000000000e1/gallery/1a100000-0000-4000-8000-000000000001.jpg"}'),
  'P0001', 'invalid_media_path', 'a logo outside brand/ is refused'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('gallery') || '{"path": "1a200000-0000-4000-8000-0000000000e1/gallery/1a100000-0000-4000-8000-000000000001.jpg"}'),
  'P0001', 'invalid_media_path', 'a path of another salon is refused'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('gallery') || '{"path": "1a100000-0000-4000-8000-0000000000e1/gallery/minha-foto.jpg"}'),
  'P0001', 'invalid_media_path', 'a guessable file name is refused'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('gallery') || '{"path": "1a100000-0000-4000-8000-0000000000e1/gallery/------------------------------------.jpg"}'),
  'P0001', 'invalid_media_path', 'and so is a name of 36 hyphens (security re-check, finding F)'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('gallery', '{"width": 4000}')),
  'P0001', 'invalid_media_path', 'a large version above 2048 px is refused'
);

select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('cover') || jsonb_build_object('path', current_setting('tests.old_cover'))),
  'P0001', 'invalid_media_path', 'a file another photo used is never a new photo'
);

-- Gallery: at most 12 live photos (Q8d).
select lives_ok(
  format('select public.add_photo(%L, tests.photo110(%L)) from generate_series(1, 12)', '1a100000-0000-4000-8000-0000000000e1', 'gallery'),
  'the gallery takes twelve photos'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1', tests.photo110('gallery')),
  'P0001', 'photo_limit_reached', 'the thirteenth is refused'
);
select is(
  tests.error_detail(format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1', tests.photo110('gallery'))),
  'gallery',
  'the refusal names the kind'
);
select set_config('tests.gallery_one', (select id::text from public.catalog_photos where kind = 'gallery' order by position limit 1), true);
select set_config('tests.gallery_one_path', (select path from public.catalog_photos where id = current_setting('tests.gallery_one')::uuid), true);
select is(
  public.delete_photo(current_setting('tests.gallery_one')::uuid),
  array[current_setting('tests.gallery_one_path'), replace(current_setting('tests.gallery_one_path'), '.jpg', '.sm.jpg')],
  'deleting returns both files to delete from the Storage (FR-037)'
);
select lives_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1', tests.photo110('gallery')),
  'a deleted photo frees its place'
);
select is(
  (select count(*)::int from public.list_replaced_media('1a100000-0000-4000-8000-0000000000e1')),
  4,
  'the clean-up lists the files of the deleted photos'
);

-- One photo per service.
select lives_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('service', '{"service_id": "1a100000-0000-4000-8000-0000000005a1"}')),
  'the owner publishes the photo of a service'
);
select tests.act_as_postgres();
select is(private.service_image_path('1a100000-0000-4000-8000-0000000005a1'),
  (select path from public.catalog_photos where kind = 'service' and deleted_at is null),
  'the service shows its photo');
select tests.act_as('1a100000-0000-4000-8000-0000000000a1');

-- Every photo: the statement, always (FR-035, CHK015; owner's decision of
-- 26/11/2026, every published photo).
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('staff', '{"staff_member_id": "1a100000-0000-4000-8000-00000000f002", "authorization": null}')),
  'P0001', 'photo_authorization_required', 'a photo of a professional without the statement is refused'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('portfolio', '{"staff_member_id": "1a100000-0000-4000-8000-00000000f001", "title": "Corte bob", "service_id": "1a100000-0000-4000-8000-0000000005a1", "authorization": null}')),
  'P0001', 'photo_authorization_required', 'a portfolio photo without the statement is refused'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('gallery', '{"authorization": null}')),
  'P0001', 'photo_authorization_required', 'a gallery photo without the statement is refused'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('logo', '{"authorization": {}}')),
  'P0001', 'photo_authorization_required', 'a logo without the statement version is refused'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('cover', '{"authorization": {"statement_version": "  "}}')),
  'P0001', 'photo_authorization_required', 'a cover with a blank statement is refused'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('service', '{"service_id": "1a100000-0000-4000-8000-0000000005a2", "authorization": null}')),
  'P0001', 'photo_authorization_required', 'a service photo without the statement is refused'
);
select results_eq(
  $$ select declared_by, recorded_by, source, statement_version from public.photo_authorizations
     where photo_id = '1a100000-0000-4000-8000-0000000c0001' $$,
  $$ values ('1a100000-0000-4000-8000-0000000000a1'::uuid, '1a100000-0000-4000-8000-0000000000a1'::uuid, 'app', '2026-11') $$,
  'the cover keeps its declaration too'
);
select tests.act_as('1a100000-0000-4000-8000-0000000000a2');
select lives_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('staff', '{"id": "1a100000-0000-4000-8000-0000000c0010", "staff_member_id": "1a100000-0000-4000-8000-00000000f001", "authorization": {"statement_version": "2026-11"}}')),
  'the professional publishes her own photo with the statement'
);
select results_eq(
  $$ select declared_by, recorded_by, source, statement_version from public.photo_authorizations
     where photo_id = '1a100000-0000-4000-8000-0000000c0010' $$,
  $$ values ('1a100000-0000-4000-8000-0000000000a2'::uuid, '1a100000-0000-4000-8000-0000000000a2'::uuid, 'app', '2026-11') $$,
  'the statement keeps who declared, who recorded and the version of the text'
);
-- One declaration per file, never changed (FR-035, security review 7).
select tests.act_as('1a100000-0000-4000-8000-0000000000a1');
select lives_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1', tests.photo110('staff', jsonb_build_object(
    'id', '1a100000-0000-4000-8000-0000000c0010', 'staff_member_id', '1a100000-0000-4000-8000-00000000f001',
    'path', (select path from public.catalog_photos where id = '1a100000-0000-4000-8000-0000000c0010'),
    'description', 'Pri sorrindo', 'authorization', jsonb_build_object('statement_version', '2026-12')))),
  'the owner saves the same file of the photo again'
);
select results_eq(
  $$ select declared_by, statement_version from public.photo_authorizations where photo_id = '1a100000-0000-4000-8000-0000000c0010' $$,
  $$ values ('1a100000-0000-4000-8000-0000000000a2'::uuid, '2026-11') $$,
  'the declaration of that file keeps who declared and its version'
);
-- A photo has one file for life (security re-check, finding B): a new file
-- is a new photo, so a name never comes back to a row.
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1', tests.photo110('staff', jsonb_build_object(
    'id', '1a100000-0000-4000-8000-0000000c0010', 'staff_member_id', '1a100000-0000-4000-8000-00000000f001',
    'authorization', jsonb_build_object('statement_version', '2026-12')))),
  'P0001', 'invalid_media_path', 'a new file for the same photo is refused'
);
select is(
  tests.error_detail(format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1', tests.photo110('staff', jsonb_build_object(
    'id', '1a100000-0000-4000-8000-0000000c0010', 'staff_member_id', '1a100000-0000-4000-8000-00000000f001',
    'authorization', jsonb_build_object('statement_version', '2026-12'))))),
  'path_changed',
  'the refusal says the file changed'
);
select is(
  (select count(*)::int from public.photo_authorizations where photo_id = '1a100000-0000-4000-8000-0000000c0010'),
  1,
  'so a photo keeps one declaration'
);
select tests.act_as_postgres();
select throws_ok(
  $$ update public.catalog_photos set path = replace(path, '.jpg', 'a.jpg') where id = '1a100000-0000-4000-8000-0000000c0010' $$,
  'P0001', 'invalid_media_path', 'not even postgres moves a photo to another file'
);
select tests.act_as_postgres();
select throws_ok(
  $$ update public.photo_authorizations set declared_by = '1a100000-0000-4000-8000-0000000000a1' $$,
  'P0001', 'photo_authorization_immutable', 'a declaration is never changed, not even by postgres'
);
select tests.act_as('1a100000-0000-4000-8000-0000000000a2');
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('portfolio', '{"staff_member_id": "1a100000-0000-4000-8000-00000000f001", "title": "Corte bob", "service_id": "1a100000-0000-4000-8000-0000000005a2", "authorization": {"statement_version": "2026-11"}}')),
  'P0001', 'portfolio_service_not_done', 'a portfolio photo of a service she does not do is refused'
);
select lives_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('portfolio', '{"staff_member_id": "1a100000-0000-4000-8000-00000000f001", "title": "Corte bob", "tag": "Antes e depois", "service_id": "1a100000-0000-4000-8000-0000000005a1", "authorization": {"statement_version": "2026-11"}}')),
  'a portfolio photo of a service she does is accepted'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('staff', '{"staff_member_id": "1a100000-0000-4000-8000-00000000f002", "authorization": {"statement_version": "2026-11"}}')),
  '42501', null, 'she cannot publish the photo of a colleague'
);
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1', tests.photo110('gallery')),
  '42501', null, 'nor a gallery photo'
);
-- Saving again never moves a photo (security review, finding 1): Pri
-- cannot take over the photos of Lu, who has a login too.
select tests.act_as_postgres();
select tests.create_user('lu@a.test', 'Lu Profissional', '1a100000-0000-4000-8000-0000000000a4');
select tests.add_member('1a100000-0000-4000-8000-0000000000e1', '1a100000-0000-4000-8000-0000000000a4', 'professional');
update public.staff_members set profile_id = '1a100000-0000-4000-8000-0000000000a4' where id = '1a100000-0000-4000-8000-00000000f002';
select tests.add_staff_service('1a100000-0000-4000-8000-00000000f002', '1a100000-0000-4000-8000-0000000005a1');
select tests.act_as('1a100000-0000-4000-8000-0000000000a4');
select lives_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('portfolio', '{"id": "1a100000-0000-4000-8000-0000000c0020", "staff_member_id": "1a100000-0000-4000-8000-00000000f002", "title": "Corte da Lu", "service_id": "1a100000-0000-4000-8000-0000000005a1", "authorization": {"statement_version": "2026-11"}}')),
  'Lu publishes a portfolio photo'
);
select tests.act_as('1a100000-0000-4000-8000-0000000000a2');
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('portfolio', '{"id": "1a100000-0000-4000-8000-0000000c0020", "staff_member_id": "1a100000-0000-4000-8000-00000000f001", "title": "Agora é da Pri", "service_id": "1a100000-0000-4000-8000-0000000005a1", "authorization": {"statement_version": "2026-11"}}')),
  '42501', null, 'Pri cannot rewrite the portfolio photo of Lu with her own id'
);
select tests.act_as('1a100000-0000-4000-8000-0000000000a1');
select throws_ok(
  format('select public.add_photo(%L, %L)', '1a100000-0000-4000-8000-0000000000e1',
    tests.photo110('gallery', '{"id": "1a100000-0000-4000-8000-0000000c0020"}')),
  '42501', null, 'nor does a photo change its kind'
);
select tests.act_as_postgres();
select results_eq(
  $$ select staff_member_id, title from public.catalog_photos where id = '1a100000-0000-4000-8000-0000000c0020' $$,
  $$ values ('1a100000-0000-4000-8000-00000000f002'::uuid, 'Corte da Lu') $$,
  'the photo of Lu is unchanged'
);
select tests.act_as('1a100000-0000-4000-8000-0000000000a3');
select is_empty($$ select * from public.photo_authorizations $$, 'the manager does not read the statements');
select tests.act_as_anon();
select throws_ok($$ select * from public.catalog_photos $$, '42501', null, 'visitors do not read the photos table');

select * from finish();
rollback;
