-- Isolation between establishments (constitution, principle I; spec 001,
-- US-002, FR-025, SC-001, SC-005). Salon A and Salon B, one person of each
-- role, a person who works in both, and a person whose membership in A was
-- deactivated. One section per table with establishment_id.
begin;

select plan(159);

-- People.
select tests.create_user('ana@a.test', 'Ana Dona A', 'f0000000-0000-4000-8000-000000000001');
select tests.create_user('mia@a.test', 'Mia Gerente A', 'f0000000-0000-4000-8000-000000000002');
select tests.create_user('pri@ab.test', 'Pri Profissional A e B', 'f0000000-0000-4000-8000-000000000003');
select tests.create_user('ex@a.test', 'Ex Desativada A', 'f0000000-0000-4000-8000-000000000004');
select tests.create_user('bob@b.test', 'Bob Dono B', 'f0000000-0000-4000-8000-000000000005');
select tests.create_user('sup@horelia.test', 'Suporte', 'f0000000-0000-4000-8000-000000000006');

-- Salon A and Salon B, complete and approved.
select tests.create_establishment('f0000000-0000-4000-8000-000000000001', 'Salao A', 'salon', 'fa000000-0000-4000-8000-00000000000a');
select tests.create_establishment('f0000000-0000-4000-8000-000000000005', 'Salao B', 'salon', 'fa000000-0000-4000-8000-00000000000b');
select tests.complete_establishment('fa000000-0000-4000-8000-00000000000a');
select tests.complete_establishment('fa000000-0000-4000-8000-00000000000b');
select tests.set_establishment_status('fa000000-0000-4000-8000-00000000000a', 'approved');
select tests.set_establishment_status('fa000000-0000-4000-8000-00000000000b', 'approved');
select tests.add_member('fa000000-0000-4000-8000-00000000000a', 'f0000000-0000-4000-8000-000000000002', 'manager');
select tests.add_member('fa000000-0000-4000-8000-00000000000a', 'f0000000-0000-4000-8000-000000000003', 'professional');
select tests.add_member('fa000000-0000-4000-8000-00000000000b', 'f0000000-0000-4000-8000-000000000003', 'professional');
select tests.add_member('fa000000-0000-4000-8000-00000000000a', 'f0000000-0000-4000-8000-000000000004', 'professional', 'inactive');
select tests.add_platform_role('f0000000-0000-4000-8000-000000000006', 'support');
select tests.add_support_access('fa000000-0000-4000-8000-00000000000a', 'f0000000-0000-4000-8000-000000000006');

-- ---------------------------------------------------------------------------
-- establishments
-- ---------------------------------------------------------------------------
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select is_empty(
  $$ select * from public.establishments where id = 'fa000000-0000-4000-8000-00000000000b' $$,
  'establishments: the owner of A does not read B'
);
select is(
  tests.affected($$ update public.establishments set tagline = 'Invadido' where id = 'fa000000-0000-4000-8000-00000000000b' $$),
  0,
  'establishments: the owner of A cannot edit B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select is_empty(
  $$ select * from public.establishments where id = 'fa000000-0000-4000-8000-00000000000b' $$,
  'establishments: the manager of A does not read B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select results_eq(
  $$ select id from public.establishments where id = 'fa000000-0000-4000-8000-00000000000a' $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'establishments: acting in A, the professional of both gets only A (SC-005)'
);
select is(
  tests.affected($$ update public.establishments set tagline = 'Mudado' $$),
  0,
  'establishments: her professional role edits neither A nor B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select is_empty(
  $$ select * from public.establishments $$,
  'establishments: a deactivated membership reads nothing'
);
select is(
  tests.affected($$ update public.establishments set tagline = 'Mudado' $$),
  0,
  'establishments: a deactivated membership edits nothing'
);
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select results_eq(
  $$ select id from public.establishments $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'establishments: support with access to A reads A and not B'
);
select tests.act_as_postgres();
select is(
  (select name from public.establishments where id = 'fa000000-0000-4000-8000-00000000000b'),
  'Salao B',
  'establishments: nothing changed in B'
);

