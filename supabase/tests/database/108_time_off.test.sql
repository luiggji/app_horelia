-- Time off (spec 004, US-023 scenarios 7 and 8, FR-027): the owner, the
-- manager and the professional herself launch it; whole days from local
-- midnight to midnight; two live ones never cross; the reason stays inside.
begin;

select plan(19);

select tests.create_user('ana@a.test', 'Ana Dona', '18000000-0000-4000-8000-0000000000a1');
select tests.create_user('mia@a.test', 'Mia Gerente', '18000000-0000-4000-8000-0000000000a2');
select tests.create_user('pri@a.test', 'Pri Profissional', '18000000-0000-4000-8000-0000000000a3');
select tests.create_user('lu@a.test', 'Lu Colega', '18000000-0000-4000-8000-0000000000a4');
select tests.create_establishment('18000000-0000-4000-8000-0000000000a1', 'Salao A', 'salon', '18000000-0000-4000-8000-0000000000e1');
select tests.set_plan('18000000-0000-4000-8000-0000000000e1', 'jardim');
select tests.add_member('18000000-0000-4000-8000-0000000000e1', '18000000-0000-4000-8000-0000000000a2', 'manager');
select tests.add_member('18000000-0000-4000-8000-0000000000e1', '18000000-0000-4000-8000-0000000000a3', 'professional');
select tests.add_member('18000000-0000-4000-8000-0000000000e1', '18000000-0000-4000-8000-0000000000a4', 'professional');
insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
values ('18000000-0000-4000-8000-0000000000e1', 1, '09:00', '18:00');
select tests.add_staff('18000000-0000-4000-8000-0000000000e1', 'Pri', '18000000-0000-4000-8000-0000000000a3', true, '18000000-0000-4000-8000-00000000f001');
select tests.add_staff('18000000-0000-4000-8000-0000000000e1', 'Lu', '18000000-0000-4000-8000-0000000000a4', true, '18000000-0000-4000-8000-00000000f002');
select tests.add_staff('18000000-0000-4000-8000-0000000000e1', 'Sem Login', null, true, '18000000-0000-4000-8000-00000000f003');

-- The professional launches her own (scenario 7).
select tests.act_as('18000000-0000-4000-8000-0000000000a3');
select lives_ok(
  $$ select public.create_time_off('18000000-0000-4000-8000-00000000f001', 'block',
       '2030-12-03 13:00-03', '2030-12-03 18:00-03', false, 'Consulta médica', '18000000-0000-4000-8000-00000000d001') $$,
  'the professional blocks an afternoon for herself'
);
select lives_ok(
  $$ select public.create_time_off('18000000-0000-4000-8000-00000000f001', 'block',
       '2030-12-03 13:00-03', '2030-12-03 18:00-03', false, 'Consulta médica', '18000000-0000-4000-8000-00000000d001') $$,
  'the same id again is accepted (double tap)'
);
select is(
  (select count(*)::int from public.staff_time_off where staff_member_id = '18000000-0000-4000-8000-00000000f001'),
  1,
  'and does not duplicate'
);
select throws_ok(
  $$ select public.create_time_off('18000000-0000-4000-8000-00000000f002', 'day_off', '2026-12-02', '2026-12-02', true) $$,
  '42501', null, 'she cannot launch one for a colleague'
);
select throws_ok(
  $$ select public.create_time_off('18000000-0000-4000-8000-00000000f001', 'block',
       '2030-12-03 17:00-03', '2030-12-03 19:00-03') $$,
  'P0001', 'time_off_overlaps', 'two live ones of the same professional never cross'
);
select throws_ok(
  $$ select public.create_time_off('18000000-0000-4000-8000-00000000f001', 'block',
       '2030-12-03 19:00-03', '2030-12-03 18:00-03') $$,
  'P0001', 'invalid_time_off_range', 'an end before the start is refused'
);
select throws_ok(
  $$ select public.create_time_off('18000000-0000-4000-8000-00000000f001', 'vacation',
       '2030-12-03', '2032-01-01', true) $$,
  'P0001', 'invalid_time_off_range', 'more than 366 days is refused'
);

