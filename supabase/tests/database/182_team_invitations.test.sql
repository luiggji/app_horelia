-- The invitations of the team (spec 010, M2; US-102, US-109, FR-014,
-- FR-015, FR-021, FR-047, FR-049, FR-059 to FR-062, SC-012): sending again,
-- one pending invitation per e-mail, a suspended and a closed salon, the
-- limit of the plan with the next plan, a manager out of the limit, one
-- account per record and one record per account, the access of each record
-- and person (list_team_access) for the owner only, the e-mail of the
-- invitation in the queue and the retention of the e-mail at 30 days.
begin;

select plan(48);

select tests.create_user('marta@time.test', 'Marta Souza', '18200000-0000-4000-8000-000000000001');
select tests.create_user('julia@time.test', 'Júlia Lima', '18200000-0000-4000-8000-000000000002');
select tests.create_user('carla@time.test', 'Carla Dias', '18200000-0000-4000-8000-000000000003');
select tests.create_user('bia@time.test', 'Bia Rocha', '18200000-0000-4000-8000-000000000004');
select tests.create_user('fora@time.test', 'De Fora', '18200000-0000-4000-8000-000000000005');
select tests.create_user('outra@time.test', 'Outra Dona', '18200000-0000-4000-8000-000000000006');
select tests.create_agenda_salon('18200000-0000-4000-8000-000000000001', '182e0000-0000-4000-8000-000000000001');
select tests.create_agenda_salon('18200000-0000-4000-8000-000000000006', '182f0000-0000-4000-8000-000000000002');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '18200000-0000-4000-8000-000000000001'),
  ('julia', '18200000-0000-4000-8000-000000000002'),
  ('carla', '18200000-0000-4000-8000-000000000003'),
  ('bia', '18200000-0000-4000-8000-000000000004'),
  ('fora', '18200000-0000-4000-8000-000000000005'),
  ('outra', '18200000-0000-4000-8000-000000000006'),
  ('salon', '182e0000-0000-4000-8000-000000000001'),
  ('ana', tests.ref('182e0000-0000-4000-8000-000000000001', 'ana')),
  ('juliana', tests.ref('182e0000-0000-4000-8000-000000000001', 'juliana')),
  ('bianca', tests.ref('182e0000-0000-4000-8000-000000000001', 'bianca'));

-- ---------------------------------------------------------------------------
-- Inviting by e-mail, with the e-mail in the queue (FR-004, FR-014)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
insert into v select 'inv_julia', c.invitation_id
  from public.create_invitation(pg_temp.v('salon'), 'manager', 'Julia@Time.test') c;
select tests.act_as_postgres();
select results_eq(
  $$ select audience::text, payload ->> 'invited_by_name', payload ->> 'role', (payload ->> 'issued_by_platform')::boolean,
       payload ->> 'establishment_name', payload ? 'email'
     from public.notifications where dedupe_key = 'invitation_sent:' || pg_temp.v('inv_julia') $$,
  $$ values ('invitee', 'Marta Souza', 'manager', false, 'Studio Bela Flor', false) $$,
  'the e-mail of the invitation has who invited, the role and the salon, never the e-mail'
);
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select * from public.create_invitation(%L, %L, %L)', pg_temp.v('salon'), 'manager', 'julia@time.test'),
  'P0001', 'already_invited', 'a second pending invitation for the same e-mail is refused'
);
select throws_ok(
  format('select * from public.create_invitation(%L, %L, %L)', pg_temp.v('salon'), 'manager', 'marta@time.test'),
  'P0001', 'already_member', 'whoever is already of the team is not invited'
);
select throws_ok(
  format('select * from public.create_invitation(%L, %L, %L)', pg_temp.v('salon'), 'professional', 'bia@time.test'),
  'P0001', 'staff_member_required', 'a professional is always invited for a record (FR-059)'
);

