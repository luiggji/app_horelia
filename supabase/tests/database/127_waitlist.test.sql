-- waitlist_entries (spec 005, FR-040 to FR-044; research R16): the
-- constraints, who reads, "expired" computed by the day of the salon. The
-- functions (M6) and the rounds of openings (M9) add their cases below.
begin;

select plan(19);

select tests.create_user('dona@espera.test', 'Dona Espera', '12700000-0000-4000-8000-000000000001');
select tests.create_client('maria@espera.test', 'Maria Espera', '+5543990000021', '12700000-0000-4000-8000-000000000002');
select tests.create_client('joana@espera.test', 'Joana Espera', '+5543990000022', '12700000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('12700000-0000-4000-8000-000000000001', '127a0000-0000-4000-8000-00000000000a');

create temp table lines on commit drop as
select jsonb_build_array(jsonb_build_object(
  'service_id', tests.ref('127a0000-0000-4000-8000-00000000000a', 'escova'),
  'variant_id', null, 'addon_ids', '[]'::jsonb, 'staff_member_id', null)) as v;

insert into public.waitlist_entries (id, establishment_id, client_profile_id, local_date, periods, lines)
values ('12700000-0000-4000-8000-0000000000e1', '127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000002',
        tests.agenda_day(1), '{morning}', (select v from lines)),
       ('12700000-0000-4000-8000-0000000000e2', '127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000003',
        tests.agenda_day(1), '{afternoon}', (select v from lines));

select throws_ok(
  $$ insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
     values ('127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000002', tests.agenda_day(1), '{evening}', (select v from lines)) $$,
  '23505', null,
  'one active entry per client, salon and day'
);
select throws_ok(
  $$ insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
     values ('127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000002', tests.agenda_day(2), '{}', (select v from lines)) $$,
  '23514', null,
  'at least one period'
);
update public.waitlist_entries set status = 'left' where id = '12700000-0000-4000-8000-0000000000e1';
select lives_ok(
  $$ insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
     values ('127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000002', tests.agenda_day(1), '{evening}', (select v from lines)) $$,
  'after leaving, she can enter the same day again'
);

select ok(
  not private.waitlist_is_expired(w, tests.at(w.local_date, '23:59')),
  'an entry is alive until the end of its day in the salon'
) from public.waitlist_entries w where w.id = '12700000-0000-4000-8000-0000000000e2';
select ok(
  private.waitlist_is_expired(w, tests.at(w.local_date + 1, '00:00')),
  'and expired from the next local day'
) from public.waitlist_entries w where w.id = '12700000-0000-4000-8000-0000000000e2';

select tests.act_as('12700000-0000-4000-8000-000000000002');
select results_eq(
  $$ select client_profile_id from public.waitlist_entries group by 1 $$,
  $$ values ('12700000-0000-4000-8000-000000000002'::uuid) $$,
  'a client reads only her own entries'
);
select tests.act_as('12700000-0000-4000-8000-000000000001');
select is_empty(
  $$ select * from public.waitlist_entries $$,
  'the salon does not read the waitlist in this spec'
);
select throws_ok(
  $$ update public.waitlist_entries set status = 'left' $$,
  '42501', null,
  'no direct write'
);

-- ---------------------------------------------------------------------------
-- M6: join, leave, served (US-047)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
update public.waitlist_entries set status = 'left' where client_profile_id = '12700000-0000-4000-8000-000000000002';
select tests.act_as('12700000-0000-4000-8000-000000000002');
create temp table j1 on commit drop as
select public.join_waitlist('127a0000-0000-4000-8000-00000000000a',
  jsonb_build_array(jsonb_build_object('service_id', tests.ref('127a0000-0000-4000-8000-00000000000a', 'escova'),
    'staff_member_id', tests.ref('127a0000-0000-4000-8000-00000000000a', 'ana'))),
  array[tests.agenda_day(2), tests.agenda_day(2) + 1], '{morning,afternoon}') as j;
select is(jsonb_array_length((select j -> 'entries' from j1)), 2, 'one entry per day');
select results_eq(
  $$ select e ->> 'place_name', e ->> 'service_name', e ->> 'professional_name', e -> 'periods'
     from j1, jsonb_array_elements(j -> 'entries') as e order by e ->> 'local_date' limit 1 $$,
  $$ values ('Studio Bela Flor', 'Escova', 'Ana Paula', '["morning", "afternoon"]'::jsonb) $$,
  'each entry tells the place, the service, the professional and the periods'
);
select lives_ok(
  format('select public.join_waitlist(%L, %L, %L, %L)', '127a0000-0000-4000-8000-00000000000a',
    jsonb_build_array(jsonb_build_object('service_id', tests.ref('127a0000-0000-4000-8000-00000000000a', 'escova'))),
    array[tests.agenda_day(2)], '{evening}'),
  'joining the same day again changes the request'
);
select is(
  (select count(*)::int from public.waitlist_entries
   where client_profile_id = '12700000-0000-4000-8000-000000000002' and local_date = tests.agenda_day(2) and status = 'active'),
  1,
  'and keeps one entry for that day'
);
select throws_ok(
  format('select public.join_waitlist(%L, %L, %L, %L)', '127a0000-0000-4000-8000-00000000000a',
    jsonb_build_array(jsonb_build_object('service_id', tests.ref('127a0000-0000-4000-8000-00000000000a', 'escova'))),
    array[current_date - 1], '{evening}'),
  'P0001', 'waitlist_date_invalid', 'a past day is refused'
);
select throws_ok(
  format('select public.join_waitlist(%L, %L, %L, %L)', '127a0000-0000-4000-8000-00000000000a',
    jsonb_build_array(jsonb_build_object('service_id', tests.ref('127a0000-0000-4000-8000-00000000000a', 'escova'))),
    array[tests.agenda_day(2)], '{}'),
  'P0001', 'waitlist_periods_required', 'a request without a period is refused'
);
select lives_ok(
  format('select public.leave_waitlist(%L)', (select (j -> 'entries' -> 1 ->> 'id') from j1)),
  'she leaves an entry'
);
select lives_ok(
  format('select public.leave_waitlist(%L)', (select (j -> 'entries' -> 1 ->> 'id') from j1)),
  'leaving again is not an error'
);
select tests.act_as('12700000-0000-4000-8000-000000000003');
select throws_ok(
  format('select public.leave_waitlist(%L)', (select (j -> 'entries' -> 0 ->> 'id') from j1)),
  'P0002', 'not_found', 'another client gets not_found'
);
select tests.act_as_anon();
select throws_ok(
  $$ select public.join_waitlist('127a0000-0000-4000-8000-00000000000a', '[]', '{}', '{morning}') $$,
  '42501', null, 'a visitor cannot join'
);
select tests.act_as_postgres();
update public.establishments set status = 'suspended' where id = '127a0000-0000-4000-8000-00000000000a';
select tests.act_as('12700000-0000-4000-8000-000000000003');
select throws_ok(
  format('select public.join_waitlist(%L, %L, %L, %L)', '127a0000-0000-4000-8000-00000000000a',
    jsonb_build_array(jsonb_build_object('service_id', tests.ref('127a0000-0000-4000-8000-00000000000a', 'escova'))),
    array[tests.agenda_day(2)], '{morning}'),
  'P0001', 'establishment_unavailable', 'a suspended salon takes no entry'
);
select tests.act_as_postgres();

select * from finish();
rollback;
