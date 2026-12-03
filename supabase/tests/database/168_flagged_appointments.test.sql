-- The list "Para decidir" (spec 009, M7, owner's choice P1-B; FR-013,
-- FR-020, FR-023): the future valid times with a mark to decide, "Manter"
-- takes a time off the list, a new mark brings it back, a time that passed
-- leaves, owner and manager only (the professional refused), and the table
-- reached only by the two functions.
begin;

select plan(14);

select tests.create_user('dona@a168.test', 'Dona A', '16800000-0000-4000-8000-00000000000a');
select tests.create_user('dona@b168.test', 'Dona B', '16800000-0000-4000-8000-00000000000b');
select tests.create_user('gerente@a168.test', 'Gerente A', '16800000-0000-4000-8000-0000000000a1');
select tests.create_user('bianca@a168.test', 'Bianca', '16800000-0000-4000-8000-000000000001');
select tests.create_client('maria@a168.test', 'Maria Souza', '+5543990001680', '16800000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('16800000-0000-4000-8000-00000000000a', '168a0000-0000-4000-8000-00000000000a', 'Studio A');
select tests.create_agenda_salon('16800000-0000-4000-8000-00000000000b', '168a0000-0000-4000-8000-00000000000b', 'Espaço B');
select tests.add_member('168a0000-0000-4000-8000-00000000000a', '16800000-0000-4000-8000-0000000000a1', 'manager');
select tests.link_staff_login(tests.ref('168a0000-0000-4000-8000-00000000000a', 'bianca'), '16800000-0000-4000-8000-000000000001');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h cross join public.establishments e where e.id::text like '168a0000-%';

select set_config('test.a', '168a0000-0000-4000-8000-00000000000a', true);
select set_config('test.b', '168a0000-0000-4000-8000-00000000000b', true);
select set_config('test.ana', tests.ref('168a0000-0000-4000-8000-00000000000a', 'ana')::text, true);
select set_config('test.juliana', tests.ref('168a0000-0000-4000-8000-00000000000a', 'juliana')::text, true);
-- Ana: a time on D at 9h and one on D+1 at 9h; Juliana: one on D at 10h; a
-- past time of Ana left open; in B, a time of Ana of B.
select set_config('test.t1', tests.add_appointment('16800000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid,
  tests.at(tests.agenda_day(2), '09:00'))::text, true);
select set_config('test.t2', tests.add_appointment('16800000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid,
  tests.at(tests.agenda_day(2) + 1, '09:00'))::text, true);
select set_config('test.t3', tests.add_appointment('16800000-0000-4000-8000-000000000003', current_setting('test.juliana')::uuid,
  tests.at(tests.agenda_day(2), '10:00'))::text, true);
select set_config('test.past', tests.add_appointment('16800000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid,
  now() - interval '1 day', now() - interval '1 day' + interval '45 minutes')::text, true);
select tests.add_appointment('16800000-0000-4000-8000-000000000003', tests.ref('168a0000-0000-4000-8000-00000000000b', 'ana'),
  tests.at(tests.agenda_day(2), '09:00'));

-- 1. Nothing to decide until a change; then Ana stops doing the escova.
select tests.act_as('16800000-0000-4000-8000-00000000000a');
select is(public.list_flagged_appointments(current_setting('test.a')::uuid), '{"total": 0, "appointments": []}'::jsonb,
  'with no mark, nothing to decide');
select public.set_staff_services(current_setting('test.ana')::uuid, '{}');
select set_config('test.r', public.list_flagged_appointments(current_setting('test.a')::uuid)::text, true);
select is((current_setting('test.r')::jsonb ->> 'total')::int, 2, 'the two future times of Ana are to decide; the past one is not');
select is(
  (select array[x ->> 'client_label', x -> 'flags' ->> 0, x -> 'services' ->> 0]
   from jsonb_array_elements(current_setting('test.r')::jsonb -> 'appointments') as x limit 1),
  array['Maria Souza', 'staff_service_removed', 'Escova'], 'each with the client, the mark and the service'
);

-- 2. Keep one; it leaves the list.
select lives_ok($$ select public.keep_flagged_appointment(current_setting('test.t1')::uuid) $$, 'the owner keeps a time');
select is((public.list_flagged_appointments(current_setting('test.a')::uuid) ->> 'total')::int, 1, 'the kept time leaves the list');
select tests.act_as('16800000-0000-4000-8000-0000000000a1');
select lives_ok($$ select public.keep_flagged_appointment(current_setting('test.t2')::uuid) $$, 'the manager keeps a time too');
select is((public.list_flagged_appointments(current_setting('test.a')::uuid) ->> 'total')::int, 0, 'and the list is empty');

-- 3. A new mark brings it back: Ana deactivated.
select tests.act_as('16800000-0000-4000-8000-00000000000a');
select public.set_staff_member_active(current_setting('test.ana')::uuid, false);
select is(
  (select jsonb_agg(x -> 'flags' order by x ->> 'starts_at')
   from jsonb_array_elements(public.list_flagged_appointments(current_setting('test.a')::uuid) -> 'appointments') as x),
  '[["staff_inactive", "staff_service_removed"], ["staff_inactive", "staff_service_removed"]]'::jsonb,
  'a new mark brings the kept times back'
);

-- 4. Who may.
select tests.act_as('16800000-0000-4000-8000-000000000001');
select throws_ok($$ select public.list_flagged_appointments(current_setting('test.a')::uuid) $$, '42501', 'forbidden',
  'the professional does not read the list');
select throws_ok($$ select public.keep_flagged_appointment(current_setting('test.t3')::uuid) $$, '42501', 'forbidden',
  'nor keeps a time');
select tests.act_as('16800000-0000-4000-8000-00000000000b');
select throws_ok($$ select public.list_flagged_appointments(current_setting('test.a')::uuid) $$, 'P0002', 'not_found',
  'the owner of another salon gets not_found in the list');
select throws_ok($$ select public.keep_flagged_appointment(current_setting('test.t1')::uuid) $$, 'P0002', 'not_found',
  'and in keeping a time of A');
select tests.act_as('16800000-0000-4000-8000-00000000000a');
select throws_ok($$ select public.keep_flagged_appointment(current_setting('test.past')::uuid) $$, 'invalid_appointment_status',
  'a time that passed is not kept');
select tests.act_as_postgres();
select results_eq(
  $$ select c.relrowsecurity, (select count(*)::int from pg_catalog.pg_policy p where p.polrelid = c.oid),
            has_table_privilege('authenticated', c.oid, 'select, insert, update, delete'),
            has_table_privilege('anon', c.oid, 'select, insert, update, delete')
     from pg_catalog.pg_class c where c.oid = 'public.appointment_flag_reviews'::regclass $$,
  $$ values (true, 0, false, false) $$,
  'appointment_flag_reviews has RLS, no policy and no privilege for the API roles'
);

select * from finish();
rollback;
