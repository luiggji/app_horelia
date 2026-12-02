-- waitlist_entries (spec 005, FR-040 to FR-044; research R16): the
-- constraints, who reads, "expired" computed by the day of the salon. The
-- functions (M6) and the rounds of openings (M9) add their cases below.
begin;

select plan(54);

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
    jsonb_build_array(jsonb_build_object('service_id', tests.ref('127a0000-0000-4000-8000-00000000000a', 'escova'),
      'extra', repeat('x', 1000))),
    array[tests.agenda_day(2)], '{evening}'),
  'joining the same day again changes the request'
);
select is(
  (select jsonb_agg(k order by k) from public.waitlist_entries w, jsonb_object_keys(w.lines -> 0) as k
   where w.client_profile_id = '12700000-0000-4000-8000-000000000002' and w.local_date = tests.agenda_day(2) and w.status = 'active'),
  '["addon_ids", "service_id", "staff_member_id", "variant_id"]'::jsonb,
  'the request is stored as resolved, never with what else was sent'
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
    -- Yesterday in the salon's zone, not in the session's (UTC is a day
    -- ahead between 21h and midnight in São Paulo).
    array[(now() at time zone 'America/Sao_Paulo')::date - 1], '{evening}'),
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

-- ---------------------------------------------------------------------------
-- M9: the rounds of openings (US-047 2 to 10), with the clock fixed
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
update public.establishments set status = 'approved' where id = '127a0000-0000-4000-8000-00000000000a';
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '127a0000-0000-4000-8000-00000000000a', h.id from public.holidays h on conflict do nothing;
select tests.create_client('lia@espera.test', 'Lia Espera', '+5543990000023', '12700000-0000-4000-8000-000000000004');
create temp table w on commit drop as select tests.agenda_day(3) as d;
create function pg_temp.d(p_plus int default 0) returns date language sql as $$ select d + p_plus from w $$;
create function pg_temp.at(p_time time, p_plus int default 0) returns timestamptz language sql as $$ select tests.at(pg_temp.d(p_plus), p_time) $$;
create function pg_temp.offer_at(p_entry uuid, p_now timestamptz) returns timestamptz language plpgsql as $$
  declare v_id uuid := private.offer_waitlist_entry(p_entry, p_now);
  begin
    return (select deliver_at from public.notifications where id = v_id);
  end $$;
create function pg_temp.line(p_service text, p_staff text default null) returns jsonb language sql as $$
  select jsonb_build_array(jsonb_build_object('service_id', tests.ref('127a0000-0000-4000-8000-00000000000a', p_service),
    'staff_member_id', case when p_staff is null then null else tests.ref('127a0000-0000-4000-8000-00000000000a', p_staff) end)) $$;

-- Bianca (the manicure) and Ana full on the day.
create temp table busy on commit drop as
select tests.add_appointment(tests.busy_client(), tests.ref('127a0000-0000-4000-8000-00000000000a', 'bianca'),
  pg_temp.at('09:00'), pg_temp.at('12:00')) as morning,
  tests.add_appointment(tests.busy_client(), tests.ref('127a0000-0000-4000-8000-00000000000a', 'bianca'),
  pg_temp.at('13:00'), pg_temp.at('18:00')) as afternoon;
select tests.add_busy(tests.ref('127a0000-0000-4000-8000-00000000000a', 'ana'), pg_temp.at('09:00'), pg_temp.at('12:00'));
select tests.add_busy(tests.ref('127a0000-0000-4000-8000-00000000000a', 'ana'), pg_temp.at('13:00'), pg_temp.at('18:00'));
update public.waitlist_entries set status = 'left' where status = 'active';
insert into public.waitlist_entries (id, establishment_id, client_profile_id, local_date, periods, lines)
values ('12700000-0000-4000-8000-0000000000f1', '127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000002',
        pg_temp.d(), '{morning}', pg_temp.line('manicure')),
       ('12700000-0000-4000-8000-0000000000f2', '127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000003',
        pg_temp.d(), '{morning,afternoon}', pg_temp.line('manicure', 'bianca')),
       ('12700000-0000-4000-8000-0000000000f3', '127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000004',
        pg_temp.d(), '{morning}', pg_temp.line('escova', 'ana'));
