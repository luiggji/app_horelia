-- The lock of the admin import once the salon edits through Negócios (spec
-- 009, M5; research R9, R10, choice 8A; FR-045, FR-046, SC-010): the mark is
-- born from an edit of the owner and of the professional (her profile), not
-- from a time off of the manager, nor from the import, the admin, support
-- or a job; an import without the confirmation is refused and writes
-- nothing; with it, it writes, says so in the summary and in the history;
-- the summary counts the time off and blocks a deactivation in the sheet
-- releases; admin_get_import_state gives the date; and the cost of the
-- trigger on the import of a large salon.
begin;

select plan(21);

select tests.create_user('adm@a165.test', 'Admin', '16500000-0000-4000-8000-0000000000a1');
select tests.create_user('dona@a165.test', 'Dona Importada', '16500000-0000-4000-8000-0000000000a2');
select tests.create_user('gerente@a165.test', 'Gerente', '16500000-0000-4000-8000-0000000000a3');
select tests.create_user('iris@a165.test', 'Iris', '16500000-0000-4000-8000-0000000000a4');
select tests.create_user('suporte@a165.test', 'Suporte', '16500000-0000-4000-8000-0000000000a5');
select tests.add_platform_role('16500000-0000-4000-8000-0000000000a1', 'admin');
select tests.add_platform_role('16500000-0000-4000-8000-0000000000a5', 'support');

-- The sheet of a test salon (the shape of contracts/import.md of spec 004).
create function tests.doc165(p_overrides jsonb default '{}')
returns jsonb
language sql
as $$
  select jsonb_build_object(
    'format_version', 1,
    'file_name', 'catalogo-165.xlsx',
    'document_hash', repeat('a', 64),
    'statement_version', '2026-11',
    'establishment', jsonb_build_object(
      'id', '165a0000-0000-4000-8000-0000000000e1', 'slug', 'teste-trava-165', 'owner_email', 'dona@a165.test',
      'plan_code', 'jardim', 'name', 'Teste Trava', 'kind', 'salon', 'accent_color', '#B63B64',
      'source', jsonb_build_object('sheet', 'Salão', 'row', 2)
    ),
    'business_hours', jsonb_build_array(
      jsonb_build_object('weekday', 1, 'starts_at', '09:00', 'ends_at', '19:00', 'source', jsonb_build_object('sheet', 'Horários', 'row', 2)),
      jsonb_build_object('weekday', 3, 'starts_at', '09:00', 'ends_at', '19:00', 'source', jsonb_build_object('sheet', 'Horários', 'row', 3))
    ),
    'services', jsonb_build_array(
      jsonb_build_object('key', 'S01', 'niche', 'Cabelo', 'service_type', 'Corte', 'name', 'Corte feminino',
        'price_mode', 'fixed', 'price_cents', 9000, 'duration_minutes', 60, 'source', jsonb_build_object('sheet', 'Serviços', 'row', 2))
    ),
    'staff', jsonb_build_array(
      jsonb_build_object('key', 'P01', 'id', '165a0000-0000-4000-8000-00000000f001', 'display_name', 'Dona', 'is_owner', true,
        'service_keys', jsonb_build_array('S01'), 'source', jsonb_build_object('sheet', 'Equipe', 'row', 2)),
      jsonb_build_object('key', 'P02', 'id', '165a0000-0000-4000-8000-00000000f002', 'display_name', 'Iris',
        'service_keys', jsonb_build_array('S01'), 'source', jsonb_build_object('sheet', 'Equipe', 'row', 3))
    ),
    'photos', '[]'::jsonb
  ) || p_overrides;
$$;
grant execute on function tests.doc165(jsonb) to authenticated;
-- An owner edit with the reason catalog_import in the audit context, as a
-- function that passed a free text would leave it.
create function tests.reason165() returns void language plpgsql as $$
begin
  perform set_config('horelia.audit_reason', 'catalog_import', true);
  perform public.update_staff_profile('165a0000-0000-4000-8000-00000000f001', '{"role_short": "Cabeleireira"}');
end $$;
grant execute on function tests.reason165() to authenticated;

select set_config('test.a', '165a0000-0000-4000-8000-0000000000e1', true);
select set_config('test.iris', '165a0000-0000-4000-8000-00000000f002', true);
select set_config('test.off_from', tests.at(tests.agenda_day(2, 1), '00:00')::text, true);
select set_config('test.off_to', tests.at(tests.agenda_day(2, 1), '23:00')::text, true);

