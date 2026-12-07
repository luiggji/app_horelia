-- The agenda of the salon (spec 005, US-043, US-050, US-051; FR-023 to
-- FR-028, FR-054, FR-057; research R8, R10, R11): what owner, manager and
-- professional see, "busy elsewhere" without detail, block and release,
-- cancel with a reason, completed, no show and the correction, the actions
-- the server allows, and the marks of Q5. The clock is fixed with p_now.
begin;

select plan(52);

select tests.create_user('dona@agenda.test', 'Dona Agenda', '12600000-0000-4000-8000-000000000001');
select tests.create_user('gerente@agenda.test', 'Gerente Agenda', '12600000-0000-4000-8000-000000000002');
select tests.create_user('ana@agenda.test', 'Ana Paula', '12600000-0000-4000-8000-000000000003');
select tests.create_user('juliana@agenda.test', 'Juliana', '12600000-0000-4000-8000-000000000004');
select tests.create_user('dona@dalia.test', 'Dona Dália', '12600000-0000-4000-8000-000000000005');
select tests.create_client('maria@agenda.test', 'Maria Souza', '+5543990000061', '12600000-0000-4000-8000-000000000006');
select tests.create_agenda_salon('12600000-0000-4000-8000-000000000001', '126a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('12600000-0000-4000-8000-000000000005', '126a0000-0000-4000-8000-00000000000b', 'Espaço Dália');
select tests.add_member('126a0000-0000-4000-8000-00000000000a', '12600000-0000-4000-8000-000000000002', 'manager');
select tests.link_staff_login(tests.ref('126a0000-0000-4000-8000-00000000000a', 'ana'), '12600000-0000-4000-8000-000000000003');
select tests.link_staff_login(tests.ref('126a0000-0000-4000-8000-00000000000b', 'ana'), '12600000-0000-4000-8000-000000000003');
select tests.link_staff_login(tests.ref('126a0000-0000-4000-8000-00000000000a', 'juliana'), '12600000-0000-4000-8000-000000000004');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '126a0000-0000-4000-8000-00000000000a', h.id from public.holidays h;

create temp table t (k text primary key, v text) on commit drop;
insert into t values ('a', '126a0000-0000-4000-8000-00000000000a'), ('b', '126a0000-0000-4000-8000-00000000000b'),
  ('day', tests.agenda_day(2)::text), ('owner', '12600000-0000-4000-8000-000000000001'),
  ('manager', '12600000-0000-4000-8000-000000000002'), ('ana', '12600000-0000-4000-8000-000000000003'),
  ('juliana', '12600000-0000-4000-8000-000000000004'), ('maria', '12600000-0000-4000-8000-000000000006');
create function pg_temp.v(p_k text) returns text language sql as $$ select v from t where k = p_k $$;
create function pg_temp.id(p_label text, p_salon text default 'a') returns uuid
  language sql as $$ select tests.ref(pg_temp.v(p_salon)::uuid, p_label) $$;
create function pg_temp.at(p_time time, p_plus int default 0) returns timestamptz
  language sql as $$ select tests.at(pg_temp.v('day')::date + p_plus, p_time) $$;
create function pg_temp.agenda(p_who text, p_staff uuid default null, p_days int default 1) returns jsonb
  language plpgsql as $$
  begin
    perform tests.claims_as(pg_temp.v(p_who)::uuid);
    return private.salon_agenda_at(pg_temp.v('a')::uuid, pg_temp.v('day')::date, p_days, p_staff, pg_temp.at('08:00', -1));
  end $$;
create function pg_temp.entries(p_agenda jsonb, p_type text) returns setof jsonb
  language sql as $$ select e from jsonb_array_elements(p_agenda -> 'entries') as e where e ->> 'type' = p_type $$;
grant select on t to authenticated;
grant execute on all functions in schema pg_temp to authenticated;

-- The day: Maria with Ana at 10h (with a note), Juliana at 14h; Ana busy in
-- Espaço Dália at 16h; a block of Bianca at 9h.
insert into t values
  ('ap_ana', tests.add_appointment(pg_temp.v('maria')::uuid, pg_temp.id('ana'), pg_temp.at('10:00'), null, null, 'confirmed', 'RECADO_ISCA_7f3a')::text),
  ('ap_jul', tests.add_appointment(pg_temp.v('maria')::uuid, pg_temp.id('juliana'), pg_temp.at('14:00'))::text);
select tests.add_busy(pg_temp.id('ana', 'b'), pg_temp.at('16:00'), pg_temp.at('17:00'));
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, note)
values (pg_temp.v('a')::uuid, pg_temp.id('bianca'), tstzrange(pg_temp.at('09:00'), pg_temp.at('10:00')), 'block', 'Cliente pelo WhatsApp');

