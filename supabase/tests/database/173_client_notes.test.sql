-- The note of the salon on a record (spec 008, M4; US-084, FR-020, FR-034):
-- saving over the version read, empty erases it, the limit, note_changed
-- with the current version, who may write it, the text never in the
-- history, and the table out of the API.
begin;

select plan(16);

select tests.create_user('dona@notas.test', 'Dona Notas', '17300000-0000-4000-8000-000000000001');
select tests.create_user('carla@notas.test', 'Carla Recepção', '17300000-0000-4000-8000-000000000002');
select tests.create_user('bianca@notas.test', 'Bianca Unhas', '17300000-0000-4000-8000-000000000003');
select tests.create_user('juliana@notas.test', 'Juliana Cabelo', '17300000-0000-4000-8000-000000000004');
select tests.create_agenda_salon('17300000-0000-4000-8000-000000000001', '173a0000-0000-4000-8000-00000000000a');
select tests.add_member('173a0000-0000-4000-8000-00000000000a', '17300000-0000-4000-8000-000000000002', 'manager');
select tests.link_staff_login(tests.ref('173a0000-0000-4000-8000-00000000000a', 'bianca'), '17300000-0000-4000-8000-000000000003');
select tests.link_staff_login(tests.ref('173a0000-0000-4000-8000-00000000000a', 'juliana'), '17300000-0000-4000-8000-000000000004');

create temp table v (k text primary key, id uuid);
grant all on v to public;
insert into v values
  ('salon', '173a0000-0000-4000-8000-00000000000a'),
  ('owner', '17300000-0000-4000-8000-000000000001'),
  ('manager', '17300000-0000-4000-8000-000000000002'),
  ('bianca_login', '17300000-0000-4000-8000-000000000003'),
  ('juliana_login', '17300000-0000-4000-8000-000000000004');
insert into v values ('cida', tests.add_salon_client('173a0000-0000-4000-8000-00000000000a', 'Dona Cida', '+5543998765432'));
select tests.add_record_appointment((select id from v where k = 'cida'), tests.ref('173a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(tests.agenda_day(-1), '10:00'), null, '17300000-0000-4000-8000-000000000001', 'completed');
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
create temp table saved (n int primary key, r jsonb);
grant all on saved to public;

select tests.act_as(pg_temp.v('manager'));
insert into saved values (1, public.save_client_note(pg_temp.v('cida'), '  Prefere esmalte claro.  ', null));
select results_eq(
  $$ select r -> 'note' ->> 'body', r -> 'note' ->> 'updated_by_name', (r -> 'note' ->> 'updated_at') is not null from saved where n = 1 $$,
  $$ values ('Prefere esmalte claro.', 'Carla Recepção', true) $$,
  'the manager writes the first note (no version read), trimmed'
);
select results_eq(
  format($$ select tests.error_message(q), tests.error_detail(q)::jsonb -> 'body'
            from (select format('select public.save_client_note(%%L, %%L, null)', %L, 'Outra coisa') as q) as x $$, pg_temp.v('cida')),
  $$ values ('note_changed', '"Prefere esmalte claro."'::jsonb) $$,
  'saving over an old version is refused with the current one'
);

select tests.act_as(pg_temp.v('bianca_login'));
insert into saved values (2, public.save_client_note(pg_temp.v('cida'), 'Prefere esmalte claro. Chega 10 minutos antes.',
  (select (r -> 'note' ->> 'updated_at')::timestamptz from saved where n = 1)));
select results_eq(
  $$ select r -> 'note' ->> 'body', r -> 'note' ->> 'updated_by_name' from saved where n = 2 $$,
  $$ values ('Prefere esmalte claro. Chega 10 minutos antes.', 'Bianca Unhas') $$,
  'the professional writes over the version she read, on the record of her client (choice 4)'
);
select is(
  public.get_salon_client(pg_temp.v('cida')) -> 'note' ->> 'body',
  'Prefere esmalte claro. Chega 10 minutos antes.',
  'the record shows the note saved'
);
select results_eq(
  format($$ select tests.error_message(q), tests.error_detail(q)
            from (select format('select public.save_client_note(%%L, %%L, null)', %L, repeat('a', 501)) as q) as x $$, pg_temp.v('cida')),
  $$ values ('note_too_long', '500') $$,
  'a note over 500 characters is refused, with the limit'
);
select lives_ok(
  format($$ select public.save_client_note(%L, %L, %L) $$, pg_temp.v('cida'), repeat('b', 500),
         (select (r -> 'note' ->> 'updated_at')::timestamptz from saved where n = 2)),
  'up to 500 characters'
);

select tests.act_as(pg_temp.v('juliana_login'));
select is(
  tests.error_message(format('select public.save_client_note(%L, %L, null)', pg_temp.v('cida'), 'Juliana escreve')),
  'not_found',
  'a professional who never attended her does not reach the record'
);

select tests.act_as(pg_temp.v('owner'));
select is(
  public.save_client_note(pg_temp.v('cida'), '   ', (public.get_salon_client(pg_temp.v('cida')) -> 'note' ->> 'updated_at')::timestamptz),
  '{"note": null}'::jsonb,
  'saving empty erases the note'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.client_notes where client_id = pg_temp.v('cida')),
  0,
  'and the row is gone'
);
select tests.act_as(pg_temp.v('owner'));
select is(
  tests.error_message(format('select public.save_client_note(%L, %L, now())', pg_temp.v('cida'), 'Nova')),
  'note_changed',
  'a version when there is none is refused too'
);
select is(
  tests.error_detail(format('select public.save_client_note(%L, %L, now())', pg_temp.v('cida'), 'Nova')),
  'null',
  'with no current note'
);

-- The history: one record per change, never the text (FR-031).
select tests.act_as_postgres();
select bag_eq(
  format($$ select action, actor_capacity, new_data from public.audit_log where record_id = %L and action = 'client.note_changed' $$,
         pg_temp.v('cida')),
  $$ values ('client.note_changed', 'manager', '{"fields": ["note"], "deleted": false}'::jsonb),
            ('client.note_changed', 'professional', '{"fields": ["note"], "deleted": false}'::jsonb),
            ('client.note_changed', 'professional', '{"fields": ["note"], "deleted": false}'::jsonb),
            ('client.note_changed', 'owner', '{"fields": ["note"], "deleted": true}'::jsonb) $$,
  'one record per change, as the role, without the text'
);
select is(
  (select count(*)::int from public.audit_log a where coalesce(a.new_data::text, '') ~ 'esmalte|bbbb' or coalesce(a.old_data::text, '') ~ 'esmalte|bbbb'),
  0,
  'the text of the note never goes to the history'
);

-- The table is out of the API: only the functions read and write it.
select tests.act_as(pg_temp.v('owner'));
select throws_ok($$ select * from public.client_notes $$, '42501', null, 'the owner does not read client_notes directly');
select throws_ok(
  format($$ insert into public.client_notes (client_id, establishment_id, body) values (%L, %L, 'x') $$, pg_temp.v('cida'), pg_temp.v('salon')),
  '42501', null,
  'nor writes it'
);

-- A closed salon writes no note.
select tests.act_as_postgres();
select tests.set_establishment_status(pg_temp.v('salon'), 'closed');
select tests.act_as(pg_temp.v('owner'));
select is(
  tests.error_message(format('select public.save_client_note(%L, %L, null)', pg_temp.v('cida'), 'Fechado')),
  'establishment_closed',
  'a closed salon writes no note'
);
select tests.act_as_postgres();

select * from finish();
rollback;
