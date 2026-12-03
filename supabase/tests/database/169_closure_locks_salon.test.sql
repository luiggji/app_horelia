-- A closure of the salon and a holiday it stops opening on take the salon
-- row first (spec 009, security review of its database, M1): the closure
-- and the holiday closing still refuse over a booked time and pass on a
-- free day, both now lock the salon FOR UPDATE before writing, and the
-- grants of the functions of spec 004 stay. The race itself is proved by
-- concurrency scenario 20.
begin;

select plan(7);

select tests.create_user('dona@a169.test', 'Dona A', '16900000-0000-4000-8000-00000000000a');
select tests.create_client('maria@a169.test', 'Maria Souza', '+5543990001690', '16900000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('16900000-0000-4000-8000-00000000000a', '169a0000-0000-4000-8000-00000000000a', 'Studio A');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '169a0000-0000-4000-8000-00000000000a', h.id from public.holidays h;
select set_config('test.day', tests.agenda_day(3)::text, true);
select set_config('test.holiday', (select h.id::text from public.holidays h
  where h.holiday_date > now() + interval '400 days' order by h.holiday_date limit 1), true);
select tests.add_appointment('16900000-0000-4000-8000-000000000003', tests.ref('169a0000-0000-4000-8000-00000000000a', 'ana'),
  tests.at(current_setting('test.day')::date, '10:00'));

set constraints all immediate;
select tests.act_as('16900000-0000-4000-8000-00000000000a');
select is(
  tests.error_message($$ select public.add_establishment_closure('169a0000-0000-4000-8000-00000000000a',
    current_setting('test.day')::date, current_setting('test.day')::date) $$),
  'agenda_conflict', 'a closure over a booked time is still refused'
);
select lives_ok(
  $$ select public.add_establishment_closure('169a0000-0000-4000-8000-00000000000a',
    current_setting('test.day')::date + 1, current_setting('test.day')::date + 1) $$,
  'a closure of a free day still passes'
);
select lives_ok(
  $$ select public.set_holiday_opening('169a0000-0000-4000-8000-00000000000a', current_setting('test.holiday')::uuid, false) $$,
  'closing on a free holiday still passes'
);
select tests.act_as_postgres();
select ok(pg_get_functiondef('private.apply_closure(uuid, date, date, text, text)'::regprocedure)
  ~ 'from public\.establishments e where e\.id = p_establishment_id for update',
  'the closure takes the salon FOR UPDATE');
select ok(pg_get_functiondef('public.set_holiday_opening(uuid, uuid, boolean)'::regprocedure)
  ~ 'from public\.establishments e where e\.id = p_establishment_id for update',
  'the holiday closing takes the salon FOR UPDATE');
select ok(
  has_function_privilege('authenticated', 'public.set_holiday_opening(uuid, uuid, boolean)', 'execute')
    and not has_function_privilege('anon', 'public.set_holiday_opening(uuid, uuid, boolean)', 'execute')
    and has_function_privilege('authenticated', 'public.add_establishment_closure(uuid, date, date, text)', 'execute')
    and not has_function_privilege('authenticated', 'private.apply_closure(uuid, date, date, text, text)', 'execute'),
  'the grants of the functions of spec 004 stay'
);
select ok(
  (select p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false) from pg_catalog.pg_proc p
   where p.oid = 'private.apply_closure(uuid, date, date, text, text)'::regprocedure),
  'apply_closure stays security definer with an empty search_path'
);

select * from finish();
rollback;
