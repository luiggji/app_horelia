-- The plan of the media reconcile (spec 004, FR-037; contracts/import.md,
-- "Conferência"): what the admin tool deletes, moves to catalog-held,
-- brings back and reports, read against the photo rows. Only the admin.
begin;

select plan(6);

select tests.create_user('ana@a.test', 'Ana Dona A', '1f100000-0000-4000-8000-0000000000a1');
select tests.create_user('bob@b.test', 'Bob Dono B', '1f100000-0000-4000-8000-0000000000a2');
select tests.create_user('adm@horelia.test', 'Admin', '1f100000-0000-4000-8000-0000000000a3');
select tests.add_platform_role('1f100000-0000-4000-8000-0000000000a3', 'admin');
select tests.create_establishment('1f100000-0000-4000-8000-0000000000a1', 'Salao A', 'salon', '1f100000-0000-4000-8000-0000000000e1');
select tests.create_establishment('1f100000-0000-4000-8000-0000000000a2', 'Salao B', 'salon', '1f100000-0000-4000-8000-0000000000e2');

-- Photos of A, written as postgres: p1 published, p2 published with its
-- files in catalog-held, p3 deleted, p4 taken down with its files public,
-- p5 taken down and held, p6 published without files. One of B.
insert into public.catalog_photos (id, establishment_id, kind, path, width, height, byte_size, created_by, deleted_at, taken_down_at, taken_down_reason)
select ('1f100000-0000-4000-8000-0000000c000' || n)::uuid, '1f100000-0000-4000-8000-0000000000e1', 'gallery',
  '1f100000-0000-4000-8000-0000000000e1/gallery/1f100000-0000-4000-8000-00000000000' || n || '.jpg', 10, 10, 10,
  '1f100000-0000-4000-8000-0000000000a1',
  case when n = 3 then now() end,
  case when n in (4, 5) then now() end,
  case when n in (4, 5) then 'Foto de outro salão' end
from generate_series(1, 6) as n;
insert into public.catalog_photos (id, establishment_id, kind, path, width, height, byte_size, created_by)
values ('1f100000-0000-4000-8000-0000000c00b1', '1f100000-0000-4000-8000-0000000000e2', 'gallery',
  '1f100000-0000-4000-8000-0000000000e2/gallery/1f100000-0000-4000-8000-0000000000b1.jpg', 10, 10, 10,
  '1f100000-0000-4000-8000-0000000000a2');

-- The files: both versions of p1, p3, p4 and B's in catalog-media; of p2
-- and p5 in catalog-held; one old and one new file without a row in A; one
-- new file without a row in B; a niche image.
insert into storage.objects (bucket_id, name, created_at)
select b, '1f100000-0000-4000-8000-0000000000e1/gallery/1f100000-0000-4000-8000-00000000000' || n || v, now() - interval '3 hours'
from (values (1, 'catalog-media'), (2, 'catalog-held'), (3, 'catalog-media'), (4, 'catalog-media'), (5, 'catalog-held')) as f (n, b),
  (values ('.jpg'), ('.sm.jpg')) as x (v);
insert into storage.objects (bucket_id, name, created_at) values
  ('catalog-media', '1f100000-0000-4000-8000-0000000000e2/gallery/1f100000-0000-4000-8000-0000000000b1.jpg', now() - interval '3 hours'),
  ('catalog-media', '1f100000-0000-4000-8000-0000000000e2/gallery/1f100000-0000-4000-8000-0000000000b1.sm.jpg', now() - interval '3 hours'),
  ('catalog-media', '1f100000-0000-4000-8000-0000000000e1/gallery/1f100000-0000-4000-8000-0000000000f1.jpg', now() - interval '3 hours'),
  ('catalog-media', '1f100000-0000-4000-8000-0000000000e1/gallery/1f100000-0000-4000-8000-0000000000f2.jpg', now()),
  ('catalog-media', '1f100000-0000-4000-8000-0000000000e2/gallery/1f100000-0000-4000-8000-0000000000f3.jpg', now()),
  ('catalog-media', 'niches/cabelo.jpg', now() - interval '3 hours');

select tests.act_as('1f100000-0000-4000-8000-0000000000a1');
select throws_ok($$ select * from public.admin_plan_media_reconcile() $$, '42501', null, 'only the admin plans the reconcile');

select tests.act_as('1f100000-0000-4000-8000-0000000000a3');
select results_eq(
  $$ select action, bucket, regexp_replace(name, '^.*-', ''), reason from public.admin_plan_media_reconcile()
     where name like '1f100000-0000-4000-8000-0000000000e1/%' order by 1, 2, 3 $$,
  $$ values
       ('delete', 'catalog-media', '000000000003.jpg', 'deleted_photo'),
       ('delete', 'catalog-media', '000000000003.sm.jpg', 'deleted_photo'),
       ('delete', 'catalog-media', '0000000000f1.jpg', 'unregistered'),
       ('hold', 'catalog-media', '000000000004.jpg', 'taken_down'),
       ('hold', 'catalog-media', '000000000004.sm.jpg', 'taken_down'),
       ('missing', 'catalog-media', '000000000006.jpg', 'no_file'),
       ('missing', 'catalog-media', '000000000006.sm.jpg', 'no_file'),
       ('release', 'catalog-held', '000000000002.jpg', 'restored'),
       ('release', 'catalog-held', '000000000002.sm.jpg', 'restored') $$,
  'an open salon: deleted photos and old files without a row go, a photo taken down is held, a published one comes back, a missing file is reported'
);

-- B closes: every public file of the salon goes, with a row or not, at once.
select tests.act_as_postgres();
select tests.set_establishment_status('1f100000-0000-4000-8000-0000000000e2', 'closed');
select tests.act_as('1f100000-0000-4000-8000-0000000000a3');
select results_eq(
  $$ select action, bucket, regexp_replace(name, '^.*-', ''), reason from public.admin_plan_media_reconcile()
     where name like '1f100000-0000-4000-8000-0000000000e2/%' order by 1, 2, 3 $$,
  $$ values
       ('delete', 'catalog-media', '0000000000b1.jpg', 'closed_establishment'),
       ('delete', 'catalog-media', '0000000000b1.sm.jpg', 'closed_establishment'),
       ('delete', 'catalog-media', '0000000000f3.jpg', 'closed_establishment') $$,
  'a closed salon: all its public files go, and none is reported missing'
);
select is_empty(
  $$ select name from public.admin_plan_media_reconcile() where name like 'niches/%'
     or (name like '%00000000001%' and name like '1f100000-0000-4000-8000-0000000000e1/%')
     or name like '%0000005%' or name like '%00000f2%' $$,
  'a published photo, one held, a niche image and a new file without a row are left alone'
);
select is_empty(
  $$ select bucket, name from public.admin_list_unregistered_media()
       where name like '1f100000-0000-4000-8000-0000000000e1/%'
     union select bucket, name from public.admin_list_closed_media()
     except select bucket, name from public.admin_plan_media_reconcile() where action = 'delete' $$,
  'the plan deletes everything the two listings of the admin list'
);
select is(
  (select count(*)::int from public.admin_list_closed_media()),
  3,
  'the closed salon lists its three public files'
);

select * from finish();
rollback;