-- ---------------------------------------------------------------------------
-- What each one sees (FR-023, PER-07)
-- ---------------------------------------------------------------------------
select is(
  (select count(*)::int from pg_temp.entries(pg_temp.agenda('owner'), 'appointment')),
  2,
  'the owner sees every appointment of the day'
);
select results_eq(
  $$ select e -> 'client' ->> 'name', e -> 'client' ->> 'whatsapp_e164', e ->> 'note'
     from pg_temp.entries(pg_temp.agenda('manager'), 'appointment') as e where e ->> 'staff_member_id' = pg_temp.id('ana')::text $$,
  $$ values ('Maria Souza', '+5543990000061', 'RECADO_ISCA_7f3a') $$,
  'the manager sees the name and WhatsApp of the client and her note'
);
select is(
  (select jsonb_agg(e ->> 'staff_member_id') from pg_temp.entries(pg_temp.agenda('ana'), 'appointment') as e),
  jsonb_build_array(pg_temp.id('ana')::text),
  'the professional sees only hers (PER-07)'
);
select is(
  (select jsonb_array_length(pg_temp.agenda('ana') -> 'staff')),
  1,
  'and only herself in the team'
);
select throws_ok(
  format($$ select pg_temp.agenda('ana', %L) $$, pg_temp.id('juliana')),
  '42501', null,
  'asking for the agenda of a colleague is forbidden'
);
select results_eq(
  $$ select array_agg(k order by k) from pg_temp.entries(pg_temp.agenda('owner'), 'busy_elsewhere') as e, jsonb_object_keys(e) as k $$,
  $$ values (array['ends_at', 'staff_member_id', 'starts_at', 'type']) $$,
  'Ana busy in another salon shows as busy_elsewhere, with no service, client nor salon (FR-028)'
);
select is(
  (select e ->> 'note' from pg_temp.entries(pg_temp.agenda('owner'), 'block') as e),
  'Cliente pelo WhatsApp',
  'a block shows with its note to the salon'
);
select is(
  (select jsonb_array_length(pg_temp.agenda('owner', null, 7) -> 'days')),
  7,
  'the week has seven days'
);
select throws_ok(
  $$ select tests.claims_as(pg_temp.v('maria')::uuid);
     select private.salon_agenda_at(pg_temp.v('a')::uuid, current_date, 1, null, now()) $$,
  '42501', null,
  'a client has no agenda of the salon'
);
select throws_ok(
  $$ select tests.claims_as(pg_temp.v('ana')::uuid);
     select private.salon_agenda_at(pg_temp.v('b')::uuid, current_date, 3, null, now()) $$,
  'P0001', 'invalid_period',
  'only a day or a week'
);