-- ---------------------------------------------------------------------------
-- establishments_private
-- ---------------------------------------------------------------------------
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select results_eq(
  $$ select establishment_id from public.establishments_private $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'establishments_private: the owner of A reads only A'
);
-- Straight, nobody writes it (spec 010, note R-N2); through the function of
-- the registration, B is not found for the owner of A.
select throws_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', 'fa000000-0000-4000-8000-00000000000b',
    '{"contact_email": "invadido@a.test"}'),
  'P0002', 'not_found',
  'establishments_private: the owner of A cannot edit B'
);
select throws_ok(
  $$ insert into public.establishments_private (establishment_id) values (gen_random_uuid()) $$,
  '42501', null,
  'establishments_private: nobody inserts directly'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select is_empty(
  $$ select * from public.establishments_private $$,
  'establishments_private: the professional of both reads neither'
);
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select is_empty(
  $$ select * from public.establishments_private $$,
  'establishments_private: support reads it only through the logged function (Q1)'
);
select tests.act_as_postgres();
select is(
  (select contact_email from public.establishments_private where establishment_id = 'fa000000-0000-4000-8000-00000000000b'),
  'contato@example.com',
  'establishments_private: nothing changed in B'
);

-- ---------------------------------------------------------------------------
-- memberships
-- ---------------------------------------------------------------------------
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select is(
  (select count(*)::int from public.memberships where establishment_id = 'fa000000-0000-4000-8000-00000000000a'),
  4,
  'memberships: the owner of A reads the team of A'
);
select is_empty(
  $$ select * from public.memberships where establishment_id = 'fa000000-0000-4000-8000-00000000000b' $$,
  'memberships: and nothing of B'
);
select throws_ok(
  $$ update public.memberships set role = 'owner' where establishment_id = 'fa000000-0000-4000-8000-00000000000b' $$,
  '42501', null,
  'memberships: nobody writes directly, only through the functions'
);
select throws_ok(
  $$ insert into public.memberships (establishment_id, profile_id, role)
     values ('fa000000-0000-4000-8000-00000000000b', 'f0000000-0000-4000-8000-000000000001', 'owner') $$,
  '42501', null,
  'memberships: nobody joins B by inserting a row'
);
select throws_ok(
  $$ delete from public.memberships $$,
  '42501', null,
  'memberships: nobody deletes directly'
);
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select profile_id from public.memberships $$,
  $$ values ('f0000000-0000-4000-8000-000000000002'::uuid) $$,
  'memberships: the manager reads only her own membership (Q5)'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select results_eq(
  $$ select establishment_id from public.memberships order by establishment_id $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid), ('fa000000-0000-4000-8000-00000000000b'::uuid) $$,
  'memberships: the professional of both reads her two memberships and no colleague'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select results_eq(
  $$ select status::text from public.memberships $$,
  $$ values ('inactive') $$,
  'memberships: a deactivated person sees only her own inactive membership'
);
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select is_empty(
  $$ select * from public.memberships where establishment_id = 'fa000000-0000-4000-8000-00000000000b' $$,
  'memberships: support with access to A reads nothing of B'
);

-- ---------------------------------------------------------------------------
-- support_access_grants
-- ---------------------------------------------------------------------------
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select is(
  (select count(*)::int from public.support_access_grants),
  1,
  'support_access_grants: the owner of A sees the access to A'
);
select tests.act_as('f0000000-0000-4000-8000-000000000005');
select is_empty(
  $$ select * from public.support_access_grants $$,
  'support_access_grants: the owner of B sees nothing of A'
);
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select is_empty(
  $$ select * from public.support_access_grants $$,
  'support_access_grants: the manager of A does not see them (Q5)'
);
select throws_ok(
  $$ insert into public.support_access_grants (establishment_id, support_profile_id, reason, expires_at)
     values ('fa000000-0000-4000-8000-00000000000b', 'f0000000-0000-4000-8000-000000000002', 'x', now() + interval '1 minute') $$,
  '42501', null,
  'support_access_grants: nobody opens an access by inserting a row'
);
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select throws_ok(
  $$ update public.support_access_grants set expires_at = now() + interval '1 day' $$,
  '42501', null,
  'support_access_grants: support cannot extend its own access'
);

-- ---------------------------------------------------------------------------
-- invitations
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.add_invitation(
  'fa000000-0000-4000-8000-00000000000a', 'f0000000-0000-4000-8000-000000000001',
  'professional', 'nova@a.test'
);
select tests.add_invitation(
  'fa000000-0000-4000-8000-00000000000b', 'f0000000-0000-4000-8000-000000000005',
  'manager', null, 'link-do-b'
);
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select results_eq(
  $$ select establishment_id from public.invitations $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'invitations: the owner of A reads only the invitations of A'
);
select throws_ok(
  $$ update public.invitations set role = 'manager' where establishment_id = 'fa000000-0000-4000-8000-00000000000b' $$,
  '42501', null,
  'invitations: nobody changes an invitation of B directly'
);
select tests.act_as('f0000000-0000-4000-8000-000000000005');
select results_eq(
  $$ select establishment_id from public.invitations $$,
  $$ values ('fa000000-0000-4000-8000-00000000000b'::uuid) $$,
  'invitations: the owner of B reads only the invitations of B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select is_empty(
  $$ select * from public.invitations $$,
  'invitations: the professional of both reads none'
);
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select results_eq(
  $$ select establishment_id from public.invitations $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'invitations: support with access to A reads A and not B'
);

-- ---------------------------------------------------------------------------
-- audit_log
-- ---------------------------------------------------------------------------
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select ok(
  exists (select 1 from public.audit_log)
    and not exists (
      select 1 from public.audit_log
      where establishment_id is distinct from 'fa000000-0000-4000-8000-00000000000a'
    ),
  'audit_log: the owner of A reads the log of A and nothing else'
);
select tests.act_as('f0000000-0000-4000-8000-000000000005');
select is_empty(
  $$ select * from public.audit_log where establishment_id = 'fa000000-0000-4000-8000-00000000000a' $$,
  'audit_log: the owner of B reads nothing of A'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select is_empty(
  $$ select * from public.audit_log $$,
  'audit_log: the professional of both reads neither log'
);

-- ---------------------------------------------------------------------------
-- Functions of migration 7, called with an id of B
-- ---------------------------------------------------------------------------
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select public.establishment_missing_requirements('fa000000-0000-4000-8000-00000000000b') $$,
  '42501', null,
  'functions: the owner of A cannot see what B lacks'
);
select throws_ok(
  $$ select public.submit_establishment_for_review('fa000000-0000-4000-8000-00000000000b') $$,
  '42501', null,
  'functions: the owner of A cannot send B for review'
);
select throws_ok(
  $$ select public.close_establishment('fa000000-0000-4000-8000-00000000000b') $$,
  '42501', null,
  'functions: the owner of A cannot close B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select throws_ok(
  $$ select public.close_establishment('fa000000-0000-4000-8000-00000000000a') $$,
  '42501', null,
  'functions: the professional of A and B cannot close either'
);

-- ---------------------------------------------------------------------------
-- Functions of migration 8, called with an id of B. The owner of A is also
-- made a professional of B: her owner role must not reach B.
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.add_member('fa000000-0000-4000-8000-00000000000b', 'f0000000-0000-4000-8000-000000000001', 'professional');
select set_config(
  'tests.b_invitation',
  tests.add_invitation(
    'fa000000-0000-4000-8000-00000000000b', 'f0000000-0000-4000-8000-000000000005',
    'professional', 'outra@b.test'
  )::text,
  true
);
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select public.create_invitation('fa000000-0000-4000-8000-00000000000b', 'professional', 'x@b.test') $$,
  '42501', null,
  'functions: the owner of A, professional of B, cannot invite to B'
);
select throws_ok(
  format('select public.cancel_invitation(%L)', current_setting('tests.b_invitation')),
  '42501', null,
  'functions: nor cancel an invitation of B'
);
select throws_ok(
  format('select public.confirm_invitation(%L)', current_setting('tests.b_invitation')),
  '42501', null,
  'functions: nor confirm an invitation of B'
);
select throws_ok(
  $$ select public.change_membership_role(
       (select m.id from public.memberships m
        where m.establishment_id = 'fa000000-0000-4000-8000-00000000000b'
          and m.profile_id = 'f0000000-0000-4000-8000-000000000001'), 'owner') $$,
  '42501', null,
  'functions: nor promote herself in B'
);
select tests.act_as_postgres();
select set_config(
  'tests.bob_membership',
  (select id::text from public.memberships where profile_id = 'f0000000-0000-4000-8000-000000000005'),
  true
);
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.deactivate_membership(%L)', current_setting('tests.bob_membership')),
  '42501', null,
  'functions: nor deactivate the owner of B'
);
select throws_ok(
  format('select public.reactivate_membership(%L)', current_setting('tests.bob_membership')),
  '42501', null,
  'functions: nor reactivate anyone in B'
);
select throws_ok(
  $$ select * from public.list_awaiting_confirmations('fa000000-0000-4000-8000-00000000000b') $$,
  '42501', null,
  'functions: nor see who is waiting for confirmation in B'
);

-- ---------------------------------------------------------------------------
-- Functions of migration 9, called with an id of B
-- ---------------------------------------------------------------------------
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select * from public.read_establishment_private('fa000000-0000-4000-8000-00000000000b') $$,
  '42501', null,
  'functions: the owner of A cannot read the private data of B'
);
select throws_ok(
  $$ select * from public.get_establishment_review('fa000000-0000-4000-8000-00000000000b') $$,
  '42501', null,
  'functions: nor the review data of B'
);
select throws_ok(
  $$ select public.open_support_access('fa000000-0000-4000-8000-00000000000b', 'Quero ver') $$,
  '42501', null,
  'functions: nor open an access to B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select throws_ok(
  $$ select * from public.read_establishment_private('fa000000-0000-4000-8000-00000000000b') $$,
  '42501', null,
  'functions: support with access to A cannot read the private data of B'
);

-- ---------------------------------------------------------------------------
-- Spec 004: subscriptions (the plan of each salon)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.set_plan('fa000000-0000-4000-8000-00000000000a', 'flor');
select tests.set_plan('fa000000-0000-4000-8000-00000000000b', 'buque');
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select results_eq(
  $$ select establishment_id from public.subscriptions $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'subscriptions: the owner of A reads only the plan of A'
);
select throws_ok(
  $$ update public.subscriptions set plan_id = plan_id $$,
  '42501', null,
  'subscriptions: no direct write'
);
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select results_eq(
  $$ select establishment_id from public.subscriptions $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'subscriptions: support with access to A reads A and not B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select is_empty(
  $$ select * from public.subscriptions $$,
  'subscriptions: a deactivated membership reads nothing'
);

-- ---------------------------------------------------------------------------
-- Spec 004: establishment_niches (order of the categories)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
insert into public.establishment_niches (establishment_id, niche_id, position)
select x.e::uuid, n.id, 1 from public.niches n, (values ('fa000000-0000-4000-8000-00000000000a'), ('fa000000-0000-4000-8000-00000000000b')) as x (e) where n.code = 'cabelo';
-- From here on, Ana (owner of A) is also a professional of B (above).
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select establishment_id from public.establishment_niches $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'establishment_niches: the manager of A reads only A'
);
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.reorder_niches(%L, array[]::uuid[])', 'fa000000-0000-4000-8000-00000000000b'),
  '42501', null,
  'establishment_niches: the owner of A cannot order the categories of B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select results_eq(
  $$ select establishment_id from public.establishment_niches $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid), ('fa000000-0000-4000-8000-00000000000b'::uuid) $$,
  'establishment_niches: the professional of both reads the order of each'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select is_empty(
  $$ select * from public.establishment_niches $$,
  'establishment_niches: a deactivated membership reads nothing'
);

