-- establishment_booking_rules (spec 005, FR-001, FR-002, EST-06, Q8): the
-- defaults in new and old salons, the limits, who reads and that nobody
-- writes directly. Changes go through update_booking_rules (migration M7),
-- whose cases are added below.
begin;

select plan(24);

select tests.create_user('dona@regras.test', 'Dona Regras', '12000000-0000-4000-8000-000000000001');
select tests.create_user('pro@regras.test', 'Pro Regras', '12000000-0000-4000-8000-000000000002');
select tests.create_user('outra@regras.test', 'Dona Outra', '12000000-0000-4000-8000-000000000003');
select tests.create_user('cliente@regras.test', 'Cliente', '12000000-0000-4000-8000-000000000004');
select tests.create_establishment('12000000-0000-4000-8000-000000000001', 'Regras A', 'salon', '12a00000-0000-4000-8000-00000000000a');
select tests.create_establishment('12000000-0000-4000-8000-000000000003', 'Regras B', 'salon', '12a00000-0000-4000-8000-00000000000b');
select tests.add_member('12a00000-0000-4000-8000-00000000000a', '12000000-0000-4000-8000-000000000002', 'professional');

-- The defaults of Q8 in a new salon.
select results_eq(
  $$ select min_advance_minutes, horizon_days, slot_step_minutes, free_cancel_hours,
            late_tolerance_minutes, max_future_bookings_per_client, no_preference_enabled
     from public.establishment_booking_rules where establishment_id = '12a00000-0000-4000-8000-00000000000a' $$,
  $$ values (30, 60, 30, 24, 15, 3, true) $$,
  'a new salon is born with the defaults of Q8'
);
select is(
  (select count(*)::int from public.establishments e
   where not exists (select 1 from public.establishment_booking_rules r where r.establishment_id = e.id)),
  0,
  'every salon has its rules, the old ones too (FR-001)'
);

-- The limits of data-model.md.
select throws_ok(
  $$ update public.establishment_booking_rules set min_advance_minutes = 1441 where establishment_id = '12a00000-0000-4000-8000-00000000000a' $$,
  '23514', null, 'min_advance_minutes above 1440 is refused'
);
select throws_ok(
  $$ update public.establishment_booking_rules set horizon_days = 0 where establishment_id = '12a00000-0000-4000-8000-00000000000a' $$,
  '23514', null, 'horizon_days below 1 is refused'
);
select throws_ok(
  $$ update public.establishment_booking_rules set slot_step_minutes = 4 where establishment_id = '12a00000-0000-4000-8000-00000000000a' $$,
  '23514', null, 'slot_step_minutes below 5 is refused'
);
select throws_ok(
  $$ update public.establishment_booking_rules set free_cancel_hours = 169 where establishment_id = '12a00000-0000-4000-8000-00000000000a' $$,
  '23514', null, 'free_cancel_hours above 168 is refused'
);
select throws_ok(
  $$ update public.establishment_booking_rules set late_tolerance_minutes = 121 where establishment_id = '12a00000-0000-4000-8000-00000000000a' $$,
  '23514', null, 'late_tolerance_minutes above 120 is refused'
);
select throws_ok(
  $$ update public.establishment_booking_rules set max_future_bookings_per_client = 21 where establishment_id = '12a00000-0000-4000-8000-00000000000a' $$,
  '23514', null, 'max_future_bookings_per_client above 20 is refused'
);

-- A change writes one record with before and after.
update public.establishment_booking_rules set free_cancel_hours = 12 where establishment_id = '12a00000-0000-4000-8000-00000000000a';
select results_eq(
  $$ select action, (old_data ->> 'free_cancel_hours')::int, (new_data ->> 'free_cancel_hours')::int
     from public.audit_log where table_name = 'establishment_booking_rules'
       and record_id = '12a00000-0000-4000-8000-00000000000a' $$,
  $$ values ('booking_rules.updated', 24, 12) $$,
  'a change of the rules is logged once, with before and after'
);
update public.establishment_booking_rules set free_cancel_hours = 12 where establishment_id = '12a00000-0000-4000-8000-00000000000a';
select is(
  (select count(*)::int from public.audit_log where table_name = 'establishment_booking_rules'),
  1,
  'an update that changes nothing is not logged'
);

