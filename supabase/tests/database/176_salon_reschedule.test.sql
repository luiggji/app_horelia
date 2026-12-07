-- Rescheduling by the salon (spec 008, M6; US-083; research R10; FR-011 to
-- FR-014): day, time and professional; the services never change; both or
-- nothing; back to confirmed; the reminder made again; the late reschedule
-- of the client untouched; the professional only with hers and to herself;
-- started, closed and cancelled refused with the status; the rules of the
-- fit-in with a local day; an inactive professional replaced; one history
-- record per rescheduling (SC-007); the free times of the rescheduling.
begin;

select plan(26);

select tests.create_user('dona@remarcar.test', 'Dona Remarcar', '17600000-0000-4000-8000-000000000001');
select tests.create_user('ana@remarcar.test', 'Ana Paula', '17600000-0000-4000-8000-000000000002');
select tests.create_client('livia@remarcar.test', 'Lívia Santos', '+5543999990000', '17600000-0000-4000-8000-000000000003');
select tests.create_user('dona2@remarcar.test', 'Dona Outra', '17600000-0000-4000-8000-000000000004');
select tests.create_agenda_salon('17600000-0000-4000-8000-000000000001', '176a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('17600000-0000-4000-8000-000000000004', '176b0000-0000-4000-8000-00000000000b', 'Espaço Outro');
select tests.link_staff_login(tests.ref('176a0000-0000-4000-8000-00000000000a', 'ana'), '17600000-0000-4000-8000-000000000002');

create temp table v (k text primary key, id uuid);
grant all on v to public;
insert into v values
  ('salon', '176a0000-0000-4000-8000-00000000000a'),
  ('owner', '17600000-0000-4000-8000-000000000001'),
  ('other_owner', '17600000-0000-4000-8000-000000000004'),
  ('ana_login', '17600000-0000-4000-8000-000000000002'),
  ('livia', '17600000-0000-4000-8000-000000000003'),
  ('ana', tests.ref('176a0000-0000-4000-8000-00000000000a', 'ana')),
  ('juliana', tests.ref('176a0000-0000-4000-8000-00000000000a', 'juliana')),
  ('bianca', tests.ref('176a0000-0000-4000-8000-00000000000a', 'bianca')),
  ('escova', tests.ref('176a0000-0000-4000-8000-00000000000a', 'escova')),
  ('manicure', tests.ref('176a0000-0000-4000-8000-00000000000a', 'manicure'));
insert into v values ('cida', tests.add_salon_client('176a0000-0000-4000-8000-00000000000a', 'Dona Cida', '+5543998765432'));
insert into public.clients (establishment_id, profile_id) values ('176a0000-0000-4000-8000-00000000000a', '17600000-0000-4000-8000-000000000003');
insert into v select 'livia_record', c.id from public.clients c
  where c.establishment_id = '176a0000-0000-4000-8000-00000000000a' and c.profile_id = '17600000-0000-4000-8000-000000000003';
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
create function pg_temp.now() returns timestamptz language sql stable as $$ select tests.at(tests.agenda_day(2) - 2, '08:00') $$;
grant execute on function pg_temp.now() to public;
create function pg_temp.d(p_weeks int) returns date language sql stable as $$ select tests.agenda_day(p_weeks) $$;
grant execute on function pg_temp.d(int) to public;
create function pg_temp.item(p_appointment uuid, p_position int default 1) returns uuid language sql stable as $$
  select i.id from public.appointment_items i where i.appointment_id = p_appointment and i.position = p_position $$;
grant execute on function pg_temp.item(uuid, int) to public;
create function pg_temp.move(p_appointment uuid, p_staff text) returns jsonb language sql stable as $$
  select jsonb_build_array(jsonb_build_object('item_id', pg_temp.item(p_appointment), 'staff_member_id', pg_temp.v(p_staff))) $$;
grant execute on function pg_temp.move(uuid, text) to public;

-- Lívia: an escova with Ana (booked by the salon, with the app reminder); Dona
-- Cida: a manicure with Bianca.
select tests.claims_as(pg_temp.v('owner'));
insert into v select 'appt', (private.salon_book_at(pg_temp.v('salon'), pg_temp.v('livia_record'),
  jsonb_build_array(jsonb_build_object('service_id', pg_temp.v('escova'), 'staff_member_id', pg_temp.v('ana'))),
  tests.at(pg_temp.d(2), '10:00'), null, null, false, false, gen_random_uuid(), null, pg_temp.now()) -> 'appointment' ->> 'id')::uuid;
insert into v select 'cida_appt', (private.salon_book_at(pg_temp.v('salon'), pg_temp.v('cida'),
  jsonb_build_array(jsonb_build_object('service_id', pg_temp.v('manicure'), 'staff_member_id', pg_temp.v('bianca'))),
  tests.at(pg_temp.d(2), '15:00'), null, null, false, false, gen_random_uuid(), null, pg_temp.now()) -> 'appointment' ->> 'id')::uuid;
select tests.act_as_postgres();
update public.appointments set status = 'attendance_confirmed', attendance_confirmed_at = now(), late_reschedule_used = true
where id = pg_temp.v('appt');

-- ---------------------------------------------------------------------------
-- Day, time and professional, all at once
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('owner'));
create temp table moved on commit drop as
select private.salon_reschedule_at(pg_temp.v('appt'), pg_temp.move(pg_temp.v('appt'), 'juliana'), tests.at(pg_temp.d(3), '11:00'),
  null, null, false, pg_temp.now()) as r;
