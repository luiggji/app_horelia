-- The preview of what a change touches (spec 009, M3; contracts/rpc.md,
-- section 3; research R3): each kind; the number of the preview equal to the
-- effect after the write of always (SC-005: closure and time off refused,
-- pause, unmarked services, a schedule, deactivation with what it releases);
-- only valid future times (cancelled and past out); the client named by
-- role; nothing of another salon, not even the same professional there
-- (PER-03, FR-047); blocking and refusal; invalid_change; the limit of 50
-- with the exact total; who may ask for each kind; the time of a preview on
-- the volume of a salon. FR-003, FR-012, FR-020, FR-023, FR-027, FR-030,
-- FR-049.
begin;

select plan(41);

select tests.create_user('dona@a161.test', 'Dona A', '16100000-0000-4000-8000-00000000000a');
select tests.create_user('dona@b161.test', 'Dona B', '16100000-0000-4000-8000-00000000000b');
select tests.create_user('gerente@a161.test', 'Gerente A', '16100000-0000-4000-8000-0000000000a1');
select tests.create_user('paula@a161.test', 'Paula Dois Salões', '16100000-0000-4000-8000-000000000001');
select tests.create_user('suporte@a161.test', 'Suporte', '16100000-0000-4000-8000-000000000005');
select tests.create_client('maria@a161.test', 'Maria Souza', '+5543990001610', '16100000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('16100000-0000-4000-8000-00000000000a', '161a0000-0000-4000-8000-00000000000a', 'Studio A');
select tests.create_agenda_salon('16100000-0000-4000-8000-00000000000b', '161a0000-0000-4000-8000-00000000000b', 'Espaço B');
select tests.add_member('161a0000-0000-4000-8000-00000000000a', '16100000-0000-4000-8000-0000000000a1', 'manager');
select tests.add_platform_role('16100000-0000-4000-8000-000000000005', 'support');
select tests.add_support_access('161a0000-0000-4000-8000-00000000000a', '16100000-0000-4000-8000-000000000005');
select tests.link_staff_login(tests.ref('161a0000-0000-4000-8000-00000000000a', 'bianca'), '16100000-0000-4000-8000-000000000001');
select tests.link_staff_login(tests.ref('161a0000-0000-4000-8000-00000000000b', 'bianca'), '16100000-0000-4000-8000-000000000001');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h cross join public.establishments e where e.id::text like '161a0000-%';

select set_config('test.a', '161a0000-0000-4000-8000-00000000000a', true);
select set_config('test.ana', tests.ref('161a0000-0000-4000-8000-00000000000a', 'ana')::text, true);
select set_config('test.juliana', tests.ref('161a0000-0000-4000-8000-00000000000a', 'juliana')::text, true);
select set_config('test.paula', tests.ref('161a0000-0000-4000-8000-00000000000a', 'bianca')::text, true);
select set_config('test.paula_b', tests.ref('161a0000-0000-4000-8000-00000000000b', 'bianca')::text, true);
select set_config('test.escova', tests.ref('161a0000-0000-4000-8000-00000000000a', 'escova')::text, true);
select set_config('test.manicure', tests.ref('161a0000-0000-4000-8000-00000000000a', 'manicure')::text, true);
select set_config('test.day', tests.agenda_day(2)::text, true);

create function pg_temp.at(p_time time, p_plus int default 0) returns timestamptz
  language sql as $$ select tests.at(current_setting('test.day')::date + p_plus, p_time) $$;
create function pg_temp.flagged(p_flag text) returns int language sql as $$
  select count(distinct i.appointment_id)::int
  from public.appointment_items i join public.appointments a on a.id = i.appointment_id
  where i.establishment_id = current_setting('test.a')::uuid and a.status in ('confirmed', 'attendance_confirmed')
    and i.ends_at > now() and private.appointment_flags(i, now()) ? p_flag $$;

-- Maria with Ana on D at 9h and 10h and on D+1 at 14h (escova); with Paula
-- on D at 15h (manicure). Out of every preview: a past time and a cancelled
-- one of Ana. In B, Paula has a time on D at 11h.
select tests.add_appointment('16100000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid, pg_temp.at('09:00'));
select tests.add_appointment('16100000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid, pg_temp.at('10:00'));
select tests.add_appointment('16100000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid, pg_temp.at('14:00', 1));
select tests.add_appointment('16100000-0000-4000-8000-000000000003', current_setting('test.paula')::uuid, pg_temp.at('15:00'));
select tests.add_appointment('16100000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid,
  now() - interval '2 days', now() - interval '2 days' + interval '45 minutes');
select tests.add_appointment('16100000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid, pg_temp.at('09:00', 2),
  null, null, 'cancelled_by_client');
select tests.add_appointment('16100000-0000-4000-8000-000000000003', current_setting('test.paula_b')::uuid, pg_temp.at('11:00'));
-- Paula in A: a day off on D+7 and two blocks on D+3 and D+4.
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, created_by)
values (current_setting('test.a')::uuid, current_setting('test.paula')::uuid, 'day_off',
  pg_temp.at('00:00', 7), pg_temp.at('00:00', 8), true, '16100000-0000-4000-8000-00000000000a');
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, note, created_by)
select current_setting('test.a')::uuid, current_setting('test.paula')::uuid,
  tstzrange(pg_temp.at('16:00', d), pg_temp.at('17:00', d), '[)'), 'block', 'Reunião', '16100000-0000-4000-8000-00000000000a'
from unnest(array[3, 4]) as d;

select set_config('test.d_0900', pg_temp.at('09:00')::text, true);
select set_config('test.d_1000', pg_temp.at('10:00')::text, true);
select set_config('test.d1_1400', pg_temp.at('14:00', 1)::text, true);
select set_config('test.d_1030', pg_temp.at('10:30')::text, true);
select set_config('test.d_1130', pg_temp.at('11:30')::text, true);
select set_config('test.d_1430', pg_temp.at('14:30')::text, true);
select set_config('test.d_1600', pg_temp.at('16:00')::text, true);

-- ===========================================================================
-- 1. What the preview refuses
-- ===========================================================================
select tests.act_as('16100000-0000-4000-8000-00000000000a');
select throws_ok($$ select public.preview_salon_change(current_setting('test.a')::uuid, '{"kind": "rename"}') $$,
  'invalid_change', 'an unknown kind is invalid_change');
select throws_ok($$ select public.preview_salon_change(current_setting('test.a')::uuid, '{"kind": "staff_deactivate", "staff_member_id": "x"}') $$,
  'invalid_change', 'a field out of shape is invalid_change');
select throws_ok($$ select public.preview_salon_change(current_setting('test.a')::uuid, '{"kind": "closure", "starts_on": "2027-01-10", "ends_on": "2027-01-01"}') $$,
  'invalid_change', 'a closure that ends before it starts is invalid_change');
select throws_ok($$ select public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'staff_deactivate', 'staff_member_id', current_setting('test.paula_b'))) $$,
  'P0002', 'not_found', 'a record of another salon is not_found');

