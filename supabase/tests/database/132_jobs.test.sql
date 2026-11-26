-- The scheduled jobs of the agenda (spec 005, FR-048, FR-054, SC-006;
-- research R9): the automatic close at the end of the next day by the end
-- of the time, also after midnight; the 21h notice in the time zone of each
-- salon; the clean-up of the deliveries; the jobs registered; the lock.
begin;

select plan(18);

select tests.create_user('dona@tarefas.test', 'Dona Tarefas', '13200000-0000-4000-8000-000000000001');
select tests.create_user('dona@ny.test', 'Dona NY', '13200000-0000-4000-8000-000000000002');
select tests.create_client('maria@tarefas.test', 'Maria Souza', '+5543990000081', '13200000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('13200000-0000-4000-8000-000000000001', '132a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('13200000-0000-4000-8000-000000000002', '132a0000-0000-4000-8000-00000000000b', 'Studio NY', 'America/New_York');

create temp table d on commit drop as select tests.agenda_day(2) as day;
create function pg_temp.at(p_time time, p_plus int default 0, p_tz text default 'America/Sao_Paulo') returns timestamptz
  language sql as $$ select tests.at((select day from d) + p_plus, p_time, p_tz) $$;

-- One that ends at 15h45, and one from 23h to 00h30 (ends the next day).
create temp table ap on commit drop as
select tests.add_appointment('13200000-0000-4000-8000-000000000003', tests.ref('132a0000-0000-4000-8000-00000000000a', 'ana'),
  pg_temp.at('15:00'), pg_temp.at('15:45')) as day_one,
  tests.add_appointment('13200000-0000-4000-8000-000000000003', tests.ref('132a0000-0000-4000-8000-00000000000a', 'juliana'),
  pg_temp.at('23:00'), pg_temp.at('00:30', 1)) as late_one;

-- The seed of the local database may have open times of its own: the
-- checks look at the appointments of this file.
create function pg_temp.open_count() returns int language sql as $$
  select count(*)::int from public.appointments
  where id in ((select day_one from ap), (select late_one from ap)) and status in ('confirmed', 'attendance_confirmed') $$;
select private.auto_close_appointments(pg_temp.at('23:59', 1));
select is(pg_temp.open_count(), 2, 'nothing closes during the day after the end');
select private.auto_close_appointments(pg_temp.at('00:01', 2));
select is(pg_temp.open_count(), 1, 'at the midnight of the second day, the one that ended closes (Q4)');
select results_eq(
  $$ select status::text, closed_automatically from public.appointments where id = (select day_one from ap) $$,
  $$ values ('completed', true) $$,
  'as completed, closed automatically'
);
select results_eq(
  $$ select action, actor_capacity from public.audit_log where record_id = (select day_one from ap) and action = 'appointment.status_changed' $$,
  $$ values ('appointment.status_changed', 'system') $$,
  'logged once, as the system'
);
select is(
  (select status::text from public.appointments where id = (select late_one from ap)),
  'confirmed',
  'the one that ended after midnight counts by the day it ended: still open'
);
select private.auto_close_appointments(pg_temp.at('00:01', 3));
select is(pg_temp.open_count(), 0, 'and closes a day later');
select is(
  (select count(*)::int from public.agenda_blocks where appointment_id = (select day_one from ap) and active),
  1,
  'completed keeps the agenda as it was'
);

-- The 21h notice in the time zone of each salon.
create temp table ap2 on commit drop as
select tests.add_appointment('13200000-0000-4000-8000-000000000003', tests.ref('132a0000-0000-4000-8000-00000000000a', 'bianca'),
  pg_temp.at('10:00', 7)) as sp,
  tests.add_appointment('13200000-0000-4000-8000-000000000003', tests.ref('132a0000-0000-4000-8000-00000000000b', 'bianca'),
  pg_temp.at('10:00', 7, 'America/New_York')) as ny;
select private.auto_close_appointments(pg_temp.at('21:07', 7));
select results_eq(
  $$ select establishment_id, status::text from public.notifications where kind = 'establishment_unclosed_summary'
     and establishment_id in ('132a0000-0000-4000-8000-00000000000a', '132a0000-0000-4000-8000-00000000000b') $$,
  $$ values ('132a0000-0000-4000-8000-00000000000a'::uuid, 'delivered') $$,
  'at 21h in Sao Paulo, only the salon of Sao Paulo gets what was left open'
);
select ok(
  (select body like '1 horário(s) de %ficaram sem "concluído" ou "faltou". Serão concluídos sozinhos à meia-noite de %'
   from public.notifications where kind = 'establishment_unclosed_summary' and establishment_id = '132a0000-0000-4000-8000-00000000000a'),
  'with how many, which day and when they close by themselves'
);
select private.auto_close_appointments(pg_temp.at('21:07', 7, 'America/New_York'));
select is(
  (select count(*)::int from public.notifications where kind = 'establishment_unclosed_summary'
   and establishment_id = '132a0000-0000-4000-8000-00000000000b'),
  1,
  'and at 21h in New York, the salon of New York'
);

-- The clean-up after 90 days.
insert into public.notification_deliveries (notification_id, establishment_id, channel, created_at)
select n.id, n.establishment_id, 'email', now() - interval '91 days'
from public.notifications n limit 1;
create temp table purged on commit drop as select private.purge_notification_deliveries(now()) as n;
select ok((select n from purged) >= 1
  and not exists (select 1 from public.notification_deliveries where created_at < now() - interval '90 days'),
  'deliveries older than 90 days are removed');

-- Notices read or cancelled more than 90 days ago go; unread ones stay.
create temp table old_notices on commit drop as
select n.id, row_number() over (order by n.id) as k from public.notifications n where n.audience = 'client' limit 3;
update public.notifications n set status = 'delivered', delivered_at = now() - interval '100 days',
  read_at = case when o.k = 1 then now() - interval '91 days' when o.k = 3 then now() - interval '10 days' end
from old_notices o where o.id = n.id and o.k in (1, 3);
update public.notifications n set status = 'cancelled', delivered_at = null, read_at = null from old_notices o where o.id = n.id and o.k = 2;
-- updated_at is set by its trigger; the cancelled one is made old by hand.
alter table public.notifications disable trigger user;
update public.notifications n set updated_at = now() - interval '91 days' from old_notices o where o.id = n.id and o.k = 2;
alter table public.notifications enable trigger user;
-- A notice of the salon has no reading: it goes 90 days after delivery.
create temp table salon_notice on commit drop as
select n.id from public.notifications n where n.audience = 'establishment' and n.id not in (select id from old_notices) limit 1;
update public.notifications n set status = 'delivered', delivered_at = now() - interval '100 days', read_at = null
where n.id in (select id from salon_notice);
select is(private.purge_old_notifications(now()), 2 + (select count(*)::int from salon_notice),
  'read and cancelled notices, and notices of the salon, older than 90 days are removed');
select is((select count(*)::int from public.notifications where id in (select id from salon_notice)), 0,
  'the notice of the salon delivered 100 days ago is gone');
select results_eq(
  $$ select o.k::int from old_notices o join public.notifications n on n.id = o.id order by o.k $$,
  $$ values (3) $$,
  'the one read 10 days ago stays'
);

-- Deliveries left in 'sending' go back to the queue after 15 minutes, as one
-- attempt; on the sixth they end as failed.
create temp table stuck on commit drop as
select n.id as notification_id, n.establishment_id, row_number() over (order by n.id) as k
from public.notifications n
where not exists (select 1 from public.notification_deliveries d where d.notification_id = n.id and d.channel = 'email')
limit 2;
insert into public.notification_deliveries (notification_id, establishment_id, channel, status, attempts)
select notification_id, establishment_id, 'email', 'sending', case when k = 1 then 0 else 5 end from stuck;
select is(private.reap_stuck_deliveries(now() + interval '5 minutes'), 0, 'a sending of 5 minutes is left alone');
select is(private.reap_stuck_deliveries(now() + interval '20 minutes'), 2, 'one of 20 minutes is taken back');
select results_eq(
  $$ select d.status::text, d.attempts::int, d.last_error_code from public.notification_deliveries d
     join stuck s on s.notification_id = d.notification_id and d.channel = 'email' order by s.k $$,
  $$ values ('queued', 1, 'stuck_sending'), ('failed', 6, 'stuck_sending') $$,
  'back in the queue as one attempt, and failed on the sixth'
);

-- The jobs.
select results_eq(
  $$ select jobname, schedule from cron.job where jobname like 'agenda-%' order by jobname $$,
  $$ values ('agenda-auto-close', '7 * * * *'), ('agenda-deliver-notifications', '* * * * *'),
            ('agenda-purge-deliveries', '23 4 * * *'), ('agenda-waitlist-openings', '* * * * *') $$,
  'the four jobs are registered'
);

select * from finish();
rollback;