-- The delivery: the address is the e-mail of the invitation, read when it goes.
select tests.act_as_postgres();
update private.notification_channels set enabled = true where channel = 'email';
select private.deliver_notification(n.id, now()) from public.notifications n
where n.dedupe_key = 'invitation_sent:' || pg_temp.v('inv_julia');
select is(
  (select jsonb_agg(x - 'delivery_id' - 'attempts' - 'payload' - 'title') from jsonb_array_elements(private.claim_notification_deliveries_at(10, now())) x),
  jsonb_build_array(jsonb_build_object('channel', 'email', 'kind', 'invitation_sent', 'audience', 'invitee',
    'to', 'julia@time.test', 'timezone', 'America/Sao_Paulo')),
  'the e-mail goes to the invitee, at the address of the invitation'
);
select public.finish_notification_delivery(d.id, 'sent', 're_1')
from public.notification_deliveries d join public.notifications n on n.id = d.notification_id
where n.dedupe_key = 'invitation_sent:' || pg_temp.v('inv_julia');
select results_eq(
  $$ select actor_capacity, new_data from public.audit_log where action = 'invitation.email_sent' and record_id = pg_temp.v('inv_julia') $$,
  $$ values ('system', '{"email": "j***@time.test"}'::jsonb) $$,
  'the history records the e-mail that went, masked'
);

-- ---------------------------------------------------------------------------
-- Sending again (FR-002, spec Edge Cases)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('julia'));
select throws_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('inv_julia')),
  'P0002', 'not_found', 'whoever is not of the team does not find the invitation (Júlia is not yet)'
);
-- Past the pace of 2 minutes per e-mail (audit A3, 20261205122600).
select tests.act_as_postgres();
update public.invitations set created_at = created_at - interval '3 minutes' where establishment_id = pg_temp.v('salon');
select tests.act_as(pg_temp.v('marta'));
insert into v select 'inv_julia2', r.invitation_id from public.resend_invitation(pg_temp.v('inv_julia')) r;
select tests.act_as_postgres();
select results_eq(
  $$ select (select status::text from public.invitations where id = pg_temp.v('inv_julia')),
       (select replaced_by from public.invitations where id = pg_temp.v('inv_julia')),
       (select role::text || ':' || email from public.invitations where id = pg_temp.v('inv_julia2')) $$,
  $$ values ('cancelled', pg_temp.v('inv_julia2'), 'manager:julia@time.test') $$,
  'the old invitation is cancelled and points to the new, with the same role and e-mail'
);
select private.deliver_notification(n.id, now()) from public.notifications n
where n.dedupe_key = 'invitation_sent:' || pg_temp.v('inv_julia');
select is(
  (select private.delivery_skip_reason(n, 'email', now()) from public.notifications n
   where n.dedupe_key = 'invitation_sent:' || pg_temp.v('inv_julia')),
  'stale', 'the e-mail of the old invitation no longer goes'
);
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('inv_julia')),
  'P0001', 'invitation_not_pending', 'the replaced invitation is not sent again'
);
select tests.act_as(pg_temp.v('julia'));
select lives_ok(format('select public.accept_invitation(%L)', pg_temp.v('inv_julia2')), 'Júlia accepts the new one');
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('inv_julia2')),
  'P0001', 'invitation_not_pending', 'an accepted invitation is not sent again'
);
select tests.act_as(pg_temp.v('julia'));
select throws_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('inv_julia2')),
  '42501', null, 'the manager does not send invitations again'
);
select tests.act_as(pg_temp.v('fora'));
select throws_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('inv_julia2')),
  'P0002', 'not_found', 'an invitation of another salon is not found'
);

-- A link: sending again gives a new token, and the old one is no longer valid.
select tests.act_as(pg_temp.v('marta'));
create temp table tok (k text primary key, invitation_id uuid, token text) on commit drop;
grant all on tok to public;
insert into tok select 'old', c.invitation_id, c.token from public.create_invitation(pg_temp.v('salon'), 'manager') c;
insert into tok select 'new', r.invitation_id, r.token from public.resend_invitation((select invitation_id from tok where k = 'old')) r;
select ok(
  (select token is not null and token <> (select token from tok where k = 'old') from tok where k = 'new'),
  'sending a link again gives a new token'
);
select tests.act_as(pg_temp.v('bia'));
select is(
  public.get_invitation_by_token((select token from tok where k = 'old')),
  jsonb_build_object('state', 'cancelled', 'establishment_name', 'Studio Bela Flor'),
  'the old link shows only that it no longer holds'
);
select is(
  public.get_invitation_by_token((select token from tok where k = 'new')) ->> 'state',
  'pending', 'the new link waits'
);
select throws_ok(
  format('select public.get_invitation(%L)', (select invitation_id from tok where k = 'new')),
  'P0002', 'not_found', 'a link is read only by its token'
);

