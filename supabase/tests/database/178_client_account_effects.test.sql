-- What the deletion of an account does with what spec 008 keeps of a person,
-- the owner erasing the data of a record without an account, and the copy
-- of the data (spec 008, M9; US-087; research R15; FR-021, FR-038, FR-039;
-- CLAUDE.md 7.12; SC-008).
begin;

select plan(24);

select tests.create_user('dona@efeitos8.test', 'Dona Efeitos', '17800000-0000-4000-8000-000000000001');
select tests.create_user('carla@efeitos8.test', 'Carla Recepção', '17800000-0000-4000-8000-000000000002');
select tests.create_user('bianca@efeitos8.test', 'Bianca Unhas', '17800000-0000-4000-8000-000000000003');
select tests.create_client('livia@efeitos8.test', 'Lívia Santos', '+5543999990000', '17800000-0000-4000-8000-000000000004');
select tests.create_agenda_salon('17800000-0000-4000-8000-000000000001', '178a0000-0000-4000-8000-00000000000a', 'Studio Bela Flor');
select tests.add_member('178a0000-0000-4000-8000-00000000000a', '17800000-0000-4000-8000-000000000002', 'manager');
select tests.link_staff_login(tests.ref('178a0000-0000-4000-8000-00000000000a', 'bianca'), '17800000-0000-4000-8000-000000000003');

create temp table v (k text primary key, id uuid);
grant all on v to public;
insert into v values
  ('salon', '178a0000-0000-4000-8000-00000000000a'),
  ('owner', '17800000-0000-4000-8000-000000000001'),
  ('manager', '17800000-0000-4000-8000-000000000002'),
  ('bianca_login', '17800000-0000-4000-8000-000000000003'),
  ('livia', '17800000-0000-4000-8000-000000000004'),
  ('ana', tests.ref('178a0000-0000-4000-8000-00000000000a', 'ana')),
  ('bianca', tests.ref('178a0000-0000-4000-8000-00000000000a', 'bianca')),
  ('escova', tests.ref('178a0000-0000-4000-8000-00000000000a', 'escova'));
insert into public.clients (establishment_id, profile_id) values ('178a0000-0000-4000-8000-00000000000a', '17800000-0000-4000-8000-000000000004');
insert into v select 'linked', c.id from public.clients c where c.establishment_id = '178a0000-0000-4000-8000-00000000000a' and c.profile_id = '17800000-0000-4000-8000-000000000004';
insert into v values ('paper', tests.add_salon_client('178a0000-0000-4000-8000-00000000000a', 'Lívia (caderno)', '+5543999990000', null, '17800000-0000-4000-8000-000000000002'));
insert into v values ('cida', tests.add_salon_client('178a0000-0000-4000-8000-00000000000a', 'Dona Cida', '+5543998765432', null, '17800000-0000-4000-8000-000000000002'));
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
create function pg_temp.escova(p_staff text) returns jsonb language sql stable as $$
  select jsonb_build_array(jsonb_build_object('service_id', pg_temp.v('escova'), 'staff_member_id', pg_temp.v(p_staff))) $$;
grant execute on function pg_temp.escova(text) to public;

-- The manager books for Lívia (two times to come, with internal notes) and
-- for Dona Cida (two times to come and one done); notes on the records; a
-- merge request open for Lívia.
select tests.claims_as(pg_temp.v('manager'));
select private.salon_book_at(pg_temp.v('salon'), pg_temp.v('linked'), pg_temp.escova('ana'), null, tests.agenda_day(w), '10:00', true, true,
  gen_random_uuid(), 'Pediu desconto', now()) is not null from generate_series(2, 3) as w;
select private.salon_book_at(pg_temp.v('salon'), pg_temp.v('cida'), pg_temp.escova('ana'), null, tests.agenda_day(w), '15:00', true, true,
  gen_random_uuid(), 'Alergia a esmalte', now()) is not null from generate_series(2, 3) as w;
