-- Spec 003, migration 12: deleting an account (FR-028 to FR-035, SC-005,
-- SC-010; Q2, Q4; P1, P2; research R1 to R6). contracts/rpc.md, "Testes
-- pgTAP". The audit records written by a deletion are checked here, with the
-- scenario that produces them.
begin;

select plan(83);

-- ---------------------------------------------------------------------------
-- People and establishments
-- ---------------------------------------------------------------------------
select tests.create_user('dani@example.com', 'Dani Cliente', '91000000-0000-4000-8000-000000000001');
select tests.create_user('olga@example.com', 'Olga Dona', '91000000-0000-4000-8000-000000000002');
select tests.create_user('gil@example.com', 'Gil Dono', '91000000-0000-4000-8000-000000000003');
select tests.create_user('hana@example.com', 'Hana Dona', '91000000-0000-4000-8000-000000000004');
select tests.create_user('paula@example.com', 'Paula Dona', '91000000-0000-4000-8000-000000000005');
select tests.create_user('raquel@example.com', 'Raquel Dona', '91000000-0000-4000-8000-000000000006');
select tests.create_user('rita@example.com', 'Rita Dona', '91000000-0000-4000-8000-000000000007');
select tests.create_user('fred@example.com', 'Fred Pro', '91000000-0000-4000-8000-000000000008');
select tests.create_user('eva@example.com', 'Eva Apple', '91000000-0000-4000-8000-000000000009');
select tests.create_user('bob@example.com', 'Bob Dono', '91000000-0000-4000-8000-000000000010');
select tests.create_user('ivo@example.com', 'Ivo Pro', '91000000-0000-4000-8000-000000000011');

-- Dani: a client with everything an account leaves behind.
update public.profiles
set phone_e164 = '+5543900000001',
  terms_version = '2026-11-rascunho', terms_accepted_at = now(),
  privacy_version = '2026-11-rascunho', privacy_accepted_at = now()
where id = '91000000-0000-4000-8000-000000000001';
select tests.add_identity('91000000-0000-4000-8000-000000000001', 'google');
select tests.add_auth_traces('91000000-0000-4000-8000-000000000001');
insert into private.data_copy_requests (profile_id) values ('91000000-0000-4000-8000-000000000001');

-- Only owners of an establishment in review, approved or suspended.
select tests.create_establishment('91000000-0000-4000-8000-000000000002', 'Salao Olga', 'salon', '91a00000-0000-4000-8000-000000000001');
select tests.set_establishment_status('91a00000-0000-4000-8000-000000000001', 'approved');
select tests.create_establishment('91000000-0000-4000-8000-000000000003', 'Salao Gil', 'salon', '91a00000-0000-4000-8000-000000000007');
select tests.set_establishment_status('91a00000-0000-4000-8000-000000000007', 'pending_review');
select tests.create_establishment('91000000-0000-4000-8000-000000000004', 'Salao Hana', 'salon', '91a00000-0000-4000-8000-000000000008');
select tests.set_establishment_status('91a00000-0000-4000-8000-000000000008', 'suspended');

-- Paula: co-owner of S2, manager in S3, only owner of a draft (D1) and of a
-- closed one (C1), admin and support, invited by e-mail and by link.
select tests.create_establishment('91000000-0000-4000-8000-000000000005', 'Salao Paula e Raquel', 'salon', '91a00000-0000-4000-8000-000000000002');
select tests.add_member('91a00000-0000-4000-8000-000000000002', '91000000-0000-4000-8000-000000000006', 'owner');
select tests.set_establishment_status('91a00000-0000-4000-8000-000000000002', 'approved');
select tests.create_establishment('91000000-0000-4000-8000-000000000005', 'Rascunho Paula', 'studio', '91a00000-0000-4000-8000-000000000006');
select tests.create_establishment('91000000-0000-4000-8000-000000000005', 'Fechado Paula', 'studio', '91a00000-0000-4000-8000-000000000010');
select tests.set_establishment_status('91a00000-0000-4000-8000-000000000010', 'closed');

select tests.create_establishment('91000000-0000-4000-8000-000000000007', 'Studio Rita', 'studio', '91a00000-0000-4000-8000-000000000003');
select tests.set_establishment_status('91a00000-0000-4000-8000-000000000003', 'approved');
select tests.create_establishment('91000000-0000-4000-8000-000000000007', 'Espaco Rita', 'salon', '91a00000-0000-4000-8000-000000000004');
select tests.create_establishment('91000000-0000-4000-8000-000000000007', 'Antigo Rita', 'salon', '91a00000-0000-4000-8000-000000000005');

