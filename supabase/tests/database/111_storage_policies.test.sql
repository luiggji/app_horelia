-- Storage policies of the catalog (spec 004, FR-038, FR-053, SC-009;
-- policies.md, "Storage"): the owner uploads in her own salon, the
-- professional only in staff/<her id>/, visitors never list, nobody
-- overwrites, and catalog-held is the admin's. Deleting is proved with
-- storage.allow_delete_query on, the switch of Supabase's guard against
-- deleting files through SQL.
begin;

select plan(38);

select tests.create_user('ana@a.test', 'Ana Dona A', '1b100000-0000-4000-8000-0000000000a1');
select tests.create_user('pri@a.test', 'Pri Profissional', '1b100000-0000-4000-8000-0000000000a2');
select tests.create_user('bob@b.test', 'Bob Dono B', '1b100000-0000-4000-8000-0000000000a3');
select tests.create_user('adm@horelia.test', 'Admin', '1b100000-0000-4000-8000-0000000000a4');
select tests.add_platform_role('1b100000-0000-4000-8000-0000000000a4', 'admin');
select tests.create_establishment('1b100000-0000-4000-8000-0000000000a1', 'Salao A', 'salon', '1b100000-0000-4000-8000-0000000000e1');
select tests.create_establishment('1b100000-0000-4000-8000-0000000000a3', 'Salao B', 'salon', '1b100000-0000-4000-8000-0000000000e2');
select tests.set_plan('1b100000-0000-4000-8000-0000000000e1', 'jardim');
select tests.add_member('1b100000-0000-4000-8000-0000000000e1', '1b100000-0000-4000-8000-0000000000a2', 'professional');
select tests.add_staff('1b100000-0000-4000-8000-0000000000e1', 'Pri', '1b100000-0000-4000-8000-0000000000a2', true, '1b100000-0000-4000-8000-00000000f001');
select tests.add_staff('1b100000-0000-4000-8000-0000000000e1', 'Lu', null, true, '1b100000-0000-4000-8000-00000000f002');

create function tests.upload111(p_bucket text, p_name text)
returns int
language sql
as $$
  select tests.affected(format('insert into storage.objects (bucket_id, name) values (%L, %L)', p_bucket, p_name));
$$;
grant execute on function tests.upload111(text, text) to authenticated, anon;
-- The same, with the metadata the Storage API declares for the file.
create function tests.upload111(p_bucket text, p_name text, p_metadata jsonb)
returns int
language sql
as $$
  select tests.affected(format(
    'insert into storage.objects (bucket_id, name, metadata) values (%L, %L, %L)', p_bucket, p_name, p_metadata
  ));
$$;
grant execute on function tests.upload111(text, text, jsonb) to authenticated;

-- The owner, in her own salon only.
select tests.act_as('1b100000-0000-4000-8000-0000000000a1');
select is(
  tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/gallery/1b100000-0000-4000-8000-000000000001.jpg'),
  1, 'the owner uploads to the gallery of her salon'
);
select is(
  tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/gallery/1b100000-0000-4000-8000-000000000001.sm.jpg'),
  1, 'and its small version'
);
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e2/gallery/1b100000-0000-4000-8000-000000000002.jpg') $$,
  '42501', null, 'she cannot upload to another salon'
);
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/gallery/minha-foto.jpg') $$,
  '42501', null, 'nor with a guessable name'
);
-- The shape of a random uuid (security re-check, finding F).
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/gallery/------------------------------------.jpg') $$,
  '42501', null, 'nor with 36 hyphens'
);
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/gallery/00000000-0000-0000-0000-000000000001.jpg') $$,
  '42501', null, 'nor with a uuid that is not random (version 4)'
);
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/gallery/1B100000-0000-4000-8000-00000000000A.jpg') $$,
  '42501', null, 'nor in upper case'
);
select throws_ok(
  $$ select tests.upload111('catalog-media', 'niches/cabelo.jpg') $$,
  '42501', null, 'nor an image of a niche'
);
select throws_ok(
  $$ select tests.upload111('catalog-held', '1b100000-0000-4000-8000-0000000000e1/gallery/1b100000-0000-4000-8000-000000000003.jpg') $$,
  '42501', null, 'nor anything in catalog-held'
);
select is(
  tests.affected($$ update storage.objects set name = name || '.x' where bucket_id = 'catalog-media' $$),
  0, 'nobody overwrites a file'
);

-- The professional, only in staff/<her id>/.
select tests.act_as('1b100000-0000-4000-8000-0000000000a2');
select is(
  tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/staff/1b100000-0000-4000-8000-00000000f001/1b100000-0000-4000-8000-000000000004.jpg'),
  1, 'the professional uploads her own photo'
);
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/staff/1b100000-0000-4000-8000-00000000f002/1b100000-0000-4000-8000-000000000005.jpg') $$,
  '42501', null, 'not in the folder of a colleague'
);
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/gallery/1b100000-0000-4000-8000-000000000006.jpg') $$,
  '42501', null, 'nor in the gallery'
);

