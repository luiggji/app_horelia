-- Cancel and reschedule by the client (spec 005, US-045, US-046, FR-035 to
-- FR-039; research R7, R8): deadlines, the one late reschedule, the new time
-- taken meanwhile, attendance reset and the deadline counted from the new
-- time. Cancel works on real now(); reschedule fixes the clock with p_now.
begin;

select plan(37);

select tests.create_user('dona@remarcar.test', 'Dona Remarcar', '12400000-0000-4000-8000-000000000001');
select tests.create_client('maria@remarcar.test', 'Maria Souza', '+5543990000051', '12400000-0000-4000-8000-000000000002');
select tests.create_client('joana@remarcar.test', 'Joana Lima', '+5543990000052', '12400000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('12400000-0000-4000-8000-000000000001', '124a0000-0000-4000-8000-00000000000a');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '124a0000-0000-4000-8000-00000000000a', h.id from public.holidays h;

create temp table t (k text primary key, v text) on commit drop;
insert into t values ('a', '124a0000-0000-4000-8000-00000000000a'), ('day', tests.agenda_day(2)::text),
  ('maria', '12400000-0000-4000-8000-000000000002'), ('joana', '12400000-0000-4000-8000-000000000003');
create function pg_temp.v(p_k text) returns text language sql as $$ select v from t where k = p_k $$;
create function pg_temp.id(p_label text) returns uuid language sql as $$ select tests.ref(pg_temp.v('a')::uuid, p_label) $$;
create function pg_temp.at(p_time time, p_plus int default 0) returns timestamptz
  language sql as $$ select tests.at(pg_temp.v('day')::date + p_plus, p_time) $$;
create function pg_temp.ap(p_staff text, p_starts timestamptz) returns uuid
  language sql as $$ select tests.add_appointment(pg_temp.v('maria')::uuid, pg_temp.id(p_staff), p_starts) $$;
create function pg_temp.status(p_id uuid) returns text
  language sql as $$ select status::text from public.appointments where id = p_id $$;
grant select on t to authenticated;
grant execute on all functions in schema pg_temp to authenticated;

-- ---------------------------------------------------------------------------
-- Cancel (US-045)
-- ---------------------------------------------------------------------------
insert into t values
  ('far', pg_temp.ap('bianca', date_trunc('hour', now()) + interval '5 days')::text),
  ('near', pg_temp.ap('bianca', date_trunc('hour', now()) + interval '3 hours')::text),
  ('started', pg_temp.ap('juliana', now() - interval '10 minutes')::text),
  ('done', pg_temp.ap('juliana', date_trunc('hour', now()) + interval '6 days')::text);
update public.appointments set status = 'completed' where id = pg_temp.v('done')::uuid;

select tests.act_as(pg_temp.v('maria')::uuid);
select is(
  public.cancel_appointment(pg_temp.v('far')::uuid, 'changed_mind') ->> 'display_status',
  'cancelled_by_client',
  'within the deadline she cancels with no question'
);
select tests.act_as_postgres();
select results_eq(
  $$ select cancelled_late, cancellation_reason::text from public.appointments where id = pg_temp.v('far')::uuid $$,
  $$ values (false, 'changed_mind') $$,
  'not late, with her reason'
);
select is(
  (select count(*)::int from public.agenda_blocks where appointment_id = pg_temp.v('far')::uuid and active),
  0,
  'and the agenda is free again'
);
select tests.act_as(pg_temp.v('maria')::uuid);
select is(
  public.cancel_appointment(pg_temp.v('far')::uuid) ->> 'display_status',
  'cancelled_by_client',
  'cancelling again answers the state, with no error'
);
select throws_ok(
  format('select public.cancel_appointment(%L)', pg_temp.v('near')),
  'P0001', 'cancel_notice_passed',
  'after the deadline, without accepting, it is refused'
);
select is(
  public.cancel_appointment(pg_temp.v('near')::uuid, null, true) ->> 'display_status',
  'cancelled_by_client',
  'accepting the late cancel, it goes through, with no penalty'
);
select tests.act_as_postgres();
select is((select cancelled_late from public.appointments where id = pg_temp.v('near')::uuid), true, 'marked as late for the salon');
select tests.act_as(pg_temp.v('maria')::uuid);
select throws_ok(
  format('select public.cancel_appointment(%L, null, true)', pg_temp.v('started')),
  'P0001', 'invalid_appointment_status',
  'a started appointment cannot be cancelled'
);
select throws_ok(
  format('select public.cancel_appointment(%L, null, true)', pg_temp.v('done')),
  'P0001', 'invalid_appointment_status',
  'nor a completed one'
);
select tests.act_as(pg_temp.v('joana')::uuid);
select throws_ok(
  format('select public.cancel_appointment(%L)', pg_temp.v('started')),
  'P0002', 'not_found',
  'another client gets not_found'
);

-- ---------------------------------------------------------------------------
-- Reschedule (US-046): with the clock fixed
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
insert into t values ('r', pg_temp.ap('ana', pg_temp.at('10:00'))::text);
select tests.claims_as(pg_temp.v('maria')::uuid);
create function pg_temp.resched(p_to timestamptz, p_now timestamptz, p_late boolean default false) returns jsonb
  language sql as $$ select private.reschedule_appointment_at(pg_temp.v('r')::uuid, p_to, p_late, p_now) $$;
create function pg_temp.resched_sql(p_to timestamptz, p_now timestamptz, p_late boolean default false) returns text
  language sql as $$ select format('select private.reschedule_appointment_at(%L, %L, %L, %L)', pg_temp.v('r'), p_to, p_late, p_now) $$;

select is(
  (pg_temp.resched(pg_temp.at('14:00'), pg_temp.at('08:00', -5)) ->> 'starts_at')::timestamptz,
  pg_temp.at('14:00'),
  'within the deadline she moves to the new time (US-046 1)'
);
select is(
  (pg_temp.resched(pg_temp.at('09:00', 1), pg_temp.at('08:00', -5)) ->> 'starts_at')::timestamptz,
  pg_temp.at('09:00', 1),
  'and again, within the deadline'
);
select tests.act_as_postgres();
select results_eq(
  $$ select period from public.agenda_blocks where appointment_id = pg_temp.v('r')::uuid and active $$,
  $$ values (tstzrange(pg_temp.at('09:00', 1), pg_temp.at('09:45', 1))) $$,
  'the old blocks go back to the agenda, the new one takes it'
);
select is(
  (select count(*)::int from public.audit_log where record_id = pg_temp.v('r')::uuid and action = 'appointment.rescheduled'),
  2,
  'one record per reschedule'
);
select tests.claims_as(pg_temp.v('maria')::uuid);
select is(
  (pg_temp.resched(pg_temp.at('09:00', 1), pg_temp.at('08:00', -5)) ->> 'starts_at')::timestamptz,
  pg_temp.at('09:00', 1),
  'the same start again changes nothing'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.audit_log where record_id = pg_temp.v('r')::uuid and action = 'appointment.rescheduled'),
  2,
  'and writes nothing'
);
select is(
  (select (private.appointment_json(pg_temp.v('r')::uuid, now()) ->> 'free_cancel_until')::timestamptz),
  pg_temp.at('09:00', 1) - interval '24 hours',
  'the deadline counts from the new time, with the hours of the moment of booking (US-046 6)'
);

