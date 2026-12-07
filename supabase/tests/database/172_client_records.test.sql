-- The client record in Negócios (spec 008, M4; US-084, US-081; research
-- R11, R14, R16): the list, its order, cursor and search; what the
-- professional sees; the record with its numbers and the merge block;
-- creating a record (an existing phone leads to the record, answer P3A for
-- the professional, never an account looked up: SC-006); correcting it; a
-- closed salon only reads; one history record per action, with the names of
-- the fields only (SC-007).
begin;

select plan(41);

select tests.create_user('dona@fichas.test', 'Dona Fichas', '17200000-0000-4000-8000-000000000001');
select tests.create_user('carla@fichas.test', 'Carla Recepção', '17200000-0000-4000-8000-000000000002');
select tests.create_user('bianca@fichas.test', 'Bianca Unhas', '17200000-0000-4000-8000-000000000003');
select tests.create_user('juliana@fichas.test', 'Juliana Cabelo', '17200000-0000-4000-8000-000000000004');
select tests.create_client('livia@fichas.test', 'Lívia Santos', '+5543999990000', '17200000-0000-4000-8000-000000000005');
select tests.create_client('marta@fichas.test', 'Marta Lima', '+5543999990001', '17200000-0000-4000-8000-000000000006');
select tests.create_user('dona2@fichas.test', 'Dona Outra', '17200000-0000-4000-8000-000000000007');
select tests.create_client('rita@fichas.test', 'Rita Gomes', '+5543999990002', '17200000-0000-4000-8000-000000000008');
select tests.create_agenda_salon('17200000-0000-4000-8000-000000000001', '172a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('17200000-0000-4000-8000-000000000007', '172b0000-0000-4000-8000-00000000000b', 'Espaço Outro');
select tests.add_member('172a0000-0000-4000-8000-00000000000a', '17200000-0000-4000-8000-000000000002', 'manager');
select tests.link_staff_login(tests.ref('172a0000-0000-4000-8000-00000000000a', 'bianca'), '17200000-0000-4000-8000-000000000003');
select tests.link_staff_login(tests.ref('172a0000-0000-4000-8000-00000000000a', 'juliana'), '17200000-0000-4000-8000-000000000004');

create temp table v (k text primary key, id uuid);
grant all on v to public;
insert into v values
  ('salon', '172a0000-0000-4000-8000-00000000000a'),
  ('other', '172b0000-0000-4000-8000-00000000000b'),
  ('owner', '17200000-0000-4000-8000-000000000001'),
  ('manager', '17200000-0000-4000-8000-000000000002'),
  ('bianca_login', '17200000-0000-4000-8000-000000000003'),
  ('juliana_login', '17200000-0000-4000-8000-000000000004'),
  ('livia', '17200000-0000-4000-8000-000000000005'),
  ('rita', '17200000-0000-4000-8000-000000000008'),
  ('bianca', tests.ref('172a0000-0000-4000-8000-00000000000a', 'bianca')),
  ('ana', tests.ref('172a0000-0000-4000-8000-00000000000a', 'ana')),
  ('juliana', tests.ref('172a0000-0000-4000-8000-00000000000a', 'juliana'));
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;

-- The records: Dona Cida without an account (two visits and a no show with
-- Bianca, one time to come with Ana); Lívia with an account (one visit with
-- Ana, two weeks ago); Zélia and Ana Paula Rocha without a visit; Rita with an
-- account deleted; one erased and one merged; and one record of another
-- salon.
insert into v values ('cida', tests.add_salon_client(pg_temp.v('salon'), 'Dona Cida', '+5543998765432', null, pg_temp.v('owner')));
select tests.add_record_appointment(pg_temp.v('cida'), pg_temp.v('bianca'), tests.at(tests.agenda_day(-3), '10:00'), null, pg_temp.v('owner'), 'completed');
select tests.add_record_appointment(pg_temp.v('cida'), pg_temp.v('bianca'), tests.at(tests.agenda_day(-2), '10:00'), null, pg_temp.v('owner'), 'no_show');
select tests.add_record_appointment(pg_temp.v('cida'), pg_temp.v('bianca'), tests.at(tests.agenda_day(-1), '10:00'), null, pg_temp.v('owner'), 'completed');
select tests.add_record_appointment(pg_temp.v('cida'), pg_temp.v('ana'), tests.at(tests.agenda_day(1), '10:00'), null, pg_temp.v('owner'));
select tests.add_appointment(pg_temp.v('livia'), pg_temp.v('ana'), tests.at(tests.agenda_day(-2), '15:00'), null, null, 'completed');
insert into v select 'livia_record', c.id from public.clients c where c.establishment_id = pg_temp.v('salon') and c.profile_id = pg_temp.v('livia');
insert into v values ('zelia', tests.add_salon_client(pg_temp.v('salon'), 'Zélia Prado', '+5543998760001'));
insert into v values ('rocha', tests.add_salon_client(pg_temp.v('salon'), 'Ana Paula Rocha', '+351912345678'));
select tests.add_appointment(pg_temp.v('rita'), pg_temp.v('ana'), tests.at(tests.agenda_day(-2), '17:00'), null, null, 'completed');
insert into v select 'rita_record', c.id from public.clients c where c.establishment_id = pg_temp.v('salon') and c.profile_id = pg_temp.v('rita');
update public.profiles set full_name = null, phone_e164 = null, deleted_at = now() where id = pg_temp.v('rita');
insert into v values ('gone', tests.add_salon_client(pg_temp.v('salon'), 'Cliente Apagada', '+5543998760003'));
update public.clients set full_name = null, phone_e164 = null, erased_at = now(), erased_by = pg_temp.v('owner') where id = pg_temp.v('gone');
insert into v values ('merged', tests.add_salon_client(pg_temp.v('salon'), 'Cliente Juntada', '+5543998760004'));
update public.clients set full_name = null, phone_e164 = null, merged_into_client_id = pg_temp.v('livia_record') where id = pg_temp.v('merged');
insert into v values ('foreign', tests.add_salon_client(pg_temp.v('other'), 'Dona Cida', '+5543998765432'));

-- ---------------------------------------------------------------------------
-- The list
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('owner'));
select results_eq(
  format($$ select x ->> 'name' from jsonb_array_elements(public.list_salon_clients(%L) -> 'items') as x $$, pg_temp.v('salon')),
  $$ values ('Dona Cida'), ('Lívia Santos'), ('Ana Paula Rocha'), ('Zélia Prado') $$,
  'the last visit first, without a visit at the end by name; erased, merged and deleted accounts out'
);
select results_eq(
  format($$ select x ->> 'client_id', (x ->> 'has_app')::boolean, x ->> 'whatsapp_e164', (x ->> 'last_visit_at')::timestamptz
            from jsonb_array_elements(public.list_salon_clients(%L) -> 'items') as x limit 2 $$, pg_temp.v('salon')),
  format($$ values (%L, false, '+5543998765432', %L::timestamptz), (%L, true, '+5543999990000', %L::timestamptz) $$,
         pg_temp.v('cida'), tests.at(tests.agenda_day(-1), '10:00'), pg_temp.v('livia_record'), tests.at(tests.agenda_day(-2), '15:00')),
  'each item with the contact, has_app and the last visit'
);
create temp table pages on commit drop as select public.list_salon_clients(pg_temp.v('salon'), null, null, 3) as p1;
grant select on pages to public;
select results_eq(
  format($$ select x ->> 'name' from jsonb_array_elements(public.list_salon_clients(%L, null, (select p1 -> 'next_cursor' from pages), 3) -> 'items') as x $$,
         pg_temp.v('salon')),
  $$ values ('Zélia Prado') $$,
  'the cursor continues where the page stopped, without repeating'
);
select is(
  (select jsonb_array_length(p1 -> 'items') from pages),
  3,
  'a page has the size asked'
);
select results_eq(
  format($$ select (select string_agg(x ->> 'name', ',') from jsonb_array_elements(public.list_salon_clients(%L, q) -> 'items') as x)
            from unnest(array['cida', 'CÍDA', '98765', '351 912', 'z']) as q $$, pg_temp.v('salon')),
  $$ values ('Dona Cida'), ('Dona Cida'), ('Dona Cida'), ('Ana Paula Rocha'), ('Dona Cida,Lívia Santos,Ana Paula Rocha,Zélia Prado') $$,
  'search by a piece of the name without accents and capitals, or by digits of the phone; 1 character is ignored'
);
select results_eq(
  format($$ select tests.error_message(format('select public.list_salon_clients(%%L, %%L, %%L, %%s)', %L, q, c, l))
            from (values (null, null, 0), (null, null, 51), (repeat('a', 101), null, 30), (null, '{"client_id": "x"}', 30),
                         (null, '[1]', 30)) as t (q, c, l) $$, pg_temp.v('salon')),
  $$ values ('invalid_request'), ('invalid_request'), ('invalid_request'), ('invalid_request'), ('invalid_request') $$,
  'a size out of 1 to 50, a long search and a malformed cursor are refused'
);
select is(
  tests.error_message(format('select public.list_salon_clients(%L)', pg_temp.v('other'))),
  'forbidden',
  'the list of another salon is refused'
);