-- Who reads.
select tests.act_as('12000000-0000-4000-8000-000000000001');
select results_eq(
  $$ select establishment_id from public.establishment_booking_rules $$,
  $$ values ('12a00000-0000-4000-8000-00000000000a'::uuid) $$,
  'the owner reads the rules of her salon only'
);
select tests.act_as('12000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select establishment_id from public.establishment_booking_rules $$,
  $$ values ('12a00000-0000-4000-8000-00000000000a'::uuid) $$,
  'a professional of the salon reads its rules'
);
select tests.act_as('12000000-0000-4000-8000-000000000004');
select is_empty(
  $$ select * from public.establishment_booking_rules $$,
  'a client reads no rules directly'
);
select throws_ok(
  $$ update public.establishment_booking_rules set horizon_days = 90 $$,
  '42501', null, 'nobody writes the rules directly'
);
select tests.act_as('12000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ update public.establishment_booking_rules set horizon_days = 90 $$,
  '42501', null, 'not even the owner writes the rules directly'
);
select tests.act_as_anon();
select throws_ok(
  $$ select * from public.establishment_booking_rules $$,
  '42501', null, 'a visitor cannot read the table'
);

-- ---------------------------------------------------------------------------
-- M7: update_booking_rules (FR-002, P3)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_user('adm@regras.test', 'Admin Regras', '12000000-0000-4000-8000-000000000005');
select tests.add_platform_role('12000000-0000-4000-8000-000000000005', 'admin');
select tests.create_user('ger@regras.test', 'Gerente Regras', '12000000-0000-4000-8000-000000000006');
select tests.add_member('12a00000-0000-4000-8000-00000000000a', '12000000-0000-4000-8000-000000000006', 'manager');
select tests.act_as('12000000-0000-4000-8000-000000000001');
select is(
  (public.update_booking_rules('12a00000-0000-4000-8000-00000000000a', '{"horizon_days": 90, "no_preference_enabled": false}') ->> 'horizon_days')::int,
  90,
  'the owner changes only the keys she sends'
);
select is(
  (select free_cancel_hours from public.establishment_booking_rules where establishment_id = '12a00000-0000-4000-8000-00000000000a'),
  12,
  'the others stay'
);
select throws_ok(
  $$ select public.update_booking_rules('12a00000-0000-4000-8000-00000000000a', '{"slot_step_minutes": 200}') $$,
  'P0001', 'invalid_booking_rule', 'a value outside the limits is refused'
);
select is(
  tests.error_detail($$ select public.update_booking_rules('12a00000-0000-4000-8000-00000000000a', '{"slot_step_minutes": 200}') $$),
  'slot_step_minutes',
  'with the key in the detail'
);
select throws_ok(
  $$ select public.update_booking_rules('12a00000-0000-4000-8000-00000000000a', '{"color": 1}') $$,
  'P0001', 'invalid_booking_rule', 'an unknown key is refused'
);
select tests.act_as('12000000-0000-4000-8000-000000000006');
select throws_ok(
  $$ select public.update_booking_rules('12a00000-0000-4000-8000-00000000000a', '{"horizon_days": 30}') $$,
  '42501', null, 'the manager cannot change the rules'
);
select tests.act_as('12000000-0000-4000-8000-000000000005');
select lives_ok(
  $$ select public.update_booking_rules('12a00000-0000-4000-8000-00000000000a', '{"free_cancel_hours": 48}') $$,
  'the admin changes them in the beta, at the request of the salon (P3)'
);
select tests.act_as_postgres();
select is(
  (select actor_capacity from public.audit_log where table_name = 'establishment_booking_rules'
   and (new_data ->> 'free_cancel_hours')::int = 48),
  'platform_admin',
  'logged as platform_admin'
);

select * from finish();
rollback;
