-- Team: invitations and memberships (spec 001, US-003, FR-013 to FR-018,
-- SC-004). This part covers the invitations table; the team functions of
-- migration 8 are tested below it.
begin;

select plan(70);

select tests.create_user('ana@example.com', 'Ana Dona', '10000000-0000-4000-8000-000000000001');
select tests.create_user('mia@example.com', 'Mia Gerente', '10000000-0000-4000-8000-000000000002');
select tests.create_user('ive@example.com', 'Ive Convidada', '10000000-0000-4000-8000-000000000003');
select tests.create_user('oto@example.com', 'Oto Outra', '10000000-0000-4000-8000-000000000004');

select tests.create_establishment('10000000-0000-4000-8000-000000000001', 'Studio Ana', 'studio', '1a000000-0000-4000-8000-000000000001');
select tests.add_member('1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000002', 'manager');

select tests.add_invitation(
  '1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001',
  'professional', 'Ive@Example.com'
);
select tests.add_invitation(
  '1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001',
  'manager', null, 'token-do-link'
);
select tests.add_invitation(
  '1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001',
  'professional', 'ive@example.com', null, now() - interval '1 day'
);

-- Who reads the invitations.
select tests.act_as('10000000-0000-4000-8000-000000000001');
select is((select count(*)::int from public.invitations), 3, 'the owner reads every invitation of her salon');
select results_eq(
  $$ select public.effective_status(i)::text from public.invitations i where i.email is not null order by i.expires_at $$,
  $$ values ('expired'), ('pending') $$,
  'a pending invitation past its date reads as expired'
);
select is(
  (select count(*)::int from public.invitations where status = 'expired'),
  0,
  'expired is never stored'
);
select tests.act_as('10000000-0000-4000-8000-000000000002');
select is_empty($$ select * from public.invitations $$, 'the manager does not read invitations (Q5)');
select tests.act_as('10000000-0000-4000-8000-000000000003');
select is(
  (select count(*)::int from public.invitations where email = 'ive@example.com'),
  2,
  'the invitee reads the invitations sent to her e-mail'
);
select is_empty(
  $$ select * from public.invitations where token_hash is not null $$,
  'and not the link invitations'
);
select tests.act_as('10000000-0000-4000-8000-000000000004');
select is_empty($$ select * from public.invitations $$, 'another person reads none');

-- The e-mail must be the confirmed one of the account, not a token claim.
select tests.act_as_postgres();
select tests.create_user('unc@example.com', 'Unc Nao Confirmada', '10000000-0000-4000-8000-000000000005');
update auth.users set email_confirmed_at = null where id = '10000000-0000-4000-8000-000000000005';
select tests.add_invitation(
  '1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001',
  'manager', 'unc@example.com'
);
select tests.act_as('10000000-0000-4000-8000-000000000005');
select is_empty($$ select * from public.invitations $$, 'an unconfirmed e-mail reads no invitation');
select tests.act_as('10000000-0000-4000-8000-000000000004');
select set_config(
  'request.jwt.claims',
  '{"sub": "10000000-0000-4000-8000-000000000004", "role": "authenticated", "email": "ive@example.com"}',
  true
);
select is_empty($$ select * from public.invitations $$, 'an e-mail claim in the token alone reads nothing');
select tests.act_as_anon();
select throws_ok($$ select * from public.invitations $$, '42501', null, 'a visitor cannot read invitations');

-- Nobody writes directly.
select tests.act_as('10000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ insert into public.invitations (establishment_id, role, email, invited_by)
     values ('1a000000-0000-4000-8000-000000000001', 'manager', 'x@example.com', '10000000-0000-4000-8000-000000000001') $$,
  '42501', null, 'nobody inserts an invitation directly'
);
select throws_ok(
  $$ update public.invitations set status = 'accepted' $$,
  '42501', null, 'nobody changes an invitation directly'
);