-- ---------------------------------------------------------------------------
-- One account per record, one record per account (SC-012, FR-060)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
insert into v select 'inv_carla', c.invitation_id
  from public.create_invitation(pg_temp.v('salon'), 'professional', 'carla@time.test', pg_temp.v('ana')) c;
select tests.act_as(pg_temp.v('carla'));
select lives_ok(format('select public.accept_invitation(%L)', pg_temp.v('inv_carla')), 'Carla accepts the invitation of her record');
select tests.act_as_postgres();
select is((select profile_id from public.staff_members where id = pg_temp.v('ana')), pg_temp.v('carla'), 'the record is hers');
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select * from public.create_invitation(%L, %L, %L, %L)', pg_temp.v('salon'), 'professional', 'bia@time.test', pg_temp.v('ana')),
  'P0001', 'staff_member_already_linked', 'a record has one account at most'
);
-- Carla accepts a link for another record: the owner's confirmation refuses.
insert into tok select 'juliana', c.invitation_id, c.token
  from public.create_invitation(pg_temp.v('salon'), 'professional', null, pg_temp.v('juliana')) c;
select tests.act_as_postgres();
update public.memberships set status = 'inactive' where profile_id = pg_temp.v('carla') and establishment_id = pg_temp.v('salon');
delete from public.memberships where profile_id = pg_temp.v('carla') and establishment_id = pg_temp.v('salon');
select tests.act_as(pg_temp.v('carla'));
select public.accept_invitation_link((select token from tok where k = 'juliana'));
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select public.confirm_invitation(%L)', (select invitation_id from tok where k = 'juliana')),
  'P0001', 'account_already_linked', 'an account has one record at most in a salon'
);

-- ---------------------------------------------------------------------------
-- The access of each record and person (FR-062), for the owner only
-- ---------------------------------------------------------------------------

select tests.act_as_postgres();
select tests.link_staff_login(pg_temp.v('ana'), pg_temp.v('carla'));
insert into v select 'bia_membership', tests.add_member(pg_temp.v('salon'), pg_temp.v('bia'), 'manager', 'inactive');
-- The record of Bianca waits for a link accepted by someone.
select tests.act_as(pg_temp.v('marta'));
insert into tok select 'bianca_link', c.invitation_id, c.token
  from public.create_invitation(pg_temp.v('salon'), 'professional', null, pg_temp.v('bianca')) c;
select tests.act_as(pg_temp.v('fora'));
select public.accept_invitation_link((select token from tok where k = 'bianca_link'));
select tests.act_as(pg_temp.v('marta'));
insert into v select 'inv_bia2', c.invitation_id
  from public.create_invitation(pg_temp.v('salon'), 'manager', 'nova@time.test') c;
