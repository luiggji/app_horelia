-- Booking by the salon (spec 008, M5; US-080, US-081; FR-001 to FR-006,
-- FR-013, FR-036): each role, the free times of the app (FR-002), "sem
-- preferência", no limit per client when the salon books (and answer P1A:
-- it counts in the limit of the app), answer P2A, the same request again,
-- the internal note out of the client and of the notices, a salon not
-- approved, an inactive professional, a service off the air, a record
-- erased or merged, the actions of spec 005 on what the salon booked, and one
-- history record per booking (SC-007).
begin;

select plan(31);

select tests.create_user('dona@marcar.test', 'Dona Marcar', '17400000-0000-4000-8000-000000000001');
select tests.create_user('carla@marcar.test', 'Carla Recepção', '17400000-0000-4000-8000-000000000002');
select tests.create_user('bianca@marcar.test', 'Bianca Unhas', '17400000-0000-4000-8000-000000000003');
select tests.create_client('livia@marcar.test', 'Lívia Santos', '+5543999990000', '17400000-0000-4000-8000-000000000004');
select tests.create_user('dona2@marcar.test', 'Dona Outra', '17400000-0000-4000-8000-000000000005');
select tests.create_agenda_salon('17400000-0000-4000-8000-000000000001', '174a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('17400000-0000-4000-8000-000000000005', '174b0000-0000-4000-8000-00000000000b', 'Espaço Outro');
select tests.add_member('174a0000-0000-4000-8000-00000000000a', '17400000-0000-4000-8000-000000000002', 'manager');
select tests.link_staff_login(tests.ref('174a0000-0000-4000-8000-00000000000a', 'bianca'), '17400000-0000-4000-8000-000000000003');

create temp table v (k text primary key, id uuid);
grant all on v to public;
insert into v values
  ('salon', '174a0000-0000-4000-8000-00000000000a'),
  ('other', '174b0000-0000-4000-8000-00000000000b'),
  ('owner', '17400000-0000-4000-8000-000000000001'),
  ('manager', '17400000-0000-4000-8000-000000000002'),
  ('bianca_login', '17400000-0000-4000-8000-000000000003'),
  ('livia', '17400000-0000-4000-8000-000000000004'),
  ('ana', tests.ref('174a0000-0000-4000-8000-00000000000a', 'ana')),
  ('juliana', tests.ref('174a0000-0000-4000-8000-00000000000a', 'juliana')),
  ('bianca', tests.ref('174a0000-0000-4000-8000-00000000000a', 'bianca')),
  ('escova', tests.ref('174a0000-0000-4000-8000-00000000000a', 'escova')),
  ('manicure', tests.ref('174a0000-0000-4000-8000-00000000000a', 'manicure')),
  ('r1', gen_random_uuid());
insert into v values ('cida', tests.add_salon_client('174a0000-0000-4000-8000-00000000000a', 'Dona Cida', '+5543998765432'));
insert into public.clients (establishment_id, profile_id) values ('174a0000-0000-4000-8000-00000000000a', '17400000-0000-4000-8000-000000000004');
insert into v select 'livia_record', c.id from public.clients c
  where c.establishment_id = '174a0000-0000-4000-8000-00000000000a' and c.profile_id = '17400000-0000-4000-8000-000000000004';
insert into v values ('foreign', tests.add_salon_client('174b0000-0000-4000-8000-00000000000b', 'Dona Cida', '+5543998765432'));
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;

-- The lines and the clock: a Wednesday two weeks ahead, the clock at 8h of
-- the Monday before.
create function pg_temp.line(p_service text, p_staff text) returns jsonb language sql stable as $$
  select jsonb_build_array(jsonb_strip_nulls(jsonb_build_object('service_id', pg_temp.v(p_service), 'staff_member_id', pg_temp.v(p_staff)))) $$;
grant execute on function pg_temp.line(text, text) to public;
create function pg_temp.now() returns timestamptz language sql stable as $$ select tests.at(tests.agenda_day(2) - 2, '08:00') $$;
grant execute on function pg_temp.now() to public;
create function pg_temp.at(p_time time, p_plus int default 0) returns timestamptz language sql stable as $$
  select tests.at(tests.agenda_day(2) + p_plus, p_time) $$;
grant execute on function pg_temp.at(time, int) to public;
create function pg_temp.book(p_client text, p_lines jsonb, p_at timestamptz, p_request uuid default gen_random_uuid(), p_note text default null)
returns jsonb language sql as $$
  select private.salon_book_at(pg_temp.v('salon'), pg_temp.v(p_client), p_lines, p_at, null, null, false, false, p_request, p_note, pg_temp.now()) $$;
grant execute on function pg_temp.book(text, jsonb, timestamptz, uuid, text) to public;
create temp table booked (k text primary key, r jsonb);
grant all on booked to public;

-- ---------------------------------------------------------------------------
-- Each role
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('owner'));
insert into booked values ('cida', pg_temp.book('cida', pg_temp.line('manicure', 'bianca'), pg_temp.at('10:00'), pg_temp.v('r1'), '  prefere esmalte claro '));
select results_eq(
  $$ select r -> 'appointment' -> 'client' ->> 'name', r -> 'appointment' ->> 'source', (r -> 'appointment' ->> 'fit_in')::boolean,
            r -> 'appointment' ->> 'booked_by_name', r -> 'appointment' ->> 'staff_note', r -> 'history' -> 0 ->> 'action',
            r -> 'history' -> 0 ->> 'actor_role'
     from booked where k = 'cida' $$,
  $$ values ('Dona Cida', 'establishment', false, 'Dona Marcar', 'prefere esmalte claro', 'appointment.booked_by_establishment', 'owner') $$,
  'the owner books a record without an account: the detail of the salon, booked by her, with the internal note'
);
select results_eq(
  format($$ select a.client_profile_id is null, a.booked_by, a.cancel_notice_hours, a.reminder_lead::text from public.appointments a
            where a.id = (select (r -> 'appointment' ->> 'id')::uuid from booked where k = 'cida') $$),
  format($$ values (true, %L::uuid, 24, 'hours_24') $$, pg_temp.v('owner')),
  'written with the source, the booker, the rule of the salon and the default reminder'
);
select is(
  pg_temp.book('cida', pg_temp.line('manicure', 'bianca'), pg_temp.at('10:00'), pg_temp.v('r1')) -> 'appointment' ->> 'id',
  (select r -> 'appointment' ->> 'id' from booked where k = 'cida'),
  'the same request again answers the same appointment (FR-005)'
);
select is(
  (select count(*)::int from public.appointments a where a.establishment_id = pg_temp.v('salon') and a.request_id = pg_temp.v('r1')),
  1,
  'and writes nothing'
);

