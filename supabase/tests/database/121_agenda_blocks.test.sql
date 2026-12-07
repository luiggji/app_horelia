-- agenda_blocks (spec 005, FR-022, FR-024, FR-028, FR-058; ADR-0006; research
-- R1, R2): the exclusion, the agenda owner with and without login, Ana in two
-- salons with one agenda, the re-keying when the account is linked, the
-- mirror of the time off of spec 004 and the refusals over an appointment
-- (Q5, P1). The appointment blocks are written as `postgres`.
begin;

select plan(32);

-- Studio Bela Flor (A) and Espaço Dália (B); Ana Paula works in both, with
-- one account.
select tests.create_user('dona@belaflor.test', 'Dona Bela Flor', '12100000-0000-4000-8000-000000000001');
select tests.create_user('dona@dalia.test', 'Dona Dália', '12100000-0000-4000-8000-000000000002');
select tests.create_user('ana@belaflor.test', 'Ana Paula', '12100000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('12100000-0000-4000-8000-000000000001', '121a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('12100000-0000-4000-8000-000000000002', '121a0000-0000-4000-8000-00000000000b', 'Espaço Dália');

create temp table t (k text primary key, v text) on commit drop;
insert into t values
  ('a', '121a0000-0000-4000-8000-00000000000a'),
  ('b', '121a0000-0000-4000-8000-00000000000b'),
  ('day', tests.agenda_day(2)::text);
create function pg_temp.v(p_k text) returns text language sql as $$ select v from t where k = p_k $$;
create function pg_temp.id(p_label text, p_salon text default 'a') returns uuid
  language sql as $$ select tests.ref(pg_temp.v(p_salon)::uuid, p_label) $$;
create function pg_temp.at(p_time time) returns timestamptz
  language sql as $$ select tests.at(pg_temp.v('day')::date, p_time) $$;

-- ---------------------------------------------------------------------------
-- The exclusion (FR-022)
-- ---------------------------------------------------------------------------
select tests.add_busy(pg_temp.id('juliana'), pg_temp.at('10:00'), pg_temp.at('10:45'));
select throws_ok(
  $$ select tests.add_busy(pg_temp.id('juliana'), pg_temp.at('10:30'), pg_temp.at('11:15')) $$,
  '23P01', null,
  'two active blocks of one professional cannot overlap'
);
select lives_ok(
  $$ select tests.add_busy(pg_temp.id('juliana'), pg_temp.at('10:45'), pg_temp.at('11:30')) $$,
  'a block may start exactly when another ends'
);
select lives_ok(
  $$ select tests.add_busy(pg_temp.id('bianca'), pg_temp.at('10:00'), pg_temp.at('11:00')) $$,
  'another professional is free at the same time'
);
select is(
  (select agenda_owner_id from public.agenda_blocks where staff_member_id = pg_temp.id('juliana') limit 1),
  pg_temp.id('juliana'),
  'without a login, the agenda owner is the record'
);

-- ---------------------------------------------------------------------------
-- Ana in two salons, one agenda (research R1)
-- ---------------------------------------------------------------------------
-- A past block and a future one of Ana in A, before she has a login.
select tests.add_busy(pg_temp.id('ana'), now() - interval '3 days', now() - interval '3 days' + interval '45 minutes');
select tests.add_busy(pg_temp.id('ana'), pg_temp.at('14:00'), pg_temp.at('14:45'));

select tests.link_staff_login(pg_temp.id('ana'), '12100000-0000-4000-8000-000000000003');
select is(
  (select agenda_owner_id from public.agenda_blocks
   where staff_member_id = pg_temp.id('ana') and lower(period) = pg_temp.at('14:00')),
  '12100000-0000-4000-8000-000000000003'::uuid,
  'linking the account moves the future blocks to the account'
);
select is(
  (select agenda_owner_id from public.agenda_blocks
   where staff_member_id = pg_temp.id('ana') and upper(period) < now()),
  pg_temp.id('ana'),
  'the past blocks keep the old owner'
);

select tests.link_staff_login(pg_temp.id('ana', 'b'), '12100000-0000-4000-8000-000000000003');
select throws_ok(
  $$ select tests.add_busy(pg_temp.id('ana', 'b'), pg_temp.at('14:30'), pg_temp.at('15:15')) $$,
  '23P01', null,
  'busy in A, Ana cannot be booked at the same time in B'
);
select lives_ok(
  $$ select tests.add_busy(pg_temp.id('ana', 'b'), pg_temp.at('15:00'), pg_temp.at('15:45')) $$,
  'but she can right after, in B'
);

-- Unlinking gives the future blocks back to the record; linking again takes
-- them back.
update public.staff_members set profile_id = null where id = pg_temp.id('ana');
select is(
  (select agenda_owner_id from public.agenda_blocks
   where staff_member_id = pg_temp.id('ana') and lower(period) = pg_temp.at('14:00')),
  pg_temp.id('ana'),
  'unlinking gives the future blocks back to the record'
);
-- While unlinked, A books Ana over her block in B.
select tests.add_busy(pg_temp.id('ana'), pg_temp.at('15:00'), pg_temp.at('15:30'));
select throws_ok(
  $$ update public.staff_members set profile_id = '12100000-0000-4000-8000-000000000003' where id = pg_temp.id('ana', 'a') $$,
  'P0001', 'agenda_conflict',
  'linking again with a conflict in the other salon is refused'
);
select is(
  (select jsonb_agg(k order by k) from jsonb_array_elements(
     tests.error_detail(format($$ update public.staff_members set profile_id = %L where id = %L $$,
       '12100000-0000-4000-8000-000000000003', pg_temp.id('ana')))::jsonb) as e,
     jsonb_object_keys(e) as k),
  '["ends_at", "kind", "starts_at"]'::jsonb,
  'the list says when and what, with no client, service nor salon'
);
update public.agenda_blocks set active = false
where staff_member_id = pg_temp.id('ana') and lower(period) = pg_temp.at('15:00');
select lives_ok(
  $$ update public.staff_members set profile_id = '12100000-0000-4000-8000-000000000003' where id = pg_temp.id('ana', 'a') $$,
  'with the conflict gone, linking again works'
);
select is(
  (select count(*)::int from public.agenda_blocks
   where agenda_owner_id = '12100000-0000-4000-8000-000000000003' and active),
  2,
  'and both salons share one agenda again'
);

-- ---------------------------------------------------------------------------
-- The time off of spec 004 (Q5)
-- ---------------------------------------------------------------------------
insert into public.staff_time_off (id, establishment_id, staff_member_id, kind, starts_at, ends_at, reason, created_by)
values ('12100000-0000-4000-8000-0000000000f1', pg_temp.v('a')::uuid, pg_temp.id('bianca'), 'day_off',
        pg_temp.at('13:00'), pg_temp.at('18:00'), 'Consulta', '12100000-0000-4000-8000-000000000001');
select results_eq(
  $$ select kind::text, period, active from public.agenda_blocks where time_off_id = '12100000-0000-4000-8000-0000000000f1' $$,
  $$ select 'time_off', tstzrange(pg_temp.at('13:00'), pg_temp.at('18:00')), true $$,
  'a time off becomes a time_off block'
);
select is(
  (select count(*)::int from unnest(array['vacation', 'block', 'other']::public.time_off_kind[]) as k
   where tests.error_message(format(
     $$ insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, created_by)
        values (%L, %L, %L, %L, %L, %L) $$,
     pg_temp.v('a'), pg_temp.id('bianca'), k, pg_temp.at('08:00') + interval '1 day' * (array_position(array['vacation', 'block', 'other'], k::text)),
     pg_temp.at('09:00') + interval '1 day' * (array_position(array['vacation', 'block', 'other'], k::text)),
     '12100000-0000-4000-8000-000000000001')) is null),
  3,
  'the four kinds of time off are mirrored (vacation, block, other too)'
);
select is(
  (select count(*)::int from public.staff_time_off o
   where o.deleted_at is null
     and not exists (select 1 from public.agenda_blocks b where b.time_off_id = o.id and b.active)),
  0,
  'every live time off has its active block'
);
update public.staff_time_off set ends_at = pg_temp.at('16:00') where id = '12100000-0000-4000-8000-0000000000f1';
select is(
  (select period from public.agenda_blocks where time_off_id = '12100000-0000-4000-8000-0000000000f1' and active),
  tstzrange(pg_temp.at('13:00'), pg_temp.at('16:00')),
  'changing the time off changes the block'
);
update public.staff_time_off set deleted_at = now() where id = '12100000-0000-4000-8000-0000000000f1';
select is(
  (select active from public.agenda_blocks where time_off_id = '12100000-0000-4000-8000-0000000000f1'),
  false,
  'deleting the time off releases the block'
);
select throws_ok(
  format($$ insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, created_by)
            values (%L, %L, 'day_off', %L, %L, %L) $$,
         pg_temp.v('a'), pg_temp.id('juliana'), pg_temp.at('09:00'), pg_temp.at('18:00'), '12100000-0000-4000-8000-000000000001'),
  'P0001', 'agenda_conflict',
  'a time off over an appointment is refused (Q5)'
);
select is(
  (tests.error_detail(format($$ insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, created_by)
            values (%L, %L, 'day_off', %L, %L, %L) $$,
         pg_temp.v('a'), pg_temp.id('juliana'), pg_temp.at('09:00'), pg_temp.at('18:00'), '12100000-0000-4000-8000-000000000001'))::jsonb
   -> 0 ->> 'kind'),
  'appointment',
  'with the list of what stands in the way'
);
-- The same vacation entered in both salons of Ana.
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, created_by)
values (pg_temp.v('a')::uuid, pg_temp.id('ana'), 'vacation', pg_temp.at('09:00') + interval '7 days', pg_temp.at('18:00') + interval '7 days',
        '12100000-0000-4000-8000-000000000001');