-- ---------------------------------------------------------------------------
-- The professional sees only the records of her clients
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('bianca_login'));
select results_eq(
  format($$ select x ->> 'name', (x ->> 'possible_duplicate')::boolean from jsonb_array_elements(public.list_salon_clients(%L) -> 'items') as x $$,
         pg_temp.v('salon')),
  $$ values ('Dona Cida', false) $$,
  'the professional lists only the records with a service of hers'
);
create temp table prof on commit drop as select public.get_salon_client(pg_temp.v('cida')) as r;
grant select on prof to public;
select results_eq(
  $$ select r -> 'stats', jsonb_array_length(r -> 'appointments'), r -> 'merge', r -> 'actions' from prof $$,
  $$ values ('{"completed": 2, "no_show": 1, "cancelled_by_client": 0, "cancelled_by_establishment": 0}'::jsonb
               || jsonb_build_object('last_visit_at', tests.at(tests.agenda_day(-1), '10:00')),
             3, 'null'::jsonb,
             '{"can_book": true, "can_edit_contact": false, "can_edit_note": true, "can_request_merge": false, "can_erase": false, "upcoming_count": 0}'::jsonb) $$,
  'her numbers and history are of her services only; no merge; she can neither correct, ask a merge nor erase'
);
select results_eq(
  format($$ select tests.error_message(format('select public.get_salon_client(%%L)', x))
            from unnest(array[%L, %L, gen_random_uuid()::text]) as x $$, pg_temp.v('livia_record'), pg_temp.v('foreign')),
  $$ values ('not_found'), ('not_found'), ('not_found') $$,
  'a record out of her reach, of another salon and unknown answer the same not_found'
);