select tests.add_member('91a00000-0000-4000-8000-000000000003', '91000000-0000-4000-8000-000000000005', 'manager');
select tests.add_member('91a00000-0000-4000-8000-000000000003', '91000000-0000-4000-8000-000000000008', 'professional');

select set_config('tests.inv_s2_sent', tests.add_invitation('91a00000-0000-4000-8000-000000000002', '91000000-0000-4000-8000-000000000005', 'professional', 'xavier@example.com')::text, true);
select set_config('tests.inv_s3_accepted', tests.add_invitation('91a00000-0000-4000-8000-000000000003', '91000000-0000-4000-8000-000000000007', 'manager', 'paula@example.com')::text, true);
update public.invitations
set status = 'accepted', accepted_by = '91000000-0000-4000-8000-000000000005', accepted_at = now()
where id = current_setting('tests.inv_s3_accepted')::uuid;
select set_config('tests.inv_s4_pending', tests.add_invitation('91a00000-0000-4000-8000-000000000004', '91000000-0000-4000-8000-000000000007', 'professional', 'paula@example.com')::text, true);
select set_config('tests.inv_s4_link', tests.add_invitation('91a00000-0000-4000-8000-000000000004', '91000000-0000-4000-8000-000000000007', 'professional', null, 'tok-paula')::text, true);
update public.invitations
set status = 'awaiting_confirmation', accepted_by = '91000000-0000-4000-8000-000000000005', accepted_at = now()
where id = current_setting('tests.inv_s4_link')::uuid;
select set_config('tests.inv_s5_pending', tests.add_invitation('91a00000-0000-4000-8000-000000000005', '91000000-0000-4000-8000-000000000007', 'manager', 'paula@example.com')::text, true);
select tests.set_establishment_status('91a00000-0000-4000-8000-000000000005', 'closed');

select tests.add_platform_role('91000000-0000-4000-8000-000000000005', 'admin');
select tests.add_platform_role('91000000-0000-4000-8000-000000000005', 'support');
select tests.add_support_access('91a00000-0000-4000-8000-000000000003', '91000000-0000-4000-8000-000000000005');

-- Eva signed in with Apple.
select tests.add_identity('91000000-0000-4000-8000-000000000009', 'apple');

-- Salon B: nobody from the scenarios above.
select tests.create_establishment('91000000-0000-4000-8000-000000000010', 'Salao Bob', 'salon', '91a00000-0000-4000-8000-000000000009');
select tests.add_member('91a00000-0000-4000-8000-000000000009', '91000000-0000-4000-8000-000000000011', 'professional');
select tests.add_invitation('91a00000-0000-4000-8000-000000000009', '91000000-0000-4000-8000-000000000010', 'manager', 'ines@example.com');

create function pg_temp.salon_b_rows()
returns text
language sql
as $$
  select md5(
    coalesce((select string_agg(e::text, '|' order by e.id) from public.establishments e
              where e.id = '91a00000-0000-4000-8000-000000000009'), '')
    || coalesce((select string_agg(p::text, '|') from public.establishments_private p
              where p.establishment_id = '91a00000-0000-4000-8000-000000000009'), '')
    || coalesce((select string_agg(m::text, '|' order by m.id) from public.memberships m
              where m.establishment_id = '91a00000-0000-4000-8000-000000000009'), '')
    || coalesce((select string_agg(i::text, '|' order by i.id) from public.invitations i
              where i.establishment_id = '91a00000-0000-4000-8000-000000000009'), '')
    || coalesce((select string_agg(a::text, '|' order by a.id) from public.audit_log a
              where a.establishment_id = '91a00000-0000-4000-8000-000000000009'), '')
    || coalesce((select string_agg(o::text, '|' order by o.id) from public.organizations o
              where o.owner_profile_id = '91000000-0000-4000-8000-000000000010'), '')
    || coalesce((select string_agg(pr::text, '|' order by pr.id) from public.profiles pr
              where pr.id in ('91000000-0000-4000-8000-000000000010', '91000000-0000-4000-8000-000000000011')), '')
  );
$$;