-- Listing: the team and the admin; never the visitor nor another salon.
select is(
  (select count(*)::int from storage.objects where bucket_id = 'catalog-media'),
  3, 'the team lists the files of its salon'
);
select tests.act_as('1b100000-0000-4000-8000-0000000000a3');
select is((select count(*)::int from storage.objects where bucket_id = 'catalog-media'), 0, 'the owner of B lists nothing of A');
select tests.act_as_anon();
select is((select count(*)::int from storage.objects where bucket_id = 'catalog-media'), 0, 'visitors list nothing');

-- The admin: catalog-held and the niche images.
select tests.act_as('1b100000-0000-4000-8000-0000000000a4');
select is(
  tests.upload111('catalog-held', '1b100000-0000-4000-8000-0000000000e1/gallery/1b100000-0000-4000-8000-000000000001.jpg')
    + tests.upload111('catalog-media', 'niches/cabelo.jpg'),
  2, 'the admin moves a file to catalog-held and uploads a niche image'
);

-- A quota per owner, in files and bytes, all her salons together, closed
-- ones included (security review, finding 3; re-check, finding A): 400 files
-- and 300 MB before approval, 3,000 files and 2 GB after. A file without a
-- declared size counts as 5 MB. Ana has 3 files (15 MB); postgres adds 396
-- small ones.
select tests.act_as_postgres();
insert into storage.objects (bucket_id, name, metadata)
select 'catalog-media', '1b100000-0000-4000-8000-0000000000e1/services/' || gen_random_uuid() || '.jpg', '{"size": 1000}'
from generate_series(1, 396);
select tests.act_as('1b100000-0000-4000-8000-0000000000a1');
select is(
  tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/services/1b100000-0000-4000-8000-000000000008.jpg'),
  1, 'an owner in draft takes files up to 400'
);
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/services/1b100000-0000-4000-8000-000000000009.jpg') $$,
  '42501', null, 'and not one more'
);
select tests.act_as_postgres();
select results_eq(
  $$ select max_files, max_bytes from private.catalog_media_quota('1b100000-0000-4000-8000-0000000000a3') $$,
  $$ values (400, 314572800::bigint) $$,
  'the quota of an owner before approval'
);
select results_eq(
  $$ select files, bytes from private.catalog_media_usage('1b100000-0000-4000-8000-0000000000a1') $$,
  $$ values (400, (4 * 5242880 + 396 * 1000)::bigint) $$,
  'the usage counts every file of her salons, at its declared size'
);
select tests.complete_establishment('1b100000-0000-4000-8000-0000000000e1');
select tests.set_establishment_status('1b100000-0000-4000-8000-0000000000e1', 'approved');
select results_eq(
  $$ select max_files, max_bytes from private.catalog_media_quota('1b100000-0000-4000-8000-0000000000a1') $$,
  $$ values (3000, 2147483648::bigint) $$,
  'and once one of her salons is approved'
);

-- Bytes: Bob keeps 295 MB in his draft; a 5 MB file fits, one byte more
-- does not, whether the size comes from the upload or its content length.
insert into storage.objects (bucket_id, name, metadata)
values ('catalog-media', '1b100000-0000-4000-8000-0000000000e2/gallery/1b100000-0000-4000-8000-0000000000b1.jpg',
  jsonb_build_object('size', 314572800 - 5242880));
select tests.act_as('1b100000-0000-4000-8000-0000000000a3');
select is(
  tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e2/gallery/1b100000-0000-4000-8000-0000000000b2.jpg',
    '{"size": 5242880, "mimetype": "image/jpeg"}'),
  1, 'a file that fits the bytes left is taken'
);
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e2/gallery/1b100000-0000-4000-8000-0000000000b3.jpg',
    '{"contentLength": 1, "mimetype": "image/jpeg"}') $$,
  '42501', null, 'one byte over the quota is refused'
);

-- Closing a draft frees nothing: the files of the closed salon still count
-- for the new one, until the reconcile deletes them.
select tests.act_as_postgres();
select tests.set_establishment_status('1b100000-0000-4000-8000-0000000000e2', 'closed');
select tests.create_establishment('1b100000-0000-4000-8000-0000000000a3', 'Salao B Dois', 'salon', '1b100000-0000-4000-8000-0000000000e3');
select tests.act_as('1b100000-0000-4000-8000-0000000000a3');
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e3/gallery/1b100000-0000-4000-8000-0000000000b4.jpg',
    '{"contentLength": 1000}') $$,
  '42501', null, 'a new draft does not get the quota the closed one used'
);
select throws_ok($$ select * from public.admin_list_closed_media() $$, '42501', null, 'only the admin lists the files of closed salons');
select tests.act_as('1b100000-0000-4000-8000-0000000000a4');
select is(
  (select array_agg(name order by name) from public.admin_list_closed_media()),
  array[
    '1b100000-0000-4000-8000-0000000000e2/gallery/1b100000-0000-4000-8000-0000000000b1.jpg',
    '1b100000-0000-4000-8000-0000000000e2/gallery/1b100000-0000-4000-8000-0000000000b2.jpg'
  ],
  'the admin lists the files of closed salons for the reconcile to delete'
);
select set_config('storage.allow_delete_query', 'true', true);
select is(
  tests.affected($$ delete from storage.objects where bucket_id = 'catalog-media'
    and name in (select name from public.admin_list_closed_media()) $$),
  2, 'and deletes them'
);
select tests.act_as('1b100000-0000-4000-8000-0000000000a3');
select is(
  tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e3/gallery/1b100000-0000-4000-8000-0000000000b4.jpg',
    '{"contentLength": 1000}'),
  1, 'then the owner has room again'
);