select is(
  (select count(*)::int from public.notifications where kind = 'waitlist_opening'
   and waitlist_entry_id in ('12700000-0000-4000-8000-0000000000f1', '12700000-0000-4000-8000-0000000000f2', '12700000-0000-4000-8000-0000000000f3')),
  0,
  'entering on a full day tells nobody'
);

-- The morning of Bianca opens.
select pgmq.purge_queue('agenda_openings');
update public.appointments set status = 'cancelled_by_client' where id = (select morning from busy);
update public.agenda_blocks set active = false where appointment_id = (select morning from busy);
select ok(
  (select count(*) from pgmq.read('agenda_openings', 0, 100) as m
   where m.message ->> 'establishment_id' = '127a0000-0000-4000-8000-00000000000a'
     and m.message ->> 'local_date' = pg_temp.d()::text) >= 1,
  'a released block puts the salon and the day on the queue'
);
select is(private.process_agenda_openings(pg_temp.at('15:00', -1)), 2, 'the round tells both entries that serve (US-047 2)');
select is(
  (select count(*)::int from pgmq.q_agenda_openings) + (select count(*)::int from pgmq.a_agenda_openings),
  0,
  'the openings read are deleted, not archived: neither the queue nor the archive grows'
);
select results_eq(
  $$ select count(distinct deliver_at)::int, count(*)::int from public.notifications where kind = 'waitlist_opening'
     and waitlist_entry_id in ('12700000-0000-4000-8000-0000000000f1', '12700000-0000-4000-8000-0000000000f2') $$,
  $$ values (1, 2) $$,
  'all with the same moment: nobody is favoured'
);
select is(
  (select count(*)::int from public.notifications where kind = 'waitlist_opening' and waitlist_entry_id = '12700000-0000-4000-8000-0000000000f3'),
  0,
  'an entry with the chosen professional is not told of an opening of another (US-047 4)'
);
select ok(
  (select body like 'Abriu uma vaga no Studio Bela Flor, %manhã. Quem confirmar primeiro fica com ela.'
   from public.notifications where waitlist_entry_id = '12700000-0000-4000-8000-0000000000f1'),
  'the text of the V2, with the day and the period'
);
select is(
  (select count(*)::int from public.agenda_blocks
   where staff_member_id = tests.ref('127a0000-0000-4000-8000-00000000000a', 'bianca') and active and period && tstzrange(pg_temp.at('09:00'), pg_temp.at('12:00'))),
  0,
  'and nothing is reserved'
);

-- Openings together: another one 2 minutes later is not told again yet.
update public.appointments set status = 'cancelled_by_client' where id = (select afternoon from busy);
update public.agenda_blocks set active = false where appointment_id = (select afternoon from busy);
select is(
  private.offer_waitlist_entry('12700000-0000-4000-8000-0000000000f2', pg_temp.at('15:02', -1)),
  null,
  'openings within 5 minutes of the last notice wait (US-047 9)'
);
select isnt(
  private.offer_waitlist_entry('12700000-0000-4000-8000-0000000000f2', pg_temp.at('15:06', -1)),
  null,
  'and become one more notice after the 5 minutes, with the new starts only'
);
select is(
  private.offer_waitlist_entry('12700000-0000-4000-8000-0000000000f2', pg_temp.at('15:20', -1)),
  null,
  'nothing new, no notice'
);

-- Quiet hours (US-047 10).
update public.waitlist_entries set last_offered_slots = '{}', last_offered_at = null where id = '12700000-0000-4000-8000-0000000000f1';
select is(
  pg_temp.offer_at('12700000-0000-4000-8000-0000000000f1', pg_temp.at('22:00', -1)),
  pg_temp.at('08:00'),
  'an opening found at 22h for the next day goes at 8h'
);
update public.waitlist_entries set last_offered_slots = '{}', last_offered_at = null where id = '12700000-0000-4000-8000-0000000000f1';
select is(
  pg_temp.offer_at('12700000-0000-4000-8000-0000000000f1', pg_temp.at('07:00')),
  pg_temp.at('07:00'),
  'an opening found at 7h for the same day goes at once'
);