select lives_ok(
  format($$ insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, created_by)
            values (%L, %L, 'vacation', %L, %L, %L) $$,
         pg_temp.v('b'), pg_temp.id('ana', 'b'), pg_temp.at('09:00') + interval '7 days', pg_temp.at('18:00') + interval '7 days',
         '12100000-0000-4000-8000-000000000002'),
  'the same time off in her two salons is accepted'
);
select throws_ok(
  $$ select tests.add_busy(pg_temp.id('ana', 'b'), pg_temp.at('10:00') + interval '7 days', pg_temp.at('10:45') + interval '7 days') $$,
  '23P01', null,
  'and nothing is booked over it'
);

-- ---------------------------------------------------------------------------
-- The salon's blocks (FR-024)
-- ---------------------------------------------------------------------------
select throws_ok(
  format($$ insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
            values (%L, %L, tstzrange(now() - interval '2 hours', now() - interval '1 hour'), 'block') $$,
         pg_temp.v('a'), pg_temp.id('bianca')),
  'P0001', 'block_in_past',
  'a block that starts in the past is refused'
);
select throws_ok(
  format($$ insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
            values (%L, %L, tstzrange(%L, %L), 'block') $$,
         pg_temp.v('a'), pg_temp.id('bianca'), pg_temp.at('09:00') + interval '20 days', pg_temp.at('10:00') + interval '21 days'),
  'P0001', 'invalid_period',
  'a block of more than 24 h is refused'
);
select throws_ok(
  format($$ insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, note)
            values (%L, %L, tstzrange(%L, %L), 'block', repeat('a', 301)) $$,
         pg_temp.v('a'), pg_temp.id('bianca'), pg_temp.at('09:00') + interval '20 days', pg_temp.at('10:00') + interval '20 days'),
  'P0001', 'reason_too_long',
  'a note over 300 characters is refused'
);
select throws_ok(
  format($$ insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
            values (%L, %L, tstzrange(%L, %L), 'block') $$,
         pg_temp.v('a'), pg_temp.id('juliana'), pg_temp.at('10:30'), pg_temp.at('11:00')),
  'P0001', 'agenda_conflict',
  'a block over an appointment is refused with agenda_conflict'
);

