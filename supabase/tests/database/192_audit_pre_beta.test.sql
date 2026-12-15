-- The security audit before the beta (F105), note A3 (20261205122600):
-- only Horélia opens a salon (spec 010, FR-001), so an account no longer
-- runs create_establishment; and the sends of invitations by e-mail have a
-- pace (one per e-mail in a salon every 2 minutes, for everyone) and a
-- ceiling (20 by the salon in 24 hours, the admin out of it), with no
-- e-mail in the history.
begin;

select plan(31);

select tests.create_user('marta@a3.test', 'Marta Souza', '19200000-0000-4000-8000-000000000001');
select tests.create_user('adm@horelia.test', 'Admin Horélia', '19200000-0000-4000-8000-0000000000a1');
select tests.add_platform_role('19200000-0000-4000-8000-0000000000a1', 'admin');
select tests.create_user('lia@a3.test', 'Lia Link', '19200000-0000-4000-8000-000000000002');
select tests.create_client('tina@a3.test', 'Tina Antiga', '+5543990001921', '19200000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('19200000-0000-4000-8000-000000000001', '192e0000-0000-4000-8000-000000000001');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '19200000-0000-4000-8000-000000000001'),
  ('admin', '19200000-0000-4000-8000-0000000000a1'),
  ('salon', '192e0000-0000-4000-8000-000000000001');

-- Moves the sends of a salon back in time, as postgres.
create function pg_temp.age(p_salon uuid, p_by interval) returns void language sql as $$
  update public.invitations set created_at = created_at - p_by where establishment_id = p_salon;
$$;

-- ---------------------------------------------------------------------------
-- 1. Only Horélia opens a salon
-- ---------------------------------------------------------------------------

select ok(
  not has_function_privilege('authenticated', 'public.create_establishment(text, public.establishment_kind)', 'execute')
    and not has_function_privilege('anon', 'public.create_establishment(text, public.establishment_kind)', 'execute')
    and not has_function_privilege('public', 'public.create_establishment(text, public.establishment_kind)', 'execute'),
  'create_establishment is run by no role of the API'
);
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  $$ select public.create_establishment('Salão Por Conta Própria', 'salon') $$,
  '42501', 'permission denied for function create_establishment',
  'an ordinary account cannot open a salon'
);
select tests.act_as_anon();
select throws_ok(
  $$ select public.create_establishment('Salão Visitante', 'salon') $$,
  '42501', 'permission denied for function create_establishment',
  'nor can a visitor'
);
select tests.act_as(pg_temp.v('admin'));
select lives_ok(
  $$ insert into v select 'draft', d.establishment_id
     from public.admin_create_establishment_draft('Studio A Três', 'salon', 'dona@a3.test') d $$,
  'the admin still opens a draft and invites its owner'
);
select tests.act_as_postgres();
insert into v select 'owner_inv', i.id from public.invitations i where i.establishment_id = pg_temp.v('draft');

-- ---------------------------------------------------------------------------
-- 2. The pace: one send per e-mail in a salon every 2 minutes
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
insert into v select 'inv_julia', c.invitation_id
  from public.create_invitation(pg_temp.v('salon'), 'manager', 'julia@a3.test') c;
select isnt(pg_temp.v('inv_julia'), null, 'the owner invites by e-mail');
select throws_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('inv_julia')),
  'P0001', 'invitation_sent_recently', 'sending the same invitation again right away is refused'
);
select lives_ok(
  format('select * from public.create_invitation(%L, %L, %L)', pg_temp.v('salon'), 'manager', 'bruna@a3.test'),
  'another e-mail goes at once'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.invitations
   where establishment_id = pg_temp.v('salon') and email = 'julia@a3.test'),
  1, 'the refusal recorded nothing'
);
select pg_temp.age(pg_temp.v('salon'), interval '3 minutes');
select tests.act_as(pg_temp.v('marta'));
select lives_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('inv_julia')),
  'after 2 minutes it goes again'
);
insert into v select 'inv_julia2', i.replaced_by from public.invitations i where i.id = pg_temp.v('inv_julia');
-- Cancelled and invited again: the pace counts every send to the e-mail.
select tests.act_as_postgres();
update public.invitations set status = 'cancelled' where id = pg_temp.v('inv_julia2');
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select * from public.create_invitation(%L, %L, %L)', pg_temp.v('salon'), 'manager', ' Julia@A3.test '),
  'P0001', 'invitation_sent_recently', 'a new invitation to the same e-mail waits too, whatever its spelling'
);