-- ---------------------------------------------------------------------------
-- Block and release (FR-024, US-043 3)
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('ana')::uuid);
select throws_ok(
  format('select public.block_agenda_time(%L, %L, %L, %L)', pg_temp.v('a'), pg_temp.id('juliana'), pg_temp.at('11:00'), pg_temp.at('12:00')),
  '42501', null,
  'the professional cannot block a colleague'
);
create temp table blk on commit drop as
select public.block_agenda_time(pg_temp.v('a')::uuid, pg_temp.id('ana'), pg_temp.at('11:00'), pg_temp.at('12:00'), 'Curso') as id;
select tests.act_as_postgres();
insert into t select 'block', id::text from blk;
select tests.act_as(pg_temp.v('ana')::uuid);
select isnt(pg_temp.v('block'), null, 'she blocks her own time');
select throws_ok(
  format('select public.block_agenda_time(%L, %L, %L, %L)', pg_temp.v('a'), pg_temp.id('ana'), pg_temp.at('10:30'), pg_temp.at('11:30')),
  'P0001', 'agenda_conflict',
  'a block over an appointment is refused with the list'
);
select tests.act_as(pg_temp.v('manager')::uuid);
select lives_ok(format('select public.release_agenda_block(%L)', pg_temp.v('block')), 'the manager releases it');
select lives_ok(format('select public.release_agenda_block(%L)', pg_temp.v('block')), 'releasing again is not an error');
select tests.act_as_postgres();
select results_eq(
  $$ select action, actor_capacity from public.audit_log where record_id = pg_temp.v('block')::uuid order by action $$,
  $$ values ('agenda_block.created', 'professional'), ('agenda_block.released', 'manager') $$,
  'each block is logged with the capacity of who acted'
);

-- ---------------------------------------------------------------------------
-- Cancel by the salon (FR-025)
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('ana')::uuid);
select throws_ok(
  format('select private.cancel_by_establishment_at(%L, %L, %L)', pg_temp.v('ap_ana'), '  ', pg_temp.at('08:00')),
  'P0001', 'reason_required', 'a reason is required'
);
select throws_ok(
  format('select private.cancel_by_establishment_at(%L, %L, %L)', pg_temp.v('ap_ana'), repeat('a', 301), pg_temp.at('08:00')),
  'P0001', 'reason_too_long', 'up to 300 characters'
);
select throws_ok(
  format('select private.cancel_by_establishment_at(%L, %L, %L)', pg_temp.v('ap_jul'), 'Imprevisto', pg_temp.at('08:00')),
  '42501', null, 'the professional cannot cancel the time of a colleague'
);
select is(
  private.cancel_by_establishment_at(pg_temp.v('ap_ana')::uuid, 'Profissional doente', pg_temp.at('08:00')) -> 'appointment' ->> 'status',
  'cancelled_by_establishment',
  'the professional of the time cancels it, with a reason'
);
select tests.act_as_postgres();
select results_eq(
  $$ select reason, actor_capacity from public.audit_log
     where record_id = pg_temp.v('ap_ana')::uuid and action = 'appointment.status_changed' $$,
  $$ values ('Profissional doente', 'professional') $$,
  'the reason is kept only in the history'
);
select is(
  (select count(*)::int from public.agenda_blocks where appointment_id = pg_temp.v('ap_ana')::uuid and active),
  0,
  'and the agenda is free again'
);
select tests.claims_as(pg_temp.v('owner')::uuid);
select is(
  private.cancel_by_establishment_at(pg_temp.v('ap_ana')::uuid, 'Outra vez', pg_temp.at('08:00')) -> 'appointment' ->> 'status',
  'cancelled_by_establishment',
  'cancelling again answers the state'
);
select throws_ok(
  format('select private.close_appointment_at(%L, %L, %L)', pg_temp.v('ap_ana'), 'completed', pg_temp.at('11:00')),
  'P0001', 'invalid_appointment_status',
  'closing a cancelled time is refused: the first action counts'
);