-- 1. The first import: nothing edited, nothing replaced.
select tests.act_as('16500000-0000-4000-8000-0000000000a1');
select set_config('test.r', public.admin_import_salon_catalog(tests.doc165())::text, true);
select is(
  (select array[r -> 'summary' ->> 'time_off_released', r -> 'summary' ->> 'blocks_released', (r -> 'summary' ? 'replaced_salon_edits')::text]
   from (select current_setting('test.r')::jsonb as r) as x),
  array['0', '0', 'false'], 'the first import counts nothing released and replaces nothing'
);
select is(public.admin_get_import_state('teste-trava-165') ->> 'salon_edited_at', null, 'a salon never edited has no date');
-- The salon team (as postgres): a manager, and Iris with login. The import
-- is moved an hour back, as if it were yesterday's.
select tests.act_as_postgres();
select tests.add_member(current_setting('test.a')::uuid, '16500000-0000-4000-8000-0000000000a3', 'manager');
select tests.link_staff_login(current_setting('test.iris')::uuid, '16500000-0000-4000-8000-0000000000a4');
update public.catalog_imports set created_at = now() - interval '1 hour' where establishment_id = current_setting('test.a')::uuid;
select is((select count(*)::int from private.salon_catalog_edits where establishment_id = current_setting('test.a')::uuid), 0,
  'neither the import nor the writes of postgres mark the salon');

-- 2. Who marks.
select tests.act_as('16500000-0000-4000-8000-0000000000a3');
select public.create_time_off(current_setting('test.iris')::uuid, 'day_off',
  current_setting('test.off_from')::timestamptz, current_setting('test.off_to')::timestamptz);
select tests.act_as_postgres();
select is((select count(*)::int from private.salon_catalog_edits where establishment_id = current_setting('test.a')::uuid), 0,
  'a time off of the manager does not mark');
select tests.act_as('16500000-0000-4000-8000-0000000000a1');
select public.admin_take_down_service((select id from public.services where establishment_id = current_setting('test.a')::uuid),
  'Nome com termo proibido pelo catálogo');
select public.admin_restore_service((select id from public.services where establishment_id = current_setting('test.a')::uuid));
select tests.act_as_postgres();
select is((select count(*)::int from private.salon_catalog_edits where establishment_id = current_setting('test.a')::uuid), 0,
  'the moderation of the admin does not mark');
select tests.add_support_access(current_setting('test.a')::uuid, '16500000-0000-4000-8000-0000000000a5');
select tests.act_as('16500000-0000-4000-8000-0000000000a5');
select throws_ok($$ select public.update_staff_profile(current_setting('test.iris')::uuid, '{"bio": "Suporte"}') $$,
  '42501', 'forbidden', 'support writes nothing, so it never marks');
select tests.act_as('16500000-0000-4000-8000-0000000000a4');
select public.update_staff_profile(current_setting('test.iris')::uuid, '{"bio": "Corte e cor."}');
select tests.act_as_postgres();
select is(
  (select last_edited_by::text from private.salon_catalog_edits where establishment_id = current_setting('test.a')::uuid),
  '16500000-0000-4000-8000-0000000000a4', 'the professional editing her profile marks the salon'
);
select tests.act_as('16500000-0000-4000-8000-0000000000a2');
select public.save_staff_member(current_setting('test.a')::uuid,
  jsonb_build_object('id', current_setting('test.iris'), 'display_name', 'Iris Souza'));
select tests.act_as_postgres();
select is(
  (select last_edited_by::text from private.salon_catalog_edits where establishment_id = current_setting('test.a')::uuid),
  '16500000-0000-4000-8000-0000000000a2', 'the owner editing the team marks the salon'
);
select tests.act_as('16500000-0000-4000-8000-0000000000a1');
select ok(public.admin_get_import_state('teste-trava-165') ->> 'salon_edited_at' is not null,
  'the state of the import gives the date of the edit');

-- 3. The lock.
select set_config('test.before', (select count(*)::text from public.catalog_imports where establishment_id = current_setting('test.a')::uuid), true);
select throws_ok(
  format('select public.admin_import_salon_catalog(%L)', tests.doc165(jsonb_build_object('services', jsonb_build_array(
    tests.doc165() -> 'services' -> 0 || '{"price_cents": 9900}')))),
  'salon_edited_since_import', 'an import over an edited salon without the confirmation is refused'
);
select ok(
  (tests.error_detail(format('select public.admin_import_salon_catalog(%L)', tests.doc165())))::jsonb ? 'salon_edited_at',
  'the refusal carries the date of the edit'
);
select is(
  (select array[(select price_cents::text from public.services where establishment_id = current_setting('test.a')::uuid),
     (select display_name from public.staff_members where id = current_setting('test.iris')::uuid),
     (select count(*)::text from public.catalog_imports where establishment_id = current_setting('test.a')::uuid)]),
  array['9000', 'Iris Souza', current_setting('test.before')], 'and nothing of it was written'
);
select throws_ok(
  format('select public.admin_import_catalog(%L)', tests.doc165()),
  '42501', null, 'the import of spec 004 is no longer called by the API'
);