-- ---------------------------------------------------------------------------
-- Spec 004: services, service_variants, service_addons
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.add_service('fa000000-0000-4000-8000-00000000000a', 'cabelo-corte', 'Corte A', 9000, 60, 'fa000000-0000-4000-8000-0000000005a1');
select tests.add_service('fa000000-0000-4000-8000-00000000000b', 'cabelo-corte', 'Corte B', 9000, 60, 'fa000000-0000-4000-8000-0000000005b1');
insert into public.service_variants (id, establishment_id, service_id, name, duration_minutes, price_cents, position)
values ('fa000000-0000-4000-8000-0000000006b1', 'fa000000-0000-4000-8000-00000000000b', 'fa000000-0000-4000-8000-0000000005b1', 'Curto', 60, 9000, 1);
insert into public.service_addons (id, establishment_id, service_id, name, duration_minutes, price_cents, position)
values ('fa000000-0000-4000-8000-0000000007b1', 'fa000000-0000-4000-8000-00000000000b', 'fa000000-0000-4000-8000-0000000005b1', 'Hidratação', 20, 4000, 1);
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select establishment_id from public.services $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'services: the manager of A reads only A'
);
select is_empty(
  $$ select * from public.service_variants union all select * from public.service_addons $$,
  'service_variants, service_addons: the manager of A reads nothing of B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.save_service(%L, %L)', 'fa000000-0000-4000-8000-00000000000b', jsonb_build_object(
    'service_type_id', tests.type_id('cabelo-corte'), 'name', 'Invasor', 'price_mode', 'fixed',
    'price_cents', 100, 'duration_minutes', 30)),
  '42501', null,
  'services: the owner of A (professional of B) cannot create a service in B'
);
select throws_ok(
  $$ select public.set_service_status('fa000000-0000-4000-8000-0000000005b1', 'deleted') $$,
  '42501', null,
  'services: nor delete a service of B'
);
select throws_ok(
  format('select public.save_service(%L, %L)', 'fa000000-0000-4000-8000-00000000000a', jsonb_build_object(
    'id', 'fa000000-0000-4000-8000-0000000005a1', 'service_type_id', tests.type_id('cabelo-corte-infantil'),
    'name', 'Corte A', 'price_mode', 'fixed', 'options_title', 'Comprimento',
    'variants', jsonb_build_array(
      jsonb_build_object('id', 'fa000000-0000-4000-8000-0000000006b1', 'name', 'Curto', 'duration_minutes', 30, 'price_cents', 100),
      jsonb_build_object('name', 'Longo', 'duration_minutes', 30, 'price_cents', 100)))),
  '42501', null,
  'service_variants: a forged document with a variant of B is refused'
);
select throws_ok(
  format('select public.save_service(%L, %L)', 'fa000000-0000-4000-8000-00000000000a', jsonb_build_object(
    'id', 'fa000000-0000-4000-8000-0000000005a1', 'service_type_id', tests.type_id('cabelo-corte'),
    'name', 'Corte A', 'price_mode', 'fixed', 'price_cents', 9000, 'duration_minutes', 60,
    'addons', jsonb_build_array(
      jsonb_build_object('id', 'fa000000-0000-4000-8000-0000000007b1', 'name', 'Hidratação', 'duration_minutes', 0, 'price_cents', 0)))),
  '42501', null,
  'service_addons: a forged document with an add-on of B is refused'
);
select throws_ok(
  $$ insert into public.service_variants (establishment_id, service_id, name, duration_minutes, price_cents, position)
     values ('fa000000-0000-4000-8000-00000000000a', 'fa000000-0000-4000-8000-0000000005b1', 'X', 30, 100, 1) $$,
  '42501', null,
  'service_variants: no direct insert'
);
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select results_eq(
  $$ select establishment_id from public.services $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'services: support with access to A reads A and not B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select is_empty(
  $$ select * from public.services $$,
  'services: a deactivated membership reads nothing'
);
select tests.act_as_postgres();
select results_eq(
  $$ select v.name, v.duration_minutes, v.price_cents, a.duration_minutes
     from public.service_variants v, public.service_addons a
     where v.id = 'fa000000-0000-4000-8000-0000000006b1' and a.id = 'fa000000-0000-4000-8000-0000000007b1' $$,
  $$ values ('Curto', 60, 9000::bigint, 20) $$,
  'services: nothing changed in B'
);

-- ---------------------------------------------------------------------------
-- Spec 004: staff_members, staff_services
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.set_plan('fa000000-0000-4000-8000-00000000000a', 'jardim');
select tests.set_plan('fa000000-0000-4000-8000-00000000000b', 'jardim');
select tests.add_staff('fa000000-0000-4000-8000-00000000000a', 'Joana A', null, true, 'fa000000-0000-4000-8000-00000000f0a1');
select tests.add_staff('fa000000-0000-4000-8000-00000000000b', 'Bela B', null, true, 'fa000000-0000-4000-8000-00000000f0b1');
select tests.add_staff_service('fa000000-0000-4000-8000-00000000f0b1', 'fa000000-0000-4000-8000-0000000005b1');
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select establishment_id from public.staff_members union all select establishment_id from public.staff_services $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'staff_members, staff_services: the manager of A reads only A'
);
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.save_staff_member(%L, %L)', 'fa000000-0000-4000-8000-00000000000b', '{"display_name": "Invasora"}'),
  '42501', null,
  'staff_members: the owner of A (professional of B) cannot add a professional to B'
);
select throws_ok(
  $$ select public.update_staff_profile('fa000000-0000-4000-8000-00000000f0b1', '{"bio": "Invadido"}') $$,
  '42501', null,
  'staff_members: nor edit the profile of another professional of B'
);
select throws_ok(
  $$ select public.set_staff_services('fa000000-0000-4000-8000-00000000f0a1', array['fa000000-0000-4000-8000-0000000005b1']::uuid[]) $$,
  'P0001', 'staff_service_mismatch',
  'staff_services: a service of B never goes to a professional of A'
);
select throws_ok(
  $$ insert into public.staff_services (establishment_id, staff_member_id, service_id)
     values ('fa000000-0000-4000-8000-00000000000a', 'fa000000-0000-4000-8000-00000000f0a1', 'fa000000-0000-4000-8000-0000000005a1') $$,
  '42501', null,
  'staff_services: no direct insert'
);
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select results_eq(
  $$ select establishment_id from public.staff_members $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'staff_members: support with access to A reads A and not B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select is_empty(
  $$ select * from public.staff_members $$,
  'staff_members: a deactivated membership reads nothing'
);

-- ---------------------------------------------------------------------------
-- Spec 004: business_hours, work_schedules, establishment_closures,
-- establishment_holiday_openings, staff_time_off
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
values ('fa000000-0000-4000-8000-00000000000a', 1, '09:00', '18:00'), ('fa000000-0000-4000-8000-00000000000b', 1, '09:00', '18:00');
insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
values ('fa000000-0000-4000-8000-00000000000a', 'fa000000-0000-4000-8000-00000000f0a1', 1, '09:00', '18:00'),
       ('fa000000-0000-4000-8000-00000000000b', 'fa000000-0000-4000-8000-00000000f0b1', 1, '09:00', '18:00');