select tests.act_as_postgres();
-- Juliana's link was refused above; it is cancelled to read as "no access".
update public.invitations set status = 'declined' where id = (select invitation_id from tok where k = 'juliana');
select tests.act_as(pg_temp.v('marta'));
select results_eq(
  $$ select x ->> 'display_name', x ->> 'role', x ->> 'access', x -> 'invitation' is not null and x -> 'invitation' <> 'null'
     from jsonb_array_elements(public.list_team_access(pg_temp.v('salon'))) x
     order by x ->> 'access', x ->> 'display_name' $$,
  $$ values
       ('Ana Paula', 'professional', 'active', false),
       ('Júlia Lima', 'manager', 'active', false),
       ('Marta Souza', 'owner', 'active', false),
       ('Bianca', 'professional', 'awaiting', true),
       ('Bia Rocha', 'manager', 'inactive', false),
       (null, 'manager', 'invited', true),
       (null, 'manager', 'invited', true),
       ('Juliana', null, 'none', false) $$,
  'each record and person in one of the five situations'
);
select is(
  (select (x -> 'invitation') - 'id'::text - 'expires_at'::text from jsonb_array_elements(public.list_team_access(pg_temp.v('salon'))) x
   where x ->> 'access' = 'invited' and x -> 'invitation' ->> 'email_masked' is not null),
  '{"email_masked": "n***@time.test", "email_failed": false}'::jsonb,
  'an invitation shows its e-mail masked and whether the e-mail failed'
);
-- The e-mail of the invitation was skipped (no link to the panel yet): failed.
select tests.act_as_postgres();
select private.deliver_notification(n.id, now()) from public.notifications n where n.dedupe_key = 'invitation_sent:' || pg_temp.v('inv_bia2');
update public.notification_deliveries d set status = 'skipped', last_error_code = 'no_link'
from public.notifications n where n.id = d.notification_id and n.dedupe_key = 'invitation_sent:' || pg_temp.v('inv_bia2');
select tests.act_as(pg_temp.v('marta'));
select is(
  (select (x -> 'invitation' ->> 'email_failed')::boolean from jsonb_array_elements(public.list_team_access(pg_temp.v('salon'))) x
   where x ->> 'access' = 'invited' and x -> 'invitation' ->> 'email_masked' is not null),
  true, 'an e-mail skipped counts as not sent (the owner copies the link)'
);
-- Who accepted by the link (US-103 scenario 5): only on the line waiting for
-- the owner, with the name and the whole e-mail of the account.
select is(
  (select x -> 'invitation' from jsonb_array_elements(public.list_team_access(pg_temp.v('salon'))) x
   where x ->> 'access' = 'awaiting') - 'id'::text - 'expires_at'::text,
  '{"email_masked": null, "email_failed": false, "acceptor_name": "De Fora", "acceptor_email": "fora@time.test"}'::jsonb,
  'the owner sees the name and the e-mail of who accepted the link, next to the record'
);
select is(
  (select count(*)::int from jsonb_array_elements(public.list_team_access(pg_temp.v('salon'))) x
   where x ->> 'access' <> 'awaiting'
     and (x -> 'invitation' ? 'acceptor_name' or x -> 'invitation' ? 'acceptor_email')),
  0, 'no other line shows who accepted'
);
-- A link accepted and then refused (Juliana's, by Carla) shows nobody.
select tests.act_as_postgres();
select is(
  private.invitation_acceptor((select invitation_id from tok where k = 'juliana')),
  '{}'::jsonb, 'an invitation refused by the owner no longer names who accepted'
);
select is(
  private.invitation_acceptor((select invitation_id from tok where k = 'new')),
  '{}'::jsonb, 'nor a pending one'
);
select ok(
  not exists (select 1 from public.audit_log where new_data::text like '%fora@time.test%' or old_data::text like '%fora@time.test%'),
  'the history has no e-mail of who accepted in clear'
);
select tests.act_as(pg_temp.v('outra'));
select throws_ok(
  format('select public.list_team_access(%L)', pg_temp.v('salon')),
  'P0002', 'not_found', 'the owner of another salon does not find the team'
);
select tests.act_as_anon();
select throws_ok(
  format('select public.list_team_access(%L)', pg_temp.v('salon')),
  '42501', null, 'nor does anyone signed out'
);
select tests.act_as(pg_temp.v('julia'));
select throws_ok(
  format('select public.list_team_access(%L)', pg_temp.v('salon')),
  '42501', null, 'the manager does not see the access of the team'
);
select tests.act_as(pg_temp.v('carla'));
select throws_ok(
  format('select public.list_team_access(%L)', pg_temp.v('salon')),
  '42501', null, 'nor the professional'
);
select tests.act_as(pg_temp.v('fora'));
select throws_ok(
  format('select public.list_team_access(%L)', pg_temp.v('salon')),
  'P0002', 'not_found', 'another salon is not found'
);

-- ---------------------------------------------------------------------------
-- The limit of the plan (FR-021): a new record of a professional over the
-- limit is refused with the next plan; a manager does not count
-- ---------------------------------------------------------------------------

select tests.act_as_postgres();
select tests.set_plan(pg_temp.v('salon'), 'flor');
select is(
  tests.error_detail(format('select tests.add_staff(%L, %L)', pg_temp.v('salon'), 'Nova Profissional')),
  'buque', 'a fourth active record on Flor is refused, suggesting Buquê'
);
select tests.act_as(pg_temp.v('marta'));
select lives_ok(
  format('select * from public.create_invitation(%L, %L, %L)', pg_temp.v('salon'), 'manager', 'recepcao@time.test'),
  'a manager who does not attend is invited at the limit'
);

-- ---------------------------------------------------------------------------
-- A suspended and a closed salon (FR-047)
-- ---------------------------------------------------------------------------

select tests.act_as_postgres();
update public.invitations set expires_at = now() - interval '1 day' where id = pg_temp.v('inv_bia2');
update public.establishments set status = 'suspended' where id = pg_temp.v('salon');
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select * from public.create_invitation(%L, %L, %L)', pg_temp.v('salon'), 'manager', 'outra@time.test'),
  'P0001', 'establishment_suspended', 'a suspended salon invites nobody new'
);
select throws_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('inv_bia2')),
  'P0001', 'establishment_suspended', 'nor sends again'
);
select tests.act_as_postgres();
update public.establishments set status = 'closed' where id = pg_temp.v('salon');
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select * from public.create_invitation(%L, %L, %L)', pg_temp.v('salon'), 'manager', 'outra@time.test'),
  'P0001', 'establishment_closed', 'a closed salon invites nobody'
);
select tests.act_as(pg_temp.v('fora'));
select is(
  public.get_invitation_by_token((select token from tok where k = 'new')) ->> 'state',
  'establishment_closed', 'the invitations of a closed salon no longer hold'
);

