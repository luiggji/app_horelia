-- Support access (spec 001, US-005 scenarios 4 to 6, FR-021; Q1, ADR-0025):
-- read-only, with a reason, up to 60 minutes, seen by the owner.
begin;

select plan(31);

select tests.create_user('sup@horelia.test', 'Suporte Um', '40000000-0000-4000-8000-000000000001');
select tests.create_user('sup2@horelia.test', 'Suporte Dois', '40000000-0000-4000-8000-000000000002');
select tests.create_user('ana@example.com', 'Ana Dona', '40000000-0000-4000-8000-000000000003');
select tests.create_user('bob@example.com', 'Bob Dono', '40000000-0000-4000-8000-000000000004');
select tests.create_user('adm@horelia.test', 'Admin', '40000000-0000-4000-8000-000000000005');
select tests.add_platform_role('40000000-0000-4000-8000-000000000001', 'support');
select tests.add_platform_role('40000000-0000-4000-8000-000000000002', 'support');
select tests.add_platform_role('40000000-0000-4000-8000-000000000005', 'admin');

select tests.create_establishment('40000000-0000-4000-8000-000000000003', 'Salao Ana', 'salon', '4a000000-0000-4000-8000-000000000001');
select tests.create_establishment('40000000-0000-4000-8000-000000000004', 'Salao Bob', 'salon', '4a000000-0000-4000-8000-000000000002');
select tests.complete_establishment('4a000000-0000-4000-8000-000000000001');
select tests.complete_establishment('4a000000-0000-4000-8000-000000000002');

-- Without an open access, support reads nothing.
select tests.act_as('40000000-0000-4000-8000-000000000001');
select is_empty($$ select * from public.establishments $$, 'support without an access reads no establishment');
select throws_ok(
  $$ select * from public.read_establishment_private('4a000000-0000-4000-8000-000000000001') $$,
  '42501', null, 'nor the private data'
);

-- Opening needs a reason and 1 to 60 minutes.
select throws_ok(
  $$ select public.open_support_access('4a000000-0000-4000-8000-000000000001', ' ') $$,
  'P0001', 'reason_required', 'an access needs a reason'
);
select throws_ok(
  $$ select public.open_support_access('4a000000-0000-4000-8000-000000000001', 'Ajuda com a agenda', 61) $$,
  'P0001', 'invalid_duration', 'at most 60 minutes'
);
select throws_ok(
  $$ select public.open_support_access('4a000000-0000-4000-8000-000000000001', 'Ajuda com a agenda', 0) $$,
  'P0001', 'invalid_duration', 'at least 1 minute'
);

-- Scenario 4: support reads the salon while the access lasts.
select set_config(
  'tests.grant',
  public.open_support_access('4a000000-0000-4000-8000-000000000001', 'Dona pediu ajuda com a agenda', 30)::text,
  true
);
select results_eq(
  $$ select id from public.establishments $$,
  $$ values ('4a000000-0000-4000-8000-000000000001'::uuid) $$,
  'with an access, support reads that establishment and no other'
);
select is((select count(*)::int from public.memberships), 1, 'and its team');
select results_eq(
  $$ select document_type, document_number from public.read_establishment_private('4a000000-0000-4000-8000-000000000001') $$,
  $$ values ('cpf', '52998224725') $$,
  'support reads the private data through the logged function'
);
select throws_ok(
  $$ select * from public.read_establishment_private('4a000000-0000-4000-8000-000000000002') $$,
  '42501', null, 'but not those of another establishment'
);

-- Support changes nothing.
select is(
  tests.affected($$ update public.establishments set tagline = 'Mudado pelo suporte' $$),
  0, 'support cannot edit the establishment'
);
select throws_ok(
  $$ update public.establishments_private set contact_email = 'sup@horelia.test' $$,
  '42501', null, 'nor its private data'
);
select throws_ok(
  $$ select public.close_establishment('4a000000-0000-4000-8000-000000000001') $$,
  '42501', null, 'nor act as the owner'
);
select throws_ok(
  $$ select public.create_invitation('4a000000-0000-4000-8000-000000000001', 'manager', 'x@example.com') $$,
  '42501', null, 'nor invite anyone'
);

-- The owner sees the access and the read in her log (FR-021, Q1).
select tests.act_as('40000000-0000-4000-8000-000000000003');
select results_eq(
  $$ select action, actor_id, actor_capacity, reason from public.audit_log
     where action in ('support_access.opened', 'establishment_private.read') order by action $$,
  $$ values
       ('establishment_private.read', '40000000-0000-4000-8000-000000000001'::uuid, 'platform_support', null::text),
       ('support_access.opened', '40000000-0000-4000-8000-000000000001'::uuid, 'platform_support', 'Dona pediu ajuda com a agenda') $$,
  'the owner sees who opened the access, why, and that the private data were read'
);
select is(
  (select count(*)::int from public.support_access_grants),
  1, 'and the access itself'
);