-- ---------------------------------------------------------------------------
-- The record as the owner sees it
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('owner'));
create temp table own on commit drop as select public.get_salon_client(pg_temp.v('cida')) as r;
grant select on own to public;
select results_eq(
  $$ select r -> 'client' ->> 'name', (r -> 'client' ->> 'has_app')::boolean, r -> 'stats' ->> 'completed', jsonb_array_length(r -> 'appointments'),
            r -> 'appointments' -> 0 ->> 'source', r -> 'note', r ->> 'next_before', r -> 'merge' ->> 'state' from own $$,
  $$ values ('Dona Cida', false, '2', 4, 'establishment', 'null'::jsonb, null::text, 'none') $$,
  'the owner reads the record, its numbers and its whole history, newest first'
);
select is(
  (select r -> 'actions' from own),
  '{"can_book": true, "can_edit_contact": true, "can_edit_note": true, "can_request_merge": false, "can_erase": true, "upcoming_count": 1}'::jsonb,
  'the owner may book, correct, note and erase it; one time to come'
);
select is(
  public.get_salon_client(pg_temp.v('merged')),
  jsonb_build_object('merged_into_client_id', pg_temp.v('livia_record')),
  'a merged record answers the record it went to'
);
select is(
  tests.error_message(format('select public.get_salon_client(%L)', pg_temp.v('gone'))),
  'client_unavailable',
  'an erased record answers client_unavailable'
);
select results_eq(
  format($$ select r -> 'client' ->> 'name', (r -> 'client' ->> 'account_deleted')::boolean, (r -> 'actions' ->> 'can_book')::boolean,
                   (r -> 'actions' ->> 'can_edit_note')::boolean
            from (select public.get_salon_client(%L) as r) as x $$, pg_temp.v('rita_record')),
  $$ values (null::text, true, false, false) $$,
  'the record of a deleted account has no name nor contact, and nothing to do'
);

-- The history in pages of 50.
select tests.act_as_postgres();
select tests.add_record_appointment(pg_temp.v('zelia'), pg_temp.v('juliana'),
  tests.at(tests.agenda_day(-10) - d, '09:00'), null, pg_temp.v('owner'), 'completed')
