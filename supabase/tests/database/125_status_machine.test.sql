-- The status machine of appointments (spec 005, FR-052, FR-053; research R3):
-- every pair of the table accepted, every other refused, the frozen columns
-- and the status the client sees. The times and roles of each action are in
-- the functions (M6, M7), whose cases are added below.
begin;

select plan(22);

select tests.create_user('dona@situacoes.test', 'Dona Situações', '12500000-0000-4000-8000-000000000001');
select tests.create_client('maria@situacoes.test', 'Maria Souza', '+5543990000002', '12500000-0000-4000-8000-000000000002');
select tests.create_agenda_salon('12500000-0000-4000-8000-000000000001', '125a0000-0000-4000-8000-00000000000a');

-- Walks an appointment to p_from and tries p_to; the error, or null.
create function pg_temp.try_pair(p_from public.appointment_status, p_to public.appointment_status, p_n int)
returns text
language plpgsql
as $$
declare
  v_id uuid := tests.add_appointment(
    '12500000-0000-4000-8000-000000000002',
    tests.ref('125a0000-0000-4000-8000-00000000000a', 'bianca'),
    tests.at(tests.agenda_day(2), '09:00') + make_interval(hours => p_n * 2)
  );
begin
  if p_from in ('completed', 'no_show', 'cancelled_by_client', 'cancelled_by_establishment', 'attendance_confirmed') then
    update public.appointments set status = p_from where id = v_id;
  end if;
  return tests.error_message(format('update public.appointments set status = %L where id = %L', p_to, v_id));
end;
$$;

create temp table pairs on commit drop as
select f.s as from_status, t.s as to_status, row_number() over () as n
from unnest(enum_range(null::public.appointment_status)) as f (s)
cross join unnest(enum_range(null::public.appointment_status)) as t (s)
where f.s <> t.s;

create temp table allowed (from_status public.appointment_status, to_status public.appointment_status) on commit drop;
insert into allowed values
  ('confirmed', 'attendance_confirmed'), ('attendance_confirmed', 'confirmed'),
  ('confirmed', 'cancelled_by_client'), ('attendance_confirmed', 'cancelled_by_client'),
  ('confirmed', 'cancelled_by_establishment'), ('attendance_confirmed', 'cancelled_by_establishment'),
  ('confirmed', 'completed'), ('attendance_confirmed', 'completed'),
  ('confirmed', 'no_show'), ('attendance_confirmed', 'no_show'),
  ('completed', 'no_show'), ('no_show', 'completed');

create temp table outcomes on commit drop as
select p.from_status, p.to_status,
  exists (select 1 from allowed a where a.from_status = p.from_status and a.to_status = p.to_status) as is_allowed,
  pg_temp.try_pair(p.from_status, p.to_status, p.n::int) as error
from pairs p;

select is(
  (select count(*)::int from outcomes where is_allowed and error is null),
  12,
  'each of the 12 pairs of the table is accepted'
);
select is(
  (select count(*)::int from outcomes where not is_allowed and error = 'invalid_status_transition'),
  18,
  'each of the 18 other pairs is refused with invalid_status_transition'
);

-- Frozen columns.
create temp table ap on commit drop as
select tests.add_appointment(
  '12500000-0000-4000-8000-000000000002',
  tests.ref('125a0000-0000-4000-8000-00000000000a', 'ana'),
  tests.at(tests.agenda_day(3), '10:00')
) as id;
select throws_ok(
  $$ update public.appointments set request_id = gen_random_uuid() where id = (select id from ap) $$,
  'P0001', 'frozen_column', 'the request id is frozen'
);
select throws_ok(
  $$ update public.appointments set cancel_notice_hours = 1 where id = (select id from ap) $$,
  'P0001', 'frozen_column', 'the deadline of the moment is frozen'
);
select throws_ok(
  $$ update public.appointments set late_tolerance_minutes = 1 where id = (select id from ap) $$,
  'P0001', 'frozen_column', 'the tolerance of the moment is frozen'
);
select throws_ok(
  $$ update public.appointment_items set price_cents = 1 where appointment_id = (select id from ap) $$,
  'P0001', 'frozen_column', 'the price of a service is frozen'
);
-- Spec 008, M2: the guard recreated keeps every column of spec 005 frozen
-- (the source, the record and the account, the professional of a service
-- outside the rescheduling by the salon), and the reschedule context of the
-- salon never frees the price nor the request.
select throws_ok(
  $$ update public.appointments set source = 'establishment' where id = (select id from ap) $$,
  'P0001', 'frozen_column', 'the source is frozen'
);
select throws_ok(
  $$ update public.appointments set client_profile_id = '12500000-0000-4000-8000-000000000001' where id = (select id from ap) $$,
  'P0001', 'frozen_column', 'the account is frozen out of the merge'
);
select throws_ok(
  format($$ update public.appointment_items set staff_member_id = %L where appointment_id = (select id from ap) $$,
         tests.ref('125a0000-0000-4000-8000-00000000000a', 'juliana')),
  'P0001', 'frozen_column', 'the professional of a service is frozen out of the rescheduling by the salon'
);
select throws_ok(
  $$ select set_config('horelia.salon_action', 'reschedule', true);
     update public.appointment_items set price_cents = 1 where appointment_id = (select id from ap) $$,
  'P0001', 'frozen_column', 'the rescheduling by the salon never frees the price of a service'
);
select set_config('horelia.salon_action', '', true);
select lives_ok(
  $$ update public.appointment_items set starts_at = starts_at + interval '1 hour', ends_at = ends_at + interval '1 hour'
     where appointment_id = (select id from ap) $$,
  'the times of a service move with a reschedule'
);
update public.appointments set status = 'completed' where id = (select id from ap);
select throws_ok(
  $$ update public.appointments set starts_at = starts_at + interval '1 hour', ends_at = ends_at + interval '1 hour'
     where id = (select id from ap) $$,
  'P0001', 'invalid_status_transition', 'a closed appointment never changes time'
);