-- Only who opened it, or the admin, ends it.
select tests.act_as('40000000-0000-4000-8000-000000000002');
select throws_ok(
  format('select public.close_support_access(%L)', current_setting('tests.grant')),
  '42501', null, 'another support person cannot end it'
);
select tests.act_as('40000000-0000-4000-8000-000000000001');
select lives_ok(
  format('select public.close_support_access(%L)', current_setting('tests.grant')),
  'support ends its access before the time'
);
select is_empty($$ select * from public.establishments $$, 'and reads nothing after that');
select lives_ok(
  format('select public.close_support_access(%L)', current_setting('tests.grant')),
  'ending it again changes nothing'
);

-- Scenario 5: an expired access reads nothing.
select tests.act_as_postgres();
insert into public.support_access_grants (establishment_id, support_profile_id, reason, starts_at, expires_at)
values ('4a000000-0000-4000-8000-000000000002', '40000000-0000-4000-8000-000000000001', 'Pedido antigo da dona',
  now() - interval '2 hours', now() - interval '1 hour');
select tests.act_as('40000000-0000-4000-8000-000000000001');
select is_empty($$ select * from public.establishments $$, 'an expired access reads nothing');
select throws_ok(
  $$ select * from public.read_establishment_private('4a000000-0000-4000-8000-000000000002') $$,
  '42501', null, 'not even the private data'
);

-- A revoked support role loses even an open access.
select set_config('tests.grant_bob', public.open_support_access('4a000000-0000-4000-8000-000000000002', 'Novo pedido')::text, true);
select tests.act_as_postgres();
update public.platform_roles set revoked_at = now() where profile_id = '40000000-0000-4000-8000-000000000001';
select tests.act_as('40000000-0000-4000-8000-000000000001');
select is_empty($$ select * from public.establishments $$, 'without the support role, an open access reads nothing');

-- Scenario 6: without the support role nobody opens an access.
select tests.act_as('40000000-0000-4000-8000-000000000003');
select throws_ok(
  $$ select public.open_support_access('4a000000-0000-4000-8000-000000000002', 'Curiosidade') $$,
  '42501', null, 'an owner cannot open a support access'
);

-- The admin reads the private data, logged as admin, and can end an access.
select tests.act_as('40000000-0000-4000-8000-000000000005');
select is(
  (select contact_email from public.read_establishment_private('4a000000-0000-4000-8000-000000000002')),
  'contato@example.com',
  'the admin reads the private data through the same function'
);
select is(
  (select actor_capacity from public.audit_log
   where action = 'establishment_private.read' and establishment_id = '4a000000-0000-4000-8000-000000000002'),
  'platform_admin',
  'logged as an admin read'
);
select lives_ok(
  format('select public.close_support_access(%L)', current_setting('tests.grant_bob')),
  'the admin ends a support access'
);

-- ---------------------------------------------------------------------------
-- Limits: a real reason, one open access per establishment, at most five
-- open at a time per support person.
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_establishment('40000000-0000-4000-8000-000000000004', 'Filial Um', 'salon', '4b000000-0000-4000-8000-000000000001');
select tests.create_establishment('40000000-0000-4000-8000-000000000004', 'Filial Dois', 'salon', '4b000000-0000-4000-8000-000000000002');
select tests.create_establishment('40000000-0000-4000-8000-000000000004', 'Filial Tres', 'salon', '4b000000-0000-4000-8000-000000000003');
select tests.create_establishment('40000000-0000-4000-8000-000000000004', 'Filial Quatro', 'salon', '4b000000-0000-4000-8000-000000000004');
select tests.create_establishment('40000000-0000-4000-8000-000000000004', 'Filial Cinco', 'salon', '4b000000-0000-4000-8000-000000000005');
select tests.create_establishment('40000000-0000-4000-8000-000000000004', 'Filial Seis', 'salon', '4b000000-0000-4000-8000-000000000006');
select tests.act_as('40000000-0000-4000-8000-000000000002');
select throws_ok(
  $$ select public.open_support_access('4b000000-0000-4000-8000-000000000001', 'Ajuda') $$,
  'P0001', 'reason_too_short', 'the reason needs at least 10 characters'
);
select lives_ok(
  $$ select public.open_support_access('4b000000-0000-4000-8000-000000000001', 'Dona pediu ajuda') $$,
  'support opens an access with a real reason'
);
select throws_ok(
  $$ select public.open_support_access('4b000000-0000-4000-8000-000000000001', 'Outro pedido da dona') $$,
  'P0001', 'support_access_already_open', 'one open access per establishment is enough'
);
select lives_ok(
  $$ select public.open_support_access(e.id, 'Revisão do cadastro')
     from (values
       ('4b000000-0000-4000-8000-000000000002'::uuid), ('4b000000-0000-4000-8000-000000000003'::uuid),
       ('4b000000-0000-4000-8000-000000000004'::uuid), ('4b000000-0000-4000-8000-000000000005'::uuid)
     ) as e(id) $$,
  'up to five accesses open at the same time'
);
select throws_ok(
  $$ select public.open_support_access('4b000000-0000-4000-8000-000000000006', 'Revisão do cadastro') $$,
  'P0001', 'too_many_support_accesses', 'a sixth one is refused until another ends'
);

select * from finish();
rollback;
