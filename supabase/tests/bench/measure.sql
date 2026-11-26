-- The measures of the bench (run.sh): each call 100 times, the 95th
-- percentile against the goal of SC-003 and SC-004.
create function pg_temp.measure(p_label text, p_sql text, p_goal_ms numeric, p_runs int default 100)
returns text
language plpgsql
as $$
declare
  v_times numeric[] := '{}';
  v_start timestamptz;
  v_p95 numeric;
  v_i int;
begin
  for v_i in 1 .. p_runs loop
    v_start := clock_timestamp();
    execute replace(p_sql, '$i', v_i::text);
    v_times := v_times || (extract(epoch from clock_timestamp() - v_start) * 1000)::numeric;
  end loop;
  select percentile_cont(0.95) within group (order by x) into v_p95 from unnest(v_times) as x;
  return format('%-45s p95 %s ms, median %s ms, goal < %s ms: %s',
    p_label, round(v_p95, 1),
    round((select percentile_cont(0.5) within group (order by x) from unnest(v_times) as x)::numeric, 1),
    p_goal_ms, case when v_p95 < p_goal_ms then 'ok' else 'ABOVE THE GOAL' end);
end;
$$;

-- A salon and a day of the volume, chosen by the run number.
create function pg_temp.salon(p_i int) returns uuid language sql as $$
  select id from bench_salons where n = 1 + (p_i % 25) $$;
create function pg_temp.day(p_i int) returns date language sql as $$
  select tests.agenda_day(1 + (p_i % 6), 1 + (p_i % 6)) $$;
create function pg_temp.line(p_salon uuid, p_staff text default null) returns jsonb language sql as $$
  select jsonb_build_object('service_id', tests.ref(p_salon, 'escova'),
    'staff_member_id', case when p_staff is null then null else tests.ref(p_salon, p_staff) end) $$;

\if :{?mode}
\else
\set mode all
\endif

select :'mode' in ('all', 'availability') as run_availability \gset
\if :run_availability
select pg_temp.measure('day, one service with a professional',
  $q$ select public.get_available_slots(pg_temp.salon($i), jsonb_build_array(pg_temp.line(pg_temp.salon($i), 'ana')), pg_temp.day($i)) $q$, 1000);
select pg_temp.measure('day, two services, sem preferência',
  $q$ select public.get_available_slots(pg_temp.salon($i),
       jsonb_build_array(pg_temp.line(pg_temp.salon($i)), pg_temp.line(pg_temp.salon($i))), pg_temp.day($i)) $q$, 1000);
select pg_temp.measure('month, two services, sem preferência',
  $q$ select public.get_availability_month(pg_temp.salon($i),
       jsonb_build_array(pg_temp.line(pg_temp.salon($i)), pg_temp.line(pg_temp.salon($i))),
       extract(year from pg_temp.day($i))::int, extract(month from pg_temp.day($i))::int) $q$, 1500);
select pg_temp.measure('20 cards, next free time of each salon',
  $q$ select private.next_free_slot_for_establishment(s.id, now()) from bench_salons s where s.n <= 20 $q$, 1500, 20);
select pg_temp.measure('search page of 20 cards (M13)',
  $q$ select public.search_public_places(null, null, null, null, null, null, false, false, false, 'any', 'relevance',
       null, null, null, null, 20, 0) $q$, 1500, 20);
select pg_temp.measure('search page, "Horário hoje" (M13)',
  $q$ select public.search_public_places(null, null, null, null, null, null, false, false, false, 'today', 'relevance',
       null, null, null, null, 20, 0) $q$, 1500, 20);
\endif

\ir measure_booking.sql