-- ---------------------------------------------------------------------------
-- Reauthentication: only a code by e-mail of the last 10 minutes
-- ---------------------------------------------------------------------------
select tests.act_as('91000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select public.delete_my_account() $$,
  'P0001', 'reauthentication_required',
  'without a code in the token the deletion is refused'
);
select tests.act_as('91000000-0000-4000-8000-000000000001',
  jsonb_build_array(jsonb_build_object('method', 'oauth', 'timestamp', floor(extract(epoch from now()))::bigint)));
select throws_ok(
  $$ select public.delete_my_account() $$,
  'P0001', 'reauthentication_required',
  'a fresh Google sign-in is not a code by e-mail'
);
select tests.act_as('91000000-0000-4000-8000-000000000001', tests.email_code_amr(11));
select throws_ok(
  $$ select public.delete_my_account() $$,
  'P0001', 'reauthentication_required',
  'a code checked 11 minutes ago is too old'
);
select tests.act_as_postgres();
select ok(
  exists (select 1 from auth.users where id = '91000000-0000-4000-8000-000000000001')
    and (select full_name from public.profiles where id = '91000000-0000-4000-8000-000000000001') = 'Dani Cliente',
  'a refused deletion changes nothing'
);

select set_config('request.jwt.claims', json_build_object('amr', tests.email_code_amr(0, 'magiclink'))::text, true);
select ok(private.has_recent_email_code(), 'the magiclink method counts as a code by e-mail');
select set_config('request.jwt.claims', json_build_object('amr', tests.email_code_amr(0, 'email/signup'))::text, true);
select ok(private.has_recent_email_code(), 'the email/signup method counts as a code by e-mail');
-- What must not count (security review, item 12).
select set_config('request.jwt.claims', json_build_object('amr', tests.email_code_amr(0, 'recovery'))::text, true);
select ok(not private.has_recent_email_code(), 'a password recovery link is not a code for the deletion');
select set_config('request.jwt.claims', json_build_object('amr', tests.email_code_amr(0, 'email_change'))::text, true);
select ok(not private.has_recent_email_code(), 'nor an e-mail change confirmation');
select set_config('request.jwt.claims', '{"amr": [{"method": "otp", "timestamp": "99999999999"}]}', true);
select ok(not private.has_recent_email_code(), 'a timestamp written as text does not count');
select set_config('request.jwt.claims', '{"amr": {"method": "otp", "timestamp": 9999999999}}', true);
select ok(not private.has_recent_email_code(), 'an amr that is not a list does not count');
select set_config('request.jwt.claims', '{"amr": [{"method": "otp", "timestamp": 9999999999}]}', true);
select ok(not private.has_recent_email_code(), 'nor a code time far in the future');
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- A client deletes her account
-- ---------------------------------------------------------------------------
select tests.act_as('91000000-0000-4000-8000-000000000001', tests.email_code_amr(1));
select isnt(
  public.delete_my_account() ->> 'deleted_at',
  null,
  'with a recent code the account is deleted, and the time is returned'
);

select tests.act_as_postgres();
select ok(
  (select full_name is null and phone_e164 is null and terms_version is null and terms_accepted_at is null
      and privacy_version is null and privacy_accepted_at is null and deleted_at is not null
   from public.profiles where id = '91000000-0000-4000-8000-000000000001'),
  'the profile stays, anonymous, with deleted_at'
);
select is(
  (select count(*)::int from auth.users where id = '91000000-0000-4000-8000-000000000001'),
  0,
  'the login account is gone'
);
select is(
  (select count(*)::int from auth.identities where user_id = '91000000-0000-4000-8000-000000000001')
    + (select count(*)::int from auth.sessions where user_id = '91000000-0000-4000-8000-000000000001')
    + (select count(*)::int from auth.refresh_tokens where user_id = '91000000-0000-4000-8000-000000000001')
    + (select count(*)::int from auth.one_time_tokens where user_id = '91000000-0000-4000-8000-000000000001'),
  0,
  'identities, sessions, refresh tokens and pending codes are gone'
);
select is(
  (select status from private.data_copy_requests where profile_id = '91000000-0000-4000-8000-000000000001'),
  'cancelled',
  'the open request for a copy is cancelled'
);
select is(
  (select count(*)::int from auth.audit_log_entries
   where payload ->> 'actor_id' = '91000000-0000-4000-8000-000000000001'),
  2,
  'her access records wait for the daily job, so the deletion stays fast'
);
select private.purge_expired_access_logs();
select isnt(
  (select access_logs_moved_at from private.account_deletions
   where profile_id = '91000000-0000-4000-8000-000000000001'),
  null,
  'the daily job moves them and marks the deletion'
);
select results_eq(
  $$ select ip_address, action from private.deleted_account_access_logs
     where profile_id = '91000000-0000-4000-8000-000000000001' order by occurred_at $$,
  $$ values ('203.0.113.10'::inet, 'login'), ('203.0.113.11'::inet, 'token_refreshed') $$,
  'date, time, IP and action of each access are kept'
);
select ok(
  (select bool_and(l.purge_after = d.deleted_at + interval '6 months')
   from private.deleted_account_access_logs l
   join private.account_deletions d on d.profile_id = l.profile_id
   where l.profile_id = '91000000-0000-4000-8000-000000000001'),
  'for 6 months after the deletion'
);
select is(
  (select count(*)::int from auth.audit_log_entries
   where payload::text like '%dani@example.com%'
      or payload ->> 'actor_id' = '91000000-0000-4000-8000-000000000001'),
  0,
  'the Auth records with her e-mail are gone'
);
select results_eq(
  $$ select origin, analytics_status, apple_status, attempts from private.account_deletions
     where profile_id = '91000000-0000-4000-8000-000000000001' $$,
  $$ values ('app', 'pending', 'not_needed', 0) $$,
  'the deletion is recorded, with the analytics step pending'
);
select is(
  (select count(*)::int from public.profiles where full_name = 'Dani Cliente' or phone_e164 = '+5543900000001'),
  0,
  'her name and phone are found nowhere'
);