select tests.claims_as(pg_temp.v('manager'));
insert into booked values ('livia', pg_temp.book('livia_record', pg_temp.line('escova', 'ana'), pg_temp.at('10:00')));
select results_eq(
  $$ select a.client_profile_id, r -> 'history' -> 0 ->> 'actor_role' from booked b
     join public.appointments a on a.id = (b.r -> 'appointment' ->> 'id')::uuid where b.k = 'livia' $$,
  format($$ values (%L::uuid, 'manager') $$, pg_temp.v('livia')),
  'the manager books for a client with an account, on her account'
);

select tests.claims_as(pg_temp.v('bianca_login'));
select lives_ok(
  $$ select pg_temp.book('livia_record', pg_temp.line('manicure', 'bianca'), pg_temp.at('14:00')) $$,
  'the professional books on her own agenda'
);
select results_eq(
  $$ select tests.error_message(format('select pg_temp.book(%L, %L::jsonb, %L)', 'livia_record', l, pg_temp.at('15:00')))
     from unnest(array[pg_temp.line('escova', 'ana'), pg_temp.line('escova', null)]) as l $$,
  $$ values ('forbidden'), ('forbidden') $$,
  'never on the agenda of another professional, nor without naming herself'
);

-- ---------------------------------------------------------------------------
-- The free times of the app (FR-002), "sem preferência", no limit
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('owner'));
select results_eq(
  $$ select tests.error_message(format('select pg_temp.book(%L, %L::jsonb, %L)', 'cida', pg_temp.line('escova', 'ana'), t))
     from unnest(array[pg_temp.at('10:00'), pg_temp.at('07:00'), pg_temp.at('10:10'), pg_temp.at('12:15')]) as t $$,
  $$ values ('slot_unavailable'), ('slot_unavailable'), ('slot_unavailable'), ('slot_unavailable') $$,
  'only a free time of the app: taken, before the schedule, off the step, over lunch'
);
select ok(
  exists (select 1 from private.compute_slots(pg_temp.v('salon'),
            array(select l from private.resolve_booking_lines(pg_temp.v('salon'), pg_temp.line('escova', 'juliana')) as l),
            tests.agenda_day(2), tests.agenda_day(2), pg_temp.now()) as s where s.starts_at = pg_temp.at('10:00')),
  'the same time is free for the app with the same services'
);
insert into booked values ('nopref', pg_temp.book('cida', pg_temp.line('escova', null), pg_temp.at('11:00', 1)));
select results_eq(
  $$ select i.assigned_by_system, i.staff_member_id in (select pg_temp.v('ana') union select pg_temp.v('juliana'))
     from public.appointment_items i where i.appointment_id = (select (r -> 'appointment' ->> 'id')::uuid from booked where k = 'nopref') $$,
  $$ values (true, true) $$,
  '"sem preferência" picks a professional who does the service, by the rule of spec 005'
);
select lives_ok(
  $$ select pg_temp.book('livia_record', pg_temp.line('escova', 'juliana'), tests.at(tests.agenda_day(w), '10:00'))
     from generate_series(3, 6) as w $$,
  'no limit of times per client when the salon books'
);
select is(
  (select count(*)::int from public.appointments a where a.client_profile_id = pg_temp.v('livia') and a.status = 'confirmed'),
  6,
  'she has six times to come, all booked by the salon'
);
-- Answer P1A: what the salon booked counts in the limit of the app.
select tests.claims_as(pg_temp.v('livia'));
select is(
  tests.error_message(format($$ select private.book_appointment_at(%L, %L::jsonb, %L, gen_random_uuid(), null, null, %L) $$,
    pg_temp.v('salon'), pg_temp.line('escova', 'juliana'), tests.at(tests.agenda_day(7), '16:00'), pg_temp.now())),
  'booking_limit_reached',
  'the client with times booked by the salon meets the limit of the app (P1A)'
);
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- What the client sees and the notices
-- ---------------------------------------------------------------------------
select ok(
  not exists (select 1 from public.notifications n where n.payload::text like '%esmalte%')
    and not exists (select 1 from public.audit_log a where coalesce(a.new_data::text, '') like '%esmalte%'),
  'the internal note never goes to a notice nor to the history'
);
select is(
  (select new_data ->> 'staff_note_changed' from public.audit_log
   where record_id = (select (r -> 'appointment' ->> 'id')::uuid from booked where k = 'cida') and action = 'appointment.created'),
  'true',
  'the history says only that there is an internal note'
);
select results_eq(
  $$ select count(*)::int, count(*) filter (where action = 'appointment.created')::int from public.audit_log
     where table_name = 'appointments' and record_id = (select (r -> 'appointment' ->> 'id')::uuid from booked where k = 'livia') $$,
  $$ values (1, 1) $$,
  'one history record per booking (SC-007)'
);