from generate_series(1, 51) as d;
select tests.act_as(pg_temp.v('owner'));
create temp table hist on commit drop as select public.get_salon_client(pg_temp.v('zelia')) as r;
grant select on hist to public;
select results_eq(
  format($$ select jsonb_array_length(r -> 'appointments'), (r ->> 'next_before')::timestamptz,
                   jsonb_array_length(public.get_salon_client(%L, (r ->> 'next_before')::timestamptz) -> 'appointments')
            from hist $$, pg_temp.v('zelia')),
  format($$ values (50, %L::timestamptz, 1) $$, tests.at(tests.agenda_day(-10) - 50, '09:00')),
  'the history comes 50 at a time, the next page before the last one shown'
);

-- The suggested pair (choice 3): a record without an account with the phone
-- of an account that has a record in the salon.
select tests.act_as_postgres();
insert into v values ('livia_paper', tests.add_salon_client(pg_temp.v('salon'), 'Lívia (caderno)', '+5543999990000'));
select tests.act_as(pg_temp.v('owner'));
select results_eq(
  format($$ select x ->> 'client_id', (x ->> 'possible_duplicate')::boolean
            from jsonb_array_elements(public.list_salon_clients(%L, 'lívia') -> 'items') as x order by 1 $$, pg_temp.v('salon')),
  format($$ select * from (values (%L, true), (%L, true)) as t order by 1 $$, pg_temp.v('livia_record'), pg_temp.v('livia_paper')),
  'both records of the suggested pair are marked possible duplicates'
);
select results_eq(
  format($$ select r -> 'merge' ->> 'state', r -> 'merge' ->> 'other_client_id', r -> 'merge' ->> 'other_name',
                   (r -> 'actions' ->> 'can_request_merge')::boolean
            from (select public.get_salon_client(%L) as r) as x $$, pg_temp.v('livia_paper')),
  format($$ values ('suggested', %L, 'Lívia Santos', true) $$, pg_temp.v('livia_record')),
  'the record shows the pair suggested and may ask the merge'
);
select tests.act_as(pg_temp.v('manager'));
select is(
  public.get_salon_client(pg_temp.v('livia_record')) -> 'merge' ->> 'other_client_id',
  pg_temp.v('livia_paper')::text,
  'the manager sees the pair from the record of the account too'
);

-- ---------------------------------------------------------------------------
-- Creating a record
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('manager'));
create temp table created on commit drop as
select public.create_salon_client(pg_temp.v('salon'), '  Joana Prado  ', '+5543998760010') as r;
grant select on created to public;
select results_eq(
  $$ select r -> 'client' ->> 'name', r -> 'client' ->> 'whatsapp_e164', (r -> 'client' ->> 'has_app')::boolean, (r ->> 'existing')::boolean from created $$,
  $$ values ('Joana Prado', '+5543998760010', false, false) $$,
  'the manager creates a record without an account, the name trimmed'
);
select results_eq(
  format($$ select r -> 'client' ->> 'id', (r ->> 'existing')::boolean, (select count(*)::int from public.clients c
              where c.establishment_id = %L and c.phone_e164 = '+5543998760010')
            from (select public.create_salon_client(%L, 'Joana P.', '+5543998760010') as r) as x $$,
         pg_temp.v('salon'), pg_temp.v('salon')),
  $$ select r -> 'client' ->> 'id', true, 1 from created $$,
  'a phone already in a record answers that record and writes nothing'
);
select results_eq(
  format($$ select r -> 'client' ->> 'id', (r -> 'client' ->> 'has_app')::boolean, (r ->> 'existing')::boolean
            from (select public.create_salon_client(%L, 'Lívia S.', '+5543999990000') as r) as x $$, pg_temp.v('salon')),
  format($$ values (%L, false, true) $$, pg_temp.v('livia_paper')),
  'the record without an account of the phone comes first'
);
-- SC-006: the phone of an account that never booked here answers as any
-- phone (a new record without an account), never revealing the account.
select results_eq(
  format($$ select (r ->> 'existing')::boolean, (r -> 'client' ->> 'has_app')::boolean, r -> 'client' ->> 'name',
                   array(select jsonb_object_keys(r -> 'client') order by 1)
            from (select public.create_salon_client(%L, 'Marta', p) as r from unnest(array['+5543999990001', '+5543998760011']) as p) as x $$,
         pg_temp.v('salon')),
  $$ values (false, false, 'Marta', array['has_app', 'id', 'name', 'whatsapp_e164']),
            (false, false, 'Marta', array['has_app', 'id', 'name', 'whatsapp_e164']) $$,
  'the phone of an account that never booked in the salon answers exactly as any phone (SC-006)'
);
select results_eq(
  format($$ select tests.error_message(format('select public.create_salon_client(%%L, %%L, %%L)', %L, n, p))
            from (values ('', '+5543998760012'), (repeat('a', 81), '+5543998760012'), ('Nome', '+554333334444'),
                         ('Nome', '43998760012'), ('Nome', repeat('9', 40))) as t (n, p) $$, pg_temp.v('salon')),
  $$ values ('invalid_client_name'), ('invalid_client_name'), ('invalid_phone'), ('invalid_phone'), ('invalid_phone') $$,
  'an empty or long name and a phone out of shape are refused'
);
select is(
  tests.error_message(format('select public.create_salon_client(%L, %L, %L)', pg_temp.v('other'), 'Nome', '+5543998760012')),
  'forbidden',
  'nobody creates a record in another salon'
);