select tests.act_as('91000000-0000-4000-8000-000000000001', tests.email_code_amr(0));
select throws_ok(
  $$ select public.delete_my_account() $$,
  'P0001', 'account_deleted',
  'a token of the deleted account cannot delete again'
);
select throws_ok(
  $$ select public.get_account_deletion_summary() $$,
  'P0001', 'account_deleted',
  'nor read the summary'
);

-- Signing in again with the same e-mail creates a new, empty account.
select tests.act_as_postgres();
select tests.create_user('dani@example.com', null, '91000000-0000-4000-8000-000000000099');
select ok(
  (select full_name is null and phone_e164 is null and deleted_at is null
   from public.profiles where id = '91000000-0000-4000-8000-000000000099'),
  'a new account with the same e-mail is born empty'
);
select ok(
  (select deleted_at is not null from public.profiles where id = '91000000-0000-4000-8000-000000000001'),
  'and the old profile stays anonymous apart from it'
);

-- ---------------------------------------------------------------------------
-- The only active owner of an establishment in review, approved or suspended
-- ---------------------------------------------------------------------------
select tests.act_as('91000000-0000-4000-8000-000000000002', tests.email_code_amr(0));
select is(
  public.get_account_deletion_summary() -> 'blocking_establishments',
  '["Salao Olga"]'::jsonb,
  'the summary names the establishment that blocks the deletion'
);
select throws_ok(
  $$ select public.delete_my_account() $$,
  'P0001', 'sole_owner',
  'the only owner of an approved establishment cannot delete the account'
);
select is(
  tests.error_detail($$ select public.delete_my_account() $$),
  '91a00000-0000-4000-8000-000000000001',
  'the refusal names the same establishment as the summary'
);
select tests.act_as('91000000-0000-4000-8000-000000000003', tests.email_code_amr(0));
select throws_ok(
  $$ select public.delete_my_account() $$,
  'P0001', 'sole_owner',
  'nor the only owner of an establishment in review'
);
select tests.act_as('91000000-0000-4000-8000-000000000004', tests.email_code_amr(0));
select throws_ok(
  $$ select public.delete_my_account() $$,
  'P0001', 'sole_owner',
  'nor the only owner of a suspended establishment'
);
select tests.act_as_postgres();
select ok(
  exists (select 1 from auth.users where id = '91000000-0000-4000-8000-000000000002')
    and (select full_name from public.profiles where id = '91000000-0000-4000-8000-000000000002') = 'Olga Dona'
    and (select status from public.memberships where profile_id = '91000000-0000-4000-8000-000000000002') = 'active',
  'the refusal changes nothing'
);