grant select on moved to public;
select results_eq(
  $$ select (r -> 'appointment' ->> 'starts_at')::timestamptz, r -> 'appointment' ->> 'status', r -> 'items' -> 0 ->> 'staff_display_name',
            r -> 'items' -> 0 ->> 'service_name', (r -> 'appointment' ->> 'fit_in')::boolean from moved $$,
  $$ values (tests.at(pg_temp.d(3), '11:00'), 'confirmed', 'Juliana', 'Escova', false) $$,
  'another day, time and professional, back to confirmed (FR-014); the service stays'
);
select results_eq(
  $$ select a.late_reschedule_used, a.attendance_confirmed_at is null, a.total_cents, a.source::text from public.appointments a where a.id = pg_temp.v('appt') $$,
  $$ values (true, true, 8000::bigint, 'establishment') $$,
  'the late reschedule of the client is untouched, the price too'
);
select results_eq(
  $$ select b.staff_member_id, lower(b.period) from public.agenda_blocks b where b.appointment_id = pg_temp.v('appt') and b.active $$,
  $$ values (pg_temp.v('juliana'), tests.at(pg_temp.d(3), '11:00')) $$,
  'the blocks moved with it'
);
select ok(
  exists (select 1 from public.notifications n where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_reminder'
    and n.status = 'scheduled' and n.deliver_at < tests.at(pg_temp.d(3), '11:00') and n.deliver_at > tests.at(pg_temp.d(3), '11:00') - interval '25 hours'),
  'the reminder was made again for the new time'
);
select results_eq(
  $$ select l.action, l.actor_capacity, l.old_data -> 'staff', l.new_data -> 'staff' from public.audit_log l
     where l.table_name = 'appointments' and l.record_id = pg_temp.v('appt') and l.action <> 'appointment.created'
       and l.action <> 'appointment.status_changed' or (l.record_id = pg_temp.v('appt') and l.actor_capacity = 'owner'
       and l.action = 'appointment.status_changed') $$,
  $$ values ('appointment.rescheduled_by_establishment', 'owner', '[{"position": 1, "display_name": "Ana Paula"}]'::jsonb,
             '[{"position": 1, "display_name": "Juliana"}]'::jsonb) $$,
  'one history record, with the professionals before and after, and no record of the trigger (SC-007)'
);
select results_eq(
  $$ select h ->> 'action', h -> 'from_staff' -> 0 ->> 'display_name', h -> 'to_staff' -> 0 ->> 'display_name'
     from moved, jsonb_array_elements(r -> 'history') as h where h ->> 'action' = 'appointment.rescheduled_by_establishment' $$,
  $$ values ('appointment.rescheduled_by_establishment', 'Ana Paula', 'Juliana') $$,
  'the history of the detail shows who attended before and after'
);
select is(
  (private.salon_reschedule_at(pg_temp.v('appt'), pg_temp.move(pg_temp.v('appt'), 'juliana'), tests.at(pg_temp.d(3), '11:00'),
     null, null, false, pg_temp.now()) -> 'appointment' ->> 'starts_at')::timestamptz,
  tests.at(pg_temp.d(3), '11:00'),
  'the same destination again changes nothing'
);
select is(
  (select count(*)::int from public.audit_log l where l.record_id = pg_temp.v('appt') and l.action = 'appointment.rescheduled_by_establishment'),
  1,
  'and writes no other record'
);

