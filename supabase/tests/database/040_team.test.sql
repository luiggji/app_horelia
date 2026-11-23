-- Team: invitations and memberships (spec 001, US-003, FR-013 to FR-018,
-- SC-004). This part covers the invitations table; the team functions of
-- migration 8 are tested below it.
begin;

select plan(14);

select tests.create_user('ana@exemplo.com', 'Ana Dona', '10000000-0000-4000-8000-000000000001');
select tests.create_user('mia@exemplo.com', 'Mia Gerente', '10000000-0000-4000-8000-000000000002');
select tests.create_user('ive@exemplo.com', 'Ive Convidada', '10000000-0000-4000-8000-000000000003');
select tests.create_user('oto@exemplo.com', 'Oto Outra', '10000000-0000-4000-8000-000000000004');

select tests.create_establishment('10000000-0000-4000-8000-000000000001', 'Studio Ana', 'studio', '1a000000-0000-4000-8000-000000000001');
select tests.add_member('1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000002', 'manager');

select tests.add_invitation(
  '1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001',
  'professional', 'Ive@Exemplo.com'
);
select tests.add_invitation(
  '1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001',
  'manager', null, 'token-do-link'
);
select tests.add_invitation(
  '1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001',
  'professional', 'ive@exemplo.com', null, now() - interval '1 day'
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
  (select count(*)::int from public.invitations where email = 'ive@exemplo.com'),
  2,
  'the invitee reads the invitations sent to her e-mail'
);
select is_empty(
  $$ select * from public.invitations where token_hash is not null $$,
  'and not the link invitations'
);
select tests.act_as('10000000-0000-4000-8000-000000000004');
select is_empty($$ select * from public.invitations $$, 'another person reads none');
select tests.act_as_anon();
select throws_ok($$ select * from public.invitations $$, '42501', null, 'a visitor cannot read invitations');

-- Nobody writes directly.
select tests.act_as('10000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ insert into public.invitations (establishment_id, role, email, invited_by)
     values ('1a000000-0000-4000-8000-000000000001', 'manager', 'x@exemplo.com', '10000000-0000-4000-8000-000000000001') $$,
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
  $$ select tests.add_invitation('1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001', 'owner', 'x@exemplo.com') $$,
  '23514', null, 'an invitation never offers the owner role'
);
select throws_ok(
  $$ insert into public.invitations (establishment_id, role, email, token_hash, invited_by)
     values ('1a000000-0000-4000-8000-000000000001', 'manager', 'x@exemplo.com', 'abc', '10000000-0000-4000-8000-000000000001') $$,
  '23514', null, 'an invitation is by e-mail or by link, not both'
);
select throws_ok(
  $$ update public.invitations set status = 'expired' $$,
  '23514', null, 'the expired status is never stored'
);

-- Read-only when closed.
select tests.set_establishment_status('1a000000-0000-4000-8000-000000000001', 'closed');
select throws_ok(
  $$ select tests.add_invitation('1a000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001', 'manager', 'y@exemplo.com') $$,
  'P0001', 'establishment_closed', 'a closed establishment sends no invitation'
);

select * from finish();
rollback;