select public.save_client_note(pg_temp.v('linked'), 'Chega sempre atrasada, marcar com folga.', null) is not null;
select public.save_client_note(pg_temp.v('cida'), 'Gosta de café.', null) is not null;
select public.save_client_note(pg_temp.v('paper'), 'Caderno antigo.', null) is not null;
select private.request_client_merge_at(pg_temp.v('paper'), pg_temp.v('linked'), now()) is not null;
select tests.act_as_postgres();
insert into v select 'done', tests.add_record_appointment(pg_temp.v('cida'), pg_temp.v('bianca'), tests.at(tests.agenda_day(-1), '10:00'), null,
  pg_temp.v('manager'), 'completed', 'Fez as unhas');

-- ---------------------------------------------------------------------------
-- The copy of the data and the summary, before the deletion
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('livia'));
select is(
  (public.get_account_deletion_summary() ->> 'upcoming_appointments')::int,
  2,
  'the summary counts the times the salon booked for her'
);
select tests.act_as_postgres();
create temp table copy on commit drop as select private.account_data_export(pg_temp.v('livia')) as c;
select results_eq(
  $$ select r ->> 'establishment', r ->> 'name', r ->> 'whatsapp_e164', r ->> 'note', (r ->> 'since') is not null, (r ->> 'note_updated_at') is not null
     from copy, jsonb_array_elements(c -> 'salon_records') as r $$,
  $$ values ('Studio Bela Flor', 'Lívia Santos', '+5543999990000', 'Chega sempre atrasada, marcar com folga.', true, true) $$,
  'the copy has her record in the salon: the name and phone the salon sees, since when, the note'
);
select results_eq(
  $$ select count(*)::int, bool_and(a ->> 'source' = 'establishment') from copy, jsonb_array_elements(c -> 'agenda' -> 'appointments') as a $$,
  $$ values (2, true) $$,
  'each appointment of the copy says who booked it'
);
select is(
  (select c::text ~ 'Pediu desconto|caderno|Caderno|Gosta de café|"staff_note":|"booked_by":|"fit_in":' from copy),
  false,
  'never the internal note, nor a record without an account, nor the note of another record'
);

-- ---------------------------------------------------------------------------
-- The deletion of her account
-- ---------------------------------------------------------------------------
select lives_ok($$ select private.erase_account(pg_temp.v('livia'), 'app') $$, 'Lívia deletes her account');
select is(
  (select count(*)::int from public.appointments a where a.client_profile_id = pg_temp.v('livia') and a.status = 'confirmed'),
  0,
  'her times to come, booked by the salon, are cancelled'
);
select is(
  (select count(*)::int from public.appointments a where a.client_profile_id = pg_temp.v('livia') and a.staff_note is not null),
  0,
  'the internal notes of her appointments are gone'
);
select is(
  (select count(*)::int from public.client_notes n where n.client_id = pg_temp.v('linked')),
  0,
  'the note of her record is gone'
);
select is(
  (select count(*)::int from public.client_merge_requests r where r.profile_id = pg_temp.v('livia')),
  0,
  'her merge requests are gone'
);
select results_eq(
  $$ select k ->> 'name', k ->> 'whatsapp_e164', (k ->> 'account_deleted')::boolean from private.client_contact(pg_temp.v('linked')) as k $$,
  $$ values (null::text, null::text, true) $$,
  'her record stays for the numbers of the salon, without name nor contact'
);
select results_eq(
  $$ select c.full_name, (select n.body from public.client_notes n where n.client_id = c.id) from public.clients c where c.id = pg_temp.v('paper') $$,
  $$ values ('Lívia (caderno)', 'Caderno antigo.') $$,
  'a record without an account is not touched'
);
select tests.act_as(pg_temp.v('owner'));
select is(
  (select count(*)::int from jsonb_array_elements(public.list_salon_clients(pg_temp.v('salon')) -> 'items') as x
   where x ->> 'client_id' = pg_temp.v('linked')::text),
  0,
  'and her record leaves the list'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.notifications n where n.recipient_profile_id = pg_temp.v('livia'))
  + (select count(*)::int from public.audit_log l where coalesce(l.new_data::text, '') || coalesce(l.old_data::text, '') ~ 'Lívia Santos|99990000|atrasada'),
  0,
  'no name, phone or note of hers is left in a notice or in the history (SC-008)'
);