-- Answer P3A: Juliana, who never attended Dona Cida, is led to her record
-- with the name only; after she books, the record is hers (choice 4).
select tests.act_as(pg_temp.v('juliana_login'));
select is(
  public.create_salon_client(pg_temp.v('salon'), 'Cida', '+5543998765432'),
  jsonb_build_object('client', jsonb_build_object('id', pg_temp.v('cida'), 'name', 'Dona Cida'), 'existing', true),
  'the professional who does not see the record gets only its id and name (P3A)'
);
select is(
  (public.create_salon_client(pg_temp.v('salon'), 'Zélia', '+5543998760001') -> 'client') ? 'whatsapp_e164',
  true,
  'and the whole record when it is of one of her clients'
);

-- ---------------------------------------------------------------------------
-- Correcting a record
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('manager'));
select results_eq(
  format($$ select r -> 'client' ->> 'name', r -> 'client' ->> 'whatsapp_e164'
            from (select public.update_salon_client(%L, 'Aparecida Souza', '+5543998765400') as r) as x $$, pg_temp.v('cida')),
  $$ values ('Aparecida Souza', '+5543998765400') $$,
  'the manager corrects the name and the phone of a record without an account'
);
select is(
  tests.error_message(format('select public.update_salon_client(%L, %L, %L)', pg_temp.v('livia_record'), 'Lívia', '+5543999990000')),
  'client_has_account',
  'a record with an account is not corrected by the salon'
);
select results_eq(
  format($$ select tests.error_message(q), tests.error_detail(q)::jsonb
            from (select format('select public.update_salon_client(%%L, %%L, %%L)', %L, 'Aparecida', '+5543998760001') as q) as x $$,
         pg_temp.v('cida')),
  format($$ values ('phone_in_use', jsonb_build_object('client_id', %L, 'name', 'Zélia Prado')) $$, pg_temp.v('zelia')),
  'a phone of another record is refused, naming that record'
);
select results_eq(
  format($$ select tests.error_message(format('select public.update_salon_client(%%L, %%L, %%L)', c, n, p))
            from (values (%L, '', '+5543998765400'), (%L, 'Nome', '123'), (%L, 'Nome', '+5543998760020'), (%L, 'Nome', '+5543998760021')) as t (c, n, p) $$,
         pg_temp.v('cida'), pg_temp.v('cida'), pg_temp.v('gone'), pg_temp.v('foreign')),
  $$ values ('invalid_client_name'), ('invalid_phone'), ('client_unavailable'), ('not_found') $$,
  'a bad name, a bad phone, an erased record and a record of another salon are refused'
);
select tests.act_as(pg_temp.v('bianca_login'));
select is(
  tests.error_message(format('select public.update_salon_client(%L, %L, %L)', pg_temp.v('cida'), 'Cida', '+5543998765400')),
  'forbidden',
  'the professional does not correct a record'
);

-- One history record per creation and correction, as the role, with the
-- names of the fields only (SC-007).
select tests.act_as_postgres();
select results_eq(
  format($$ select action, actor_capacity, new_data from public.audit_log
            where record_id = %L and action like 'client.%%' order by created_at, action $$, (select (r -> 'client' ->> 'id')::uuid from created)),
  $$ values ('client.created', 'manager', '{"fields": ["full_name", "phone_e164"]}'::jsonb) $$,
  'creating writes one record as the manager, without the name nor the phone'
);
select results_eq(
  format($$ select action, actor_capacity, new_data from public.audit_log
            where record_id = %L and action = 'client.updated' $$, pg_temp.v('cida')),
  $$ values ('client.updated', 'manager', '{"fields": ["full_name", "phone_e164"]}'::jsonb) $$,
  'correcting writes one record with the fields that changed'
);
select is(
  (select count(*)::int from public.audit_log a where a.table_name = 'clients'
     and (a.new_data::text ~ 'Aparecida|Joana|99876|98760' or coalesce(a.old_data::text, '') ~ 'Aparecida|Joana|99876|98760')),
  0,
  'no name nor phone in the history'
);