-- Attendance confirmed, then a reschedule: back to confirmed (US-046 5).
update public.appointments set status = 'attendance_confirmed', attendance_confirmed_at = now() where id = pg_temp.v('r')::uuid;
select tests.claims_as(pg_temp.v('maria')::uuid);
select is(
  pg_temp.resched(pg_temp.at('10:00', 1), pg_temp.at('08:00', -5)) ->> 'display_status',
  'confirmed',
  'after confirming attendance, a reschedule goes back to confirmed (US-046 5)'
);
select tests.act_as_postgres();
select is((select attendance_confirmed_at from public.appointments where id = pg_temp.v('r')::uuid), null, 'and the attendance is asked again');

-- The new time taken meanwhile (US-046 4).
select tests.add_busy(pg_temp.id('ana'), pg_temp.at('15:00', 1), pg_temp.at('16:00', 1));
select tests.claims_as(pg_temp.v('maria')::uuid);
select throws_ok(
  pg_temp.resched_sql(pg_temp.at('15:00', 1), pg_temp.at('08:00', -5)),
  'P0001', 'slot_unavailable',
  'when the new time was taken, it is refused (US-046 4)'
);
select tests.act_as_postgres();
select is((select starts_at from public.appointments where id = pg_temp.v('r')::uuid), pg_temp.at('10:00', 1), 'and she keeps the old one');

-- After the deadline: once, with the notice (US-046 2 and 3).
select tests.claims_as(pg_temp.v('maria')::uuid);
select throws_ok(
  pg_temp.resched_sql(pg_temp.at('16:00', 1), pg_temp.at('08:00', 1)),
  'P0001', 'reschedule_notice_passed',
  'after the deadline, without the notice, it is refused (US-046 2)'
);
select is(
  (pg_temp.resched(pg_temp.at('16:00', 1), pg_temp.at('08:00', 1), true) ->> 'late_reschedule_available')::boolean,
  false,
  'with the notice accepted, she moves once; "Remarcar" is no longer offered'
);
select tests.act_as_postgres();
select results_eq(
  $$ select late_reschedule_used, rescheduled_late_at is not null from public.appointments where id = pg_temp.v('r')::uuid $$,
  $$ values (true, true) $$,
  'the salon sees "remarcou fora do prazo"'
);
select tests.claims_as(pg_temp.v('maria')::uuid);
select throws_ok(
  pg_temp.resched_sql(pg_temp.at('17:00', 1), pg_temp.at('09:00', 1), true),
  'P0001', 'late_reschedule_used',
  'a second late reschedule is refused (US-046 3)'
);
select throws_ok(
  format('select private.reschedule_slots_at(%L, %L, %L)', pg_temp.v('r'), (pg_temp.v('day')::date + 1)::text, pg_temp.at('09:00', 1)),
  'P0001', 'late_reschedule_used',
  'and so are its free times'
);
select is(
  (pg_temp.resched(pg_temp.at('09:00', 2), pg_temp.at('08:00', -5)) ->> 'starts_at')::timestamptz,
  pg_temp.at('09:00', 2),
  'within the deadline of the new time, she may still move'
);