-- ===========================================================================
-- 2. Each kind
-- ===========================================================================
select is(
  public.preview_salon_change(current_setting('test.a')::uuid,
    jsonb_build_object('kind', 'service_update', 'service_id', current_setting('test.escova'), 'price_cents', 9000)),
  '{"kind": "service_update", "blocking": false, "refusal": null, "appointments_count": 3}'::jsonb,
  'a new price answers only how many times keep what they booked: the past and the cancelled out'
);
select set_config('test.r', public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'service_pause', 'service_id', current_setting('test.escova')))::text, true);
select is((current_setting('test.r')::jsonb ->> 'appointments_count')::int, 3, 'the pause lists the three times of the escova');
select is(
  (select jsonb_agg(x -> 'starts_at') from jsonb_array_elements(current_setting('test.r')::jsonb -> 'appointments') as x),
  jsonb_build_array(current_setting('test.d_0900')::timestamptz, current_setting('test.d_1000')::timestamptz, current_setting('test.d1_1400')::timestamptz),
  'ordered by the start'
);
select is(current_setting('test.r')::jsonb -> 'appointments' -> 0 ->> 'client_label', 'Maria Souza',
  'the owner reads the name of the client');
select is(current_setting('test.r')::jsonb -> 'appointments' -> 0 -> 'services', '["Escova"]'::jsonb,
  'each time carries its services');

select set_config('test.deactivate', public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'staff_deactivate', 'staff_member_id', current_setting('test.paula')))::text, true);
select is((current_setting('test.deactivate')::jsonb ->> 'appointments_count')::int, 1,
  'deactivating Paula in A lists her time in A, never the one in B');