-- ---------------------------------------------------------------------------
-- Finding B1 of the security review (20261204121000): a cancelled
-- appointment opens no record. Juliana, who never attended Dona Cida, fits
-- her in on her own agenda: she sees the record and its note; she cancels
-- it: she loses the record, the note and the list again, and only the id and
-- the name come back from her phone (P3A).
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('owner'));
select public.save_client_note(pg_temp.v('cida'), 'Nota sigilosa da dona', null) is not null;
select tests.act_as_postgres();
select tests.claims_as(pg_temp.v('juliana_login'));
insert into v select 'b1_fit', (private.salon_book_at(pg_temp.v('salon'), pg_temp.v('cida'),
  jsonb_build_array(jsonb_build_object('service_id', tests.ref(pg_temp.v('salon'), 'escova'), 'staff_member_id', pg_temp.v('juliana'))),
  null, tests.agenda_day(5), '07:00', true, true, gen_random_uuid(), null, now()) -> 'appointment' ->> 'id')::uuid;
select tests.act_as(pg_temp.v('juliana_login'));
select results_eq(
  format($$ select public.get_salon_client(%L) -> 'note' ->> 'body',
                   (select count(*)::int from jsonb_array_elements(public.list_salon_clients(%L) -> 'items') as x where x ->> 'client_id' = %L) $$,
         pg_temp.v('cida'), pg_temp.v('salon'), pg_temp.v('cida')),
  $$ values ('Nota sigilosa da dona', 1) $$,
  'B1: with a time of hers to come, the professional sees the record, its note and the list entry'
);
select public.cancel_appointment_by_establishment(pg_temp.v('b1_fit'), 'Encaixe desfeito') is not null;
select results_eq(
  format($$ select tests.error_message(format('select public.get_salon_client(%%L)', %L)),
                   tests.error_message(format('select public.save_client_note(%%L, %%L, null)', %L, 'Outra')),
                   (select count(*)::int from jsonb_array_elements(public.list_salon_clients(%L) -> 'items') as x where x ->> 'client_id' = %L),
                   (select count(*)::int from public.clients c where c.id = %L) $$,
         pg_temp.v('cida'), pg_temp.v('cida'), pg_temp.v('salon'), pg_temp.v('cida'), pg_temp.v('cida')),
  $$ values ('not_found', 'not_found', 0, 0) $$,
  'B1: once she cancels it, the record, the note, the list entry and the row of the Data API are gone for her'
);
select is(
  public.create_salon_client(pg_temp.v('salon'), 'Cida', '+5543998765400'),
  jsonb_build_object('client', jsonb_build_object('id', pg_temp.v('cida'), 'name', 'Aparecida Souza'), 'existing', true),
  'B1: her phone gives back only the id and the name again (P3A)'
);
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- A closed salon only reads (research R19)
-- ---------------------------------------------------------------------------
select tests.set_establishment_status(pg_temp.v('salon'), 'closed');
select tests.act_as(pg_temp.v('owner'));
select results_eq(
  format($$ select tests.error_message(format('select public.create_salon_client(%%L, %%L, %%L)', %L, 'Nova', '+5543998760030')),
                   tests.error_message(format('select public.update_salon_client(%%L, %%L, %%L)', %L, 'Cida', '+5543998765401')) $$,
         pg_temp.v('salon'), pg_temp.v('cida')),
  $$ values ('establishment_closed', 'establishment_closed') $$,
  'a closed salon creates and corrects nothing'
);
select results_eq(
  format($$ select r -> 'client' ->> 'name', (r -> 'actions' ->> 'can_edit_contact')::boolean, (r -> 'actions' ->> 'can_edit_note')::boolean,
                   (r -> 'actions' ->> 'can_book')::boolean, (r -> 'actions' ->> 'can_erase')::boolean
            from (select public.get_salon_client(%L) as r) as x $$, pg_temp.v('cida')),
  $$ values ('Aparecida Souza', false, false, false, false) $$,
  'and still reads its records, with nothing to do'
);
select is(
  jsonb_array_length(public.list_salon_clients(pg_temp.v('salon')) -> 'items') > 0,
  true,
  'and its list'
);
select tests.act_as_postgres();

select * from finish();
rollback;
