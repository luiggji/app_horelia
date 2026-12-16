-- Spec 009, US-097 (scenario 2), migration 20261205123100: book_appointment
-- takes the total the review showed (p_expected_total_cents). When the salon
-- changed a price meanwhile, the booking is refused with price_changed and
-- the new total in the detail, and nothing is written; without the total
-- (an app before this) it books as before. The day is built in the time zone
-- of the salon (tests.agenda_day).
begin;

select plan(16);

select tests.create_user('dona@a194.test', 'Dona A', '19400000-0000-4000-8000-00000000000a');
select tests.create_client('cliente@a194.test', 'Cliente Preço', '+5543990001940', '19400000-0000-4000-8000-000000000001');
select tests.create_client('outra@a194.test', 'Outra Preço', '+5543990001941', '19400000-0000-4000-8000-000000000002');
select tests.create_agenda_salon('19400000-0000-4000-8000-00000000000a', '194a0000-0000-4000-8000-00000000000a', 'Studio Preço');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h cross join public.establishments e where e.id::text like '194a0000-%';

-- book: the statement of a booking of the escova of Juliana (and, with
-- p_manicure, the manicure of Bianca after it) at p_time of the day of the
-- scenarios, with the total p_expected (null: none sent).
create function pg_temp.book(p_client uuid, p_request text, p_time text, p_expected bigint, p_manicure boolean default false)
returns text language sql as $$
  select format('select public.book_appointment(p_establishment_id => %L, p_lines => %L, p_starts_at => %L, '
      'p_request_id => %L, p_expected_total_cents => %s)',
    '194a0000-0000-4000-8000-00000000000a',
    jsonb_build_array(jsonb_build_object(
      'service_id', tests.ref('194a0000-0000-4000-8000-00000000000a', 'escova'),
      'staff_member_id', tests.ref('194a0000-0000-4000-8000-00000000000a', 'juliana')))
    || case when p_manicure then jsonb_build_array(jsonb_build_object(
      'service_id', tests.ref('194a0000-0000-4000-8000-00000000000a', 'manicure'),
      'staff_member_id', tests.ref('194a0000-0000-4000-8000-00000000000a', 'bianca'))) else '[]'::jsonb end,
    tests.at(tests.agenda_day(2), p_time::time),
    tests.ref(p_client, p_request),
    coalesce(p_expected::text, 'null')) $$;
-- Written as postgres (the helpers of time are not for the API roles).
create temp table st (k text primary key, q text) on commit drop;
insert into st values
  ('same', pg_temp.book('19400000-0000-4000-8000-000000000001', 'same', '09:00', 8000)),
  ('old', pg_temp.book('19400000-0000-4000-8000-000000000001', 'old', '10:00', 8000)),
  ('old-again', pg_temp.book('19400000-0000-4000-8000-000000000001', 'same', '09:00', 1)),
  ('none', pg_temp.book('19400000-0000-4000-8000-000000000001', 'none', '11:00', null)),
  ('new', pg_temp.book('19400000-0000-4000-8000-000000000001', 'new', '13:00', 9000)),
  ('two-old', pg_temp.book('19400000-0000-4000-8000-000000000002', 'two-old', '14:00', 13000, true)),
  ('two-new', pg_temp.book('19400000-0000-4000-8000-000000000002', 'two-new', '14:00', 9000, true));
grant select on st to authenticated;

-- run: the answer of a statement; refusal: its code and detail.
create function pg_temp.run(p_sql text) returns jsonb language plpgsql as $$
  declare v jsonb; begin execute p_sql into v; return v; end $$;
create function pg_temp.refusal(p_sql text) returns text language plpgsql as $$
  declare v_detail text;
  begin
    execute p_sql;
    return 'no refusal';
  exception when others then
    get stacked diagnostics v_detail = pg_exception_detail;
    return sqlerrm || ' ' || coalesce(v_detail, '');
  end $$;
create function pg_temp.count_of(p_client uuid) returns int language sql as $$
  select count(*)::int from public.appointments a where a.client_profile_id = p_client $$;
grant execute on function pg_temp.count_of(uuid), pg_temp.run(text), pg_temp.refusal(text) to authenticated;

