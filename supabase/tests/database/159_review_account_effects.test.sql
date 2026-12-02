-- What the deletion of the account does to the data of spec 007 (M8; FR-037,
-- FR-043, FR-044; SC-007, SC-008; CLAUDE.md, section 7, rule 12), through
-- private.erase_account of spec 003: favorites gone, reviews kept as
-- "Cliente da Horélia" without the account, the rating unchanged, photos and
-- declarations gone with both versions of each file in the queue, the
-- requests of the salons kept, the store prompt gone, all or nothing; the
-- summary and the copy before; writes after refused with account_deleted;
-- the store prompt rules; the queue for the service role only; the daily job.
begin;

select plan(48);

select tests.create_user('dona@efeitos7.test', 'Dona Efeitos', '15900000-0000-4000-8000-000000000001');
select tests.create_client('vera@efeitos7.test', 'Vera Lucia Prado', '+5543990000231', '15900000-0000-4000-8000-000000000002');
select tests.create_client('zelia@efeitos7.test', 'Zelia Moura', '+5543990000232', '15900000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('15900000-0000-4000-8000-000000000001', '159a0000-0000-4000-8000-00000000000a', 'Studio Efeitos');
select tests.create_agenda_salon('15900000-0000-4000-8000-000000000001', '159a0000-0000-4000-8000-00000000000b', 'Ateliê Efeitos');

create temp table v on commit drop as select private.local_date(now(), 'America/Sao_Paulo') as today;
create temp table appt (label text primary key, id uuid);
insert into appt
select 'vera_a', tests.add_appointment('15900000-0000-4000-8000-000000000002', tests.ref('159a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 2, '10:00'), null, null, 'completed') from v
union all
select 'vera_b', tests.add_appointment('15900000-0000-4000-8000-000000000002', tests.ref('159a0000-0000-4000-8000-00000000000b', 'bianca'),
  tests.at(today - 2, '15:00'), null, null, 'completed') from v
union all
select 'vera_c', tests.add_appointment('15900000-0000-4000-8000-000000000002', tests.ref('159a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 3, '10:00'), null, null, 'completed') from v
union all
select 'zelia', tests.add_appointment('15900000-0000-4000-8000-000000000003', tests.ref('159a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 2, '14:00'), null, null, 'completed') from v;
grant select on appt to authenticated;
create function tests.a159(p_label text) returns uuid language sql stable as $$ select id from appt where label = p_label $$;
grant execute on function tests.a159(text) to authenticated;

-- Vera: two reviews with a photo each (one of them in a salon B), a
-- favorite, a request of the salon about her review; Zelia: one review.
insert into storage.objects (bucket_id, name, owner_id, metadata)
select 'review-media', x.n, '15900000-0000-4000-8000-000000000002', '{"mimetype": "image/jpeg", "size": 900000}'
from unnest(array['eeeeeeee-0000-4000-8000-000000000001.jpg', 'eeeeeeee-0000-4000-8000-000000000001.sm.jpg',
                  'eeeeeeee-0000-4000-8000-000000000002.jpg', 'eeeeeeee-0000-4000-8000-000000000002.sm.jpg']) as x (n);
create temp table rv (label text primary key, id uuid);
grant select, insert on rv to authenticated;
grant select on rv to anon, service_role;
select tests.act_as('15900000-0000-4000-8000-000000000002');
insert into rv select 'vera_a', (public.submit_review(tests.a159('vera_a'), 5, array['result'], 'Amei',
  '[{"path": "eeeeeeee-0000-4000-8000-000000000001.jpg", "width": 1000, "height": 1000}]', true) ->> 'id')::uuid;
insert into rv select 'vera_b', (public.submit_review(tests.a159('vera_b'), 4, '{}', null,
  '[{"path": "eeeeeeee-0000-4000-8000-000000000002.jpg", "width": 1000, "height": 1000}]', true) ->> 'id')::uuid;
select public.set_favorite('159a0000-0000-4000-8000-00000000000a', true);
select public.set_favorite('159a0000-0000-4000-8000-00000000000b', true);
select tests.act_as('15900000-0000-4000-8000-000000000003');
insert into rv select 'zelia', (public.submit_review(tests.a159('zelia'), 3) ->> 'id')::uuid;
select public.set_favorite('159a0000-0000-4000-8000-00000000000a', true);
select tests.act_as('15900000-0000-4000-8000-000000000001');
select public.request_review_analysis((select id from rv where label = 'vera_a'), 'offensive');
select public.save_review_reply((select id from rv where label = 'vera_a'), 'Obrigada, Vera!');
select tests.act_as_postgres();
create function tests.r159(p_label text) returns public.reviews language sql stable
  as $$ select r.* from public.reviews r where r.id = (select id from rv where label = p_label) $$;

-- ---------------------------------------------------------------------------
-- The store prompt (FR-037; SC-007), with a fixed clock
-- ---------------------------------------------------------------------------
select tests.claims_as('15900000-0000-4000-8000-000000000002');
select is(private.claim_store_review_prompt_at((select id from rv where label = 'vera_a'), (tests.r159('vera_a')).published_at + interval '11 minutes'),
  false, 'more than 10 minutes after the send: false');
select is(private.claim_store_review_prompt_at((select id from rv where label = 'vera_a'), (tests.r159('vera_a')).published_at + interval '2 minutes'),
  true, 'a 5 sent 2 minutes ago, never asked: true');
select is(private.claim_store_review_prompt_at((select id from rv where label = 'vera_b'), (tests.r159('vera_b')).published_at + interval '3 minutes'),
  false, 'asked a moment ago: false, even for a 4 (the turn is per account)');
select is(
  (select last_prompted_at from public.store_review_prompts where profile_id = '15900000-0000-4000-8000-000000000002'),
  (tests.r159('vera_a')).published_at + interval '2 minutes', 'the turn was taken in the same step');
update public.store_review_prompts set last_prompted_at = last_prompted_at - interval '3 months' - interval '1 minute';
select is(private.claim_store_review_prompt_at((select id from rv where label = 'vera_b'), (tests.r159('vera_b')).published_at + interval '3 minutes'),
  true, 'more than 3 months after: a 4 asks again');
update public.store_review_prompts set last_prompted_at = (tests.r159('vera_b')).published_at - interval '3 months' + interval '1 day';
select is(private.claim_store_review_prompt_at((select id from rv where label = 'vera_b'), (tests.r159('vera_b')).published_at + interval '3 minutes'),
  false, 'inside the 3 months: false');
select tests.claims_as('15900000-0000-4000-8000-000000000003');
select is(private.claim_store_review_prompt_at((select id from rv where label = 'zelia'), (tests.r159('zelia')).published_at + interval '1 minute'),
  false, 'a 3: false');
select is(private.claim_store_review_prompt_at((select id from rv where label = 'vera_a'), (tests.r159('vera_a')).published_at + interval '1 minute'),
  false, 'the review of another account: false');
select tests.act_as_postgres();
select is((select count(*)::int from public.store_review_prompts where profile_id = '15900000-0000-4000-8000-000000000003'), 0,
  'and nothing is marked for her');

-- ---------------------------------------------------------------------------
-- The summary and the copy, before the deletion
-- ---------------------------------------------------------------------------
select tests.act_as('15900000-0000-4000-8000-000000000002');
select is(
  (select jsonb_build_object('live_reviews', s -> 'live_reviews', 'review_photos', s -> 'review_photos')
   from (select public.get_account_deletion_summary() as s) as x),
  '{"live_reviews": 2, "review_photos": 2}'::jsonb, 'the summary counts her live reviews and her photos'
);
select tests.act_as_postgres();
create temp table copy on commit drop as select private.account_data_export('15900000-0000-4000-8000-000000000002') as j;
select is(
  (select array_agg(f ->> 'establishment' order by f ->> 'establishment') from copy, jsonb_array_elements(j -> 'favorites') as f),
  array['Ateliê Efeitos', 'Studio Efeitos'], 'the copy has the places she keeps');
select is(
  (select r - 'published_at' - 'photos' from copy, jsonb_array_elements(j -> 'reviews') as r where r ->> 'establishment' = 'Studio Efeitos'),
  '{"establishment": "Studio Efeitos", "status": "published", "rating": 5, "highlights": ["result"], "body": "Amei",
    "services": ["Manicure"], "reply": "Obrigada, Vera!"}'::jsonb,
  'and her reviews with the situation, the rating, the highlights, the text, the services and the reply');
select is(
  (select array_agg(k order by k) from copy, jsonb_array_elements(j -> 'reviews') as r, jsonb_array_elements(r -> 'photos') as p,
     jsonb_object_keys(p) as k where r ->> 'establishment' = 'Studio Efeitos'),
  array['created_at', 'position'], 'with the list of photos, without the files');
select is(
  (select count(*)::int from copy where j::text like '%eeeeeeee-%' or j::text like '%15900000-0000-4000-8000-000000000003%'),
  0, 'no file name and nothing of another account in the copy');

-- ---------------------------------------------------------------------------
-- All or nothing (spec 003, FR-029)
-- ---------------------------------------------------------------------------
create temp table rating_before on commit drop as
select live_count, rating_sum from public.establishment_ratings where establishment_id = '159a0000-0000-4000-8000-00000000000a';
create function pg_temp.fail_deletion() returns trigger language plpgsql as $$
  begin raise exception 'test_failure_mid_deletion'; end $$;
create trigger zz_fail_deletion after update of deleted_at on public.profiles
  for each row execute function pg_temp.fail_deletion();
select throws_ok($$ select private.erase_account('15900000-0000-4000-8000-000000000002', 'admin') $$, 'P0001', 'test_failure_mid_deletion',
  'a deletion that fails in the middle raises');
select is(
  ((select count(*)::int from public.favorites where profile_id = '15900000-0000-4000-8000-000000000002'),
   (tests.r159('vera_a')).author_profile_id, (select count(*)::int from public.review_photos where review_id = (select id from rv where label = 'vera_a')))::text,
  '(2,15900000-0000-4000-8000-000000000002,1)', 'and her favorites, reviews and photos are as before');
drop trigger zz_fail_deletion on public.profiles;

-- ---------------------------------------------------------------------------
-- The deletion
-- ---------------------------------------------------------------------------
select private.erase_account('15900000-0000-4000-8000-000000000002', 'admin');
select is((select count(*)::int from public.favorites where profile_id = '15900000-0000-4000-8000-000000000002'), 0, 'her favorites are gone');
select is((select count(*)::int from public.favorites where profile_id = '15900000-0000-4000-8000-000000000003'), 1, 'not those of another account');
select is(((tests.r159('vera_a')).author_name, (tests.r159('vera_a')).author_profile_id, (tests.r159('vera_a')).request_id)::text,
  '("Cliente da Horélia",,)', 'her live review stays as "Cliente da Horélia", without her account and request');
select is(((tests.r159('vera_a')).status, (tests.r159('vera_a')).rating, (tests.r159('vera_a')).body)::text, '(published,5,Amei)',
  'with its situation, rating and text');
select is(
  (select (live_count, rating_sum)::text from public.establishment_ratings where establishment_id = '159a0000-0000-4000-8000-00000000000a'),
  (select (live_count, rating_sum)::text from rating_before), 'the rating of the salon does not change');
select is((select body from public.review_replies where review_id = (select id from rv where label = 'vera_a')), 'Obrigada, Vera!',
  'the reply of the salon stays');
select is((select count(*)::int from public.review_photos where review_id in (select id from rv where label like 'vera%')), 0, 'her photos are gone');
select is((select count(*)::int from public.review_photo_authorizations where review_id in (select id from rv where label like 'vera%')), 0,
  'and her declarations');
select is(
  (select array_agg(bucket || ':' || name order by bucket, name) from private.review_media_purges where reason = 'account_deleted'
   and name like 'eeeeeeee-0000-4000-8000-000000000001%'),
  array['review-media:eeeeeeee-0000-4000-8000-000000000001.jpg', 'review-media:eeeeeeee-0000-4000-8000-000000000001.sm.jpg'],
  'both versions of each photo go to the queue (SC-008)');
select is((select count(*)::int from public.review_reports where review_id = (select id from rv where label = 'vera_a')), 1,
  'the request of the salon stays');
select is((select count(*)::int from public.store_review_prompts where profile_id = '15900000-0000-4000-8000-000000000002'), 0,
  'the store prompt is gone');
select tests.act_as_anon();
select is(
  (select r ->> 'author_name' from jsonb_array_elements(public.get_public_place_reviews('159a0000-0000-4000-8000-00000000000a') -> 'reviews') as r
   where r ->> 'id' = (select id::text from rv where label = 'vera_a')),
  'Cliente da Horélia', 'the public read shows "Cliente da Horélia"');

-- Decision of the owner, 02/12/2026 (finding 3, option A): the reply of the
-- salon leaves the public view with her account, in the same step; the team
-- still sees it, marked as not public; an edit or a new reply after the
-- erasure is never public.
select is(position('Obrigada, Vera' in public.get_public_place_reviews('159a0000-0000-4000-8000-00000000000a')::text), 0,
  'after the erasure, no public read of visitors carries the reply to her review');
select tests.act_as('15900000-0000-4000-8000-000000000003');
select is(position('Obrigada, Vera' in public.get_public_place_reviews('159a0000-0000-4000-8000-00000000000a')::text), 0,
  'nor the public read of another account');
select tests.act_as_postgres();
create function tests.reply159(p_salon uuid, p_label text) returns jsonb language sql as $$
  select r -> 'reply' from jsonb_array_elements(public.list_salon_reviews(p_salon) -> 'reviews') as r
  where r ->> 'id' = (select id::text from rv where label = p_label) $$;
grant execute on function tests.reply159(uuid, text) to authenticated;
select tests.act_as('15900000-0000-4000-8000-000000000001');
select is(tests.reply159('159a0000-0000-4000-8000-00000000000a', 'vera_a') - 'updated_at' - 'edited',
  '{"body": "Obrigada, Vera!", "public": false, "not_public_reason": "author_account_deleted"}'::jsonb,
  'the team still sees the reply, marked as not public because the account of the author was deleted');
select is(public.save_review_reply((select id from rv where label = 'vera_a'), 'Obrigada pela visita!') -> 'reply' -> 'public',
  'false'::jsonb, 'an edit after the erasure stays not public');
select tests.act_as_anon();
select is(position('Obrigada pela visita' in public.get_public_place_reviews('159a0000-0000-4000-8000-00000000000a')::text), 0,
  'and no public read carries the edited text');
select tests.act_as('15900000-0000-4000-8000-000000000001');
select is(public.save_review_reply((select id from rv where label = 'vera_b'), 'Volte sempre ao ateliê!') -> 'reply'
    -> 'not_public_reason', '"author_account_deleted"'::jsonb,
  'a reply written after the erasure is born not public');
select tests.act_as_anon();
select is(position('Volte sempre' in public.get_public_place_reviews('159a0000-0000-4000-8000-00000000000b')::text), 0,
  'and no public read carries it');
select tests.act_as_postgres();
select is((select count(*)::int from public.notifications where kind = 'review_replied'
   and payload ->> 'review_id' = (select id::text from rv where label = 'vera_b')), 0,
  'and nobody is told about it');
select tests.act_as('15900000-0000-4000-8000-000000000001');
select public.save_review_reply((select id from rv where label = 'zelia'), 'Obrigada, Zelia!');
select tests.act_as_postgres();
create temp table zelia_reply (public_reply jsonb) on commit drop;
grant select, insert on zelia_reply to anon, authenticated;
select tests.act_as_anon();
insert into zelia_reply
select r -> 'reply'
from jsonb_array_elements(public.get_public_place_reviews('159a0000-0000-4000-8000-00000000000a') -> 'reviews') as r
where r ->> 'id' = (select id::text from rv where label = 'zelia');
select tests.act_as('15900000-0000-4000-8000-000000000001');
select is(
  ((select public_reply ->> 'body' from zelia_reply), tests.reply159('159a0000-0000-4000-8000-00000000000a', 'zelia') -> 'public')::text,
  '("Obrigada, Zelia!",true)', 'the reply to an author with her account stays public, as before');

-- Security review, finding 8: nothing in audit_log leads from her anonymous
-- reviews back to her account, nor to her visits.
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.audit_log a
   where a.record_id in (select id from rv where label like 'vera%')
     and (a.actor_id = '15900000-0000-4000-8000-000000000002'
       or coalesce(a.old_data::text, '') || coalesce(a.new_data::text, '') like '%15900000-0000-4000-8000-000000000002%'
       or coalesce(a.old_data::text, '') || coalesce(a.new_data::text, '') ~ (select string_agg(id::text, '|') from appt where label like 'vera%'))),
  0, 'no audit row about her reviews carries her account id or her visits'
);
select results_eq(
  $$ select action, actor_id, actor_capacity from public.audit_log
     where record_id = (select id from rv where label = 'vera_a') and action in ('review.created', 'review.author_erased') order by action $$,
  $$ values ('review.author_erased'::text, null::uuid, 'system'::text), ('review.created', null, 'self') $$,
  'her own send and the erasure are written without an actor id'
);

-- Writes after the deletion (FR-044).
select tests.act_as('15900000-0000-4000-8000-000000000002');
select is(
  (select count(*)::int from (values
     ($$ select public.set_favorite('159a0000-0000-4000-8000-00000000000a', true) $$),
     (format('select public.submit_review(%L, 5)', tests.a159('vera_c'))),
     (format('select public.delete_my_review(%L)', (select id from rv where label = 'vera_b'))),
     (format('select public.claim_store_review_prompt(%L)', (select id from rv where label = 'vera_b')))
   ) as c (q)
   where tests.error_message(c.q) = 'account_deleted'),
  4, 'set_favorite, submit_review, delete_my_review and claim_store_review_prompt answer account_deleted'
);

-- ---------------------------------------------------------------------------
-- The queue, for the service role only, and the daily job
-- ---------------------------------------------------------------------------
select tests.act_as('15900000-0000-4000-8000-000000000003');
select throws_ok($$ select * from public.claim_review_media_purges() $$, '42501', null, 'authenticated cannot claim the queue');
select throws_ok($$ select public.finish_review_media_purge(gen_random_uuid(), true) $$, '42501', null, 'nor finish it');
select tests.act_as_postgres();
set local role service_role;
create temp table claimed on commit drop as select * from public.claim_review_media_purges(50);
select ok((select count(*) from claimed) >= 4, 'the service role claims the files due');
select is((select count(*)::int from public.claim_review_media_purges(50)), 0, 'claimed files are not handed twice');
select public.finish_review_media_purge(c.purge_id, true) from claimed c;
select throws_ok($$ select public.finish_review_media_purge(gen_random_uuid(), false, 'Bad Code') $$, 'P0001', 'invalid_request',
  'a failure needs a short code');
reset role;
select is((select count(*)::int from private.review_media_purges where done_at is null), 0, 'finished files are done');

-- The daily job: a file without a review older than 24 hours enters the
-- queue, one of 23 hours does not.
insert into storage.objects (bucket_id, name, owner_id, metadata, created_at)
values ('review-media', 'ffffffff-0000-4000-8000-000000000001.jpg', '15900000-0000-4000-8000-000000000003', '{"size": 1}', now() - interval '25 hours'),
       ('review-media', 'ffffffff-0000-4000-8000-000000000002.jpg', '15900000-0000-4000-8000-000000000003', '{"size": 1}', now() - interval '23 hours');
select private.purge_review_media_orphans(now());
select is(
  (select array_agg(name || ':' || reason) from private.review_media_purges where name like 'ffffffff%'),
  array['ffffffff-0000-4000-8000-000000000001.jpg:orphan'], 'the job takes the file of 25 hours and leaves the one of 23');
select results_eq(
  $$ select schedule, command from cron.job where jobname = 'reviews-purge-media' $$,
  $$ values ('41 4 * * *'::text, 'select private.run_agenda_job(''reviews-purge-media'')'::text) $$,
  'the job reviews-purge-media runs every day at 4h41 UTC, through run_agenda_job'
);

select * from finish();
rollback;