-- ---------------------------------------------------------------------------
-- Completed, no show and the correction (FR-054, Q4)
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('juliana')::uuid);
select throws_ok(
  format('select private.close_appointment_at(%L, %L, %L)', pg_temp.v('ap_jul'), 'completed', pg_temp.at('13:59')),
  'P0001', 'appointment_not_started', 'completed only from the start'
);
select throws_ok(
  format('select private.close_appointment_at(%L, %L, %L)', pg_temp.v('ap_jul'), 'no_show', pg_temp.at('14:10')),
  'P0001', 'no_show_too_early', 'no show only after the start plus the tolerance'
);
select is(
  (private.salon_appointment_at(pg_temp.v('ap_jul')::uuid, pg_temp.at('14:20')) -> 'actions'),
  '{"can_cancel": false, "can_complete": true, "can_correct": false, "can_mark_no_show": true, "can_open_record": true, "can_reschedule": false}'::jsonb,
  'the actions the server allows at 14h20'
);
select is(
  private.close_appointment_at(pg_temp.v('ap_jul')::uuid, 'no_show', pg_temp.at('14:20')) -> 'appointment' ->> 'status',
  'no_show',
  'after the tolerance, the professional marks no show'
);
select tests.act_as_postgres();
select is((select count(*)::int from public.agenda_blocks where appointment_id = pg_temp.v('ap_jul')::uuid and active), 0, 'no show frees the agenda');
select tests.claims_as(pg_temp.v('juliana')::uuid);
select throws_ok(
  format('select private.close_appointment_at(%L, %L, %L)', pg_temp.v('ap_jul'), 'completed', pg_temp.at('15:00')),
  '42501', null, 'the professional cannot correct'
);
select tests.claims_as(pg_temp.v('owner')::uuid);
select throws_ok(
  format('select private.close_appointment_at(%L, %L, %L)', pg_temp.v('ap_jul'), 'completed', pg_temp.at('14:01', 8)),
  'P0001', 'correction_window_passed', 'more than 7 days after the start, no correction'
);
select is(
  private.close_appointment_at(pg_temp.v('ap_jul')::uuid, 'completed', pg_temp.at('15:00', 3)) -> 'appointment' ->> 'status',
  'completed',
  'the owner corrects no show to completed within 7 days'
);
-- Both changes happen in this one transaction, with the same moment, so
-- their order is not checked here (each call of the app has its own).
select is(
  (select jsonb_agg(h ->> 'action' || ':' || (h ->> 'to_status') order by h ->> 'action') from jsonb_array_elements(
     private.salon_appointment_at(pg_temp.v('ap_jul')::uuid, pg_temp.at('15:00', 3)) -> 'history') as h
   where h ->> 'action' in ('appointment.no_show', 'appointment.corrected')),
  '["appointment.corrected:completed", "appointment.no_show:no_show"]'::jsonb,
  'the history of the time shows each change'
);

select is(
  (select jsonb_agg(h ->> 'action' order by h ->> 'at', h ->> 'action') from jsonb_array_elements(
     private.salon_appointment_at(pg_temp.v('ap_jul')::uuid, pg_temp.at('15:00', 3)) -> 'history') as h),
  '["appointment.booked", "appointment.corrected", "appointment.no_show"]'::jsonb,
  'the history speaks the names the app maps: booked, no_show, corrected'
);

-- ---------------------------------------------------------------------------
-- The marks of Q5: smaller schedule, inactive professional, service down
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
insert into t values ('ap_bia', tests.add_appointment(pg_temp.v('maria')::uuid, pg_temp.id('bianca'), pg_temp.at('17:00', 1))::text);
update public.work_schedules set ends_at = '16:00' where staff_member_id = pg_temp.id('bianca') and starts_at = '13:00';
update public.staff_members set active = false where id = pg_temp.id('bianca');
update public.services set status = 'paused' where id = pg_temp.id('manicure');
select is(
  (select e -> 'flags' from public.appointment_items i, lateral (select private.appointment_flags(i, pg_temp.at('08:00')) as flags) as x,
     lateral (select jsonb_build_object('flags', x.flags) as e) as y
   where i.appointment_id = pg_temp.v('ap_bia')::uuid),
  '["outside_schedule", "service_unavailable", "staff_inactive"]'::jsonb,
  'the time booked stands, marked outside the schedule, professional inactive and service down (Q5)'
);
select tests.act_as(pg_temp.v('owner')::uuid);
select is(
  (select count(*)::int from jsonb_array_elements(public.get_salon_agenda(pg_temp.v('a')::uuid, pg_temp.v('day')::date + 1) -> 'entries') as e
   where e ->> 'appointment_id' = pg_temp.v('ap_bia')),
  1,
  'and is still on the agenda'
);