-- ---------------------------------------------------------------------------
-- A member of several teams deletes her account
-- ---------------------------------------------------------------------------
select tests.act_as('91000000-0000-4000-8000-000000000005', tests.email_code_amr(0));
select is(
  public.get_account_deletion_summary(),
  -- push_devices: spec 006, M4; live_reviews and review_photos: spec 007,
  -- M8; staff_profiles: spec 009, M6; second_factor and web_push_devices:
  -- spec 010, M9; kept_invitations: spec 010 (the invitation she made in
  -- S2 goes on in the name of the salon).
  '{"first_name": "Paula", "upcoming_appointments": 0, "blocking_establishments": [], "drafts_to_close": ["Rascunho Paula"],
    "push_devices": 0, "live_reviews": 0, "review_photos": 0, "staff_profiles": [], "second_factor": false,
    "web_push_devices": 0, "kept_invitations": 1}'::jsonb,
  'the summary lists the draft to close and nothing that blocks'
);

select tests.act_as_postgres();
select set_config('tests.b_before', pg_temp.salon_b_rows(), true);

select tests.act_as('91000000-0000-4000-8000-000000000005', tests.email_code_amr(0));
select lives_ok(
  $$ select public.delete_my_account() $$,
  'with another active owner in S2, the deletion goes through'
);

select tests.act_as_postgres();
select results_eq(
  $$ select profile_id, status from public.memberships
     where establishment_id = '91a00000-0000-4000-8000-000000000002' order by profile_id $$,
  $$ values ('91000000-0000-4000-8000-000000000005'::uuid, 'inactive'::public.membership_status),
            ('91000000-0000-4000-8000-000000000006'::uuid, 'active'::public.membership_status) $$,
  'her membership is deactivated and the other owner stays'
);
-- Spec 010 ("Dona que exclui a conta"): with another owner, the invitations
-- she made go on in the name of the salon, without the link to her.
select results_eq(
  $$ select status, invited_by from public.invitations where id = current_setting('tests.inv_s2_sent')::uuid $$,
  $$ values ('pending'::public.invitation_status, null::uuid) $$,
  'the invitation she sent as owner goes on in the name of the salon (spec 010)'
);
select is(
  (select status from public.memberships
   where establishment_id = '91a00000-0000-4000-8000-000000000003'
     and profile_id = '91000000-0000-4000-8000-000000000005'),
  'inactive'::public.membership_status,
  'her membership as manager is deactivated'
);
select is(
  (select status from public.establishments where id = '91a00000-0000-4000-8000-000000000006'),
  'closed'::public.establishment_status,
  'the draft where she was the only owner is closed (P1)'
);
select ok(
  (select status from public.establishments where id = '91a00000-0000-4000-8000-000000000010') = 'closed'
    and (select status from public.memberships
         where establishment_id = '91a00000-0000-4000-8000-000000000010') = 'active',
  'a closed establishment does not block and does not change'
);
select isnt(
  (select ended_at from public.support_access_grants where support_profile_id = '91000000-0000-4000-8000-000000000005'),
  null,
  'the support access she opened is ended'
);
select is(
  (select count(*)::int from public.platform_roles
   where profile_id = '91000000-0000-4000-8000-000000000005' and revoked_at is not null),
  2,
  'her platform roles are revoked, and kept'
);
select is(
  (select count(*)::int from public.invitations where email = 'paula@example.com'),
  0,
  'no invitation keeps her e-mail'
);
select results_eq(
  $$ select id, status, email from public.invitations
     where id in (
       current_setting('tests.inv_s3_accepted')::uuid,
       current_setting('tests.inv_s4_pending')::uuid,
       current_setting('tests.inv_s4_link')::uuid,
       current_setting('tests.inv_s5_pending')::uuid
     )
     order by id $$,
  $$ select * from (values
       (current_setting('tests.inv_s3_accepted')::uuid, 'accepted'::public.invitation_status, null::text),
       (current_setting('tests.inv_s4_pending')::uuid, 'cancelled'::public.invitation_status, null::text),
       (current_setting('tests.inv_s4_link')::uuid, 'cancelled'::public.invitation_status, null::text),
       (current_setting('tests.inv_s5_pending')::uuid, 'cancelled'::public.invitation_status, null::text)
     ) as v(id, status, email) order by id $$,
  'accepted invitations lose the e-mail; pending ones and links waiting for the owner are cancelled, also in a closed establishment'
);
select is(
  pg_temp.salon_b_rows(),
  current_setting('tests.b_before'),
  'no row of Salon B changes'
);
select results_eq(
  $$ select action, actor_capacity, reason, count(*)::int from public.audit_log
     where reason in ('account_deleted', 'inviter_no_longer_owner', 'owner_account_deleted')
     group by action, actor_capacity, reason order by action, reason $$,
  $$ values
       ('establishment.status_changed', 'self', 'owner_account_deleted', 1),
       ('invitation.cancelled', 'self', 'account_deleted', 3),
       ('membership.deactivated', 'self', 'account_deleted', 2),
       ('platform_role.revoked', 'self', 'account_deleted', 2),
       ('support_access.closed', 'self', 'account_deleted', 1) $$,
  'the deletion writes exactly these records, as self'
);
select ok(
  (select bool_and(actor_id = '91000000-0000-4000-8000-000000000005') from public.audit_log
   where reason in ('account_deleted', 'inviter_no_longer_owner', 'owner_account_deleted')),
  'with her id as the only trace of who acted'
);

