-- The volume of the bench (run.sh). Runs inside the transaction of run.sh.
do $$
begin
  if md5(coalesce(current_setting('app.settings.jwt_secret', true), ''))
    <> '2a60121f68a3f2b1fb7de7040cb89646' then
    raise exception 'bench_local_only';
  end if;
end;
$$;

set local client_min_messages = warning;

create temp table bench_salons on commit drop as
select n, ('b0000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid as id,
  ('b1000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid as owner
from generate_series(1, 25) as n;

select tests.create_user('dona' || n || '@bench.test', 'Dona ' || n, owner) from bench_salons;
select tests.create_agenda_salon(owner, id, 'Bench ' || n) from bench_salons;

-- From 3 to 10 professionals, everyone doing the escova; 9h to 19h, lunch 12h-13h.
insert into public.staff_members (establishment_id, display_name, position)
select s.id, 'Pro ' || k, 10 + k from bench_salons s cross join generate_series(4, 10) as k;
insert into public.staff_services (establishment_id, staff_member_id, service_id)
select m.establishment_id, m.id, tests.ref(m.establishment_id, 'escova')
from public.staff_members m join bench_salons s on s.id = m.establishment_id
on conflict do nothing;
update public.business_hours set ends_at = '19:00' where establishment_id in (select id from bench_salons);
delete from public.work_schedules where establishment_id in (select id from bench_salons);
insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
select m.establishment_id, m.id, d, r.a, r.b
from public.staff_members m
join bench_salons s on s.id = m.establishment_id
cross join generate_series(1, 6) as d
cross join (values (time '09:00', time '12:00'), (time '13:00', time '19:00')) as r (a, b);

-- About 60% of each working day taken by appointments of one hour, for the
-- next 60 days (a client per salon, as postgres, straight in the tables).
create temp table bench_clients on commit drop as
select s.id as salon, tests.create_client('cli' || s.n || '@bench.test', 'Cliente ' || s.n,
  '+554399' || lpad(s.n::text, 7, '0'), null) as profile
from bench_salons s;

insert into public.clients (establishment_id, profile_id)
select salon, profile from bench_clients;

create temp table bench_slots on commit drop as
select m.establishment_id, m.id as staff_id, tests.at(d::date, t::time) as starts_at
from public.staff_members m
join bench_salons s on s.id = m.establishment_id
cross join generate_series(current_date + 1, current_date + 60, interval '1 day') as d
cross join (values ('09:00'), ('10:00'), ('11:00'), ('13:00'), ('14:00'), ('15:00'), ('16:00'), ('17:00'), ('18:00')) as h (t)
where extract(isodow from d) between 1 and 6
  and not exists (select 1 from public.holidays x where x.holiday_date = d::date)
  and random() < 0.6;

create temp table bench_appointments on commit drop as
select gen_random_uuid() as id, gen_random_uuid() as item, b.*,
  (select c.id from public.clients c join bench_clients bc on bc.salon = c.establishment_id and bc.profile = c.profile_id
   where c.establishment_id = b.establishment_id) as client_id,
  (select bc.profile from bench_clients bc where bc.salon = b.establishment_id) as profile
from bench_slots b;

-- A bulk load: the triggers of the notices and the signals stay off for it
-- (the measures are about reading and booking, not about this load).
set local session_replication_role = replica;
insert into public.appointments (id, establishment_id, client_id, client_profile_id, starts_at, ends_at, total_cents,
  cancel_notice_hours, late_tolerance_minutes, request_id)
select id, establishment_id, client_id, profile, starts_at, starts_at + interval '1 hour', 8000, 24, 15, gen_random_uuid()
from bench_appointments;
insert into public.appointment_items (id, establishment_id, appointment_id, position, service_id, service_name, price_mode,
  price_cents, duration_minutes, staff_member_id, starts_at, ends_at)
select item, establishment_id, id, 1, tests.ref(establishment_id, 'escova'), 'Escova', 'fixed', 8000, 60, staff_id,
  starts_at, starts_at + interval '1 hour'
from bench_appointments;
-- With the triggers off, the agenda owner is written here (no login: the record).
insert into public.agenda_blocks (establishment_id, staff_member_id, agenda_owner_id, period, kind, appointment_id, appointment_item_id)
select establishment_id, staff_id, staff_id, tstzrange(starts_at, starts_at + interval '1 hour'), 'appointment', id, item
from bench_appointments;

set local session_replication_role = origin;

analyze public.agenda_blocks;
analyze public.appointments;
analyze public.appointment_items;
analyze public.work_schedules;
analyze public.staff_members;

select format('volume: %s salons, %s professionals, %s appointments in 60 days',
  (select count(*) from bench_salons),
  (select count(*) from public.staff_members m join bench_salons s on s.id = m.establishment_id),
  (select count(*) from bench_appointments)) as volume \gset
\echo :volume