-- ---------------------------------------------------------------------------
-- P1: closures and holidays over an appointment
-- ---------------------------------------------------------------------------
set constraints all immediate;
select throws_ok(
  format($$ insert into public.establishment_closures (establishment_id, starts_on, ends_on) values (%L, %L, %L) $$,
         pg_temp.v('a'), pg_temp.v('day'), pg_temp.v('day')),
  'P0001', 'agenda_conflict',
  'a closure over an appointment is refused (P1)'
);
select lives_ok(
  format($$ insert into public.establishment_closures (establishment_id, starts_on, ends_on) values (%L, %L, %L) $$,
         pg_temp.v('a'), (pg_temp.v('day')::date + 1)::text, (pg_temp.v('day')::date + 2)::text),
  'a closure on free days is accepted'
);
select throws_ok(
  format($$ update public.establishment_closures set starts_on = %L where establishment_id = %L and starts_on = %L $$,
         pg_temp.v('day'), pg_temp.v('a'), (pg_temp.v('day')::date + 1)::text),
  'P0001', 'agenda_conflict',
  'making a closure longer over an appointment is refused'
);
insert into t select 'holiday', min(h.holiday_date)::text from public.holidays h where h.holiday_date > current_date + 3 and h.active;
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select pg_temp.v('a')::uuid, h.id from public.holidays h where h.holiday_date = pg_temp.v('holiday')::date;
select tests.add_busy(pg_temp.id('bianca'), tests.at(pg_temp.v('holiday')::date, '10:00'), tests.at(pg_temp.v('holiday')::date, '11:00'));
select throws_ok(
  format($$ delete from public.establishment_holiday_openings where establishment_id = %L $$, pg_temp.v('a')),
  'P0001', 'agenda_conflict',
  'no longer opening on a holiday with an appointment is refused (P1)'
);