insert into public.establishment_closures (establishment_id, starts_on, ends_on)
values ('fa000000-0000-4000-8000-00000000000a', '2026-12-24', '2026-12-26'), ('fa000000-0000-4000-8000-00000000000b', '2026-12-24', '2026-12-26');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select x.e::uuid, h.id from public.holidays h, (values ('fa000000-0000-4000-8000-00000000000a'), ('fa000000-0000-4000-8000-00000000000b')) as x (e) where h.holiday_date = '2026-11-20';
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, reason, created_by)
values ('fa000000-0000-4000-8000-00000000000a', 'fa000000-0000-4000-8000-00000000f0a1', 'day_off', '2026-12-01 12:00Z', '2026-12-01 20:00Z', 'Motivo A', 'f0000000-0000-4000-8000-000000000001'),
       ('fa000000-0000-4000-8000-00000000000b', 'fa000000-0000-4000-8000-00000000f0b1', 'day_off', '2026-12-01 12:00Z', '2026-12-01 20:00Z', 'Motivo B', 'f0000000-0000-4000-8000-000000000005');
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select distinct establishment_id from (select establishment_id from public.business_hours
     union all select establishment_id from public.work_schedules
     union all select establishment_id from public.establishment_closures
     union all select establishment_id from public.establishment_holiday_openings
     union all select establishment_id from public.staff_time_off) x $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'hours and time off: the manager of A reads only A, in all five tables'
);
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.set_business_hours(%L, %L)', 'fa000000-0000-4000-8000-00000000000b', '[]'),
  '42501', null,
  'business_hours: the owner of A (professional of B) cannot set the hours of B'
);
select throws_ok(
  $$ select public.create_time_off('fa000000-0000-4000-8000-00000000f0b1', 'day_off', '2026-12-02', '2026-12-02', true) $$,
  '42501', null,
  'staff_time_off: nor launch a time off for a professional of B'
);
select throws_ok(
  format('select public.add_establishment_closure(%L, %L, %L)', 'fa000000-0000-4000-8000-00000000000b', '2026-12-01', '2026-12-01'),
  '42501', null,
  'establishment_closures: nor close B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select is_empty(
  $$ select id from public.work_schedules union all select id from public.staff_time_off $$,
  'work_schedules, staff_time_off: a professional reads no schedule nor time off of a colleague'
);
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select results_eq(
  $$ select distinct establishment_id from (select establishment_id from public.business_hours
     union all select establishment_id from public.work_schedules
     union all select establishment_id from public.establishment_closures
     union all select establishment_id from public.establishment_holiday_openings
     union all select establishment_id from public.staff_time_off) x $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'hours and time off: support with access to A reads A and not B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select is_empty(
  $$ select establishment_id from public.business_hours
     union all select establishment_id from public.work_schedules
     union all select establishment_id from public.establishment_closures
     union all select establishment_id from public.establishment_holiday_openings
     union all select establishment_id from public.staff_time_off $$,
  'hours and time off: a deactivated membership reads nothing'
);

-- ---------------------------------------------------------------------------
-- Spec 004: catalog_photos, photo_authorizations (the files: 111)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
insert into public.catalog_photos (id, establishment_id, kind, staff_member_id, path, width, height, byte_size, created_by)
values
  ('fa000000-0000-4000-8000-0000000c00a1', 'fa000000-0000-4000-8000-00000000000a', 'gallery', null,
    'fa000000-0000-4000-8000-00000000000a/gallery/fa000000-0000-4000-8000-0000000c00a1.jpg', 800, 600, 1000, 'f0000000-0000-4000-8000-000000000001'),
  ('fa000000-0000-4000-8000-0000000c00b1', 'fa000000-0000-4000-8000-00000000000b', 'staff', 'fa000000-0000-4000-8000-00000000f0b1',
    'fa000000-0000-4000-8000-00000000000b/staff/fa000000-0000-4000-8000-00000000f0b1/fa000000-0000-4000-8000-0000000c00b1.jpg', 800, 600, 1000, 'f0000000-0000-4000-8000-000000000005');
insert into public.photo_authorizations (establishment_id, photo_id, path, declared_by, recorded_by, source, statement_version)
values ('fa000000-0000-4000-8000-00000000000b', 'fa000000-0000-4000-8000-0000000c00b1',
  'fa000000-0000-4000-8000-00000000000b/staff/fa000000-0000-4000-8000-00000000f0b1/fa000000-0000-4000-8000-0000000c00b1.jpg',
  'f0000000-0000-4000-8000-000000000005', 'f0000000-0000-4000-8000-000000000005', 'app', '2026-11');
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select establishment_id from public.catalog_photos $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'catalog_photos: the manager of A reads only A'
);
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.add_photo(%L, %L)', 'fa000000-0000-4000-8000-00000000000b', jsonb_build_object(
    'kind', 'gallery', 'path', 'fa000000-0000-4000-8000-00000000000b/gallery/fa000000-0000-4000-8000-0000000c00b2.jpg',
    'width', 800, 'height', 600, 'byte_size', 1000,
    'authorization', jsonb_build_object('statement_version', '2026-11'))),
  '42501', null,
  'catalog_photos: the owner of A (professional of B) cannot publish in B'
);
select throws_ok(
  $$ select public.delete_photo('fa000000-0000-4000-8000-0000000c00b1') $$,
  '42501', null,
  'catalog_photos: nor delete a photo of a professional of B'
);
select is_empty(
  $$ select * from public.photo_authorizations $$,
  'photo_authorizations: a professional of B does not read the statements of B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select results_eq(
  $$ select establishment_id from public.catalog_photos $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'catalog_photos: support with access to A reads A and not B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select is_empty(
  $$ select id from public.catalog_photos union all select id from public.photo_authorizations $$,
  'catalog_photos, photo_authorizations: a deactivated membership reads nothing'
);

-- ---------------------------------------------------------------------------
-- Spec 004: catalog_imports
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
insert into public.catalog_imports (establishment_id, imported_by, file_name, document_hash)
values ('fa000000-0000-4000-8000-00000000000a', 'f0000000-0000-4000-8000-000000000001', 'a.xlsx', repeat('a', 64)),
       ('fa000000-0000-4000-8000-00000000000b', 'f0000000-0000-4000-8000-000000000005', 'b.xlsx', repeat('b', 64));
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select results_eq(
  $$ select establishment_id from public.catalog_imports $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'catalog_imports: the owner of A reads only the imports of A'
);
select throws_ok(
  $$ select public.admin_import_catalog('{}'::jsonb) $$,
  '42501', null,
  'catalog_imports: only the admin imports'
);
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select is_empty($$ select * from public.catalog_imports $$, 'catalog_imports: the manager reads none');

-- ---------------------------------------------------------------------------
-- Spec 005: establishment_booking_rules
-- ---------------------------------------------------------------------------
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select is_empty(
  $$ select * from public.establishment_booking_rules where establishment_id = 'fa000000-0000-4000-8000-00000000000b' $$,
  'establishment_booking_rules: the manager of A does not read B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select results_eq(
  $$ select establishment_id from public.establishment_booking_rules order by 1 $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid), ('fa000000-0000-4000-8000-00000000000b'::uuid) $$,
  'establishment_booking_rules: the professional of both reads the rules of both'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select is_empty(
  $$ select * from public.establishment_booking_rules $$,
  'establishment_booking_rules: a deactivated membership reads nothing'
);
select throws_ok(
  $$ update public.establishment_booking_rules set horizon_days = 1 $$,
  '42501', null,
  'establishment_booking_rules: no direct write'
);

-- ---------------------------------------------------------------------------
-- Spec 005: agenda_blocks (the time off above is mirrored as blocks)
-- ---------------------------------------------------------------------------
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select distinct establishment_id from public.agenda_blocks $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'agenda_blocks: the manager of A reads only the blocks of A'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select is_empty(
  $$ select * from public.agenda_blocks $$,
  'agenda_blocks: a professional reads no block of a colleague, in A or in B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select is_empty(
  $$ select * from public.agenda_blocks where establishment_id = 'fa000000-0000-4000-8000-00000000000b' $$,
  'agenda_blocks: from A, nobody reads the agenda of B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select is_empty(
  $$ select * from public.agenda_blocks $$,
  'agenda_blocks: a deactivated membership reads nothing'
);
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select throws_ok(
  $$ insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
     values ('fa000000-0000-4000-8000-00000000000a', 'fa000000-0000-4000-8000-00000000f0a1',
             tstzrange(now() + interval '1 day', now() + interval '25 hours'), 'block') $$,
  '42501', null,
  'agenda_blocks: no direct write'
);