-- Second barrier: the table refuses an owner invitation, two channels and a
-- stored expired status, whoever writes.
select tests.act_as_postgres();
select throws_ok(
  $$ select tests.add_invitation('1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001', 'owner', 'x@example.com') $$,
  '23514', null, 'an invitation never offers the owner role'
);
select throws_ok(
  $$ insert into public.invitations (establishment_id, role, email, token_hash, invited_by)
     values ('1a000000-0000-4000-8000-000000000001', 'manager', 'x@example.com', 'abc', '10000000-0000-4000-8000-000000000001') $$,
  '23514', null, 'an invitation is by e-mail or by link, not both'
);
select throws_ok(
  $$ update public.invitations set status = 'expired' $$,
  '23514', null, 'the expired status is never stored'
);

-- Read-only when closed.
select tests.set_establishment_status('1a000000-0000-4000-8000-000000000001', 'closed');
select throws_ok(
  $$ select tests.add_invitation('1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001', 'manager', 'y@example.com') $$,
  'P0001', 'establishment_closed', 'a closed establishment sends no invitation'
);

-- ---------------------------------------------------------------------------
-- Functions of migration 8 (US-003 scenarios 1 to 9).
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_user('dani@example.com', 'Dani Dona', '11000000-0000-4000-8000-000000000001');
select tests.create_user('gil@example.com', 'Gil Gerente', '11000000-0000-4000-8000-000000000002');
select tests.create_user('pam@example.com', 'Pam Profissional', '11000000-0000-4000-8000-000000000003');
select tests.create_user('iris@example.com', 'Iris Convidada', '11000000-0000-4000-8000-000000000004');
select tests.create_user('lu@example.com', 'Lu do Link', '11000000-0000-4000-8000-000000000005');
select tests.create_user('otto@example.com', 'Otto Outro', '11000000-0000-4000-8000-000000000006');
select tests.create_user('nao@example.com', 'Nao Confirmada', '11000000-0000-4000-8000-000000000007');
update auth.users set email_confirmed_at = null where id = '11000000-0000-4000-8000-000000000007';
select tests.create_establishment('11000000-0000-4000-8000-000000000001', 'Salao da Dani', 'salon', '1b000000-0000-4000-8000-000000000001');
select set_config('tests.gil', tests.add_member('1b000000-0000-4000-8000-000000000001', '11000000-0000-4000-8000-000000000002', 'manager')::text, true);
select set_config('tests.pam', tests.add_member('1b000000-0000-4000-8000-000000000001', '11000000-0000-4000-8000-000000000003', 'professional')::text, true);
-- Spec 004: a professional is invited for her record (inactive: no plan limit).
select tests.add_staff('1b000000-0000-4000-8000-000000000001', 'Iris', null, false, '1b000000-0000-4000-8000-00000000f001');
select tests.add_staff('1b000000-0000-4000-8000-000000000001', 'Link Dois', null, false, '1b000000-0000-4000-8000-00000000f002');
select set_config('tests.dani', (select id::text from public.memberships where profile_id = '11000000-0000-4000-8000-000000000001'), true);
select tests.add_invitation(
  '1b000000-0000-4000-8000-000000000001', '11000000-0000-4000-8000-000000000001',
  'professional', 'otto@example.com', null, now() - interval '1 minute'
);
select tests.add_invitation(
  '1b000000-0000-4000-8000-000000000001', '11000000-0000-4000-8000-000000000001',
  'professional', null, 'link-vencido', now() - interval '1 minute'
);