select is(
  (select array[(r -> 'released' ->> 'time_off')::int, (r -> 'released' ->> 'blocks')::int, jsonb_array_length(r -> 'released' -> 'items')]
   from (select current_setting('test.deactivate')::jsonb as r) as x),
  array[1, 2, 3], 'and the time off and blocks it releases'
);
select is(current_setting('test.deactivate')::jsonb -> 'services_without_staff' -> 0 ->> 'name', 'Manicure',
  'and the service nobody else does');

select set_config('test.hours', public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'business_hours', 'week',
    (select jsonb_agg(jsonb_build_object('weekday', d, 'starts_at', '09:00', 'ends_at', '12:00')) from generate_series(1, 6) as d)))::text, true);
select is(jsonb_array_length(current_setting('test.hours')::jsonb -> 'schedules'), 3,
  'mornings only: the three schedules are cut');
select is(current_setting('test.hours')::jsonb -> 'schedules' -> 0 -> 'after' -> 0,
  '{"weekday": 1, "starts_at": "09:00", "ends_at": "12:00"}'::jsonb, 'with the cut range after');
select is((current_setting('test.hours')::jsonb ->> 'appointments_count')::int, 2,
  'and the afternoon times that fall outside the cut schedules');

select set_config('test.schedule', public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'work_schedule', 'staff_member_id', current_setting('test.ana'), 'week',
    (select jsonb_agg(jsonb_build_object('weekday', d, 'starts_at', '09:00', 'ends_at', '12:00')) from generate_series(1, 6) as d)))::text, true);
select is(
  (select array[(r ->> 'appointments_count')::int, jsonb_array_length(r -> 'schedules' -> 0 -> 'before')]
   from (select current_setting('test.schedule')::jsonb as r) as x),
  array[1, 12], 'a morning schedule for Ana: one time falls outside; the schedule before comes'
);
select is(
  public.preview_salon_change(current_setting('test.a')::uuid,
    jsonb_build_object('kind', 'work_schedule', 'staff_member_id', current_setting('test.ana'), 'week',
      '[{"weekday": 1, "starts_at": "08:00", "ends_at": "12:00"}]'::jsonb)) ->> 'refusal',
  'work_schedule_outside_business_hours', 'a schedule outside the salon carries the refusal the write gives'
);
select throws_ok($$ select public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'work_schedule', 'staff_member_id', current_setting('test.ana'), 'week',
    '[{"weekday": 9, "starts_at": "08:00", "ends_at": "12:00"}]'::jsonb)) $$,
  'invalid_change', 'a week out of shape is invalid_change');

select set_config('test.closure', public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'closure', 'starts_on', current_setting('test.day'), 'ends_on', current_setting('test.day')))::text, true);
select is(
  (select array[(r ->> 'blocking')::boolean::text, r ->> 'appointments_count'] from (select current_setting('test.closure')::jsonb as r) as x),
  array['true', '3'], 'a closure over times is blocking, with the times of the day'
);
select is(
  (select array[(r ->> 'blocking'), r ->> 'appointments_count']
   from (select public.preview_salon_change(current_setting('test.a')::uuid, jsonb_build_object('kind', 'holiday_close',
      'holiday_id', (select h.id from public.holidays h where h.holiday_date > current_setting('test.day')::date + 30 order by h.holiday_date limit 1))) as r) as x),
  array['false', '0'], 'closing a holiday with no time on it is not blocking'
);

select set_config('test.services', public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'staff_services', 'staff_member_id', current_setting('test.ana'), 'service_ids', '[]'::jsonb))::text, true);
select is(
  (select array[(r ->> 'appointments_count')::int, jsonb_array_length(r -> 'services_without_staff')]
   from (select current_setting('test.services')::jsonb as r) as x),
  array[3, 0], 'unmarking the escova of Ana lists her three times; Juliana still does it'
);

-- Time off asked by Paula herself: over her time in B it is blocking, with
-- no time listed (nothing of B comes); over her time in A she reads
-- "Cliente".
select tests.act_as('16100000-0000-4000-8000-000000000001');
select set_config('test.time_off_b', public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'time_off', 'staff_member_id', current_setting('test.paula'),
    'starts_at', current_setting('test.d_1030'), 'ends_at', current_setting('test.d_1130')))::text, true);
