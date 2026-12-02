-- The follow-ups of the database of spec 007 (20261202140000; review of the
-- second wave, findings 2.2, 1.2 and 5.6): the request of the salon carries
-- its date in list_salon_reviews and the entry of the system stays out; a
-- reason of the admin over 300 characters is refused with reason_too_long
-- (the catalog of spec 004 keeps no upper limit); the queue of files ends
-- (invalid_item or the 20th attempt marks the row failed, a failed row is
-- never claimed again, does not wake the Edge Function, keeps its name
-- taken and survives the 30-day clean-up); the team learns before the
-- first reply that the account of the author was deleted, and the reply is
-- then saved as not public with no notice; the recreated functions keep
-- owner, security definer, search_path and grants.
begin;

select plan(45);

select tests.create_user('dona@seguimento7.test', 'Dona Seguimento', '16000000-0000-4000-8000-000000000001');
select tests.create_user('pro@seguimento7.test', 'Pro Seguimento', '16000000-0000-4000-8000-000000000002');
select tests.create_user('admin@seguimento7.test', 'Admin Seguimento', '16000000-0000-4000-8000-000000000003');
select tests.add_platform_role('16000000-0000-4000-8000-000000000003', 'admin');
select tests.create_client('rita@seguimento7.test', 'Rita Souza', '+5543990000261', '16000000-0000-4000-8000-000000000004');
select tests.create_client('tais@seguimento7.test', 'Tais Melo', '+5543990000262', '16000000-0000-4000-8000-000000000005');
select tests.create_client('sara@seguimento7.test', 'Sara Lima', '+5543990000263', '16000000-0000-4000-8000-000000000006');
select tests.create_agenda_salon('16000000-0000-4000-8000-000000000001', '160a0000-0000-4000-8000-00000000000a', 'Studio Seguimento');
select tests.link_staff_login(tests.ref('160a0000-0000-4000-8000-00000000000a', 'bianca'), '16000000-0000-4000-8000-000000000002');

