-- Volume and timing of the public reads of spec 004 (contracts/public-read.md,
-- "Metas de desempenho"; quickstart.md, section 5). Not a pgTAP file, and
-- outside supabase/tests so `supabase test db` does not pick it up: run it
-- by hand against the LOCAL stack only, after `npx supabase db reset`:
--
--   docker exec -i supabase_db_<project_id> psql -U postgres -v ON_ERROR_STOP=1 \
--     < supabase/perf/catalog_volume.sql
--
-- It builds the worst case of the beta (50 approved salons in one city, 80
-- services and 20 professionals each, every professional doing 8 services
-- with a 30-photo portfolio), times each read 30 times and prints the p95
-- next to its target, then rolls everything back.
begin;
set local client_min_messages = notice;

-- Owner accounts and salons, in Santo Antônio da Platina.
insert into auth.users (id, instance_id, aud, role, email, email_confirmed_at, raw_app_meta_data, created_at, updated_at)
select ('7e570000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid, '00000000-0000-0000-0000-000000000000',
  'authenticated', 'authenticated', 'dona' || n || '@perf.test', now(), '{"provider": "email"}', now(), now()
from generate_series(1, 50) as n;

insert into public.organizations (id, name, owner_profile_id)
select ('7e570001-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid, 'Perf ' || n,
  ('7e570000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid
from generate_series(1, 50) as n;

insert into public.establishments (id, organization_id, slug, name, kind, postal_code, street, street_number,
  district, city, state, latitude, longitude, whatsapp_e164, accent_color)
select ('7e570002-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid,
  ('7e570001-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid,
  'perf-salao-' || n, 'Salão Perf ' || n, 'salon', '86430000', 'Rua ' || n, '1', 'Centro',
  'Santo Antônio da Platina', 'PR', -23.29 - (n % 10) * 0.003, -50.07 - (n / 10) * 0.003,
  '+5543900000000', '#B63B64'
from generate_series(1, 50) as n;

insert into public.establishments_private (establishment_id, document_type, document_number, contact_email)
select id, 'cpf', '52998224725', 'perf@perf.test' from public.establishments where slug like 'perf-salao-%';
insert into public.memberships (establishment_id, profile_id, role)
select e.id, o.owner_profile_id, 'owner'
from public.establishments e join public.organizations o on o.id = e.organization_id
where e.slug like 'perf-salao-%';
insert into public.subscriptions (establishment_id, plan_id, assigned_by)
select e.id, (select id from public.plans where code = 'jardim'), m.profile_id
from public.establishments e join public.memberships m on m.establishment_id = e.id
where e.slug like 'perf-salao-%';

insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
select e.id, d, r.s::time, r.e::time
from public.establishments e, generate_series(1, 6) as d, (values ('09:00', '12:00'), ('13:00', '19:00')) as r (s, e)
where e.slug like 'perf-salao-%';

-- 80 services per salon, spread over the active types of every niche.
insert into public.services (establishment_id, niche_id, service_type_id, name, price_mode, price_cents, duration_minutes, position)
select e.id, t.niche_id, t.id, t.name || ' ' || k, 'fixed', 5000 + k * 100, 60, k
from public.establishments e
cross join generate_series(1, 80) as k
join lateral (
  select t.* from public.service_types t where t.active and not t.is_other
  order by t.niche_id, t.position offset (k * 7) % 100 limit 1
) t on true
where e.slug like 'perf-salao-%';

insert into public.staff_members (establishment_id, display_name, role_short, bio, position)
select e.id, 'Profissional ' || k, 'Especialidade ' || k, 'Apresentação curta.', k
from public.establishments e, generate_series(1, 20) as k
where e.slug like 'perf-salao-%';

insert into public.staff_services (establishment_id, staff_member_id, service_id)
select m.establishment_id, m.id, s.id
from public.staff_members m
join public.services s on s.establishment_id = m.establishment_id and s.position % 20 = m.position % 20
where m.display_name like 'Profissional %'
  and m.establishment_id in (select id from public.establishments where slug like 'perf-salao-%');

insert into public.catalog_photos (establishment_id, kind, staff_member_id, service_id, title, path, width, height, byte_size, position, created_by)
select m.establishment_id, 'portfolio', m.id,
  (select ss.service_id from public.staff_services ss where ss.staff_member_id = m.id limit 1),
  'Trabalho ' || k,
  m.establishment_id || '/staff/' || m.id || '/' || gen_random_uuid() || '.jpg', 2048, 2048, 500000, k,
  (select o.owner_profile_id from public.establishments e join public.organizations o on o.id = e.organization_id where e.id = m.establishment_id)
from public.staff_members m, generate_series(1, 30) as k
where m.display_name like 'Profissional %'
  and m.establishment_id in (select id from public.establishments where slug like 'perf-salao-%');

update public.establishments set status = 'pending_review' where slug like 'perf-salao-%';
update public.establishments set status = 'approved' where slug like 'perf-salao-%';
analyze;

-- p95 of 30 runs of each read, in milliseconds, against its target.
do $$
declare
  v_place uuid := (select id from public.establishments where slug = 'perf-salao-25');
  v_reads text[][] := array[
    ['search_public_places (text, location, nearest)',
      'select public.search_public_places(''corte'', -23.295, -50.075, p_sort => ''nearest'')', '150'],
    ['search_public_places (typo, price, relevance)',
      'select public.search_public_places(''manicuri'', p_min_price_cents => 5000, p_max_price_cents => 9000)', '150'],
    ['search_public_places (no text)', 'select public.search_public_places()', '150'],
    ['suggest_public_search', 'select public.suggest_public_search(''es'')', '80'],
    ['get_public_place', 'select public.get_public_place(''perf-salao-25'', -23.295, -50.075)', '80'],
    ['list_public_services', format('select public.list_public_services(%L)', v_place), '120'],
    ['list_public_team', format('select public.list_public_team(%L)', v_place), '120']
  ];
  v_i int;
  v_run int;
  v_start timestamptz;
  v_times double precision[];
  v_p95 double precision;
begin
  for v_i in 1 .. array_length(v_reads, 1) loop
    v_times := '{}';
    for v_run in 1 .. 30 loop
      v_start := clock_timestamp();
      execute v_reads[v_i][2];
      v_times := v_times || extract(epoch from clock_timestamp() - v_start) * 1000;
    end loop;
    select percentile_disc(0.95) within group (order by t) into v_p95 from unnest(v_times) as t;
    raise notice '% p95 % ms (target % ms) %', rpad(v_reads[v_i][1], 48), round(v_p95::numeric, 1),
      v_reads[v_i][3], case when v_p95 <= v_reads[v_i][3]::double precision then 'ok' else 'ABOVE' end;
  end loop;
end;
$$;

rollback;