-- ---------------------------------------------------------------------------
-- The salons of a person (NEG-02) and the invitations (P7)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.add_invitation('126a0000-0000-4000-8000-00000000000b', '12600000-0000-4000-8000-000000000005', 'manager', 'juliana@agenda.test');
select tests.act_as(pg_temp.v('ana')::uuid);
select results_eq(
  $$ select e ->> 'name', e ->> 'role', (e ->> 'staff_member_id') is not null
     from jsonb_array_elements(public.list_my_establishments() -> 'establishments') as e order by 1 $$,
  $$ values ('Espaço Dália', 'professional', true), ('Studio Bela Flor', 'professional', true) $$,
  'Ana sees her two salons, with her role and her record'
);
select tests.act_as(pg_temp.v('juliana')::uuid);
select results_eq(
  $$ select i ->> 'establishment_name', i ->> 'role' from jsonb_array_elements(public.list_my_establishments() -> 'invitations') as i $$,
  $$ values ('Espaço Dália', 'manager') $$,
  'Juliana sees the invitation pending for her e-mail (P7)'
);
select tests.act_as(pg_temp.v('maria')::uuid);
select is(public.list_my_establishments(), '{"establishments": [], "invitations": []}'::jsonb, 'a client has no salon');

-- ---------------------------------------------------------------------------
-- Metrics (SC-011)
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('owner')::uuid);
select results_eq(
  format($$ select (m ->> 'booked')::int >= 2, (m ->> 'completed')::int, (m ->> 'cancelled_by_establishment')::int,
                   (m ->> 'no_show')::int
            from public.get_attendance_metrics(%L, %s, %s) as m $$,
    pg_temp.v('a'), extract(year from pg_temp.v('day')::date), extract(month from pg_temp.v('day')::date)),
  $$ values (true, 1, 1, 0) $$,
  'the owner reads the attendance of the month'
);
select tests.act_as(pg_temp.v('manager')::uuid);
select throws_ok(
  format('select public.get_attendance_metrics(%L, 2026, 12)', pg_temp.v('a')),
  '42501', null, 'the manager does not'
);

-- ---------------------------------------------------------------------------
-- The shapes Frente 39 reads (contracts/rpc-salao.md, notes)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
insert into t values ('ap_late', tests.add_appointment(pg_temp.v('maria')::uuid, pg_temp.id('juliana'), pg_temp.at('16:00', 2))::text);
select tests.claims_as(pg_temp.v('owner')::uuid);
select is(
  (tests.error_detail(format('select public.block_agenda_time(%L, %L, %L, %L)', pg_temp.v('a'), pg_temp.id('juliana'),
     pg_temp.at('16:00', 2), pg_temp.at('17:00', 2)))::jsonb -> 0 ->> 'client_name'),
  'Maria Souza',
  'agenda_conflict tells the owner the name of the client of her salon'
);
select tests.claims_as(pg_temp.v('ana')::uuid);
select is(
  (tests.error_detail(format('select public.block_agenda_time(%L, %L, %L, %L)', pg_temp.v('a'), pg_temp.id('ana'),
     pg_temp.at('16:00'), pg_temp.at('16:30')))::jsonb -> 0),
  jsonb_build_object('starts_at', pg_temp.at('16:00'), 'ends_at', pg_temp.at('17:00'), 'kind', 'appointment'),
  'a time of Ana in another salon never carries a name'
);
select tests.claims_as(pg_temp.v('owner')::uuid);
select results_eq(
  $$ select array(select jsonb_object_keys(j) order by 1), array(select jsonb_object_keys(j -> 'appointment') order by 1),
            array(select jsonb_object_keys(j -> 'items' -> 0) order by 1)
     from private.salon_appointment_at(pg_temp.v('ap_late')::uuid, now()) as j $$,
  $$ values (array['actions', 'appointment', 'history', 'items'],
             array['attendance', 'booked_by_name', 'client', 'client_id', 'client_reason', 'ends_at', 'establishment_id', 'fit_in', 'flags',
                   'id', 'note', 'source', 'staff_note', 'starts_at', 'status', 'timezone'],
             array['addon_names', 'buffer_minutes', 'ends_at', 'id', 'service_id', 'service_name', 'staff_display_name', 'staff_member_id', 'starts_at', 'variant_name']) $$,
  'get_salon_appointment has the shape of the contract'
);
select is(
  (select array(select jsonb_object_keys(h) order by 1) from jsonb_array_elements(
     private.salon_appointment_at(pg_temp.v('ap_late')::uuid, now()) -> 'history') as h limit 1),
  array['action', 'actor_name', 'actor_role', 'at', 'from_status', 'late', 'reason', 'to_status'],
  'and each line of the history'
);
select results_eq(
  $$ select a -> 'establishment' ->> 'accent_color', a -> 'establishment' ->> 'city'
     from (select pg_temp.agenda('owner') as a) x $$,
  $$ values ('#B63B64', 'Santo Antônio da Platina') $$,
  'the agenda carries the color and the city of the salon'
);
select tests.act_as_postgres();
update public.appointments set starts_at = starts_at - interval '20 days', ends_at = ends_at - interval '20 days'
where id = pg_temp.v('ap_late')::uuid;
select results_eq(
  $$ select u ->> 'client_name', u ->> 'service_name'
     from jsonb_array_elements(pg_temp.agenda('owner') -> 'unclosed') as u where u ->> 'appointment_id' = pg_temp.v('ap_late') $$,
  $$ values ('Maria Souza', 'Escova') $$,
  'what was left open carries the name and the services'
);