-- ---------------------------------------------------------------------------
-- Refusals
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('owner'));
select results_eq(
  $$ select tests.error_message(format('select pg_temp.book(%L, %L::jsonb, %L, gen_random_uuid(), %L)', 'cida', pg_temp.line('escova', 'juliana'),
                                        pg_temp.at('15:00', 2), n))
     from unnest(array[repeat('a', 301)]) as n $$,
  $$ values ('note_too_long') $$,
  'an internal note over 300 characters is refused'
);
select results_eq(
  format($$ select tests.error_message(format('select private.salon_book_at(%%L, %%L, %%L::jsonb, %%L, null, null, false, false, %%L, null, %%L)', s, c,
                                               pg_temp.line('escova', 'juliana'), pg_temp.at('15:00', 2), r, pg_temp.now()))
            from (values (%L::uuid, %L::uuid, gen_random_uuid()), (%L, %L, gen_random_uuid()), (%L, %L, null)) as t (s, c, r) $$,
         pg_temp.v('salon'), pg_temp.v('foreign'), pg_temp.v('other'), pg_temp.v('foreign'), pg_temp.v('salon'), pg_temp.v('cida')),
  $$ values ('not_found'), ('forbidden'), ('invalid_request') $$,
  'a record of another salon, another salon and no request id are refused'
);
select tests.act_as_postgres();
update public.services set status = 'paused' where id = pg_temp.v('manicure');
update public.staff_members set active = false where id = pg_temp.v('juliana');
insert into v values ('gone', tests.add_salon_client(pg_temp.v('salon'), 'Cliente Apagada', '+5543998760003'));
update public.clients set full_name = null, phone_e164 = null, erased_at = now() where id = pg_temp.v('gone');
insert into v values ('merged', tests.add_salon_client(pg_temp.v('salon'), 'Cliente Juntada', '+5543998760004'));
update public.clients set full_name = null, phone_e164 = null, merged_into_client_id = pg_temp.v('livia_record') where id = pg_temp.v('merged');
select tests.claims_as(pg_temp.v('owner'));
select results_eq(
  $$ select tests.error_message(format('select pg_temp.book(%L, %L::jsonb, %L)', c, l, pg_temp.at('16:00', 3)))
     from (values ('cida', pg_temp.line('manicure', 'bianca')), ('cida', pg_temp.line('escova', 'juliana')),
                  ('gone', pg_temp.line('escova', 'ana')), ('merged', pg_temp.line('escova', 'ana'))) as t (c, l) $$,
  $$ values ('service_unavailable'), ('professional_unavailable'), ('client_unavailable'), ('client_unavailable') $$,
  'a service off the air, an inactive professional, an erased and a merged record are refused'
);
select tests.act_as_postgres();
update public.services set status = 'active' where id = pg_temp.v('manicure');
update public.staff_members set active = true where id = pg_temp.v('juliana');
select tests.set_establishment_status(pg_temp.v('salon'), 'suspended');
select tests.claims_as(pg_temp.v('owner'));
select is(
  tests.error_message(format('select pg_temp.book(%L, %L::jsonb, %L)', 'cida', pg_temp.line('escova', 'ana'), pg_temp.at('16:00', 3))),
  'establishment_unavailable',
  'a suspended salon books nothing (FR-036)'
);
select tests.act_as_postgres();
update public.establishments set status = 'approved' where id = pg_temp.v('salon');

