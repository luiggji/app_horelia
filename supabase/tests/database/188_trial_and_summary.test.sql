-- The trial and the summary (spec 010, M7; US-105, FR-021, FR-031 to FR-034;
-- research R12): the trial starts on the first approval, on the day of the
-- salon; an approval after a suspension does not restart it; Horélia
-- extends it with a reason or activates the plan; the notices to Horélia go
-- once each; no limit of professionals until the plan is activated (the
-- draft, the trial and after it); the summary
-- only for the owner and the admin, a month with no attendance, an invalid
-- month, over the limit after a smaller plan.
begin;

select plan(34);

select tests.create_user('marta@teste.test', 'Marta Souza', '18800000-0000-4000-8000-000000000001');
select tests.create_user('julia@teste.test', 'Júlia Lima', '18800000-0000-4000-8000-000000000002');
select tests.create_user('carla@teste.test', 'Carla Dias', '18800000-0000-4000-8000-000000000003');
select tests.create_user('fora@teste.test', 'De Fora', '18800000-0000-4000-8000-000000000004');
select tests.create_user('adm@teste.test', 'Admin', '18800000-0000-4000-8000-0000000000a1');
select tests.add_platform_role('18800000-0000-4000-8000-0000000000a1', 'admin');
select tests.create_establishment('18800000-0000-4000-8000-000000000001', 'Studio Leste', 'salon', '188e0000-0000-4000-8000-000000000001');
select tests.create_establishment('18800000-0000-4000-8000-000000000001', 'Studio Oeste', 'salon', '188e0000-0000-4000-8000-000000000002');
update public.establishments set timezone = 'Pacific/Kiritimati' where id = '188e0000-0000-4000-8000-000000000001';
update public.establishments set timezone = 'Pacific/Pago_Pago' where id = '188e0000-0000-4000-8000-000000000002';
select tests.complete_establishment('188e0000-0000-4000-8000-000000000001');
select tests.complete_establishment('188e0000-0000-4000-8000-000000000002');
select tests.complete_catalog('188e0000-0000-4000-8000-000000000001');
select tests.complete_catalog('188e0000-0000-4000-8000-000000000002');
update public.establishments set accent_color = '#B63B64', timezone = timezone
where id in ('188e0000-0000-4000-8000-000000000001', '188e0000-0000-4000-8000-000000000002');
select tests.set_establishment_status('188e0000-0000-4000-8000-000000000001', 'pending_review');
select tests.set_establishment_status('188e0000-0000-4000-8000-000000000002', 'pending_review');
select tests.add_member('188e0000-0000-4000-8000-000000000001', '18800000-0000-4000-8000-000000000002', 'manager');
select tests.add_member('188e0000-0000-4000-8000-000000000001', '18800000-0000-4000-8000-000000000003', 'professional');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '18800000-0000-4000-8000-000000000001'),
  ('julia', '18800000-0000-4000-8000-000000000002'),
  ('carla', '18800000-0000-4000-8000-000000000003'),
  ('fora', '18800000-0000-4000-8000-000000000004'),
  ('admin', '18800000-0000-4000-8000-0000000000a1'),
  ('east', '188e0000-0000-4000-8000-000000000001'),
  ('west', '188e0000-0000-4000-8000-000000000002');

-- ---------------------------------------------------------------------------
-- The trial starts on the first approval, on the day of the salon (choice 5)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('admin'));
select public.approve_establishment(pg_temp.v('east'));
select public.approve_establishment(pg_temp.v('west'));
select tests.act_as_postgres();
select results_eq(
  $$ select e.name, s.trial_starts_on = (now() at time zone e.timezone)::date, s.trial_ends_on - s.trial_starts_on,
       s.activated_at is null, (select p.code from public.plans p where p.id = s.plan_id)
     from public.subscriptions s join public.establishments e on e.id = s.establishment_id
     where e.id in (pg_temp.v('east'), pg_temp.v('west')) order by e.name $$,
  $$ values ('Studio Leste', true, 30, true, 'botao'), ('Studio Oeste', true, 30, true, 'botao') $$,
  'each trial starts on the day of its salon, for 30 days, on the plan of the start'
);
select isnt(
  (select trial_starts_on from public.subscriptions where establishment_id = pg_temp.v('east')),
  (select trial_starts_on from public.subscriptions where establishment_id = pg_temp.v('west')),
  'the same instant is another day on each side of the date line'
);
select is(
  (select payload ->> 'trial_ends_on' from public.notifications where establishment_id = pg_temp.v('east') and kind = 'establishment_approved'),
  (select trial_ends_on::text from public.subscriptions where establishment_id = pg_temp.v('east')),
  'the e-mail of the approval has the end of the trial'
);
select is(
  (select count(*)::int from public.audit_log where establishment_id = pg_temp.v('east') and action = 'subscription.trial_started'),
  1, 'the start is in the history'
);
update public.subscriptions set trial_starts_on = trial_starts_on - 10, trial_ends_on = trial_ends_on - 10
where establishment_id = pg_temp.v('east');
update public.establishments set status = 'suspended' where id = pg_temp.v('east');
update public.establishments set status = 'approved' where id = pg_temp.v('east');
select is(
  (select trial_starts_on from public.subscriptions where establishment_id = pg_temp.v('east')),
  (now() at time zone 'Pacific/Kiritimati')::date - 10,
  'an approval after a suspension does not restart the trial'
);