select is(
  (select array[r ->> 'blocking', r ->> 'appointments_count', (r -> 'appointments')::text]
   from (select current_setting('test.time_off_b')::jsonb as r) as x),
  array['true', '0', '[]'], 'a time off over her time in B is blocking and lists nothing of B'
);
select set_config('test.time_off_a', public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'time_off', 'staff_member_id', current_setting('test.paula'),
    'starts_at', current_setting('test.d_1430'), 'ends_at', current_setting('test.d_1600')))::text, true);
select is(
  (select array[r ->> 'blocking', r ->> 'appointments_count', r -> 'appointments' -> 0 ->> 'client_label']
   from (select current_setting('test.time_off_a')::jsonb as r) as x),
  array['true', '1', 'Cliente'], 'over her time in A it lists it, and the professional reads "Cliente"'
);
select throws_ok($$ select public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'time_off', 'staff_member_id', current_setting('test.ana'),
    'starts_at', current_setting('test.d_1430'), 'ends_at', current_setting('test.d_1600'))) $$,
  '42501', 'forbidden', 'the professional cannot preview the time off of a colleague');
select throws_ok($$ select public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'staff_deactivate', 'staff_member_id', current_setting('test.paula'))) $$,
  '42501', 'forbidden', 'the professional cannot preview a deactivation');

-- ===========================================================================
-- 3. Who may ask
-- ===========================================================================
select tests.act_as('16100000-0000-4000-8000-0000000000a1');
select is(
  public.preview_salon_change(current_setting('test.a')::uuid,
    jsonb_build_object('kind', 'time_off', 'staff_member_id', current_setting('test.ana'),
      'starts_at', current_setting('test.d_1430'), 'ends_at', current_setting('test.d_1600'))) ->> 'blocking',
  'false', 'the manager previews a time off of the team'
);
select throws_ok($$ select public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'service_pause', 'service_id', current_setting('test.escova'))) $$,
  '42501', 'forbidden', 'the manager cannot preview a pause');
select tests.act_as('16100000-0000-4000-8000-000000000005');
select throws_ok($$ select public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'time_off', 'staff_member_id', current_setting('test.ana'),
    'starts_at', current_setting('test.d_1430'), 'ends_at', current_setting('test.d_1600'))) $$,
  '42501', 'forbidden', 'support previews nothing');
select tests.act_as('16100000-0000-4000-8000-00000000000b');
select throws_ok($$ select public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'service_pause', 'service_id', current_setting('test.escova'))) $$,
  'P0002', 'not_found', 'the owner of another salon gets not_found');
select tests.act_as_postgres();
select ok(not has_function_privilege('anon', 'public.preview_salon_change(uuid, jsonb)', 'execute'),
  'a visitor cannot preview');

-- ===========================================================================
-- 4. The limit of 50, with the exact total, and the time of a preview
-- ===========================================================================
select tests.add_appointment('16100000-0000-4000-8000-000000000003', current_setting('test.juliana')::uuid,
  pg_temp.at('09:00', 14 + n / 8) + make_interval(hours => n % 8))
from generate_series(0, 51) as n;
select tests.act_as('16100000-0000-4000-8000-00000000000a');
select set_config('test.clock', clock_timestamp()::text, true);
select set_config('test.r', public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'staff_deactivate', 'staff_member_id', current_setting('test.juliana')))::text, true);
select ok(clock_timestamp() - current_setting('test.clock')::timestamptz < interval '2 seconds',
  'a preview over 52 times answers well under the goal of the plan');
select is(
  (select array[(r ->> 'appointments_count')::int, jsonb_array_length(r -> 'appointments')] from (select current_setting('test.r')::jsonb as r) as x),
  array[52, 50], 'the list stops at 50 and the total stays exact'
);