-- 4. With the confirmation, and the time off and blocks a deactivation in
-- the sheet releases. Iris has a block ahead besides the day off. The mark
-- holds the moment of the edit; in this single transaction the edits are
-- moved half an hour back, as if made before this import started.
select tests.act_as_postgres();
update private.salon_catalog_edits set last_edited_at = now() - interval '30 minutes'
where establishment_id = current_setting('test.a')::uuid;
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, note, created_by)
values (current_setting('test.a')::uuid, current_setting('test.iris')::uuid,
  tstzrange(tests.at(tests.agenda_day(3, 3), '10:00'), tests.at(tests.agenda_day(3, 3), '11:00'), '[)'), 'block', 'Curso',
  '16500000-0000-4000-8000-0000000000a2');
select tests.act_as('16500000-0000-4000-8000-0000000000a1');
select set_config('test.r', public.admin_import_salon_catalog(
  tests.doc165(jsonb_build_object('staff', jsonb_build_array(tests.doc165() -> 'staff' -> 0))), false, true)::text, true);
select is(
  (select array[r -> 'summary' ->> 'replaced_salon_edits', (r -> 'summary' ->> 'salon_edited_at' is not null)::text,
     r -> 'summary' ->> 'staff_deactivated', r -> 'summary' ->> 'time_off_released', r -> 'summary' ->> 'blocks_released']
   from (select current_setting('test.r')::jsonb as r) as x),
  array['true', 'true', '1', '1', '1'], 'with the confirmation it writes, says it replaced, and counts what was released'
);
select tests.act_as_postgres();
select is(
  (select array[new_data -> 'summary' ->> 'replaced_salon_edits', new_data -> 'summary' ->> 'time_off_released']
   from public.audit_log where action = 'catalog_import.applied' and establishment_id = current_setting('test.a')::uuid
   order by created_at desc, (new_data -> 'summary' ? 'replaced_salon_edits') desc limit 1),
  array['true', '1'], 'the history of the import carries the new summary'
);
select is((select display_name from public.staff_members where id = current_setting('test.iris')::uuid), 'Iris Souza',
  'Iris left the sheet: the import deactivated her record');
select is((select active from public.staff_members where id = current_setting('test.iris')::uuid), false,
  'and she is inactive');
select tests.act_as('16500000-0000-4000-8000-0000000000a1');
select is(public.admin_get_import_state('teste-trava-165') ->> 'salon_edited_at', null,
  'after the confirmed import, the salon counts as not edited');

-- 5. The cost of the trigger on a large salon: 60 services and 10
-- professionals imported anew.
select set_config('test.clock', clock_timestamp()::text, true);
select public.admin_import_salon_catalog(tests.doc165(jsonb_build_object(
  'establishment', tests.doc165() -> 'establishment' || '{"id": "165a0000-0000-4000-8000-0000000000e2", "slug": "teste-grande-165"}',
  'services', (select jsonb_agg(jsonb_build_object('key', 'S' || n, 'niche', 'Cabelo', 'service_type', 'Corte',
      'name', 'Corte ' || n, 'price_mode', 'fixed', 'price_cents', 9000, 'duration_minutes', 60,
      'source', jsonb_build_object('sheet', 'Serviços', 'row', n + 1))) from generate_series(1, 60) as n),
  'staff', (select jsonb_agg(jsonb_build_object('key', 'P' || n, 'display_name', 'Pessoa ' || n,
      'service_keys', (select jsonb_agg('S' || m) from generate_series(1, 60) as m),
      'source', jsonb_build_object('sheet', 'Equipe', 'row', n + 1))) from generate_series(1, 10) as n)
)));
select ok(clock_timestamp() - current_setting('test.clock')::timestamptz < interval '10 seconds',
  'a large import with the mark triggers stays fast');
select is(
  (select count(*)::int from public.services s join public.establishments e on e.id = s.establishment_id where e.slug = 'teste-grande-165'),
  60, 'and imports everything'
);

-- 6. The import is told by its own setting, never by the text of a reason
-- (security review, B2): an owner edit made with the reason catalog_import
-- in the audit context still marks the salon.
select tests.act_as_postgres();
delete from private.salon_catalog_edits where establishment_id = current_setting('test.a')::uuid;
select tests.act_as('16500000-0000-4000-8000-0000000000a2');
select tests.reason165();
select tests.act_as_postgres();
select is(
  (select last_edited_by::text from private.salon_catalog_edits where establishment_id = current_setting('test.a')::uuid),
  '16500000-0000-4000-8000-0000000000a2', 'an edit with the reason catalog_import still marks the salon'
);

select * from finish();
rollback;
