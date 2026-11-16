-- Foundation guards (ADR-0021). They run on every `supabase test db` and keep
-- the rules of CLAUDE.md, section 7, true as the schema grows.
begin;

select plan(13);

-- The extensions of the MVP are installed.
select has_extension('btree_gist', 'btree_gist is installed');
select has_extension('postgis', 'postgis is installed');
select has_extension('pg_trgm', 'pg_trgm is installed');
select has_extension('unaccent', 'unaccent is installed');
select has_extension('pg_cron', 'pg_cron is installed');
select has_extension('pgmq', 'pgmq is installed');

-- Rule 2: every table in public has row level security.
select is_empty(
  $$
    select c.relname
    from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relkind in ('r', 'p')
      and not c.relrowsecurity
  $$,
  'every table in public has row level security enabled'
);

-- Rule 5: every SECURITY DEFINER function in public pins an empty search_path.
select is_empty(
  $$
    select p.proname
    from pg_catalog.pg_proc p
    join pg_catalog.pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.prosecdef
      and not coalesce(p.proconfig @> array['search_path=""'], false)
  $$,
  'every security definer function in public sets search_path to empty'
);

-- Rule 2: a new table or function is not reachable until it is granted.
create table public.zz_probe (id bigint generated always as identity primary key);
create function public.zz_probe_fn() returns int language sql as 'select 1';

select ok(
  not has_table_privilege('anon', 'public.zz_probe', 'select'),
  'anon cannot read a table that was not granted'
);
select ok(
  not has_table_privilege('authenticated', 'public.zz_probe', 'insert'),
  'authenticated cannot write a table that was not granted'
);
select ok(
  not has_table_privilege('service_role', 'public.zz_probe', 'select'),
  'service_role also needs an explicit grant'
);
select ok(
  not has_function_privilege('anon', 'public.zz_probe_fn()', 'execute'),
  'anon cannot call a function that was not granted'
);
select ok(
  not has_function_privilege('authenticated', 'public.zz_probe_fn()', 'execute'),
  'authenticated cannot call a function that was not granted'
);

select * from finish();
rollback;