-- Expired, service down.
update public.waitlist_entries set last_offered_slots = '{}', last_offered_at = null where id = '12700000-0000-4000-8000-0000000000f1';
select is(private.offer_waitlist_entry('12700000-0000-4000-8000-0000000000f1', pg_temp.at('08:00', 1)), null,
  'an expired entry is never told (US-047 6)');
update public.services set status = 'paused' where id = tests.ref('127a0000-0000-4000-8000-00000000000a', 'manicure');
select is(private.offer_waitlist_entry('12700000-0000-4000-8000-0000000000f1', pg_temp.at('15:00', -1)), null,
  'an entry of a service taken down stays and never serves');
update public.services set status = 'active' where id = tests.ref('127a0000-0000-4000-8000-00000000000a', 'manicure');

-- "Quero a vaga" and the list.
grant select on w to authenticated;
grant execute on all functions in schema pg_temp to authenticated;
select tests.act_as('12700000-0000-4000-8000-000000000002');
select results_eq(
  format($$ select o ->> 'status', o ->> 'local_date', o -> 'lines' -> 0 ->> 'service_id' from public.get_waitlist_offer(%L) as o $$,
    (select id from public.notifications where waitlist_entry_id = '12700000-0000-4000-8000-0000000000f1' and status = 'delivered' limit 1)),
  format($$ values ('open', %L, %L) $$, pg_temp.d(), tests.ref('127a0000-0000-4000-8000-00000000000a', 'manicure')),
  '"Quero a vaga" opens the booking with the request and the day (CLI-51)'
);
select ok(
  (select bool_or((x ->> 'has_offer')::boolean) from jsonb_array_elements(public.list_my_notifications()) as x),
  'the notice in the list has the offer'
);
select public.leave_waitlist('12700000-0000-4000-8000-0000000000f1');
select is(
  (select public.get_waitlist_offer(id) ->> 'status' from public.notifications
   where waitlist_entry_id = '12700000-0000-4000-8000-0000000000f1' and status = 'delivered' limit 1),
  'expired',
  'after leaving, the offer is expired (regra 15)'
);
select tests.act_as_postgres();

-- Entering with an opening already there is told at once (US-047 8).
insert into public.waitlist_entries (id, establishment_id, client_profile_id, local_date, periods, lines)
values ('12700000-0000-4000-8000-0000000000f4', '127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000004',
        pg_temp.d(1), '{morning,afternoon}', pg_temp.line('manicure'));
select is(
  (select count(*)::int from public.notifications where waitlist_entry_id = '12700000-0000-4000-8000-0000000000f4'),
  1,
  'an entry on a day with a free time already open is told at once (FR-044)'
);
-- Told at once, but outside the quiet hours (21h to 8h in the salon) the
-- notice of another day waits for 8h (FR-044): deliver it when it is due,
-- so the offer below reads the same at any hour the tests run.
select private.deliver_due_notifications(
  (select deliver_at from public.notifications where waitlist_entry_id = '12700000-0000-4000-8000-0000000000f4'));

select tests.act_as('12700000-0000-4000-8000-000000000004');
select results_eq(
  $$ select o ->> 'date', o ->> 'timezone', o ->> 'slug' is not null
     from public.notifications n, public.get_waitlist_offer(n.id) as o
     where n.waitlist_entry_id = '12700000-0000-4000-8000-0000000000f4' $$,
  format($$ values (%L, 'America/Sao_Paulo', true) $$, pg_temp.d(1)),
  'the offer has the local date, the zone and the slug (Frente 40)'
);
select tests.act_as_postgres();