-- The admin keeps the pace too.
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('owner_inv')),
  'P0001', 'invitation_sent_recently', 'the admin does not send the invitation of an owner twice in a row'
);
select tests.act_as_postgres();
select pg_temp.age(pg_temp.v('draft'), interval '3 minutes');
select tests.act_as(pg_temp.v('admin'));
select lives_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('owner_inv')),
  'after 2 minutes she sends it again'
);
select tests.act_as_postgres();
update public.invitations set status = 'cancelled'
where establishment_id = pg_temp.v('draft') and status = 'pending';
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  format('select * from public.admin_invite_owner(%L, %L)', pg_temp.v('draft'), 'dona@a3.test'),
  'P0001', 'invitation_sent_recently', 'nor invites the same owner again right after'
);

-- ---------------------------------------------------------------------------
-- 3. The ceiling: 20 sends by the salon in 24 hours
-- ---------------------------------------------------------------------------

select tests.act_as_postgres();
select pg_temp.age(pg_temp.v('salon'), interval '3 minutes');
-- Up to 19 sends in the last 24 hours, with the ones above.
insert into public.invitations (establishment_id, role, email, invited_by, status)
select pg_temp.v('salon'), 'manager', 'fila' || g || '@a3.test', pg_temp.v('marta'), 'cancelled'
from generate_series(1, 19 - (
  select count(*)::int from public.invitations
  where establishment_id = pg_temp.v('salon') and token_hash is null
)) g;
select is(
  (select count(*)::int from public.invitations where establishment_id = pg_temp.v('salon') and token_hash is null),
  19, 'the salon sent 19 invitations today'
);
select tests.act_as(pg_temp.v('marta'));
select lives_ok(
  format('select * from public.create_invitation(%L, %L, %L)', pg_temp.v('salon'), 'manager', 'vigesima@a3.test'),
  'the 20th goes'
);
select throws_ok(
  format('select * from public.create_invitation(%L, %L, %L)', pg_temp.v('salon'), 'manager', 'carla@a3.test'),
  'P0001', 'invitation_daily_limit', 'the 21st invitation of the day is refused'
);
select tests.act_as_postgres();
update public.invitations set status = 'pending' where id = pg_temp.v('inv_julia2');
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('inv_julia2')),
  'P0001', 'invitation_daily_limit', 'and so is sending one again'
);
select lives_ok(
  format('select * from public.create_invitation(%L, %L)', pg_temp.v('salon'), 'manager'),
  'a link sends no e-mail and is not counted'
);
select tests.act_as_postgres();
select pg_temp.age(pg_temp.v('salon'), interval '24 hours');
select tests.act_as(pg_temp.v('marta'));
select lives_ok(
  format('select * from public.create_invitation(%L, %L, %L)', pg_temp.v('salon'), 'manager', 'carla@a3.test'),
  'a day later the salon invites again'
);

-- The admin is out of the ceiling of the salon, and her sends do not count.
select tests.act_as_postgres();
select pg_temp.age(pg_temp.v('draft'), interval '3 minutes');
insert into public.invitations (establishment_id, role, email, invited_by, status)
select pg_temp.v('draft'), 'manager', 'fila' || g || '@a3.test', pg_temp.v('admin'), 'cancelled'
from generate_series(1, 20) g;
select tests.act_as(pg_temp.v('admin'));
select lives_ok(
  format('select * from public.admin_invite_owner(%L, %L)', pg_temp.v('draft'), 'dona@a3.test'),
  'with 20 sends by the salon today, the admin still invites the owner'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.invitations
   where establishment_id = pg_temp.v('draft') and issued_by_platform and status = 'pending'),
  1, 'the owner has her invitation again'
);

-- ---------------------------------------------------------------------------
-- 4. No e-mail in the history, the functions keep their grants
-- ---------------------------------------------------------------------------

select is_empty(
  $$ select action || ' ' || coalesce(new_data::text, '') from public.audit_log
     where establishment_id in (pg_temp.v('salon'), pg_temp.v('draft'))
       and (coalesce(old_data::text, '') || coalesce(new_data::text, '')) ~ '[a-z0-9]@a3\.test' $$,
  'the e-mails of the invitations are never in the history, only masked'
);
select ok(
  has_function_privilege('authenticated', 'public.create_invitation(uuid, public.membership_role, text, uuid)', 'execute')
    and has_function_privilege('authenticated', 'public.resend_invitation(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.create_invitation(uuid, public.membership_role, text, uuid)', 'execute')
    and not has_function_privilege('anon', 'public.resend_invitation(uuid)', 'execute'),
  'create_invitation and resend_invitation keep their grants'
);
select ok(
  not has_function_privilege('authenticated', 'private.check_invitation_send_limits(uuid, text, boolean)', 'execute'),
  'the check is private'
);