-- Three visits two days ago; Rita sends a review with a photo, Tais and
-- Sara without.
create temp table appt (label text primary key, id uuid);
insert into appt
select x.label, tests.add_appointment(x.client, tests.ref('160a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(private.local_date(now(), 'America/Sao_Paulo') - 2, x.at), null, null, 'completed')
from (values ('rita', '16000000-0000-4000-8000-000000000004'::uuid, '10:00'::time),
             ('tais', '16000000-0000-4000-8000-000000000005'::uuid, '11:00'::time),
             ('sara', '16000000-0000-4000-8000-000000000006'::uuid, '14:00'::time)) as x (label, client, at);
insert into storage.objects (bucket_id, name, owner_id, metadata)
select 'review-media', x, '16000000-0000-4000-8000-000000000004', '{"mimetype": "image/jpeg", "size": 1000}'
from unnest(array['f1600000-0000-4000-8000-000000000001.jpg', 'f1600000-0000-4000-8000-000000000001.sm.jpg']) as x;
create temp table rv (label text primary key, id uuid);
grant select, insert on rv to authenticated;
grant select on appt to authenticated;
select tests.act_as('16000000-0000-4000-8000-000000000004');
insert into rv select 'rita', (public.submit_review((select id from appt where label = 'rita'), 2, '{}', 'Não gostei',
  '[{"path": "f1600000-0000-4000-8000-000000000001.jpg", "width": 100, "height": 100}]', true) ->> 'id')::uuid;
select tests.act_as('16000000-0000-4000-8000-000000000005');
insert into rv select 'tais', (public.submit_review((select id from appt where label = 'tais'), 5) ->> 'id')::uuid;
select tests.act_as('16000000-0000-4000-8000-000000000006');
insert into rv select 'sara', (public.submit_review((select id from appt where label = 'sara'), 4) ->> 'id')::uuid;
select tests.act_as_postgres();
create function tests.r160(p_label text) returns uuid language sql stable as $$ select id from rv where label = p_label $$;
grant execute on function tests.r160(text) to authenticated, anon;
-- The row of a review in list_salon_reviews, as the caller.
create function tests.row160(p_label text) returns jsonb language sql as $$
  select r from jsonb_array_elements(public.list_salon_reviews('160a0000-0000-4000-8000-00000000000a') -> 'reviews') as r
  where r ->> 'id' = tests.r160(p_label)::text $$;
grant execute on function tests.row160(text) to authenticated;

-- ===========================================================================
-- 1. The request of the salon with its date
-- ===========================================================================
select tests.act_as('16000000-0000-4000-8000-000000000001');
select public.request_review_analysis(tests.r160('rita'), 'offensive');
select tests.act_as_postgres();
-- The entry of the system on the same review, newer than the request.
insert into public.review_reports (establishment_id, review_id, reason, created_at)
values ('160a0000-0000-4000-8000-00000000000a', tests.r160('rita'), 'no_show_after_review', now() + interval '1 minute');
-- And on Sara's review, the entry of the system alone.
insert into public.review_reports (establishment_id, review_id, reason)
values ('160a0000-0000-4000-8000-00000000000a', tests.r160('sara'), 'no_show_after_review');
create temp table salon_request on commit drop as
select id, created_at from public.review_reports where review_id = tests.r160('rita') and requested_by is not null;
grant select on salon_request to authenticated;

select tests.act_as('16000000-0000-4000-8000-000000000001');
select is((select array_agg(k order by k) from jsonb_object_keys(tests.row160('rita') -> 'report') as k),
  array['created_at', 'decided_at', 'decision_reason', 'id', 'reason', 'status'],
  'the request in the row of the salon carries created_at');
select is((tests.row160('rita') -> 'report' ->> 'created_at')::timestamptz, (select created_at from salon_request),
  'created_at is the date of the request of the salon');
select is(tests.row160('rita') -> 'report' ->> 'id', (select id::text from salon_request),
  'with a newer entry of the system open on the same review, the row still shows the request of the salon');
select is(tests.row160('sara') -> 'report', 'null'::jsonb, 'a review with only the entry of the system shows no request');
select is(position('no_show_after_review' in public.list_salon_reviews('160a0000-0000-4000-8000-00000000000a')::text), 0,
  'no row of the salon carries the entry of the system');
select tests.act_as('16000000-0000-4000-8000-000000000002');
select ok(not (tests.row160('rita') ? 'report'), 'the professional gets no request, as before');

-- ===========================================================================
-- 2. The reason of the admin: at most 300 characters, refused by code
-- ===========================================================================
select tests.act_as_postgres();
create temp table photo on commit drop as select p.id from public.review_photos p where p.review_id = tests.r160('rita');
grant select on photo to authenticated;
select tests.act_as('16000000-0000-4000-8000-000000000003');
select throws_ok(format('select public.admin_take_down_review(%L, %L)', tests.r160('rita'), repeat('a', 301)),
  'P0001', 'reason_too_long', 'taking down a review with a reason of 301 characters is refused with reason_too_long');
select throws_ok(format('select public.admin_take_down_review_photo(%L, %L)', (select id from photo), repeat('a', 301)),
  'P0001', 'reason_too_long', 'so is taking down a photo');
select throws_ok(format('select public.admin_dismiss_review_report(%L, %L)', (select id from salon_request), repeat('a', 301)),
  'P0001', 'reason_too_long', 'and dismissing a request');
select throws_ok(format('select public.admin_take_down_review(%L, %L)', tests.r160('rita'), 'curto'),
  'P0001', 'reason_too_short', 'a short reason is still reason_too_short');
select throws_ok(format('select public.admin_take_down_review(%L, %L)', tests.r160('rita'), '   '),
  'P0001', 'reason_required', 'and an empty one reason_required');
select throws_ok(format('select public.admin_take_down_review(%L, %L)', gen_random_uuid(), repeat('a', 301)),
  'P0001', 'reason_too_long', 'the reason is checked before the id, as the short one');
select tests.act_as_postgres();
select is((select row(r.status, x.status)::text from public.reviews r join public.review_reports x on x.review_id = r.id
   where r.id = tests.r160('rita') and x.requested_by is not null),
  row('published', 'open')::text, 'after the refusals the review stays live and the request open');
select tests.act_as('16000000-0000-4000-8000-000000000002');
select throws_ok(format('select public.admin_take_down_review(%L, %L)', tests.r160('rita'), repeat('a', 301)),
  '42501', 'forbidden', 'someone who is not the admin still gets forbidden first');
select tests.act_as('16000000-0000-4000-8000-000000000003');
select is(char_length(public.admin_dismiss_review_report((select id from salon_request), repeat('b', 300)) -> 'report' ->> 'decision_reason'),
  300, 'a reason of exactly 300 characters is kept whole');
select is(public.admin_take_down_review_photo((select id from photo), repeat('🌸', 300)) ->> 'taken_down', 'true',
  '300 emoji are 300 characters, as the CHECK counts them: accepted');
select tests.act_as_postgres();
select is(private.moderation_reason(repeat('c', 400)), repeat('c', 400),
  'the catalog of spec 004 keeps its rule (no upper limit in private.moderation_reason)');

-- ===========================================================================
-- 3. The queue of files ends
-- ===========================================================================
-- Only the rows of this file are due.
update private.review_media_purges set next_attempt_at = now() + interval '1 year' where done_at is null;
update private.account_deletions set next_attempt_at = now() + interval '1 year';
insert into private.review_media_purges (bucket, name, reason, attempts, last_error_code, next_attempt_at)
values ('review-media', 'f1600000-0000-4000-8000-0000000000a1.jpg', 'deleted', 0, null, now() - interval '1 minute'),
       ('review-media', 'f1600000-0000-4000-8000-0000000000a2.jpg', 'deleted', 4, 'storage_5xx', now() - interval '1 minute'),
       ('review-media', 'f1600000-0000-4000-8000-0000000000a3.jpg', 'deleted', 19, 'storage_5xx', now() - interval '1 minute'),
       ('review-media', 'f1600000-0000-4000-8000-0000000000a4.jpg', 'deleted', 20, 'storage_429', now() - interval '1 minute'),
       ('review-media', 'f1600000-0000-4000-8000-0000000000a5.jpg', 'deleted', 20, null, now() - interval '1 minute');
create function tests.q160(p_n text) returns private.review_media_purges language sql as $$
  select * from private.review_media_purges where name = 'f1600000-0000-4000-8000-0000000000' || p_n || '.jpg' $$;
create temp table qid on commit drop as select substr(name, 35, 2) as n, id from private.review_media_purges where name like 'f1600000%';
grant select on qid to service_role;

set local role service_role;
create temp table claim1 on commit drop as select * from public.claim_review_media_purges(50);
reset role;
select is((select array_agg(name order by name) from claim1),
  array['f1600000-0000-4000-8000-0000000000a1.jpg', 'f1600000-0000-4000-8000-0000000000a2.jpg', 'f1600000-0000-4000-8000-0000000000a3.jpg'],
  'the claim hands out the rows with attempts left, not the ones that used their 20');
select is((select array_agg(row(attempts, last_error_code, failed_at is not null)::text order by name)
   from private.review_media_purges where name in ('f1600000-0000-4000-8000-0000000000a4.jpg', 'f1600000-0000-4000-8000-0000000000a5.jpg')),
  array[row(20, 'storage_429', true)::text, row(20, 'attempts_exhausted', true)::text],
  'a row that used its attempts without being finished is marked failed by the claim, keeping its code or attempts_exhausted');

set local role service_role;
select public.finish_review_media_purge((select purge_id from claim1 where name like '%a1.jpg'), false, 'invalid_item');
select public.finish_review_media_purge((select purge_id from claim1 where name like '%a2.jpg'), false, 'storage_5xx');
select public.finish_review_media_purge((select purge_id from claim1 where name like '%a3.jpg'), false, 'storage_5xx');
reset role;
select is((select row(failed_at is not null, done_at is null, last_error_code)::text from tests.q160('a1')),
  row(true, true, 'invalid_item')::text, 'invalid_item marks the row failed at once (not done)');
select is((select row(failed_at is null, attempts, next_attempt_at > now())::text from tests.q160('a2')),
  row(true, 5, true)::text, 'another failure with attempts left keeps the wait');
select is((select row(failed_at is not null, attempts)::text from tests.q160('a3')),
  row(true, 20)::text, 'a failure on the 20th attempt marks the row failed');

-- Everything due again: only the row with attempts left comes back.
update private.review_media_purges set next_attempt_at = now() - interval '1 minute' where name like 'f1600000%';
set local role service_role;
select is((select array_agg(name) from public.claim_review_media_purges(50)), array['f1600000-0000-4000-8000-0000000000a2.jpg'],
  'a failed row is never claimed again');
-- Finishing a failed row as failed changes nothing; as deleted, it is done.
select public.finish_review_media_purge((select id from qid where n = 'a1'), false, 'storage_5xx');
reset role;
select is((select last_error_code from tests.q160('a1')), 'storage_5xx', 'a later failure only updates the code of a failed row');
select ok((select failed_at is not null from tests.q160('a1')), 'and the row stays failed');
set local role service_role;
select public.finish_review_media_purge((select id from qid where n = 'a5'), true);
select throws_ok($$ select public.finish_review_media_purge(gen_random_uuid(), false, 'invalid_item') $$, 'P0002', 'not_found',
  'an unknown row is still not_found');
select throws_ok($$ select public.finish_review_media_purge(gen_random_uuid(), false, 'Bad Code') $$, 'P0001', 'invalid_request',
  'and a bad code still invalid_request');
reset role;
select is((select row(done_at is not null, failed_at is null, last_error_code is null)::text from tests.q160('a5')),
  row(true, true, true)::text, 'a file gone after the row was given up counts as deleted');

select ok(private.review_media_name_taken('f1600000-0000-4000-8000-0000000000a1.jpg'), 'the name of a failed file stays taken');

-- The wake of the Edge Function (the secrets in the Vault, as 093 does).
select vault.create_secret('http://127.0.0.1:54321/functions/v1/account-cleanup', 'account_cleanup_url');
select vault.create_secret('local-test-secret', 'account_cleanup_secret');
update private.review_media_purges set next_attempt_at = now() + interval '1 hour' where name = 'f1600000-0000-4000-8000-0000000000a2.jpg';
update private.review_media_purges set next_attempt_at = now() - interval '1 minute' where failed_at is not null;
select is(private.kick_account_cleanup(), null, 'failed files due do not wake the Edge Function');
update private.review_media_purges set next_attempt_at = now() - interval '1 minute' where name = 'f1600000-0000-4000-8000-0000000000a2.jpg';
select isnt(private.kick_account_cleanup(), null, 'a file with attempts left still wakes it');

-- The 30-day clean-up removes only rows done.
select private.purge_review_media_orphans(now() + interval '40 days');
select is((select array_agg(substr(name, 35, 2) order by name) from private.review_media_purges where name like 'f1600000-0000-4000-8000-0000000000a%'),
  array['a1', 'a2', 'a3', 'a4'], 'the 30-day clean-up keeps the failed rows (and the pending one) and removes the done one');
select ok((select count(*) = 3 from private.review_media_purges where name like 'f1600000%' and failed_at is not null and done_at is null),
  'the failed rows stay for the admin, never as done');

-- ===========================================================================
-- 4. The account of the author deleted before the first reply
-- ===========================================================================
select private.erase_account('16000000-0000-4000-8000-000000000005', 'admin');
select tests.act_as('16000000-0000-4000-8000-000000000001');
select is((tests.row160('rita') -> 'report' ->> 'created_at')::timestamptz, (select created_at from salon_request),
  'once decided, the request still carries the date it was made');
select is(tests.row160('tais') -> 'author_account_deleted', 'true'::jsonb,
  'before any reply, the team learns that the account of the author was deleted');
select is(tests.row160('rita') -> 'author_account_deleted', 'false'::jsonb, 'and false for an author with her account');
select is(tests.row160('tais') -> 'reply', 'null'::jsonb, 'there is no reply yet');
create temp table saved on commit drop as select public.save_review_reply(tests.r160('tais'), 'Obrigada pela visita!') as j;
select is((select (j -> 'reply') - 'updated_at' - 'edited' || jsonb_build_object('author_account_deleted', j -> 'author_account_deleted') from saved),
  '{"body": "Obrigada pela visita!", "public": false, "not_public_reason": "author_account_deleted", "author_account_deleted": true}'::jsonb,
  'save_review_reply saves it, answers it as not public and keeps the flag');
select tests.act_as('16000000-0000-4000-8000-000000000002');
select is(tests.row160('tais') -> 'author_account_deleted', 'true'::jsonb, 'the professional gets the flag too');
select tests.act_as_postgres();
select is((select count(*)::int from public.notifications where kind = 'review_replied' and payload ->> 'review_id' = tests.r160('tais')::text),
  0, 'and nobody is told');
select tests.act_as_anon();
select ok(position('author_account_deleted' in public.get_public_place_reviews('160a0000-0000-4000-8000-00000000000a')::text) = 0,
  'no public read carries the flag');
select tests.act_as('16000000-0000-4000-8000-000000000004');
select ok(not (public.get_review_context((select id from appt where label = 'rita')) -> 'review' ? 'author_account_deleted'),
  'nor the shape of the author');
select tests.act_as_postgres();

-- ===========================================================================
-- 5. Owner, security definer, empty search_path and grants
-- ===========================================================================
select is(
  (select array_agg(row(p.oid::regprocedure::text, p.proowner::regrole::text, p.prosecdef, p.proconfig::text,
     p.proacl::text, pg_get_function_result(p.oid))::text order by p.oid::regprocedure::text collate "C")
   from pg_proc p where p.oid in ('private.review_report_json(uuid)'::regprocedure,
     'private.review_json(public.reviews, text)'::regprocedure,
     'private.kick_account_cleanup()'::regprocedure,
     'public.admin_take_down_review(uuid, text)'::regprocedure,
     'public.admin_take_down_review_photo(uuid, text)'::regprocedure,
     'public.admin_dismiss_review_report(uuid, text)'::regprocedure,
     'public.claim_review_media_purges(int)'::regprocedure,
     'public.finish_review_media_purge(uuid, boolean, text)'::regprocedure)),
  array[
    row('admin_dismiss_review_report(uuid,text)', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres,authenticated=X/postgres}', 'jsonb')::text,
    row('admin_take_down_review(uuid,text)', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres,authenticated=X/postgres}', 'jsonb')::text,
    row('admin_take_down_review_photo(uuid,text)', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres,authenticated=X/postgres}', 'jsonb')::text,
    row('claim_review_media_purges(integer)', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres,service_role=X/postgres}',
      'TABLE(purge_id uuid, bucket text, name text)')::text,
    row('finish_review_media_purge(uuid,boolean,text)', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres,service_role=X/postgres}', 'void')::text,
    row('private.kick_account_cleanup()', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres}', 'bigint')::text,
    row('private.review_json(reviews,text)', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres}', 'jsonb')::text,
    row('private.review_report_json(uuid)', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres}', 'jsonb')::text],
  'the recreated functions keep signature, owner, security definer, search_path and grants'
);
select is(
  (select array_agg(row(p.oid::regprocedure::text, p.proconfig::text, p.proacl::text)::text order by p.proname)
   from pg_proc p where p.oid in ('private.review_moderation_reason(text)'::regprocedure,
     'private.review_media_purge_max_attempts()'::regprocedure)),
  array[row('private.review_media_purge_max_attempts()', '{"search_path=\"\""}', '{postgres=X/postgres}')::text,
        row('private.review_moderation_reason(text)', '{"search_path=\"\""}', '{postgres=X/postgres}')::text],
  'the new helpers only for postgres, with an empty search_path'
);
select ok(not exists (
  select 1 from information_schema.role_table_grants
  where table_schema = 'private' and table_name = 'review_media_purges' and grantee in ('anon', 'authenticated', 'service_role')),
  'the queue table stays without grants to the API roles');

select * from finish();
rollback;