-- The caps of active entries of an account: 31 in a salon, 60 in all.
select tests.create_user('dona2@espera.test', 'Dona Espera Dois', '12700000-0000-4000-8000-000000000011');
select tests.create_agenda_salon('12700000-0000-4000-8000-000000000011', '127b0000-0000-4000-8000-00000000000b');
select tests.create_client('teto@espera.test', 'Teto Espera', '+5543990000039', '12700000-0000-4000-8000-000000000009');
insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
select '127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000009', tests.agenda_day(100) + n, '{morning}', (select v from lines)
from generate_series(0, 30) as n;
create function pg_temp.refusal_detail(p_sql text) returns text language plpgsql as $$
declare v_detail text;
begin
  execute p_sql;
  return null;
exception when others then
  get stacked diagnostics v_detail = pg_exception_detail;
  return sqlerrm || ':' || v_detail;
end;
$$;
grant execute on function pg_temp.refusal_detail(text) to authenticated;
grant select on lines to authenticated;
select tests.act_as('12700000-0000-4000-8000-000000000009');
select is(
  pg_temp.refusal_detail(format('select public.join_waitlist(%L, %L, %L, %L)', '127a0000-0000-4000-8000-00000000000a',
    (select v from lines), array[tests.agenda_day(2)], '{morning}')),
  'waitlist_limit_reached:31',
  'the 32nd active entry in a salon is refused, with the cap as the detail'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.waitlist_entries where client_profile_id = '12700000-0000-4000-8000-000000000009' and status = 'active'),
  31,
  'and nothing of that call stays'
);
delete from public.waitlist_entries
where client_profile_id = '12700000-0000-4000-8000-000000000009' and local_date = tests.agenda_day(100) + 30;
insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
select '127b0000-0000-4000-8000-00000000000b', '12700000-0000-4000-8000-000000000009', tests.agenda_day(100) + n, '{morning}',
  jsonb_build_array(jsonb_build_object('service_id', tests.ref('127b0000-0000-4000-8000-00000000000b', 'escova'),
    'variant_id', null, 'addon_ids', '[]'::jsonb, 'staff_member_id', null))
from generate_series(0, 29) as n;
select tests.act_as('12700000-0000-4000-8000-000000000009');
select is(
  pg_temp.refusal_detail(format('select public.join_waitlist(%L, %L, %L, %L)', '127a0000-0000-4000-8000-00000000000a',
    (select v from lines), array[tests.agenda_day(2)], '{morning}')),
  'waitlist_limit_reached:60',
  'the 61st active entry in all salons is refused, with the cap as the detail'
);
select tests.act_as_postgres();
update public.waitlist_entries set status = 'left'
where client_profile_id = '12700000-0000-4000-8000-000000000009' and establishment_id = '127b0000-0000-4000-8000-00000000000b'
  and local_date = tests.agenda_day(100);
select tests.act_as('12700000-0000-4000-8000-000000000009');
select lives_ok(
  format('select public.join_waitlist(%L, %L, %L, %L)', '127a0000-0000-4000-8000-00000000000a',
    (select v from lines), array[tests.agenda_day(2)], '{morning}'),
  'under both caps she joins'
);
select tests.act_as_postgres();

-- Entries of a past day hold no place: they do not count toward the caps,
-- and 90 days after their day they are cleaned up.
select tests.create_client('passado@espera.test', 'Passado Espera', '+5543990000049', '12700000-0000-4000-8000-000000000019');
insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
select '127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000019', current_date - 2 - n, '{morning}', (select v from lines)
from generate_series(0, 60) as n;
select tests.act_as('12700000-0000-4000-8000-000000000019');
select is(
  jsonb_array_length(public.list_my_appointments('upcoming') -> 'waitlist'),
  0,
  'past days are not in her list'
);
select lives_ok(
  format('select public.join_waitlist(%L, %L, %L, %L)', '127a0000-0000-4000-8000-00000000000a',
    (select v from lines), array[tests.agenda_day(2)], '{morning}'),
  'and 61 entries of past days do not count toward the caps'
);
select tests.act_as_postgres();
select is(private.purge_stale_waitlist_entries(now()), 0 + (
    select count(*)::int from public.waitlist_entries w
    where w.status = 'active' and w.local_date < current_date - 91
      and w.client_profile_id <> '12700000-0000-4000-8000-000000000019'),
  'nothing within 90 days of its day is cleaned up'
);
select ok(
  private.purge_stale_waitlist_entries(now() + interval '120 days') >= 61,
  'entries of past days go 90 days after their day'
);
select is(
  (select count(*)::int from public.waitlist_entries
   where client_profile_id = '12700000-0000-4000-8000-000000000019' and local_date < current_date),
  0,
  'none of her past days is left'
);

