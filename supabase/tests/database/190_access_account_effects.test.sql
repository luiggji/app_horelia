-- What the deletion of an account does to the data of spec 010 (M9; FR-050,
-- FR-061; constitution, rule 12): an owner with another owner deletes her
-- account; her codes, count, browsers, sessions of the computer of the
-- salon, "sign out everywhere", skips and reset requests go; the
-- acceptances of the terms stay with the anonymized profile; the
-- invitations to her e-mail lose it and keep the mask; the invitations she
-- made go on in the name of the salon, without her name (spec 010, "Dona que
-- exclui a conta"), while the rule of spec 001 still cancels them when an
-- owner leaves without deleting her account; her TOTP factors are
-- left to the step second_factor of account-cleanup; the summary before
-- and the copy, with no secret; a professional who deletes hers leaves her
-- record in the salon with no login.
begin;

select plan(23);

select tests.create_user('marta@saida.test', 'Marta Souza', '19000000-0000-4000-8000-000000000001');
select tests.create_user('socia@saida.test', 'Sócia Souza', '19000000-0000-4000-8000-000000000002');
select tests.create_user('carla@saida.test', 'Carla Dias', '19000000-0000-4000-8000-000000000003');
select tests.create_user('nova@saida.test', 'Nova Gerente', '19000000-0000-4000-8000-000000000004');
select tests.create_user('terceira@saida.test', 'Terceira Sócia', '19000000-0000-4000-8000-000000000005');
select tests.create_agenda_salon('19000000-0000-4000-8000-000000000001', '190e0000-0000-4000-8000-000000000001');
select tests.add_member('190e0000-0000-4000-8000-000000000001', '19000000-0000-4000-8000-000000000002', 'owner');
select tests.link_staff_login(tests.ref('190e0000-0000-4000-8000-000000000001', 'ana'), '19000000-0000-4000-8000-000000000003');
select tests.create_establishment('19000000-0000-4000-8000-000000000002', 'Outro Salão', 'salon', '190e0000-0000-4000-8000-000000000002');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '19000000-0000-4000-8000-000000000001'),
  ('socia', '19000000-0000-4000-8000-000000000002'),
  ('carla', '19000000-0000-4000-8000-000000000003'),
  ('nova', '19000000-0000-4000-8000-000000000004'),
  ('terceira', '19000000-0000-4000-8000-000000000005'),
  ('salon', '190e0000-0000-4000-8000-000000000001'),
  ('other', '190e0000-0000-4000-8000-000000000002');

-- Her data of spec 010.
select tests.act_as_session(pg_temp.v('marta'), gen_random_uuid(), 'aal2', tests.totp_amr(0));
select public.create_recovery_codes();
select public.register_web_push_subscription('https://fcm.googleapis.com/fcm/send/marta/1', rpad('B', 87, 'x'), 'YXV0aHNlY3JldDEy', 'Chrome no Mac');
select public.mark_shared_device_session();
select public.skip_onboarding_item(pg_temp.v('salon'), 'install', true);
select tests.act_as_postgres();
insert into auth.mfa_factors (id, user_id, friendly_name, factor_type, status, created_at, updated_at, secret)
values (gen_random_uuid(), pg_temp.v('marta'), 'app', 'totp', 'verified', now(), now(), 'segredo');
insert into private.second_factor_attempts (profile_id, failures) values (pg_temp.v('marta'), 2);
insert into private.account_sign_outs (profile_id, signed_out_at) values (pg_temp.v('marta'), now() - interval '1 day');
insert into private.second_factor_reset_requests (profile_id, reason, requested_by)
values (pg_temp.v('marta'), 'Conferido', pg_temp.v('socia'));
insert into private.legal_document_versions (kind, version, published_at, change_summary)
values ('establishment_terms', '2027-01', now() - interval '1 day', 'Primeira versão');
insert into public.establishment_terms_acceptances (establishment_id, profile_id, document_kind, document_version)
values (pg_temp.v('salon'), pg_temp.v('marta'), 'establishment_terms', '2027-01');
-- A draft of hers alone, closed by the deletion, with an invitation of hers.
select tests.create_establishment(pg_temp.v('marta'), 'Rascunho da Marta', 'salon', '190e0000-0000-4000-8000-000000000003');
insert into v select 'draft_invitation', tests.add_invitation('190e0000-0000-4000-8000-000000000003', pg_temp.v('marta'), 'manager', 'rascunho@saida.test');
-- An invitation she sent, and one to her e-mail from another salon.
select tests.act_as_session(pg_temp.v('marta'), gen_random_uuid(), 'aal2', tests.totp_amr(0));
insert into v select 'from_marta', c.invitation_id from public.create_invitation(pg_temp.v('salon'), 'manager', 'nova@saida.test') c;
select tests.act_as(pg_temp.v('socia'));
insert into v select 'to_marta', c.invitation_id from public.create_invitation(pg_temp.v('other'), 'manager', 'marta@saida.test') c;
-- The e-mail of her invitation was written with her name.
select tests.act_as_postgres();
select private.deliver_notification(n.id, now()) from public.notifications n
where n.kind = 'invitation_sent' and n.payload ->> 'invitation_id' = pg_temp.v('from_marta')::text and n.status = 'scheduled';