-- ---------------------------------------------------------------------------
-- The e-mail of who never came in is erased 30 days after (FR-049)
-- ---------------------------------------------------------------------------

select tests.act_as_postgres();
select is(private.erase_expired_invitation_emails(now()), 0, 'nothing is erased before 30 days');
select private.erase_expired_invitation_emails(now() + interval '31 days');
select is(
  (select count(*)::int from public.invitations where establishment_id = pg_temp.v('salon') and email_erased_at is not null),
  2,
  '31 days later, the e-mails of the cancelled and of the expired invitation are erased, the closed salon included; the pending one waits'
);
select results_eq(
  $$ select email, email_masked, email_erased_at is not null from public.invitations where id = pg_temp.v('inv_bia2') $$,
  $$ values (null::text, 'n***@time.test', true) $$,
  'the e-mail is gone; the masked one stays'
);
select results_eq(
  $$ select email from public.invitations where id = pg_temp.v('inv_julia2') $$,
  $$ values ('julia@time.test') $$,
  'an accepted invitation keeps its e-mail'
);
select ok(
  (select count(*) > 0 from public.audit_log where action = 'invitation.email_erased' and record_id = pg_temp.v('inv_bia2'))
  and not exists (select 1 from public.audit_log where action = 'invitation.email_erased' and new_data::text like '%nova@%'),
  'the history has the erasure, without the e-mail in clear'
);
select ok(
  (select count(*) = 1 from cron.job where jobname = 'invitations-erase-emails' and schedule = '17 5 * * *'),
  'the erasure runs every day'
);
select ok(
  not has_function_privilege('authenticated', 'private.erase_expired_invitation_emails(timestamptz)', 'execute')
    and has_function_privilege('authenticated', 'public.resend_invitation(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.resend_invitation(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.list_team_access(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.get_invitation_by_token(text)', 'execute')
    and not has_function_privilege('authenticated', 'private.invitation_acceptor(uuid)', 'execute')
    and not has_function_privilege('anon', 'private.invitation_acceptor(uuid)', 'execute'),
  'the functions of the team are for signed-in people; the erasure for nobody'
);

select * from finish();
rollback;