-- An unknown id and an id of another salon answer the same (no probing).
select tests.act_as_postgres();
select set_config('test.ap', pg_temp.v('ap_ana'), true);
select tests.act_as(pg_temp.v('maria')::uuid);
select throws_ok(
  format('select public.get_salon_appointment(%L)', current_setting('test.ap')),
  'P0002', 'not_found', 'an appointment of a salon she is not part of: not_found'
);
select throws_ok(
  format('select public.get_salon_appointment(%L)', gen_random_uuid()),
  'P0002', 'not_found', 'an unknown id: the same not_found'
);
select throws_ok(
  format('select public.cancel_appointment_by_establishment(%L, %L)', current_setting('test.ap'), 'x'),
  'P0002', 'not_found', 'and the actions answer the same'
);
select tests.act_as_postgres();

-- Spec 008, M3: the time of a record without an account is in the agenda
-- with the name and the WhatsApp of the record, and a time on a day the salon
-- does not open is marked outside_schedule.
select tests.act_as_postgres();
create temp table r008 on commit drop as
select tests.add_salon_client('126a0000-0000-4000-8000-00000000000a', 'Dona Cida', '+5543998765432') as client;
grant select on r008 to public;
create temp table r008a on commit drop as
select tests.add_record_appointment((select client from r008), tests.ref('126a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(tests.agenda_day(6, 7), '10:00'), null, '12600000-0000-4000-8000-000000000001') as id;
grant select on r008a to public;
select tests.act_as('12600000-0000-4000-8000-000000000001');
create temp table r008e on commit drop as
select e from jsonb_array_elements(public.get_salon_agenda('126a0000-0000-4000-8000-00000000000a', tests.agenda_day(6, 7), 1, null) -> 'entries') as e
where e ->> 'appointment_id' = (select id from r008a)::text;
grant select on r008e to public;
select results_eq(
  $$ select e -> 'client' ->> 'name', e -> 'client' ->> 'whatsapp_e164', (e -> 'client' ->> 'has_app')::boolean, e ->> 'source' from r008e $$,
  $$ values ('Dona Cida', '+5543998765432', false, 'establishment') $$,
  'spec 008: the agenda shows the time of a record without an account with the contact of the record'
);
select ok(
  (select e -> 'flags' from r008e) ? 'outside_schedule',
  'spec 008: a time on a day the salon does not open is marked outside_schedule'
);
select tests.act_as_postgres();

select * from finish();
rollback;