-- ---------------------------------------------------------------------------
-- The summary and the copy, before
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'), tests.email_code_amr(0));
select results_eq(
  $$ select (x ->> 'second_factor')::boolean, (x ->> 'web_push_devices')::int from (select public.get_account_deletion_summary() as x) s $$,
  $$ values (true, 1) $$,
  'the summary says the second factor and the browser go with the account'
);
select is(
  (public.get_account_deletion_summary() ->> 'kept_invitations')::int, 1,
  'and that the invitation she made stays with the salon'
);
select tests.act_as_postgres();
select is(
  (select n.payload ->> 'invited_by_name' from public.notifications n
   where n.kind = 'invitation_sent' and n.payload ->> 'invitation_id' = pg_temp.v('from_marta')::text),
  'Marta Souza', 'before, the e-mail of her invitation carries her name'
);
select tests.act_as_postgres();
select results_eq(
  $$ select jsonb_array_length(x -> 'invitations_sent'),
       (select i ->> 'email' from jsonb_array_elements(x -> 'invitations_sent') as i where i ->> 'establishment' = 'Studio Bela Flor'),
       jsonb_array_length(x -> 'invitations_received'), x -> 'invitations_received' -> 0 ->> 'email',
       x -> 'establishment_terms' -> 0 ->> 'version', x -> 'web_push_devices' -> 0 ->> 'label', (x ->> 'second_factor')::boolean
     from (select private.account_data_export(pg_temp.v('marta')) -> 'negocios_access' as x) s $$,
  $$ values (2, 'n***@saida.test', 1, 'm***@saida.test', '2027-01', 'Chrome no Mac', true) $$,
  'the copy has her invitations (masked), her acceptances, her browsers and whether she has a second factor'
);
select ok(
  (private.account_data_export(pg_temp.v('marta')) -> 'negocios_access')::text !~* '(fcm\.googleapis|YXV0aHNl|code_hash|\$2a\$|segredo|marta@saida|nova@saida)',
  'and no secret: no endpoint, key, code, factor nor e-mail in clear'
);