select set_config('tests.s2_log', (
  select count(*)::text from public.audit_log where establishment_id = '91a00000-0000-4000-8000-000000000002'
), true);
select tests.act_as('91000000-0000-4000-8000-000000000006');
select is(
  (select count(*)::text from public.audit_log where establishment_id = '91a00000-0000-4000-8000-000000000002'),
  current_setting('tests.s2_log'),
  'the other owner still reads the whole history of S2 (SC-010)'
);
select is(
  (select count(*)::int from public.memberships where establishment_id = '91a00000-0000-4000-8000-000000000002'),
  2,
  'including the deactivated membership, now pointing to the anonymous profile'
);

-- ---------------------------------------------------------------------------
-- Deleted on the panel (FR-035): the same rules, as the system
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select lives_ok(
  $$ delete from auth.users where id = '91000000-0000-4000-8000-000000000008' $$,
  'deleting the account on the panel goes through the same trigger'
);
select results_eq(
  $$ select d.origin, p.full_name, p.deleted_at is not null from private.account_deletions d
     join public.profiles p on p.id = d.profile_id
     where d.profile_id = '91000000-0000-4000-8000-000000000008' $$,
  $$ values ('admin', null::text, true) $$,
  'the profile is anonymised and the origin is admin'
);
select results_eq(
  $$ select action, actor_id, actor_capacity from public.audit_log
     where table_name = 'memberships' and new_data ->> 'status' = 'inactive'
       and record_id = (select id from public.memberships where profile_id = '91000000-0000-4000-8000-000000000008') $$,
  $$ values ('membership.deactivated', null::uuid, 'system') $$,
  'the history says the system acted'
);
select lives_ok(
  $$ select private.erase_account('91000000-0000-4000-8000-000000000008', 'admin') $$,
  'erasing twice is harmless'
);
select is(
  (select count(*)::int from public.audit_log
   where record_id = (select id from public.memberships where profile_id = '91000000-0000-4000-8000-000000000008'))
    + (select count(*)::int from private.account_deletions where profile_id = '91000000-0000-4000-8000-000000000008'),
  3,
  'and writes nothing new'
);

delete from auth.users where id = '91000000-0000-4000-8000-000000000009';
select is(
  (select apple_status from private.account_deletions where profile_id = '91000000-0000-4000-8000-000000000009'),
  'pending',
  'an account that signed in with Apple leaves the Apple revocation pending'
);

-- ---------------------------------------------------------------------------
-- A deleted profile never gets an access back (security review, item 1)
-- ---------------------------------------------------------------------------
select set_config('tests.paula_s3', (
  select id::text from public.memberships
  where establishment_id = '91a00000-0000-4000-8000-000000000003'
    and profile_id = '91000000-0000-4000-8000-000000000005'
), true);
select tests.act_as('91000000-0000-4000-8000-000000000007');
select throws_ok(
  $$ select public.reactivate_membership(current_setting('tests.paula_s3')::uuid) $$,
  'P0001', 'account_deleted',
  'an owner cannot reactivate the membership of a deleted profile'
);
select throws_ok(
  $$ select public.change_membership_role(current_setting('tests.paula_s3')::uuid, 'owner') $$,
  'P0001', 'account_deleted',
  'nor promote it to owner'
);

select tests.act_as_postgres();
select throws_ok(
  $$ select tests.add_member('91a00000-0000-4000-8000-000000000003', '91000000-0000-4000-8000-000000000008', 'professional') $$,
  'P0001', 'account_deleted',
  'no membership is created for a deleted profile, whoever writes'
);

