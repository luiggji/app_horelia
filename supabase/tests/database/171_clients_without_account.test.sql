-- The record of a client without an account (spec 008, M2 and M3; research
-- R1 to R4): the shapes of a record, the phone unique in a salon, the source
-- and the booker of an appointment, the record matching its account, the
-- frozen columns with `is distinct from`, the key of a request of the salon,
-- the internal note out of the API; then (M3) every read of the inventory
-- of R3 with an appointment of a record without an account.
begin;

select plan(46);

select tests.create_user('dona@semconta.test', 'Dona Sem Conta', '17100000-0000-4000-8000-000000000001');
select tests.create_client('livia@semconta.test', 'Lívia Santos', '+5543999990000', '17100000-0000-4000-8000-000000000002');
select tests.create_client('marta@semconta.test', 'Marta Lima', '+5543999990001', '17100000-0000-4000-8000-000000000003');
select tests.create_user('dona2@semconta.test', 'Dona Outra', '17100000-0000-4000-8000-000000000004');
select tests.create_agenda_salon('17100000-0000-4000-8000-000000000001', '171a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('17100000-0000-4000-8000-000000000004', '171b0000-0000-4000-8000-00000000000b', 'Espaço Outro');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
insert into v values
  ('salon', '171a0000-0000-4000-8000-00000000000a'),
  ('other', '171b0000-0000-4000-8000-00000000000b'),
  ('owner', '17100000-0000-4000-8000-000000000001'),
  ('livia', '17100000-0000-4000-8000-000000000002'),
  ('marta', '17100000-0000-4000-8000-000000000003'),
  ('bianca', tests.ref('171a0000-0000-4000-8000-00000000000a', 'bianca')),
  ('ana', tests.ref('171a0000-0000-4000-8000-00000000000a', 'ana'));
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;

-- ---------------------------------------------------------------------------
-- M2: the phone and the shapes of a record
-- ---------------------------------------------------------------------------

select results_eq(
  $$ select private.is_valid_client_phone(x) from unnest(array[
       '+5543998765432', '+554333334444', '+14155552671', '+351912345678', '+55123', '43998765432', null
     ]) as x $$,
  $$ values (true), (false), (true), (true), (false), (false), (false) $$,
  'a Brazilian mobile or another country in E.164, never a landline, a short +55 or a number without +'
);

insert into v values ('cida', tests.add_salon_client(pg_temp.v('salon'), 'Dona Cida', '+5543998765432', null, pg_temp.v('owner')));
select is(
  (select count(*)::int from public.clients c where c.id = pg_temp.v('cida') and c.profile_id is null and c.full_name = 'Dona Cida'),
  1,
  'a record without an account keeps its own name and phone'
);
select throws_ok(
  format($$ insert into public.clients (establishment_id, profile_id, full_name, phone_e164)
            values (%L, %L, 'Lívia', '+5543999990000') $$, pg_temp.v('salon'), pg_temp.v('livia')),
  '23514', null,
  'a record with an account has no name nor phone of its own'
);
select throws_ok(
  format($$ insert into public.clients (establishment_id, full_name) values (%L, 'Sem Celular') $$, pg_temp.v('salon')),
  '23514', null,
  'a record without an account needs name and phone'
);
select throws_ok(
  format($$ insert into public.clients (establishment_id, full_name, phone_e164) values (%L, ' Cida ', '+5543998760000') $$, pg_temp.v('salon')),
  '23514', null,
  'the name has no spaces at the ends'
);
select throws_ok(
  format($$ insert into public.clients (establishment_id, full_name, phone_e164) values (%L, 'Fixo', '+554333334444') $$, pg_temp.v('salon')),
  '23514', null,
  'a landline is not a phone of a record'
);
select throws_ok(
  format($$ insert into public.clients (establishment_id, full_name, phone_e164) values (%L, 'Outra Cida', '+5543998765432') $$, pg_temp.v('salon')),
  '23505', null,
  'one record without an account per phone in a salon'
);
select lives_ok(
  format($$ insert into public.clients (establishment_id, full_name, phone_e164) values (%L, 'Dona Cida', '+5543998765432') $$, pg_temp.v('other')),
  'the same phone in another salon is another record'
);
select throws_ok(
  format($$ update public.clients set erased_at = now(), erased_by = %L, merged_into_client_id = %L where id = %L $$,
         pg_temp.v('owner'), pg_temp.v('cida'), pg_temp.v('cida')),
  '23514', null,
  'a record is never merged and erased'
);
select throws_ok(
  format($$ update public.clients set erased_at = now() where id = %L $$, pg_temp.v('cida')),
  '23514', null,
  'an erased record keeps neither name nor phone'
);

-- The account of a record never changes; an erasure is never undone.
insert into public.clients (establishment_id, profile_id) values (pg_temp.v('salon'), pg_temp.v('livia'));
insert into v select 'livia_record', c.id from public.clients c where c.establishment_id = pg_temp.v('salon') and c.profile_id = pg_temp.v('livia');
select throws_ok(
  format($$ update public.clients set profile_id = %L where id = %L $$, pg_temp.v('marta'), pg_temp.v('livia_record')),
  'frozen_column',
  'the account of a record never changes'
);
select throws_ok(
  format($$ update public.clients set profile_id = %L, full_name = null, phone_e164 = null where id = %L $$, pg_temp.v('livia'), pg_temp.v('cida')),
  'frozen_column',
  'a record without an account is never linked to one'
);
insert into v values ('gone', tests.add_salon_client(pg_temp.v('salon'), 'Cliente Apagada', '+5543998760001'));
update public.clients set full_name = null, phone_e164 = null, erased_at = now(), erased_by = pg_temp.v('owner') where id = pg_temp.v('gone');
select throws_ok(
  format($$ update public.clients set erased_at = null, full_name = 'Volta', phone_e164 = '+5543998760001' where id = %L $$, pg_temp.v('gone')),
  'frozen_column',
  'an erasure is never undone'
);

-- History: creating and correcting a record, only the names of the fields.
update public.clients set full_name = 'Aparecida Souza' where id = pg_temp.v('cida');
select results_eq(
  format($$ select action, new_data from public.audit_log where record_id = %L order by created_at, action $$, pg_temp.v('cida')),
  $$ values ('client.created', '{"fields": ["full_name", "phone_e164"]}'::jsonb),
            ('client.updated', '{"fields": ["full_name"]}'::jsonb) $$,
  'one record per creation and correction, with the names of the fields only'
);
select is(
  (select count(*)::int from public.audit_log a where a.record_id in (pg_temp.v('cida'), pg_temp.v('gone'))
     and (a.new_data::text ~ 'Cida|Aparecida|99876' or a.old_data::text ~ 'Cida|Aparecida|99876')),
  0,
  'the name and the phone never go to the history'
);
select is(
  (select count(*)::int from public.audit_log a where a.record_id = pg_temp.v('livia_record')),
  0,
  'the record born with an account writes no history of its own'
);

-- ---------------------------------------------------------------------------
-- M2: the appointment of a record
-- ---------------------------------------------------------------------------

insert into v values ('cida_appt', tests.add_record_appointment(
  pg_temp.v('cida'), pg_temp.v('bianca'), tests.at(tests.agenda_day(1), '09:00'), null, pg_temp.v('owner'), 'confirmed', 'prefere esmalte claro'));
select results_eq(
  format($$ select client_profile_id is null, source::text, booked_by, staff_note, fit_in from public.appointments where id = %L $$, pg_temp.v('cida_appt')),
  format($$ values (true, 'establishment', %L::uuid, 'prefere esmalte claro', false) $$, pg_temp.v('owner')),
  'an appointment of a record without an account: no account, booked by the salon, with the internal note'
);
select throws_ok(
  format($$ insert into public.appointments (establishment_id, client_id, client_profile_id, source, starts_at, ends_at,
              cancel_notice_hours, late_tolerance_minutes, request_id)
            values (%L, %L, null, 'app', now() + interval '10 days', now() + interval '10 days 1 hour', 24, 10, gen_random_uuid()) $$,
         pg_temp.v('salon'), pg_temp.v('cida')),
  '23514', null,
  'an appointment of the app needs the account'
);
select throws_ok(
  format($$ insert into public.appointments (establishment_id, client_id, client_profile_id, source, starts_at, ends_at,
              cancel_notice_hours, late_tolerance_minutes, request_id)
            values (%L, %L, null, 'establishment', now() + interval '10 days', now() + interval '10 days 1 hour', 24, 10, gen_random_uuid()) $$,
         pg_temp.v('salon'), pg_temp.v('cida')),
  'invalid_request',
  'an appointment of the salon is born with its booker'
);
select throws_ok(
  format($$ select tests.add_record_appointment(%L, %L, now() + interval '10 days', null, %L) $$,
         (select c.id from public.clients c where c.establishment_id = pg_temp.v('other') and c.phone_e164 = '+5543998765432'),
         pg_temp.v('bianca'), pg_temp.v('owner')),
  'client_unavailable',
  'the record of another salon never takes an appointment here'
);
select throws_ok(
  format($$ select tests.add_record_appointment(%L, %L, now() + interval '10 days', null, %L) $$, pg_temp.v('gone'), pg_temp.v('bianca'), pg_temp.v('owner')),
  'client_unavailable',
  'an erased record never takes a new appointment'
);
select throws_ok(
  format($$ insert into public.appointments (establishment_id, client_id, client_profile_id, source, booked_by, starts_at, ends_at,
              cancel_notice_hours, late_tolerance_minutes, request_id)
            values (%L, %L, %L, 'establishment', %L, now() + interval '10 days', now() + interval '10 days 1 hour', 24, 10, gen_random_uuid()) $$,
         pg_temp.v('salon'), pg_temp.v('livia_record'), pg_temp.v('marta'), pg_temp.v('owner')),
  'client_account_mismatch',
  'the account on the appointment is always the account of the record'
);
select throws_ok(
  format($$ insert into public.appointments (establishment_id, client_id, client_profile_id, source, booked_by, starts_at, ends_at,
              cancel_notice_hours, late_tolerance_minutes, request_id)
            select establishment_id, client_id, client_profile_id, source, booked_by, starts_at + interval '1 day', ends_at + interval '1 day',
              cancel_notice_hours, late_tolerance_minutes, request_id
            from public.appointments where id = %L $$, pg_temp.v('cida_appt')),
  '23505', null,
  'the same request of the same person in the salon is one appointment'
);
select throws_ok(
  format($$ update public.appointments set staff_note = repeat('a', 301) where id = %L $$, pg_temp.v('cida_appt')),
  'frozen_column',
  'the internal note is never rewritten'
);
select throws_ok(
  format($$ select tests.add_record_appointment(%L, %L, now() + interval '11 days', null, %L, 'confirmed', repeat('a', 301)) $$,
         pg_temp.v('cida'), pg_temp.v('bianca'), pg_temp.v('owner')),
  '23514', null,
  'an internal note has up to 300 characters'
);

-- The frozen columns with `is distinct from`: a null column no longer
-- escapes the guard; the record, the account, the notice period, the fit-in
-- mark and the booker move only in their own contexts.
select throws_ok(
  format($$ update public.appointments set client_profile_id = %L where id = %L $$, pg_temp.v('livia'), pg_temp.v('cida_appt')),
  'frozen_column',
  'a null account on an appointment is frozen too'
);
select throws_ok(
  format($$ update public.appointments set booked_by = %L where id = %L $$, pg_temp.v('livia'), pg_temp.v('cida_appt')),
  'frozen_column',
  'the booker never changes'
);
select throws_ok(
  format($$ update public.appointments set cancel_notice_hours = 1 where id = %L $$, pg_temp.v('cida_appt')),
  'frozen_column',
  'the notice period changes only in the rescheduling by the salon'
);
select lives_ok(
  format($$ select set_config('horelia.salon_action', 'reschedule', true);
            update public.appointments set cancel_notice_hours = 1, fit_in = true where id = %L;
            update public.appointment_items set staff_member_id = %L where appointment_id = %L;
            select set_config('horelia.salon_action', '', true) $$,
         pg_temp.v('cida_appt'), pg_temp.v('ana'), pg_temp.v('cida_appt')),
  'the rescheduling by the salon moves the notice period, the fit-in mark and the professional'
);
select throws_ok(
  format($$ update public.appointment_items set staff_member_id = %L where appointment_id = %L $$, pg_temp.v('bianca'), pg_temp.v('cida_appt')),
  'frozen_column',
  'the professional of a service is frozen out of the rescheduling by the salon'
);
select lives_ok(
  format($$ update public.appointments set staff_note = null where id = %L $$, pg_temp.v('cida_appt')),
  'the internal note may only be erased'
);

-- ---------------------------------------------------------------------------
-- M3: every read of the inventory of R3 with an appointment of a record
-- without an account (and the record of an account, for contrast)
-- ---------------------------------------------------------------------------

insert into v values ('cida2', tests.add_salon_client(pg_temp.v('salon'), 'Joana Prado', '+5543998760002'));
insert into v values ('cida2_appt', tests.add_record_appointment(
  pg_temp.v('cida2'), pg_temp.v('ana'), tests.at(tests.agenda_day(2), '10:00'), null, pg_temp.v('owner'), 'confirmed', 'traz o próprio esmalte'));
insert into v values ('livia_salon_appt', tests.add_record_appointment(
  pg_temp.v('livia_record'), pg_temp.v('bianca'), tests.at(tests.agenda_day(2), '14:00'), null, pg_temp.v('owner')));

select results_eq(
  format($$ select private.client_contact(%L), private.client_contact(%L) $$, pg_temp.v('cida2'), pg_temp.v('livia_record')),
  $$ values ('{"name": "Joana Prado", "whatsapp_e164": "+5543998760002", "has_app": false, "account_deleted": false}'::jsonb,
             '{"name": "Lívia Santos", "whatsapp_e164": "+5543999990000", "has_app": true, "account_deleted": false}'::jsonb) $$,
  'one point of contact: the record without an account, or the account'
);

select tests.act_as(pg_temp.v('owner'));
create temp table agenda on commit drop as
select e from jsonb_array_elements(public.get_salon_agenda(pg_temp.v('salon'), tests.agenda_day(2), 1, null) -> 'entries') as e
where e ->> 'type' = 'appointment';
select results_eq(
  format($$ select e -> 'client', e ->> 'client_id', e ->> 'source', (e ->> 'fit_in')::boolean
            from agenda where e ->> 'appointment_id' = %L $$, pg_temp.v('cida2_appt')),
  format($$ values ('{"name": "Joana Prado", "whatsapp_e164": "+5543998760002", "has_app": false}'::jsonb, %L, 'establishment', false) $$,
         pg_temp.v('cida2')),
  'the agenda shows the time of a record without an account, with the name and the WhatsApp of the record'
);
select is(
  (select e -> 'client' ->> 'has_app' from agenda where e ->> 'appointment_id' = pg_temp.v('livia_salon_appt')::text),
  'true',
  'and the time of an account, with has_app'
);
create temp table detail on commit drop as select public.get_salon_appointment(pg_temp.v('cida2_appt')) as d;
select results_eq(
  $$ select d -> 'appointment' -> 'client' ->> 'name', d -> 'appointment' ->> 'booked_by_name', d -> 'appointment' ->> 'staff_note',
            (d -> 'actions' ->> 'can_open_record')::boolean from detail $$,
  $$ values ('Joana Prado', 'Dona Sem Conta', 'traz o próprio esmalte', true) $$,
  'the detail names the record, who booked and the internal note, and opens the record'
);
select results_eq(
  $$ select (e ->> 'service_id')::uuid from detail, jsonb_array_elements(d -> 'items') as e order by e ->> 'starts_at' $$,
  $$ select service_id from public.appointment_items where appointment_id = pg_temp.v('cida2_appt') order by starts_at $$,
  'each service of the detail brings its service_id, for the Remarcar of the salon'
);
select tests.act_as_postgres();
select tests.claims_as(pg_temp.v('owner'));
select is(
  (private.agenda_conflicts(
     private.agenda_owner_of(pg_temp.v('ana')),
     tstzrange(tests.at(tests.agenda_day(2), '10:00'), tests.at(tests.agenda_day(2), '10:30')), null, true, pg_temp.v('salon'))
   -> 0 ->> 'client_name'),
  'Joana Prado',
  'what stands in the way of a block names the record'
);
select tests.act_as_postgres();

-- The marks: computed for the record without an account (the inner join
-- dropped them), and outside_schedule on a day the salon does not open.
insert into v values ('sunday_appt', tests.add_record_appointment(
  pg_temp.v('cida2'), pg_temp.v('ana'), tests.at(tests.agenda_day(3, 7), '10:00'), null, pg_temp.v('owner')));
select ok(
  private.appointment_flags((select i from public.appointment_items i where i.appointment_id = pg_temp.v('sunday_appt')), now())
    ? 'outside_schedule',
  'a time of a record without an account on a closed day is marked outside_schedule'
);
select is(
  private.appointment_flags((select i from public.appointment_items i where i.appointment_id = pg_temp.v('cida2_appt')), now()),
  '[]'::jsonb,
  'and a regular time of hers has no mark'
);

-- No notice of a client is born without an account, and none becomes a
-- notice of the salon: the reminder, "Horário confirmado" and "cancelado
-- pelo salão".
select is(
  (select count(*)::int from public.notifications n
   where n.appointment_id in (pg_temp.v('cida_appt'), pg_temp.v('cida2_appt'), pg_temp.v('sunday_appt'))
     and (n.audience = 'client' or n.kind in ('appointment_reminder', 'appointment_confirmed'))),
  0,
  'no reminder nor confirmation for a record without an account'
);
select tests.act_as(pg_temp.v('owner'));
select lives_ok(
  format($$ select public.cancel_appointment_by_establishment(%L, 'Salão fechado para reforma') $$, pg_temp.v('sunday_appt')),
  'the salon cancels the time of a record without an account'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.notifications n where n.appointment_id = pg_temp.v('sunday_appt')
     and n.kind in ('appointment_cancelled_by_establishment', 'appointment_reminder')),
  0,
  'no "cancelado pelo salão" without an account, nor for the salon'
);
select is(
  (select count(*)::int from public.notifications n where n.appointment_id = pg_temp.v('livia_salon_appt') and n.kind = 'appointment_reminder'),
  1,
  'the time booked by the salon for an account has its reminder'
);

-- The reads of the client of specs 005 and 007 never find the time of a
-- record without an account; her own card says "Marcado pelo salão".
select tests.act_as(pg_temp.v('livia'));
select throws_ok(
  format($$ select public.get_my_appointment(%L) $$, pg_temp.v('cida2_appt')),
  'P0002', 'not_found',
  'the client never reads the time of a record without an account'
);
select results_eq(
  $$ select count(*)::int, bool_and((x ->> 'booked_by_establishment')::boolean)
     from jsonb_array_elements(public.list_my_appointments('upcoming') -> 'appointments') as x $$,
  $$ values (1, true) $$,
  'her list has only her time, marked as booked by the salon'
);
select ok(
  not (public.get_my_appointment(pg_temp.v('livia_salon_appt')) ? 'staff_note')
    and not (public.get_my_appointment(pg_temp.v('livia_salon_appt')) ? 'booked_by'),
  'the client never reads the internal note nor who booked'
);
select tests.act_as_postgres();

select * from finish();
rollback;