-- Scenario 1: pending invitations valid for 7 days, by e-mail or by link.
select tests.act_as('11000000-0000-4000-8000-000000000001');
select set_config(
  'tests.inv_iris',
  (select invitation_id::text from public.create_invitation('1b000000-0000-4000-8000-000000000001', 'professional', ' Iris@Example.com ', '1b000000-0000-4000-8000-00000000f001')),
  true
);
select results_eq(
  $$ select email, status::text, token_hash is null,
       expires_at between now() + interval '7 days' - interval '1 minute' and now() + interval '7 days'
     from public.invitations where id = current_setting('tests.inv_iris')::uuid $$,
  $$ values ('iris@example.com', 'pending', true, true) $$,
  'an e-mail invitation is pending for 7 days, with the e-mail in lower case'
);
select set_config(
  'tests.link_token',
  (select token from public.create_invitation('1b000000-0000-4000-8000-000000000001', 'manager')),
  true
);
select ok(
  current_setting('tests.link_token') ~ '^[0-9a-f]{64}$',
  'a link invitation returns its token once'
);
select results_eq(
  $$ select status::text, email is null from public.invitations
     where token_hash = tests.token_hash(current_setting('tests.link_token')) $$,
  $$ values ('pending', true) $$,
  'and stores only its hash'
);
select is_empty(
  $$ select 1 from public.invitations where token_hash = current_setting('tests.link_token') $$,
  'the token itself is stored nowhere'
);
select throws_ok(
  $$ select public.create_invitation('1b000000-0000-4000-8000-000000000001', 'owner', 'x@example.com') $$,
  'P0001', 'invalid_role', 'nobody is invited as owner'
);
select throws_ok(
  $$ select public.create_invitation('1b000000-0000-4000-8000-000000000001', 'manager', 'x@') $$,
  'P0001', 'invalid_email', 'the e-mail must be valid'
);
select throws_ok(
  $$ select public.create_invitation('1b000000-0000-4000-8000-000000000001', 'manager', 'GIL@example.com') $$,
  'P0001', 'already_member', 'whoever is already on the team is not invited again'
);
select set_config(
  'tests.inv_cancel',
  (select invitation_id::text from public.create_invitation('1b000000-0000-4000-8000-000000000001', 'manager', 'cancelada@example.com')),
  true
);
select lives_ok(
  format('select public.cancel_invitation(%L)', current_setting('tests.inv_cancel')),
  'the owner cancels a pending invitation'
);
select throws_ok(
  format('select public.cancel_invitation(%L)', current_setting('tests.inv_cancel')),
  'P0001', 'invitation_not_pending', 'and cannot cancel it twice'
);

-- Scenario 3: another e-mail, or an unconfirmed one, cannot accept.
select tests.act_as('11000000-0000-4000-8000-000000000006');
select throws_ok(
  format('select public.accept_invitation(%L)', current_setting('tests.inv_iris')),
  'P0001', 'invitation_email_mismatch', 'a person with another e-mail cannot accept'
);
select tests.act_as('11000000-0000-4000-8000-000000000001');
select set_config(
  'tests.inv_nao',
  (select invitation_id::text from public.create_invitation('1b000000-0000-4000-8000-000000000001', 'manager', 'nao@example.com')),
  true
);
select tests.act_as('11000000-0000-4000-8000-000000000007');
select throws_ok(
  format('select public.accept_invitation(%L)', current_setting('tests.inv_nao')),
  'P0001', 'invitation_email_mismatch', 'an unconfirmed e-mail cannot accept'
);

-- Scenario 2: the invitee accepts and gets the role at once (SC-004).
select tests.act_as('11000000-0000-4000-8000-000000000004');
select lives_ok(
  format('select public.accept_invitation(%L)', current_setting('tests.inv_iris')),
  'the invitee signed in with that e-mail accepts'
);
select ok(
  private.has_role('1b000000-0000-4000-8000-000000000001', '{professional}'),
  'and is a professional of the salon right away'
);
select throws_ok(
  format('select public.accept_invitation(%L)', current_setting('tests.inv_iris')),
  'P0001', 'invitation_not_pending', 'the invitation cannot be used again'
);

-- Scenario 6: expired or cancelled invitations are refused.
select tests.act_as('11000000-0000-4000-8000-000000000006');
select throws_ok(
  $$ select public.accept_invitation(
       (select id from public.invitations where email = 'otto@example.com')) $$,
  'P0001', 'invitation_expired', 'an expired invitation is refused'
);
select throws_ok(
  $$ select public.accept_invitation_link('link-vencido') $$,
  'P0001', 'invitation_expired', 'an expired link is refused'
);
select throws_ok(
  $$ select public.accept_invitation_link('nao-existe') $$,
  'P0002', 'not_found', 'an unknown link is not found'
);

-- Scenario 4: the first person to accept a link consumes it and waits.
select tests.act_as('11000000-0000-4000-8000-000000000005');
select set_config('tests.inv_link', public.accept_invitation_link(current_setting('tests.link_token'))::text, true);
select results_eq(
  $$ select status::text, accepted_by from public.invitations where id = current_setting('tests.inv_link')::uuid $$,
  $$ values ('awaiting_confirmation', '11000000-0000-4000-8000-000000000005'::uuid) $$,
  'accepting a link leaves it waiting for the owner'
);
select ok(
  not private.has_role('1b000000-0000-4000-8000-000000000001', '{owner,manager,professional}'),
  'still without access'
);
select tests.act_as('11000000-0000-4000-8000-000000000006');
select throws_ok(
  format('select public.accept_invitation_link(%L)', current_setting('tests.link_token')),
  'P0001', 'invitation_not_pending', 'the link no longer works for anyone else'
);

