-- Photos of a review (spec 007, M3; US-073; FR-016 to FR-019, FR-038;
-- contracts/policies.md, "Storage"): the policy of the buckets (the name,
-- the account, the brake of 18 files; the client neither reads, nor
-- changes, nor deletes; the admin reads and deletes), what submit_review
-- checks in each file, the declaration required and frozen, and the queue
-- that takes both versions out of the storage when a photo goes.
begin;

select plan(60);

select tests.create_user('dona@fotos.test', 'Dona Fotos', '15300000-0000-4000-8000-000000000001');
select tests.create_client('maria@fotos.test', 'Maria Fotos', '+5543990000171', '15300000-0000-4000-8000-000000000002');
select tests.create_client('joana@fotos.test', 'Joana Fotos', '+5543990000172', '15300000-0000-4000-8000-000000000003');
select tests.create_user('incompleta@fotos.test', 'Sem Celular', '15300000-0000-4000-8000-000000000004');
select tests.create_client('apagada@fotos.test', 'Conta Apagada', '+5543990000174', '15300000-0000-4000-8000-000000000005');
select tests.create_user('admin@fotos.test', 'Admin Fotos', '15300000-0000-4000-8000-000000000006');
select tests.add_platform_role('15300000-0000-4000-8000-000000000006', 'admin');
select tests.create_agenda_salon('15300000-0000-4000-8000-000000000001', '153a0000-0000-4000-8000-00000000000a');
select private.erase_account('15300000-0000-4000-8000-000000000005', 'admin');