-- ---------------------------------------------------------------------------
-- 5. Accepting a link asks a live session (20261205122700)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
create temp table links (token text) on commit drop;
grant all on links to public;
insert into links select c.token from public.create_invitation(pg_temp.v('salon'), 'manager') c;
select tests.act_as_session('19200000-0000-4000-8000-000000000002', '192f0000-0000-4000-8000-000000000001');
select tests.end_session('192f0000-0000-4000-8000-000000000001');
select is(
  tests.error_message(format('select public.accept_invitation_link(%L)', (select token from links))),
  'session_ended', 'a session ended does not take a link'
);
select tests.act_as_session('19200000-0000-4000-8000-000000000002', '192f0000-0000-4000-8000-000000000002');
select lives_ok(
  format('select public.accept_invitation_link(%L)', (select token from links)),
  'a live session takes it'
);

-- ---------------------------------------------------------------------------
-- 6. The code of a phone stays with its account (20261205122710); the
-- refusal of another active account is in 140
-- ---------------------------------------------------------------------------

select tests.act_as('19200000-0000-4000-8000-000000000003');
select public.register_push_device('codigo-falso-000000-192', 'stg');
select tests.act_as_postgres();
select private.erase_account('19200000-0000-4000-8000-000000000003', 'admin');
select tests.act_as(pg_temp.v('marta'));
select lives_ok(
  $$ select public.register_push_device('codigo-falso-000000-192', 'stg') $$,
  'the code of a deleted account may be taken'
);
select tests.act_as_postgres();
select is(
  (select profile_id from public.push_devices where token = 'codigo-falso-000000-192'),
  pg_temp.v('marta'), 'and moves to the account that sent it'
);

-- ---------------------------------------------------------------------------
-- 7. The copy of the data brings the rest of what is hers
-- (20261205122720). The rows are written straight, with the checks of the
-- foreign keys off for these inserts only: the export reads the rows, not
-- the flows that make them.
-- ---------------------------------------------------------------------------

select tests.act_as_postgres();
set local session_replication_role = replica;
insert into public.client_merge_requests (establishment_id, unlinked_client_id, linked_client_id, profile_id, requested_by, requested_at, expires_at)
values (pg_temp.v('salon'), gen_random_uuid(), gen_random_uuid(), pg_temp.v('marta'), pg_temp.v('admin'), now(), now() + interval '7 days');
insert into public.review_reports (establishment_id, review_id, reason, note, requested_by)
values (pg_temp.v('salon'), null, 'offensive', 'Palavras ofensivas', pg_temp.v('marta')),
  (pg_temp.v('salon'), null, 'offensive', 'De outra pessoa', pg_temp.v('admin'));
insert into public.review_photo_authorizations (establishment_id, review_id, declared_by, statement_version, photo_count)
values (pg_temp.v('salon'), gen_random_uuid(), pg_temp.v('marta'), 'review-photos-1', 2);
insert into public.store_review_prompts (profile_id, last_prompted_at) values (pg_temp.v('marta'), now());
insert into public.onboarding_skips (establishment_id, profile_id, item) values (pg_temp.v('salon'), pg_temp.v('marta'), 'install');
set local session_replication_role = origin;
create temp table copy192 on commit drop as select private.account_data_export(pg_temp.v('marta')) as j;
select results_eq(
  $$ select jsonb_array_length(j -> 'client_merge_requests'), jsonb_array_length(j -> 'review_reports'),
       jsonb_array_length(j -> 'review_photo_authorizations'), j -> 'store_review_prompt' ? 'last_prompted_at',
       jsonb_array_length(j -> 'onboarding_skips')
     from copy192 $$,
  $$ values (1, 1, 1, true, 1) $$,
  'the copy has one row of each of the five, and none of another person'
);
select results_eq(
  $$ select (select array_agg(k order by k) from jsonb_object_keys(j -> 'client_merge_requests' -> 0) k),
       (select array_agg(k order by k) from jsonb_object_keys(j -> 'review_reports' -> 0) k)
     from copy192 $$,
  $$ values (array['establishment', 'expires_at', 'requested_at', 'responded_at', 'status'],
             array['created_at', 'decided_at', 'establishment', 'note', 'reason', 'status']) $$,
  'only her own fields, and of the salon only its name'
);
select is(
  (select j -> 'onboarding_skips' -> 0 ->> 'establishment' from copy192),
  (select name from public.establishments where id = pg_temp.v('salon')),
  'the salon comes by its name'
);

select * from finish();
rollback;