-- The free times of a reschedule ignore her own blocks.
select ok(
  (select bool_or(s::timestamptz = pg_temp.at('09:00', 2))
   from jsonb_array_elements_text(private.reschedule_slots_at(pg_temp.v('r')::uuid, pg_temp.v('day')::date + 2, pg_temp.at('08:00', -5)) -> 'slots') as s),
  'the free times of a reschedule count her own time as free'
);
select is(
  (select count(*)::int from jsonb_array_elements(
     private.reschedule_month_at(pg_temp.v('r')::uuid, extract(year from pg_temp.v('day')::date + 2)::int,
       extract(month from pg_temp.v('day')::date + 2)::int, pg_temp.at('08:00', -5)) -> 'days') as d
   where d ->> 'date' = (pg_temp.v('day')::date + 2)::text and d ->> 'level' in ('available', 'few')),
  1,
  'and the month too'
);
select tests.act_as(pg_temp.v('joana')::uuid);
select throws_ok(
  format('select public.reschedule_appointment(%L, %L)', pg_temp.v('r'), pg_temp.at('11:00', 3)),
  'P0002', 'not_found',
  'another client gets not_found'
);
select tests.act_as(pg_temp.v('maria')::uuid);
select throws_ok(
  format('select public.reschedule_appointment(%L, %L)', pg_temp.v('done'), pg_temp.at('11:00', 3)),
  'P0001', 'invalid_appointment_status',
  'a completed appointment cannot be rescheduled'
);

-- A paused service or an inactive professional: no reschedule, as no new
-- booking (FR-037), in the month, the slots and the action.
select tests.act_as_postgres();
insert into t values ('stale', pg_temp.ap('juliana', date_trunc('hour', now()) + interval '8 days')::text);
-- The month and the day of the move in the time zone of the salon, never
-- the session's: computed here, where private.local_date can be read.
insert into t values
  ('stale_year', extract(year from private.local_date(now() + interval '8 days', 'America/Sao_Paulo'))::text),
  ('stale_month', extract(month from private.local_date(now() + interval '8 days', 'America/Sao_Paulo'))::text),
  ('stale_slot_day', private.local_date(now() + interval '9 days', 'America/Sao_Paulo')::text);
update public.services set status = 'paused'
where id = (select service_id from public.appointment_items where appointment_id = pg_temp.v('stale')::uuid limit 1);
select tests.act_as(pg_temp.v('maria')::uuid);
select throws_ok(
  format('select public.get_reschedule_month(%L, %s, %s)', pg_temp.v('stale'),
    pg_temp.v('stale_year'), pg_temp.v('stale_month')),
  'P0001', 'service_unavailable', 'a paused service: no month to reschedule'
);
select throws_ok(
  format('select public.get_reschedule_slots(%L, %L)', pg_temp.v('stale'), pg_temp.v('stale_slot_day')),
  'P0001', 'service_unavailable', 'nor slots'
);
select throws_ok(
  format('select public.reschedule_appointment(%L, %L)', pg_temp.v('stale'), date_trunc('hour', now()) + interval '9 days'),
  'P0001', 'service_unavailable', 'nor the move'
);
select tests.act_as_postgres();
update public.services set status = 'active'
where id = (select service_id from public.appointment_items where appointment_id = pg_temp.v('stale')::uuid limit 1);
update public.staff_members set active = false where id = pg_temp.id('juliana');
select tests.act_as(pg_temp.v('maria')::uuid);
select throws_ok(
  format('select public.get_reschedule_month(%L, %s, %s)', pg_temp.v('stale'),
    pg_temp.v('stale_year'), pg_temp.v('stale_month')),
  'P0001', 'professional_unavailable', 'an inactive professional: no month to reschedule'
);
select throws_ok(
  format('select public.get_reschedule_slots(%L, %L)', pg_temp.v('stale'), pg_temp.v('stale_slot_day')),
  'P0001', 'professional_unavailable', 'nor slots'
);
select throws_ok(
  format('select public.reschedule_appointment(%L, %L)', pg_temp.v('stale'), date_trunc('hour', now()) + interval '9 days'),
  'P0001', 'professional_unavailable', 'nor the move'
);

select * from finish();
rollback;
