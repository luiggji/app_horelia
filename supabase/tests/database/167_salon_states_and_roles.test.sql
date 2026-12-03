-- The salon in each situation and each role (spec 009; research R12;
-- policies.md, sections 1 and 2; FR-005 to FR-008, FR-040, FR-041, US-096):
-- the functions of specs 004 and 005 the Negócios now calls and the new
-- ones. Draft, in review, approved and suspended salons are written by the
-- owner, and a suspended one shows nothing to the public (7A); a closed one
-- is only read (establishment_closed); support only reads (forbidden on
-- every write); the manager only manages time off; a membership deactivated
-- in the middle is refused on the next call.
begin;

select plan(19);

select tests.create_user('dona@a167.test', 'Dona Estados', '16700000-0000-4000-8000-00000000000a');
select tests.create_user('gerente@a167.test', 'Gerente', '16700000-0000-4000-8000-0000000000a1');
select tests.create_user('suporte@a167.test', 'Suporte', '16700000-0000-4000-8000-000000000005');
select tests.add_platform_role('16700000-0000-4000-8000-000000000005', 'support');
-- Approved (A), suspended (S) and closed (C) salons of the scenario; a
-- draft (D) and one in review (R), with a catalog.
select tests.create_agenda_salon('16700000-0000-4000-8000-00000000000a', '167a0000-0000-4000-8000-00000000000a', 'Studio Aprovado');
select tests.create_agenda_salon('16700000-0000-4000-8000-00000000000a', '167a0000-0000-4000-8000-00000000000b', 'Studio Suspenso');
select tests.create_agenda_salon('16700000-0000-4000-8000-00000000000a', '167a0000-0000-4000-8000-00000000000c', 'Studio Encerrado');
select tests.create_establishment('16700000-0000-4000-8000-00000000000a', 'Studio Rascunho', 'salon', '167a0000-0000-4000-8000-00000000000d');
select tests.complete_catalog('167a0000-0000-4000-8000-00000000000d');
select tests.create_establishment('16700000-0000-4000-8000-00000000000a', 'Studio Analise', 'salon', '167a0000-0000-4000-8000-00000000000e');
select tests.complete_establishment('167a0000-0000-4000-8000-00000000000e');
select tests.complete_catalog('167a0000-0000-4000-8000-00000000000e');
select tests.set_establishment_status('167a0000-0000-4000-8000-00000000000e', 'pending_review');
select tests.set_establishment_status('167a0000-0000-4000-8000-00000000000b', 'suspended');
select tests.add_member('167a0000-0000-4000-8000-00000000000a', '16700000-0000-4000-8000-0000000000a1', 'manager');
select tests.add_support_access('167a0000-0000-4000-8000-00000000000a', '16700000-0000-4000-8000-000000000005');

-- The writes of the owner on one salon, each one answered by its error (null
-- when it passes): a record renamed, the hours written again with the cut,
-- who does the first service, the order of the team, a time off.
create function tests.writes167(p_salon uuid) returns text[] language plpgsql as $$
declare
  v_staff uuid := (select id from public.staff_members where establishment_id = p_salon order by position limit 1);
  v_service uuid := (select id from public.services where establishment_id = p_salon order by position limit 1);
  v_week jsonb := tests.week167(p_salon);
  v_days int := 40 + 2 * (select count(*)::int from public.staff_time_off where staff_member_id = v_staff);
begin
  return array[
    tests.error_message(format('select public.save_staff_member(%L, %L)', p_salon,
      jsonb_build_object('id', v_staff, 'display_name', 'Nome Novo'))),
    tests.error_message(format('select public.update_business_hours(%L, %L, true)', p_salon, v_week)),
    tests.error_message(format('select public.set_service_staff(%L, %L)', v_service, array[v_staff])),
    tests.error_message(format('select public.reorder_staff_members(%L, %L)', p_salon,
      (select array_agg(id order by position desc) from public.staff_members where establishment_id = p_salon))),
    tests.error_message(format('select public.create_time_off(%L, %L, %L, %L)', v_staff, 'day_off',
      now() + make_interval(days => v_days), now() + make_interval(days => v_days + 1)))
  ];
end $$;
-- The week of the salon as the functions read it, read as postgres.
create function tests.week167(p_salon uuid) returns jsonb language sql security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('weekday', weekday, 'starts_at', to_char(starts_at, 'HH24:MI'),
    'ends_at', to_char(ends_at, 'HH24:MI')) order by weekday, starts_at), '[]'::jsonb)
  from public.business_hours where establishment_id = p_salon $$;
grant execute on function tests.writes167(uuid) to authenticated;
grant execute on function tests.week167(uuid) to authenticated;

select tests.set_establishment_status('167a0000-0000-4000-8000-00000000000c', 'closed');