-- Scenario 5: the owner confirms, or declines.
select tests.act_as('11000000-0000-4000-8000-000000000001');
select lives_ok(
  format('select public.confirm_invitation(%L)', current_setting('tests.inv_link')),
  'the owner confirms the person who accepted the link'
);
select tests.act_as('11000000-0000-4000-8000-000000000005');
select ok(
  private.has_role('1b000000-0000-4000-8000-000000000001', '{manager}'),
  'who becomes a manager with the role of the invitation (SC-004)'
);
select tests.act_as('11000000-0000-4000-8000-000000000001');
select set_config(
  'tests.link_two',
  (select token from public.create_invitation('1b000000-0000-4000-8000-000000000001', 'professional', null, '1b000000-0000-4000-8000-00000000f002')),
  true
);
select tests.act_as('11000000-0000-4000-8000-000000000006');
select set_config('tests.inv_declined', public.accept_invitation_link(current_setting('tests.link_two'))::text, true);
select tests.act_as('11000000-0000-4000-8000-000000000001');
select lives_ok(
  format('select public.decline_invitation(%L)', current_setting('tests.inv_declined')),
  'the owner declines another acceptance'
);
select throws_ok(
  format('select public.confirm_invitation(%L)', current_setting('tests.inv_declined')),
  'P0001', 'invitation_not_pending', 'a declined invitation cannot be confirmed'
);
select tests.act_as('11000000-0000-4000-8000-000000000006');
select ok(
  not private.has_role('1b000000-0000-4000-8000-000000000001', '{owner,manager,professional}'),
  'and the declined person has no access'
);

-- Scenario 9: one role per person per establishment.
select tests.act_as('11000000-0000-4000-8000-000000000001');
select set_config(
  'tests.link_three',
  (select token from public.create_invitation('1b000000-0000-4000-8000-000000000001', 'manager')),
  true
);
select tests.act_as('11000000-0000-4000-8000-000000000004');
select throws_ok(
  format('select public.accept_invitation_link(%L)', current_setting('tests.link_three')),
  'P0001', 'already_member', 'a person already on the team cannot accept another invitation'
);

-- Scenario 7: managers and professionals do not manage the team.
select tests.act_as('11000000-0000-4000-8000-000000000002');
select throws_ok(
  $$ select public.create_invitation('1b000000-0000-4000-8000-000000000001', 'professional', 'z@example.com') $$,
  '42501', null, 'the manager cannot invite'
);
select throws_ok(
  format('select public.change_membership_role(%L, %L)', current_setting('tests.pam'), 'manager'),
  '42501', null, 'the manager cannot change a role'
);
select throws_ok(
  format('select public.deactivate_membership(%L)', current_setting('tests.pam')),
  '42501', null, 'the manager cannot deactivate a membership'
);
select tests.act_as('11000000-0000-4000-8000-000000000003');
select throws_ok(
  format('select public.reactivate_membership(%L)', current_setting('tests.gil')),
  '42501', null, 'the professional cannot reactivate a membership'
);
select throws_ok(
  format('select public.cancel_invitation(%L)', current_setting('tests.inv_nao')),
  '42501', null, 'the professional cannot cancel an invitation'
);