-- ---------------------------------------------------------------------------
-- No limit of professionals until the plan is activated (owner, 07/12/2026)
-- ---------------------------------------------------------------------------

select is(
  (select count(*)::int from public.staff_members where establishment_id = pg_temp.v('east') and active), 1,
  'the salon on Botão has one professional'
);
select lives_ok(
  format('select tests.add_staff(%L, %L), tests.add_staff(%L, %L)', pg_temp.v('east'), 'Segunda', pg_temp.v('east'), 'Terceira'),
  'during the trial, more professionals than the plan are taken'
);
update public.subscriptions set trial_starts_on = trial_starts_on - 40, trial_ends_on = trial_ends_on - 40
where establishment_id = pg_temp.v('west');
select lives_ok(
  format('select tests.add_staff(%L, %L)', pg_temp.v('west'), 'Segunda'),
  'after the trial with no plan activated, still no limit (FR-033)'
);
select tests.create_establishment(pg_temp.v('marta'), 'Studio Rascunho', 'salon', '188e0000-0000-4000-8000-000000000003');
select lives_ok(
  format('select tests.add_staff(%L, %L), tests.add_staff(%L, %L)',
    '188e0000-0000-4000-8000-000000000003', 'Uma', '188e0000-0000-4000-8000-000000000003', 'Duas'),
  'a draft, with no trial yet, has no limit either'
);

-- ---------------------------------------------------------------------------
-- The summary (FR-031, FR-034): the owner and the admin only
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select results_eq(
  $$ select x -> 'plan' ->> 'code', (x ->> 'active_staff')::int, (x ->> 'over_limit')::boolean,
       (x -> 'trial' ->> 'days_left')::int, (x -> 'trial' ->> 'ending_soon')::boolean, (x -> 'trial' ->> 'ended')::boolean,
       (x -> 'trial' ->> 'activated')::boolean
     from (select public.get_salon_summary(pg_temp.v('east'), 2026, 12) as x) s $$,
  $$ values ('botao', 3, false, 20, false, false, false) $$,
  'the owner reads the plan, the professionals (not over the limit on trial) and 20 days left of the trial'
);
-- No limit to show until the plan is activated, as for Jardim: the summary
-- and the plan of the screen of the team (spec 009) answer it null.
select results_eq(
  $$ select public.get_salon_summary(pg_temp.v('east'), 2026, 12) -> 'plan' -> 'max_active_staff',
       public.get_salon_team(pg_temp.v('east')) -> 'plan' -> 'max_active_staff',
       public.get_salon_team(pg_temp.v('east')) -> 'plan' -> 'next',
       (public.get_salon_team(pg_temp.v('east')) -> 'plan' ->> 'active_staff')::int $$,
  $$ values ('null'::jsonb, 'null'::jsonb, 'null'::jsonb, 3) $$,
  'on trial, no limit nor next plan to show: the screen shows only the active ones'
);
select results_eq(
  $$ select (x -> 'metrics' ->> 'completed')::int, x -> 'metrics' -> 'no_show_rate', x -> 'metrics' -> 'late_cancel_rate'
     from (select public.get_salon_summary(pg_temp.v('east'), 2026, 12) as x) s $$,
  $$ values (0, 'null'::jsonb, 'null'::jsonb) $$,
  'a month with no attendance has no rate'
);
select is(
  (select (x -> 'trial' ->> 'ended')::boolean from (select public.get_salon_summary(pg_temp.v('west'), 2026, 12) as x) s),
  true, 'a trial past its end says so; nothing stops (FR-033)'
);
select throws_ok(
  format('select public.get_salon_summary(%L, 2026, 13)', pg_temp.v('east')),
  'P0001', 'invalid_month', 'an invalid month is refused'
);
select throws_ok(
  format('select public.get_salon_summary(%L, 1999, 1)', pg_temp.v('east')),
  'P0001', 'invalid_month', 'and a year out of range'
);
select tests.act_as(pg_temp.v('julia'));
select throws_ok(
  format('select public.get_salon_summary(%L, 2026, 12)', pg_temp.v('east')),
  '42501', null, 'the manager does not read the summary'
);
select tests.act_as(pg_temp.v('carla'));
select throws_ok(
  format('select public.get_salon_summary(%L, 2026, 12)', pg_temp.v('east')),
  '42501', null, 'nor the professional'
);
select tests.act_as(pg_temp.v('fora'));
select throws_ok(
  format('select public.get_salon_summary(%L, 2026, 12)', pg_temp.v('east')),
  'P0002', 'not_found', 'another salon is not found'
);
select tests.act_as(pg_temp.v('admin'));
select is(
  (public.get_salon_summary(pg_temp.v('east'), 2026, 12) -> 'plan' ->> 'code'),
  'botao', 'the admin reads it'
);

