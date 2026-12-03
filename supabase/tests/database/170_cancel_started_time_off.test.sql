-- Cancelling a time off (spec 009, FR-030, US-093 scenario 5): one ahead is
-- cancelled whole; one under way ends now, keeping the part lived, with its
-- block cut so the times ahead are free again and time_off.cut in the
-- history without the reason; one already over does not change; who may
-- cancel (owner, manager, the professional herself) and another salon.
begin;

select plan(14);

select tests.create_user('dona@a170.test', 'Dona A', '17000000-0000-4000-8000-00000000000a');
select tests.create_user('dona@b170.test', 'Dona B', '17000000-0000-4000-8000-00000000000b');
select tests.create_user('gerente@a170.test', 'Gerente A', '17000000-0000-4000-8000-0000000000a1');
select tests.create_user('bianca@a170.test', 'Bianca', '17000000-0000-4000-8000-000000000001');
select tests.create_agenda_salon('17000000-0000-4000-8000-00000000000a', '170a0000-0000-4000-8000-00000000000a', 'Studio A');
select tests.create_agenda_salon('17000000-0000-4000-8000-00000000000b', '170a0000-0000-4000-8000-00000000000b', 'Espaço B');
select tests.add_member('170a0000-0000-4000-8000-00000000000a', '17000000-0000-4000-8000-0000000000a1', 'manager');
select tests.link_staff_login(tests.ref('170a0000-0000-4000-8000-00000000000a', 'bianca'), '17000000-0000-4000-8000-000000000001');

select set_config('test.ana', tests.ref('170a0000-0000-4000-8000-00000000000a', 'ana')::text, true);
select set_config('test.bianca', tests.ref('170a0000-0000-4000-8000-00000000000a', 'bianca')::text, true);
-- Ana: one under way (started 2 hours ago, ends in 3 days), one ahead, one
-- already over; Bianca: one ahead.
insert into public.staff_time_off (id, establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, reason, created_by)
values
  ('17000000-0000-4000-8000-0000000000d1', '170a0000-0000-4000-8000-00000000000a', current_setting('test.ana')::uuid, 'vacation',
    now() - interval '2 hours', now() + interval '3 days', false, 'viagem TXTMOTIVO', '17000000-0000-4000-8000-00000000000a'),
  ('17000000-0000-4000-8000-0000000000d2', '170a0000-0000-4000-8000-00000000000a', current_setting('test.ana')::uuid, 'day_off',
    now() + interval '10 days', now() + interval '11 days', false, null, '17000000-0000-4000-8000-00000000000a'),
  ('17000000-0000-4000-8000-0000000000d3', '170a0000-0000-4000-8000-00000000000a', current_setting('test.ana')::uuid, 'other',
    now() - interval '5 days', now() - interval '4 days', false, null, '17000000-0000-4000-8000-00000000000a'),
  ('17000000-0000-4000-8000-0000000000d4', '170a0000-0000-4000-8000-00000000000a', current_setting('test.bianca')::uuid, 'day_off',
    now() + interval '12 days', now() + interval '13 days', false, null, '17000000-0000-4000-8000-00000000000a');

create function pg_temp.row170(p_id text) returns text language sql as $$
  select concat_ws('|', (deleted_at is not null), (ends_at = now()), all_day) from public.staff_time_off where id = p_id::uuid $$;

-- 1. Who may not.
select tests.act_as('17000000-0000-4000-8000-00000000000b');
select throws_ok($$ select public.cancel_time_off('17000000-0000-4000-8000-0000000000d1') $$, '42501', 'forbidden',
  'the owner of another salon cannot cancel');
select tests.act_as('17000000-0000-4000-8000-000000000001');
select throws_ok($$ select public.cancel_time_off('17000000-0000-4000-8000-0000000000d1') $$, '42501', 'forbidden',
  'the professional cannot cancel the time off of a colleague');
select throws_ok($$ select public.cancel_time_off(gen_random_uuid()) $$, 'P0002', 'not_found', 'an unknown time off is not_found');

-- 2. Under way, by the manager: only the rest goes.
select tests.act_as('17000000-0000-4000-8000-0000000000a1');
select lives_ok($$ select public.cancel_time_off('17000000-0000-4000-8000-0000000000d1') $$, 'the manager cancels a time off under way');
select tests.act_as_postgres();
select is(pg_temp.row170('17000000-0000-4000-8000-0000000000d1'), 'f|t|f',
  'it stays, ending now: the part lived is kept');
select is(
  (select array[active::text, (upper(period) = now())::text, (lower(period) = now() - interval '2 hours')::text]
   from public.agenda_blocks where time_off_id = '17000000-0000-4000-8000-0000000000d1'),
  array['true', 'true', 'true'], 'its block keeps the part lived and ends now'
);
select is(
  (select count(*)::int from public.agenda_blocks b where b.staff_member_id = current_setting('test.ana')::uuid
     and b.active and b.period && tstzrange(now(), now() + interval '3 days', '[)')),
  0, 'the times ahead of Ana are free again'
);
select is(
  (select array[actor_capacity, (old_data ->> 'ends_at' is not null)::text, (new_data::text ~ 'TXTMOTIVO' or old_data::text ~ 'TXTMOTIVO')::text]
   from public.audit_log where action = 'time_off.cut' and record_id = '17000000-0000-4000-8000-0000000000d1'),
  array['manager', 'true', 'false'], 'the history keeps the old and new end, by the manager, never the reason'
);

-- 3. Ahead, by the owner: cancelled whole.
select tests.act_as('17000000-0000-4000-8000-00000000000a');
select lives_ok($$ select public.cancel_time_off('17000000-0000-4000-8000-0000000000d2') $$, 'the owner cancels a time off ahead');
select tests.act_as_postgres();
select is(
  (select array[(t.deleted_at is not null)::text, (select b.active::text from public.agenda_blocks b where b.time_off_id = t.id)]
   from public.staff_time_off t where t.id = '17000000-0000-4000-8000-0000000000d2'),
  array['true', 'false'], 'it is cancelled whole and its block released'
);

-- 4. Already over, and the one cut again: nothing changes.
select tests.act_as('17000000-0000-4000-8000-00000000000a');
select public.cancel_time_off('17000000-0000-4000-8000-0000000000d3');
select public.cancel_time_off('17000000-0000-4000-8000-0000000000d1');
select tests.act_as_postgres();
select is(
  (select array_agg((deleted_at is not null)::text order by id) from public.staff_time_off
   where id in ('17000000-0000-4000-8000-0000000000d1', '17000000-0000-4000-8000-0000000000d3')),
  array['false', 'false'], 'a time off already over, or cut before, stays in the history'
);
select is((select count(*)::int from public.audit_log where action = 'time_off.cut' and record_id = '17000000-0000-4000-8000-0000000000d1'),
  1, 'cancelling again writes no second cut');

-- 5. The professional herself.
select tests.act_as('17000000-0000-4000-8000-000000000001');
select lives_ok($$ select public.cancel_time_off('17000000-0000-4000-8000-0000000000d4') $$, 'the professional cancels her own time off');
select tests.act_as_postgres();
select ok(
  has_function_privilege('authenticated', 'public.cancel_time_off(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.cancel_time_off(uuid)', 'execute'),
  'cancel_time_off keeps its grants'
);

select * from finish();
rollback;