-- Role changes, deactivation and reactivation (FR-015, FR-018).
select tests.act_as('11000000-0000-4000-8000-000000000001');
select lives_ok(
  format('select public.change_membership_role(%L, %L)', current_setting('tests.pam'), 'manager'),
  'the owner changes a role'
);
select lives_ok(
  format('select public.deactivate_membership(%L, %L)', current_setting('tests.pam'), 'Saiu do salão'),
  'the owner deactivates a membership'
);
select tests.act_as('11000000-0000-4000-8000-000000000003');
select is_empty(
  $$ select * from public.establishments where id = '1b000000-0000-4000-8000-000000000001' $$,
  'a deactivated person loses access on the next query'
);
select tests.act_as('11000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.deactivate_membership(%L)', current_setting('tests.pam')),
  'P0001', 'invalid_membership_state', 'an inactive membership cannot be deactivated again'
);
select lives_ok(
  format('select public.reactivate_membership(%L)', current_setting('tests.pam')),
  'the owner reactivates it'
);
select results_eq(
  $$ select role::text, status::text from public.memberships where id = current_setting('tests.pam')::uuid $$,
  $$ values ('manager', 'active') $$,
  'with the same role as before'
);
select throws_ok(
  format('select public.reactivate_membership(%L)', current_setting('tests.pam')),
  'P0001', 'invalid_membership_state', 'an active membership cannot be reactivated'
);

-- Scenario 8: never zero owners.
select throws_ok(
  format('select public.deactivate_membership(%L)', current_setting('tests.dani')),
  'P0001', 'last_owner', 'the only owner cannot be deactivated'
);
select throws_ok(
  format('select public.change_membership_role(%L, %L)', current_setting('tests.dani'), 'manager'),
  'P0001', 'last_owner', 'nor demoted'
);
select throws_ok(
  $$ select public.leave_establishment('1b000000-0000-4000-8000-000000000001') $$,
  'P0001', 'last_owner', 'nor leave'
);
select lives_ok(
  format('select public.change_membership_role(%L, %L)', current_setting('tests.gil'), 'owner'),
  'a second owner is born from a role change'
);
select lives_ok(
  $$ select public.leave_establishment('1b000000-0000-4000-8000-000000000001') $$,
  'then the first owner can leave (Q4)'
);

-- Anyone on the team leaves on her own (Q4); outsiders cannot.
select tests.act_as('11000000-0000-4000-8000-000000000003');
select lives_ok(
  $$ select public.leave_establishment('1b000000-0000-4000-8000-000000000001') $$,
  'a member leaves the establishment on her own'
);
select throws_ok(
  $$ select public.leave_establishment('1b000000-0000-4000-8000-000000000001') $$,
  '42501', null, 'and cannot leave twice'
);

-- ---------------------------------------------------------------------------
-- Invitations of someone who stops being an active owner stop working.
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_user('dona1@example.test', 'Dona Um', '12000000-0000-4000-8000-000000000001');
select tests.create_user('dona2@example.test', 'Dona Dois', '12000000-0000-4000-8000-000000000002');
select tests.create_user('acc1@example.test', 'Convidada Um', '12000000-0000-4000-8000-000000000003');
select tests.create_user('acc2@example.test', 'Convidada Dois', '12000000-0000-4000-8000-000000000004');
select tests.create_user('dona3@example.test', 'Dona Tres', '12000000-0000-4000-8000-000000000005');
select tests.create_establishment('12000000-0000-4000-8000-000000000001', 'Salao das Socias', 'salon', '1c000000-0000-4000-8000-000000000001');
select set_config('tests.dona2', tests.add_member('1c000000-0000-4000-8000-000000000001', '12000000-0000-4000-8000-000000000002', 'owner')::text, true);
select set_config('tests.dona3', tests.add_member('1c000000-0000-4000-8000-000000000001', '12000000-0000-4000-8000-000000000005', 'owner')::text, true);
select tests.add_staff('1c000000-0000-4000-8000-000000000001', 'Convidada Dois', null, false, '1c000000-0000-4000-8000-00000000f001');
select tests.add_staff('1c000000-0000-4000-8000-000000000001', 'Quem Aceitou', null, false, '1c000000-0000-4000-8000-00000000f002');

select tests.act_as('12000000-0000-4000-8000-000000000002');
select set_config('tests.f3_email',
  (select invitation_id::text from public.create_invitation('1c000000-0000-4000-8000-000000000001', 'manager', 'acc1@example.test')), true);
select set_config('tests.f3_token',
  (select token from public.create_invitation('1c000000-0000-4000-8000-000000000001', 'manager')), true);