-- The status the client sees.
select is(
  (select private.display_status(a, a.ends_at + interval '1 minute') from public.appointments a
   where a.status = 'confirmed' limit 1),
  'awaiting_close',
  'an open appointment whose end passed shows awaiting_close'
);
select is(
  (select private.display_status(a, a.starts_at - interval '1 hour') from public.appointments a
   where a.status = 'confirmed' limit 1),
  'confirmed',
  'before its end it shows its status'
);
select is(
  (select private.display_status(a, a.ends_at + interval '1 day') from public.appointments a where a.id = (select id from ap)),
  'completed',
  'a closed appointment shows its status'
);

-- ---------------------------------------------------------------------------
-- M6: the window of the attendance (Q3, US-049), with the clock fixed
-- ---------------------------------------------------------------------------
create temp table att on commit drop as
select tests.add_appointment('12500000-0000-4000-8000-000000000002',
  tests.ref('125a0000-0000-4000-8000-00000000000a', 'juliana'), tests.at(tests.agenda_day(3), '15:00')) as id;
select tests.claims_as('12500000-0000-4000-8000-000000000002');
select throws_ok(
  format('select private.confirm_attendance_at(%L, %L)', (select id from att), tests.at(tests.agenda_day(3), '15:00') - interval '25 hours'),
  'P0001', 'attendance_not_open',
  'more than 24 h before, the attendance is not open'
);
select is(
  private.confirm_attendance_at((select id from att), tests.at(tests.agenda_day(3), '15:00') - interval '23 hours') ->> 'display_status',
  'attendance_confirmed',
  'within 24 h she confirms'
);
select is(
  private.confirm_attendance_at((select id from att), tests.at(tests.agenda_day(3), '15:00') - interval '22 hours') ->> 'display_status',
  'attendance_confirmed',
  'confirming again answers the state, with no error (US-049 5)'
);
select tests.act_as_postgres();
update public.appointments set status = 'confirmed' where id = (select id from att);
select tests.claims_as('12500000-0000-4000-8000-000000000002');
select throws_ok(
  format('select private.confirm_attendance_at(%L, %L)', (select id from att), tests.at(tests.agenda_day(3), '15:01')),
  'P0001', 'invalid_appointment_status',
  'after the start it is too late'
);
select is(
  (private.appointment_json((select id from att), tests.at(tests.agenda_day(3), '15:00') - interval '2 hours') ->> 'attendance_requested')::boolean,
  true,
  'the attendance is asked within the 24 h while confirmed'
);
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- M7: the tolerance of the moment rules the no show (Q4)
-- ---------------------------------------------------------------------------
create temp table ns on commit drop as
select tests.add_appointment('12500000-0000-4000-8000-000000000002',
  tests.ref('125a0000-0000-4000-8000-00000000000a', 'juliana'), tests.at(tests.agenda_day(4), '15:00')) as id;
update public.establishment_booking_rules set late_tolerance_minutes = 60 where establishment_id = '125a0000-0000-4000-8000-00000000000a';
select tests.claims_as('12500000-0000-4000-8000-000000000001');
select throws_ok(
  format('select private.close_appointment_at(%L, %L, %L)', (select id from ns), 'no_show', tests.at(tests.agenda_day(4), '15:14')),
  'P0001', 'no_show_too_early',
  'before the frozen tolerance of 15 min, no show is refused'
);
select is(
  private.close_appointment_at((select id from ns), 'no_show', tests.at(tests.agenda_day(4), '15:16')) -> 'appointment' ->> 'status',
  'no_show',
  'after it, accepted, whatever the salon changed meanwhile'
);
select tests.act_as_postgres();

select * from finish();
rollback;