-- A link invitation left waiting for a deleted profile (written here with the
-- deletion mark) cannot be confirmed into a membership.
select set_config('horelia.erasure', 'on', true);
select set_config('tests.ghost_link', tests.add_invitation(
  '91a00000-0000-4000-8000-000000000004', '91000000-0000-4000-8000-000000000007', 'professional', null, 'tok-ghost'
)::text, true);
update public.invitations
set status = 'awaiting_confirmation', accepted_by = '91000000-0000-4000-8000-000000000005', accepted_at = now()
where id = current_setting('tests.ghost_link')::uuid;
-- And an active owner membership of a deleted profile, as if it had slipped in.
select tests.add_member('91a00000-0000-4000-8000-000000000001', '91000000-0000-4000-8000-000000000005', 'owner');
select set_config('horelia.erasure', '', true);

select tests.act_as('91000000-0000-4000-8000-000000000007');
select throws_ok(
  $$ select public.confirm_invitation(current_setting('tests.ghost_link')::uuid) $$,
  'P0001', 'account_deleted',
  'an invitation accepted by a deleted profile cannot be confirmed'
);

select tests.act_as('91000000-0000-4000-8000-000000000002', tests.email_code_amr(0));
select is(
  public.get_account_deletion_summary() -> 'blocking_establishments',
  '["Salao Olga"]'::jsonb,
  'an owner whose account was deleted does not count as another owner'
);
select throws_ok(
  $$ select public.delete_my_account() $$,
  'P0001', 'sole_owner',
  'so the only living owner is still refused'
);
select throws_ok(
  $$ select public.leave_establishment('91a00000-0000-4000-8000-000000000001') $$,
  'P0001', 'last_owner',
  'and cannot leave the establishment to the deleted profile'
);

-- Writes that give nothing pass, so a backfill of a later spec never
-- aborts on a deleted profile's row (follow-up of the re-check).
select tests.act_as_postgres();
select lives_ok(
  $$ update public.memberships set updated_at = now()
     where profile_id = '91000000-0000-4000-8000-000000000005'
       and establishment_id in ('91a00000-0000-4000-8000-000000000002', '91a00000-0000-4000-8000-000000000003') $$,
  'a plain update of a deleted profile''s memberships passes (outside closed establishments)'
);
select lives_ok(
  $$ update public.memberships set status = 'inactive'
     where profile_id = '91000000-0000-4000-8000-000000000005'
       and establishment_id = '91a00000-0000-4000-8000-000000000001' $$,
  'and deactivating one passes'
);
select is(
  (select string_agg(t.tgname::text, ',' order by t.tgname)
   from pg_catalog.pg_trigger t
   where t.tgrelid = 'public.memberships'::regclass
     and not t.tgisinternal
     and (t.tgtype & 2) = 2),
  'memberships_guard_deleted_profile,memberships_guard_open,memberships_keep_owner,memberships_set_updated_at',
  'the deleted-profile guard fires before memberships_keep_owner (profile, then establishment)'
);

-- ---------------------------------------------------------------------------
-- Soft delete by the Auth server (security review, item 2)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_user('sofia@example.com', 'Sofia Soft', '91000000-0000-4000-8000-000000000012');
select tests.create_user('tina@example.com', 'Tina Dona', '91000000-0000-4000-8000-000000000013');
select tests.add_member('91a00000-0000-4000-8000-000000000003', '91000000-0000-4000-8000-000000000012', 'professional');
select set_config('tests.inv_sofia', tests.add_invitation(
  '91a00000-0000-4000-8000-000000000004', '91000000-0000-4000-8000-000000000007', 'manager', 'sofia@example.com'
)::text, true);
select tests.create_establishment('91000000-0000-4000-8000-000000000013', 'Salao Tina', 'salon', '91a00000-0000-4000-8000-000000000011');
select tests.set_establishment_status('91a00000-0000-4000-8000-000000000011', 'approved');

-- What GoTrue does: the row stays, the e-mail is scrambled, deleted_at is filled.
update auth.users
set deleted_at = now(), email = id || '@deleted.invalid'
where id = '91000000-0000-4000-8000-000000000012';
select results_eq(
  $$ select d.origin, p.full_name, p.deleted_at is not null from private.account_deletions d
     join public.profiles p on p.id = d.profile_id
     where d.profile_id = '91000000-0000-4000-8000-000000000012' $$,
  $$ values ('admin', null::text, true) $$,
  'a soft delete by the Auth server runs the same deletion'
);
select is(
  (select status from public.memberships where profile_id = '91000000-0000-4000-8000-000000000012'),
  'inactive'::public.membership_status,
  'and deactivates her memberships'
);
select results_eq(
  $$ select status, email from public.invitations where id = current_setting('tests.inv_sofia')::uuid $$,
  $$ values ('cancelled'::public.invitation_status, null::text) $$,
  'with the e-mail from before the change, so her invitations lose it'
);
select throws_ok(
  $$ update auth.users set deleted_at = now() where id = '91000000-0000-4000-8000-000000000013' $$,
  'P0001', 'sole_owner',
  'a soft delete of the only active owner is refused too'
);
select lives_ok(
  $$ delete from auth.users where id = '91000000-0000-4000-8000-000000000012' $$,
  'a hard delete after the soft one changes nothing more'
);