-- The owner and the manager launch for any professional.
select tests.act_as('18000000-0000-4000-8000-0000000000a2');
select lives_ok(
  $$ select public.create_time_off('18000000-0000-4000-8000-00000000f003', 'vacation',
       '2026-12-21 10:00-03', '2026-12-23 10:00-03', true, 'Férias', '18000000-0000-4000-8000-00000000d002') $$,
  'the manager launches vacations of a professional without login'
);
select results_eq(
  $$ select starts_at, ends_at from public.staff_time_off where id = '18000000-0000-4000-8000-00000000d002' $$,
  $$ values ('2026-12-21 00:00-03'::timestamptz, '2026-12-24 00:00-03'::timestamptz) $$,
  'a whole-day time off goes from local midnight to the midnight after the last day'
);
select throws_ok(
  $$ select public.create_time_off('18000000-0000-4000-8000-00000000f001', 'block',
       '2026-12-05 13:00-03', '2026-12-05 18:00-03', false, null, '18000000-0000-4000-8000-00000000d002') $$,
  '42501', null, 'an id taken by the time off of someone else is refused, not a raw error (finding 10)'
);
select tests.act_as('18000000-0000-4000-8000-0000000000a1');
select public.save_establishment_registration('18000000-0000-4000-8000-0000000000e1', '{"timezone": "America/New_York"}', null, gen_random_uuid());
select lives_ok(
  $$ select public.create_time_off('18000000-0000-4000-8000-00000000f002', 'day_off',
       '2026-11-01 12:00-05', '2026-11-01 12:00-05', true, null, '18000000-0000-4000-8000-00000000d003') $$,
  'the owner launches a day off in a time zone with daylight saving'
);
select results_eq(
  $$ select starts_at, ends_at - starts_at from public.staff_time_off where id = '18000000-0000-4000-8000-00000000d003' $$,
  $$ values ('2026-11-01 00:00-04'::timestamptz, interval '25 hours') $$,
  'the day the clocks go back has 25 hours, midnight to midnight'
);
select public.save_establishment_registration('18000000-0000-4000-8000-0000000000e1', '{"timezone": "America/Sao_Paulo"}', null, gen_random_uuid());

-- Cancelled, the period takes a new one.
select lives_ok($$ select public.cancel_time_off('18000000-0000-4000-8000-00000000d001') $$, 'the owner cancels a time off');
select lives_ok(
  $$ select public.create_time_off('18000000-0000-4000-8000-00000000f001', 'block',
       '2030-12-03 17:00-03', '2030-12-03 19:00-03') $$,
  'the period takes a new one'
);

-- Who reads (scenario 8, PER-07).
select tests.act_as('18000000-0000-4000-8000-0000000000a4');
select results_eq(
  $$ select staff_member_id from public.staff_time_off $$,
  $$ values ('18000000-0000-4000-8000-00000000f002'::uuid) $$,
  'a professional reads only her own time off, not the colleague''s reason'
);
select is_empty(
  $$ select * from public.work_schedules where staff_member_id <> '18000000-0000-4000-8000-00000000f002' $$,
  'nor the schedule of a colleague'
);
select tests.act_as('18000000-0000-4000-8000-0000000000a2');
select is(
  (select count(*)::int from public.staff_time_off where reason is not null),
  2,
  'the manager reads every time off, with the reason'
);
select tests.act_as_anon();
select throws_ok($$ select * from public.staff_time_off $$, '42501', null, 'visitors read no time off');
select tests.act_as('18000000-0000-4000-8000-0000000000a1');
select throws_ok(
  $$ update public.staff_time_off set reason = 'mudou' $$,
  '42501', null, 'nobody edits a time off directly'
);

select * from finish();
rollback;
