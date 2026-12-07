-- The limit of active professionals of the plan (spec 004, FR-018, SC-003;
-- planos.md): the place after the last one is refused with the next plan in
-- the detail, the owner who attends takes the Botão place, and a smaller plan
-- deactivates nobody.
begin;

select plan(17);

select tests.create_user('ana@a.test', 'Ana Dona', '15000000-0000-4000-8000-0000000000a1');
select tests.create_user('bia@b.test', 'Bia Dona', '15000000-0000-4000-8000-0000000000a2');
select tests.create_user('adm@horelia.test', 'Admin', '15000000-0000-4000-8000-0000000000a3');
select tests.add_platform_role('15000000-0000-4000-8000-0000000000a3', 'admin');
select tests.create_establishment('15000000-0000-4000-8000-0000000000a1', 'Salao Flor', 'salon', '15000000-0000-4000-8000-0000000000e1');
select tests.create_establishment('15000000-0000-4000-8000-0000000000a2', 'Salao Botao', 'salon', '15000000-0000-4000-8000-0000000000e2');
select tests.set_plan('15000000-0000-4000-8000-0000000000e1', 'flor');

-- Flor: three active, the fourth refused (scenario 3).
select tests.act_as('15000000-0000-4000-8000-0000000000a1');
select lives_ok($$ select public.save_staff_member('15000000-0000-4000-8000-0000000000e1', '{"id": "15000000-0000-4000-8000-00000000f001", "display_name": "Uma"}') $$, 'first professional of Flor');
select lives_ok($$ select public.save_staff_member('15000000-0000-4000-8000-0000000000e1', '{"id": "15000000-0000-4000-8000-00000000f002", "display_name": "Duas"}') $$, 'second professional of Flor');
select lives_ok($$ select public.save_staff_member('15000000-0000-4000-8000-0000000000e1', '{"id": "15000000-0000-4000-8000-00000000f003", "display_name": "Tres"}') $$, 'third professional of Flor');
select throws_ok(
  $$ select public.save_staff_member('15000000-0000-4000-8000-0000000000e1', '{"display_name": "Quatro"}') $$,
  'P0001', 'staff_limit_reached', 'the fourth active professional of Flor is refused'
);
select is(
  tests.error_detail($$ select public.save_staff_member('15000000-0000-4000-8000-0000000000e1', '{"display_name": "Quatro"}') $$),
  'buque',
  'the refusal suggests the next plan'
);
select is(
  (select count(*)::int from public.staff_members where establishment_id = '15000000-0000-4000-8000-0000000000e1'),
  3,
  'nothing that exists changed'
);

-- A smaller plan deactivates nobody (scenario 4).
select tests.act_as('15000000-0000-4000-8000-0000000000a3');
select public.admin_set_establishment_plan('15000000-0000-4000-8000-0000000000e1', 'botao');
select is(
  (select count(*)::int from public.staff_members where establishment_id = '15000000-0000-4000-8000-0000000000e1' and active),
  3,
  'moving to Botão deactivates nobody'
);
select tests.act_as('15000000-0000-4000-8000-0000000000a1');
select lives_ok($$ select public.set_staff_member_active('15000000-0000-4000-8000-00000000f003', false) $$, 'deactivating is always accepted');
select throws_ok(
  $$ select public.set_staff_member_active('15000000-0000-4000-8000-00000000f003', true) $$,
  'P0001', 'staff_limit_reached', 'reactivating above the limit is refused'
);
select is(
  tests.error_detail($$ select public.set_staff_member_active('15000000-0000-4000-8000-00000000f003', true) $$),
  'flor',
  'from Botão, the next plan is Flor'
);
select lives_ok(
  $$ select public.set_staff_member_active('15000000-0000-4000-8000-00000000f001', true) $$,
  'an active professional stays active'
);

-- No plan activated: no limit (spec 010, owner, 07/12/2026). With Botão
-- activated, the owner who attends takes the place (scenario 5).
select tests.act_as('15000000-0000-4000-8000-0000000000a2');
select lives_ok(
  $$ select public.save_staff_member('15000000-0000-4000-8000-0000000000e2', '{"id": "15000000-0000-4000-8000-00000000f0b1", "display_name": "Bia"}') $$,
  'the owner adds her own record'
);
select lives_ok(
  format('select public.link_staff_member(%L, %L)', '15000000-0000-4000-8000-00000000f0b1',
    (select id from public.memberships where establishment_id = '15000000-0000-4000-8000-0000000000e2')),
  'and links it to her account'
);
select lives_ok(
  $$ select public.save_staff_member('15000000-0000-4000-8000-0000000000e2', '{"id": "15000000-0000-4000-8000-00000000f0b2", "display_name": "Outra"}') $$,
  'with no plan activated, there is no limit (spec 010)'
);
select tests.act_as_postgres();
select tests.set_plan('15000000-0000-4000-8000-0000000000e2', 'botao');
select tests.act_as('15000000-0000-4000-8000-0000000000a2');
select public.set_staff_member_active('15000000-0000-4000-8000-00000000f0b2', false);
select throws_ok(
  $$ select public.save_staff_member('15000000-0000-4000-8000-0000000000e2', '{"display_name": "Mais uma"}') $$,
  'P0001', 'staff_limit_reached', 'with Botão activated, the owner who attends is the only place'
);

-- Jardim has no limit.
select tests.act_as('15000000-0000-4000-8000-0000000000a3');
select public.admin_set_establishment_plan('15000000-0000-4000-8000-0000000000e1', 'jardim');
select tests.act_as('15000000-0000-4000-8000-0000000000a1');
select lives_ok(
  $$ select public.set_staff_member_active('15000000-0000-4000-8000-00000000f003', true) $$,
  'Jardim reactivates her'
);
select lives_ok(
  $$ select public.save_staff_member('15000000-0000-4000-8000-0000000000e1', jsonb_build_object('display_name', 'Pessoa ' || n))
     from generate_series(1, 6) as n $$,
  'and takes six more'
);

select * from finish();
rollback;