-- ---------------------------------------------------------------------------
-- The functions: signature, grants and security
-- ---------------------------------------------------------------------------
select ok(
  has_function_privilege('authenticated', 'public.book_appointment(uuid, jsonb, timestamptz, uuid, text, uuid, bigint)', 'execute')
    and not has_function_privilege('anon', 'public.book_appointment(uuid, jsonb, timestamptz, uuid, text, uuid, bigint)', 'execute')
    and not has_function_privilege('service_role', 'public.book_appointment(uuid, jsonb, timestamptz, uuid, text, uuid, bigint)', 'execute'),
  'book_appointment with the expected total is for signed-in people only'
);
select is(
  (select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.proname = 'book_appointment'),
  1,
  'the old signature of book_appointment is gone (no overload to pick by mistake)'
);
select is(
  (select count(*)::int from pg_proc p
   where p.oid in ('private.book_appointment_at(uuid, jsonb, timestamptz, uuid, text, uuid, timestamptz, bigint)'::regprocedure,
                   'private.book_appointment_at(uuid, jsonb, timestamptz, uuid, text, uuid, timestamptz)'::regprocedure)
     and p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false)
     and not has_function_privilege('authenticated', p.oid, 'execute')
     and not has_function_privilege('anon', p.oid, 'execute')),
  2,
  'both private roads are security definer, with an empty search_path, and internal'
);

-- ---------------------------------------------------------------------------
-- The price did not change: it books
-- ---------------------------------------------------------------------------
select tests.act_as('19400000-0000-4000-8000-000000000001');
select is((pg_temp.run((select q from st where k = 'same')) ->> 'total_cents')::bigint, 8000::bigint,
  'with the total the review showed, it books');

-- ---------------------------------------------------------------------------
-- The salon changes the price meanwhile
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
update public.services set price_cents = 9000 where id = tests.ref('194a0000-0000-4000-8000-00000000000a', 'escova');
select tests.act_as('19400000-0000-4000-8000-000000000001');

select is(pg_temp.refusal((select q from st where k = 'old')), 'price_changed 9000',
  'the old total is refused with price_changed and the new total in the detail');
select is(pg_temp.count_of('19400000-0000-4000-8000-000000000001'), 1, 'and nothing is booked');
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.agenda_blocks b
   where b.staff_member_id = tests.ref('194a0000-0000-4000-8000-00000000000a', 'juliana')
     and lower(b.period) = tests.at(tests.agenda_day(2), '10:00')),
  0,
  'and the agenda of the professional stays free at that time'
);
select tests.act_as('19400000-0000-4000-8000-000000000001');

select is((pg_temp.run((select q from st where k = 'old-again')) ->> 'total_cents')::bigint, 8000::bigint,
  'the same request again answers the booking already made, whatever total it carries (FR-018)');
select is((pg_temp.run((select q from st where k = 'none')) ->> 'total_cents')::bigint, 9000::bigint,
  'without the total (an app before this) it books as before, at the price of now');
select is((pg_temp.run((select q from st where k = 'new')) ->> 'total_cents')::bigint, 9000::bigint,
  'with the new total, it books');
select is(pg_temp.count_of('19400000-0000-4000-8000-000000000001'), 3, 'three bookings, none at a total she did not see');

-- ---------------------------------------------------------------------------
-- Two services; one under evaluation counts as nothing in the total
-- ---------------------------------------------------------------------------
select tests.act_as('19400000-0000-4000-8000-000000000002');
select is(pg_temp.refusal((select q from st where k = 'two-old')), 'price_changed 14000',
  'two services: the old total of both is refused with the new sum');
select tests.act_as_postgres();
update public.services set price_mode = 'on_evaluation', price_cents = null
where id = tests.ref('194a0000-0000-4000-8000-00000000000a', 'manicure');
select tests.act_as('19400000-0000-4000-8000-000000000002');
select is(pg_temp.refusal((select q from st where k = 'two-old')), 'price_changed 9000',
  'a service under evaluation adds nothing to the total');
select is((pg_temp.run((select q from st where k = 'two-new')) ->> 'total_cents')::bigint, 9000::bigint,
  'and the total without it books');
select is(pg_temp.count_of('19400000-0000-4000-8000-000000000002'), 1, 'the refusals booked nothing for her');

-- ---------------------------------------------------------------------------
-- The history keeps only the bookings made
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.audit_log l
   where l.action = 'appointment.created'
     and l.record_id in (select a.id from public.appointments a where a.establishment_id = '194a0000-0000-4000-8000-00000000000a')),
  4,
  'the history has the four bookings, and nothing of the refused ones'
);

select * from finish();
rollback;