-- ---------------------------------------------------------------------------
-- Closed salon
-- ---------------------------------------------------------------------------
select tests.set_establishment_status(pg_temp.v('b')::uuid, 'closed');
select throws_ok(
  format($$ insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
            values (%L, %L, tstzrange(%L, %L), 'block') $$,
         pg_temp.v('b'), pg_temp.id('juliana', 'b'), pg_temp.at('09:00') + interval '30 days', pg_temp.at('10:00') + interval '30 days'),
  'P0001', 'establishment_closed',
  'a closed salon takes no new block'
);

-- Spec 008, M3: what stands in the way names the record of a client without
-- an account too (private.client_contact).
select tests.act_as_postgres();
create temp table r008 on commit drop as
select tests.add_record_appointment(
  tests.add_salon_client('121a0000-0000-4000-8000-00000000000a', 'Dona Cida', '+5543998765432'),
  tests.ref('121a0000-0000-4000-8000-00000000000a', 'bianca'), tests.at(tests.agenda_day(6), '15:00'), null,
  '12100000-0000-4000-8000-000000000001') as id;
select tests.claims_as('12100000-0000-4000-8000-000000000001');
select is(
  private.agenda_conflicts(private.agenda_owner_of(tests.ref('121a0000-0000-4000-8000-00000000000a', 'bianca')),
    tstzrange(tests.at(tests.agenda_day(6), '15:00'), tests.at(tests.agenda_day(6), '15:30')), null, true,
    '121a0000-0000-4000-8000-00000000000a') -> 0 ->> 'client_name',
  'Dona Cida',
  'spec 008: a conflict with the time of a record without an account names the record'
);
select tests.act_as_postgres();

select * from finish();
rollback;