-- Booking with an entry of the waitlist (N4): the entry must be of the day
-- booked, and it ends as booked.
create function pg_temp.first_slot(p_day date) returns timestamptz language sql as $$
  select (public.get_available_slots('127a0000-0000-4000-8000-00000000000a', (select v from lines), p_day) -> 'slots' ->> 0)::timestamptz $$;
grant execute on function pg_temp.first_slot(date) to authenticated;
insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
values ('127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000019', tests.agenda_day(2), '{morning}', (select v from lines));
create temp table passado_entry on commit drop as
select id from public.waitlist_entries
where client_profile_id = '12700000-0000-4000-8000-000000000019' and status = 'active' and local_date = tests.agenda_day(2);
grant select on passado_entry to authenticated;
select tests.act_as('12700000-0000-4000-8000-000000000019');
select throws_ok(
  format('select public.book_appointment(p_establishment_id => %L, p_lines => %L, p_starts_at => %L, p_request_id => %L, p_waitlist_entry_id => %L)',
    '127a0000-0000-4000-8000-00000000000a', (select v from lines), pg_temp.first_slot(tests.agenda_day(3)), gen_random_uuid(),
    (select id from passado_entry)),
  'P0001', 'invalid_request',
  'an entry of another day than the one booked is refused'
);
select lives_ok(
  format('select public.book_appointment(p_establishment_id => %L, p_lines => %L, p_starts_at => %L, p_request_id => %L, p_waitlist_entry_id => %L)',
    '127a0000-0000-4000-8000-00000000000a', (select v from lines), pg_temp.first_slot(tests.agenda_day(2)), gen_random_uuid(),
    (select id from passado_entry)),
  'the entry of the day booked is accepted'
);
select tests.act_as_postgres();
select results_eq(
  $$ select w.status::text, (select count(*)::int from public.appointments a where a.waitlist_entry_id = w.id)
     from public.waitlist_entries w where w.id = (select id from passado_entry) $$,
  $$ values ('booked', 1) $$,
  'and ends as booked, linked to the appointment'
);

-- An appointment linked to an entry that is cleaned up keeps no link, and
-- one purge that fails does not stop the others of the nightly job.
insert into public.waitlist_entries (id, establishment_id, client_profile_id, local_date, periods, lines)
values ('12700000-0000-4000-8000-0000000000f9', '127a0000-0000-4000-8000-00000000000a', '12700000-0000-4000-8000-000000000019',
        current_date - 200, '{morning}', (select v from lines));
update public.appointments set waitlist_entry_id = '12700000-0000-4000-8000-0000000000f9'
where waitlist_entry_id = (select id from passado_entry);
create or replace function private.purge_old_notifications(p_now timestamptz default now())
returns int language plpgsql security definer set search_path = '' as $$
begin
  raise exception 'simulated_failure';
end;
$$;
select is(private.run_agenda_job('purge-deliveries'), 'done', 'the nightly job ends even when one purge fails');
select results_eq(
  $$ select (select count(*)::int from public.waitlist_entries where id = '12700000-0000-4000-8000-0000000000f9'),
            (select count(*)::int from public.appointments where client_profile_id = '12700000-0000-4000-8000-000000000019'
               and waitlist_entry_id is null) $$,
  $$ values (0, 1) $$,
  'the other purges ran: the stale entry is gone and the appointment keeps no link to it'
);

select * from finish();
rollback;