-- Files no photo references are listed for the clean-up, after an hour.
select tests.act_as_postgres();
update storage.objects set created_at = now() - interval '2 hours'
where bucket_id = 'catalog-media' and name like '1b100000-0000-4000-8000-0000000000e1/gallery/%';
select tests.act_as('1b100000-0000-4000-8000-0000000000a4');
select is(
  (select count(*)::int from public.admin_list_unregistered_media() where name like '1b100000-0000-4000-8000-0000000000e1/gallery/%'),
  2, 'the admin lists the files older than an hour that no photo references'
);
select tests.act_as('1b100000-0000-4000-8000-0000000000a1');
select throws_ok($$ select * from public.admin_list_unregistered_media() $$, '42501', null, 'only the admin');

-- Deleting.
select set_config('storage.allow_delete_query', 'true', true);
select tests.act_as('1b100000-0000-4000-8000-0000000000a3');
select is(
  tests.affected($$ delete from storage.objects where bucket_id = 'catalog-media'
    and name like '1b100000-0000-4000-8000-0000000000e1/%' $$),
  0, 'the owner of B deletes nothing of A'
);
select tests.act_as('1b100000-0000-4000-8000-0000000000a1');
select is(
  tests.affected($$ delete from storage.objects where name like '1b100000-0000-4000-8000-0000000000e1/gallery/%' and bucket_id = 'catalog-media' $$),
  2, 'the owner deletes the files of her salon'
);

-- No silent swap of a photo (security review, finding 4): a name a photo
-- row used is never uploaded again, and a file a live photo uses is not
-- deleted; the admin is exempt.
select tests.act_as_postgres();
insert into public.catalog_photos (establishment_id, kind, staff_member_id, path, width, height, byte_size, created_by, deleted_at)
values
  ('1b100000-0000-4000-8000-0000000000e1', 'staff', '1b100000-0000-4000-8000-00000000f001',
    '1b100000-0000-4000-8000-0000000000e1/staff/1b100000-0000-4000-8000-00000000f001/1b100000-0000-4000-8000-000000000004.jpg',
    800, 800, 1000, '1b100000-0000-4000-8000-0000000000a1', null),
  ('1b100000-0000-4000-8000-0000000000e1', 'gallery', null,
    '1b100000-0000-4000-8000-0000000000e1/gallery/1b100000-0000-4000-8000-000000000001.jpg',
    800, 800, 1000, '1b100000-0000-4000-8000-0000000000a1', now());
select tests.act_as('1b100000-0000-4000-8000-0000000000a1');
select is(
  tests.affected($$ delete from storage.objects where bucket_id = 'catalog-media'
    and name = '1b100000-0000-4000-8000-0000000000e1/staff/1b100000-0000-4000-8000-00000000f001/1b100000-0000-4000-8000-000000000004.jpg' $$),
  0, 'the owner cannot delete a file a live photo uses'
);
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/gallery/1b100000-0000-4000-8000-000000000001.jpg') $$,
  '42501', null, 'nor upload again a name a deleted photo used'
);
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/gallery/1b100000-0000-4000-8000-000000000001.sm.jpg') $$,
  '42501', null, 'nor its small version'
);
select tests.act_as('1b100000-0000-4000-8000-0000000000a4');
select is(
  tests.affected($$ delete from storage.objects where bucket_id = 'catalog-media'
    and name = '1b100000-0000-4000-8000-0000000000e1/staff/1b100000-0000-4000-8000-00000000f001/1b100000-0000-4000-8000-000000000004.jpg' $$),
  1, 'the admin may, to move what she took down'
);

-- A closed salon takes no file.
select tests.act_as_postgres();
select tests.set_establishment_status('1b100000-0000-4000-8000-0000000000e1', 'closed');
select tests.act_as('1b100000-0000-4000-8000-0000000000a1');
select throws_ok(
  $$ select tests.upload111('catalog-media', '1b100000-0000-4000-8000-0000000000e1/gallery/1b100000-0000-4000-8000-000000000007.jpg') $$,
  '42501', null, 'a closed salon takes no new file'
);

select * from finish();
rollback;