-- Only the professional, at the same time: the reminder takes the new name.
select lives_ok(
  $$ select private.salon_reschedule_at(pg_temp.v('appt'), pg_temp.move(pg_temp.v('appt'), 'ana'), tests.at(pg_temp.d(3), '11:00'),
       null, null, false, pg_temp.now()) $$,
  'only the professional changes, at the same time'
);
select is(
  (select n.payload::text like '%Ana Paula%' from public.notifications n where n.appointment_id = pg_temp.v('appt')
     and n.kind = 'appointment_reminder' and n.status = 'scheduled'),
  true,
  'the reminder is made again with the new professional'
);

-- ---------------------------------------------------------------------------
-- Both or nothing
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.add_busy(pg_temp.v('ana'), tests.at(pg_temp.d(4), '15:00'), tests.at(pg_temp.d(4), '16:00'));
select tests.claims_as(pg_temp.v('owner'));
select is(
  tests.error_message(format('select private.salon_reschedule_at(%L, null, null, %L, %L, true, %L)',
    pg_temp.v('appt'), pg_temp.d(4), '15:30', pg_temp.now())),
  'agenda_conflict',
  'a fit-in onto a busy moment is refused'
);
select results_eq(
  $$ select a.starts_at, (select b.staff_member_id from public.agenda_blocks b where b.appointment_id = a.id and b.active)
     from public.appointments a where a.id = pg_temp.v('appt') $$,
  $$ values (tests.at(pg_temp.d(3), '11:00'), pg_temp.v('ana')) $$,
  'and the old time stays as it was'
);
select results_eq(
  $$ select tests.error_message(format('select private.salon_reschedule_at(%L, %L::jsonb, null, %L, %L, %L, %L)',
       pg_temp.v('appt'), pg_temp.move(pg_temp.v('appt'), m), pg_temp.d(4), t, c, pg_temp.now()))
     from (values ('ana', '07:00', false), ('ana', '07:00', true), ('bianca', '10:00', true)) as x (m, t, c) $$,
  $$ values ('outside_hours'), (null::text), ('professional_unavailable') $$,
  'with a local day the rules of the fit-in hold; a professional who does not do the service is refused'
);
select is(
  (select a.fit_in from public.appointments a where a.id = pg_temp.v('appt')),
  true,
  'moved out of the public rules, it is marked a fit-in'
);

-- ---------------------------------------------------------------------------
-- Refusals
-- ---------------------------------------------------------------------------
select results_eq(
  $$ select tests.error_message(format('select private.salon_reschedule_at(%L, %L::jsonb, %L, %L, %L, false, %L)',
       pg_temp.v('appt'), m, s, d, t, pg_temp.now()))
     from (values (null::jsonb, tests.at(pg_temp.d(5), '10:00'), pg_temp.d(5), '10:00'::time),
                  (null::jsonb, null::timestamptz, null::date, null::time),
                  (pg_temp.move(pg_temp.v('cida_appt'), 'juliana'), tests.at(pg_temp.d(5), '10:00'), null, null),
                  ('{"x": 1}'::jsonb, tests.at(pg_temp.d(5), '10:00'), null, null),
                  (null::jsonb, tests.at(pg_temp.d(5), '10:10'), null, null)) as x (m, s, d, t) $$,
  $$ values ('invalid_request'), ('invalid_request'), ('invalid_request'), ('invalid_request'), ('slot_unavailable') $$,
  'two starts, none, a service of another appointment, moves out of shape, and a time that is not free are refused'
);
select results_eq(
  $$ select tests.error_message(q), tests.error_detail(q)
     from (select format('select private.salon_reschedule_at(%L, null, %L, null, null, false, %L)',
             pg_temp.v('cida_appt'), tests.at(pg_temp.d(5), '10:00'), tests.at(pg_temp.d(2), '15:10')) as q) as x $$,
  $$ values ('invalid_appointment_status', 'confirmed') $$,
  'what already started is refused, with its status'
);
select tests.act_as_postgres();
update public.appointments set status = 'cancelled_by_client', cancelled_at = now() where id = pg_temp.v('cida_appt');
select tests.claims_as(pg_temp.v('owner'));
select results_eq(
  $$ select tests.error_message(q), tests.error_detail(q)
     from (select format('select private.salon_reschedule_at(%L, null, %L, null, null, false, %L)',
             pg_temp.v('cida_appt'), tests.at(pg_temp.d(5), '10:00'), pg_temp.now()) as q) as x $$,
  $$ values ('invalid_appointment_status', 'cancelled_by_client') $$,
  'a cancelled time is refused, with its status'
);
select tests.claims_as(pg_temp.v('other_owner'));
select is(
  tests.error_message(format('select private.salon_reschedule_at(%L, null, %L, null, null, false, %L)',
    pg_temp.v('appt'), tests.at(pg_temp.d(5), '10:00'), pg_temp.now())),
  'not_found',
  'the owner of another salon does not reach it'
);