-- The client with another time in the same salon at that moment.
select tests.claims_as(pg_temp.v('owner'));
select results_eq(
  format($$ select tests.error_message(q), tests.error_detail(q)::jsonb
            from (select format('select pg_temp.book(%%L, %%L::jsonb, %%L)', 'cida', pg_temp.line('escova', 'juliana'), pg_temp.at('10:30')) as q) as x $$),
  $$ select 'client_overlap', jsonb_build_object('appointment_id', r -> 'appointment' ->> 'id', 'starts_at', (r -> 'appointment' ->> 'starts_at')::timestamptz)
     from booked where k = 'cida' $$,
  'another time of hers in the salon is refused, naming that time'
);

-- ---------------------------------------------------------------------------
-- Answer P2A: booked inside the rule, she cancels in time up to the start
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('owner'));
insert into booked values ('late', private.salon_book_at(pg_temp.v('salon'), pg_temp.v('livia_record'), pg_temp.line('escova', 'ana'),
  null, tests.agenda_day(3), '15:00', true, false, gen_random_uuid(), null, tests.at(tests.agenda_day(3), '14:00')));
select is(
  (select a.cancel_notice_hours from public.appointments a where a.id = (select (r -> 'appointment' ->> 'id')::uuid from booked where k = 'late')),
  0,
  'booked one hour before the start with a rule of 24 hours: free cancel up to the start (P2A)'
);
select tests.claims_as(pg_temp.v('livia'));
select is(
  (private.cancel_appointment_at((select (r -> 'appointment' ->> 'id')::uuid from booked where k = 'late'), 'changed_mind', false,
     tests.at(tests.agenda_day(3), '14:20')) ->> 'display_status'),
  'cancelled_by_client',
  'she cancels at 14h20 without accepting a late cancel'
);
select tests.act_as_postgres();
select is(
  (select a.cancelled_late from public.appointments a where a.id = (select (r -> 'appointment' ->> 'id')::uuid from booked where k = 'late')),
  false,
  'and the salon does not see a late cancel'
);
select is(
  private.salon_cancel_notice_hours(24, tests.at(tests.agenda_day(3), '15:00'), tests.at(tests.agenda_day(3), '15:00') - interval '25 hours'),
  24,
  'booked with the 24 hours still ahead, the rule of the salon holds'
);

-- ---------------------------------------------------------------------------
-- The actions of spec 005 on what the salon booked (FR-013)
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('owner'));
select is(
  private.cancel_by_establishment_at((select (r -> 'appointment' ->> 'id')::uuid from booked where k = 'nopref'), 'Imprevisto', pg_temp.now())
    -> 'appointment' ->> 'status',
  'cancelled_by_establishment',
  'the salon cancels with a reason what it booked'
);
select is(
  private.close_appointment_at((select (r -> 'appointment' ->> 'id')::uuid from booked where k = 'cida'), 'completed', pg_temp.at('11:30'))
    -> 'appointment' ->> 'status',
  'completed',
  'marks it completed'
);
select is(
  private.close_appointment_at((select (r -> 'appointment' ->> 'id')::uuid from booked where k = 'cida'), 'no_show', pg_temp.at('12:00', 2))
    -> 'appointment' ->> 'status',
  'no_show',
  'and corrects it within 7 days'
);
select is(
  private.close_appointment_at((select (r -> 'appointment' ->> 'id')::uuid from booked where k = 'livia'), 'no_show', pg_temp.at('10:20'))
    -> 'appointment' ->> 'status',
  'no_show',
  'marks no show after the tolerance'
);
select is(
  (public.get_salon_client(pg_temp.v('cida')) -> 'stats' ->> 'no_show'),
  '1',
  'the record counts what the salon booked'
);
select is(
  (select count(*)::int from public.audit_log l where l.table_name = 'appointments' and l.action = 'appointment.created'
     and l.record_id in (select a.id from public.appointments a where a.establishment_id = pg_temp.v('salon') and a.source = 'establishment')),
  (select count(*)::int from public.appointments a where a.establishment_id = pg_temp.v('salon') and a.source = 'establishment'),
  'every booking of the salon has exactly one creation record'
);
select tests.act_as_postgres();

select * from finish();
rollback;