-- ---------------------------------------------------------------------------
-- Spec 005: clients, appointments, appointment_items
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_client('cli1@a.test', 'Cliente Um', '+5543990000011', 'f0000000-0000-4000-8000-000000000011');
select tests.create_client('cli2@b.test', 'Cliente Dois', '+5543990000012', 'f0000000-0000-4000-8000-000000000012');
select tests.add_staff('fa000000-0000-4000-8000-00000000000a', 'Pri A', 'f0000000-0000-4000-8000-000000000003', true, 'fa000000-0000-4000-8000-00000000f0a2');
select tests.add_appointment('f0000000-0000-4000-8000-000000000011', 'fa000000-0000-4000-8000-00000000f0a1', now() + interval '10 days');
select tests.add_appointment('f0000000-0000-4000-8000-000000000012', 'fa000000-0000-4000-8000-00000000f0b1', now() + interval '10 days');
select tests.add_appointment('f0000000-0000-4000-8000-000000000012', 'fa000000-0000-4000-8000-00000000f0a2', now() + interval '11 days');
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select distinct establishment_id from (select establishment_id from public.clients
     union all select establishment_id from public.appointments
     union all select establishment_id from public.appointment_items) x $$,
  $$ values ('fa000000-0000-4000-8000-00000000000a'::uuid) $$,
  'clients, appointments, appointment_items: the manager of A reads only A'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select results_eq(
  $$ select a.client_profile_id from public.appointments a $$,
  $$ values ('f0000000-0000-4000-8000-000000000012'::uuid) $$,
  'appointments: a professional reads only the appointments she serves, not a colleague''s'
);
select results_eq(
  $$ select staff_member_id from public.appointment_items $$,
  $$ values ('fa000000-0000-4000-8000-00000000f0a2'::uuid) $$,
  'appointment_items: and only her services'
);
select results_eq(
  $$ select profile_id from public.clients $$,
  $$ values ('f0000000-0000-4000-8000-000000000012'::uuid) $$,
  'clients: and only the records of her clients'
);
select tests.act_as('f0000000-0000-4000-8000-000000000011');
select results_eq(
  $$ select client_profile_id from public.appointments $$,
  $$ values ('f0000000-0000-4000-8000-000000000011'::uuid) $$,
  'appointments: client 1 reads only her own'
);
select is_empty(
  $$ select * from public.clients $$,
  'clients: a client does not read the records of the salon'
);
select throws_ok(
  $$ update public.appointments set status = 'cancelled_by_client' $$,
  '42501', null,
  'appointments: no direct update, not even by the client'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select is_empty(
  $$ select id from public.appointments union all select id from public.appointment_items union all select id from public.clients $$,
  'clients, appointments, appointment_items: a deactivated membership reads nothing'
);
select tests.act_as_anon();
select throws_ok(
  $$ select * from public.appointments $$,
  '42501', null,
  'appointments: a visitor cannot read the table'
);

-- ---------------------------------------------------------------------------
-- Spec 005: waitlist_entries, profile_notification_preferences,
-- notifications, notification_deliveries
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
values ('fa000000-0000-4000-8000-00000000000a', 'f0000000-0000-4000-8000-000000000011', current_date + 10, '{morning}', '[{}]'),
       ('fa000000-0000-4000-8000-00000000000b', 'f0000000-0000-4000-8000-000000000012', current_date + 10, '{morning}', '[{}]');
insert into public.profile_notification_preferences (profile_id, reminder_lead)
values ('f0000000-0000-4000-8000-000000000011', 'hours_2'), ('f0000000-0000-4000-8000-000000000012', 'hours_6');
insert into public.notifications (establishment_id, audience, recipient_profile_id, kind, deliver_at, status, delivered_at, dedupe_key)
values ('fa000000-0000-4000-8000-00000000000a', 'client', 'f0000000-0000-4000-8000-000000000011', 'appointment_confirmed', now(), 'delivered', now(), 'iso:1'),
       ('fa000000-0000-4000-8000-00000000000b', 'client', 'f0000000-0000-4000-8000-000000000012', 'appointment_confirmed', now(), 'delivered', now(), 'iso:2');
insert into public.notification_deliveries (notification_id, establishment_id, channel)
select id, establishment_id, 'email' from public.notifications where dedupe_key in ('iso:1', 'iso:2');
select tests.act_as('f0000000-0000-4000-8000-000000000011');
select results_eq(
  $$ select 'w', client_profile_id from public.waitlist_entries
     union select 'p', profile_id from public.profile_notification_preferences
     union select 'n', recipient_profile_id from public.notifications order by 1 $$,
  $$ values ('n', 'f0000000-0000-4000-8000-000000000011'::uuid), ('p', 'f0000000-0000-4000-8000-000000000011'::uuid),
            ('w', 'f0000000-0000-4000-8000-000000000011'::uuid) $$,
  'waitlist, preferences, notifications: client 1 reads only her own, never client 2'
);
select throws_ok(
  $$ select * from public.notification_deliveries $$,
  '42501', null,
  'notification_deliveries: no account reads them'
);
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select is_empty(
  $$ select id from public.waitlist_entries union all select id from public.notifications $$,
  'waitlist, notifications: the owner of A reads neither'
);
select throws_ok(
  $$ delete from public.notifications $$,
  '42501', null,
  'notifications: no direct delete'
);
select tests.act_as_anon();
select throws_ok(
  $$ select * from public.waitlist_entries $$,
  '42501', null,
  'waitlist_entries: a visitor cannot read the table'
);

-- ---------------------------------------------------------------------------
-- Spec 005, M6: the functions of the client, called by client 2 with the ids
-- of client 1 (FR-062)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
create temp table cli1 on commit drop as
select (select a.id from public.appointments a where a.client_profile_id = 'f0000000-0000-4000-8000-000000000011' limit 1) as ap,
  (select w.id from public.waitlist_entries w where w.client_profile_id = 'f0000000-0000-4000-8000-000000000011' limit 1) as entry,
  (select n.id from public.notifications n where n.recipient_profile_id = 'f0000000-0000-4000-8000-000000000011' limit 1) as notice;
grant select on cli1 to authenticated;
select tests.act_as('f0000000-0000-4000-8000-000000000012');
select is(
  (select count(*)::int from (values
     (format('select public.get_my_appointment(%L)', (select ap from cli1))),
     (format('select public.cancel_appointment(%L, null, true)', (select ap from cli1))),
     (format('select public.reschedule_appointment(%L, now() + interval ''20 days'', true)', (select ap from cli1))),
     (format('select public.get_reschedule_slots(%L, current_date + 20)', (select ap from cli1))),
     (format('select public.get_reschedule_month(%L, 2027, 1)', (select ap from cli1))),
     (format('select public.confirm_attendance(%L)', (select ap from cli1))),
     (format('select public.set_appointment_reminder(%L, ''hours_2'')', (select ap from cli1))),
     (format('select public.leave_waitlist(%L)', (select entry from cli1))),
     (format('select public.mark_notification_read(%L)', (select notice from cli1))),
     (format('select public.get_waitlist_offer(%L)', (select notice from cli1)))
   ) as c (q)
   where tests.error_message(c.q) = 'not_found'),
  10,
  'client functions: each of the 10 with an id of client 1 answers not_found to client 2'
);
select is(
  (select count(*)::int from jsonb_array_elements(public.list_my_appointments('upcoming') -> 'appointments') as a
   where (a ->> 'id')::uuid = (select ap from cli1)),
  0,
  'client functions: her list never brings an appointment of client 1'
);

-- ---------------------------------------------------------------------------
-- Spec 005, M7: the functions of the salon with ids of B
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
create temp table b_ids on commit drop as
select (select a.id from public.appointments a where a.establishment_id = 'fa000000-0000-4000-8000-00000000000b' limit 1) as ap;
grant select on b_ids to authenticated;
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select is(
  (select count(*)::int from (values
     ($$ select public.get_salon_agenda('fa000000-0000-4000-8000-00000000000b', current_date) $$),
     ($$ select public.block_agenda_time('fa000000-0000-4000-8000-00000000000b', 'fa000000-0000-4000-8000-00000000f0b1',
          now() + interval '3 days', now() + interval '73 hours') $$),
     ($$ select public.update_booking_rules('fa000000-0000-4000-8000-00000000000b', '{"horizon_days": 5}') $$),
     ($$ select public.get_attendance_metrics('fa000000-0000-4000-8000-00000000000b', 2026, 12) $$)
   ) as c (q)
   where tests.error_message(c.q) = 'forbidden'),
  4,
  'salon functions: the manager of A gets forbidden in each of the 4 with the salon B'
);
select is(
  (select count(*)::int from (values
     (format('select public.get_salon_appointment(%L)', (select ap from b_ids))),
     (format('select public.cancel_appointment_by_establishment(%L, %L)', (select ap from b_ids), 'Invasão')),
     (format('select public.close_appointment(%L, %L)', (select ap from b_ids), 'completed'))
   ) as c (q)
   where tests.error_message(c.q) = 'not_found'),
  3,
  'salon functions: and not_found in each of the 3 with an appointment of B, as for an unknown id'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select throws_ok(
  $$ select public.get_salon_agenda('fa000000-0000-4000-8000-00000000000a', current_date, 1, 'fa000000-0000-4000-8000-00000000f0a1') $$,
  '42501', null,
  'salon functions: a professional asking for the agenda of a colleague gets forbidden'
);
select lives_ok(
  format('select public.cancel_appointment_by_establishment(%L, %L)',
    (select a.id from public.appointments a join public.appointment_items i on i.appointment_id = a.id
     where i.staff_member_id = 'fa000000-0000-4000-8000-00000000f0a2' limit 1), 'Teste'),
  'salon functions: the professional of the time may act on it (P10)'
);
select tests.act_as('f0000000-0000-4000-8000-000000000004');
select throws_ok(
  $$ select public.get_salon_agenda('fa000000-0000-4000-8000-00000000000a', current_date) $$,
  '42501', null,
  'salon functions: a deactivated membership acts as no membership'
);

-- ---------------------------------------------------------------------------
-- Spec 007, M3: reviews, review_photos, review_photo_authorizations and
-- establishment_ratings. No API role reads them directly (no grant): not the
-- team of A, nor of B, nor support, nor a client. Each salon sees reviews
-- only through the functions of M6, which this file proves with ids of B.
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
create temp table rv on commit drop as
select a.establishment_id, a.id as appointment_id, gen_random_uuid() as review_id
from (
  select distinct on (x.establishment_id) x.establishment_id, x.id
  from public.appointments x
  where x.establishment_id in ('fa000000-0000-4000-8000-00000000000a', 'fa000000-0000-4000-8000-00000000000b')
  order by x.establishment_id, x.starts_at, x.id
) as a;
insert into public.reviews (id, establishment_id, appointment_id, author_profile_id, author_name, rating, service_names, niche_codes)
select r.review_id, r.establishment_id, r.appointment_id, a.client_profile_id, 'Cliente T.', 5, '{"Corte"}', '{"hair"}'
from rv r join public.appointments a on a.id = r.appointment_id;
insert into public.review_photos (establishment_id, review_id, position, path, width, height, byte_size)
select r.establishment_id, r.review_id, 1, gen_random_uuid()::text || '.jpg', 100, 100, 1000 from rv r;
insert into public.review_photo_authorizations (establishment_id, review_id, declared_by, statement_version, photo_count)
select r.establishment_id, r.review_id, a.client_profile_id, 'review-photos-1', 1
from rv r join public.appointments a on a.id = r.appointment_id;
select is((select count(*)::int from rv), 2, 'reviews: one review in A and one in B for the probes');
select is(
  (select count(*)::int
   from (values ('f0000000-0000-4000-8000-000000000001'::uuid), ('f0000000-0000-4000-8000-000000000002'),
                ('f0000000-0000-4000-8000-000000000003'), ('f0000000-0000-4000-8000-000000000005'),
                ('f0000000-0000-4000-8000-000000000006')) as who (id)
   cross join (values ('public.reviews'), ('public.review_photos'), ('public.review_photo_authorizations'),
                      ('public.establishment_ratings')) as t (name)
   where not has_table_privilege('authenticated', t.name, 'select')
     and not has_table_privilege('authenticated', t.name, 'insert, update, delete')),
  20,
  'reviews: for each of 5 people of A, B and support, none of the 4 tables is readable or writable'
);
select tests.act_as('f0000000-0000-4000-8000-000000000001');
select throws_ok($$ select count(*) from public.reviews $$, '42501', null, 'reviews: the owner of A cannot read the table');
select throws_ok($$ select count(*) from public.review_photos $$, '42501', null, 'review_photos: nor the photos');
select throws_ok($$ select count(*) from public.review_photo_authorizations $$, '42501', null, 'review_photo_authorizations: nor the declarations');
select throws_ok($$ select count(*) from public.establishment_ratings $$, '42501', null, 'establishment_ratings: nor the ratings');
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select throws_ok($$ select count(*) from public.reviews where establishment_id = 'fa000000-0000-4000-8000-00000000000b' $$, '42501', null,
  'reviews: the professional of both salons cannot read either');
select tests.act_as('f0000000-0000-4000-8000-000000000006');
select throws_ok($$ select count(*) from public.reviews $$, '42501', null, 'reviews: support cannot read the table');
select tests.act_as_postgres();
create temp table rv_b on commit drop as
select r.review_id, r.appointment_id, a.client_profile_id from rv r join public.appointments a on a.id = r.appointment_id
where r.establishment_id = 'fa000000-0000-4000-8000-00000000000b';
grant select on rv_b to authenticated;
-- A client with a complete sign-up who is not the author of the review of B.
select tests.act_as(case when (select client_profile_id from rv_b) = 'f0000000-0000-4000-8000-000000000011'
  then 'f0000000-0000-4000-8000-000000000012'::uuid else 'f0000000-0000-4000-8000-000000000011'::uuid end);
select is(
  (select count(*)::int from (values
     (format('select public.get_review_context(%L)', (select appointment_id from rv_b))),
     (format('select public.submit_review(%L, 1)', (select appointment_id from rv_b))),
     (format('select public.delete_my_review(%L)', (select review_id from rv_b)))
   ) as c (q)
   where tests.error_message(c.q) = 'not_found'),
  3,
  'reviews: each client function with a visit or review of another account answers not_found'
);
select tests.act_as_postgres();
select is((select count(*)::int from public.reviews where id = (select review_id from rv_b)), 1, 'reviews: nothing changed in B');

-- ---------------------------------------------------------------------------
-- Spec 007, M6: review_replies and review_reports. No direct read for any
-- API role; the functions of the salon with a review of B answer forbidden
-- (the salon) or not_found (the review), as for an unknown id.
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
insert into public.review_replies (review_id, establishment_id, body, written_by)
select r.review_id, r.establishment_id, 'Obrigada!', 'f0000000-0000-4000-8000-000000000005'
from rv r where r.establishment_id = 'fa000000-0000-4000-8000-00000000000b';
insert into public.review_reports (establishment_id, review_id, reason, requested_by)
select r.establishment_id, r.review_id, 'offensive', 'f0000000-0000-4000-8000-000000000005'
from rv r where r.establishment_id = 'fa000000-0000-4000-8000-00000000000b';
select is(
  (select count(*)::int
   from (values ('public.review_replies'), ('public.review_reports')) as t (name)
   cross join (values ('anon'), ('authenticated')) as r (role)
   where not has_table_privilege(r.role, t.name, 'select, insert, update, delete')),
  4, 'review_replies, review_reports: no API role reads or writes them directly'
);
-- The manager of A (the owner of A became a professional of B above).
select tests.act_as('f0000000-0000-4000-8000-000000000002');
select throws_ok($$ select count(*) from public.review_replies $$, '42501', null, 'review_replies: the manager of A cannot read the table');
select throws_ok($$ select count(*) from public.review_reports $$, '42501', null, 'review_reports: nor the requests');
select throws_ok($$ select public.list_salon_reviews('fa000000-0000-4000-8000-00000000000b') $$, '42501', null,
  'review functions: the manager of A gets forbidden listing the reviews of B');
select is(
  (select count(*)::int from (values
     (format('select public.save_review_reply(%L, %L)', (select review_id from rv_b), 'Invasão')),
     (format('select public.delete_review_reply(%L)', (select review_id from rv_b))),
     (format('select public.request_review_analysis(%L, %L)', (select review_id from rv_b), 'offensive'))
   ) as c (q)
   where tests.error_message(c.q) = 'not_found'),
  3,
  'review functions: the manager of A gets not_found in each of the 3 with a review of B'
);
select tests.act_as('f0000000-0000-4000-8000-000000000003');
select ok(
  (select count(*) from jsonb_array_elements(public.list_salon_reviews('fa000000-0000-4000-8000-00000000000a') -> 'reviews') as r
   where r ->> 'id' = (select review_id::text from rv_b)) = 0,
  'review functions: the professional of both salons, reading A, never gets a review of B'
);
select tests.act_as_postgres();
select is((select body from public.review_replies where review_id = (select review_id from rv_b)), 'Obrigada!',
  'review_replies: nothing changed in B');

-- ---------------------------------------------------------------------------
-- Spec 009: every new function in the sweep between salon A and salon B
-- (reads, the preview of each kind, the actions, the erasure), Paula
-- working in both (PER-03, FR-047, SC-003).
-- ---------------------------------------------------------------------------
select tests.create_user('dona@a070n.test', 'Dona A 009', '07090000-0000-4000-8000-00000000000a');
select tests.create_user('dona@b070n.test', 'Dona B 009', '07090000-0000-4000-8000-00000000000b');
select tests.create_user('paula@070n.test', 'Paula 009', '07090000-0000-4000-8000-000000000001');
select tests.create_client('cliente@070n.test', 'Cliente 009', '+5543990000709', '07090000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('07090000-0000-4000-8000-00000000000a', '0709a000-0000-4000-8000-00000000000a', 'Studio A 009');
select tests.create_agenda_salon('07090000-0000-4000-8000-00000000000b', '0709a000-0000-4000-8000-00000000000b', 'Espaço B 009');
select tests.link_staff_login(tests.ref('0709a000-0000-4000-8000-00000000000a', 'bianca'), '07090000-0000-4000-8000-000000000001');
select tests.link_staff_login(tests.ref('0709a000-0000-4000-8000-00000000000b', 'bianca'), '07090000-0000-4000-8000-000000000001');
update public.staff_members set active = false where id = tests.ref('0709a000-0000-4000-8000-00000000000b', 'juliana');
select tests.add_appointment('07090000-0000-4000-8000-000000000003', tests.ref('0709a000-0000-4000-8000-00000000000b', 'bianca'),
  tests.at(tests.agenda_day(2), '10:00'));
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, reason, created_by)
values ('0709a000-0000-4000-8000-00000000000b', tests.ref('0709a000-0000-4000-8000-00000000000b', 'bianca'), 'other',
  tests.at(tests.agenda_day(3), '09:00'), tests.at(tests.agenda_day(3), '12:00'), false, 'motivo de B', '07090000-0000-4000-8000-00000000000b');
select set_config('test.n_a', '0709a000-0000-4000-8000-00000000000a', true);
select set_config('test.n_b', '0709a000-0000-4000-8000-00000000000b', true);
select set_config('test.n_paula_a', tests.ref('0709a000-0000-4000-8000-00000000000a', 'bianca')::text, true);
select set_config('test.n_paula_b', tests.ref('0709a000-0000-4000-8000-00000000000b', 'bianca')::text, true);
select set_config('test.n_juliana_b', tests.ref('0709a000-0000-4000-8000-00000000000b', 'juliana')::text, true);
select set_config('test.n_escova_a', tests.ref('0709a000-0000-4000-8000-00000000000a', 'escova')::text, true);
select set_config('test.n_escova_b', tests.ref('0709a000-0000-4000-8000-00000000000b', 'escova')::text, true);
select set_config('test.n_day', tests.agenda_day(2)::text, true);
select set_config('test.n_from', tests.at(tests.agenda_day(2), '09:00')::text, true);
select set_config('test.n_to', tests.at(tests.agenda_day(2), '12:00')::text, true);
select set_config('test.n_b_before', (select string_agg(staff_member_id::text || service_id::text, ',' order by staff_member_id, service_id)
  from public.staff_services where establishment_id = '0709a000-0000-4000-8000-00000000000b'), true);

select tests.act_as('07090000-0000-4000-8000-00000000000a');
select is(
  (select count(*)::int from (values
     ('select public.get_salon_services(current_setting(''test.n_b'')::uuid)'),
     ('select public.get_salon_team(current_setting(''test.n_b'')::uuid)'),
     ('select public.get_salon_schedule(current_setting(''test.n_b'')::uuid)'),
     ('select public.get_salon_identity(current_setting(''test.n_b'')::uuid)'),
     ('select public.get_booking_rules(current_setting(''test.n_b'')::uuid)'),
     ('select public.get_salon_services(current_setting(''test.n_a'')::uuid, current_setting(''test.n_escova_b'')::uuid)'),
     ('select public.get_salon_team(current_setting(''test.n_a'')::uuid, current_setting(''test.n_paula_b'')::uuid)'),
     ('select public.get_salon_schedule(current_setting(''test.n_a'')::uuid, current_setting(''test.n_paula_b'')::uuid)')
   ) as c (q) where tests.error_message(c.q) = 'not_found'),
  8, 'spec 009 reads: the owner of A gets not_found in each read of B, and with each id of B through A'
);
select is(
  (select count(*)::int from (values
     (jsonb_build_object('kind', 'service_update', 'service_id', current_setting('test.n_escova_b'), 'price_cents', 1000)),
     (jsonb_build_object('kind', 'service_pause', 'service_id', current_setting('test.n_escova_b'))),
     (jsonb_build_object('kind', 'service_delete', 'service_id', current_setting('test.n_escova_b'))),
     (jsonb_build_object('kind', 'staff_deactivate', 'staff_member_id', current_setting('test.n_paula_b'))),
     (jsonb_build_object('kind', 'staff_services', 'staff_member_id', current_setting('test.n_paula_b'), 'service_ids', '[]'::jsonb)),
     (jsonb_build_object('kind', 'work_schedule', 'staff_member_id', current_setting('test.n_paula_b'), 'week', '[]'::jsonb)),
     (jsonb_build_object('kind', 'time_off', 'staff_member_id', current_setting('test.n_paula_b'),
        'starts_at', current_setting('test.n_from'), 'ends_at', current_setting('test.n_to')))
   ) as c (change)
   where tests.error_message(format('select public.preview_salon_change(%L, %L)', current_setting('test.n_a'), c.change)) = 'not_found'
     and tests.error_message(format('select public.preview_salon_change(%L, %L)', current_setting('test.n_b'), c.change)) = 'not_found'),
  7, 'spec 009 preview: each kind with a record or service of B is not_found, asked through A or through B'
);
select is(
  (select count(*)::int from (values
     ('select public.preview_salon_change(current_setting(''test.n_b'')::uuid, ''{"kind": "business_hours", "week": []}'')'),
     ('select public.preview_salon_change(current_setting(''test.n_b'')::uuid, jsonb_build_object(''kind'', ''closure'', ''starts_on'', current_setting(''test.n_day''), ''ends_on'', current_setting(''test.n_day'')))'),
     ('select public.preview_salon_change(current_setting(''test.n_b'')::uuid, jsonb_build_object(''kind'', ''holiday_close'', ''holiday_id'', (select id from public.holidays order by holiday_date desc limit 1)))')
   ) as c (q) where tests.error_message(c.q) = 'not_found'),
  3, 'spec 009 preview: the kinds of the whole salon on B are not_found for the owner of A'
);
select is(
  (select count(*)::int from (values
     ('select public.set_service_staff(current_setting(''test.n_escova_b'')::uuid, ''{}'')'),
     ('select public.reorder_staff_members(current_setting(''test.n_b'')::uuid, ''{}'')'),
     ('select public.add_me_as_staff_member(current_setting(''test.n_b'')::uuid, ''{"display_name": "Invasora"}'')'),
     ('select public.erase_staff_member_data(current_setting(''test.n_juliana_b'')::uuid)'),
     ('select public.update_business_hours(current_setting(''test.n_b'')::uuid, ''[]'', true)')
   ) as c (q) where tests.error_message(c.q) = 'not_found'),
  5, 'spec 009 actions: the owner of A gets not_found in each action on B'
);
select is(
  tests.error_message($$ select public.set_service_staff(current_setting('test.n_escova_a')::uuid, array[current_setting('test.n_paula_b')::uuid]) $$),
  'staff_service_mismatch', 'spec 009 actions: a record of B never enters a service of A'
);
-- Paula, reading A, never gets the time off nor the times of B.
select tests.act_as('07090000-0000-4000-8000-000000000001');
select is(
  (select array[jsonb_array_length(public.get_salon_schedule(current_setting('test.n_a')::uuid) -> 'time_off'),
     (public.preview_salon_change(current_setting('test.n_a')::uuid, jsonb_build_object('kind', 'time_off',
       'staff_member_id', current_setting('test.n_paula_a'), 'starts_at', current_setting('test.n_from'),
       'ends_at', current_setting('test.n_to'))) ->> 'appointments_count')::int]),
  array[0, 0], 'spec 009: the professional of both salons, reading A, gets no time off nor time of B'
);
select tests.act_as_postgres();
select is(
  (select string_agg(staff_member_id::text || service_id::text, ',' order by staff_member_id, service_id)
   from public.staff_services where establishment_id = '0709a000-0000-4000-8000-00000000000b'),
  current_setting('test.n_b_before'), 'spec 009: nothing changed in B'
);

-- Spec 009, M7 (P1-B): the list to decide and "Manter" between A and B.
select tests.act_as_postgres();
select set_config('test.n_time_b', (select a.id::text from public.appointments a
  where a.establishment_id = '0709a000-0000-4000-8000-00000000000b' order by a.starts_at limit 1), true);
select tests.act_as('07090000-0000-4000-8000-00000000000a');
select is(
  array[tests.error_message($$ select public.list_flagged_appointments(current_setting('test.n_b')::uuid) $$),
        tests.error_message($$ select public.keep_flagged_appointment(current_setting('test.n_time_b')::uuid) $$)],
  array['not_found', 'not_found'], 'spec 009 list to decide: the owner of A reads and keeps nothing of B'
);
select tests.act_as_postgres();
select is((select count(*)::int from public.appointment_flag_reviews where establishment_id = '0709a000-0000-4000-8000-00000000000b'), 0,
  'appointment_flag_reviews: nothing written in B');

-- Spec 008, M4: the record, its note and the merge requests between salon A
-- and salon B, by function and by the Data API.
select tests.act_as_postgres();
select tests.create_user('dona8a@iso.test', 'Dona Oito A', '07080000-0000-4000-8000-00000000000a');
select tests.create_user('dona8b@iso.test', 'Dona Oito B', '07080000-0000-4000-8000-00000000000b');
select tests.create_agenda_salon('07080000-0000-4000-8000-00000000000a', '0708a000-0000-4000-8000-00000000000a', 'Oito A');
select tests.create_agenda_salon('07080000-0000-4000-8000-00000000000b', '0708a000-0000-4000-8000-00000000000b', 'Oito B');
select set_config('test.r8_b', tests.add_salon_client('0708a000-0000-4000-8000-00000000000b', 'Dona Cida', '+5543998765432')::text, true);
insert into public.client_notes (client_id, establishment_id, body) values
  (current_setting('test.r8_b')::uuid, '0708a000-0000-4000-8000-00000000000b', 'Nota de B');
select tests.act_as('07080000-0000-4000-8000-00000000000a');
select is(
  array[tests.error_message($$ select public.get_salon_client(current_setting('test.r8_b')::uuid) $$),
        tests.error_message($$ select public.update_salon_client(current_setting('test.r8_b')::uuid, 'Invadida', '+5543998765400') $$),
        tests.error_message($$ select public.save_client_note(current_setting('test.r8_b')::uuid, 'Invadida', null) $$),
        tests.error_message($$ select public.list_salon_clients('0708a000-0000-4000-8000-00000000000b') $$),
        tests.error_message($$ select public.create_salon_client('0708a000-0000-4000-8000-00000000000b', 'Nova', '+5543998765499') $$)],
  array['not_found', 'not_found', 'not_found', 'forbidden', 'forbidden'],
  'spec 008 records: the owner of A neither reads, corrects, notes, lists nor creates in B'
);
select is(
  array[tests.error_message($$ select count(*) from public.client_notes $$),
        tests.error_message($$ select count(*) from public.client_merge_requests $$)],
  array['permission denied for table client_notes', 'permission denied for table client_merge_requests'],
  'spec 008: client_notes and client_merge_requests are out of the Data API'
);
select is_empty(
  $$ select * from public.clients where establishment_id = '0708a000-0000-4000-8000-00000000000b' $$,
  'spec 008: the owner of A does not read the records of B through the Data API'
);
select tests.act_as_postgres();
select results_eq(
  $$ select c.full_name, c.phone_e164, n.body from public.clients c join public.client_notes n on n.client_id = c.id
     where c.id = current_setting('test.r8_b')::uuid $$,
  $$ values ('Dona Cida', '+5543998765432', 'Nota de B') $$,
  'spec 008: nothing changed in B'
);

-- Spec 008, M8: a merge request of B is neither asked nor answered from A.
select tests.act_as_postgres();
select tests.create_client('livia8@iso.test', 'Lívia Iso', '+5543999990077', '07080000-0000-4000-8000-0000000000c1');
insert into public.clients (establishment_id, profile_id) values ('0708a000-0000-4000-8000-00000000000b', '07080000-0000-4000-8000-0000000000c1');
select set_config('test.r8_b_linked', (select c.id::text from public.clients c where c.establishment_id = '0708a000-0000-4000-8000-00000000000b'
  and c.profile_id = '07080000-0000-4000-8000-0000000000c1'), true);
select tests.act_as('07080000-0000-4000-8000-00000000000a');
select is(
  tests.error_message($$ select public.request_client_merge(current_setting('test.r8_b')::uuid, current_setting('test.r8_b_linked')::uuid) $$),
  'not_found',
  'spec 008 merge: the owner of A asks nothing of B'
);
select tests.act_as_postgres();

-- Spec 010, M4: the first steps of B are neither read nor skipped from A,
-- and onboarding_skips is out of the Data API.
select tests.act_as('07080000-0000-4000-8000-00000000000a');
select is(
  array[tests.error_message($$ select public.get_onboarding_state('0708a000-0000-4000-8000-00000000000b') $$),
        tests.error_message($$ select public.skip_onboarding_item('0708a000-0000-4000-8000-00000000000b', 'install', true) $$)],
  array['not_found', 'not_found'],
  'spec 010 first steps: the owner of A neither reads nor skips the first steps of B'
);
select is(
  tests.error_message($$ select count(*) from public.onboarding_skips $$),
  'permission denied for table onboarding_skips',
  'spec 010: onboarding_skips is out of the Data API'
);
select tests.act_as_postgres();

-- Spec 010, M6: the terms of B are neither accepted nor read from A, and
-- establishment_terms_acceptances is out of the Data API.
select tests.act_as('07080000-0000-4000-8000-00000000000a');
select is(
  array[tests.error_message($$ select public.accept_establishment_terms('0708a000-0000-4000-8000-00000000000b', 'x', 'y') $$),
        tests.error_message($$ select public.get_my_access('0708a000-0000-4000-8000-00000000000b') $$)],
  array['not_found', 'not_found'],
  'spec 010 terms: the owner of A neither accepts nor reads the terms of B'
);
select is(
  tests.error_message($$ select count(*) from public.establishment_terms_acceptances $$),
  'permission denied for table establishment_terms_acceptances',
  'spec 010: establishment_terms_acceptances is out of the Data API'
);
select tests.act_as_postgres();

-- Spec 010, M8: the browsers of a person are nobody's of a salon (FR-054).
select tests.act_as('07080000-0000-4000-8000-00000000000a');
select is(
  tests.error_message($$ select count(*) from public.web_push_subscriptions $$),
  'permission denied for table web_push_subscriptions',
  'spec 010: web_push_subscriptions is out of the Data API, for the owner of A too'
);
select tests.act_as_postgres();

select * from finish();
rollback;