-- The professional: only hers, only to herself.
select tests.claims_as(pg_temp.v('ana_login'));
select lives_ok(
  format('select private.salon_reschedule_at(%L, null, %L, null, null, false, %L)', pg_temp.v('appt'), tests.at(pg_temp.d(5), '10:00'), pg_temp.now()),
  'the professional moves her own time'
);
select is(
  tests.error_message(format('select private.salon_reschedule_at(%L, %L::jsonb, %L, null, null, false, %L)',
    pg_temp.v('appt'), pg_temp.move(pg_temp.v('appt'), 'juliana'), tests.at(pg_temp.d(5), '11:00'), pg_temp.now())),
  'forbidden',
  'but never to another professional'
);
select tests.claims_as(pg_temp.v('owner'));
insert into v select 'bianca_appt', (private.salon_book_at(pg_temp.v('salon'), pg_temp.v('cida'),
  jsonb_build_array(jsonb_build_object('service_id', pg_temp.v('manicure'), 'staff_member_id', pg_temp.v('bianca'))),
  tests.at(pg_temp.d(6), '15:00'), null, null, false, false, gen_random_uuid(), null, pg_temp.now()) -> 'appointment' ->> 'id')::uuid;
select tests.claims_as(pg_temp.v('ana_login'));
select is(
  tests.error_message(format('select private.salon_reschedule_at(%L, null, %L, null, null, false, %L)',
    pg_temp.v('bianca_appt'), tests.at(pg_temp.d(6), '16:00'), pg_temp.now())),
  'forbidden',
  'nor a time of another professional'
);

-- An inactive professional: her time is moved to another who does the
-- service (US-083, scenario 8).
select tests.act_as_postgres();
update public.staff_members set active = false where id = pg_temp.v('ana');
select tests.claims_as(pg_temp.v('owner'));
select is(
  private.salon_reschedule_at(pg_temp.v('appt'), pg_temp.move(pg_temp.v('appt'), 'juliana'), tests.at(pg_temp.d(5), '10:00'),
    null, null, false, pg_temp.now()) -> 'items' -> 0 ->> 'staff_display_name',
  'Juliana',
  'the time of an inactive professional goes to another who does the service'
);

-- ---------------------------------------------------------------------------
-- The free times of the rescheduling
-- ---------------------------------------------------------------------------
select ok(
  private.salon_reschedule_slots_at(pg_temp.v('appt'), pg_temp.d(5), null, pg_temp.now()) -> 'slots' ? (to_jsonb(tests.at(pg_temp.d(5), '10:00')) #>> '{}'),
  'the free times of the day ignore the appointment itself'
);
select results_eq(
  $$ select r ->> 'timezone', jsonb_typeof(r -> 'slots'), r ->> 'date'
     from (select private.salon_reschedule_slots_at(pg_temp.v('appt'), pg_temp.d(5), pg_temp.move(pg_temp.v('appt'), 'juliana'), pg_temp.now()) as r) as x $$,
  $$ values ('America/Sao_Paulo', 'array', pg_temp.d(5)::text) $$,
  'the same shape as the free times of the client'
);
select is(
  jsonb_typeof(private.salon_reschedule_month_at(pg_temp.v('appt'), extract(year from pg_temp.d(5))::int, extract(month from pg_temp.d(5))::int,
    null, pg_temp.now()) -> 'days'),
  'array',
  'and the month too'
);
select is(
  (private.salon_appointment_at(pg_temp.v('appt'), pg_temp.now()) -> 'actions' ->> 'can_reschedule')::boolean,
  true,
  'the detail allows the rescheduling'
);
select tests.act_as_postgres();

select * from finish();
rollback;
