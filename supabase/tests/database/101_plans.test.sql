-- Plans and the plan of each establishment (spec 004, Q4, FR-019): the four
-- plans and their limits, only the admin changes them, only the owner (and
-- the admin and support with access) reads the plan of a salon.
begin;

select plan(20);

select tests.create_user('adm@horelia.test', 'Admin', '11000000-0000-4000-8000-0000000000a1');
select tests.create_user('ana@a.test', 'Ana Dona', '11000000-0000-4000-8000-0000000000a2');
select tests.create_user('mia@a.test', 'Mia Gerente', '11000000-0000-4000-8000-0000000000a3');
select tests.create_user('pri@a.test', 'Pri Profissional', '11000000-0000-4000-8000-0000000000a4');
select tests.add_platform_role('11000000-0000-4000-8000-0000000000a1', 'admin');
select tests.create_establishment('11000000-0000-4000-8000-0000000000a2', 'Salao Ana', 'salon', '11000000-0000-4000-8000-0000000000e1');
select tests.add_member('11000000-0000-4000-8000-0000000000e1', '11000000-0000-4000-8000-0000000000a3', 'manager');
select tests.add_member('11000000-0000-4000-8000-0000000000e1', '11000000-0000-4000-8000-0000000000a4', 'professional');

select results_eq(
  $$ select code, name, max_active_staff from public.plans order by position $$,
  $$ values ('botao', 'Botão', 1), ('flor', 'Flor', 3), ('buque', 'Buquê', 5), ('jardim', 'Jardim', null::int) $$,
  'the four plans of planos.md with their limits'
);
select is(
  (private.establishment_plan('11000000-0000-4000-8000-0000000000e1')).code,
  'botao',
  'with no subscription, the Botão limit applies'
);
select is(private.next_plan_code((select p from public.plans p where p.code = 'flor')), 'buque', 'the plan after Flor is Buquê');
select is(private.next_plan_code((select p from public.plans p where p.code = 'jardim')), null, 'there is no plan after Jardim');

-- Only the admin sets the plan of a salon.
select tests.act_as('11000000-0000-4000-8000-0000000000a2');
select throws_ok(
  $$ select public.admin_set_establishment_plan('11000000-0000-4000-8000-0000000000e1', 'jardim') $$,
  '42501', null, 'the owner cannot set her own plan'
);
select throws_ok(
  $$ select public.admin_update_plan('botao', 'Botão', 10) $$,
  '42501', null, 'the owner cannot change a plan'
);
select throws_ok(
  $$ select public.admin_set_establishment_plan(gen_random_uuid(), 'flor') $$,
  '42501', null, 'nor probe salon ids: the admin is checked first'
);
select tests.act_as('11000000-0000-4000-8000-0000000000a1');
select lives_ok(
  $$ select public.admin_set_establishment_plan('11000000-0000-4000-8000-0000000000e1', 'flor') $$,
  'the admin sets the plan of a salon'
);
select lives_ok(
  $$ select public.admin_set_establishment_plan('11000000-0000-4000-8000-0000000000e1', 'flor') $$,
  'setting the same plan again changes nothing'
);
select lives_ok(
  $$ select public.admin_set_establishment_plan('11000000-0000-4000-8000-0000000000e1', 'botao') $$,
  'the admin moves the salon to a smaller plan'
);
select throws_ok(
  $$ select public.admin_set_establishment_plan('11000000-0000-4000-8000-0000000000e1', 'ouro') $$,
  'P0001', 'plan_not_found', 'an unknown plan is refused'
);
select throws_ok(
  $$ select public.admin_update_plan('flor', 'Flor', 0) $$,
  'P0001', 'invalid_limit', 'a limit below one is refused'
);
select lives_ok(
  $$ select public.admin_update_plan('flor', 'Flor', 4) $$,
  'the admin changes the limit of a plan without code'
);
select is((select max_active_staff from public.plans where code = 'flor'), 4, 'the new limit is kept');

-- Who reads the plan of the salon (FR-052: never public).
select tests.act_as('11000000-0000-4000-8000-0000000000a2');
select results_eq(
  $$ select p.code from public.subscriptions s join public.plans p on p.id = s.plan_id $$,
  $$ values ('botao') $$,
  'the owner reads the plan of her salon'
);
select tests.act_as('11000000-0000-4000-8000-0000000000a3');
select is_empty($$ select * from public.subscriptions $$, 'the manager does not read the plan');
select tests.act_as('11000000-0000-4000-8000-0000000000a4');
select is_empty($$ select * from public.subscriptions $$, 'the professional does not read the plan');
select tests.act_as_anon();
select throws_ok($$ select * from public.plans $$, '42501', null, 'visitors read no plan');

-- History: one subscription.plan_set per change of plan (FR-056).
select tests.act_as_postgres();
select results_eq(
  $$ select actor_capacity, old_data ->> 'plan', new_data ->> 'plan'
     from public.audit_log where action = 'subscription.plan_set'
       and establishment_id = '11000000-0000-4000-8000-0000000000e1' order by old_data ->> 'plan' nulls first $$,
  $$ values ('platform_admin', null, 'flor'), ('platform_admin', 'flor', 'botao') $$,
  'each change of plan is logged once, by the admin; the same plan again is not'
);
select tests.set_establishment_status('11000000-0000-4000-8000-0000000000e1', 'closed');
select tests.act_as('11000000-0000-4000-8000-0000000000a1');
select throws_ok(
  $$ select public.admin_set_establishment_plan('11000000-0000-4000-8000-0000000000e1', 'jardim') $$,
  'P0001', 'establishment_closed', 'a closed salon keeps its plan'
);

select * from finish();
rollback;