-- Spec 001 functions refuse a deleted account by themselves, without the
-- API pre-request (security review, item 5).
-- create_establishment is closed to accounts since the audit before the beta
-- (A3): its rules are checked as postgres, with the token of the person.
select tests.claims_as('91000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select public.create_establishment('Salao Fantasma', 'salon') $$,
  'P0001', 'account_deleted',
  'a deleted account without an organization cannot create one'
);
select tests.claims_as('91000000-0000-4000-8000-000000000005');
select throws_ok(
  $$ select public.create_establishment('Salao Fantasma', 'salon') $$,
  'P0001', 'account_deleted',
  'nor create an establishment in the organization she left behind'
);
select tests.act_as_postgres();
select set_config('tests.open_link', tests.add_invitation(
  '91a00000-0000-4000-8000-000000000009', '91000000-0000-4000-8000-000000000010', 'professional', null, 'tok-open'
)::text, true);
select tests.act_as('91000000-0000-4000-8000-000000000005', tests.email_code_amr(0));
select throws_ok(
  $$ select public.accept_invitation_link('tok-open') $$,
  'P0001', 'account_deleted',
  'nor burn an invitation link'
);
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- Guards
-- ---------------------------------------------------------------------------
select throws_ok(
  $$ select private.erase_account('91000000-0000-4000-8000-000000000007', 'other') $$,
  'P0001', 'invalid_origin',
  'the origin is app or admin'
);
select throws_ok(
  $$ select tests.create_user('outra@example.com', 'Outra Pessoa', '91000000-0000-4000-8000-000000000001') $$,
  'P0001', 'account_deleted',
  'a new login cannot take the id of a deleted profile (security review, item 6)'
);
select is_empty(
  $$ select conname from pg_constraint where conrelid = 'public.profiles'::regclass and contype = 'f' $$,
  'profiles no longer depends on auth.users'
);
select throws_ok(
  $$ insert into public.invitations (establishment_id, role, invited_by)
     values ('91a00000-0000-4000-8000-000000000003', 'manager', '91000000-0000-4000-8000-000000000007') $$,
  '23514', null,
  'an open invitation still needs an e-mail or a link'
);
select throws_ok(
  $$ update public.invitations set role = 'professional' where id = current_setting('tests.inv_s5_pending')::uuid $$,
  'P0001', 'establishment_closed',
  'outside a deletion, a closed establishment stays read-only'
);

select ok(
  private.count_upcoming_appointments('91000000-0000-4000-8000-000000000007') = 0
    and not has_function_privilege('authenticated', 'private.count_upcoming_appointments(uuid)', 'execute')
    and not has_function_privilege('anon', 'private.count_upcoming_appointments(uuid)', 'execute'),
  'the upcoming appointments stub answers 0 and no API role runs it'
);
select throws_ok(
  $$ update public.establishments_private set contact_email = null
     where establishment_id = '91a00000-0000-4000-8000-000000000010' $$,
  'P0001', 'establishment_closed',
  'the data of a closed establishment are read-only'
);
select set_config('horelia.erasure', 'on', true);
select lives_ok(
  $$ update public.establishments_private set contact_email = null
     where establishment_id = '91a00000-0000-4000-8000-000000000010' $$,
  'but the deletion''s own transaction may erase personal data there (spec 005)'
);
select set_config('horelia.erasure', '', true);

select tests.act_as_anon();
select throws_ok(
  $$ select public.delete_my_account() $$,
  '42501', null,
  'a guest cannot call delete_my_account'
);
select tests.act_as('91000000-0000-4000-8000-000000000007');
select throws_ok(
  $$ select * from private.account_deletions $$,
  '42501', null,
  'a signed-in person cannot read the deletions'
);

select * from finish();
rollback;