-- ---------------------------------------------------------------------------
-- The deletion
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'), tests.email_code_amr(0));
select lives_ok($$ select public.delete_my_account() $$, 'the owner with another owner deletes her account');
select tests.act_as_postgres();
select is(
  (select count(*)::int from private.second_factor_recovery_codes where profile_id = pg_temp.v('marta'))
  + (select count(*)::int from private.second_factor_attempts where profile_id = pg_temp.v('marta'))
  + (select count(*)::int from private.second_factor_reset_requests where profile_id = pg_temp.v('marta'))
  + (select count(*)::int from private.shared_device_sessions where profile_id = pg_temp.v('marta'))
  + (select count(*)::int from private.account_sign_outs where profile_id = pg_temp.v('marta'))
  + (select count(*)::int from public.web_push_subscriptions where profile_id = pg_temp.v('marta'))
  + (select count(*)::int from public.onboarding_skips where profile_id = pg_temp.v('marta')),
  0, 'her codes, count, requests, sessions, sign out, browsers and skips are gone'
);
select results_eq(
  $$ select a.document_version, p.deleted_at is not null, p.full_name
     from public.establishment_terms_acceptances a join public.profiles p on p.id = a.profile_id
     where a.establishment_id = pg_temp.v('salon') $$,
  $$ values ('2027-01', true, null::text) $$,
  'the acceptance of the terms stays, with the anonymized profile (the proof)'
);
select results_eq(
  $$ select status::text, email, email_masked from public.invitations where id = pg_temp.v('to_marta') $$,
  $$ values ('cancelled', null::text, 'm***@saida.test') $$,
  'the invitation to her e-mail is cancelled and loses it; the mask stays'
);
-- Spec 010: the invitations she made go on in the name of the salon, with
-- no link to her and no name of hers (rule 12).
select results_eq(
  $$ select status::text, invited_by from public.invitations where id = pg_temp.v('from_marta') $$,
  $$ values ('pending', null::uuid) $$,
  'the invitation she made as owner stays pending, in the name of the salon'
);
select results_eq(
  $$ select n.payload ->> 'invited_by_name', n.body ~ 'Marta', n.payload::text ~ 'Marta'
     from public.notifications n
     where n.kind = 'invitation_sent' and n.payload ->> 'invitation_id' = pg_temp.v('from_marta')::text $$,
  $$ values (null::text, false, false) $$,
  'the e-mail of it, in the queue and in the list, no longer carries her name'
);
select is(
  (select count(*)::int from public.invitations where invited_by = pg_temp.v('marta')),
  0, 'no invitation points to her profile any more'
);
select results_eq(
  $$ select e.status::text, i.invited_by from public.invitations i join public.establishments e on e.id = i.establishment_id
     where i.id = pg_temp.v('draft_invitation') $$,
  $$ values ('closed', null::uuid) $$,
  'also in her draft, closed by the deletion'
);
select tests.act_as(pg_temp.v('nova'));
select results_eq(
  $$ select x ->> 'state', x -> 'invited_by_name', x ->> 'establishment_name'
     from (select public.get_invitation(pg_temp.v('from_marta')) as x) s $$,
  $$ values ('pending', 'null'::jsonb, 'Studio Bela Flor') $$,
  'the invitee reads it with no name of who invited: the salon invites'
);
select lives_ok(format('select public.accept_invitation(%L)', pg_temp.v('from_marta')), 'and accepts it');
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.memberships where profile_id = pg_temp.v('nova') and establishment_id = pg_temp.v('salon')
     and role = 'manager' and status = 'active'),
  1, 'she is in the management of the salon'
);
select is(
  (select second_factor_status from private.account_deletions where profile_id = pg_temp.v('marta')),
  'pending', 'her TOTP factors are left to the step second_factor of account-cleanup'
);
select is(
  (select count(*)::int from public.claim_account_cleanups(10) where profile_id = pg_temp.v('marta') and second_factor_pending),
  1, 'the function account-cleanup gets the step'
);
select public.finish_account_cleanup(d.id, 'second_factor', 'done')
from private.account_deletions d where d.profile_id = pg_temp.v('marta');
select is(
  (select second_factor_status from private.account_deletions where profile_id = pg_temp.v('marta')),
  'done', 'and closes it'
);
select is(
  (select count(*)::int from public.memberships where profile_id = pg_temp.v('socia') and role = 'owner' and status = 'active'
     and establishment_id = pg_temp.v('salon')),
  1, 'the salon keeps its other owner'
);

-- The rule of spec 001 still holds when an owner leaves without deleting her
-- account (inviter_no_longer_owner): spec 010 speaks only of the deletion.
select tests.add_member(pg_temp.v('salon'), pg_temp.v('terceira'), 'owner');
select tests.act_as_session(pg_temp.v('socia'), gen_random_uuid(), 'aal2', tests.totp_amr(0));
insert into v select 'from_socia', c.invitation_id from public.create_invitation(pg_temp.v('salon'), 'manager', 'outra@saida.test') c;
select tests.act_as_postgres();
update public.memberships set status = 'inactive' where profile_id = pg_temp.v('socia') and establishment_id = pg_temp.v('salon');
select results_eq(
  $$ select status::text, invited_by from public.invitations where id = pg_temp.v('from_socia') $$,
  $$ values ('cancelled', pg_temp.v('socia')) $$,
  'an owner who leaves without deleting her account: her invitations are cancelled, as in spec 001'
);

-- A professional deletes hers: the record stays, with no login (FR-061).
select tests.act_as(pg_temp.v('carla'), tests.email_code_amr(0));
select public.delete_my_account();
select tests.act_as_postgres();
select results_eq(
  $$ select s.display_name, s.profile_id, s.active from public.staff_members s where s.id = tests.ref(pg_temp.v('salon'), 'ana') $$,
  $$ values ('Ana Paula', null::uuid, true) $$,
  'the record of the professional stays in the salon, with its agenda and no login'
);
select is(
  (select second_factor_status from private.account_deletions where profile_id = pg_temp.v('carla')),
  'not_needed', 'with no factor, nothing is left for account-cleanup'
);

select * from finish();
rollback;