-- ===========================================================================
-- 1. The owner writes in every situation but closed
-- ===========================================================================
select tests.act_as('16700000-0000-4000-8000-00000000000a');
select is(tests.writes167('167a0000-0000-4000-8000-00000000000d'), array[null, null, null, null, null]::text[], 'a draft salon is written');
select is(tests.writes167('167a0000-0000-4000-8000-00000000000e'), array[null, null, null, null, null]::text[], 'a salon in review is written');
select is(tests.writes167('167a0000-0000-4000-8000-00000000000a'), array[null, null, null, null, null]::text[], 'an approved salon is written');
select is(tests.writes167('167a0000-0000-4000-8000-00000000000b'), array[null, null, null, null, null]::text[], 'a suspended salon is written (7A)');
select is(tests.writes167('167a0000-0000-4000-8000-00000000000c'), array_fill('establishment_closed'::text, array[5]),
  'a closed salon refuses every write with establishment_closed');
select is(
  (select array[(public.get_salon_services('167a0000-0000-4000-8000-00000000000c') ->> 'can_edit'),
     (public.get_salon_schedule('167a0000-0000-4000-8000-00000000000c') ->> 'can_edit')]),
  array['false', 'false'], 'a closed salon is read, with can_edit false'
);
select throws_ok($$ select public.preview_salon_change('167a0000-0000-4000-8000-00000000000c',
  jsonb_build_object('kind', 'service_pause', 'service_id', tests.ref('167a0000-0000-4000-8000-00000000000c', 'escova'))) $$,
  'establishment_closed', 'a closed salon gives no preview');
select tests.act_as_postgres();
select set_config('test.slug_s', (select slug from public.establishments where id = '167a0000-0000-4000-8000-00000000000b'), true);
select tests.act_as_anon();
select is(public.get_public_place(current_setting('test.slug_s')), null,
  'nothing of a suspended salon reaches the public');
select tests.act_as_postgres();
select is(private.establishment_is_listed('167a0000-0000-4000-8000-00000000000b'), false, 'nor the lists of places');

-- ===========================================================================
-- 2. Support only reads
-- ===========================================================================
select tests.act_as('16700000-0000-4000-8000-000000000005');
select is(
  (select array[(public.get_salon_team('167a0000-0000-4000-8000-00000000000a') ->> 'can_edit'),
     (public.get_booking_rules('167a0000-0000-4000-8000-00000000000a') ->> 'can_edit')]),
  array['false', 'false'], 'support reads, with can_edit false'
);
select is(tests.writes167('167a0000-0000-4000-8000-00000000000a'), array_fill('forbidden'::text, array[5]),
  'support is forbidden on every write');
select is(
  array[tests.error_message($$ select public.update_booking_rules('167a0000-0000-4000-8000-00000000000a', '{"horizon_days": 30}') $$),
        tests.error_message($$ select public.erase_staff_member_data(tests.ref('167a0000-0000-4000-8000-00000000000a', 'ana')) $$),
        tests.error_message($$ select public.add_me_as_staff_member('167a0000-0000-4000-8000-00000000000a', '{"display_name": "Suporte"}') $$)],
  array_fill('forbidden'::text, array[3]), 'support changes no rule, erases nothing and adds nobody'
);

-- ===========================================================================
-- 3. The manager only manages time off
-- ===========================================================================
select tests.act_as('16700000-0000-4000-8000-0000000000a1');
select is(tests.writes167('167a0000-0000-4000-8000-00000000000a'), array['forbidden', 'forbidden', 'forbidden', 'forbidden', null]::text[],
  'the manager writes only the time off');
select is(
  tests.error_message($$ select public.update_booking_rules('167a0000-0000-4000-8000-00000000000a', '{"horizon_days": 30}') $$),
  'forbidden', 'the manager changes no booking rule'
);
select is(
  (select array[(public.get_salon_team('167a0000-0000-4000-8000-00000000000a') ->> 'can_edit'),
     (public.get_salon_team('167a0000-0000-4000-8000-00000000000a') ->> 'can_manage_time_off')]),
  array['false', 'true'], 'and reads that she may manage time off and edit nothing else'
);

-- ===========================================================================
-- 4. A membership deactivated in the middle
-- ===========================================================================
select tests.act_as_postgres();
update public.memberships set status = 'inactive'
where establishment_id = '167a0000-0000-4000-8000-00000000000a' and profile_id = '16700000-0000-4000-8000-0000000000a1';
select tests.act_as('16700000-0000-4000-8000-0000000000a1');
select throws_ok($$ select public.get_salon_team('167a0000-0000-4000-8000-00000000000a') $$, 'P0002', 'not_found',
  'a manager whose membership was deactivated reads nothing on the next call');
select is(
  tests.error_message(format('select public.create_time_off(%L, %L, %L, %L)', tests.ref('167a0000-0000-4000-8000-00000000000a', 'ana'),
    'day_off', now() + interval '50 days', now() + interval '51 days')),
  'forbidden', 'and writes no time off'
);
select throws_ok($$ select public.preview_salon_change('167a0000-0000-4000-8000-00000000000a',
  jsonb_build_object('kind', 'time_off', 'staff_member_id', tests.ref('167a0000-0000-4000-8000-00000000000a', 'ana'),
    'starts_at', now() + interval '50 days', 'ends_at', now() + interval '51 days')) $$,
  'P0002', 'not_found', 'nor previews one');
select tests.act_as_postgres();
select ok(
  not exists (select 1 from public.staff_members where display_name = 'Nome Novo'
              and establishment_id = '167a0000-0000-4000-8000-00000000000c'),
  'nothing was written in the closed salon'
);

select * from finish();
rollback;