-- ===========================================================================
-- 5. The number of the preview is the effect of the write (SC-005)
-- ===========================================================================
-- Closure refused with the same times.
set constraints all immediate;
select is(
  jsonb_array_length(tests.error_detail($$ select public.add_establishment_closure(current_setting('test.a')::uuid,
    current_setting('test.day')::date, current_setting('test.day')::date) $$)::jsonb),
  (current_setting('test.closure')::jsonb ->> 'appointments_count')::int,
  'the closure is refused over the same number of times the preview listed'
);
-- Time off refused, as the preview said it would be.
select tests.act_as('16100000-0000-4000-8000-000000000001');
select is(
  tests.error_message($$ select public.create_time_off(current_setting('test.paula')::uuid, 'other',
    current_setting('test.d_1030')::timestamptz, current_setting('test.d_1130')::timestamptz) $$),
  'agenda_conflict', 'the blocking time off is refused (agenda_conflict)'
);
-- The schedule of Ana: as many times fall outside as the preview said.
select tests.act_as('16100000-0000-4000-8000-00000000000a');
select public.set_work_schedule(current_setting('test.ana')::uuid,
  (select jsonb_agg(jsonb_build_object('weekday', d, 'starts_at', '09:00', 'ends_at', '12:00')) from generate_series(1, 6) as d));
select tests.act_as_postgres();
select is(
  (select count(distinct i.appointment_id)::int from public.appointment_items i
   where i.staff_member_id = current_setting('test.ana')::uuid and i.ends_at > now()
     and private.appointment_flags(i, now()) ? 'outside_schedule'), (current_setting('test.schedule')::jsonb ->> 'appointments_count')::int,
  'after the schedule, the times outside it are the ones of the preview');
-- The services of Ana: as many times get the new mark.
select tests.act_as('16100000-0000-4000-8000-00000000000a');
select public.set_staff_services(current_setting('test.ana')::uuid, '{}');
select tests.act_as_postgres();
select is(pg_temp.flagged('staff_service_removed'), (current_setting('test.services')::jsonb ->> 'appointments_count')::int,
  'after unmarking, the times with staff_service_removed are the ones of the preview');
-- The pause of the escova (Juliana's 52 times count now too).
select tests.act_as('16100000-0000-4000-8000-00000000000a');
select set_config('test.pause', public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'service_pause', 'service_id', current_setting('test.escova')))::text, true);
select public.set_service_status(current_setting('test.escova')::uuid, 'paused');
select tests.act_as_postgres();
select is(pg_temp.flagged('service_unavailable'), (current_setting('test.pause')::jsonb ->> 'appointments_count')::int,
  'after the pause, the times of the unavailable service are the ones of the preview');
-- The deactivation of Paula: her times get the mark, and the release is the
-- one of the preview.
select tests.act_as('16100000-0000-4000-8000-00000000000a');
select public.set_staff_member_active(current_setting('test.paula')::uuid, false);
select tests.act_as_postgres();
select is(
  (select count(distinct i.appointment_id)::int from public.appointment_items i
   where i.staff_member_id = current_setting('test.paula')::uuid and i.ends_at > now()
     and private.appointment_flags(i, now()) ? 'staff_inactive'),
  (current_setting('test.deactivate')::jsonb ->> 'appointments_count')::int,
  'after the deactivation, her marked times are the ones of the preview'
);
select is(
  (select new_data from public.audit_log where action = 'agenda.released' and record_id = current_setting('test.paula')::uuid),
  jsonb_build_object('time_off', (current_setting('test.deactivate')::jsonb -> 'released' ->> 'time_off')::int,
                     'blocks', (current_setting('test.deactivate')::jsonb -> 'released' ->> 'blocks')::int),
  'and what was released is what the preview said'
);

-- 6. The size of a change (security review, M2).
select tests.act_as('16100000-0000-4000-8000-00000000000a');
select is(
  tests.error_message(format('select public.preview_salon_change(%L, %L)', current_setting('test.a'),
    jsonb_build_object('kind', 'staff_services', 'staff_member_id', current_setting('test.juliana'),
      'service_ids', (select jsonb_agg(gen_random_uuid()) from generate_series(1, 201))))),
  'invalid_change', 'a list of more than 200 ids in a change is invalid_change'
);
select is(
  tests.error_message(format('select public.preview_salon_change(%L, %L)', current_setting('test.a'),
    jsonb_build_object('kind', 'time_off', 'staff_member_id', current_setting('test.juliana'),
      'starts_at', current_setting('test.d_1430'), 'ends_at', current_setting('test.d_1600'), 'all_day', 'xx'))),
  'invalid_change', 'an all_day that is not a boolean is invalid_change, never a raw error (review, N1)'
);

select * from finish();
rollback;
