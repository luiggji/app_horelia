-- Book, reschedule and cancel in the volume of the bench (SC-004: < 2 s in
-- 95% of the cases), 100 times each, by five clients of the first salon, on
-- free times of Ana found up front (fewer runs if the volume leaves fewer).
select :'mode' in ('all', 'booking') as run_booking \gset
\if :run_booking
select tests.create_client('rapida' || n || '@bench.test', 'Rápida ' || n, '+554398' || lpad(n::text, 7, '0'),
  ('b2000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid)
from generate_series(1, 5) as n \g /dev/null
update public.establishment_booking_rules set max_future_bookings_per_client = 20
where establishment_id = pg_temp.salon(0);

-- Only starts on the hour, so a 45 min escova never touches the next one.
create temp table bench_free on commit drop as
select row_number() over (order by s.starts_at) as n, s.starts_at
from private.compute_slots(
  pg_temp.salon(0),
  array(select l from private.resolve_booking_lines(pg_temp.salon(0), jsonb_build_array(pg_temp.line(pg_temp.salon(0), 'ana'))) as l),
  current_date + 1, current_date + 59, now()
) as s
where extract(minute from s.starts_at) = 0;
create temp table bench_booked (i int primary key, id uuid) on commit drop;

-- Acts as the client of run i (claims only; the role stays postgres).
create function pg_temp.as_client(p_i int) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims',
    json_build_object('sub', 'b2000000-0000-4000-8000-' || lpad((1 + p_i % 5)::text, 12, '0'), 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', 'b2000000-0000-4000-8000-' || lpad((1 + p_i % 5)::text, 12, '0'), true);
end;
$$;

select format('free times of Ana found for the booking measures: %s', count(*)) as free_count from bench_free \gset
\echo :free_count
select least(100, (select count(*) from bench_free) / 2) as runs \gset
-- Spread the 100 bookings over the free times, with room for a reschedule
-- of each one to the next free time.
select pg_temp.measure('book_appointment',
  $q$ select pg_temp.as_client($i);
      insert into bench_booked select $i, (public.book_appointment(pg_temp.salon(0),
        jsonb_build_array(pg_temp.line(pg_temp.salon(0), 'ana')),
        (select starts_at from bench_free where n = 2 * $i - 1), gen_random_uuid()) ->> 'id')::uuid $q$, 2000, :runs);
select pg_temp.measure('reschedule_appointment',
  $q$ select pg_temp.as_client($i);
      select public.reschedule_appointment((select id from bench_booked where i = $i),
        (select starts_at from bench_free where n = 2 * $i), true) $q$, 2000, :runs);
select pg_temp.measure('cancel_appointment',
  $q$ select pg_temp.as_client($i);
      select public.cancel_appointment((select id from bench_booked where i = $i), null, true) $q$, 2000, :runs);
\endif
