-- The fixture of one run of run.sh: two salons (A and B), Ana with one
-- account in both, ten clients and one more with an appointment to move.
-- Every id comes from tests.ref(md5(run), label).
\set ON_ERROR_STOP 1
begin;
create temp table run on commit drop as select md5(:'run')::uuid as id;
create function pg_temp.r(p_label text) returns uuid language sql as $$ select tests.ref((select id from run), p_label) $$;

select tests.create_user('dona-a-' || :'run' || '@corrida.test', 'Dona A', pg_temp.r('owner:a'));
select tests.create_user('dona-b-' || :'run' || '@corrida.test', 'Dona B', pg_temp.r('owner:b'));
select tests.create_user('ana-' || :'run' || '@corrida.test', 'Ana Paula', pg_temp.r('ana'));
select tests.create_agenda_salon(pg_temp.r('owner:a'), pg_temp.r('salon:a'), 'Corrida A ' || :'run');
select tests.create_agenda_salon(pg_temp.r('owner:b'), pg_temp.r('salon:b'), 'Corrida B ' || :'run');
-- Open on every holiday, so the days of the scenarios never close.
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h cross join (values (pg_temp.r('salon:a')), (pg_temp.r('salon:b'))) as e (id);
select tests.link_staff_login(tests.ref(pg_temp.r('salon:a'), 'ana'), pg_temp.r('ana'));
select tests.link_staff_login(tests.ref(pg_temp.r('salon:b'), 'ana'), pg_temp.r('ana'));
-- Short names the scenarios use: escova:a, ana:a...
create temp table names on commit drop as
select s.salon, x.label from (values ('a'), ('b')) as s (salon)
cross join (values ('escova'), ('manicure'), ('ana'), ('juliana'), ('bianca')) as x (label);
-- Ten clients, more than the limit of bookings per salon is never reached.
select tests.create_client('cliente' || n || '-' || :'run' || '@corrida.test', 'Cliente ' || n,
  '+554399' || lpad(n::text, 7, '0'), pg_temp.r('client:' || n))
from generate_series(1, 11) as n;
update public.establishment_booking_rules set max_future_bookings_per_client = 20
where establishment_id in (pg_temp.r('salon:a'), pg_temp.r('salon:b'));
commit;