select tests.act_as('12000000-0000-4000-8000-000000000004');
select set_config('tests.f3_link', public.accept_invitation_link(current_setting('tests.f3_token'))::text, true);
select tests.act_as('12000000-0000-4000-8000-000000000005');
select set_config('tests.f3_demoted',
  (select invitation_id::text from public.create_invitation('1c000000-0000-4000-8000-000000000001', 'professional', 'acc2@example.test', '1c000000-0000-4000-8000-00000000f001')), true);

-- The first owner deactivates the second one and demotes the third.
select tests.act_as('12000000-0000-4000-8000-000000000001');
select public.deactivate_membership(current_setting('tests.dona2')::uuid, 'Saiu da sociedade');
select public.change_membership_role(current_setting('tests.dona3')::uuid, 'manager');
select tests.act_as_postgres();
select results_eq(
  $$ select status::text from public.invitations
     where id in (current_setting('tests.f3_email')::uuid, current_setting('tests.f3_link')::uuid,
       current_setting('tests.f3_demoted')::uuid) $$,
  $$ values ('cancelled'), ('cancelled'), ('cancelled') $$,
  'the pending and waiting invitations of a former owner are cancelled'
);
select is(
  (select count(*)::int from public.audit_log
   where action = 'invitation.cancelled' and reason = 'inviter_no_longer_owner'
     and establishment_id = '1c000000-0000-4000-8000-000000000001'),
  3,
  'and each cancellation is logged with its reason'
);
select tests.act_as('12000000-0000-4000-8000-000000000003');
select throws_ok(
  format('select public.accept_invitation(%L)', current_setting('tests.f3_email')),
  'P0001', 'invitation_not_pending', 'the invitee of a former owner cannot get in'
);
select tests.act_as('12000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.confirm_invitation(%L)', current_setting('tests.f3_link')),
  'P0001', 'invitation_not_pending', 'nor be confirmed by the remaining owner'
);

-- Second barrier: accepting and confirming check the inviter again.
select tests.act_as_postgres();
update public.invitations set status = 'pending' where id = current_setting('tests.f3_email')::uuid;
update public.invitations set status = 'awaiting_confirmation' where id = current_setting('tests.f3_link')::uuid;
select tests.act_as('12000000-0000-4000-8000-000000000003');
select throws_ok(
  format('select public.accept_invitation(%L)', current_setting('tests.f3_email')),
  'P0001', 'invitation_revoked', 'an invitation whose inviter is no longer an owner is refused at accept'
);
select tests.act_as('12000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.confirm_invitation(%L)', current_setting('tests.f3_link')),
  'P0001', 'invitation_revoked', 'and at confirm'
);

-- ---------------------------------------------------------------------------
-- Before confirming a link, the owner sees who accepted it (FR-016).
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_user('quem.aceitou@example.test', 'Quem Aceitou', '12000000-0000-4000-8000-000000000006');
select tests.act_as('12000000-0000-4000-8000-000000000001');
select set_config('tests.f4_token',
  (select token from public.create_invitation('1c000000-0000-4000-8000-000000000001', 'professional', null, '1c000000-0000-4000-8000-00000000f002')), true);
select tests.act_as('12000000-0000-4000-8000-000000000006');
select set_config('tests.f4_invitation', public.accept_invitation_link(current_setting('tests.f4_token'))::text, true);
select tests.act_as('12000000-0000-4000-8000-000000000001');
select results_eq(
  $$ select invitation_id, role::text, acceptor_name, acceptor_email_masked
     from public.list_awaiting_confirmations('1c000000-0000-4000-8000-000000000001')
     where invitation_id = current_setting('tests.f4_invitation')::uuid $$,
  format(
    $$ values (%L::uuid, 'professional', 'Quem Aceitou', 'q***@example.test') $$,
    current_setting('tests.f4_invitation')
  ),
  'the owner sees the name and the masked e-mail of who accepted a link'
);
select tests.act_as('12000000-0000-4000-8000-000000000005');
select throws_ok(
  $$ select * from public.list_awaiting_confirmations('1c000000-0000-4000-8000-000000000001') $$,
  '42501', null, 'a manager does not see who is waiting'
);
select tests.act_as('12000000-0000-4000-8000-000000000006');
select throws_ok(
  $$ select * from public.list_awaiting_confirmations('1c000000-0000-4000-8000-000000000001') $$,
  '42501', null, 'nor the person who accepted'
);

select * from finish();
rollback;