-- ---------------------------------------------------------------------------
-- The notices of the trial to Horélia, once each (FR-032)
-- ---------------------------------------------------------------------------

select tests.act_as_postgres();
update public.subscriptions set trial_ends_on = (now() at time zone 'Pacific/Kiritimati')::date + 7
where establishment_id = pg_temp.v('east');
select is(private.queue_trial_notices(now()), 2, 'seven days before the end of one and the day after the end of the other');
select is(private.queue_trial_notices(now()), 0, 'once each');
select results_eq(
  $$ select n.kind::text, n.audience::text, n.payload - 'establishment_id' - 'trial_ends_on', (n.payload ->> 'trial_ends_on')::date = s.trial_ends_on
     from public.notifications n join public.subscriptions s on s.establishment_id = n.establishment_id
     where n.kind in ('trial_ending', 'trial_ended') order by n.kind::text $$,
  $$ values ('trial_ended', 'platform', '{"establishment_name": "Studio Oeste"}'::jsonb, true),
            ('trial_ending', 'platform', '{"establishment_name": "Studio Leste"}'::jsonb, true) $$,
  'to the inbox of Horélia, with the salon and the end of the trial'
);
select ok(
  (select count(*) = 1 from cron.job where jobname = 'subscriptions-trial-notices' and schedule = '37 11 * * *'),
  'the notices run every day'
);

-- ---------------------------------------------------------------------------
-- Extending and activating (FR-032)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select public.admin_extend_trial(%L, 7, %L)', pg_temp.v('east'), 'Pedido da dona'),
  '42501', null, 'the owner does not extend her trial'
);
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  format('select public.admin_extend_trial(%L, 7, %L)', pg_temp.v('east'), ' '),
  'P0001', 'reason_required', 'Horélia extends with a reason'
);
select throws_ok(
  format('select public.admin_extend_trial(%L, 0, %L)', pg_temp.v('east'), 'Pedido da dona'),
  'P0001', 'invalid_request', 'by 1 to 90 days'
);
select public.admin_extend_trial(pg_temp.v('east'), 10, 'Ajuda com a planilha');
select tests.act_as_postgres();
select results_eq(
  $$ select s.trial_ends_on - (now() at time zone 'Pacific/Kiritimati')::date,
       (select reason from public.audit_log where action = 'subscription.trial_extended' and establishment_id = pg_temp.v('east'))
     from public.subscriptions s where s.establishment_id = pg_temp.v('east') $$,
  $$ values (17, 'Ajuda com a planilha') $$,
  'the end moves 10 days, with the reason in the history'
);
select is(private.queue_trial_notices(now()), 0, 'an extended trial is not told before its new week');
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  format('select public.admin_activate_plan(%L, %L)', pg_temp.v('east'), 'ouro'),
  'P0001', 'plan_not_found', 'a plan that does not exist is refused'
);
select public.admin_activate_plan(pg_temp.v('east'), 'flor');
select tests.act_as_postgres();
select results_eq(
  $$ select (select p.code from public.plans p where p.id = s.plan_id), s.activated_at is not null,
       (select count(*)::int from public.audit_log where action = 'subscription.activated' and establishment_id = pg_temp.v('east'))
     from public.subscriptions s where s.establishment_id = pg_temp.v('east') $$,
  $$ values ('flor', true, 1) $$,
  'the plan is activated, in the history'
);
select is(
  tests.error_message(format('select tests.add_staff(%L, %L)', pg_temp.v('east'), 'Quarta')),
  'staff_limit_reached', 'with the plan activated, the limit holds (Flor: 3)'
);
select tests.act_as(pg_temp.v('marta'));
select results_eq(
  $$ select (public.get_salon_summary(pg_temp.v('east'), 2026, 12) -> 'plan' ->> 'max_active_staff')::int,
       (public.get_salon_team(pg_temp.v('east')) -> 'plan' ->> 'max_active_staff')::int,
       public.get_salon_team(pg_temp.v('east')) -> 'plan' -> 'next' ->> 'code' $$,
  $$ values (3, 3, 'buque') $$,
  'activated, the summary and the team show the limit and the next plan'
);
select tests.act_as_postgres();
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  format('select public.admin_extend_trial(%L, 7, %L)', pg_temp.v('east'), 'Pedido da dona'),
  'P0001', 'invalid_status_transition', 'an activated plan has no trial to extend'
);
select public.admin_set_establishment_plan(pg_temp.v('east'), 'botao');
select is(
  (select (x ->> 'over_limit')::boolean and (x -> 'trial' ->> 'activated')::boolean
   from (select public.get_salon_summary(pg_temp.v('east'), 2026, 12) as x) s),
  true, 'a smaller plan with more professionals shows over the limit; nobody is deactivated'
);

select * from finish();
rollback;