-- ---------------------------------------------------------------------------
-- The owner erases the data of a record without an account
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('manager'));
select is(tests.error_message(format('select public.erase_salon_client(%L)', pg_temp.v('cida'))), 'forbidden', 'the manager does not erase a record');
select tests.act_as(pg_temp.v('bianca_login'));
select is(tests.error_message(format('select public.erase_salon_client(%L)', pg_temp.v('cida'))), 'forbidden', 'nor the professional');
select tests.act_as(pg_temp.v('owner'));
select is(tests.error_message(format('select public.erase_salon_client(%L)', pg_temp.v('linked'))), 'client_has_account',
  'a record with an account is not erased by the salon');
select is(public.erase_salon_client(pg_temp.v('cida')), '{"cancelled_appointments": 2}'::jsonb, 'the owner erases Dona Cida: two times to come cancelled');
select tests.act_as_postgres();
select results_eq(
  $$ select c.full_name, c.phone_e164, c.erased_by, (select count(*)::int from public.client_notes n where n.client_id = c.id)
     from public.clients c where c.id = pg_temp.v('cida') $$,
  $$ values (null::text, null::text, pg_temp.v('owner'), 0) $$,
  'the record keeps no name, phone nor note'
);
select results_eq(
  $$ select a.status::text, a.staff_note, count(*)::int from public.appointments a where a.client_id = pg_temp.v('cida')
     group by 1, 2 order by 1 $$,
  $$ values ('cancelled_by_establishment', null::text, 2), ('completed', null::text, 1) $$,
  'the times to come cancelled, what was done stays, without the internal notes'
);
select results_eq(
  $$ select distinct l.reason, l.actor_capacity from public.audit_log l
     where l.action = 'appointment.status_changed' and l.new_data ->> 'status' = 'cancelled_by_establishment'
       and l.record_id in (select a.id from public.appointments a where a.client_id = pg_temp.v('cida')) $$,
  $$ values ('client_data_erased', 'owner') $$,
  'cancelled by the owner with the reason client_data_erased'
);
select is(
  (select count(*)::int from public.notifications n where n.appointment_id in (select a.id from public.appointments a where a.client_id = pg_temp.v('cida'))),
  0,
  'nobody is told'
);
select tests.act_as(pg_temp.v('owner'));
select results_eq(
  format($$ select tests.error_message(format('select public.erase_salon_client(%%L)', %L)),
                   (select count(*)::int from jsonb_array_elements(public.list_salon_clients(%L, 'cida') -> 'items')) $$,
         pg_temp.v('cida'), pg_temp.v('salon')),
  $$ values ('client_unavailable', 0) $$,
  'erased once, out of the list and the search'
);
select tests.act_as_postgres();

-- The deletion of the account of someone of the team forgets who booked,
-- created and wrote.
select lives_ok($$ select private.erase_account(pg_temp.v('manager'), 'app') $$, 'the manager deletes her account');
select is(
  (select count(*)::int from public.appointments a where a.booked_by = pg_temp.v('manager'))
  + (select count(*)::int from public.clients c where c.created_by = pg_temp.v('manager') or c.erased_by = pg_temp.v('manager'))
  + (select count(*)::int from public.client_notes n where n.updated_by = pg_temp.v('manager'))
  + (select count(*)::int from public.client_merge_requests r where r.requested_by = pg_temp.v('manager')),
  0,
  'no pointer of spec 008 to her is left'
);

select * from finish();
rollback;