create temp table appt (label text primary key, id uuid);
insert into appt
select 'one', tests.add_appointment('15300000-0000-4000-8000-000000000002', tests.ref('153a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(private.local_date(now(), 'America/Sao_Paulo') - 2, '10:00'), null, null, 'completed')
union all
select 'two', tests.add_appointment('15300000-0000-4000-8000-000000000002', tests.ref('153a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(private.local_date(now(), 'America/Sao_Paulo') - 3, '10:00'), null, null, 'completed')
union all
select 'joana', tests.add_appointment('15300000-0000-4000-8000-000000000003', tests.ref('153a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(private.local_date(now(), 'America/Sao_Paulo') - 2, '14:00'), null, null, 'completed');
grant select on appt to authenticated;
create function tests.a153(p_label text) returns uuid language sql stable as $$ select id from appt where label = p_label $$;
grant execute on function tests.a153(text) to authenticated;

-- An upload as the person acting (the policy decides).
create function tests.upload153(p_bucket text, p_name text)
returns int
language sql
as $$
  select tests.affected(format(
    'insert into storage.objects (bucket_id, name, owner_id, metadata) values (%L, %L, %L, %L)',
    p_bucket, p_name, (select auth.uid())::text, '{"mimetype": "image/jpeg", "size": 812345}'
  ));
$$;
grant execute on function tests.upload153(text, text) to authenticated, anon;
-- A file as the Storage API would leave it, written as postgres.
create function tests.file153(p_owner uuid, p_name text, p_size int default 812345, p_mime text default 'image/jpeg')
returns void
language sql
as $$
  insert into storage.objects (bucket_id, name, owner_id, metadata)
  values ('review-media', p_name, p_owner::text, jsonb_build_object('mimetype', p_mime, 'size', p_size));
$$;
create function tests.photo153(p_name text, p_width int default 1536, p_height int default 2048)
returns jsonb
language sql
immutable
as $$
  select jsonb_build_object('path', p_name, 'width', p_width, 'height', p_height, 'byte_size', 812345);
$$;
grant execute on function tests.photo153(text, int, int) to authenticated;

-- ---------------------------------------------------------------------------
-- The policy of review-media (a private bucket)
-- ---------------------------------------------------------------------------
select tests.act_as('15300000-0000-4000-8000-000000000002');
select is(tests.upload153('review-media', 'aaaaaaaa-0000-4000-8000-000000000001.jpg'), 1, 'the client uploads a photo named by a uuid v4');
select is(tests.upload153('review-media', 'aaaaaaaa-0000-4000-8000-000000000001.sm.jpg'), 1, 'and its small version');
select throws_ok($$ select tests.upload153('review-media', 'minha-foto.jpg') $$, '42501', null, 'a guessable name is refused');
select throws_ok($$ select tests.upload153('review-media', 'aaaaaaaa-0000-1000-8000-000000000001.jpg') $$, '42501', null,
  'a uuid that is not v4 is refused');
select throws_ok($$ select tests.upload153('review-media', '153a0000-0000-4000-8000-00000000000a/aaaaaaaa-0000-4000-8000-000000000002.jpg') $$,
  '42501', null, 'a folder (a salon or an account in the name) is refused');
select throws_ok($$ select tests.upload153('review-media', 'aaaaaaaa-0000-4000-8000-000000000003.png') $$, '42501', null,
  'another extension is refused');
select is((select count(*)::int from storage.objects where bucket_id = 'review-media'), 2,
  'the client reads only her own two files (her upload in progress)');
select is(tests.affected($$ update storage.objects set name = name || '.x' where bucket_id = 'review-media' $$), 0,
  'nor changes a file');
select set_config('storage.allow_delete_query', 'true', true);
select is(tests.affected($$ delete from storage.objects where bucket_id = 'review-media' $$), 0, 'nor deletes one');
select tests.act_as('15300000-0000-4000-8000-000000000005');
select throws_ok($$ select tests.upload153('review-media', 'aaaaaaaa-0000-4000-8000-000000000005.jpg') $$, '42501', null,
  'a deleted account cannot upload');
select tests.act_as('15300000-0000-4000-8000-000000000004');
select throws_ok($$ select tests.upload153('review-media', 'aaaaaaaa-0000-4000-8000-000000000006.jpg') $$, '42501', null,
  'an incomplete sign-up cannot upload');
select tests.act_as_anon();
select throws_ok($$ select tests.upload153('review-media', 'aaaaaaaa-0000-4000-8000-000000000007.jpg') $$, '42501', null,
  'visitors cannot upload');

-- The brake: 18 files without a review in 24 hours, the 19th refused.
select tests.act_as('15300000-0000-4000-8000-000000000003');
select is(
  (select sum(tests.upload153('review-media', tests.ref('15300000-0000-4000-8000-000000000003', 'f' || n)::text || '.jpg'))::int
   from generate_series(1, 17) as n),
  17, 'seventeen files of an account without a review go up'
);
select is(tests.upload153('review-media', 'bbbbbbbb-0000-4000-8000-000000000018.jpg'), 1, 'the 18th goes up');
select throws_ok($$ select tests.upload153('review-media', 'bbbbbbbb-0000-4000-8000-000000000019.jpg') $$, '42501', null,
  'the 19th in 24 hours is refused');
select tests.act_as_postgres();
update storage.objects set created_at = now() - interval '25 hours' where owner_id = '15300000-0000-4000-8000-000000000003';
select tests.act_as('15300000-0000-4000-8000-000000000003');
select is(tests.upload153('review-media', 'bbbbbbbb-0000-4000-8000-000000000020.jpg'), 1, 'files older than 24 hours do not count');

select tests.act_as('15300000-0000-4000-8000-000000000002');
select is((select count(*)::int from storage.objects where owner_id = '15300000-0000-4000-8000-000000000003'), 0,
  'another account does not read the uploads of the first');
-- The admin reads every file and deletes none (the queue does, with the
-- service role); no bucket review-held exists.
select tests.act_as('15300000-0000-4000-8000-000000000006');
select is((select count(*)::int from storage.objects where bucket_id = 'review-media'), 21, 'the admin reads every file of review-media');
select is(tests.affected($$ delete from storage.objects where bucket_id = 'review-media' $$), 0, 'and deletes none');
select is((select count(*)::int from storage.buckets where id = 'review-held'), 0, 'there is no bucket review-held');

-- ---------------------------------------------------------------------------
-- What submit_review checks in each file
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.file153('15300000-0000-4000-8000-000000000003', 'cccccccc-0000-4000-8000-000000000001.jpg');
select tests.file153('15300000-0000-4000-8000-000000000003', 'cccccccc-0000-4000-8000-000000000001.sm.jpg');
select tests.file153('15300000-0000-4000-8000-000000000002', 'cccccccc-0000-4000-8000-000000000002.jpg');
select tests.file153('15300000-0000-4000-8000-000000000002', 'cccccccc-0000-4000-8000-000000000003.jpg', 5242881);
select tests.file153('15300000-0000-4000-8000-000000000002', 'cccccccc-0000-4000-8000-000000000003.sm.jpg');
select tests.file153('15300000-0000-4000-8000-000000000002', 'cccccccc-0000-4000-8000-000000000004.jpg', 812345, 'image/png');
select tests.file153('15300000-0000-4000-8000-000000000002', 'cccccccc-0000-4000-8000-000000000004.sm.jpg');
select tests.act_as('15300000-0000-4000-8000-000000000002');
select throws_ok(
  format($$ select public.submit_review(%L, 5, '{}', null, jsonb_build_array(tests.photo153(%L)), true) $$,
    tests.a153('one'), 'cccccccc-0000-4000-8000-000000000001.jpg'),
  'P0001', 'review_photo_invalid', 'a file of another account is refused'
);
select throws_ok(
  format($$ select public.submit_review(%L, 5, '{}', null, jsonb_build_array(tests.photo153(%L)), true) $$,
    tests.a153('one'), 'cccccccc-0000-4000-8000-000000000002.jpg'),
  'P0001', 'review_photo_invalid', 'a file without its small version is refused'
);
select throws_ok(
  format($$ select public.submit_review(%L, 5, '{}', null, jsonb_build_array(tests.photo153(%L)), true) $$,
    tests.a153('one'), 'cccccccc-0000-4000-8000-000000000003.jpg'),
  'P0001', 'review_photo_invalid', 'a file above 5 MB is refused'
);
select throws_ok(
  format($$ select public.submit_review(%L, 5, '{}', null, jsonb_build_array(tests.photo153(%L)), true) $$,
    tests.a153('one'), 'cccccccc-0000-4000-8000-000000000004.jpg'),
  'P0001', 'review_photo_invalid', 'a file that is not JPEG is refused'
);
select throws_ok(
  format($$ select public.submit_review(%L, 5, '{}', null, jsonb_build_array(tests.photo153(%L, 2049, 1000)), true) $$,
    tests.a153('one'), 'aaaaaaaa-0000-4000-8000-000000000001.jpg'),
  'P0001', 'review_photo_invalid', 'a width above 2,048 is refused'
);
select throws_ok(
  format($$ select public.submit_review(%L, 5, '{}', null, jsonb_build_array(tests.photo153(%L), tests.photo153(%L), tests.photo153(%L), tests.photo153(%L)), true) $$,
    tests.a153('one'), 'aaaaaaaa-0000-4000-8000-000000000001.jpg', 'cccccccc-0000-4000-8000-000000000003.jpg',
    'cccccccc-0000-4000-8000-000000000004.jpg', 'cccccccc-0000-4000-8000-000000000002.jpg'),
  'P0001', 'review_photo_invalid', 'more than three photos are refused'
);
select throws_ok(
  format($$ select public.submit_review(%L, 5, '{}', null, jsonb_build_array(tests.photo153(%L))) $$,
    tests.a153('one'), 'aaaaaaaa-0000-4000-8000-000000000001.jpg'),
  'P0001', 'photo_authorization_required', 'a photo without the declaration is refused (FR-017)'
);

-- A valid photo: the row, its declaration, frozen.
create temp table sent on commit drop as
select public.submit_review(tests.a153('one'), 5, '{}', null,
  jsonb_build_array(tests.photo153('aaaaaaaa-0000-4000-8000-000000000001.jpg')), true) as j;
grant select on sent to authenticated;
select is(
  (select (j -> 'photos' -> 0) - 'id' from sent),
  '{"path": "aaaaaaaa-0000-4000-8000-000000000001.jpg", "small_path": "aaaaaaaa-0000-4000-8000-000000000001.sm.jpg", "width": 1536, "height": 2048, "taken_down": false}'::jsonb,
  'the review has the photo with both addresses'
);
select tests.act_as_postgres();
select results_eq(
  $$ select statement_version, photo_count::int, declared_by from public.review_photo_authorizations
     where review_id = (select (j ->> 'id')::uuid from sent) $$,
  $$ values ('review-photos-1'::text, 1, '15300000-0000-4000-8000-000000000002'::uuid) $$,
  'the declaration is kept with the version of its text, the count and the author'
);
select is((select byte_size from public.review_photos where path = 'aaaaaaaa-0000-4000-8000-000000000001.jpg'), 812345,
  'the size comes from the file the storage keeps');
select throws_ok(
  $$ update public.review_photo_authorizations set photo_count = 2 $$,
  'P0001', 'frozen_column', 'the declaration never changes'
);
select tests.act_as('15300000-0000-4000-8000-000000000002');
select throws_ok(
  format($$ select public.submit_review(%L, 5, '{}', null, jsonb_build_array(tests.photo153(%L)), true) $$,
    tests.a153('two'), 'aaaaaaaa-0000-4000-8000-000000000001.jpg'),
  'P0001', 'review_photo_name_used', 'a file already used by a review is refused'
);
select throws_ok($$ select tests.upload153('review-media', 'aaaaaaaa-0000-4000-8000-000000000001.jpg') $$, '42501', null,
  'and its name cannot be uploaded again, even after the file goes');
select tests.act_as('15300000-0000-4000-8000-000000000006');
select throws_ok($$ select tests.upload153('review-media', 'qualquer/coisa.jpg') $$, '42501', null,
  'the admin has no upload of her own in review-media (security review, note 12)');
select tests.act_as('15300000-0000-4000-8000-000000000002');

-- ---------------------------------------------------------------------------
-- The queue: replacing and deleting put both versions in it
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.file153('15300000-0000-4000-8000-000000000002', 'dddddddd-0000-4000-8000-000000000001.jpg');
select tests.file153('15300000-0000-4000-8000-000000000002', 'dddddddd-0000-4000-8000-000000000001.sm.jpg');
select tests.act_as('15300000-0000-4000-8000-000000000002');
-- The visit "two" replaces the review of the visit "one" in the same salon.
create temp table second on commit drop as
select public.submit_review(tests.a153('two'), 4, '{}', null,
  jsonb_build_array(tests.photo153('dddddddd-0000-4000-8000-000000000001.jpg')), true) as j;
grant select on second to authenticated;
select tests.act_as_postgres();
select results_eq(
  $$ select bucket, name, reason from private.review_media_purges order by bucket, name $$,
  $$ values ('review-media'::text, 'aaaaaaaa-0000-4000-8000-000000000001.jpg'::text, 'replaced'::text),
            ('review-media', 'aaaaaaaa-0000-4000-8000-000000000001.sm.jpg', 'replaced') $$,
  'the replaced review loses its photo: both versions in the queue'
);
select is((select count(*)::int from public.review_photos where path = 'aaaaaaaa-0000-4000-8000-000000000001.jpg'), 0,
  'and the photo row is gone');
select tests.act_as('15300000-0000-4000-8000-000000000002');
select public.delete_my_review((select (j ->> 'id')::uuid from second));
select tests.act_as_postgres();
select is(
  (select array_agg(name || ':' || reason order by name) from private.review_media_purges where bucket = 'review-media' and name like 'dddddddd%'),
  array['dddddddd-0000-4000-8000-000000000001.jpg:deleted', 'dddddddd-0000-4000-8000-000000000001.sm.jpg:deleted'],
  'deleting the review puts its photo in the queue as deleted'
);
select is((select count(*)::int from public.review_photo_authorizations where review_id = (select (j ->> 'id')::uuid from second)), 0,
  'and its declaration goes with it');

-- ---------------------------------------------------------------------------
-- Security review, finding 1 (FR-018): the read policy of the private
-- bucket opens a photo only while it is public, and closes it at once for
-- every way it leaves the air; the author, the team of the salon and the
-- admin read what they may, and nothing of another salon.
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_user('donab@fotos.test', 'Dona B Fotos', '15300000-0000-4000-8000-000000000007');
select tests.create_agenda_salon('15300000-0000-4000-8000-000000000007', '153a0000-0000-4000-8000-00000000000b', 'Ateliê Fotos B');
insert into appt
select 'joana2', tests.add_appointment('15300000-0000-4000-8000-000000000003', tests.ref('153a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(private.local_date(now(), 'America/Sao_Paulo') - 4, '10:00'), null, null, 'completed')
union all
select 'maria_b', tests.add_appointment('15300000-0000-4000-8000-000000000002', tests.ref('153a0000-0000-4000-8000-00000000000b', 'bianca'),
  tests.at(private.local_date(now(), 'America/Sao_Paulo') - 2, '10:00'), null, null, 'completed');
select tests.file153('15300000-0000-4000-8000-000000000003', n) from unnest(array[
  '99999999-0000-4000-8000-000000000001.jpg', '99999999-0000-4000-8000-000000000001.sm.jpg',
  '99999999-0000-4000-8000-000000000003.jpg', '99999999-0000-4000-8000-000000000003.sm.jpg']) as n;
select tests.file153('15300000-0000-4000-8000-000000000002', n) from unnest(array[
  '99999999-0000-4000-8000-000000000002.jpg', '99999999-0000-4000-8000-000000000002.sm.jpg',
  '99999999-0000-4000-8000-000000000004.jpg']) as n;
-- Who reads a file: anon, maria, joana, the owner of A, the owner of B, the admin.
create function tests.who153(p_name text) returns text language plpgsql as $$
  declare v_out text := ''; v_who uuid;
  begin
    perform tests.act_as_anon();
    v_out := (select count(*)::text from storage.objects where bucket_id = 'review-media' and name = p_name);
    foreach v_who in array array['15300000-0000-4000-8000-000000000002', '15300000-0000-4000-8000-000000000003',
      '15300000-0000-4000-8000-000000000001', '15300000-0000-4000-8000-000000000007', '15300000-0000-4000-8000-000000000006']::uuid[] loop
      perform tests.act_as(v_who);
      v_out := v_out || (select count(*)::text from storage.objects where bucket_id = 'review-media' and name = p_name);
    end loop;
    perform tests.act_as_postgres();
    return v_out;
  end $$;
grant execute on function tests.who153(text) to anon, authenticated;
create temp table vis on commit drop as select null::uuid as joana_review, null::uuid as maria_review, null::uuid as photo;
grant select, update on vis to authenticated;
select tests.act_as('15300000-0000-4000-8000-000000000003');
update vis set joana_review = (public.submit_review(tests.a153('joana'), 5, '{}', null,
  jsonb_build_array(tests.photo153('99999999-0000-4000-8000-000000000001.jpg')), true) ->> 'id')::uuid;
select tests.act_as('15300000-0000-4000-8000-000000000002');
update vis set maria_review = (public.submit_review(tests.a153('maria_b'), 4, '{}', null,
  jsonb_build_array(tests.photo153('99999999-0000-4000-8000-000000000002.jpg')), true) ->> 'id')::uuid;
select tests.act_as_postgres();
update vis set photo = (select id from public.review_photos where path = '99999999-0000-4000-8000-000000000001.jpg');

-- anon, maria, joana, owner A, owner B, admin
select is(tests.who153('99999999-0000-4000-8000-000000000001.jpg'), '111111', 'a public photo: everyone reads it');
select is(tests.who153('99999999-0000-4000-8000-000000000001.sm.jpg'), '111111', 'and its small version');
select tests.act_as('15300000-0000-4000-8000-000000000006');
select public.admin_take_down_review((select joana_review from vis), 'Foto com dados pessoais da cliente');
select is(tests.who153('99999999-0000-4000-8000-000000000001.jpg'), '001101',
  'taken down whole: closed at once to visitors, other accounts and another salon; open to the author, her salon and the admin');
select tests.act_as('15300000-0000-4000-8000-000000000006');
select public.admin_restore_review((select joana_review from vis));
select is(tests.who153('99999999-0000-4000-8000-000000000001.jpg'), '111111', 'restored: open again');
select tests.act_as('15300000-0000-4000-8000-000000000006');
select public.admin_take_down_review_photo((select photo from vis), 'Foto com dados pessoais da cliente');
select is(tests.who153('99999999-0000-4000-8000-000000000001.sm.jpg'), '001101', 'a photo taken down alone: closed the same way');
select tests.act_as('15300000-0000-4000-8000-000000000006');
select public.admin_restore_review_photo((select photo from vis));
select is(tests.who153('99999999-0000-4000-8000-000000000001.sm.jpg'), '111111', 'restored: open again');
update public.appointments set status = 'no_show' where id = tests.a153('joana');
select is(tests.who153('99999999-0000-4000-8000-000000000001.jpg'), '001001',
  'cancelled by a no show: only the author and the admin (out of the list of the salon)');
update public.appointments set status = 'completed' where id = tests.a153('joana');
select is(tests.who153('99999999-0000-4000-8000-000000000001.jpg'), '111111', 'the no show corrected: open again');
select tests.set_establishment_status('153a0000-0000-4000-8000-00000000000a', 'suspended');
select is(tests.who153('99999999-0000-4000-8000-000000000001.jpg'), '001101', 'the salon suspended: closed to the public');
update public.establishments set status = 'approved' where id = '153a0000-0000-4000-8000-00000000000a';
select is(tests.who153('99999999-0000-4000-8000-000000000001.jpg'), '111111', 'the salon approved again: open again');
-- Replaced by a newer review of the author in the same salon.
select tests.act_as('15300000-0000-4000-8000-000000000003');
select public.submit_review(tests.a153('joana2'), 4, '{}', null,
  jsonb_build_array(tests.photo153('99999999-0000-4000-8000-000000000003.jpg')), true);
select is(tests.who153('99999999-0000-4000-8000-000000000001.jpg'), '001001',
  'replaced: the old photo is closed to all but its uploader and the admin until the queue deletes it');
select is(tests.who153('99999999-0000-4000-8000-000000000003.jpg'), '111111', 'the new one is public');
-- Deleted by the author, in the salon B.
select is(tests.who153('99999999-0000-4000-8000-000000000002.jpg'), '111111', 'the photo of the salon B is public');
select tests.set_establishment_status('153a0000-0000-4000-8000-00000000000b', 'closed');
select is(tests.who153('99999999-0000-4000-8000-000000000002.jpg'), '010011',
  'the salon closed: closed to the public; open to the uploader, the team of that salon and the admin');
select tests.act_as('15300000-0000-4000-8000-000000000002');
select public.delete_my_review((select maria_review from vis));
select is(tests.who153('99999999-0000-4000-8000-000000000002.jpg'), '010001',
  'deleted by the author: closed to all but its uploader and the admin');
-- An upload with no review (an orphan).
select is(tests.who153('99999999-0000-4000-8000-000000000004.jpg'), '010001', 'an upload with no review: only its uploader and the admin');

-- ---------------------------------------------------------------------------
-- Security review, finding 2: a name that was used and deleted, or whose
-- files wait for a delete, never comes back, by submit_review nor by upload.
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
insert into appt select 'joana3', tests.add_appointment('15300000-0000-4000-8000-000000000003',
  tests.ref('153a0000-0000-4000-8000-00000000000a', 'bianca'), tests.at(private.local_date(now(), 'America/Sao_Paulo') - 5, '10:00'),
  null, null, 'completed');
select tests.file153('15300000-0000-4000-8000-000000000003', '88888888-0000-4000-8000-000000000001.jpg');
select tests.file153('15300000-0000-4000-8000-000000000003', '88888888-0000-4000-8000-000000000001.sm.jpg');
select tests.act_as('15300000-0000-4000-8000-000000000003');
create temp table again on commit drop as
select (public.submit_review(tests.a153('joana3'), 4, '{}', null,
  jsonb_build_array(tests.photo153('88888888-0000-4000-8000-000000000001.jpg')), true) ->> 'id')::uuid as review_id;
grant select on again to authenticated;
select public.delete_my_review((select review_id from again));
select throws_ok(
  format($$ select public.submit_review(%L, 4, '{}', null, jsonb_build_array(tests.photo153(%L)), true) $$,
    tests.a153('joana3'), '88888888-0000-4000-8000-000000000001.jpg'),
  'P0001', 'review_photo_name_used', 'deleted and sent again with the same name: refused while its files wait for the delete');
select throws_ok($$ select tests.upload153('review-media', '88888888-0000-4000-8000-000000000001.jpg') $$, '42501', null,
  'and the name cannot be uploaded again');
select tests.act_as_postgres();
update private.review_media_purges set done_at = now() where name like '88888888-%';
select tests.act_as('15300000-0000-4000-8000-000000000003');
select throws_ok(
  format($$ select public.submit_review(%L, 4, '{}', null, jsonb_build_array(tests.photo153(%L)), true) $$,
    tests.a153('joana3'), '88888888-0000-4000-8000-000000000001.jpg'),
  'P0001', 'review_photo_name_used', 'nor after its files are gone (the name is retired)');
select throws_ok($$ select tests.upload153('review-media', '88888888-0000-4000-8000-000000000001.sm.jpg') $$, '42501', null,
  'nor uploaded, in either version');
-- An orphan file whose delete is pending is not accepted either.
select tests.act_as_postgres();
select tests.file153('15300000-0000-4000-8000-000000000003', '77777777-0000-4000-8000-000000000001.jpg');
select tests.file153('15300000-0000-4000-8000-000000000003', '77777777-0000-4000-8000-000000000001.sm.jpg');
update storage.objects set created_at = now() - interval '25 hours' where name like '77777777-%';
select private.purge_review_media_orphans(now());
select tests.act_as('15300000-0000-4000-8000-000000000003');
select throws_ok(
  format($$ select public.submit_review(%L, 4, '{}', null, jsonb_build_array(tests.photo153(%L)), true) $$,
    tests.a153('joana3'), '77777777-0000-4000-8000-000000000001.jpg'),
  'P0001', 'review_photo_name_used', 'an orphan file on its way out is refused');

-- The account of the author deleted (security review, finding 1).
select tests.act_as_postgres();
select private.erase_account('15300000-0000-4000-8000-000000000003', 'admin');
select is(substr(tests.who153('99999999-0000-4000-8000-000000000003.jpg'), 1, 2) || substr(tests.who153('99999999-0000-4000-8000-000000000003.jpg'), 4, 2),
  '0000', 'the account of the author deleted: her photo closes to visitors, other accounts and the salons');

select * from finish();
rollback;
